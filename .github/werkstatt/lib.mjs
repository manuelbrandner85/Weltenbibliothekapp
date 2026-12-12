// Shared helpers for the Werkstatt build workflow (claude_werkstatt.yml).
// Plain Node 20, no packages. Tokens come from the environment only.

const SUPA = process.env.SUPABASE_URL_FB || 'https://adtviduaftdquvfjpojb.supabase.co';
const KEY = process.env.SUPABASE_SERVICE_ROLE_KEY || '';
const PAT = process.env.GH_PAT || '';
export const REPO = process.env.GITHUB_REPOSITORY || 'manuelbrandner85/Weltenbibliothekapp';
export const ISSUE = Number(process.env.ISSUE_NUMBER || 0);

const supaHeaders = () => ({
  apikey: KEY,
  Authorization: `Bearer ${KEY}`,
  'Content-Type': 'application/json',
});

/** PATCH the godmode_requests row of this issue. Never throws. */
export async function setRow(patch) {
  if (!KEY || !ISSUE) return;
  try {
    const r = await fetch(`${SUPA}/rest/v1/godmode_requests?issue_number=eq.${ISSUE}`, {
      method: 'PATCH',
      headers: { ...supaHeaders(), Prefer: 'return=minimal' },
      body: JSON.stringify(patch),
    });
    if (!r.ok) console.log(`setRow HTTP ${r.status}: ${(await r.text()).slice(0, 200)}`);
  } catch (e) {
    console.log(`setRow: ${e.message}`);
  }
}

export async function getRow() {
  if (!KEY || !ISSUE) return null;
  try {
    const r = await fetch(
      `${SUPA}/rest/v1/godmode_requests?issue_number=eq.${ISSUE}&select=*&limit=1`,
      { headers: supaHeaders() });
    const a = r.ok ? await r.json() : [];
    return Array.isArray(a) && a.length ? a[0] : null;
  } catch (_) {
    return null;
  }
}

export async function getRules() {
  if (!KEY) return [];
  try {
    const r = await fetch(`${SUPA}/rest/v1/werkstatt_rules?select=rule&order=created_at.asc`,
      { headers: supaHeaders() });
    const a = r.ok ? await r.json() : [];
    return Array.isArray(a) ? a.map((x) => String(x.rule || '')).filter(Boolean) : [];
  } catch (_) {
    return [];
  }
}

/** Download a private file from the werkstatt bucket. Returns a Buffer or null. */
export async function download(path) {
  if (!KEY || !/^[A-Za-z0-9/_.-]+$/.test(path) || path.includes('..')) return null;
  try {
    const r = await fetch(`${SUPA}/storage/v1/object/werkstatt/${path}`, { headers: supaHeaders() });
    return r.ok ? Buffer.from(await r.arrayBuffer()) : null;
  } catch (_) {
    return null;
  }
}

export async function upload(path, buf, mime) {
  if (!KEY) return false;
  try {
    const r = await fetch(`${SUPA}/storage/v1/object/werkstatt/${path}`, {
      method: 'POST',
      headers: { apikey: KEY, Authorization: `Bearer ${KEY}`, 'Content-Type': mime, 'x-upsert': 'true' },
      body: buf,
    });
    if (!r.ok) console.log(`upload ${path} HTTP ${r.status}`);
    return r.ok;
  } catch (e) {
    console.log(`upload ${path}: ${e.message}`);
    return false;
  }
}

export async function gh(method, path, body) {
  const r = await fetch(`https://api.github.com${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${PAT}`,
      Accept: 'application/vnd.github+json',
      'Content-Type': 'application/json',
      'User-Agent': 'weltenbibliothek-werkstatt',
      'X-GitHub-Api-Version': '2022-11-28',
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await r.text();
  let data = null;
  try { data = text ? JSON.parse(text) : null; } catch (_) { data = text; }
  if (!r.ok) throw new Error(`GitHub ${method} ${path}: HTTP ${r.status} ${String(text).slice(0, 200)}`);
  return data;
}

export async function comment(body) {
  try {
    await gh('POST', `/repos/${REPO}/issues/${ISSUE}/comments`, { body });
  } catch (e) {
    console.log(`comment: ${e.message}`);
  }
}

/** Keep only plain, short question objects. */
export function cleanQuestions(raw) {
  const list = Array.isArray(raw) ? raw : [];
  return list
    .map((q) => ({
      frage: String((q && (q.frage || q.question)) || '').trim().slice(0, 300),
      vorschlag: String((q && (q.vorschlag || q.suggestion)) || '').trim().slice(0, 300),
    }))
    .filter((q) => q.frage)
    .slice(0, 6);
}
