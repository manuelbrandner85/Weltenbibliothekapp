import { tidyDirectChats } from '../routes/friends.js';
import { runWerkstattWache } from './werkstatt-wache.js';
import { queueScheduledAnnouncements } from './announcements.js';
import { publishDueArticles } from './articles.js';
import { runAutoScanCron } from './auto-scan.js';
import { runGodmodeWeeklyReport } from './godmode-report.js';
import { erneuereModelle } from '../lib/ki-kette.js';
import { runWissenIndex } from '../lib/wissen.js';
import { endHiddenMutes } from './hidden-mutes.js';
import { dispatchDailyNumerology } from './numerology.js';
import { runResearchWatches } from './watch.js';
import { enqueuePush, logAudit } from '../lib/admin-helpers.js';
import { sendDuePlanned } from '../lib/chat-scheduled.js';
import { SUPABASE_URL } from '../lib/http.js';
import { telegramChatMenue } from './telegram-menue.js';
import { DAILY_WISDOM, dispatchPushQueue, sendPushToTopic } from '../lib/push.js';

// Reminds everybody who tapped "Erinnern", about ten minutes before a talk.
export async function queueLiveReminders(pushAuth, now = Date.now()) {
  const rest = `${SUPABASE_URL}/rest/v1`;
  const json = { ...pushAuth, 'Content-Type': 'application/json' };
  const iso = (ms) => new Date(now + ms).toISOString();
  // Marked first: a talk is never announced twice.
  const res = await fetch(
    `${rest}/live_schedules?reminded=eq.false&starts_at=gte.${iso(-5 * 60e3)}&starts_at=lte.${iso(12 * 60e3)}&select=id,world,topic,created_by`,
    { method: 'PATCH', headers: { ...json, Prefer: 'return=representation' }, body: '{"reminded":true}' },
  );
  if (!res.ok) throw new Error(`live_schedules ${res.status}`);
  for (const talk of await res.json()) {
    const blocked = await fetch(`${rest}/rpc/member_blocked`, {
      method: 'POST', headers: json, body: JSON.stringify({ member: talk.created_by, live: true }),
    });
    if (!blocked.ok || (await blocked.json()) !== false) continue;
    const who = await fetch(
      `${rest}/shared_answers?topic=eq.${encodeURIComponent(`live:${talk.id}`)}&select=user_id`,
      { headers: pushAuth },
    );
    const people = who.ok ? await who.json() : [];
    if (people.length === 0) continue;
    const world = talk.world[0].toUpperCase() + talk.world.slice(1);
    const queued = await fetch(`${rest}/notification_queue`, {
      method: 'POST',
      headers: { ...json, Prefer: 'return=minimal' },
      body: JSON.stringify(people.map((p) => ({
        user_id: p.user_id,
        title: `Gleich live in ${world}`,
        body: talk.topic,
        data: { type: 'live_reminder', world: talk.world },
        status: 'pending',
      }))),
    });
    if (!queued.ok) console.error('live-reminder queue:', queued.status);
  }
}

