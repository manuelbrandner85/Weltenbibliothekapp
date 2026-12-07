import { logIdentityTelemetry } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { jsonResponse } from '../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleCoreRoutes(request, env, ctx, url, path, method) {

    // ── Invite-Deep-Link: GET /join?room=...&world=... ────────
    // Serves an HTML page that immediately redirects to the custom-scheme
    // deep link. Because HTTPS URLs are clickable in WhatsApp/SMS while
    // "weltenbibliothek://" scheme links are not.
    if (path === '/join' && method === 'GET') {
      const room = (url.searchParams.get('room') || '').trim();
      const world = (url.searchParams.get('world') || 'materie').trim();
      const worldLabel = { materie: 'Materie', energie: 'Energie', vorhang: 'Vorhang', ursprung: 'Ursprung' }[world] || 'Weltenbibliothek';
      if (!room) {
        return new Response('Fehlender Parameter: room', { status: 400 });
      }
      const deepLink = `weltenbibliothek://live?room=${encodeURIComponent(room)}&world=${encodeURIComponent(world)}`;
      const html = `<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Weltenbibliothek - Live-Call</title>
  <style>
    body{margin:0;background:#0a0a14;color:#eee;font-family:system-ui,sans-serif;display:flex;flex-direction:column;align-items:center;justify-content:center;min-height:100vh;text-align:center;padding:24px}
    h1{color:#c084fc;font-size:1.5rem;margin-bottom:.5rem}
    p{color:#aaa;margin:.5rem 0}
    a.btn{display:inline-block;margin-top:1.5rem;padding:14px 32px;border-radius:14px;background:#7c3aed;color:#fff;font-size:1rem;font-weight:600;text-decoration:none}
    .room{color:#e2e8f0;font-weight:600}
  </style>
  <script>
    setTimeout(function(){window.location.href="${deepLink}";},400);
  </script>
</head>
<body>
  <h1>Weltenbibliothek</h1>
  <p>Du wurdest in einen Live-Call eingeladen!</p>
  <p>Welt: <span class="room">${worldLabel}</span></p>
  <p>Raum: <span class="room">${room}</span></p>
  <a class="btn" href="${deepLink}">App oeffnen &amp; beitreten</a>
  <p style="margin-top:2rem;font-size:.8rem;color:#666">Noch keine App? Bitte nach dem Download-Link fragen.</p>
</body>
</html>`;
      return new Response(html, {
        headers: { 'Content-Type': 'text/html;charset=utf-8', 'Cache-Control': 'no-store' },
      });
    }

    // AUTH-REFACTOR Phase 2 (additiv): nicht-blockierende Identity-Telemetrie.
    // Misst Impersonation-Versuche via verifiziertem Anon-JWT (ES256 gegen das
    // oeffentliche JWKS -- kein Secret noetig), ohne irgendetwas zu erzwingen.
    try { ctx.waitUntil(logIdentityTelemetry(request, env)); } catch (_) { /* best-effort */ }

    // ── Error Report (Client-Side) ────────────────────────────
    // Akzeptiert FlutterErrorDetails-aehnliche Payloads vom Client
    // und schreibt sie in Supabase Tabelle 'client_errors'. Best-effort.
    if (path === '/api/error-report' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const payload = {
          error: String(body.error || '').slice(0, 4000),
          library: String(body.library || '').slice(0, 200),
          stack: String(body.stack || '').slice(0, 8000),
          context: String(body.context || '').slice(0, 1000),
          platform: String(body.platform || '').slice(0, 50),
          client_timestamp: body.timestamp || null,
          received_at: new Date().toISOString(),
        };
        // Fire-and-forget Insert -- bei fehlender Tabelle ignorieren
        await fetch(`${env.SUPABASE_URL}/rest/v1/client_errors`, {
          method: 'POST',
          headers: {
            apikey: env.SUPABASE_SERVICE_ROLE_KEY,
            Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
            'Content-Type': 'application/json',
            Prefer: 'return=minimal',
          },
          body: JSON.stringify(payload),
        }).catch(() => {});
        return jsonResponse({ ok: true });
      } catch (e) {
        return jsonResponse({ ok: false, error: String(e) }, 200);
      }
    }

    // ── Health Check ──────────────────────────────────────────
    if (path === '/' || path === '/health') {
      return jsonResponse({
        status: 'ok',
        service: 'Weltenbibliothek API Worker',
        version: '3.0.0',
        timestamp: new Date().toISOString(),
        endpoints: [
          '/recherche', '/api/articles', '/api/chat/messages',
          '/voice/rooms', '/api/tools/*', '/api/push/*',
          '/api/statistics', '/api/admin/*', '/api/profile/*',
          '/api/sync/*', '/api/ai/*', '/api/community/*',
          '/auth/*', '/errors/report', '/api/media/upload',
        ],
      });
    }
    return NO_MATCH;
}
