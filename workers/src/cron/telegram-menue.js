// Every six hours (0, 6, 12, 18 o'clock German time, the slot the old rules
// post had) the button menu of the Weltenbibliothek appears anew in the
// chat group, and the bot's previous copy is removed, so there is always
// exactly one fresh copy at the bottom (the pinned original is never touched).
// The template comes from the owner's PC via POST /api/telegram/menue.
import { SUPABASE_URL } from '../lib/http.js';

const SCHLUESSEL = 'chat_menue';

export function istFaellig(now) {
  const teile = new Intl.DateTimeFormat('en-GB', {
    timeZone: 'Europe/Berlin', hour: 'numeric', minute: 'numeric', hourCycle: 'h23',
  }).formatToParts(new Date(now));
  const h = Number(teile.find((t) => t.type === 'hour').value);
  const m = Number(teile.find((t) => t.type === 'minute').value);
  return h % 6 === 0 && m < 5;
}

async function lesen(auth) {
  const res = await fetch(`${SUPABASE_URL}/rest/v1/telegram_status?schluessel=eq.${SCHLUESSEL}&select=wert`, { headers: auth });
  if (!res.ok) throw new Error(`status ${res.status}`);
  return (await res.json())[0]?.wert ?? null;
}

export async function speichern(auth, wert) {
  const res = await fetch(`${SUPABASE_URL}/rest/v1/telegram_status?on_conflict=schluessel`, {
    method: 'POST',
    headers: { ...auth, 'Content-Type': 'application/json', Prefer: 'resolution=merge-duplicates,return=minimal' },
    body: JSON.stringify({ schluessel: SCHLUESSEL, wert, geaendert: new Date().toISOString() }),
  });
  if (!res.ok) throw new Error(`speichern ${res.status}`);
}

export async function lesenMenue(auth) {
  return lesen(auth);
}

async function tg(env, methode, body) {
  const res = await fetch(`https://api.telegram.org/bot${env.TELEGRAM_BOT_TOKEN}/${methode}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
  });
  return res.json();
}

export async function telegramChatMenue(env, auth, now = Date.now()) {
  if (!env.TELEGRAM_BOT_TOKEN || !istFaellig(now)) return 'nicht faellig';
  const w = await lesen(auth);
  if (!w?.chat || !w?.foto || !w?.markup) return 'keine Vorlage';
  // The cron runs every five minutes; the window is five minutes, but a
  // retry inside it must not post twice.
  if (w.zuletzt_zeit && now - w.zuletzt_zeit < 30 * 60_000) return 'schon gepostet';
  const r = await tg(env, 'sendPhoto', {
    chat_id: w.chat, photo: w.foto, caption: w.caption, caption_entities: w.entities,
    reply_markup: w.markup, disable_notification: true,
  });
  if (!r.ok) throw new Error(`sendPhoto: ${r.description}`);
  if (w.zuletzt_id && w.zuletzt_id !== w.angepinnt_id) {
    await tg(env, 'deleteMessage', { chat_id: w.chat, message_id: w.zuletzt_id });
  }
  await speichern(auth, { ...w, zuletzt_id: r.result.message_id, zuletzt_zeit: now });
  return `gepostet ${r.result.message_id}`;
}
