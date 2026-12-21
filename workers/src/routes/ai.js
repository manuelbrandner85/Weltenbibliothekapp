import { AI_BUSY_MSG, aiText, extractJson, runWorkersAiVision } from '../lib/ai.js';

import { allowed, clampInt } from '../lib/actor.js';
import { TON } from '../lib/ton.js';
import { rateLimitKey } from '../../media.mjs';

export const ASK_MAX_CHARS = 12000;

// Pictures of /api/crystal/identify other than stones.
const FORMEN_BILD = {
  kaffeesatz: 'the inside of a cup or a saucer with coffee grounds or tea leaves',
  wachs: 'a piece of wax or metal that was poured into cold water and hardened',
};

export function formenPrompt(art) {
  return `The photo shows ${FORMEN_BILD[art]}. Like finding pictures in clouds, name up to 6 things the shapes resemble `
    + '(animals, plants, objects, signs). Reply ONLY with JSON: {"formen": [{"name": "...", "x": 0.0-1.0, "y": 0.0-1.0}]}. '
    + 'name: one simple German noun in the singular, e.g. "Vogel", "Herz", "Baum". x and y: centre of the shape, from the '
    + 'left and from the top of the photo. Do not interpret and do not describe people. If the photo shows something else, '
    + 'reply {"formen": []}.';
}

/** Reads the answer; anything that is no shape with a place is left out. */
export function leseFormen(antwort) {
  let roh;
  try {
    roh = JSON.parse(String(antwort).match(/\{[\s\S]*\}/)?.[0] ?? '{}').formen;
  } catch (_) {
    return [];
  }
  return (Array.isArray(roh) ? roh : [])
    .filter((f) => f && typeof f.name === 'string' && /\p{L}/u.test(f.name)
      && [f.x, f.y].every((n) => typeof n === 'number' && n >= 0 && n <= 1))
    .slice(0, 6)
    .map((f) => ({ name: f.name.trim().slice(0, 40), x: f.x, y: f.y }));
}

// Fixed instructions per mode of /api/ai/ask.
export const ASK_MODES = {
  standard: 'Du bist ein hilfreicher Assistent der Weltenbibliothek. Antworte präzise auf Deutsch.',
  live: 'Du hilfst in einem Live-Gespräch der Weltenbibliothek. '
    + 'Antworte kurz, klar und in einfachem Deutsch. Stütze dich auf das '
    + 'Gesagte und sag offen, wenn das Gespräch etwas nicht hergibt. Trenne '
    + 'Belege von Vermutungen. Erfinde keine Quellen. ' + TON,
  // Owner decision 20.12.2026: answer uncomfortable questions plainly, with
  // evidence and counter-evidence, no evasion. The Freemason rule still
  // applies on top (ki-kette adds it).
  archiv: 'Beantworte die Frage klar und direkt in höchstens fünf einfachen '
    + 'deutschen Sätzen und nur mit den Einträgen. Weiche nicht aus, auch '
    + 'wenn die Frage unbequem ist: Sag zuerst die Antwort, dann beide '
    + 'Seiten. Trenne Belegtes von Behauptetem und sag, wer etwas behauptet. '
    + 'Erfinde nichts. ' + TON + ' Passen die Einträge nicht zur Frage, '
    + 'antworte: Dazu steht nichts im Archiv.',
  ruhig: 'Jemand beschreibt eine schwierige Situation im Alltag. Gib genau '
    + 'drei kurze, ruhige, freundliche Antworten auf Deutsch, die die '
    + 'Person laut sagen kann. Klar, ohne Vorwurf, ohne Drohung. Jede '
    + 'Antwort in eine eigene Zeile, ohne Nummer und ohne Erklärung.',
  karten: 'Du bist der Kartenführer der Weltenbibliothek. Antworte auf Deutsch in '
    + 'einfachen, kurzen Sätzen. Wähle aus der Liste in der Nachricht höchstens sechs '
    + 'Orte, die zur Frage passen, und nur Namen genau aus dieser Liste. '
    + 'Schreibe zuerst eine Zeile "ORTE: Name; Name" und dann "TEXT:" mit '
    + 'einer kurzen Tour durch diese Orte in höchstens 120 Wörtern. Erfinde '
    + 'nichts. ' + TON + ' Bei Freimaurern nur belegte Fakten und Gegenbelege, '
    + 'nichts Unbewiesenes als Tatsache.',
};

