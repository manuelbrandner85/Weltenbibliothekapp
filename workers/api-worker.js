/**
 * Weltenbibliothek API Worker v3.0
 * URL: https://weltenbibliothek-api.brandy13062.workers.dev
 *
 * Vollständige Endpoint-Abdeckung für alle Flutter-Services.
 *
 * Endpoints:
 *   GET  /                          → Health check
 *   POST /recherche                 → KI-Recherche (OpenClaw)
 *   GET  /api/articles              → Artikel (Supabase)
 *   GET/POST /api/chat/messages     → Chat-Nachrichten
 *   GET  /voice/rooms               → Voice/Chat-Räume
 *   GET  /api/profile/:world/:user  → Profil
 *   GET  /api/profiles/:world       → Profil-Liste
 *   POST /api/profile/materie       → Materie-Profil speichern
 *   POST /api/profile/energie       → Energie-Profil speichern
 *   GET  /api/sync/*                → Profil-Sync
 *   GET/POST /api/tools/*           → Inline-Tools (Supabase)
 *   GET  /api/push/*                → Push-Notifications (NoOp-friendly)
 *   GET  /api/v2/push/*             → Push v2 (NoOp-friendly)
 *   POST /api/push/register         → Push registrieren
 *   POST /api/push/send             → Push senden
 *   GET  /api/statistics            → Statistiken
 *   GET  /api/ai/*                  → AI-Endpunkte
 *   POST /api/community/*          → Community-Aktionen
 *   POST /auth/*                    → Auth-Endpunkte
 *   GET/POST /api/admin/*           → Admin-Endpunkte
 *   POST /api/avatar/upload         → Avatar-Upload (Supabase Storage)
 *   POST /api/media/upload          → Media-Upload (R2)
 *   POST /api/chat/voice-upload     → Voice-Message-Upload
 *   GET  /api/daily-featured        → Tagesartikel
 *   GET  /api/tags/trending         → Trending Tags
 *   POST /errors/report             → Error-Reporting
 *   GET  /materie/ufos              → UFO-Sichtungen
 *   GET  /api/status/*              → Status-Endpunkte
 *   GET/POST /messages/*            → Message-Reactions/Receipts
 *   POST /api/ai/ask                → Workers AI (Llama 3.1 8B, kein API-Key)
 *   POST /api/ai/auto-tag           → Auto-Tagging
 *   POST /api/ai/recommendations    → Empfehlungen
 *   POST /api/ai/suggestions        → AI-Vorschläge
 *   POST /api/rabbit-hole/*         → Rabbit-Hole-Recherche
 *   GET/POST /api/recherche-tief/*  → Tiefer graben (Belege, Widersprueche, Geldgeber, Video, Live-Rueckblick)
 *   GET  /go/* | /out               → Short-URL-Redirect
 *   GET/POST /api/wissen/*          → Gedaechtnis der Bibliothek (src/routes/wissen.js)
 *   GET/POST /api/private/*         → Private Chat-Raeume (src/routes/private_rooms.js)
 *   GET/POST /api/friends/*, /api/dm/* → Freunde und Direktnachrichten (src/routes/friends.js)
 *   GET /api/chat/link-preview      → Link-Vorschau mit SSRF-Schutz (src/lib/link-preview.js)
 */

// Module layout (bundled by wrangler/esbuild):
//   media.mjs    R2 upload/serve helpers (unchanged; also used by media.test.mjs)
//   src/lib/     shared helpers (http/CORS, auth/HMAC, supabase, push/FCM, AI, ...)
//   src/cron/    scheduled() handler and cron jobs
//   src/routes/  route groups; each returns NO_MATCH when nothing matched, so
//                the order below is the original first-match-wins order.

