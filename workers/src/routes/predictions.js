// Event predictor: admins record what became of a prediction.
//
// POST /api/predictions/outcome
//   Headers: X-Admin-Username + X-Admin-Token (HMAC, see lib/auth.js)
//   Body:    { predictionId, outcome, evidenceText?, evidenceUrl? }
//
// prediction_outcomes is read-only for app users (migration v174); only the
// service role writes it, so the decision goes through this route. Whether a
// prediction came true is a judgement about the real world, so there is no
// automatic job: an admin decides and names the evidence.

import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { requireAdmin } from '../lib/auth.js';
import { readBounded } from './vorhang_detector.js';

export const OUTCOMES = new Set(['eingetreten', 'nicht_eingetreten', 'teilweise', 'offen']);
const ID_RE = /^[a-z0-9][a-z0-9-]{1,79}$/;

/// Checks and normalises the request body. Returns { row } or { error }.
export function parseOutcomeBody(body, who, now = new Date()) {
  if (!body || typeof body !== 'object') return { error: 'Ungültige Anfrage' };
  const id = typeof body.predictionId === 'string' ? body.predictionId.trim() : '';
  if (!ID_RE.test(id)) return { error: 'predictionId fehlt oder ist ungültig' };
  const outcome = typeof body.outcome === 'string' ? body.outcome : '';
  if (!OUTCOMES.has(outcome)) return { error: 'outcome ist ungültig' };
  const text = typeof body.evidenceText === 'string' ? body.evidenceText.trim() : '';
  if (text.length > 1000) return { error: 'Begründung ist zu lang (höchstens 1000 Zeichen)' };
  const url = typeof body.evidenceUrl === 'string' ? body.evidenceUrl.trim() : '';
  if (url) {
    let parsed;
    try {
      parsed = new URL(url);
    } catch (_) {
      return { error: 'Quelle ist keine gültige Adresse' };
    }
    if (!['http:', 'https:'].includes(parsed.protocol) || url.length > 500) {
      return { error: 'Quelle muss mit http:// oder https:// beginnen' };
    }
  }
  // A real verdict needs a reason; "offen" just reopens the prediction.
  if (outcome !== 'offen' && !text && !url) {
    return { error: 'Bitte nenne eine Begründung oder eine Quelle' };
  }
  const iso = now.toISOString();
  return {
    row: {
      prediction_id: id,
      outcome,
      evidence_text: text || null,
      evidence_url: url || null,
      verified_at: outcome === 'offen' ? null : iso,
      verified_by: String(who || 'admin').slice(0, 80),
      updated_at: iso,
    },
  };
}

async function handleOutcome(request, env) {
  const { caller, response } = await requireAdmin(request, env, { needHighPrivilege: true });
  if (response) return response;
  let body;
  try {
    body = JSON.parse(await readBounded(request, 4096));
  } catch (_) {
    return errorResponse('Ungültige Anfrage', 400);
  }
  const { row, error } = parseOutcomeBody(body, caller.username || caller.userId);
  if (error) return errorResponse(error, 400);
  const key = env.SUPABASE_SERVICE_ROLE_KEY || '';
  if (!key || !env.SUPABASE_URL) return errorResponse('Datenbank nicht konfiguriert', 503);
  try {
    const r = await fetch(`${env.SUPABASE_URL}/rest/v1/prediction_outcomes?on_conflict=prediction_id`, {
      method: 'POST',
      headers: {
        apikey: key,
        Authorization: `Bearer ${key}`,
        'Content-Type': 'application/json',
        Prefer: 'resolution=merge-duplicates,return=representation',
      },
      body: JSON.stringify(row),
      signal: AbortSignal.timeout(10000),
    });
    if (!r.ok) {
      console.error('prediction outcome save', r.status, await r.text().catch(() => ''));
      return errorResponse('Die Entscheidung konnte nicht gespeichert werden.', 503);
    }
    const saved = await r.json().catch(() => []);
    return jsonResponse({ ok: true, outcome: Array.isArray(saved) ? saved[0] ?? row : row });
  } catch (e) {
    console.error('prediction outcome save', e);
    return errorResponse('Die Entscheidung konnte nicht gespeichert werden.', 503);
  }
}

export async function handlePredictionRoutes(request, env, ctx, url, path, method) {
  if (path !== '/api/predictions/outcome') return NO_MATCH;
  if (method !== 'POST') return errorResponse('Nur POST', 405);
  return handleOutcome(request, env);
}
