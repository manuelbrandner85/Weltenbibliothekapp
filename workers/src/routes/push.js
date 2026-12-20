import { logAudit } from '../lib/admin-helpers.js';
import { requireAdmin } from '../lib/auth.js';
import { actorIds, resolveActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { dispatchPushQueue } from '../lib/push.js';
import { getFcmAccessToken } from '../lib/fcm.js';

// Checked at most every ten minutes per isolate, the endpoint is public.
let fcmCheck = { at: 0, ok: false };
async function fcmWorks(env) {
  if (Date.now() - fcmCheck.at > 600000) {
    let ok = false;
    try { ok = !!(await getFcmAccessToken(env)); } catch (e) { console.warn('FCM:', e.message); }
    fcmCheck = { at: Date.now(), ok };
  }
  return fcmCheck.ok;
}

/** Push routes that send to others and therefore need admin auth. */
export function isAdminPushPath(path) {
  return path.endsWith('/test') ||
    path.endsWith('/test-suite') ||
    path.endsWith('/schedule') ||
    path.endsWith('/send-to-user') ||
    path.endsWith('/send-to-topic') ||
    (path.endsWith('/broadcast') && !path.includes('/admin/'));
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handlePushRoutes(request, env, ctx, url, path, method) {

    // ── Push-Notifications (/api/push/* und /api/v2/push/*) ──
    // Real Supabase-backed implementation:
    //   POST /api/push/subscribe   → upsert push_subscriptions row
    //   POST /api/push/unsubscribe → mark subscription inactive
    //   GET  /api/push/pending?user_id=UUID → fetch+mark pending notification_queue rows
    //   POST /api/push/dispatch    → drain notification_queue, mark status (cron-callable)
    // Legacy NoOp paths (/stats, /settings, /send, /schedule, /topics/*, /register) keep
    // returning success so old clients don't break.
    if (path.startsWith('/api/push/') || path.startsWith('/api/v2/push/')) {
      const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const pushAuth = serviceKey
        ? { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` }
        : { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` };

      // Body MUSS hier geparst werden — alle nachfolgenden Push-Handler
      // referenzieren `body?.user_id`, ohne diese Zeile war `body` undefined
      // (oder ReferenceError) und Subscribe/Unsubscribe schlugen fehl.
      const body = (method === 'POST' || method === 'PUT' || method === 'PATCH')
        ? await request.json().catch(() => ({}))
        : {};

      // POST /api/push/subscribe -- the subscription belongs to the verified caller.
      if (method === 'POST' && (path.endsWith('/subscribe') || path.endsWith('/register'))) {
        const actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an, dann klappen Benachrichtigungen.', 401, 'auth_required');
        const userId = actor.profileId || actor.uid;
        const str = (v, n) => (typeof v === 'string' ? v.slice(0, n) : '');
        const fcmToken = str(body?.fcm_token, 4096) || null;
        const row = {
          user_id: userId,
          endpoint: str(body?.endpoint, 2048) || fcmToken || `local-${userId}`,
          p256dh: str(body?.keys?.p256dh, 512),
          auth_key: str(body?.keys?.auth, 512),
          platform: ['android', 'ios', 'web'].includes(body?.platform) ? body.platform : 'android',
          fcm_token: fcmToken,
          device_info: body?.device_info && typeof body.device_info === 'object' ? body.device_info : {},
          is_active: true,
          updated_at: new Date().toISOString(),
        };
        try {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/push_subscriptions?on_conflict=user_id,endpoint`,
            {
              method: 'POST',
              headers: {
                ...pushAuth,
                'Content-Type': 'application/json',
                'Prefer': 'resolution=merge-duplicates,return=representation',
              },
              body: JSON.stringify(row),
            }
          );
          const data = await res.json().catch(() => ({}));
          return jsonResponse({ success: res.ok, subscription: Array.isArray(data) ? data[0] : data }, res.ok ? 201 : 502);
        } catch (e) {
          console.error('push subscribe', e?.message);
          return errorResponse('Benachrichtigungen konnten nicht eingeschaltet werden.', 502);
        }
      }

      // POST /api/push/unsubscribe  oder  DELETE /api/push/unsubscribe/:userId
      // Only the caller's own subscriptions are switched off.
      if ((method === 'POST' && path.endsWith('/unsubscribe')) ||
          (method === 'DELETE' && path.includes('/unsubscribe/'))) {
        const actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an.', 401, 'auth_required');
        const ids = actorIds(actor);
        try {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/push_subscriptions?user_id=in.(${ids.join(',')})`,
            {
              method: 'PATCH',
              headers: { ...pushAuth, 'Content-Type': 'application/json' },
              body: JSON.stringify({ is_active: false, updated_at: new Date().toISOString() }),
            }
          );
          return jsonResponse({ success: res.ok });
        } catch (e) {
          console.error('push unsubscribe', e?.message);
          return errorResponse('Benachrichtigungen konnten nicht ausgeschaltet werden.', 502);
        }
      }

      // GET /api/push/pending -- pending notifications of the verified caller
      // (profile id, token subject or the bound legacy id), only those due now.
      if (method === 'GET' && path.includes('/pending')) {
        const actor = await resolveActor(request, env);
        if (!actor) return jsonResponse({ notifications: [], count: 0 }, 401);
        try {
          const ors = actorIds(actor).map((id) => `user_id.eq.${id}`);
          const legacy = actor.profile?.legacy_user_id;
          if (legacy) ors.push(`legacy_user_id.eq.${encodeURIComponent(JSON.stringify(String(legacy)))}`);
          const nowIso = new Date().toISOString();
          const fetchRes = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue?or=(${ors.join(',')})&status=eq.pending` +
              `&and=(or(scheduled_at.is.null,scheduled_at.lte.${nowIso}))&select=*&order=created_at.asc&limit=50`,
            { headers: pushAuth }
          );
          const rows = await fetchRes.json().catch(() => []);
          const list = Array.isArray(rows) ? rows : [];
          if (list.length > 0 && serviceKey) {
            const ids = list.map(r => r.id);
            await fetch(
              `${SUPABASE_URL}/rest/v1/notification_queue?id=in.(${ids.join(',')})`,
              {
                method: 'PATCH',
                headers: { ...pushAuth, 'Content-Type': 'application/json' },
                body: JSON.stringify({ status: 'sent', processed_at: new Date().toISOString() }),
              }
            );
          }
          return jsonResponse({ notifications: list, count: list.length });
        } catch (e) {
          console.error('push pending', e?.message);
          return jsonResponse({ notifications: [], count: 0 }, 502);
        }
      }

      // POST /api/push/test → legt Test-Notification für user_id in notification_queue
      // Body: { user_id, type?, title?, body? }. Admins only (see below).
      if (method === 'POST' && path.endsWith('/test')) {
        const check = await requireAdmin(request, env);
        if (check.response) return check.response;
        const testReqBody = body; // body was already read above
        const userId = testReqBody?.user_id;
        if (!userId) return errorResponse('user_id required', 400);
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
        const type = testReqBody?.type || 'chat_message';
        const testTitle = testReqBody?.title || '🔔 Test-Benachrichtigung';
        const testBody = testReqBody?.body || `Push-System funktioniert! Typ: ${type} · ${new Date().toLocaleTimeString('de-DE')}`;
        try {
          const ins = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue`,
            {
              method: 'POST',
              headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=representation' },
              body: JSON.stringify({
                user_id: userId,
                title: testTitle,
                body: testBody,
                data: { type, test: true, sent_at: new Date().toISOString() },
                status: 'pending',
              }),
            }
          );
          const row = await ins.json().catch(() => null);
          // Sofort dispatchen damit FCM-Push nicht auf den nächsten Cron wartet
          if (env.AI || serviceKey) {
            try {
              const pushAuth2 = { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
              await dispatchPushQueue(env, pushAuth2);
            } catch (_) {}
          }
          return jsonResponse({ success: ins.ok, queued: true, row: Array.isArray(row) ? row[0] : row });
        } catch (e) {
          return errorResponse(`Test-Push fehlgeschlagen: ${e.message}`);
        }
      }

      // AUDIT-FIX A4: Admin-Push-Endpoints (send-to-user, send-to-topic,
      // broadcast, schedule, test-suite) brauchen Admin-Auth. Vorher konnte
      // jeder mit Worker-URL Massen-Pushes verschicken.
      //
      // Subscribe/Unsubscribe/Register/Token-Update bleiben offen
      // (user-initiated, FCM-Token-Sync).
      let pushCaller = null;
      if (isAdminPushPath(path)) {
        const check = await requireAdmin(request, env);
        if (check.response) return check.response;
        pushCaller = check.caller;
      }

      // POST /api/push/test-suite → sendet alle 18 Test-Push-Notifications
      // serverseitig nacheinander (1s Abstand). App muss NICHT offen sein --
      // der Worker drained jeden Push sofort via FCM, sobald er in der
      // notification_queue ist.
      //
      // Body: { user_id: "<uuid oder user_<ts>_<rand>>" }
      // v103: Push-Test-Suite -- nach erfolgreicher Verifikation entfernbar.
      if (method === 'POST' && path.endsWith('/test-suite')) {
        const suiteBody = body; // body was already read above
        const userId = suiteBody?.user_id;
        if (!userId) return errorResponse('user_id required', 400);
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);

        const tests = [
          { id: '1.1', type: 'materie_breaking', title: '🔥 [TEST 1/18] Materie Breaking News', body: 'Test: Breaking-News-Push aus der Materie-Welt funktioniert!' },
          { id: '1.2', type: 'materie_research', title: '🔍 [TEST 2/18] Neue Recherche', body: 'Test: Recherche-Push aus der Materie-Welt funktioniert!' },
          { id: '1.3', type: 'energie_meditation', title: '🧘 [TEST 3/18] Meditation Update', body: 'Test: Meditations-Push aus der Energie-Welt funktioniert!' },
          { id: '1.4', type: 'energie_astral', title: '✨ [TEST 4/18] Astralreisen Update', body: 'Test: Astralreisen-Push aus der Energie-Welt funktioniert!' },
          { id: '1.5', type: 'daily_wisdom', title: '💡 [TEST 5/18] Tägliche Weisheit', body: 'Test: "Wissen ist der Schlüssel" -- Push funktioniert!' },
          { id: '1.6', type: 'weekly_summary', title: '📊 [TEST 6/18] Wöchentliche Zusammenfassung', body: 'Test: Wochen-Recap-Push funktioniert!' },
          { id: '2.1', type: 'chat_message', title: '💬 [TEST 7/18] Neue Chat-Nachricht', body: 'Test: Chat-Nachricht-Push funktioniert!' },
          { id: '2.2', type: 'chat_mention', title: '📢 [TEST 8/18] Du wurdest erwähnt!', body: 'Test: Mention-Push funktioniert!' },
          { id: '3.1', type: 'achievement', title: '🏆 [TEST 9/18] Achievement freigeschaltet!', body: 'Test: Achievement-Push funktioniert!' },
          { id: '3.2', type: 'level_up', title: '⬆️ [TEST 10/18] LEVEL UP!', body: 'Test: Level-Up-Push funktioniert!' },
          { id: '4.1', type: 'admin_ban', title: '🚫 [TEST 11/18] Account gesperrt', body: 'Test: Ban-Push funktioniert! (Kein echter Ban)' },
          { id: '4.2', type: 'admin_unban', title: '✅ [TEST 12/18] Sperre aufgehoben', body: 'Test: Unban-Push funktioniert!' },
          { id: '4.3', type: 'admin_warning', title: '⚠️ [TEST 13/18] Verwarnung', body: 'Test: Verwarnungs-Push funktioniert! (Kein echter Strike)' },
          { id: '4.4', type: 'admin_mute', title: '🔇 [TEST 14/18] Stummgeschaltet', body: 'Test: Mute-Push funktioniert! (Kein echter Mute)' },
          { id: '4.5', type: 'admin_role_change', title: '🛡️ [TEST 15/18] Rolle geändert', body: 'Test: Rollenwechsel-Push funktioniert! (Keine echte Änderung)' },
          { id: '5.1', type: 'admin_broadcast', title: '📢 [TEST 16/18] Admin-Ankündigung', body: 'Test: Broadcast-Push funktioniert!' },
          { id: '6.1', type: 'admin_xp_grant', title: '⭐ [TEST 17/18] +50 XP erhalten!', body: 'Test: XP-Grant-Push funktioniert! (Keine echten XP)' },
          { id: '8.1', type: 'scheduled_test', title: '⏰ [TEST 18/18] Alle Tests abgeschlossen!', body: 'Test: Scheduled-Push funktioniert! 🎉 Alle 18 Push-Typen getestet!' },
        ];

        // InvisibleAuth-IDs starten mit 'user_' und gehen in legacy_user_id.
        const isLegacy = String(userId).startsWith('user_');
        const idField = isLegacy ? 'legacy_user_id' : 'user_id';
        const results = [];
        let sent = 0;
        let failed = 0;
        const startedAt = new Date().toISOString();

        for (let i = 0; i < tests.length; i++) {
          const t = tests[i];
          try {
            const queueRow = {
              [idField]: userId,
              title: t.title,
              body: t.body,
              data: {
                type: t.type,
                test: true,
                test_id: t.id,
                test_index: i + 1,
                test_total: tests.length,
                timestamp: new Date().toISOString(),
              },
              status: 'pending',
            };
            const ins = await fetch(
              `${SUPABASE_URL}/rest/v1/notification_queue`,
              {
                method: 'POST',
                headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
                body: JSON.stringify(queueRow),
              }
            );
            if (!ins.ok) {
              const txt = await ins.text().catch(() => '');
              throw new Error(`HTTP ${ins.status}: ${txt.substring(0, 100)}`);
            }
            // Sofort dispatchen damit FCM-Push nicht auf den naechsten
            // Cron wartet (sonst bis zu 5 Min Verzoegerung pro Push).
            try {
              await dispatchPushQueue(env, pushAuth);
            } catch (_) { /* dispatch non-fatal */ }
            results.push({ id: t.id, success: true });
            sent++;
          } catch (e) {
            results.push({ id: t.id, success: false, error: e.message });
            failed++;
          }
          // 1 Sekunde Abstand zwischen Pushes
          if (i < tests.length - 1) {
            await new Promise(r => setTimeout(r, 1000));
          }
        }

        return jsonResponse({
          success: true,
          user_id: userId,
          id_field: idField,
          sent,
          failed,
          total: tests.length,
          started_at: startedAt,
          finished_at: new Date().toISOString(),
          results,
        });
      }

      // POST /api/push/dispatch → drains notification_queue; callable by cron.
      if (method === 'POST' && path.endsWith('/dispatch')) {
        // The cron calls dispatchPushQueue() directly; the HTTP route is a
        // manual admin trigger only (was unauthenticated quota burn).
        const { response: dispatchDenied } = await requireAdmin(request, env, { needHighPrivilege: true });
        if (dispatchDenied) return dispatchDenied;
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
        try {
          const result = await dispatchPushQueue(env, pushAuth);
          return jsonResponse({ success: true, ...result });
        } catch (e) {
          return errorResponse(`Dispatch failed: ${e.message}`);
        }
      }

      // ════════════════════════════════════════════════════════════
      // v103 PRODUCTION PUSH ENDPOINTS
      // ════════════════════════════════════════════════════════════

      // POST /api/push/schedule
      // Body: { target_user_id, type, title, body, data, scheduled_at }
      // scheduled_at: ISO8601 in der Zukunft. Wird in notification_queue
      // mit status=pending eingetragen; der naechste Cron-Run der nach
      // scheduled_at faellt holt sie via OR(scheduled_at IS NULL,
      // scheduled_at <= NOW()) und sendet via FCM.
      // v103 (8.1): zeitgesteuerte Pushes ohne Durable Objects.
      if (method === 'POST' && path.endsWith('/schedule')) {
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
        try {
          const targetUserId = body?.target_user_id || body?.user_id;
          const title = (body?.title || '').toString().trim();
          const msgBody = (body?.body || '').toString().trim();
          const type = body?.type || 'scheduled';
          const data = body?.data || {};
          const scheduledAt = body?.scheduled_at;
          if (!targetUserId || !title || !msgBody || !scheduledAt) {
            return errorResponse(
              'target_user_id, title, body, scheduled_at required', 400);
          }
          // Validiere scheduled_at -- muss ISO + in der Zukunft.
          const ts = Date.parse(scheduledAt);
          if (Number.isNaN(ts)) {
            return errorResponse('scheduled_at must be ISO8601', 400);
          }
          if (ts < Date.now() - 60_000) {
            return errorResponse(
              'scheduled_at must be in the future', 400);
          }
          const isLegacy = String(targetUserId).startsWith('user_');
          const row = isLegacy
            ? {
                legacy_user_id: targetUserId,
                title,
                body: msgBody,
                data: { ...data, type, scheduled: true },
                status: 'pending',
                scheduled_at: new Date(ts).toISOString(),
              }
            : {
                user_id: targetUserId,
                title,
                body: msgBody,
                data: { ...data, type, scheduled: true },
                status: 'pending',
                scheduled_at: new Date(ts).toISOString(),
              };
          const ins = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue`,
            {
              method: 'POST',
              headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=representation' },
              body: JSON.stringify(row),
            },
          );
          if (!ins.ok) {
            const txt = await ins.text().catch(() => '');
            return errorResponse(`Schedule ${ins.status}: ${txt.slice(0, 200)}`);
          }
          const inserted = await ins.json().catch(() => null);
          return jsonResponse({
            success: true,
            scheduled_at: new Date(ts).toISOString(),
            row: Array.isArray(inserted) ? inserted[0] : inserted,
          });
        } catch (e) {
          return errorResponse(`schedule failed: ${e.message}`);
        }
      }

      // POST /api/push/send-to-user
      // Body: { target_user_id, type, title, body, data }
      // Enqueues a push for ONE user (UUID or InvisibleAuth-ID), then
      // immediately drains the queue so FCM fires within seconds.
      if (method === 'POST' && path.endsWith('/send-to-user')) {
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
        try {
          const targetUserId = body?.target_user_id || body?.user_id;
          const type = body?.type || 'system';
          const title = (body?.title || '').toString().trim();
          const msgBody = (body?.body || '').toString().trim();
          const data = body?.data || {};
          if (!targetUserId || !title || !msgBody) {
            return errorResponse('target_user_id, title, body required', 400);
          }
          // Username-lookup falls targetUserId wie ein Username aussieht
          // (kein UUID, kein 'user_' Prefix).
          let resolvedId = targetUserId;
          const looksLikeUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(targetUserId);
          const isLegacy = String(targetUserId).startsWith('user_');
          if (!looksLikeUuid && !isLegacy) {
            try {
              const lookup = await fetch(
                `${SUPABASE_URL}/rest/v1/profiles?select=id,legacy_user_id&username=eq.${encodeURIComponent(targetUserId)}&limit=1`,
                { headers: pushAuth },
              );
              const rows = await lookup.json().catch(() => []);
              if (Array.isArray(rows) && rows.length > 0) {
                resolvedId = rows[0].id || rows[0].legacy_user_id || targetUserId;
              }
            } catch (_) {}
          }
          const useLegacy = String(resolvedId).startsWith('user_');
          const queueRow = useLegacy
            ? { legacy_user_id: resolvedId, title, body: msgBody, data: { ...data, type }, status: 'pending' }
            : { user_id: resolvedId, title, body: msgBody, data: { ...data, type }, status: 'pending' };
          const ins = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue`,
            {
              method: 'POST',
              headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
              body: JSON.stringify(queueRow),
            }
          );
          if (!ins.ok) {
            const txt = await ins.text().catch(() => '');
            return errorResponse(`Enqueue ${ins.status}: ${txt.slice(0, 200)}`);
          }
          // Immediate dispatch.
          try {
            await dispatchPushQueue(env, pushAuth);
          } catch (_) {}
          return jsonResponse({ success: true, target_user_id: resolvedId, type });
        } catch (e) {
          return errorResponse(`send-to-user failed: ${e.message}`);
        }
      }

      // POST /api/push/send-to-topic
      // Body: { topic, title, body, data }
      // Lookup all active push_subscriptions where device_info->topics
      // contains the topic, enqueue one push each, dispatch.
      if (method === 'POST' && path.endsWith('/send-to-topic')) {
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
        // Reaches many users like /broadcast: admin or root admin only.
        if (!pushCaller || !pushCaller.isHighPrivilege) {
          return errorResponse('Themen-Push erfordert Admin oder Root-Admin', 403);
        }
        try {
          const topic = (body?.topic || '').toString().trim();
          if (topic && !/^[\w-]{1,64}$/.test(topic)) {
            return errorResponse('Ungültiges topic', 400);
          }
          const title = (body?.title || '').toString().trim();
          const msgBody = (body?.body || '').toString().trim();
          const data = body?.data || {};
          if (!topic || !title || !msgBody) {
            return errorResponse('topic, title, body required', 400);
          }
          // Only subscribers of this topic. There is no fallback to all
          // subscribers: an unknown topic must not become a broadcast.
          const topicFilter =
            `device_info->topics=cs.${encodeURIComponent(JSON.stringify([topic]))}`;
          const recRes = await fetch(
            `${SUPABASE_URL}/rest/v1/push_subscriptions?select=user_id&is_active=eq.true&${topicFilter}&limit=5000`,
            { headers: pushAuth },
          );
          if (!recRes.ok) return errorResponse(`Empfänger-Abfrage ${recRes.status}`, 502);
          const recipients = await recRes.json().catch(() => []);
          const userIds = (Array.isArray(recipients) ? recipients : [])
            .map(r => r.user_id)
            .filter(id => id && !String(id).startsWith('00000000-'));
          if (userIds.length === 0) {
            return jsonResponse({ success: true, sent: 0, failed: 0, topic, note: 'no subscribers' });
          }
          const now = new Date().toISOString();
          const rows = userIds.map(uid => ({
            user_id: uid,
            title,
            body: msgBody,
            data: { ...data, type: data?.type || 'topic', topic, source: 'push_topic' },
            status: 'pending',
            created_at: now,
          }));
          const insRes = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue`,
            {
              method: 'POST',
              headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
              body: JSON.stringify(rows),
            },
          );
          if (!insRes.ok) {
            const txt = await insRes.text().catch(() => '');
            return errorResponse(`Enqueue ${insRes.status}: ${txt.slice(0, 200)}`);
          }
          logAudit(pushAuth, {
            admin_username: pushCaller.username,
            action: 'push_topic',
            target_id: `topic:${topic}`,
            details: { title, body: msgBody, recipients: userIds.length },
          });
          try { await dispatchPushQueue(env, pushAuth); } catch (_) {}
          return jsonResponse({ success: true, sent: userIds.length, failed: 0, topic });
        } catch (e) {
          return errorResponse(`send-to-topic failed: ${e.message}`);
        }
      }

      // POST /api/push/broadcast
      // Body: { title, body, data }   -- admin field IGNORED (vom Auth-Header)
      // Sends to ALL active subscribers. Logs admin_audit_log.
      if (method === 'POST' && path.endsWith('/broadcast') && !path.includes('/admin/')) {
        if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
        // AUDIT-FIX A4 + B1: Caller-Identitaet aus verifiziertem Header,
        // NICHT aus body.admin (client-controllable). High-Privilege fuer
        // Broadcast (alle User) -- nur admin/root_admin, keine Moderators.
        if (!pushCaller || !pushCaller.isHighPrivilege) {
          return errorResponse('Broadcast erfordert Admin oder Root-Admin', 403);
        }
        try {
          const title = (body?.title || '').toString().trim();
          const msgBody = (body?.body || '').toString().trim();
          const data = body?.data || {};
          const adminUsername = pushCaller.username;
          if (!title || !msgBody) {
            return errorResponse('title, body required', 400);
          }
          const recRes = await fetch(
            `${SUPABASE_URL}/rest/v1/push_subscriptions?select=user_id&is_active=eq.true&limit=5000`,
            { headers: pushAuth },
          );
          const recipients = recRes.ok ? await recRes.json().catch(() => []) : [];
          const userIds = (Array.isArray(recipients) ? recipients : [])
            .map(r => r.user_id)
            .filter(id => id && !String(id).startsWith('00000000-'));
          if (userIds.length === 0) {
            return jsonResponse({ success: true, sent: 0, failed: 0, note: 'no subscribers' });
          }
          const now = new Date().toISOString();
          const rows = userIds.map(uid => ({
            user_id: uid,
            title,
            body: msgBody,
            data: { ...data, type: 'admin_broadcast', source: 'push_broadcast', admin: adminUsername },
            status: 'pending',
            created_at: now,
          }));
          const insRes = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue`,
            {
              method: 'POST',
              headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
              body: JSON.stringify(rows),
            },
          );
          if (!insRes.ok) {
            const txt = await insRes.text().catch(() => '');
            return errorResponse(`Enqueue ${insRes.status}: ${txt.slice(0, 200)}`);
          }
          // Audit log (best-effort, v115: korrektes Schema via logAudit).
          logAudit(pushAuth, {
            admin_username: adminUsername,
            action: 'push_broadcast',
            target_id: 'all',
            details: { title, body: msgBody, recipients: userIds.length },
          });
          try { await dispatchPushQueue(env, pushAuth); } catch (_) {}
          return jsonResponse({ success: true, sent: userIds.length, failed: 0 });
        } catch (e) {
          return errorResponse(`broadcast failed: ${e.message}`);
        }
      }

      // GET /api/push/debug?user_id=UUID → Diagnose-Endpunkt (kein Secret exponiert)
      if (method === 'GET' && path.endsWith('/debug')) {
        const userId = url.searchParams.get('user_id');
        const fcmConfigured = !!env.FCM_SERVICE_ACCOUNT;
        if (!userId) {
          return jsonResponse({ fcm_configured: fcmConfigured, fcm_works: await fcmWorks(env) });
        }
        // Devices of a person: only for that person or an admin.
        if (!actorIds(await resolveActor(request, env)).includes(userId)) {
          const { response } = await requireAdmin(request, env);
          if (response) return response;
        }
        try {
          const subsRes = await fetch(`${SUPABASE_URL}/rest/v1/push_subscriptions?user_id=eq.${encodeURIComponent(userId)}&select=is_active,fcm_token,platform,updated_at`, { headers: pushAuth });
          const subs = await subsRes.json().catch(() => []);
          const safeSubs = Array.isArray(subs) ? subs : [];
          return jsonResponse({
            fcm_configured: fcmConfigured,
            subscriptions: safeSubs.map(s => ({
              is_active: s.is_active,
              has_fcm_token: !!s.fcm_token,
              platform: s.platform,
              updated_at: s.updated_at,
            })),
          });
        } catch (e) {
          return errorResponse(`Debug failed: ${e.message}`);
        }
      }

      // Legacy NoOp fallbacks (keep old clients working)
      if (method === 'POST') {
        return jsonResponse({ success: true, message: 'Push ok' });
      }
      if (method === 'GET') {
        if (path.includes('/stats')) {
          return jsonResponse({ pending: 0, sent: 0, failed: 0 });
        }
        if (path.includes('/settings')) {
          return jsonResponse({ enabled: true, rooms: [], topics: [] });
        }
        return jsonResponse({ status: 'ok' });
      }
    }
    return NO_MATCH;
}
