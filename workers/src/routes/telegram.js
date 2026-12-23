// Search over the Weltenbibliothek Telegram channels.
//   GET  /api/telegram/suche?q=&thema=&kanal=  app search (public data only)
//   POST /api/telegram/bot                     webhook of the chat search bot
//   POST /api/telegram/index                   weekly index update from the
//                                              owner's PC (Bearer TG_INDEX_SECRET)
// The index lives in public.telegram_beitraege (migration v375): channel,
// post number, short title, topic tags. Errors answer with a German `error`.
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, jsonResponse } from '../lib/http.js';
import { allowed } from '../lib/actor.js';
import { rateLimitKey } from '../../media.mjs';
import { alleZeilen, lies, seiteFuer, startZiel } from './telegram_stoebern.js';
import { lesenMenue, speichern } from '../cron/telegram-menue.js';
import { podcastDatei, podcastFolge } from './telegram_podcast.js';

export const KANAL_NAMEN = {
  weltenbibliothek: 'Hauptkanal',
  ArchivWeltenBibliothek: 'Videoarchiv',
  weltenbibliothekbilder: 'Bilder',
  weltenbibliothekhoerbuch: 'Hörbücher',
  weltenbibliothekpdf: 'PDF-Bücher',
  WeltenbibliothekWachauf: 'Podcast',
  Weltenbibliothekinfo: 'Info',
};
export const THEMEN = ['Spiritualität', 'Hermetik', 'Religion', 'Hochkulturen', 'Archäologie', 'Geschichte',
  'Erde', 'FreieEnergie', 'Kosmos', 'Gesundheit', 'Macht', 'Recht'];
const ART_ICON = { video: '🎥', audio: '🎧', pdf: '📂', bild: '🖼', text: '📖' };
const MAX_Q = 80;

/** Cleans the search words; null when nothing usable is left. */
export function sauber(q) {
  const s = String(q ?? '').replace(/[\u0000-\u001f%_*\\(),]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, MAX_Q);
  return s.length >= 2 ? s : null;
}

/** Accepts a topic with or without '#', in any case; null if unknown. */
export function themaVon(t) {
  const s = String(t ?? '').replace(/^#/, '').trim().toLowerCase();
  return THEMEN.find((x) => x.toLowerCase() === s) ?? null;
}

export function link(r) {
  return `https://t.me/${r.kanal}/${r.msg_id}`;
}

async function suche(env, q, thema, kanal, anzahl) {
  const key = env.SUPABASE_ANON_KEY || '';
  const res = await fetch(`${SUPABASE_URL}/rest/v1/rpc/telegram_suche`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', apikey: key, Authorization: `Bearer ${key}` },
    body: JSON.stringify({ q: q ?? '', thema, kanal_filter: kanal, anzahl }),
  });
  if (!res.ok) throw new Error(`suche ${res.status}`);
  return res.json();
}

/** Turns '/suche atlantis' or '/suche #Hochkulturen pyramide' into a query. */
export function befehl(text) {
  const m = String(text ?? '').trim().match(/^\/(suche|search|themen|start|hilfe|help|stoebern|stöbern|menu|menue)(?:@\w+)?(?:\s+([\s\S]*))?$/i);
  if (!m) return null;
  const cmd = m[1].toLowerCase();
  if (cmd === 'start' || cmd.startsWith('st') || cmd.startsWith('menu')) {
    return { art: 'stoebern', ziel: startZiel(cmd === 'start' ? (m[2] ?? '').trim() : '') };
  }
  if (cmd !== 'suche' && cmd !== 'search') return { art: cmd === 'themen' ? 'themen' : 'hilfe' };
  let rest = (m[2] ?? '').trim();
  let thema = null;
  const tag = rest.match(/#([\p{L}]+)/u);
  if (tag && themaVon(tag[1])) {
    thema = themaVon(tag[1]);
    rest = rest.replace(tag[0], ' ');
  }
  return { art: 'suche', q: sauber(rest), thema };
}

/** Compares secrets in constant time, so response times reveal nothing. */
export function gleich(a, b) {
  const x = new TextEncoder().encode(String(a ?? ''));
  const y = new TextEncoder().encode(String(b ?? ''));
  let diff = x.length ^ y.length;
  for (let i = 0; i < Math.max(x.length, y.length); i++) diff |= (x[i] ?? 0) ^ (y[i] ?? 0);
  return diff === 0 && x.length > 0;
}

function escapeHtml(s) {
  return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

export function antwortText(treffer, q, thema) {
  const was = [thema ? `#${thema}` : null, q].filter(Boolean).join(' ');
  if (!treffer.length) {
    return `Zu „${escapeHtml(was)}“ habe ich nichts gefunden. Versuch ein anderes Wort oder ein Thema, z. B. /suche #Hochkulturen`;
  }
  const zeilen = treffer.map((r) => `${ART_ICON[r.art] ?? '📖'} <a href="${link(r)}">${escapeHtml(r.titel)}</a> · ${KANAL_NAMEN[r.kanal] ?? r.kanal}`);
  return `🔎 <b>${escapeHtml(was)}</b>, ${treffer.length} Treffer:\n\n${zeilen.join('\n')}`;
}

const HILFE = '📚 <b>Suche in der Weltenbibliothek</b>\n\n'
  + 'Schreib /suche und ein Stichwort, z. B. <code>/suche Atlantis</code>.\n'
  + 'Mit Thema: <code>/suche #Religion Templer</code>\nAlle Themen: /themen\n\n'
  + '🧭 Lieber mit Knöpfen stöbern? Schreib mir privat /stoebern.';

async function sende(env, chatId, text, replyTo) {
  await fetch(`https://api.telegram.org/bot${env.TELEGRAM_BOT_TOKEN}/sendMessage`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      chat_id: chatId, text, parse_mode: 'HTML', disable_web_page_preview: true,
      ...(replyTo ? { reply_parameters: { message_id: replyTo, allow_sending_without_reply: true } } : {}),
    }),
  });
}

