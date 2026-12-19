import { clampInt, pgValue } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleContentRoutes(request, env, ctx, url, path, method) {

    // ── Artikel ───────────────────────────────────────────────
    if (path === '/api/articles') {
      const params = url.searchParams;
      let supaPath = '/rest/v1/articles?select=*&is_published=eq.true&order=created_at.desc';
      if (params.get('world')) supaPath += `&world=eq.${pgValue(params.get('world'))}`;
      if (params.get('realm')) supaPath += `&world=eq.${pgValue(params.get('realm'))}`;
      if (params.get('category')) supaPath += `&category=eq.${pgValue(params.get('category'))}`;
      const limit = clampInt(params.get('limit'), 50, 1, 200);
      const offset = clampInt(params.get('offset'), 0, 0, 100000);
      supaPath += `&limit=${limit}&offset=${offset}`;
      // v5.44.2: 120s Edge-Cache - Artikel-Liste ist semi-statisch.
      return proxyToSupabase(request, env, supaPath, 'GET', null, null, 120);
    }

    // ── Tages-Featured ────────────────────────────────────────
    if (path === '/api/daily-featured') {
      const world = url.searchParams.get('world') || 'materie';
      const supaPath = `/rest/v1/articles?select=*&is_published=eq.true&world=eq.${pgValue(world)}&order=created_at.desc&limit=1`;
      // v5.44.2: 600s Edge-Cache - Tages-Featured aendert sich nur taeglich.
      return proxyToSupabase(request, env, supaPath, 'GET', null, null, 600);
    }

    // ── POST /api/reports  (User-Reports einreichen — public) ──
    // Body: { user_id?, username?, type, severity?, title, body?, target_id?, screenshot_url?, context? }
    if (path === '/api/reports' && method === 'POST') {
      try {
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
        const body = await request.json().catch(() => ({}));
        const type = String(body.type || '').toLowerCase();
        if (!['bug','content','feedback','voice'].includes(type)) {
          return errorResponse('type muss bug|content|feedback|voice sein', 400);
        }
        const title = String(body.title || '').trim().slice(0, 200);
        if (!title) return errorResponse('title pflicht', 400);
        // Reserved for the worker's own moderation of source patterns.
        if (String(body.target_id || '').trim().toLowerCase().startsWith('quelle_muster:')) {
          return errorResponse('target_id nicht erlaubt', 400);
        }
        const payload = {
          user_id: body.user_id ? String(body.user_id).slice(0, 200) : null,
          username: body.username ? String(body.username).slice(0, 80) : null,
          type,
          severity: ['low','medium','high','critical'].includes(body.severity) ? body.severity : 'medium',
          title,
          body: body.body ? String(body.body).slice(0, 4000) : null,
          target_id: body.target_id ? String(body.target_id).slice(0, 200) : null,
          screenshot_url: body.screenshot_url ? String(body.screenshot_url).slice(0, 500) : null,
          context: body.context && typeof body.context === 'object' ? body.context : {},
        };
        const r = await fetch(`${SUPABASE_URL}/rest/v1/user_reports`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'apikey': svcKey,
            'Authorization': `Bearer ${svcKey}`,
            'Prefer': 'return=representation',
          },
          body: JSON.stringify(payload),
        });
        if (!r.ok) {
          const txt = await r.text().catch(() => '');
          return errorResponse(`Supabase ${r.status}: ${txt.substring(0, 200)}`);
        }
        const created = await r.json().catch(() => []);
        return jsonResponse({ success: true, report: Array.isArray(created) ? created[0] : created });
      } catch (e) { return errorResponse(`Report-Insert-Fehler: ${e.message}`); }
    }
    return NO_MATCH;
}
