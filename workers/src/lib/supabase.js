import { SUPABASE_URL, jsonResponse } from './http.js';


// Supabase-Proxy mit optionalem Auth-Token
export async function proxyToSupabase(request, env, path, method, body, userToken, cacheSeconds = 0) {
  const anonKey = env.SUPABASE_ANON_KEY || '';
  const authHeader = userToken
    ? `Bearer ${userToken}`
    : (request.headers.get('Authorization') || `Bearer ${anonKey}`);

  const url = `${SUPABASE_URL}${path}`;
  const res = await fetch(url, {
    method: method || request.method,
    headers: {
      'Content-Type': 'application/json',
      'apikey': anonKey,
      'Authorization': authHeader,
      'Prefer': request.headers.get('Prefer') || '',
    },
    body: body ? JSON.stringify(body) : (method === 'GET' ? undefined : request.body),
  });

  const data = await res.json().catch(() => ({}));
  return jsonResponse(data, res.status, cacheSeconds);
}

// Supabase-Zählabfrage
export async function countFromSupabase(env, table, filters = '') {
  const anonKey = env.SUPABASE_ANON_KEY || '';
  const path = `/rest/v1/${table}?select=id${filters}&limit=1000`;
  const res = await fetch(`${SUPABASE_URL}${path}`, {
    method: 'GET',
    headers: {
      'apikey': anonKey,
      'Authorization': `Bearer ${anonKey}`,
      'Prefer': 'count=exact',
    },
  });
  const contentRange = res.headers.get('Content-Range') || '0-0/0';
  const total = parseInt(contentRange.split('/')[1] || '0', 10);
  return isNaN(total) ? 0 : total;
}
