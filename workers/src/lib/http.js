
export const SUPABASE_URL = 'https://adtviduaftdquvfjpojb.supabase.co';
export const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, apikey, Prefer, X-Supabase-Auth, X-Supabase-Token, X-User-ID, X-Username, X-Device-ID, X-World, X-Role, X-Admin-ID, X-Admin-Token, X-Admin-Username',
  'Access-Control-Max-Age': '86400',
  'Content-Type': 'application/json',
};

export function jsonResponse(data, status = 200, cacheSeconds = 0) {
  // v5.44.2: optionaler Edge-Cache via Cache-Control: s-maxage.
  // s-maxage = nur CF-Edge cached (Browser cached nicht), perfekt fuer
  // semi-statische Endpunkte wie Artikel-Listen, Room-Listen, Statistiken.
  // Reduziert Worker-Quota-Verbrauch massiv da CF die Antwort 1x serviert
  // statt jedes Mal den Worker auszufuehren.
  const headers = cacheSeconds > 0
    ? { ...CORS_HEADERS, 'Cache-Control': `public, s-maxage=${cacheSeconds}` }
    : CORS_HEADERS;
  return new Response(JSON.stringify(data), {
    status,
    headers,
  });
}

export function errorResponse(message, status = 500, code = null, details = null) {
  // Standardisierte Error-Response für alle Worker-Endpoints.
  //   { error: "...", status: 500, code: "EXTERNAL_API_FAILED", details: {...} }
  // code-Beispiele: MISSING_PARAM, INVALID_PARAM, EXTERNAL_API_FAILED,
  //   RATE_LIMITED, NOT_FOUND, FORBIDDEN, INTERNAL_ERROR, AUTH_FAILED
  const inferredCode = code ?? (
    status === 400 ? 'INVALID_PARAM'
    : status === 401 ? 'AUTH_FAILED'
    : status === 403 ? 'FORBIDDEN'
    : status === 404 ? 'NOT_FOUND'
    : status === 429 ? 'RATE_LIMITED'
    : status >= 500 ? 'INTERNAL_ERROR'
    : 'ERROR'
  );
  const body = { error: message, status, code: inferredCode };
  if (details !== null) body.details = details;
  return jsonResponse(body, status);
}
