import { getFcmAccessToken, sendFcmData, sendFcmMessage } from './fcm.js';
import { SUPABASE_URL } from './http.js';


// ═══════════════════════════════════════════════════════════════
// 🔔 FCM PUSH DISPATCH (HTTP v1 API)
// ═══════════════════════════════════════════════════════════════
// Sendet Supabase `notification_queue`-Zeilen via Firebase Cloud Messaging.
// Wird vom POST /api/push/dispatch Endpoint und vom Cron-Trigger aufgerufen.
//
// Voraussetzung (eine der drei Secrets gesetzt):
//   FCM_SERVICE_ACCOUNT  (JSON-String des Firebase Service Account)
// Ohne Secret: Queue-Zeilen werden nur als 'sent' markiert (Client-Polling).
// ───────────────────────────────────────────────────────────────

// v103 (1.5): Daily Wisdom-Spruechepool. 30 Eintraege fuer
// abwechslungsreichen Cron-Versand. Auswahl via Math.random.
export const DAILY_WISDOM = [
  'Wissen ist nicht Macht. Anwendung von Wissen ist Macht.',
  'Wer die Wahrheit sucht, darf sich nicht von Bequemlichkeit aufhalten lassen.',
  'Stille ist der erste Schritt zur Erkenntnis.',
  'Das groesste Geheimnis ist die einfache Wahrheit, die niemand sehen will.',
  'Frage immer nach dem Warum, bevor du das Was glaubst.',
  'Jede Quelle hat eine Quelle. Geh weiter zurueck.',
  'Bewusstsein ist das einzige, das wir wirklich besitzen.',
  'Skepsis ist die hoechste Form von Respekt vor der Wahrheit.',
  'Wer denkt, ist nie allein.',
  'Verbindungen sehen wo andere nur Chaos sehen -- das ist der Weg.',
  'Die Welt veraendert sich, wenn du dich veraenderst.',
  'Was du fokussierst, waechst -- waehle bewusst.',
  'Die Antwort liegt selten in den Schlagzeilen.',
  'Manchmal ist Schweigen das lauteste Argument.',
  'Sei kritisch. Auch gegenueber dieser Botschaft.',
  'Wahrheit braucht keinen Konsens, aber Mut zur Einsamkeit.',
  'Lerne deine Werkzeuge kennen, bevor du sie benutzt.',
  'Achtsamkeit ist Widerstand.',
  'Das, was wir nicht hinterfragen, hat uns bereits.',
  'Jeder Schritt zaehlt, auch der kleine.',
  'Information ohne Kontext ist Manipulation.',
  'Geduld ist die unsichtbare Superkraft.',
  'Die besten Detektive sehen das, was nicht da ist.',
  'Wer fragt, fuehrt das Gespraech.',
  'Heute ist ein guter Tag, etwas Neues zu wissen.',
  'Vertraue der Quelle erst, wenn du sie ueberprueft hast.',
  'Mit jedem Atemzug entsteht eine neue Moeglichkeit.',
  'Bequeme Geschichten sind selten wahr.',
  'Daten luegen nicht -- ihre Interpreten schon.',
  'Wer langsam liest, sieht mehr.',
];

