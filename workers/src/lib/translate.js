import { extractAiText } from './ai.js';


export const DE_WORDS = /\b(und|der|die|das|ist|von|auf|zu|für|nicht|mit|einen|einem|eine|des|den|wird|wurde|sind|hat|haben|kann|dass|als|aber|auch|nach|bei|über|durch|im|am|es|er|sie|wir|ihr|was|wie|wenn|dann|noch|nur|alle|sehr|mehr|so|da|hier|jetzt|schon|ihm|ihn|dem|diesem|seiner|ihrer|eines|welche|andere|andere)\b/i;

// Bisheriger Google-Translate-Hack (translate.googleapis.com/translate_a/single)
// wurde von Google massiv rate-limited und scheiterte 90% der Zeit leise.
// Neuer Pfad: Workers-AI m2m100 (kostenlos, zuverlaessig).
// Fallback: Original-Text zurueckgeben (besser als Crash).
export async function translateToDe(text, env) {
  if (!text || text.trim().length < 5) return text || '';
  if (DE_WORDS.test(text)) return text; // bereits Deutsch
  if (!env?.AI) return text; // ohne Workers-AI: Original zurueck
  try {
    const trimmed = text.slice(0, 1500);
    const aiRes = await env.AI.run('@cf/meta/m2m100-1.2b', {
      text: trimmed,
      source_lang: 'en',
      target_lang: 'de',
    });
    const translated = aiRes?.translated_text;
    return (translated && translated.trim()) ? translated : text;
  } catch (_) {
    return text;
  }
}

export async function translateItems(items, fields, env) {
  if (!items || items.length === 0) return items || [];
  // Batch via Worker-AI llama (1 Call) ist wesentlich schneller als
  // pro-Item-m2m100 wenn viele Items zu uebersetzen sind.
  // Fuer kleine Mengen (<= 3) oder ohne AI: pro-Item m2m100.
  const total = items.length * fields.length;
  if (total <= 3 || !env?.AI) {
    return Promise.all(items.map(async item => {
      const vals = await Promise.all(
        fields.map(f => translateToDe(item[f] || '', env))
      );
      const out = { ...item };
      fields.forEach((f, i) => { out[f] = vals[i]; });
      return out;
    }));
  }
  // Batch: alle Strings sammeln, 1 Llama-Call, zurueck mappen.
  const strings = [];
  const refs = []; // {itemIdx, field}
  items.forEach((item, idx) => {
    fields.forEach(f => {
      const v = (item[f] || '').toString();
      if (v.trim().length >= 5 && !DE_WORDS.test(v)) {
        strings.push(v.slice(0, 300).replace(/\n/g, ' '));
        refs.push({ itemIdx: idx, field: f });
      }
    });
  });
  if (strings.length === 0) return items;
  try {
    const numbered = strings.map((s, i) => `${i + 1}. ${s}`).join('\n');
    const aiRes = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
      messages: [
        { role: 'system', content: 'Du übersetzt nummerierte englische Texte ins Deutsche. Gib NUR die Übersetzungen in der gleichen Nummerierung zurück, ohne Kommentare. Behalte Eigennamen und Firmennamen unverändert.' },
        { role: 'user', content: numbered },
      ],
      max_tokens: 1500,
    });
    const text = extractAiText(aiRes);
    const out = items.map(it => ({ ...it }));
    refs.forEach((ref, i) => {
      const match = text.match(new RegExp(`(?:^|\\n)\\s*${i + 1}\\.\\s*(.+?)(?=(?:\\n\\s*\\d+\\.)|$)`, 's'));
      if (match) out[ref.itemIdx][ref.field] = match[1].trim();
    });
    return out;
  } catch (_) {
    return items;
  }
}
