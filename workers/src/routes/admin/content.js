import { WELT_THEMEN, schlageThemenVor, titelListe } from '../../lib/artikel-themen.js';
import { berlinDate } from '../../lib/actor.js';
import { containsFilter, logAudit } from '../../lib/admin-helpers.js';
import { articleImage } from '../../lib/article-images.js';
import { insertAll, readAll } from '../../lib/rest-pages.js';
import { AI_BUSY_MSG, aiJson } from '../../lib/ai.js';
import { TON } from '../../lib/ton.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { getFcmAccessToken } from '../../lib/fcm.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
// Article routes. Matched exactly, because loose includes() checks caught
// other admin routes such as /feature-flags/:key and /content/rows.
export const ARTICLE_LIST = /^\/api\/admin\/content\/(?!(?:tables|rows|row)$)[\w-]+$/;
export const ARTICLE_ITEM = /^\/api\/admin\/content\/[\w-]+\/[^/]+$/;
export const ARTICLE_FEATURE = /^\/api\/admin\/content\/[\w-]+\/[^/]+\/feature$/;
export const ARTICLE_VERIFY = /^\/api\/admin\/content\/[\w-]+\/[^/]+\/verify$/;

/**
 * When an article goes public. `publish_at` in the future plans it, anything
 * else clears a plan. Returns { fields } or { error }.
 */
export function publishFields(body, now = Date.now()) {
  if (!body?.publish_at) return { fields: { publish_at: null } };
  const at = Date.parse(body.publish_at);
  if (!Number.isFinite(at)) return { error: 'Diesen Zeitpunkt verstehe ich nicht.' };
  if (at <= now) return { error: 'Der Zeitpunkt liegt in der Vergangenheit.' };
  if (at > now + 366 * 86400000) return { error: 'Bitte höchstens ein Jahr im Voraus planen.' };
  return { fields: { publish_at: new Date(at).toISOString(), is_published: false, published_at: null } };
}