async function botApi(env, methode, body) {
  return fetch(`https://api.telegram.org/bot${env.TELEGRAM_BOT_TOKEN}/${methode}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
  });
}

/** Shows a browsing page: a new message, or the tapped one edited in place. */
async function zeige(env, chatId, ziel, messageId) {
  let seite;
  try {
    seite = seiteFuer(ziel, await alleZeilen(env));
  } catch {
    seite = { text: 'Das Verzeichnis lädt gerade nicht. Bitte gleich nochmal versuchen.', keyboard: [[{ text: '🏠 Start', callback_data: 's' }]] };
  }
  const body = {
    chat_id: chatId, text: seite.text, parse_mode: 'HTML', link_preview_options: { is_disabled: true },
    reply_markup: { inline_keyboard: seite.keyboard },
  };
  await botApi(env, messageId ? 'editMessageText' : 'sendMessage', messageId ? { ...body, message_id: messageId } : body);
}

async function stoebernKnopf(env, cq) {
  const ziel = lies(cq.data);
  await botApi(env, 'answerCallbackQuery', { callback_query_id: cq.id });
  // Only in private chats: there the message belongs to this reader alone.
  if (!ziel || cq.message?.chat?.type !== 'private') return;
  if (!await allowed(env.SUCHE_LIMITER, `tgbot:${cq.from?.id}`)) return;
  await zeige(env, cq.message.chat.id, ziel, cq.message.message_id);
}

async function bot(request, env) {
  // Telegram sends the secret we set with setWebhook; anything else is ignored.
  const secret = request.headers.get('X-Telegram-Bot-Api-Secret-Token');
  if (!env.TELEGRAM_BOT_TOKEN || !env.TG_WEBHOOK_SECRET || !gleich(secret, env.TG_WEBHOOK_SECRET)) {
    return jsonResponse({ error: 'Nicht erlaubt.' }, 403);
  }
  const update = await request.json().catch(() => null);
  if (update?.callback_query) {
    await stoebernKnopf(env, update.callback_query);
    return jsonResponse({ ok: true });
  }
  const msg = update?.message;
  const b = befehl(msg?.text);
  if (!msg || !b) return jsonResponse({ ok: true });
  if (!await allowed(env.SUCHE_LIMITER, `tgbot:${msg.from?.id ?? msg.chat.id}`)) {
    return jsonResponse({ ok: true });
  }
  if (b.art === 'stoebern') {
    if (msg.chat.type === 'private') {
      await zeige(env, msg.chat.id, b.ziel, null);
    } else {
      const bot = env.TELEGRAM_BOT_NAME || 'WeltenbibliothekSucheBot';
      await sende(env, msg.chat.id, `🧭 Stöbern mit Knöpfen geht im privaten Chat: <a href="https://t.me/${bot}?start=menu">hier tippen</a>`, msg.message_id);
    }
  } else if (b.art === 'hilfe') {
    await sende(env, msg.chat.id, HILFE, msg.message_id);
  } else if (b.art === 'themen') {
    await sende(env, msg.chat.id, `Themen: ${THEMEN.map((t) => `#${t}`).join(' ')}\n\nBeispiel: <code>/suche #Kosmos Mond</code>`, msg.message_id);
  } else if (!b.q && !b.thema) {
    await sende(env, msg.chat.id, HILFE, msg.message_id);
  } else {
    try {
      const treffer = await suche(env, b.q, b.thema, null, 10);
      await sende(env, msg.chat.id, antwortText(treffer, b.q, b.thema), msg.message_id);
    } catch {
      await sende(env, msg.chat.id, 'Die Suche klappt gerade nicht. Bitte gleich nochmal versuchen.', msg.message_id);
    }
  }
  return jsonResponse({ ok: true });
}

