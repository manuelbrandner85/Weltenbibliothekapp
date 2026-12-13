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

async function rest(method, path, body, prefer = 'return=minimal') {
  const r = await fetch(`${SUPA}/rest/v1/${path}`, {
    method, headers: { ...supaHeaders(), Prefer: prefer },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(20_000),
  });
  if (!r.ok) throw new Error(`${method} ${path.split('?')[0]} HTTP ${r.status}`);
  return prefer.includes('representation') || method === 'GET' ? r.json() : null;
}

let rowId = '';
async function id() {
  if (!rowId) rowId = (await getRow())?.id || '';
  return rowId;
}

/** One line of the live diary in the app. Never throws, never logs the text. */
export function melde(kind, text, detail = '') {
  if (text) kette = kette.then(() => schreibeZeile(kind, text, detail));
  return kette;
}

let kette = Promise.resolve(); // keeps the lines in order

async function schreibeZeile(kind, text, detail) {
  try {
    const request_id = await id();
    if (request_id) await rest('POST', 'werkstatt_events', { request_id, kind, text: text.slice(0, 2400), detail: detail.slice(0, 300) || null });
  } catch (e) {
    console.log(`melde: ${e.message}`);
  }
}

/** What the admin wrote and Claude has not read yet ('nachricht' or 'frage'). */
export async function ungelesen(kind) {
  try {
    const request_id = await id();
    if (!request_id) return [];
    return await rest('GET', `werkstatt_events?request_id=eq.${request_id}&kind=eq.${kind}&gelesen_at=is.null&order=id.asc&select=id,text&limit=20`);
  } catch (e) {
    console.log(`ungelesen: ${e.message}`);
    return [];
  }
}

export async function alsGelesen(ids) {
  if (!ids.length) return;
  try {
    await rest('PATCH', `werkstatt_events?id=in.(${ids.join(',')})`, { gelesen_at: new Date().toISOString() });
  } catch (e) {
    console.log(`gelesen: ${e.message}`);
  }
}

/** Message on the phone of the root admins (queue is sent every 5 minutes). */
export async function handy(title, body) {
  if (!KEY) return;
  try {
    const admins = await rest('GET', 'profiles?role=in.(root_admin,root-admin)&select=id&limit=10');
    const data = { type: 'werkstatt', request_id: await id() };
    for (const a of admins) {
      await rest('POST', 'notifications', { user_id: a.id, type: 'admin_alert', title, body, data }).catch(() => {});
      await rest('POST', 'notification_queue', { user_id: a.id, title, body, data, status: 'pending' });
    }
  } catch (e) {
    console.log(`handy: ${e.message}`);
  }
}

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

/** Titles of everything ordered so far, so ideas do not repeat it. */
export async function bekannteTitel() {
  try {
    const listen = await Promise.all(['godmode_requests', 'werkstatt_ideen'].map((t) => rest('GET', `${t}?select=title&order=created_at.desc&limit=80`)));
    return listen.flat().map((r) => String(r.title || '')).filter(Boolean);
  } catch (e) {
    console.log(`titel: ${e.message}`);
    return [];
  }
}

export const neueIdeen = (liste) => rest('POST', 'werkstatt_ideen', liste);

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
  const r = await fetch(`${process.env.GITHUB_API_URL || 'https://api.github.com'}${path}`, {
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
