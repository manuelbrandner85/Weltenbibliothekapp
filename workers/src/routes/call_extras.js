// Extras of private calls that are not about ringing:
//  - /api/call/reply: the quick reply when declining ("Bin unterwegs"),
//    sent to the caller as a push.
//  - /api/call/transcribe: one short piece of the own microphone to text,
//    only for the summary both people agreed to in the call.
//  - /api/call/summary: "Worum ging es? Was ist zu tun?" for the transcript.
// Nothing of it is stored or logged here: sound and text go to the free
// Workers AI of this account and the answer goes straight back.
import { verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { sendDataToProfiles } from '../lib/push.js';
import { extractAiText } from '../lib/ai.js';
import { callPerson } from './calls.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export const CALL_EXTRA_PATHS = ['/api/call/reply', '/api/call/transcribe', '/api/call/summary'];

/** Longest quick reply. */
export const REPLY_MAX = 160;
/** Biggest sound piece as base64 (~400 kB of AAC, about a minute). */
export const AUDIO_MAX_B64 = 560_000;
/** Longest transcript for one summary. */
export const TRANSCRIPT_MAX = 24_000;
/** Pieces one person may have transcribed per call (15 s each, ~50 min). */
export const PIECES_PER_CALL = 200;
/** Summaries one person may ask for per call (one retry). */
export const SUMMARIES_PER_CALL = 2;
/** A quick reply only shortly after the call rang. */
const REPLY_WINDOW_MS = 15 * 60 * 1000;

export const WHISPER_MODEL = '@cf/openai/whisper-large-v3-turbo';
const SUMMARY_MODELS = ['@cf/meta/llama-3.3-70b-instruct-fp8-fast', '@cf/meta/llama-3.1-8b-instruct-fast'];

export const AI_FREE_BUSY = 'Die kostenlose KI ist gerade ausgelastet. Die Zusammenfassung klappt später wieder.';
const BUSY = 'Das hat gerade nicht geklappt. Bitte gleich noch einmal.';

/** One line, no control characters, at most [REPLY_MAX] characters. */
export function cleanReply(raw) {
  const s = String(raw ?? '').replace(/[\u0000-\u001f\u007f]/g, ' ').replace(/\s+/g, ' ').trim();
  return Array.from(s).slice(0, REPLY_MAX).join('').trim();
}

/** True for a plain base64 string (no data: prefix). */
export function isBase64(s) {
  return typeof s === 'string' && s.length > 0 && s.length % 4 === 0 && /^[A-Za-z0-9+/]+={0,2}$/.test(s);
}

async function rpc(env, name, args) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) throw new Error('no key');
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(args),
    signal: AbortSignal.timeout(10000),
  });
  if (!r.ok) throw new Error(`supabase ${r.status}`);
  return r.json();
}

function memberOf(call, id) {
  return (Array.isArray(call?.members) ? call.members : []).find((m) => m?.id === id) || null;
}

function isQuotaError(e) {
  return /neuron|limit|quota|allocation|capacity|429/i.test(String(e?.message || e || ''));
}

async function limited(env, key) {
  if (!env.CALL_AI_LIMITER) return false;
  const ok = await env.CALL_AI_LIMITER.limit({ key });
  return !ok.success;
}

/** The system prompt of the summary. */
export const SUMMARY_PROMPT = [
  'Du fasst ein privates Telefongespräch zwischen zwei Menschen kurz auf Deutsch zusammen.',
  'Antworte genau in dieser Form, ohne Einleitung:',
  'Worum ging es?',
  '- zwei bis fünf kurze Stichpunkte',
  '',
  'Was ist zu tun?',
  '- jede Aufgabe mit Namen, wer sie übernimmt, und Termin, falls genannt',
  '- wenn nichts zu tun ist: "Nichts Konkretes vereinbart."',
  'Erfinde nichts, was nicht im Gespräch vorkommt. Die Mitschrift ist automatisch erkannt und kann Fehler enthalten.',
].join('\n');