async function index(request, env) {
  const auth = request.headers.get('Authorization') || '';
  if (!env.TG_INDEX_SECRET || !gleich(auth, `Bearer ${env.TG_INDEX_SECRET}`) || !env.SUPABASE_SERVICE_ROLE_KEY) {
    return jsonResponse({ error: 'Nicht erlaubt.' }, 403);
  }
  const rows = await request.json().catch(() => null);
  if (!Array.isArray(rows) || rows.length > 2000) return jsonResponse({ error: 'Ungültige Liste.' }, 400);
  const sauberRows = [];
  for (const r of rows) {
    if (!KANAL_NAMEN[r?.kanal] || !Number.isInteger(r?.msg_id) || typeof r?.titel !== 'string') {
      return jsonResponse({ error: 'Ungültiger Eintrag.' }, 400);
    }
    sauberRows.push({
      kanal: r.kanal, msg_id: r.msg_id, titel: r.titel.slice(0, 200),
      themen: (Array.isArray(r.themen) ? r.themen : []).map(themaVon).filter(Boolean),
      art: ART_ICON[r.art] ? r.art : 'text', datum: r.datum ?? null,
    });
  }
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const res = await fetch(`${SUPABASE_URL}/rest/v1/telegram_beitraege?on_conflict=kanal,msg_id`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json', apikey: key, Authorization: `Bearer ${key}`,
      Prefer: 'resolution=merge-duplicates,return=minimal',
    },
    body: JSON.stringify(sauberRows),
  });
  if (!res.ok) return jsonResponse({ error: 'Speichern fehlgeschlagen.' }, 502);
  return jsonResponse({ ok: true, gespeichert: sauberRows.length });
}

/** The owner's PC stores the chat menu template (Bearer TG_INDEX_SECRET). */
async function menueVorlage(request, env) {
  const auth = request.headers.get('Authorization') || '';
  if (!env.TG_INDEX_SECRET || !gleich(auth, `Bearer ${env.TG_INDEX_SECRET}`) || !env.SUPABASE_SERVICE_ROLE_KEY) {
    return jsonResponse({ error: 'Nicht erlaubt.' }, 403);
  }
  const v = await request.json().catch(() => null);
  const ok = v && /^@\w{5,32}$/.test(v.chat) && typeof v.foto === 'string' && typeof v.caption === 'string'
    && v.caption.length <= 1024 && Array.isArray(v.entities) && Array.isArray(v.markup?.inline_keyboard)
    && Number.isInteger(v.angepinnt_id);
  if (!ok) return jsonResponse({ error: 'Ungültige Vorlage.' }, 400);
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const svc = { apikey: key, Authorization: `Bearer ${key}` };
  const alt = await lesenMenue(svc).catch(() => null);
  await speichern(svc, {
    chat: v.chat, foto: v.foto, caption: v.caption, entities: v.entities, markup: v.markup,
    angepinnt_id: v.angepinnt_id, zuletzt_id: alt?.zuletzt_id ?? null, zuletzt_zeit: alt?.zuletzt_zeit ?? null,
  });
  return jsonResponse({ ok: true });
}

export async function handleTelegramRoutes(request, env, ctx, url, path, method) {
  if (path === '/api/telegram/suche' && method === 'GET') {
    const q = sauber(url.searchParams.get('q'));
    const thema = themaVon(url.searchParams.get('thema'));
    const kanalRaw = url.searchParams.get('kanal');
    const kanal = KANAL_NAMEN[kanalRaw] ? kanalRaw : null;
    if (!q && !thema) return jsonResponse({ error: 'Bitte ein Suchwort mit mindestens zwei Zeichen eingeben.', treffer: [] }, 200);
    const ip = request.headers.get('CF-Connecting-IP') || 'x';
    if (!await allowed(env.SUCHE_LIMITER, `tgsuche:${rateLimitKey(ip)}`)) {
      return jsonResponse({ error: 'Zu viele Suchen in kurzer Zeit. Bitte kurz warten.', treffer: [] }, 200);
    }
    try {
      const rows = await suche(env, q, thema, kanal, 30);
      return jsonResponse({
        treffer: rows.map((r) => ({ ...r, link: link(r), kanal_name: KANAL_NAMEN[r.kanal] ?? r.kanal })),
      }, 200, 300);
    } catch {
      return jsonResponse({ error: 'Die Suche klappt gerade nicht. Bitte später nochmal.', treffer: [] }, 200);
    }
  }
  if (path === '/api/telegram/bot' && method === 'POST') return bot(request, env);
  if (path === '/api/telegram/index' && method === 'POST') return index(request, env);
  if (path === '/api/telegram/menue' && method === 'POST') return menueVorlage(request, env);
  if (path === '/api/telegram/podcast-datei' || path === '/api/telegram/podcast-folge') {
    const auth = request.headers.get('Authorization') || '';
    if (!env.TG_INDEX_SECRET || !gleich(auth, `Bearer ${env.TG_INDEX_SECRET}`) || !env.SUPABASE_SERVICE_ROLE_KEY) {
      return jsonResponse({ error: 'Nicht erlaubt.' }, 403);
    }
    if (path === '/api/telegram/podcast-datei' && method === 'PUT') return podcastDatei(request, env, new URL(request.url));
    if (path === '/api/telegram/podcast-folge' && method === 'POST') return podcastFolge(request, env);
  }
  return NO_MATCH;
}