// Cron handler body, moved verbatim from the default export in api-worker.js.
export async function runScheduled(event, env, ctx) {
    const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
    if (!serviceKey) {
      console.error('cron skip: SUPABASE_SERVICE_ROLE_KEY fehlt');
      return;
    }
    const pushAuth = {
      'apikey': serviceKey,
      'Authorization': `Bearer ${serviceKey}`,
    };
    try {
      const r = await telegramChatMenue(env, pushAuth);
      if (r.startsWith('gepostet')) console.log('cron telegram-menue:', r);
    } catch (e) {
      console.error('cron telegram-menue failed:', e.message);
    }
    try {
      await sendDuePlanned(pushAuth);
    } catch (e) {
      console.error('cron planned chat failed:', e.message);
    }
    try {
      await queueLiveReminders(pushAuth);
    } catch (e) {
      console.error('cron live-reminder failed:', e.message);
    }
    // Direct messages that vanish after 24 hours, with their files.
    try {
      const n = await tidyDirectChats(env);
      if (n) console.log('cron direct chats: files removed', n);
    } catch (e) {
      console.error('cron direct chats failed:', e.message);
    }
    // Beobachten (v154): a few watched persons and topics per tick.
    try {
      const res = await runResearchWatches(env, pushAuth);
      if (res.checked) console.log('cron research-watch:', JSON.stringify(res));
    } catch (e) {
      console.error('cron research-watch failed:', e.message);
    }
    try {
      await queueScheduledAnnouncements(pushAuth);
    } catch (e) {
      console.error('cron announcements failed:', e.message);
    }
    try {
      await publishDueArticles(pushAuth);
    } catch (e) {
      console.error('cron articles failed:', e.message);
    }
    try {
      const res = await runWerkstattWache(env, pushAuth);
      if (Object.values(res).some(Boolean)) console.log('cron werkstatt:', JSON.stringify(res));
    } catch (e) {
      console.error('cron werkstatt failed:', e.message);
    }
    try {
      const result = await dispatchPushQueue(env, pushAuth);
      console.log('cron dispatch ok:', JSON.stringify(result));
    } catch (e) {
      console.error('cron dispatch failed:', e.message);
    }
    // Which free AI models exist today (they come and go): once a day, and once
    // more at noon in case a provider was away.
    try {
      const nowUTC = new Date();
      if ([4, 12].includes(nowUTC.getUTCHours()) && nowUTC.getUTCMinutes() >= 40 && nowUTC.getUTCMinutes() < 45) {
        console.log('cron ki-modelle:', JSON.stringify(await erneuereModelle(env)));
      }
    } catch (e) {
      console.error('cron ki-modelle failed:', e.message);
    }
    // 🔢 Tagesenergie (Verbesserung 5): einmal pro UTC-Tag um ~07:00.
    // Cron schiesst alle 5 min, also nur in der 07:00..07:04-Slot pruefen.
    try {
      const nowUTC = new Date();
      if (nowUTC.getUTCHours() === 7 && nowUTC.getUTCMinutes() < 5) {
        const res = await dispatchDailyNumerology(env, pushAuth);
        console.log('cron numerology-daily:', JSON.stringify(res));
      }
    } catch (e) {
      console.error('cron numerology-daily failed:', e.message);
    }
    // 🤖 B1: KI-Auto-Scan -- einmal pro UTC-Tag um ~07:30 (eine Welt/Tag).
    try {
      const nowUTC = new Date();
      if (nowUTC.getUTCHours() === 7 && nowUTC.getUTCMinutes() >= 30 && nowUTC.getUTCMinutes() < 35) {
        const res = await runAutoScanCron(env, pushAuth);
        console.log('cron auto-scan:', JSON.stringify(res));
      }
    } catch (e) {
      console.error('cron auto-scan failed:', e.message);
    }

    // Gedaechtnis der Bibliothek: every 15 minutes one small indexer step
    // (sync one content table when due, embed 16 passages, learn terms of 2).
    try {
      if (new Date().getUTCMinutes() % 15 < 5) {
        const res = await runWissenIndex(env);
        console.log('cron wissen-index:', JSON.stringify(res));
      }
    } catch (e) {
      console.error('cron wissen-index failed:', e.message);
    }

    // 🤖 G2: God-Mode Wochen-Report -- montags ~08:00 UTC (Top-3 Ideen ->
    // Push + In-App an alle Admins). Reuse des */5-Cron via Zeit-Gate.
    try {
      const nowUTC = new Date();
      if (nowUTC.getUTCDay() === 1 &&
          nowUTC.getUTCHours() === 8 &&
          nowUTC.getUTCMinutes() < 5) {
        const res = await runGodmodeWeeklyReport(env, pushAuth);
        console.log('cron godmode-weekly:', JSON.stringify(res));
      }
    } catch (e) {
      console.error('cron godmode-weekly failed:', e.message);
    }

    // 🧹 6h Chat-Reset: ALLE Nachrichten aus allen Räumen löschen.
    // Deterministic: exactly once per 6h (first */5 tick of 00/06/12/18 UTC).
    // The old random 1/360 assumed a 1-minute cron and ran ~0.8x per day.
    try {
      const _resetNow = new Date();
      if (_resetNow.getUTCHours() % 6 === 0 && _resetNow.getUTCMinutes() < 5) {
        const chatDeleteRes = await fetch(
          `${SUPABASE_URL}/rest/v1/chat_messages?id=not.is.null`,
          {
            method: 'DELETE',
            headers: { ...pushAuth, 'Prefer': 'return=minimal' },
          },
        );
        console.log('cron chat-reset:', chatDeleteRes.status);
      }
    } catch (e) {
      console.error('cron chat-reset failed:', e.message);
    }

    // 🧹 Bundle P-X7: Wöchentliche Cleanup — alte 'sent'/'failed'-Zeilen
    // aus notification_queue entfernen (>7 Tage). Reduziert ständig
    // wachsende Tabelle. Nur einmal pro 60min triggern (delete-Lokal-
    // Spam-Schutz: random ~1/60).
    try {
      if (Math.random() < 1 / 60) {
        const cutoff = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)
          .toISOString();
        const cleanRes = await fetch(
          `${SUPABASE_URL}/rest/v1/notification_queue?status=in.(sent,failed)&created_at=lt.${cutoff}`,
          {
            method: 'DELETE',
            headers: { ...pushAuth, 'Prefer': 'return=minimal' },
          },
        );
        console.log('cron queue-cleanup:', cleanRes.status);

        // 2026-06-07: Stau-Schutz. Pending-Zeilen die nie zugestellt wurden
        // (z.B. weil FCM falsch konfiguriert ist und der Dispatcher skippt)
        // wachsen sonst unbegrenzt. Aelter als 3 Tage -> als 'failed'
        // markieren, damit sie vom 7-Tage-Cleanup oben erfasst werden.
        const staleCutoff = new Date(Date.now() - 3 * 24 * 60 * 60 * 1000)
          .toISOString();
        const staleRes = await fetch(
          `${SUPABASE_URL}/rest/v1/notification_queue?status=eq.pending&created_at=lt.${staleCutoff}`,
          {
            method: 'PATCH',
            headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              status: 'failed',
              last_error: 'stale: nie zugestellt (>3 Tage)',
              processed_at: new Date().toISOString(),
            }),
          },
        );
        console.log('cron stale-pending-aging:', staleRes.status);
      }
    } catch (e) {
      console.error('cron queue-cleanup failed:', e.message);
    }

    // ⏳ v115 (Feature A): Auto-Expiry befristeter Bans. Jeder Cron-Tick
    // (alle 5 min) sucht abgelaufene, NICHT-permanente Bans und hebt sie auf:
    //   1. profiles.is_banned = false
    //   2. admin_bans-Zeile loeschen
    //   3. Push an den User + Audit-Log
    try {
      const nowIso = new Date().toISOString();
      const expRes = await fetch(
        `${SUPABASE_URL}/rest/v1/admin_bans?is_permanent=eq.false&expires_at=not.is.null&expires_at=lte.${encodeURIComponent(nowIso)}&select=id,user_id,username&limit=100`,
        { headers: pushAuth },
      );
      const expired = expRes.ok ? await expRes.json().catch(() => []) : [];
      if (Array.isArray(expired) && expired.length > 0) {
        for (const ban of expired) {
          const uid = ban.user_id;
          if (!uid) continue;
          // 1. Profil entsperren
          await fetch(
            `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(uid)}`,
            {
              method: 'PATCH',
              headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
              body: JSON.stringify({ is_banned: false }),
            },
          ).catch(() => {});
          // 2. Ban-Zeile entfernen
          await fetch(
            `${SUPABASE_URL}/rest/v1/admin_bans?id=eq.${encodeURIComponent(ban.id)}`,
            { method: 'DELETE', headers: pushAuth },
          ).catch(() => {});
          // 3. Push + Audit
          try {
            await enqueuePush(pushAuth, uid, 'system', '✅ Sperre abgelaufen',
              'Deine befristete Kontosperre ist abgelaufen. Du kannst wieder teilnehmen.',
              { type: 'unbanned', auto: true });
          } catch (_) {}
          logAudit(pushAuth, {
            admin_username: 'system',
            action: 'ban_expired',
            target_id: uid,
            target_username: ban.username || null,
            details: { auto: true },
          });
        }
        console.log('cron ban-expiry:', expired.length, 'bans aufgehoben');
      }
    } catch (e) {
      console.error('cron ban-expiry failed:', e.message);
    }

    try {
      await endHiddenMutes(pushAuth);
    } catch (e) {
      console.error('cron hidden-mutes failed:', e.message);
    }

    // 🔒 v124: profile_sessions 90-Tage-Retention. Loescht alles wo
    // last_seen aelter als 90 Tage ist. Laeuft 1x pro Stunde (UTC :00).
    try {
      const nowUTC = new Date();
      if (nowUTC.getUTCMinutes() < 5) {
        const cutoff = new Date(Date.now() - 90 * 24 * 60 * 60 * 1000)
            .toISOString();
        const delRes = await fetch(
          `${SUPABASE_URL}/rest/v1/profile_sessions?last_seen=lt.${encodeURIComponent(cutoff)}`,
          { method: 'DELETE', headers: { ...pushAuth, 'Prefer': 'return=minimal' } },
        );
        if (delRes.ok) {
          console.log('cron profile-sessions-retention: ok');
        }
      }
    } catch (e) {
      console.error('cron profile-sessions-retention failed:', e.message);
    }

    // 💡 v103 (1.5) Daily Wisdom -- 08:00 UTC each day. Picks one of 30
    // wisdom snippets and sends to topic 'daily_wisdom'.
    try {
      const nowUTC = new Date();
      if (nowUTC.getUTCHours() === 8 && nowUTC.getUTCMinutes() < 5) {
        const wisdom = DAILY_WISDOM[
          Math.floor(Math.random() * DAILY_WISDOM.length)
        ];
        const result = await sendPushToTopic(
          env, pushAuth,
          'daily_wisdom',
          '💡 Tägliche Weisheit',
          wisdom,
          { type: 'daily_wisdom' },
        );
        console.log('cron daily-wisdom:', JSON.stringify(result));
      }
    } catch (e) {
      console.error('cron daily-wisdom failed:', e.message);
    }

    // 📊 v103 (1.6) Weekly Summary -- Sunday 10:00 UTC. Aggregates
    // counts (new users, messages last 7 days) and broadcasts.
    try {
      const nowUTC = new Date();
      if (nowUTC.getUTCDay() === 0 &&
          nowUTC.getUTCHours() === 10 &&
          nowUTC.getUTCMinutes() < 5) {
        const cutoff = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)
          .toISOString();
        const [usersRes, msgsRes] = await Promise.all([
          fetch(
            `${SUPABASE_URL}/rest/v1/profiles?select=id&created_at=gte.${cutoff}&limit=1`,
            { headers: { ...pushAuth, 'Prefer': 'count=exact' } },
          ),
          fetch(
            `${SUPABASE_URL}/rest/v1/chat_messages?select=id&created_at=gte.${cutoff}&limit=1`,
            { headers: { ...pushAuth, 'Prefer': 'count=exact' } },
          ),
        ]);
        const newUsers = parseInt(
          usersRes.headers.get('content-range')?.split('/')[1] || '0',
        );
        const newMsgs = parseInt(
          msgsRes.headers.get('content-range')?.split('/')[1] || '0',
        );
        const summary =
          'Letzte 7 Tage: ' + newUsers + ' neue User · ' +
          newMsgs + ' Nachrichten.';
        const result = await sendPushToTopic(
          env, pushAuth,
          'weekly_summary',
          '📊 Dein Wochenrückblick',
          summary,
          { type: 'weekly_summary', new_users: newUsers, messages: newMsgs },
        );
        console.log('cron weekly-summary:', JSON.stringify(result));
      }
    } catch (e) {
      console.error('cron weekly-summary failed:', e.message);
    }
}