export async function handleAdminContent(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ── GET /api/admin/articles  (globale Artikel-Liste fuer Admin) ──
      // ?world=materie|energie|vorhang|ursprung  optional Filter
      // ?status=published|unpublished|all  (default: all)
      // ?limit=100
      if (method === 'GET' && path === '/api/admin/articles') {
        try {
          const world = url.searchParams.get('world');
          const status = url.searchParams.get('status') || 'all';
          const limit = Math.min(200, parseInt(url.searchParams.get('limit') || '100'));
          let filter = '';
          if (world && ['materie','energie','vorhang','ursprung'].includes(world)) {
            filter += `&world=eq.${world}`;
          }
          if (status === 'published') filter += '&is_published=eq.true';
          else if (status === 'unpublished') filter += '&is_published=eq.false';
          const search = containsFilter(url.searchParams.get('q'), ['title', 'excerpt']);
          if (search) filter += `&${search}`;
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/articles?select=id,title,excerpt,content,world,category,tags,username,is_published,is_featured,published_at,publish_at,image_url,image_credit,view_count,created_at,updated_at${filter}&order=created_at.desc&limit=${limit}`,
            { headers: svcHeaders }
          );
          if (!res.ok) return errorResponse(`Supabase ${res.status}`, res.status);
          const rows = await res.json().catch(() => []);
          return jsonResponse({ success: true, articles: Array.isArray(rows) ? rows : [] });
        } catch (e) { return errorResponse(`articles-Fehler: ${e.message}`); }
      }

      // ── PATCH /api/admin/articles/:id  (Artikel-Felder editieren) ──
      // Body: { title?, content?, excerpt?, is_published?, is_featured? }
      if (method === 'PATCH' && /^\/api\/admin\/articles\/[^/]+$/.test(path)) {
        try {
          const articleId = path.split('/')[4];
          if (!articleId) return errorResponse('articleId fehlt', 400);
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const allowed = ['title', 'content', 'excerpt', 'is_published', 'is_featured', 'image_url', 'image_credit'];
          const patch = {};
          for (const k of allowed) {
            if (k in body) patch[k] = body[k];
          }
          if (Object.keys(patch).length === 0 && !('publish_at' in body)) return errorResponse('Es wurde nichts geändert.', 400);
          if ('image_url' in patch) {
            const img = articleImage(patch.image_url);
            if (!img.ok) return errorResponse('Diese Bildadresse geht nicht.', 400);
            patch.image_url = img.value;
            patch.image_credit = img.value ? String(patch.image_credit || '').slice(0, 300) || null : null;
          }
          if (patch.is_published === true) patch.published_at = new Date().toISOString();
          if ('publish_at' in body) {
            const plan = publishFields(body);
            if (plan.error) return errorResponse(plan.error, 400);
            Object.assign(patch, plan.fields);
          } else if ('is_published' in patch) {
            patch.publish_at = null;
          }
          patch.updated_at = new Date().toISOString();
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/articles?id=eq.${encodeURIComponent(articleId)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify(patch),
            }
          );
          if (!res.ok) {
            return errorResponse('Der Artikel ließ sich nicht ändern. Bitte nochmal versuchen.', res.status);
          }
          const changed = await res.json().catch(() => []);
          if (!Array.isArray(changed) || !changed.length) return errorResponse('Diesen Artikel gibt es nicht mehr.', 404);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'article_edit',
            target_id: articleId,
            details: { title: changed[0].title, fields: Object.keys(patch).filter(k => k !== 'updated_at') },
          });
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`article-PATCH-Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // B3: KI-ARTIKEL-WERKSTATT (2026-06-07)
      //   POST /api/admin/article-workshop/topics   { world, known? }
      //   POST /api/admin/article-workshop/generate { topic, world }
      //   POST /api/admin/article-workshop/expand   { title, content, world }
      //   POST /api/admin/article-workshop/save     { title, content, world, ... }
      // ════════════════════════════════════════════════════════════════
      if (method === 'POST' && path.startsWith('/api/admin/article-workshop/')) {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Content-Editor-Rolle erforderlich', 403);
        }
        const action = path.split('/').pop();
        const worldList = Object.keys(WELT_THEMEN);
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = worldList.includes(body?.world) ? body.world : 'materie';

          if (action === 'topics') {
            const rows = async (q) => {
              const r = await fetch(`${SUPABASE_URL}/rest/v1/${q}`, { headers: svcHeaders });
              return r.ok ? r.json().catch(() => []) : [];
            };
            const [articles, questions] = await Promise.all([
              rows('articles?select=title&order=created_at.desc&limit=200'),
              rows(`wissen_luecken?select=frage,anzahl&welt=eq.${world}&order=anzahl.desc&limit=15`),
            ]);
            const themen = await schlageThemenVor(env, {
              world,
              vorhanden: [...articles.map((a) => a.title), ...titelListe(body?.known)],
              fragen: questions.map((q) => q.frage),
            });
            if (!themen.length) return errorResponse('Gerade kam kein neues Thema. Bitte nochmal versuchen.', 502);
            return jsonResponse({ success: true, world, topics: themen });
          }

          if (action === 'generate') {
            const topic = String(body?.topic || '').trim();
            if (topic.length < 3) return errorResponse('topic fehlt', 400);
            const system = [
              'Du bist Redakteur der App Weltenbibliothek.',
              `Der Artikel erscheint in der Welt ${world}: ${WELT_THEMEN[world]}.`,
              'Schreibe einen fundierten, gut lesbaren Artikel in einfacher Sprache mit richtigen Umlauten.',
              'Keine reißerischen Überschriften, keine Floskeln. Trenne Belegtes von Vermutungen.',
              ...(world === 'materie' || world === 'vorhang' ? [TON] : []),
              'Erfinde keine Zahlen, Zitate, Quellen oder Internetadressen.',
              'Antworte als JSON-Objekt:',
              '{ "title" (höchstens 90 Zeichen), "excerpt" (1 bis 2 Sätze, worum es geht),',
              '  "content" (600 bis 1200 Wörter, Markdown: ## Überschriften, **fett**, Listen mit -, keine Tabellen),',
              '  "category" (1 Wort), "tags" (Array aus 3 bis 6 Schlagworten) }.',
              'Alles auf Deutsch.',
            ].join('\n');
            const a = await aiJson(env, system, `Thema: ${topic}`, 2400);
            return jsonResponse({
              success: true,
              article: {
                title: String(a.title || topic).slice(0, 200),
                excerpt: String(a.excerpt || '').slice(0, 400),
                content: String(a.content || ''),
                category: String(a.category || '').slice(0, 60),
                tags: Array.isArray(a.tags) ? a.tags.map(String).slice(0, 6) : [],
                world,
              },
            });
          }

          if (action === 'expand') {
            const title = String(body?.title || '').trim();
            const content = String(body?.content || '').trim();
            if (!title && !content) return errorResponse('title/content noetig', 400);
            const system = [
              'Du baust einen bestehenden Artikel der App Weltenbibliothek spürbar aus.',
              'Vertiefe die Gedanken, ergänze Beispiele, behalte Thema und Stil bei. Richtige Umlaute.',
              ...(world === 'materie' || world === 'vorhang' ? [TON] : []),
              'Erfinde keine Zahlen, Zitate, Quellen oder Internetadressen. Keine Tabellen.',
              'Antworte als JSON-Objekt: { "title", "excerpt", "content" (Markdown), "category", "tags" (Array) }. Deutsch.',
            ].join('\n');
            const a = await aiJson(env, system, `Titel: ${title}\n\nInhalt:\n${content}`, 2600);
            return jsonResponse({
              success: true,
              article: {
                title: String(a.title || title).slice(0, 200),
                excerpt: String(a.excerpt || '').slice(0, 400),
                content: String(a.content || content),
                category: String(a.category || '').slice(0, 60),
                tags: Array.isArray(a.tags) ? a.tags.map(String).slice(0, 6) : [],
                world,
              },
            });
          }

          if (action === 'save') {
            const title = String(body?.title || '').trim();
            const content = String(body?.content || '').trim();
            if (!title || !content) return errorResponse('Titel und Text dürfen nicht leer sein.', 400);
            const editId = body?.edit_id ? String(body.edit_id) : null;
            const isPublished = body?.is_published !== false;
            const category = body?.category ? String(body.category).slice(0, 60) : null;
            const tags = Array.isArray(body?.tags) ? body.tags.map(String).slice(0, 8) : [];
            const excerpt = body?.excerpt ? String(body.excerpt).slice(0, 400) : null;
            const plan = body?.publish_at ? publishFields(body) : { fields: {} };
            if (plan.error) return errorResponse(plan.error, 400);
            const image = {};
            if (body && 'image_url' in body) {
              const img = articleImage(body.image_url);
              if (!img.ok) return errorResponse('Diese Bildadresse geht nicht.', 400);
              image.image_url = img.value;
              image.image_credit = img.value ? String(body.image_credit || '').slice(0, 300) || null : null;
            }

            if (editId) {
              const now = new Date().toISOString();
              const patch = { title, content, world, updated_at: now, ...image };
              if (category) patch.category = category;
              if (tags.length) patch.tags = tags;
              if (excerpt) patch.excerpt = excerpt;
              if (typeof body?.is_published === 'boolean') {
                patch.is_published = isPublished;
                patch.publish_at = null;
                if (isPublished && body?.was_published !== true) patch.published_at = now;
              }
              Object.assign(patch, plan.fields);
              const r = await fetch(`${SUPABASE_URL}/rest/v1/articles?id=eq.${encodeURIComponent(editId)}&select=id,is_published,publish_at`,
                { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=representation' }, body: JSON.stringify(patch) });
              if (!r.ok) return errorResponse('Der Artikel ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
              const changed = await r.json().catch(() => []);
              if (!changed?.[0]) return errorResponse('Diesen Artikel gibt es nicht mehr.', 404);
              logAudit(svcHeaders, { admin_username: caller.username, action: 'article_ai_update', target_id: editId, details: { world, title } });
              return jsonResponse({ success: true, action: 'updated', id: editId, world, is_published: changed[0].is_published === true, publish_at: changed[0].publish_at || null });
            }

            // Slug aus Titel + kurzer Zufallssuffix (Eindeutigkeit).
            const slug = title.toLowerCase()
              .replace(/[äöüß]/g, (c) => ({ 'ä': 'ae', 'ö': 'oe', 'ü': 'ue', 'ß': 'ss' }[c]))
              .replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 60)
              + '-' + Math.random().toString(36).slice(2, 7);
            const row = {
              title, slug, content, excerpt, world,
              username: caller.username || 'Redaktion',
              category: category || 'Wissen', tags,
              is_published: isPublished,
              published_at: isPublished ? new Date().toISOString() : null,
              ...image, ...plan.fields,
            };
            const r = await fetch(`${SUPABASE_URL}/rest/v1/articles`,
              { method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=representation' }, body: JSON.stringify(row) });
            const created = r.ok ? await r.json().catch(() => []) : [];
            if (!created?.[0]?.id) return errorResponse('Der Artikel ließ sich nicht speichern. Bitte nochmal versuchen.', 502);
            logAudit(svcHeaders, { admin_username: caller.username, action: 'article_ai_create', target_id: created?.[0]?.id, details: { world, title } });
            return jsonResponse({ success: true, action: 'created', id: created[0].id, slug, world, is_published: created[0].is_published === true, publish_at: created[0].publish_at || null });
          }

          return errorResponse('Unbekannte Aktion', 404);
        } catch (e) {
          const busy = e?.message === AI_BUSY_MSG;
          return errorResponse(busy ? AI_BUSY_MSG : 'Das hat nicht geklappt. Bitte nochmal versuchen.', busy ? 503 : 502);
        }
      }

      // ── GET /api/admin/push/stats  (Zustellstatistiken notification_queue) ──
      if (method === 'GET' && path === '/api/admin/push/stats') {
        try {
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
          const svcH = { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'count=exact' };
          const [sentRes, failedRes, pendingRes] = await Promise.all([
            fetch(`${SUPABASE_URL}/rest/v1/notification_queue?status=eq.sent&select=id`, { headers: svcH }),
            fetch(`${SUPABASE_URL}/rest/v1/notification_queue?status=eq.failed&select=id`, { headers: svcH }),
            fetch(`${SUPABASE_URL}/rest/v1/notification_queue?status=eq.pending&select=id`, { headers: svcH }),
          ]);
          const getCount = (res) => {
            const h = res.headers.get('content-range');
            if (h) { const m = h.match(/\/(\d+)/); if (m) return parseInt(m[1]); }
            return 0;
          };
          const since7d = new Date(Date.now() - 7 * 86400000).toISOString();
          const recentRes = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue?created_at=gte.${since7d}&select=status,created_at`,
            { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
          );
          const recentRows = recentRes.ok ? await recentRes.json().catch(() => []) : [];
          const byDay = {};
          for (const r of (Array.isArray(recentRows) ? recentRows : [])) {
            if (!r.created_at) continue;
            const d = berlinDate(new Date(r.created_at));
            byDay[d] = byDay[d] || { sent: 0, failed: 0, pending: 0 };
            byDay[d][r.status] = (byDay[d][r.status] || 0) + 1;
          }
          const daily = [];
          for (let i = 6; i >= 0; i--) {
            const d = berlinDate(new Date(Date.now() - i * 86400000));
            daily.push({ date: d, ...(byDay[d] || { sent: 0, failed: 0, pending: 0 }) });
          }
          // 2026-06-07: FCM-Konfigurationsstatus mitliefern, damit das
          // Dashboard sofort sieht ob echte Pushes ueberhaupt rausgehen
          // koennen. 'ok' = Secret valide, 'invalid' = gesetzt aber
          // fehlerhaft (haeufigste Ursache fuer "Push kommt nicht an"),
          // 'missing' = kein Secret (nur In-App-Polling).
          let fcmStatus = 'missing';
          let fcmError = null;
          try {
            const tok = await getFcmAccessToken(env);
            fcmStatus = tok ? 'ok' : 'missing';
          } catch (e) {
            fcmStatus = 'invalid';
            fcmError = e.message;
          }
          // Geraete-Zahl (ohne Tokens kann kein Push zugestellt werden).
          let deviceCount = 0;
          try {
            const devRes = await fetch(
              `${SUPABASE_URL}/rest/v1/user_devices?fcm_token=not.is.null&select=id`,
              { headers: svcH });
            deviceCount = getCount(devRes);
          } catch (_) {}
          return jsonResponse({
            success: true,
            total_sent: getCount(sentRes),
            total_failed: getCount(failedRes),
            total_pending: getCount(pendingRes),
            fcm_status: fcmStatus,
            fcm_error: fcmError,
            registered_devices: deviceCount,
            daily,
          });
        } catch (e) { return errorResponse(`push-stats-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/content/:world ───────────────────────
      // Exact patterns: /content/tables, /content/rows and /content/row
      // belong to tools.js and must not land here.
      if (method === 'GET' && ARTICLE_LIST.test(path)) {
        try {
          const world = path.split('/')[4];
          const limit = url.searchParams.get('limit') || '50';
          const status = url.searchParams.get('status');
          let supaPath = `/rest/v1/articles?select=id,title,world,username,view_count,is_published,is_featured,created_at&world=eq.${world}&order=created_at.desc&limit=${limit}`;
          if (status === 'featured') supaPath += '&is_featured=eq.true';
          if (status === 'verified') supaPath += '&is_published=eq.true';
          const res = await fetch(`${SUPABASE_URL}${supaPath}`, { headers: svcHeaders });
          const data = await res.json().catch(() => []);
          const content = (Array.isArray(data) ? data : []).map(a => ({
            content_id: a.id, title: a.title || 'Unbekannt',
            author_username: a.username || 'Unbekannt',
            is_featured: a.is_featured ? 1 : 0,
            is_verified: a.is_published ? 1 : 0,
            view_count: a.view_count || 0, world: a.world, created_at: a.created_at,
          }));
          return jsonResponse({ success: true, content });
        } catch (e) { return jsonResponse({ success: true, content: [] }); }
      }

      // ── POST/PATCH /api/admin/content/:world/:id/feature ────
      if (method === 'POST' && ARTICLE_FEATURE.test(path)) {
        try {
          const parts = path.split('/');
          const contentId = parts[parts.length - 2];
          // Toggle featured
          const cur = await fetch(`${SUPABASE_URL}/rest/v1/articles?select=is_featured&id=eq.${contentId}&limit=1`, { headers: svcHeaders });
          const curData = await cur.json().catch(() => []);
          const curFeatured = Array.isArray(curData) && curData[0] ? curData[0].is_featured : false;
          await fetch(`${SUPABASE_URL}/rest/v1/articles?id=eq.${contentId}`, {
            method: 'PATCH', headers: svcHeaders,
            body: JSON.stringify({ is_featured: !curFeatured }),
          });
          return jsonResponse({ success: true, is_featured: !curFeatured });
        } catch (e) { return errorResponse(`Feature-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/content/:world/:id/verify ───────────
      if (method === 'POST' && ARTICLE_VERIFY.test(path)) {
        try {
          const parts = path.split('/');
          const contentId = parts[parts.length - 2];
          const cur = await fetch(`${SUPABASE_URL}/rest/v1/articles?select=is_published&id=eq.${contentId}&limit=1`, { headers: svcHeaders });
          const curData = await cur.json().catch(() => []);
          const curVerified = Array.isArray(curData) && curData[0] ? curData[0].is_published : false;
          await fetch(`${SUPABASE_URL}/rest/v1/articles?id=eq.${contentId}`, {
            method: 'PATCH', headers: svcHeaders,
            body: JSON.stringify({ is_published: !curVerified }),
          });
          return jsonResponse({ success: true, is_verified: !curVerified });
        } catch (e) { return errorResponse(`Verify-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/content/:world/:id ────────────────
      if (method === 'DELETE' && ARTICLE_ITEM.test(path)) {
        try {
          const parts = path.split('/');
          const contentId = parts[parts.length - 1];
          if (!caller.isHighPrivilege) return errorResponse('Nur Admins dürfen Artikel löschen.', 403, 'insufficient_privilege');
          const r = await fetch(`${SUPABASE_URL}/rest/v1/articles?id=eq.${encodeURIComponent(contentId)}&select=id,title,world`, {
            method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=representation' },
          });
          if (!r.ok) return errorResponse('Der Artikel ließ sich nicht löschen. Bitte nochmal versuchen.', 502);
          const gone = (await r.json().catch(() => []))[0];
          if (!gone) return errorResponse('Diesen Artikel gibt es nicht mehr.', 404);
          logAudit(svcHeaders, {
            admin_username: caller.username, action: 'article_delete', target_id: contentId,
            world: gone.world, details: { title: gone.title },
          });
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`Delete-Content-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/push/broadcast  (Admin sendet Push an Zielgruppe) ──
      // Body: { target: 'all'|'materie'|'energie'|'user', userId?, title, body, deeplink? }
      // Enqueued Notifications in notification_queue für alle Empfänger,
      // Cron-Dispatcher drained sie via FCM innerhalb von max. 5 Min.
      if (method === 'POST' && path === '/api/admin/push/broadcast') {
        try {
          const anonKey = env.SUPABASE_ANON_KEY || '';
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;
          const svcH = { 'Content-Type': 'application/json', 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
          const body = await request.json();
          const target = (body.target || 'all').toString();
          const title = (body.title || '').toString().trim();
          const msgBody = (body.body || '').toString().trim();
          const deeplink = (body.deeplink || '').toString();
          if (!title || !msgBody) return errorResponse('title und body sind pflicht', 400);
          // Same rule as /api/push/broadcast: only admins reach many users.
          if (target !== 'user' && !caller.isHighPrivilege) {
            return errorResponse('Nur Admins dürfen an viele Nutzer senden', 403, 'insufficient_privilege');
          }

          // Empfänger-Liste aus profiles holen.
          // world_preference-Spalte existiert nicht -> nur world filtern.
          // v103 Phase 4e: 'admins' und 'active' als neue Targets.
          let filter = '';
          if (target === 'materie' || target === 'energie' || target === 'vorhang' || target === 'ursprung') {
            filter = `&world=eq.${target}`;
          } else if (target === 'user' && body.userId) {
            filter = `&id=eq.${body.userId}`;
          } else if (target === 'admins') {
            // Alle Admin-Rollen
            filter = `&role=in.(admin,root_admin,root-admin,moderator,content_editor)`;
          } else if (target === 'active') {
            // Aktive User: last_seen_at in den letzten 7 Tagen
            const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 3600 * 1000).toISOString();
            filter = `&last_seen_at=gte.${sevenDaysAgo}`;
          }
          // AUDIT-FIX 2026-06-07: auch legacy_user_id mitziehen, damit
          // InvisibleAuth-User (Geraet unter legacy_user_id registriert)
          // den Broadcast erhalten. Der Dispatcher matcht beide Identitaeten.
          const recipients = await readAll(`profiles?select=id,legacy_user_id${filter}&order=id.asc`, svcH);
          const valid = (Array.isArray(recipients) ? recipients : [])
            .filter(r => r.id && !r.id.startsWith('00000000-'));
          if (valid.length === 0) {
            return jsonResponse({ success: true, enqueued: 0, recipients: 0, target, note: 'keine Empfänger' });
          }

          // Bulk-Insert in notification_queue (data.type=admin_broadcast damit
          // der Client-Pref-Filter + Realtime greift).
          const now = new Date().toISOString();
          const rows = valid.map(r => ({
            user_id: r.id,
            legacy_user_id: r.legacy_user_id || null,
            title,
            body: msgBody,
            data: deeplink
              ? { deeplink, type: 'admin_broadcast', source: 'admin_broadcast' }
              : { type: 'admin_broadcast', source: 'admin_broadcast' },
            status: 'pending',
            created_at: now,
          }));
          // Only a look: how many people would get it.
          if (body.dry_run === true) return jsonResponse({ success: true, dry_run: true, recipients: valid.length, target });
          const stored = await insertAll('notification_queue', rows, svcH);
          if (stored === 0) return errorResponse('Die Mitteilung ließ sich nicht verschicken. Bitte nochmal versuchen.', 502);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'push_broadcast',
            details: { target, title, recipients: stored },
          });
          return jsonResponse({ success: true, enqueued: stored, missed: rows.length - stored, target });
        } catch (e) { return errorResponse(`Broadcast-Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/push/history  (Verlauf/Statistik leeren, Admin+) ──
      // ?scope=broadcast (default) -> nur admin_broadcast-Eintraege
      // ?scope=failed            -> alle fehlgeschlagenen Queue-Zeilen
      //                             (raeumt den "Push-Fehler"-Zaehler im Dashboard)
      // ?scope=pending           -> alle ausstehenden Queue-Zeilen
      //                             (raeumt den "Ausstehend"-Zaehler, z.B. stuck-Backlog)
      // ?scope=all               -> alle erledigten (sent+failed) Queue-Zeilen
      // ?scope=everything        -> ALLE Queue-Zeilen (sent+failed+pending) - Voll-Reset
      if (method === 'DELETE' && path === '/api/admin/push/history') {
        try {
          if (!['admin', 'root_admin'].includes(caller.role)) {
            return errorResponse('Keine Berechtigung', 403);
          }
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
          const svcH = { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
          const scope = url.searchParams.get('scope') || 'broadcast';
          let filter;
          if (scope === 'failed') {
            filter = 'status=eq.failed';
          } else if (scope === 'pending') {
            filter = 'status=eq.pending';
          } else if (scope === 'all') {
            filter = 'status=in.(sent,failed)';
          } else if (scope === 'everything') {
            // Voll-Reset: alle Zeilen. PostgREST verlangt einen Filter -> id!=null
            // matched alle Zeilen (id ist NOT NULL).
            filter = 'id=not.is.null';
          } else {
            filter = 'data->>source=eq.admin_broadcast';
          }
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue?${filter}`,
            { method: 'DELETE', headers: svcH },
          );
          if (!res.ok && res.status !== 204) {
            return errorResponse(`Loeschen fehlgeschlagen: ${res.status}`);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'push_history_clear',
            details: { scope },
          });
          return jsonResponse({ success: true, scope });
        } catch (e) { return errorResponse(`History-Delete-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/push/history  (letzte 50 broadcast-Aktionen) ──
      if (method === 'GET' && path === '/api/admin/push/history') {
        try {
          const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
          const svcH = { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` };
          // Group by title+body+created_at-minute → broadcast-aggregierter View
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/notification_queue?select=title,body,created_at,status&data->>source=eq.admin_broadcast&order=created_at.desc&limit=500`,
            { headers: svcH }
          );
          if (!res.ok) return errorResponse(`History ${res.status}`);
          const all = await res.json().catch(() => []);
          // Aggregate by (title, body, created_at[:16]) → 1 broadcast pro Minute
          const groups = new Map();
          for (const r of (Array.isArray(all) ? all : [])) {
            const key = `${r.title}|${r.body}|${(r.created_at || '').substring(0, 16)}`;
            if (!groups.has(key)) {
              groups.set(key, { title: r.title, body: r.body, created_at: r.created_at, sent: 0, failed: 0, pending: 0 });
            }
            const g = groups.get(key);
            const s = (r.status || 'pending');
            if (s === 'sent') g.sent++;
            else if (s === 'failed') g.failed++;
            else g.pending++;
          }
          const list = Array.from(groups.values()).slice(0, 50);
          return jsonResponse({ success: true, broadcasts: list });
        } catch (e) { return errorResponse(`History-Fehler: ${e.message}`); }
      }
    return NO_MATCH;
}
