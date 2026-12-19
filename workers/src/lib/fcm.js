// ───────────────────────────────────────────────────────────────

export function base64UrlEncode(data) {
  let str;
  if (data instanceof ArrayBuffer) {
    str = btoa(String.fromCharCode(...new Uint8Array(data)));
  } else if (typeof data === 'string') {
    str = btoa(data);
  } else {
    str = btoa(String.fromCharCode(...new Uint8Array(data)));
  }
  return str.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
}

export function pemToArrayBuffer(pem) {
  const b64 = String(pem)
    // 2026-06-07 ROBUSTHEIT: literal \n / \r (Backslash+Buchstabe, zwei
    // Zeichen) entfernen. Haeufigster FCM-in-Worker-Bug: der private_key
    // im Secret enthaelt escaped Newlines (z.B. weil das JSON doppelt
    // ge-stringified oder via Editor eingefuegt wurde). Ohne das bleibt
    // "\n" im Base64 stehen und atob wirft InvalidCharacterError.
    .replace(/\\r\\n/g, '')
    .replace(/\\n/g, '')
    .replace(/\\r/g, '')
    .replace(/-----BEGIN [^-]+-----/g, '')
    .replace(/-----END [^-]+-----/g, '')
    .replace(/\s+/g, '');
  const raw = atob(b64);
  const buf = new ArrayBuffer(raw.length);
  const view = new Uint8Array(buf);
  for (let i = 0; i < raw.length; i++) view[i] = raw.charCodeAt(i);
  return buf;
}

export async function getFcmAccessToken(env) {
  let raw = env.FCM_SERVICE_ACCOUNT;
  if (!raw) return null;
  let sa;
  try {
    if (typeof raw === 'string') {
      // 2026-06-07 ROBUSTHEIT: umschliessende Quotes + Whitespace trimmen
      // (z.B. wenn das Secret versehentlich mit Anfuehrungszeichen oder
      // fuehrendem Newline gespeichert wurde).
      raw = raw.trim();
      if ((raw.startsWith('"') && raw.endsWith('"')) ||
          (raw.startsWith("'") && raw.endsWith("'"))) {
        raw = raw.slice(1, -1);
      }
      sa = JSON.parse(raw);
      // Doppelt-kodiertes JSON (JSON.parse liefert nochmal einen String).
      if (typeof sa === 'string') sa = JSON.parse(sa);
    } else {
      sa = raw;
    }
  } catch (e) {
    throw new Error(`FCM_SERVICE_ACCOUNT ist kein gültiges JSON: ${e.message}`);
  }
  if (!sa || !sa.client_email || !sa.private_key || !sa.project_id) {
    throw new Error('FCM_SERVICE_ACCOUNT fehlt client_email/private_key/project_id');
  }
  const now = Math.floor(Date.now() / 1000);
  const header = { alg: 'RS256', typ: 'JWT' };
  const claim = {
    iss: sa.client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    exp: now + 3600,
    iat: now,
  };
  const encHeader = base64UrlEncode(JSON.stringify(header));
  const encClaim = base64UrlEncode(JSON.stringify(claim));
  const toSign = `${encHeader}.${encClaim}`;

  const keyBuf = pemToArrayBuffer(sa.private_key);
  const key = await crypto.subtle.importKey(
    'pkcs8',
    keyBuf,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign']
  );
  const sigBuf = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(toSign)
  );
  const jwt = `${toSign}.${base64UrlEncode(sigBuf)}`;

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }).toString(),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.access_token) {
    throw new Error(`FCM OAuth-Token-Fehler: ${res.status} ${JSON.stringify(data)}`);
  }
  return { accessToken: data.access_token, projectId: sa.project_id };
}

export async function sendFcmMessage(accessToken, projectId, token, title, body, data) {
  const payload = {
    message: {
      token,
      notification: { title, body },
      data: Object.fromEntries(
        Object.entries(data || {}).map(([k, v]) => [k, String(v)])
      ),
      android: {
        priority: 'high',
        notification: { channel_id: 'weltenbibliothek_push', sound: 'default' },
      },
      apns: {
        payload: { aps: { sound: 'default', 'content-available': 1 } },
      },
    },
  };
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
    {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    }
  );
  const respText = await res.text();
  return { ok: res.ok, status: res.status, body: respText };
}

/// Data-only message with high priority: the app itself shows the ringing
/// screen (also when it is closed). [ttlSeconds] keeps a late message from
/// ringing after the call is over.
export async function sendFcmData(accessToken, projectId, token, data, ttlSeconds = 40) {
  const payload = {
    message: {
      token,
      data: Object.fromEntries(
        Object.entries(data || {}).map(([k, v]) => [k, String(v ?? '')])
      ),
      android: { priority: 'high', ttl: `${Math.max(1, Math.trunc(ttlSeconds))}s` },
    },
  };
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
    {
      method: 'POST',
      headers: { 'Authorization': `Bearer ${accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    }
  );
  return { ok: res.ok, status: res.status };
}
