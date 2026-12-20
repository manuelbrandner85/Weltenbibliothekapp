import { requireAdmin } from '../../lib/auth.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { storeNotice } from '../../lib/notices.js';
import { SUPABASE_URL, jsonResponse } from '../../lib/http.js';
import { handleAdminBlockChange } from './block-change.js';
import { handleAdminConfig } from './config.js';
import { handleAdminContent } from './content.js';
import { handleAdminDashboard } from './dashboard.js';
import { handleAdminGodmode } from './godmode.js';
import { handleAdminGuilds } from './guilds.js';
import { handleAdminKarten } from './karten.js';
import { handleAdminMisc } from './misc.js';
import { handleAdminPodcast } from './podcast.js';
import { handleAdminModuleWorkshop } from './module-workshop.js';
import { handleAdminTools } from './tools.js';
import { handleAdminUserActions } from './user-actions.js';
import { handleAdminUserRestrictions } from './user-restrictions.js';
import { handleAdminUsers } from './users.js';
import { handleAdminUpdates } from './updates.js';
import { handleAdminAppErrors } from './app_errors.js';
import { handleAdminVideos } from './videos.js';

/**
 * Answer for an admin path no route group handled. Earlier this returned
 * {success:true} for any POST, so a mistyped path looked like a working
 * button. Now it is an honest 404 with a plain German message.
 */
export function unknownAdminRoute(method, path) {
  console.log('[ADMIN_UNKNOWN]', method, path);
  return jsonResponse({
    success: false,
    error: 'Diese Admin-Funktion gibt es auf dem Server nicht.',
    code: 'admin_route_unknown',
  }, 404);
}

// Body of the `if (path.startsWith('/api/admin/'))` block from api-worker.js.
// Auth prelude and shared locals stay here; route groups are dispatched in
// their original order.
export async function handleAdminRoutes(request, env, ctx, url, path, method) {
      // AUDIT-FIX A1: Auth-Bypass geschlossen. Jeder /api/admin/*-Call muss
      // X-Admin-Username + X-Admin-Token mitschicken, der HMAC wird vom
      // Worker gegen env.ADMIN_AUTH_SECRET verifiziert UND die Rolle wird
      // live aus profiles.role gelesen (kein Token-Trust). Bei Demotion
      // wirkt der Entzug sofort beim naechsten Request.
      //
      // Ausnahmen (oeffentliche admin-readonly Endpoints):
      //   /api/admin/audit/recent  -- Mod-Audit-Read, separater Gate unten
      //   /api/admin/dashboard     -- nur Stats, separater Gate unten
      // Diese fragen weiter unten explizit nochmal nach.
      const callerCheck = await requireAdmin(request, env);
      if (callerCheck.response) return callerCheck.response;
      const caller = callerCheck.caller;

      const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
      const svcHeaders = {
        'Content-Type': 'application/json',
        'apikey': svcKey,
        'Authorization': `Bearer ${svcKey}`,
      };

      {
        const _r = await handleAdminUpdates(request, env, ctx, url, path, method, caller, svcKey, svcHeaders);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminAppErrors(request, env, ctx, url, path, method, caller, svcKey, svcHeaders);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminGodmode(request, env, ctx, url, path, method, caller, svcKey, svcHeaders);
        if (_r !== NO_MATCH) return _r;
      }

      // Helper: Notification in beiden Tabellen speichern (In-App + FCM-Queue)
      // v96: InvisibleAuth-tauglich. Wenn userId mit 'user_' beginnt, ist
      // es eine InvisibleAuth-ID -> wir setzen legacy_user_id statt
      // user_id (UUID). Sonst normal UUID-Pfad.
      const pushNotif = (userId, type, title, body, data = {}) => (svcKey
        ? storeNotice(svcHeaders, userId, type, title, body, data)
        : Promise.resolve({ inApp: false, push: false }));
      {
        const _r = await handleAdminDashboard(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminBlockChange(request, env, url, path, method, caller, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminGuilds(request, path, method, caller, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminKarten(request, env, ctx, url, path, method, caller, svcKey, svcHeaders);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminPodcast(request, env, ctx, url, path, method, caller, svcKey, svcHeaders);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminVideos(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminContent(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminUsers(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminConfig(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminUserActions(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminUserRestrictions(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminModuleWorkshop(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminTools(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      {
        const _r = await handleAdminMisc(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif);
        if (_r !== NO_MATCH) return _r;
      }

      return unknownAdminRoute(method, path);
}