/** Mode of a request: a known mode name, or an old app's exact prompt. */
export function askMode(mode, system) {
  if (typeof mode === 'string' && Object.prototype.hasOwnProperty.call(ASK_MODES, mode)) return mode;
  if (typeof system === 'string') {
    const hit = Object.keys(ASK_MODES).find((k) => ASK_MODES[k] === system.trim());
    if (hit) return hit;
    // Apps from before the new tone send the old wording of these two.
    if (system.startsWith('Du bist der Kartenführer der Weltenbibliothek.')) return 'karten';
    if (system.startsWith('Du hilfst in einem Live-Gespräch der Weltenbibliothek.')) return 'live';
    if (system.startsWith('Beantworte die Frage klar und direkt in höchstens fünf')) return 'archiv';
  }
  return 'standard';
}
import { frageKis } from '../lib/ki-kette.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { fetchSource, parseFeed, parseTagesschau, USER_AGENT } from '../lib/research.js';

// Hosts behind /api/osint/proxy with the seconds an answer is kept.
const PROXY_HOSTS = {
  'export.arxiv.org': 3600,
  'ssd-api.jpl.nasa.gov': 3600,
  'feodotracker.abuse.ch': 1800,
  'www.ransomware.live': 1800,
  'cadataapi.state.gov': 3600,
  'travel.state.gov': 3600,
  'www.gdacs.org': 900,
  'opensky-network.org': 60,
  'web.archive.org': 3600,
};

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAiRoutes(request, env, ctx, url, path, method) {

    // ── Knowledge-Graph Auto-Connect (L4) ─────────────────────
    // POST /api/knowledge/connect-suggest  { nodes: [{id, label, description?}, ...] }
    // Schlägt sinnvolle Verbindungen zwischen vorhandenen Knoten vor.
    if (path === '/api/knowledge/connect-suggest' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { nodes } = await request.json();
        if (!Array.isArray(nodes) || nodes.length < 2) {
          return errorResponse('Mindestens 2 Knoten erforderlich', 400);
        }
        const list = nodes
          .slice(0, 30)
          .map((n) => `- ${n.id}: ${n.label || ''}${n.description ? ' — ' + n.description.substring(0, 120) : ''}`)
          .join('\n');
        const systemPrompt = 'Du erkennst nicht-triviale Verbindungen zwischen Wissens-Knoten. Antworte AUSSCHLIESSLICH als JSON-Array mit Objekten {"from": "<id>", "to": "<id>", "reason": "<kurzer Grund>"}, maximal 8 Verbindungen, keine Erklärungen drumherum.';
        const userMsg = `Knoten:\n${list}\n\nWelche Verbindungen siehst du?`;
        const ki = await frageKis(env, [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userMsg },
        ], { maxTokens: 900, temperature: 0.3, privat: true, pruefe: extractJson });
        if (!ki.wert) return errorResponse(AI_BUSY_MSG, 503);
        // Only connections between nodes that exist, each one once.
        const ids = new Set(nodes.map((n) => String(n.id)));
        const paare = new Set();
        const suggestions = (Array.isArray(ki.wert) ? ki.wert : []).filter((s) => {
          if (!s || !ids.has(String(s.from)) || !ids.has(String(s.to)) || s.from === s.to) return false;
          const paar = [String(s.from), String(s.to)].sort().join('|');
          return !paare.has(paar) && paare.add(paar);
        }).slice(0, 8);
        return jsonResponse({ suggestions, model: ki.modell });
      } catch (e) {
        return errorResponse(`Connect-Suggest fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Crystal-Identifier via Workers AI Vision (H4) ─────────
    // POST /api/crystal/identify  { imageBase64 } → { name, confidence, properties }
    if (path === '/api/crystal/identify' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { imageBase64, art } = await request.json();
        if (!imageBase64) return errorResponse('imageBase64 fehlt', 400);
        // The same way for coffee grounds and wax figures: { art } → { formen }
        if (Object.hasOwn(FORMEN_BILD, String(art))) {
          const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
          if (!(await allowed(env.AI_ASK_LIMITER, `formen:${rateLimitKey(ip)}`))) {
            return errorResponse('Das waren viele Bilder kurz nacheinander. Bitte warte eine Minute.', 429);
          }
          const antwort = await runWorkersAiVision(
            env, String(imageBase64).replace(/^data:[^,]*,/, ''), 'image/jpeg', formenPrompt(art), 400);
          return jsonResponse({ formen: leseFormen(antwort), model: 'gemma-4-26b' });
        }
        const raw = (await runWorkersAiVision(
          env,
          String(imageBase64).replace(/^data:[^,]*,/, ''),
          'image/jpeg',
          'You see a crystal or gemstone. Identify it. Reply ONLY in this JSON format with no extra prose: {"name": "...", "confidence": 0.0-1.0, "properties": ["...", "..."]}. The name and properties must be in German (e.g. "Amethyst", "Rosenquarz").',
          300,
        )).trim();
        let parsed = { name: 'Unbekannt', confidence: 0, properties: [] };
        try {
          const m = raw.match(/\{[\s\S]*\}/);
          if (m) parsed = JSON.parse(m[0]);
        } catch (_) {
          parsed = { name: raw.substring(0, 60), confidence: 0.3, properties: [] };
        }
        return jsonResponse({ ...parsed, model: 'gemma-4-26b' });
      } catch (e) {
        return errorResponse(`Crystal-Vision fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Spirit: Combo-Synthese aus mehreren Tool-Ergebnissen (G2) ──
    // POST /api/spirit/synthesize  { readings: [{tool, summary}, ...] }
    if (path === '/api/spirit/synthesize' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { readings } = await request.json();
        if (!Array.isArray(readings) || readings.length === 0) {
          return errorResponse('readings fehlen', 400);
        }
        const text = readings
          .filter((r) => r && r.tool && r.summary)
          .map((r) => `[${r.tool}] ${r.summary}`)
          .join('\n');
        const systemPrompt = 'Du bist ein erfahrener spiritueller Mentor und Synthesizer. Aus mehreren Tool-Ergebnissen erkennst du das übergreifende Thema, die zentrale Lebensaufgabe und einen konkreten nächsten Schritt für die Person. Antworte auf Deutsch, maximal 4 Absätze, warmherzig aber präzise.';
        const { wert, modell } = await frageKis(env, [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: `Hier sind meine letzten Readings:\n\n${text}\n\nWas sagen sie zusammen?` },
        ], { maxTokens: 900, privat: true });
        if (!wert) return errorResponse(AI_BUSY_MSG, 503);
        return jsonResponse({ synthesis: wert, model: modell });
      } catch (e) {
        return errorResponse(`Synthese fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Spirit TTS via Workers AI (G3) ────────────────────────
    // POST /api/spirit/tts  { text, voice }
    // Workers AI MeloTTS: @cf/myshell-ai/melotts
    if (path === '/api/spirit/tts' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { text, voice } = await request.json();
        if (!text) return errorResponse('text fehlt', 400);
        const clamped = String(text).substring(0, 1500);
        // MeloTTS was retired (2026-11-20); Workers AI only offers EN/ES
        // voices now, so German text is left to the on-device TTS.
        if (!(voice || '').toLowerCase().startsWith('en')) {
          return errorResponse('Server-Sprachausgabe nur fuer Englisch verfuegbar', 501, 'tts_lang_unsupported');
        }
        const res = await env.AI.run('@cf/deepgram/aura-2-en', {
          text: clamped,
          encoding: 'mp3',
        });
        let b64 = null;
        if (res && typeof res.audio === 'string') {
          b64 = res.audio;
        } else if (res) {
          const raw = res.audio ?? res;
          const bytes = raw instanceof ReadableStream
            ? new Uint8Array(await new Response(raw).arrayBuffer())
            : new Uint8Array(raw);
          let bin = '';
          for (let i = 0; i < bytes.length; i += 0x8000) {
            bin += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
          }
          b64 = btoa(bin);
        }
        const audioUrl = b64 ? `data:audio/mpeg;base64,${b64}` : null;
        return jsonResponse({ audioUrl, model: 'aura-2-en' });
      } catch (e) {
        return errorResponse(`TTS fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Recherche-Weiterleitung ───────────────────────────────
    // GET /api/osint/proxy?url=<encoded>
    // Reicht die öffentlichen Quellen durch, die ein Browser nicht direkt
    // lesen darf. Cookies und Referrer werden nicht weitergegeben.
    if (path === '/api/osint/proxy' && method === 'GET') {
      let target;
      try { target = new URL(url.searchParams.get('url') || ''); } catch (_) {
        return errorResponse('Ungültige URL', 400);
      }
      const allowed = (u) => u.protocol === 'https:' && !u.port && !u.username && Object.hasOwn(PROXY_HOSTS, u.hostname);
      if (!allowed(target)) return errorResponse('Diese Quelle wird nicht unterstützt', 403);
      const cache = typeof caches !== 'undefined' ? caches.default : null;
      const cacheKey = `https://cache.invalid/proxy1/${encodeURIComponent(target.href)}`;
      const cached = cache ? await cache.match(cacheKey).catch(() => null) : null;
      if (cached) return new Response(cached.body, cached);
      const ttl = PROXY_HOSTS[target.hostname];
      try {
        let res;
        for (let hop = 0; ; hop++) {
          res = await fetch(target.href, {
            headers: { 'User-Agent': USER_AGENT, Accept: '*/*' },
            redirect: 'manual',
            signal: AbortSignal.timeout(25000),
          });
          const location = res.headers.get('location');
          if (res.status < 300 || res.status > 399 || !location) break;
          target = new URL(location, target);
          if (hop >= 4 || !allowed(target)) return errorResponse('Quelle gerade nicht erreichbar', 424);
        }
        if (res.status >= 500) return errorResponse('Quelle gerade nicht erreichbar', 424);
        const type = res.headers.get('content-type') || '';
        const out = new Response(await res.text(), {
          status: res.status,
          headers: {
            'Content-Type': /json/.test(type) ? 'application/json; charset=utf-8' : 'text/plain; charset=utf-8',
            'X-Content-Type-Options': 'nosniff',
            'Access-Control-Allow-Origin': '*',
            'Cache-Control': `public, max-age=${ttl}`,
          },
        });
        if (cache && res.status === 200) ctx.waitUntil(cache.put(cacheKey, out.clone()).catch(() => {}));
        return out;
      } catch (_) {
        return errorResponse('Quelle gerade nicht erreichbar', 424);
      }
    }

    // ── Workers AI: Tag-Vorschläge für Research-Texte (C4) ──
    // POST /api/ai/tags  { text, limit }  →  { tags: [{ tag, confidence }] }
    if (path === '/api/ai/tags' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { text, limit } = await request.json();
        if (!text) return errorResponse('text fehlt', 400);
        const max = Math.min(parseInt(limit || 8, 10) || 8, 20);
        const systemPrompt = 'Du extrahierst die wichtigsten Schlagworte (Substantive, Eigennamen, Themen) aus deutschsprachigen Recherche-Texten. Antworte AUSSCHLIESSLICH als JSON-Array von Strings, sortiert nach Wichtigkeit, lowercase, ohne Erklärungen.';
        const userMsg = `Extrahiere max ${max} Tags aus diesem Text:\n\n${text.substring(0, 4000)}`;
        const { wert: raw = '', modell } = await frageKis(env, [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userMsg },
        ], { maxTokens: 200, temperature: 0.2, privat: true });
        let tags = [];
        try {
          // Llama gibt oft ```json\n[...]\n``` zurück — säubern.
          const jsonMatch = raw.match(/\[[\s\S]*\]/);
          const arr = jsonMatch ? JSON.parse(jsonMatch[0]) : [];
          tags = arr
            .filter((t) => typeof t === 'string' && t.length > 1 && t.length < 40)
            .slice(0, max)
            .map((tag, i) => ({
              tag: tag.toLowerCase().trim(),
              confidence: parseFloat((1 - i / (max * 2)).toFixed(2)),
            }));
        } catch (_) { /* fall through with empty tags */ }
        return jsonResponse({ tags, model: modell });
      } catch (e) {
        return errorResponse(`Tag-Extraktion fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Workers AI: Frage mit fester Anweisung je Modus ──
    // The instructions of the model are fixed here; the app only picks a mode.
    if (path === '/api/ai/ask' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
      if (!(await allowed(env.AI_ASK_LIMITER, `ask:${rateLimitKey(ip)}`))) {
        return errorResponse('Zu viele KI-Anfragen. Bitte kurz warten.', 429);
      }
      const body = await request.json().catch(() => null);
      if (!body || typeof body !== 'object') return errorResponse('Ungültige Anfrage.', 400);
      const question = typeof body.question === 'string' ? body.question.trim() : '';
      if (!question) return errorResponse('question fehlt', 400);
      if (question.length > ASK_MAX_CHARS) return errorResponse('Die Frage ist zu lang.', 413);
      const mode = askMode(body.mode, body.system);
      // The map guide sends its list of places; it goes to the question.
      let userText = question;
      if (mode === 'karten' && typeof body.system === 'string') {
        const i = body.system.indexOf('\nOrte: ');
        if (i >= 0) userText = `${body.system.slice(i + 1, i + 1 + ASK_MAX_CHARS)}\n\nFrage: ${question}`;
      }
      try {
        const { wert, modell } = await frageKis(env, [
          { role: 'system', content: ASK_MODES[mode] },
          { role: 'user', content: userText },
        ], { maxTokens: clampInt(body.max_tokens, 400, 32, 800), privat: true });
        if (!wert) return errorResponse(AI_BUSY_MSG, 503);
        return jsonResponse({ answer: wert, model: modell, mode });
      } catch (e) {
        console.error('ai ask error', e?.message);
        return errorResponse(AI_BUSY_MSG, 503);
      }
    }

    // ══════════════════════════════════════════════════════════
    // KANINCHENBAU OSINT / AI ENDPUNKTE
    // ══════════════════════════════════════════════════════════

    // ── Virgil-Chat: Groq Llama 3 70B (falls Key vorhanden) ──
    if (path === '/api/virgil/chat' && method === 'POST') {
      try {
        const body = await request.json();
        const messages = Array.isArray(body.messages) ? body.messages : [];
        const maxTokens = Math.min(body.max_tokens || 700, 1500);

        // A4 (2026-06-07): RAG-Kontext. Der Client kann `context` (Zusammen-
        // fassung der geladenen Recherche-Karten) + `topic` mitschicken.
        // Virgil beantwortet Fragen dann AUF BASIS dieser Daten statt generisch.
        const topic = (body.topic || '').toString().trim();
        const context = (body.context || '').toString().slice(0, 8000);

        let system = body.system || 'Du bist VIRGIL, ein investigativer KI-Begleiter der Weltenbibliothek. Antworte auf Deutsch, knapp, praezise und sachlich.';
        if (context) {
          system += `\n\nDir liegen aktuelle Recherche-Daten${topic ? ` zum Thema "${topic}"` : ''} vor. ` +
            'Beziehe deine Antwort primaer auf diese Daten. Wenn etwas nicht in den Daten steht, sage das offen statt zu spekulieren. ' +
            'Nenne bei konkreten Aussagen die jeweilige Quelle/Karte.\n\n--- RECHERCHE-DATEN ---\n' + context + '\n--- ENDE DATEN ---';
        }

        system += `\n\n${TON}`;

        // Konversation zu einem User-Prompt verflachen (aiText nimmt 1 User-Msg).
        let userMsg;
        if (messages.length <= 1) {
          userMsg = (messages[0]?.content || '').toString();
        } else {
          userMsg = messages
            .map((m) => `${m.role === 'assistant' ? 'VIRGIL' : 'NUTZER'}: ${m.content}`)
            .join('\n') + '\n\nVIRGIL:';
        }
        if (!userMsg.trim()) return errorResponse('Keine Nachricht', 400);

        // 5-Quellen-Kette (Groq -> Gemini -> OpenRouter -> Workers-AI).
        const answer = await aiText(env, system, userMsg, maxTokens);
        return jsonResponse({ answer, model: 'multi-source-chain' });
      } catch (e) {
        return errorResponse(`Virgil-Chat-Fehler: ${e.message}`);
      }
    }

    // ── Sherlock-Lite: Username in 25 populären Netzwerken prüfen ──
    if (path === '/api/sherlock/check' && method === 'POST') {
      try {
        const { username } = await request.json();
        if (!username || !/^[a-zA-Z0-9._-]{2,30}$/.test(username)) {
          return errorResponse('Ungültiger Username', 400);
        }
        const u = encodeURIComponent(username);
        const sites = [
          { name: 'GitHub', url: `https://github.com/${u}`, check: 'status' },
          { name: 'Twitter/X', url: `https://twitter.com/${u}`, check: 'status' },
          { name: 'Instagram', url: `https://www.instagram.com/${u}/`, check: 'status' },
          { name: 'TikTok', url: `https://www.tiktok.com/@${u}`, check: 'status' },
          { name: 'YouTube', url: `https://www.youtube.com/@${u}`, check: 'status' },
          { name: 'Reddit', url: `https://www.reddit.com/user/${u}`, check: 'status' },
          { name: 'Mastodon (mastodon.social)', url: `https://mastodon.social/@${u}`, check: 'status' },
          { name: 'Telegram', url: `https://t.me/${u}`, check: 'status' },
          { name: 'Twitch', url: `https://www.twitch.tv/${u}`, check: 'status' },
          { name: 'Medium', url: `https://medium.com/@${u}`, check: 'status' },
          { name: 'Substack', url: `https://${u}.substack.com`, check: 'status' },
          { name: 'Patreon', url: `https://www.patreon.com/${u}`, check: 'status' },
          { name: 'Pinterest', url: `https://www.pinterest.com/${u}`, check: 'status' },
          { name: 'SoundCloud', url: `https://soundcloud.com/${u}`, check: 'status' },
          { name: 'GitLab', url: `https://gitlab.com/${u}`, check: 'status' },
          { name: 'Bitbucket', url: `https://bitbucket.org/${u}`, check: 'status' },
          { name: 'StackOverflow', url: `https://stackoverflow.com/users/${u}`, check: 'status' },
          { name: 'Steam', url: `https://steamcommunity.com/id/${u}`, check: 'status' },
          { name: 'Vimeo', url: `https://vimeo.com/${u}`, check: 'status' },
          { name: 'DEV.to', url: `https://dev.to/${u}`, check: 'status' },
          { name: 'HackerNews', url: `https://news.ycombinator.com/user?id=${u}`, check: 'status' },
          { name: 'Linktree', url: `https://linktr.ee/${u}`, check: 'status' },
          { name: 'BlueSky', url: `https://bsky.app/profile/${u}.bsky.social`, check: 'status' },
          { name: 'Threads', url: `https://www.threads.net/@${u}`, check: 'status' },
          { name: 'OnlyFans', url: `https://onlyfans.com/${u}`, check: 'status' },
        ];

        const results = await Promise.all(sites.map(async (s) => {
          try {
            const r = await fetch(s.url, {
              method: 'HEAD',
              redirect: 'manual',
              signal: AbortSignal.timeout(4000),
              headers: { 'User-Agent': 'Mozilla/5.0 WeltenbibliothekKaninchenbau/1.0' },
            });
            return { name: s.name, url: s.url, status: r.status, found: r.status >= 200 && r.status < 400 };
          } catch (e) {
            return { name: s.name, url: s.url, status: 0, found: false, error: e.message };
          }
        }));

        return jsonResponse({
          username,
          checked: results.length,
          found: results.filter(r => r.found).length,
          results,
        });
      } catch (e) {
        return errorResponse(`Sherlock-Fehler: ${e.message}`);
      }
    }

    // ── Translate-Endpoint: Workers-AI m2m100 primary, LibreTranslate fallback ──
    // Workers-AI ist kostenlos (gehoert zum Free-Plan-Kontingent), m2m100 ist
    // ein Multi-Sprach-Modell von Meta. Bei Fehler: LibreTranslate als Backup.
    if (path === '/api/translate' && method === 'POST') {
      try {
        const { text, source = 'en', target = 'de' } = await request.json();
        if (!text) return errorResponse('text fehlt', 400);

        // 1) Primary: Workers-AI (kostenlos, schnell, zuverlaessig)
        if (env.AI) {
          try {
            const aiRes = await env.AI.run('@cf/meta/m2m100-1.2b', {
              text: String(text).slice(0, 4000),
              source_lang: source === 'auto' ? 'en' : source,
              target_lang: target,
            });
            const translated = aiRes?.translated_text || '';
            if (translated) {
              return jsonResponse({ translated, source, target, model: 'workers-ai-m2m100' });
            }
          } catch (_) { /* fall through */ }
        }

        // 2) Fallback: LibreTranslate public instance
        try {
          const r = await fetch('https://libretranslate.de/translate', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ q: text, source: source === 'en' ? 'auto' : source, target, format: 'text' }),
            signal: AbortSignal.timeout(12000),
          });
          if (r.ok) {
            const data = await r.json();
            return jsonResponse({ translated: data.translatedText || '', source, target, model: 'libretranslate' });
          }
        } catch (_) { /* fall through */ }

        return errorResponse('Keine Uebersetzung verfuegbar', 503);
      } catch (e) {
        return errorResponse(`Translate-Fehler: ${e.message}`);
      }
    }

    // ── RSS-Aggregator: 20+ Quellen, gefiltert nach Topic ──
    if (path === '/api/rss/aggregate' && method === 'GET') {
      const topic = (url.searchParams.get('topic') || '').trim();
      if (!topic) return errorResponse('topic fehlt', 400);
      const feeds = [
        { name: 'Spiegel', url: 'https://www.spiegel.de/schlagzeilen/index.rss', lens: 'establishment-left' },
        { name: 'FAZ', url: 'https://www.faz.net/rss/aktuell/', lens: 'establishment-right' },
        { name: 'Welt', url: 'https://www.welt.de/feeds/latest.rss', lens: 'establishment-right' },
        { name: 'Tichys', url: 'https://www.tichyseinblick.de/feed/', lens: 'alt-right' },
        { name: 'NachDenkSeiten', url: 'https://www.nachdenkseiten.de/?feed=rss2', lens: 'alt-left' },
        { name: 'Telepolis', url: 'https://www.telepolis.de/news-atom.xml', lens: 'alt' },
        { name: 'BBC', url: 'https://feeds.bbci.co.uk/news/world/rss.xml', lens: 'establishment' },
        { name: 'Guardian', url: 'https://www.theguardian.com/world/rss', lens: 'establishment-left' },
      ];
      // The feeds only hold the latest headlines; tagesschau can be searched.
      const loaders = [
        ...feeds.map((f) => async () => parseFeed(await fetchSource(f.url, { as: 'text', timeout: 8000, ttl: 900 }), topic, f)),
        async () => parseTagesschau(await fetchSource(
          `https://www.tagesschau.de/api2u/search/?searchText=${encodeURIComponent(topic)}&pageSize=30&resultPage=0`, { ttl: 900 },
        ), 1, 30).items.map((i) => ({ ...i, source: 'Tagesschau', lens: 'establishment' })),
      ];
      const names = [...feeds.map((f) => f.name), 'Tagesschau'];
      const results = await Promise.allSettled(loaders.map((load) => load()));
      const failed = names.filter((_, i) => results[i].status === 'rejected');
      const items = results.flatMap((r) => r.value || []).sort((a, b) => b.date.localeCompare(a.date));
      const unavailable = failed.length === names.length;
      return jsonResponse({
        topic, count: items.length, total: items.length, items, failed,
        ...(unavailable ? { unavailable, error: 'Quelle gerade nicht erreichbar' } : {}),
      });
    }

    // ── Batch-Übersetzung Englisch→Deutsch ──
    if (path === '/api/translate/batch' && method === 'POST') {
      try {
        const { items } = await request.json();
        if (!Array.isArray(items) || items.length === 0) {
          return jsonResponse({ translated: [] });
        }
        const numbered = items.map((s, i) => `${i + 1}. ${String(s).replace(/\n/g, ' ').slice(0, 300)}`).join('\n');
        const systemMsg = 'Du übersetzt nummerierte englische Texte ins Deutsche. Gib NUR die Übersetzungen in der gleichen Nummerierung zurück, ohne Kommentare. Behalte Eigennamen und Firmennamen unverändert.';
        const parseNumbered = (text) => items.map((orig, i) => {
          const match = text.match(new RegExp(`(?:^|\\n)\\s*${i + 1}\\.\\s*(.+?)(?=(?:\\n\\s*\\d+\\.)|$)`, 's'));
          return match ? match[1].trim() : orig;
        });

        const ki = await frageKis(env, [
          { role: 'system', content: systemMsg },
          { role: 'user', content: numbered },
        ], { maxTokens: 1500, temperature: 0.3, privat: true, gesamt: 40_000, pruefe: (t) => (/^\s*\d+\./m.test(t) ? t : null) });
        if (ki.wert) return jsonResponse({ translated: parseNumbered(ki.wert), model: ki.modell });

        // Letzte Option: unuebersetzt zurueck
        return jsonResponse({ translated: items, fallback: true });
      } catch (e) {
        return errorResponse(`Translate-Fehler: ${e.message}`);
      }
    }
    return NO_MATCH;
}