import { MEDIA_ROUTE, detectType, handleUpload, publicMediaUrl, serveMedia } from './media.mjs';
import { runScheduled } from './src/cron/scheduled.js';
import { areaGate } from './src/lib/area-gate.js';
import { NO_MATCH } from './src/lib/dispatch.js';
import { CORS_HEADERS, errorResponse } from './src/lib/http.js';
import { handleAdminRoutes } from './src/routes/admin/index.js';
import { handleGifRoutes } from './src/routes/gif.js';
import { handleAiRoutes } from './src/routes/ai.js';
import { handleChatRoutes } from './src/routes/chat.js';
import { handleContentRoutes } from './src/routes/content.js';
import { handleCoreRoutes } from './src/routes/core.js';
import { handleGamificationRoutes } from './src/routes/gamification.js';
import { handleIntelRoutes } from './src/routes/intel.js';
import { handleKaninchenbauRoutes } from './src/routes/kaninchenbau.js';
import { handleLivekitRoutes } from './src/routes/livekit.js';
import { handleCallRoutes } from './src/routes/calls.js';
import { handleBlockRoutes } from './src/routes/blocks.js';
import { handleCallExtraRoutes } from './src/routes/call_extras.js';
import { handlePrivateRoomRoutes } from './src/routes/private_rooms.js';
import { handleFriendRoutes } from './src/routes/friends.js';
import { handleUpdateReportRoutes } from './src/routes/update_reports.js';
import { handleUpdateStatusRoutes } from './src/routes/update_status.js';
import { handleSavedRoutes } from './src/routes/saved.js';
import { handleTresorRoutes } from './src/routes/tresor.js';
import { handleTelegramRoutes } from './src/routes/telegram.js';
import { handleMediaRoutes } from './src/routes/media.js';
import { handleMentorRoutes } from './src/routes/mentor.js';
import { handleMiscRoutes } from './src/routes/misc.js';
import { handleNotificationRoutes } from './src/routes/notifications.js';
import { handleOsintToolRoutes, OSINT_TOOL_PATHS } from './src/routes/osint-tools.js';
import { handlePlanetRoutes } from './src/routes/planet.js';
import { handleBotschaftenRoutes } from './src/routes/botschaften.js';
import { handleProfileRoutes } from './src/routes/profile.js';
import { handlePushRoutes } from './src/routes/push.js';
import { handleDeviceRoutes } from './src/routes/devices.js';
import { handleRechercheRoutes } from './src/routes/recherche.js';
import { handleRechercheTiefRoutes } from './src/routes/recherche_tief.js';
import { handleStatisticsRoutes } from './src/routes/statistics.js';
import { handleSymboleRoutes } from './src/routes/symbole.js';
import { handleArchivarRoutes } from './src/routes/archivar.js';
import { handleVorhangDetectorRoutes } from './src/routes/vorhang_detector.js';
import { handleVorhangVerhandlungRoutes } from './src/routes/vorhang_verhandlung.js';
import { handleUrsprungZieleRoutes } from './src/routes/ursprung_ziele.js';
import { handleSpurensucheRoutes } from './src/routes/spurensuche.js';
import { handleWissenRoutes } from './src/routes/wissen.js';
import { handleWeltblickRoutes } from './src/routes/weltblick.js';
import { handleWeltenWissenRoutes } from './src/routes/welten_wissen.js';
import { handlePredictionRoutes } from './src/routes/predictions.js';

/**
 * Last line of defence: an error no route caught becomes a JSON answer with
 * CORS headers instead of a bare Cloudflare error page. Broken JSON in the
 * request body is the caller's mistake (400), everything else is ours (500).
 */
export function unhandledErrorResponse(e) {
  if (e instanceof SyntaxError) {
    return errorResponse('Ungültige Anfrage (JSON).', 400, 'BAD_JSON');
  }
  console.error('unhandled', e?.message || e);
  return errorResponse('Interner Fehler. Bitte gleich noch einmal.', 500, 'INTERNAL');
}

export default {
  // ⏰ Cron-Trigger — ruft den Dispatcher einmal pro Minute auf.
  async scheduled(event, env, ctx) {
    return runScheduled(event, env, ctx);
  },

  async fetch(request, env, ctx) {
    try {
      return await routeRequest(request, env, ctx);
    } catch (e) {
      return unhandledErrorResponse(e);
    }
  },
};

async function routeRequest(request, env, ctx) {
    const url = new URL(request.url);
    const path = url.pathname;
    const method = request.method;

    // CORS preflight
    if (method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    // Areas closed by the admin for this person (src/lib/area-gate.js).
    const closed = await areaGate(request, env, path, method);
    if (closed) return closed;

    {
      const _r = await handleCoreRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleTelegramRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleRechercheRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleRechercheTiefRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleContentRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleChatRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleProfileRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handlePushRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleDeviceRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleBlockRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleCallRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleCallExtraRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // Private chat rooms: only invited members.
    {
      const _r = await handlePrivateRoomRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // Friends and direct chats.
    {
      const _r = await handleFriendRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // Update reports of signed-in accounts (automatic rollout pause).
    {
      const _r = await handleUpdateReportRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleUpdateStatusRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    // Saved things that move along with the account.
    {
      const _r = await handleSavedRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleTresorRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleLivekitRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleStatisticsRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleNotificationRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // ── Admin Benutzer-Aktionen ───────────────────────────────
    if (path.startsWith('/api/admin/')) {
      return handleAdminRoutes(request, env, ctx, url, path, method);
    }

    if (OSINT_TOOL_PATHS.has(path)) {
      const _r = await handleOsintToolRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // GIF search (KLIPY) with the key kept on the server.
    {
      const _r = await handleGifRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleMediaRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleAiRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleVorhangDetectorRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleVorhangVerhandlungRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleWeltenWissenRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handlePredictionRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }
    {
      const _r = await handleSpurensucheRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleKaninchenbauRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // Personal library (7.0 part B): Wikipedia day view, reading companion.
    {
      const _r = await handleWeltblickRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // "Gedaechtnis der Bibliothek": search, questions, terms, bridges.
    {
      const _r = await handleWissenRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleMiscRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleOsintToolRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleMentorRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleGamificationRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    {
      const _r = await handleIntelRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // Own goals in Ursprung: delete one.
    {
      const _r = await handleUrsprungZieleRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // "Lebendiger Planet": species, sky, APOD, natural events, quakes, volcanoes, languages.
    {
      const _r = await handlePlanetRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // The AI archivist: explains a scanned page in German.
    {
      const _r = await handleArchivarRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // Symbol lexicon: live lookup (Wikidata, Wikipedia, Commons).
    {
      const _r = await handleSymboleRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }

    // "Versteckte Botschaften": votes per case.
    {
      const _r = await handleBotschaftenRoutes(request, env, ctx, url, path, method);
      if (_r !== NO_MATCH) return _r;
    }


    // ── 404 ───────────────────────────────────────────────────
    return errorResponse(`Endpoint '${path}' nicht gefunden`, 404);
}
