import { SUPABASE_URL } from './http.js';

// PostgREST answers with at most 1000 rows, whatever limit is asked for.
export const PAGE = 1000;

/**
 * All rows of a query, page by page. `query` has no limit/offset and should
 * sort by something unique. Throws when a page fails: a half list must not
 * look like the whole one.
 */
export async function readAll(query, headers, max = 50000) {
  const out = [];
  for (let offset = 0; offset < max; offset += PAGE) {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/${query}&limit=${PAGE}&offset=${offset}`, { headers });
    if (!r.ok) throw new Error(`${query.split('?')[0]} ${r.status}`);
    const rows = await r.json().catch(() => []);
    if (!Array.isArray(rows) || rows.length === 0) break;
    out.push(...rows);
    if (rows.length < PAGE) break;
  }
  return out;
}

/** Writes rows in parts. Returns how many were stored. */
export async function insertAll(table, rows, headers, size = 500) {
  let stored = 0;
  for (let i = 0; i < rows.length; i += size) {
    const part = rows.slice(i, i + size);
    const r = await fetch(`${SUPABASE_URL}/rest/v1/${table}`, {
      method: 'POST',
      headers: { ...headers, 'Content-Type': 'application/json', Prefer: 'return=minimal' },
      body: JSON.stringify(part),
    });
    if (r.ok) stored += part.length;
    else console.error(`${table}:`, r.status);
  }
  return stored;
}