/// v103 Helper: enqueue a push to ALL subscribers of a topic.
/// Used by cron triggers and topic-broadcast endpoints. Falls back to
/// global broadcast when no subscribers have the topic in their
/// device_info -> topics array (legacy clients).
export async function sendPushToTopic(env, pushAuth, topic, title, body, data) {
  try {
    const topicFilter =
        `device_info->topics=cs.["${topic.replace(/"/g, '\\"')}"]`;
    let recRes = await fetch(
      `${SUPABASE_URL}/rest/v1/push_subscriptions?select=user_id&is_active=eq.true&${topicFilter}&limit=5000`,
      { headers: pushAuth },
    );
    let recipients = recRes.ok ? await recRes.json().catch(() => []) : [];
    if (!Array.isArray(recipients) || recipients.length === 0) {
      recRes = await fetch(
        `${SUPABASE_URL}/rest/v1/push_subscriptions?select=user_id&is_active=eq.true&limit=5000`,
        { headers: pushAuth },
      );
      recipients = recRes.ok ? await recRes.json().catch(() => []) : [];
    }
    const userIds = (Array.isArray(recipients) ? recipients : [])
      .map(r => r.user_id)
      .filter(id => id && !String(id).startsWith('00000000-'));
    if (userIds.length === 0) {
      return { sent: 0, failed: 0, topic };
    }
    const now = new Date().toISOString();
    const rows = userIds.map(uid => ({
      user_id: uid,
      title,
      body,
      data: { ...(data || {}), topic, source: 'cron_topic' },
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
      return { sent: 0, failed: userIds.length, topic, error: `HTTP ${insRes.status}` };
    }
    try { await dispatchPushQueue(env, pushAuth); } catch (_) {}
    return { sent: userIds.length, failed: 0, topic };
  } catch (e) {
    return { sent: 0, failed: 0, topic, error: e.message };
  }
}

export async function dispatchPushQueue(env, pushAuth) {
  // 1. FCM-Access-Token holen — ZUERST, bevor Queue gelesen wird.
  //    Wenn FCM nicht konfiguriert ist: Queue NICHT anfassen → Items bleiben 'pending'
  //    für In-App-Polling (30s-Zyklus). Damit gehen keine Nachrichten verloren.
  let fcm = null;
  try {
    fcm = await getFcmAccessToken(env);
  } catch (e) {
    console.warn('FCM nicht konfiguriert, Cron überspringt Queue:', e.message);
    return { drained: 0, sent: 0, failed: 0, fcmEnabled: false, skipped: true };
  }
  // Without the secret there is no token: leave the queue untouched.
  if (!fcm) return { drained: 0, sent: 0, failed: 0, fcmEnabled: false, skipped: true };

  // A run that was cut off leaves its row on 'processing'. Give it back
  // after 15 minutes, it counts as one attempt.
  const staleIso = new Date(Date.now() - 15 * 60000).toISOString();
  await fetch(
    `${SUPABASE_URL}/rest/v1/notification_queue?status=eq.processing&or=(processed_at.is.null,processed_at.lt.${staleIso})`,
    {
      method: 'PATCH',
      headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
      body: JSON.stringify({ status: 'failed' }),
    }
  ).catch((e) => console.warn('push stale reset:', e.message));

  // 2. Pending-Zeilen laden (bis 100 pro Lauf) + retrybare Failed-Items (attempts < 3)
  // v96: legacy_user_id mitselectieren -- InvisibleAuth-User haben user_id NULL.
  // v104: scheduled_at-Filter -- nur Zeilen die JETZT oder frueher faellig sind.
  //   scheduled_at IS NULL -> sofort (default)
  //   scheduled_at <= now    -> faellig
  //   scheduled_at > now     -> noch warten, wird in spaeterem Cron geholt
  const nowIso = new Date().toISOString();
  const fetchRes = await fetch(
    `${SUPABASE_URL}/rest/v1/notification_queue?or=(status.eq.pending,and(status.eq.failed,attempts.lt.3))&or=(scheduled_at.is.null,scheduled_at.lte.${nowIso})&select=id,user_id,legacy_user_id,title,body,data,attempts&order=created_at.asc&limit=100`,
    { headers: pushAuth }
  );
  const rows = await fetchRes.json().catch(() => []);
  const list = Array.isArray(rows) ? rows : [];
  if (list.length === 0) return { drained: 0, sent: 0, failed: 0, fcmEnabled: true };

  // 3. Für jede Queue-Zeile: FCM-Tokens des Users laden und senden.
  //
  // AUDIT-FIX A7: Race-Condition geschlossen. Vorher konnte ein zweiter
  // gleichzeitig laufender Cron-Job dieselben pending-Rows lesen und den
  // gleichen Push 2x zustellen. Jetzt: atomarer Claim per
  // PATCH ?id=eq.<id>&status=eq.pending -- PostgREST uebersetzt das in
  // UPDATE ... WHERE id=X AND status='pending', was zeilenweise atomar ist.
  // Wenn die Row schon von einem anderen Cron auf 'processing' geschoben
  // wurde, gibt PATCH ein leeres Array zurueck -> wir skippen.
  let sent = 0;
  let failed = 0;
  for (const row of list) {
    // Atomarer Claim: setze pending/failed -> processing, sonst wird ein
    // fehlgeschlagener Versand nie wiederholt.
    const claimRes = await fetch(
      `${SUPABASE_URL}/rest/v1/notification_queue?id=eq.${row.id}&status=in.(pending,failed)`,
      {
        method: 'PATCH',
        headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=representation' },
        body: JSON.stringify({
          status: 'processing',
          processed_at: new Date().toISOString(),
          attempts: (row.attempts || 0) + 1,
        }),
      }
    );
    const claimed = claimRes.ok ? await claimRes.json().catch(() => []) : [];
    if (!Array.isArray(claimed) || claimed.length === 0) {
      // Row wurde bereits von einem parallelen Cron geclaimt -- skip.
      continue;
    }

    let deliveryOk = false;
    // v96 KRITISCH-FIX: lese aus user_devices (v91), NICHT push_subscriptions
    // (v13). Die App registriert nur in user_devices -- der alte
    // push_subscriptions-Pfad war daher leer und niemand bekam Push.
    // user_devices.profile_id matched profiles.id (UUID) bei Web-Auth;
    // user_devices.legacy_user_id matched InvisibleAuth-IDs.
    const lookupColumn = row.user_id ? 'profile_id' : 'legacy_user_id';
    const lookupValue = row.user_id || row.legacy_user_id || '';

    // AUDIT-FIX B7: User-Push-Preferences respektieren. Wenn der User den
    // Typ (z.B. 'admin_broadcast', 'mention', 'achievement') opt-out hat,
    // wird der Push uebersprungen aber als 'sent' markiert (kein Retry).
    // Default = alles enabled wenn keine Row existiert.
    const pushType = (row.data && (row.data.type || row.data.kind)) || 'generic';
    let prefAllow = true;
    let dndActive = false;
    let dndUntil = null;
    try {
      // Finds the choice by profile, by sign-in and by the old device id.
      const prefRes = await fetch(`${SUPABASE_URL}/rest/v1/rpc/push_choice`, {
        method: 'POST',
        headers: { ...pushAuth, 'Content-Type': 'application/json' },
        body: JSON.stringify({ p_person: String(lookupValue) }),
      });
      if (prefRes.ok) {
        const pref = await prefRes.json().catch(() => null);
        if (pref) {
          const disabled = Array.isArray(pref.disabled_types) ? pref.disabled_types : [];
          if (disabled.includes(pushType)) prefAllow = false;
          if (pref.dnd_until && new Date(pref.dnd_until) > new Date()) {
            dndActive = true;
            dndUntil = new Date(pref.dnd_until).toISOString();
          }
        }
      }
    } catch (_) { /* best-effort */ }

    if (prefAllow && dndActive) {
      // Do not disturb: deliver when the quiet time ends instead of dropping it.
      await fetch(
        `${SUPABASE_URL}/rest/v1/notification_queue?id=eq.${row.id}`,
        {
          method: 'PATCH',
          headers: { ...pushAuth, 'Content-Type': 'application/json' },
          body: JSON.stringify({ status: 'pending', scheduled_at: dndUntil, attempts: row.attempts || 0 }),
        }
      );
      continue;
    }

    if (!prefAllow) {
      console.log(`push skip pref: type=${pushType} user=${lookupValue}`);
      // Markiere als 'sent' (kein Retry) und gehe zur naechsten Row.
      await fetch(
        `${SUPABASE_URL}/rest/v1/notification_queue?id=eq.${row.id}`,
        {
          method: 'PATCH',
          headers: { ...pushAuth, 'Content-Type': 'application/json' },
          body: JSON.stringify({
            status: 'sent',
            processed_at: new Date().toISOString(),
            attempts: (row.attempts || 0) + 1,
          }),
        }
      );
      sent++;
      continue;
    }

    // AUDIT-FIX 2026-06-07: Token-Tabellen- UND Identitaets-Mismatch behoben.
    // Der Client registriert FCM-Token mal in user_devices (v91+) und mal in
    // push_subscriptions (v13). Ausserdem kennt ein InvisibleAuth-Client nur
    // seine legacy_user_id, registriert sein Geraet also unter
    // legacy_user_id -- ein Broadcast enqueued die Notification aber unter
    // der profiles.id (UUID). Frueher matchte der Dispatch nur EINE Spalte.
    // Jetzt: BEIDE Tabellen UND BEIDE Identitaeten (user_id + legacy_user_id)
    // werden abgefragt und die Tokens zusammengefuehrt.
    const tokenSet = new Set();
    const collectTokens = async (urlStr, label) => {
      try {
        const res = await fetch(urlStr, { headers: pushAuth });
        const arr = await res.json().catch(() => []);
        for (const s of (Array.isArray(arr) ? arr : [])) {
          if (s.fcm_token) tokenSet.add(s.fcm_token);
        }
      } catch (e) { console.warn(`${label} lookup:`, e.message); }
    };
    // user_devices ueber profile_id (UUID)
    if (row.user_id) {
      await collectTokens(
        `${SUPABASE_URL}/rest/v1/user_devices?profile_id=eq.${encodeURIComponent(row.user_id)}&fcm_token=not.is.null&select=fcm_token`,
        'user_devices.profile_id');
    }
    // user_devices ueber legacy_user_id (InvisibleAuth)
    if (row.legacy_user_id) {
      await collectTokens(
        `${SUPABASE_URL}/rest/v1/user_devices?legacy_user_id=eq.${encodeURIComponent(row.legacy_user_id)}&fcm_token=not.is.null&select=fcm_token`,
        'user_devices.legacy');
    }
    // push_subscriptions (nur user_id=UUID, Spalte ist uuid-typisiert)
    if (row.user_id) {
      await collectTokens(
        `${SUPABASE_URL}/rest/v1/push_subscriptions?user_id=eq.${encodeURIComponent(row.user_id)}&fcm_token=not.is.null&is_active=eq.true&select=fcm_token`,
        'push_subscriptions');
    }
    const tokens = [...tokenSet];

    // AUDIT-FIX C9: FCM-Limits einhalten -- Title 150, Body 240 Zeichen.
    const trimmedTitle = String(row.title || '').slice(0, 150);
    const trimmedBody = String(row.body || '').slice(0, 240);

    if (tokens.length === 0) {
      // Kein FCM-Token für diesen User → als 'sent' markieren (kein Gerät registriert)
      console.warn(`push skip: ${lookupColumn}=${lookupValue} hat kein aktives fcm_token`);
    } else {
      for (const token of tokens) {
        try {
          const r = await sendFcmMessage(fcm.accessToken, fcm.projectId, token, trimmedTitle, trimmedBody, row.data || {});
          if (r.ok) {
            deliveryOk = true;
            console.log(`FCM ok: ${lookupColumn}=${lookupValue}`);
          } else if (r.status === 404 || r.status === 410) {
            // Token invalid / unregistered → aus BEIDEN Tabellen entfernen.
            console.warn(`FCM token invalid (${r.status}), entferne: ${token.slice(0, 20)}…`);
            await fetch(
              `${SUPABASE_URL}/rest/v1/user_devices?fcm_token=eq.${encodeURIComponent(token)}`,
              { method: 'DELETE', headers: pushAuth }
            ).catch(() => {});
            await fetch(
              `${SUPABASE_URL}/rest/v1/push_subscriptions?fcm_token=eq.${encodeURIComponent(token)}`,
              { method: 'PATCH', headers: { ...pushAuth, 'Content-Type': 'application/json' }, body: JSON.stringify({ is_active: false }) }
            ).catch(() => {});
          } else {
            const errBody = await r.text().catch(() => '');
            console.error(`FCM error ${r.status}: ${errBody}`);
          }
        } catch (e) {
          console.error('FCM send exception:', e.message);
        }
      }
    }

    // 4. Queue-Zeile markieren: 'sent' wenn Delivery ok oder kein Token; 'failed' sonst.
    //    Failed-Items mit attempts < 3 werden beim nächsten Cron-Lauf erneut versucht.
    const newStatus = (deliveryOk || tokens.length === 0) ? 'sent' : 'failed';
    await fetch(
      `${SUPABASE_URL}/rest/v1/notification_queue?id=eq.${row.id}`,
      {
        method: 'PATCH',
        headers: { ...pushAuth, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          status: newStatus,
          processed_at: new Date().toISOString(),
          attempts: (row.attempts || 0) + 1,
        }),
      }
    );
    if (newStatus === 'sent') sent++; else failed++;
  }

  return { drained: list.length, sent, failed, fcmEnabled: true };
}

/// All push tokens of one profile (both device tables, also the old
/// account id the profile carried before).
export async function tokensOfProfile(pushAuth, profileId) {
  const id = encodeURIComponent(profileId);
  const tokens = new Set();
  const urls = [
    `${SUPABASE_URL}/rest/v1/user_devices?profile_id=eq.${id}&fcm_token=not.is.null&select=fcm_token`,
    `${SUPABASE_URL}/rest/v1/push_subscriptions?user_id=eq.${id}&fcm_token=not.is.null&is_active=eq.true&select=fcm_token`,
  ];
  try {
    const pr = await fetch(`${SUPABASE_URL}/rest/v1/profiles?id=eq.${id}&select=legacy_user_id,auth_uid&limit=1`,
      { headers: pushAuth });
    const rows = pr.ok ? await pr.json().catch(() => []) : [];
    const legacy = Array.isArray(rows) && rows[0] ? rows[0].legacy_user_id : null;
    // The phones of a connected account are registered under its sign-in.
    const uid = Array.isArray(rows) && rows[0]?.auth_uid ? encodeURIComponent(rows[0].auth_uid) : '';
    if (uid) {
      urls.push(`${SUPABASE_URL}/rest/v1/user_devices?profile_id=eq.${uid}&fcm_token=not.is.null&select=fcm_token`,
        `${SUPABASE_URL}/rest/v1/push_subscriptions?user_id=eq.${uid}&fcm_token=not.is.null&is_active=eq.true&select=fcm_token`);
    }
    if (legacy) {
      urls.push(`${SUPABASE_URL}/rest/v1/user_devices?legacy_user_id=eq.${encodeURIComponent(legacy)}`
        + '&fcm_token=not.is.null&select=fcm_token');
    }
  } catch (_) { /* the profile id alone still works */ }
  for (const u of urls) {
    try {
      const r = await fetch(u, { headers: pushAuth });
      const arr = r.ok ? await r.json().catch(() => []) : [];
      for (const row of (Array.isArray(arr) ? arr : [])) if (row.fcm_token) tokens.add(row.fcm_token);
    } catch (_) { /* next table */ }
  }
  return [...tokens];
}

/// Sends a data-only push to every device of the given profiles. Returns
/// how many profiles got at least one message. Dead tokens are removed.
export async function sendDataToProfiles(env, pushAuth, profileIds, data, ttlSeconds = 40) {
  let fcm = null;
  try { fcm = await getFcmAccessToken(env); } catch (_) { fcm = null; }
  if (!fcm) return 0;
  let reached = 0;
  for (const pid of profileIds) {
    const tokens = await tokensOfProfile(pushAuth, pid);
    let ok = false;
    for (const token of tokens) {
      try {
        const r = await sendFcmData(fcm.accessToken, fcm.projectId, token, data, ttlSeconds);
        if (r.ok) ok = true;
        else if (r.status === 404 || r.status === 410) {
          await fetch(`${SUPABASE_URL}/rest/v1/user_devices?fcm_token=eq.${encodeURIComponent(token)}`,
            { method: 'DELETE', headers: pushAuth }).catch(() => {});
        }
      } catch (_) { /* next device */ }
    }
    if (ok) reached++;
  }
  return reached;
}
