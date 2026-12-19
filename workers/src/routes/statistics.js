import { verifyAdminCaller } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleStatisticsRoutes(request, env, ctx, url, path, method) {

    // ── Statistiken ───────────────────────────────────────────
    if (path === '/api/statistics' || path.startsWith('/api/statistics')) {
      // Real counts from the database. A number that cannot be counted is
      // null, never an estimate.
      const realmRaw = url.searchParams.get('realm') || url.searchParams.get('world') || 'materie';
      const realm = ['materie', 'energie', 'vorhang', 'ursprung'].includes(realmRaw) ? realmRaw : 'materie';
      const key = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
      const headers = { 'apikey': key, 'Authorization': `Bearer ${key}`, 'Prefer': 'count=exact' };
      const dayAgo = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
      const count = async (table, filters) => {
        try {
          const r = await fetch(`${SUPABASE_URL}/rest/v1/${table}?select=id${filters}&limit=1`, { headers });
          if (!r.ok) return null;
          const total = Number((r.headers.get('content-range') || '').split('/')[1]);
          return Number.isFinite(total) ? total : null;
        } catch (_) {
          return null;
        }
      };
      try {
        const [totalArticles, newToday, researchSessions, bookmarkedTopics, sharedFindings, activeUsers, catRes] =
          await Promise.all([
            count('articles', `&is_published=eq.true&world=eq.${realm}`),
            count('articles', `&is_published=eq.true&world=eq.${realm}&created_at=gte.${dayAgo}`),
            count('research_documents', ''),
            count('bookmarks', ''),
            count('shared_investigations', ''),
            count('profiles', `&last_seen_at=gte.${dayAgo}`),
            fetch(`${SUPABASE_URL}/rest/v1/articles?select=category&is_published=eq.true&world=eq.${realm}&limit=1000`,
              { headers: { 'apikey': key, 'Authorization': `Bearer ${key}` } }).catch(() => null),
          ]);
        const categoryCounts = {};
        const cats = catRes && catRes.ok ? await catRes.json().catch(() => []) : [];
        for (const a of Array.isArray(cats) ? cats : []) {
          const cat = a.category || 'allgemein';
          categoryCounts[cat] = (categoryCounts[cat] || 0) + 1;
        }
        return jsonResponse({
          statistics: {
            totalArticles, researchSessions, bookmarkedTopics, sharedFindings, activeUsers, newToday,
            categoryCounts,
          },
        });
      } catch (e) {
        console.error('statistics', e?.message);
        return errorResponse('Die Zahlen sind gerade nicht abrufbar.', 503);
      }
    }

    // ── Admin-Prüfung ─────────────────────────────────────────
    if (path.startsWith('/api/admin/check')) {
      try {
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
        let username = null;

        if (method === 'GET') {
          // Path: /api/admin/check/:world/:username
          const parts = path.split('/');
          // parts = ['', 'api', 'admin', 'check', world, username]
          username = parts.length >= 6 ? decodeURIComponent(parts[5]) : null;
        } else if (method === 'POST') {
          const body = await request.json().catch(() => ({}));
          username = body.username || null;
        }

        if (!username) return jsonResponse({ success: false, isAdmin: false, isRootAdmin: false });

        // Root-Admin by hardcoded username
        const ROOT_ADMIN_USERNAME = 'Weltenbibliothek';
        if (username.toLowerCase() === ROOT_ADMIN_USERNAME.toLowerCase()) {
          return jsonResponse({ success: true, isAdmin: true, isRootAdmin: true, role: 'root_admin' });
        }

        // Lookup from profiles table by username
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/profiles?select=role,username&username=eq.${encodeURIComponent(username)}&limit=1`,
          { headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` } }
        );
        const data = await res.json().catch(() => []);
        const profile = Array.isArray(data) ? data[0] : data;
        const role = profile?.role || 'user';
        const isAdmin = ['admin', 'root_admin', 'root-admin', 'content_editor'].includes(role);
        const isRootAdmin = ['root_admin', 'root-admin'].includes(role);
        return jsonResponse({ success: true, isAdmin, isRootAdmin, role });
      } catch (e) {
        return jsonResponse({ success: false, isAdmin: false, isRootAdmin: false });
      }
    }

    // ── Admin Dashboard ───────────────────────────────────────
    if (path === '/api/admin/dashboard') {
      const caller = await verifyAdminCaller(request, env);
      if (!caller) return errorResponse('Nicht autorisiert', 403);
      try {
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
        // Fetch stats in parallel
        const [usersRes, articlesRes, chatsRes] = await Promise.all([
          fetch(`${SUPABASE_URL}/rest/v1/profiles?select=id&limit=1`, {
            headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'count=exact' }
          }),
          fetch(`${SUPABASE_URL}/rest/v1/articles?select=id&limit=1`, {
            headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'count=exact' }
          }),
          fetch(`${SUPABASE_URL}/rest/v1/chat_messages?select=id&limit=1`, {
            headers: { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}`, 'Prefer': 'count=exact' }
          }),
        ]);
        const totalUsers = parseInt(usersRes.headers.get('content-range')?.split('/')[1] || '0');
        const totalArticles = parseInt(articlesRes.headers.get('content-range')?.split('/')[1] || '0');
        const totalMessages = parseInt(chatsRes.headers.get('content-range')?.split('/')[1] || '0');
        return jsonResponse({
          success: true,
          totalUsers,
          totalArticles,
          totalMessages,
          activeChats: totalMessages,
          pendingReports: 0,
        });
      } catch (e) {
        return jsonResponse({ success: false, error: e.message, totalUsers: 0, totalArticles: 0, activeChats: 0 });
      }
    }
    return NO_MATCH;
}