export async function handleCallExtraRoutes(request, env, ctx, url, path, method) {
  if (!CALL_EXTRA_PATHS.includes(path)) return NO_MATCH;
  if (method !== 'POST') return errorResponse('Methode nicht erlaubt', 405);
  if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse(BUSY, 503);

  const user = await verifyAnonJwt(request, env);
  if (!UUID_RE.test(String(user?.sub || ''))) return errorResponse('Bitte melde dich neu an.', 401);
  const { me } = await callPerson(env, user.sub);

  const len = parseInt(request.headers.get('Content-Length') || '0', 10) || 0;
  if (len > AUDIO_MAX_B64 + 4096) return errorResponse('Das Stück ist zu groß.', 413);

  const body = await request.json().catch(() => ({}));
  const callId = String(body?.call_id || '');
  if (!UUID_RE.test(callId)) return errorResponse('Kein Anruf.', 400);

  try {
    // Only people of this call; call_state answers null for everybody else.
    const call = await rpc(env, 'call_state', { p_me: me, p_call: callId });
    const mine = memberOf(call, me);
    if (!call || !mine) return errorResponse('Kein Anruf.', 404);

    if (path === '/api/call/reply') {
      const text = cleanReply(body?.text);
      if (!text) return errorResponse('Was möchtest du schreiben?', 400);
      // Only the person who was called, and only around the ringing.
      if (call.created_by === me || !['ringing', 'declined', 'missed', 'busy'].includes(mine.state)) {
        return errorResponse('Nur wer angerufen wurde, kann so antworten.', 403);
      }
      const started = Date.parse(call.created_at || '');
      if (Number.isFinite(started) && Date.now() - started > REPLY_WINDOW_MS) {
        return errorResponse('Der Anruf ist schon zu lange her. Schreib bitte im Chat.', 409);
      }
      const to = String(call.created_by || '');
      if (!UUID_RE.test(to)) return errorResponse('Kein Anruf.', 404);
      if (env.CALL_RING_LIMITER) {
        const ok = await env.CALL_RING_LIMITER.limit({ key: `reply:${me}` });
        if (!ok.success) return errorResponse('Zu viele Nachrichten in kurzer Zeit.', 429);
      }
      const name = String(mine.name || 'Mitglied').slice(0, 60);
      const auth = { apikey: env.SUPABASE_SERVICE_ROLE_KEY, Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}` };
      const reached = await sendDataToProfiles(env, auth, [to], {
        type: 'call_reply', call_id: callId, from_id: me, from_name: name,
        title: name, body: text,
      }, 3600);
      return jsonResponse({ ok: true, reached });
    }

    // Transcribing and summarising: only a call of two that really
    // connected. The database checks it again (both joined, the phase, the
    // window after the end) and counts the uses per person and call.
    const members = Array.isArray(call.members) ? call.members : [];
    if (members.length !== 2 || !call.answered_at || !['accepted', 'calling', 'left'].includes(mine.state)) {
      return errorResponse('Nur in einem Gespräch zu zweit möglich.', 403);
    }
    if (!env.AI) return errorResponse(AI_FREE_BUSY, 503);
    const take = async (kind, max) => {
      let r;
      try {
        r = await rpc(env, 'call_ai_take', { p_me: me, p_call: callId, p_kind: kind, p_max: max });
      } catch (_) {
        return errorResponse(AI_FREE_BUSY, 503);
      }
      if (r === 'ok') return null;
      if (r === 'limit') return errorResponse(kind === 'summary'
        ? 'Für diesen Anruf gibt es schon eine Zusammenfassung.'
        : 'Für diesen Anruf ist die Mitschrift voll.', 429);
      if (r === 'window') return errorResponse(kind === 'summary'
        ? 'Die Zusammenfassung geht nur kurz nach dem Anruf.'
        : 'Nur während des Gesprächs möglich.', 403);
      return errorResponse('Nur in einem Gespräch zu zweit möglich.', 403);
    };

    if (path === '/api/call/transcribe') {
      if (call.status !== 'active') return errorResponse('Der Anruf ist vorbei.', 409);
      const audio = body?.audio;
      if (!isBase64(audio)) return errorResponse('Kein Ton.', 400);
      if (audio.length > AUDIO_MAX_B64) return errorResponse('Das Stück ist zu groß.', 413);
      if (await limited(env, `tr:${me}`)) return errorResponse(AI_FREE_BUSY, 429);
      const refused = await take('piece', PIECES_PER_CALL);
      if (refused) return refused;
      try {
        const res = await env.AI.run(WHISPER_MODEL, { audio, language: 'de', vad_filter: true });
        const text = String(res?.text || '').replace(/\s+/g, ' ').trim().slice(0, 2000);
        return jsonResponse({ text });
      } catch (e) {
        return errorResponse(AI_FREE_BUSY, isQuotaError(e) ? 429 : 503);
      }
    }

    // /api/call/summary
    const transcript = String(body?.transcript || '').trim();
    if (!transcript) return errorResponse('Im Gespräch wurde nichts erkannt.', 400);
    if (transcript.length > TRANSCRIPT_MAX) return errorResponse('Das Gespräch ist zu lang für eine Zusammenfassung.', 413);
    if (call.status !== 'ended') return errorResponse('Die Zusammenfassung geht erst nach dem Anruf.', 403);
    if (await limited(env, `sum:${me}`)) return errorResponse(AI_FREE_BUSY, 429);
    const refused = await take('summary', SUMMARIES_PER_CALL);
    if (refused) return refused;
    const messages = [
      { role: 'system', content: SUMMARY_PROMPT },
      { role: 'user', content: `Mitschrift:\n${transcript}` },
    ];
    let quota = false;
    for (const model of SUMMARY_MODELS) {
      try {
        const res = await env.AI.run(model, { messages, max_tokens: 700, temperature: 0.3 });
        const summary = extractAiText(res).trim();
        if (summary) return jsonResponse({ summary: summary.slice(0, 4000) });
      } catch (e) {
        quota = quota || isQuotaError(e);
      }
    }
    return errorResponse(AI_FREE_BUSY, quota ? 429 : 503);
  } catch (_) {
    return errorResponse(BUSY, 503);
  }
}
