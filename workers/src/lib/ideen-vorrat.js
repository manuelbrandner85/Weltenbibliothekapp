// Suggestions written by Claude, who knows the whole code. Claude needs some
// minutes for them, so they are kept in stock: "Generieren" takes from it, and
// when it runs low a Werkstatt run (label werkstatt-ideen) fills it up again.
import { SUPABASE_URL } from './http.js';
import { ghApi, ghConfig, triggerRun } from '../routes/admin/werkstatt.js';
import { ohneBekannte } from './vorschlaege.js';

const MERKER = 'ki/ideen-lauf.json';
const ABSTAND = 6 * 3600_000;

/** Up to [n] unseen ideas, mixed over the worlds. They count as shown. */
export async function nimmIdeen(svcHeaders, { world = '', bekannt = [], n = 5 } = {}) {
  const basis = `${SUPABASE_URL}/rest/v1/werkstatt_ideen`;
  const r = await fetch(`${basis}?gezeigt_at=is.null${world ? `&world=eq.${world}` : ''}&order=id.desc&limit=40`, { headers: svcHeaders, signal: AbortSignal.timeout(6000) }).catch(() => null);
  const alle = r?.ok ? await r.json().catch(() => []) : [];
  if (!Array.isArray(alle) || !alle.length) return { ideen: [], rest: 0 };
  const frisch = ohneBekannte(alle, bekannt);
  const jeWelt = {};
  const rang = new Map(frisch.map((s) => [s, (jeWelt[s.world] = (jeWelt[s.world] || 0) + 1)]));
  const wahl = [...frisch].sort((a, b) => rang.get(a) - rang.get(b)).slice(0, n);
  // Known ones leave the stock together with the shown ones.
  const weg = [...wahl, ...alle.filter((s) => !frisch.includes(s))].map((s) => Number(s.id)).filter(Number.isFinite);
  await fetch(`${basis}?id=in.(${weg.join(',')})`, {
    method: 'PATCH', headers: { ...svcHeaders, Prefer: 'return=minimal' }, body: JSON.stringify({ gezeigt_at: new Date().toISOString() }),
  }).catch(() => null);
  return {
    ideen: wahl.map(({ type, category, title, description, reason, impact, effort }) => ({ type, category, title, description, reason, impact, effort })),
    rest: frisch.length - wahl.length,
  };
}

/** Lets Claude write new ideas, at most every six hours. True when started. */
export async function fuelleVorrat(env) {
  const { repo, pat } = ghConfig(env);
  if (!pat || !env.R2_BUCKET) return false;
  let m = {};
  try { m = (await (await env.R2_BUCKET.get(MERKER))?.json()) || {}; } catch (_) { /* first time */ }
  if (Date.now() - (m.zeit || 0) < ABSTAND) return false;
  const merke = () => env.R2_BUCKET.put(MERKER, JSON.stringify(m));
  m.zeit = Date.now();
  await merke(); // before the start, so two taps do not start two runs
  if (!m.issue) {
    const i = await ghApi(pat, 'POST', `/repos/${repo}/issues`, {
      title: '[Werkstatt] Vorrat an Vorschlägen',
      body: 'Über diesen Eintrag füllt die Werkstatt ihren Vorrat an Vorschlägen auf. Bitte nicht löschen.',
    });
    if (!i.ok) return false;
    m.issue = i.data.number;
    await merke();
    await ghApi(pat, 'PATCH', `/repos/${repo}/issues/${m.issue}`, { state: 'closed' });
  }
  return triggerRun(pat, repo, m.issue, 'ideen');
}
