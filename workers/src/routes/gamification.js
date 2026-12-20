import { extractJson } from '../lib/ai.js';
import { frageKis } from '../lib/ki-kette.js';
import { berlinDate, berlinHour, pgValue, resolveActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

import { searchYouTube } from '../lib/youtube_search.js';
// Skill XP per call.
export const SKILL_XP_MAX = 100;

/**
 * Pays module XP once per person and module through award_module_xp_once
 * (a unique record in the database). Returns the XP really paid, 0 when it
 * was paid before or the database refused.
 */
export async function awardModuleXpOnce(headers, actor, kind, moduleCode, xp) {
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/award_module_xp_once`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        p_user_id: actor.uid,
        p_profile_id: actor.profileId || actor.uid,
        p_kind: kind,
        p_module_code: String(moduleCode),
        p_amount: Number(xp) || 0,
      }),
    });
    if (!r.ok) return 0;
    const n = await r.json().catch(() => 0);
    return Number.isFinite(Number(n)) ? Number(n) : 0;
  } catch (_) {
    return 0;
  }
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleGamificationRoutes(request, env, ctx, url, path, method) {

    // ══════════════════════════════════════════════════════════════
    // 🎮 GAMIFICATION ENDPOINTS (Octalysis)
    // ══════════════════════════════════════════════════════════════

    // ── POST /api/gamification/add-xp ────────────────────────────
    if (path === '/api/gamification/add-xp' && method === 'POST') {
      try {
        // XP go to the verified caller, at most 100 per call, added in one
        // database step (no lost updates when two requests overlap).
        const actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an.', 401, 'auth_required');
        const body = await request.json().catch(() => null);
        if (!body || typeof body !== 'object') return errorResponse('Ungültige Anfrage.', 400);
        const { world, amount, reason } = body;

        if (!world || !amount) {
          return errorResponse('world und amount erforderlich', 400, 'MISSING_PARAM');
        }
        if (!['materie', 'energie', 'noir', 'genesis'].includes(world)) {
          return errorResponse('Ungültige Welt', 400, 'INVALID_PARAM');
        }
        if (typeof amount !== 'number' || !Number.isFinite(amount) || amount <= 0 || amount > SKILL_XP_MAX) {
          return errorResponse(`amount muss zwischen 1 und ${SKILL_XP_MAX} liegen`, 400, 'INVALID_PARAM');
        }
        const skillKey = typeof reason === 'string' && /^[a-z0-9_]{1,60}$/i.test(reason) ? reason : 'general_activity';
        const sbKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
        if (!sbKey) return errorResponse('XP sind gerade nicht möglich.', 503);
        const rpcRes = await fetch(`${SUPABASE_URL}/rest/v1/rpc/add_skill_xp`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'apikey': sbKey, 'Authorization': `Bearer ${sbKey}` },
          body: JSON.stringify({ p_user_id: actor.uid, p_world: world, p_skill_key: skillKey, p_amount: Math.floor(amount) }),
        });
        const record = await rpcRes.json().catch(() => null);
        if (!rpcRes.ok) return errorResponse('XP konnten nicht gespeichert werden.', 502);

        return jsonResponse({
          success: true,
          world,
          xp_added: Math.floor(amount),
          reason: skillKey,
          record,
        });
      } catch (e) {
        console.error('add-xp', e?.message);
        return errorResponse('XP konnten nicht gespeichert werden.', 500);
      }
    }

    // ── GET /api/gamification/artifacts ───────────────────────────
    if (path === '/api/gamification/artifacts' && method === 'GET') {
      try {
        const sbKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
        const worldFilter = url.searchParams.get('world');
        let query = `${SUPABASE_URL}/rest/v1/artifacts?select=*&order=rarity.desc,world.asc`;
        if (worldFilter) {
          query += `&or=(world.eq.${pgValue(worldFilter)},world.eq.universal)`;
        }

        const res = await fetch(query, {
          headers: {
            'apikey': sbKey,
            'Authorization': `Bearer ${sbKey}`,
          },
        });

        if (!res.ok) {
          return errorResponse('Artefakte konnten nicht geladen werden', 502);
        }

        const artifacts = await res.json();
        return jsonResponse({ artifacts, count: artifacts.length });
      } catch (e) {
        return errorResponse(`Artefakte-Fehler: ${e.message}`);
      }
    }

    // ── POST /api/gamification/draw-card ──────────────────────────
    if (path === '/api/gamification/draw-card' && method === 'POST') {
      try {
        const actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an.', 401, 'auth_required');
        const body = await request.json().catch(() => null);
        if (!body || typeof body !== 'object') return errorResponse('Ungültige Anfrage.', 400);
        const { cardType, cardIndex, titleDe, messageDe } = body;

        if (cardType === undefined || cardIndex === undefined) {
          return errorResponse('cardType und cardIndex erforderlich', 400, 'MISSING_PARAM');
        }
        if (!['wisdom', 'challenge', 'boost', 'mystery'].includes(cardType)) {
          return errorResponse('Ungültiger cardType', 400, 'INVALID_PARAM');
        }
        const index = Number(cardIndex);
        if (!Number.isInteger(index) || index < 0 || index > 999) {
          return errorResponse('Ungültiger cardIndex', 400, 'INVALID_PARAM');
        }

        const sbKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
        if (!sbKey) return errorResponse('Karten sind gerade nicht möglich.', 503);
        // One card per day in Germany, not per UTC day.
        const today = berlinDate();

        // One row per person and day (UNIQUE(user_id, drawn_at)): a second
        // card the same day is refused by the database, also when two
        // requests arrive together.
        const insertRes = await fetch(`${SUPABASE_URL}/rest/v1/daily_destiny_cards`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'apikey': sbKey,
            'Authorization': `Bearer ${sbKey}`,
            'Prefer': 'return=representation',
          },
          body: JSON.stringify({
            user_id: actor.uid,
            card_type: cardType,
            card_index: index,
            title_de: String(titleDe || '').slice(0, 200),
            message_de: String(messageDe || '').slice(0, 2000),
            drawn_at: today,
          }),
        });
        if (insertRes.status === 409) {
          return jsonResponse({
            success: false,
            message: 'Heute wurde bereits eine Karte gezogen',
            already_drawn: true,
          });
        }
        if (!insertRes.ok) return errorResponse('Die Karte konnte nicht gespeichert werden.', 502);
        let card = null;
        try { card = await insertRes.json(); } catch (_) {}

        return jsonResponse({
          success: true,
          card: Array.isArray(card) ? card[0] : card,
          drawn_at: today,
        });
      } catch (e) {
        console.error('draw-card', e?.message);
        return errorResponse('Die Karte konnte nicht gespeichert werden.', 500);
      }
    }

    // ─────────────────────────────────────────────────────────────
    // ── VORHANG (Welt 6) ─────────────────────────────────────────
    // ─────────────────────────────────────────────────────────────
    {
      const sbKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY;
      const sbHeaders = {
        'Content-Type': 'application/json',
        'apikey': sbKey,
        'Authorization': `Bearer ${sbKey}`,
      };

      // ── GET /api/vorhang/modules ────────────────────────────────
      // Returns all 30 Vorhang modules grouped by branch.
      // Optional query: ?user_id=<uuid> → includes user progress per module.
      if (path === '/api/vorhang/modules' && method === 'GET') {
        try {
          // Progress only for the person who is signed in.
          const userId = url.searchParams.has('user_id') ? (await resolveActor(request, env))?.uid : null;
          // U2: nur Metadaten laden (kein theory_content/case_study/
          // exercise_description/test_questions) -> Payload 264 KB -> ~35 KB.
          // Voller Inhalt wird lazy via /api/vorhang/module/:id nachgeladen.
          const listColumns =
            'id,module_code,branch,branch_order,title,subtitle,' +
            'xp_reward,is_boss_module,prerequisites';
          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/vorhang_modules?select=${listColumns}&order=branch_order.asc,module_code.asc`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) {
            const txt = await modRes.text().catch(() => '');
            return errorResponse(`Vorhang-Module konnten nicht geladen werden: ${txt}`, modRes.status);
          }
          const modules = await modRes.json();

          let progressMap = {};
          if (userId) {
            const progRes = await fetch(
              `${SUPABASE_URL}/rest/v1/user_vorhang_progress?user_id=eq.${encodeURIComponent(userId)}&select=*`,
              { headers: sbHeaders }
            );
            if (progRes.ok) {
              const progArr = await progRes.json();
              if (Array.isArray(progArr)) {
                for (const p of progArr) {
                  if (p && p.module_code) progressMap[p.module_code] = p;
                }
              }
            }
          }

          const branchOrder = [
            'Machtpsychologie',
            'Manipulationserkennung',
            'Verhandlung & Überzeugung',
            'Körpersprache & Nonverbales',
            'Strategisches Denken',
            'Schattenarbeit',
          ];
          const branches = {};
          for (const b of branchOrder) branches[b] = [];
          for (const m of modules) {
            const enriched = { ...m, progress: progressMap[m.module_code] || null };
            if (!branches[m.branch]) branches[m.branch] = [];
            branches[m.branch].push(enriched);
          }

          // Compute unlock-status per module
          const allCodes = new Set(modules.map(m => m.module_code));
          for (const b of Object.keys(branches)) {
            for (const m of branches[b]) {
              const prereqs = Array.isArray(m.prerequisites) ? m.prerequisites : [];
              const requiredCompleted = prereqs.filter(c => c !== m.module_code);
              const completedSet = new Set(
                Object.values(progressMap).filter(p => p.completed_at).map(p => p.module_code)
              );
              const unlocked = requiredCompleted.every(c => completedSet.has(c));
              m.is_unlocked = unlocked;
              m.is_completed = !!(progressMap[m.module_code] && progressMap[m.module_code].completed_at);
            }
          }

          const totalCount = modules.length;
          const completedCount = Object.values(progressMap).filter(p => p.completed_at).length;

          return jsonResponse({
            success: true,
            total: totalCount,
            completed: completedCount,
            progress_percent: totalCount > 0 ? Math.round((completedCount / totalCount) * 100) : 0,
            branches,
          });
        } catch (e) {
          return errorResponse(`Vorhang-Module Fehler: ${e.message}`);
        }
      }

      // ── GET /api/vorhang/module/:id ─────────────────────────────
      // :id is the module_code (e.g. "V-12"). Returns single module + user progress.
      if (path.startsWith('/api/vorhang/module/') && method === 'GET') {
        try {
          const moduleCode = decodeURIComponent(path.split('/api/vorhang/module/')[1] || '').trim();
          if (!moduleCode) return errorResponse('Modul-Code fehlt', 400, 'MISSING_MODULE_CODE');
          const userId = url.searchParams.get('user_id');

          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/vorhang_modules?module_code=eq.${encodeURIComponent(moduleCode)}&select=*&limit=1`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) {
            const txt = await modRes.text().catch(() => '');
            return errorResponse(`Modul konnte nicht geladen werden: ${txt}`, modRes.status);
          }
          const modArr = await modRes.json();
          if (!Array.isArray(modArr) || modArr.length === 0) {
            return errorResponse(`Modul '${moduleCode}' nicht gefunden`, 404, 'MODULE_NOT_FOUND');
          }
          const moduleData = modArr[0];

          let progress = null;
          if (userId) {
            const progRes = await fetch(
              `${SUPABASE_URL}/rest/v1/user_vorhang_progress?user_id=eq.${encodeURIComponent(userId)}&module_code=eq.${encodeURIComponent(moduleCode)}&select=*&limit=1`,
              { headers: sbHeaders }
            );
            if (progRes.ok) {
              const arr = await progRes.json();
              if (Array.isArray(arr) && arr.length > 0) progress = arr[0];
            }
          }

          return jsonResponse({ success: true, module: moduleData, progress });
        } catch (e) {
          return errorResponse(`Modul-Detail Fehler: ${e.message}`);
        }
      }

      // ── POST /api/vorhang/progress ──────────────────────────────
      // Body: { user_id, module_code, test_score?, test_passed?, completed? }
      // Upserts user_vorhang_progress and awards XP on first completion.
      if (path === '/api/vorhang/progress' && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          // Progress and XP belong to the verified caller.
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an, dann wird dein Fortschritt gespeichert.', 401, 'auth_required');
          const userId = actor.uid;
          const moduleCode = body.module_code || body.moduleCode;
          if (!moduleCode) {
            return errorResponse('module_code ist ein Pflichtfeld', 400, 'MISSING_PARAMS');
          }

          // Fetch module to know xp_reward
          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/vorhang_modules?module_code=eq.${encodeURIComponent(moduleCode)}&select=xp_reward,is_boss_module&limit=1`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) {
            const txt = await modRes.text().catch(() => '');
            return errorResponse(`Modul-Lookup fehlgeschlagen: ${txt}`, modRes.status);
          }
          const modArr = await modRes.json();
          if (!Array.isArray(modArr) || modArr.length === 0) {
            return errorResponse(`Modul '${moduleCode}' nicht gefunden`, 404, 'MODULE_NOT_FOUND');
          }
          const xpReward = Number(modArr[0].xp_reward || 50);

          // Read existing progress
          const existingRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_vorhang_progress?user_id=eq.${encodeURIComponent(userId)}&module_code=eq.${encodeURIComponent(moduleCode)}&select=*&limit=1`,
            { headers: sbHeaders }
          );
          const existingArr = existingRes.ok ? await existingRes.json() : [];
          const existing = Array.isArray(existingArr) && existingArr.length > 0 ? existingArr[0] : null;
          const alreadyCompleted = !!(existing && existing.completed_at);

          const nowIso = new Date().toISOString();
          const testScore = body.test_score !== undefined ? Number(body.test_score) : (existing?.test_score ?? null);
          const testPassed = !!body.test_passed || existing?.test_passed === true; // once passed stays passed
          const shouldComplete = body.completed === true || (testPassed && !alreadyCompleted);

          const payload = {
            user_id: userId,
            module_code: moduleCode,
            test_score: testScore,
            test_passed: testPassed,
            completed_at: shouldComplete ? nowIso : (existing?.completed_at ?? null),
            last_attempt_at: nowIso,
            attempts: ((existing?.attempts ?? 0) + (body.test_score !== undefined ? 1 : 0)),
          };

          const upsertRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_vorhang_progress?on_conflict=user_id,module_code`,
            {
              method: 'POST',
              headers: {
                ...sbHeaders,
                'Prefer': 'resolution=merge-duplicates,return=representation',
              },
              body: JSON.stringify(payload),
            }
          );
          if (!upsertRes.ok) {
            const txt = await upsertRes.text().catch(() => '');
            return errorResponse(`Progress-Upsert fehlgeschlagen: ${txt}`, upsertRes.status);
          }
          const upsertData = await upsertRes.json().catch(() => null);
          const progressRow = Array.isArray(upsertData) ? upsertData[0] : upsertData;

          // XP only once per person and module (the database keeps the record).
          let xpAwarded = 0;
          if (!alreadyCompleted && shouldComplete) {
            xpAwarded = await awardModuleXpOnce(sbHeaders, actor, 'vorhang', moduleCode, xpReward);
          }

          return jsonResponse({
            success: true,
            progress: progressRow,
            xp_awarded: xpAwarded,
            already_completed: alreadyCompleted,
          });
        } catch (e) {
          return errorResponse(`Vorhang-Progress Fehler: ${e.message}`);
        }
      }

      // ── GET /api/vorhang/youtube/:moduleCode ────────────────────
      // Looks up the module's youtube_search_query and returns videos via Piped/YouTube.
      if (path.startsWith('/api/vorhang/youtube/') && method === 'GET') {
        try {
          const moduleCode = decodeURIComponent(path.split('/api/vorhang/youtube/')[1] || '').trim();
          if (!moduleCode) return errorResponse('Modul-Code fehlt', 400, 'MISSING_MODULE_CODE');
          const maxResults = Math.min(parseInt(url.searchParams.get('maxResults') || '5', 10), 20);

          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/vorhang_modules?module_code=eq.${encodeURIComponent(moduleCode)}&select=youtube_search_query,title&limit=1`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) {
            const txt = await modRes.text().catch(() => '');
            return errorResponse(`Modul-Lookup fehlgeschlagen: ${txt}`, modRes.status);
          }
          const modArr = await modRes.json();
          if (!Array.isArray(modArr) || modArr.length === 0) {
            return errorResponse(`Modul '${moduleCode}' nicht gefunden`, 404, 'MODULE_NOT_FOUND');
          }
          const q = modArr[0].youtube_search_query || modArr[0].title || moduleCode;

          // YouTube's own web search first (free, no key, no quota).

          const yt = (await searchYouTube(q, { max: maxResults })).map((v) => ({

            title: v.title, videoId: v.video_id, thumbnail: v.thumbnail_url,

            channel: v.channel_title || '', description: v.description || '',

          }));

          if (yt.length > 0) return jsonResponse({ success: true, query: q, videos: yt });


          // Primary: Piped API (no key required)
          try {
            const pipedRes = await fetch(
              `https://pipedapi.kavin.rocks/search?q=${encodeURIComponent(q)}&filter=videos`,
              { headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' }, signal: AbortSignal.timeout(6000) }
            );
            if (pipedRes.ok) {
              const pd = await pipedRes.json();
              const videos = (pd.items || [])
                .filter(i => i.url && i.url.startsWith('/watch?v='))
                .slice(0, maxResults)
                .map(i => ({
                  title: i.title || '',
                  videoId: i.url.replace('/watch?v=', '').split('&')[0],
                  thumbnail: i.thumbnail || `https://img.youtube.com/vi/${i.url.replace('/watch?v=', '').split('&')[0]}/mqdefault.jpg`,
                  channel: i.uploaderName || '',
                  description: i.shortDescription || '',
                }));
              if (videos.length > 0) {
                return jsonResponse({ success: true, query: q, videos });
              }
            }
          } catch (_) {}

          // Fallback: YouTube Data API v3
          if (env.YOUTUBE_API_KEY) {
            const params = new URLSearchParams({
              part: 'snippet', type: 'video',
              q, maxResults: String(maxResults),
              relevanceLanguage: 'de', key: env.YOUTUBE_API_KEY,
            });
            const ytRes = await fetch(
              `https://www.googleapis.com/youtube/v3/search?${params}`,
              { signal: AbortSignal.timeout(8000) }
            );
            if (ytRes.ok) {
              const data = await ytRes.json();
              const videos = (data.items || [])
                .filter(i => i.id?.videoId)
                .slice(0, maxResults)
                .map(i => ({
                  title: i.snippet?.title || '',
                  videoId: i.id.videoId,
                  thumbnail: i.snippet?.thumbnails?.medium?.url || '',
                  channel: i.snippet?.channelTitle || '',
                  description: i.snippet?.description || '',
                }));
              return jsonResponse({ success: true, query: q, videos });
            }
          }

          return jsonResponse({ success: true, query: q, videos: [] });
        } catch (e) {
          return errorResponse(`Vorhang-YouTube Fehler: ${e.message}`);
        }
      }


      // ════════════════════════════════════════════════════════════
      // URSPRUNG-WELT — CIA Quanten-Code (25 Module, 5 Tools)
      // Tables: ursprung_modules, user_ursprung_progress,
      //         ursprung_gateway_sessions, ursprung_patterns,
      //         rv_targets, rv_sessions
      // ════════════════════════════════════════════════════════════

      // ── GET /api/ursprung/modules ───────────────────────────────
      // Returns all 25 URSPRUNG modules grouped by branch_order.
      // Optional ?user_id=<uuid> includes user progress per module.
      if (path === '/api/ursprung/modules' && method === 'GET') {
        try {
          // Progress only for the person who is signed in.
          const userId = url.searchParams.has('user_id') ? (await resolveActor(request, env))?.uid : null;
          // U2: nur Metadaten laden (kein theory_content/case_study/
          // exercise_description/test_questions) -> kleinere Payload.
          // Voller Inhalt wird lazy via /api/ursprung/module/:id nachgeladen.
          const ursprungListColumns =
            'id,module_code,branch,branch_order,title,subtitle,' +
            'xp_reward,is_boss_module,prerequisites';
          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/ursprung_modules?select=${ursprungListColumns}&order=branch_order.asc,module_code.asc`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) {
            const txt = await modRes.text().catch(() => '');
            return errorResponse(`Ursprung-Module konnten nicht geladen werden: ${txt}`, modRes.status);
          }
          const modules = await modRes.json();

          let progressMap = {};
          if (userId) {
            const progRes = await fetch(
              `${SUPABASE_URL}/rest/v1/user_ursprung_progress?user_id=eq.${encodeURIComponent(userId)}&select=*`,
              { headers: sbHeaders }
            );
            if (progRes.ok) {
              const progArr = await progRes.json();
              if (Array.isArray(progArr)) {
                for (const p of progArr) {
                  if (p.module_code) progressMap[p.module_code] = p;
                }
              }
            }
          }
          return jsonResponse({ success: true, count: modules.length, modules, progress: progressMap });
        } catch (e) {
          return errorResponse(`Ursprung-Modules Fehler: ${e.message}`);
        }
      }

      // ── GET /api/ursprung/module/:code ──────────────────────────
      if (path.startsWith('/api/ursprung/module/') && method === 'GET') {
        try {
          const moduleCode = decodeURIComponent(path.split('/api/ursprung/module/')[1] || '').trim();
          if (!moduleCode) return errorResponse('module_code fehlt', 400);
          const userId = url.searchParams.get('user_id');
          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/ursprung_modules?module_code=eq.${encodeURIComponent(moduleCode)}&select=*&limit=1`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) {
            const txt = await modRes.text().catch(() => '');
            return errorResponse(`Modul konnte nicht geladen werden: ${txt}`, modRes.status);
          }
          const arr = await modRes.json();
          if (!Array.isArray(arr) || arr.length === 0) {
            return errorResponse(`Modul '${moduleCode}' nicht gefunden`, 404);
          }
          const module = arr[0];
          let progress = null;
          if (userId) {
            const progRes = await fetch(
              `${SUPABASE_URL}/rest/v1/user_ursprung_progress?user_id=eq.${encodeURIComponent(userId)}&module_code=eq.${encodeURIComponent(moduleCode)}&select=*&limit=1`,
              { headers: sbHeaders }
            );
            if (progRes.ok) {
              const pArr = await progRes.json();
              if (Array.isArray(pArr) && pArr.length > 0) progress = pArr[0];
            }
          }
          return jsonResponse({ success: true, module, progress });
        } catch (e) {
          return errorResponse(`Ursprung-Module Fehler: ${e.message}`);
        }
      }

      // ── POST /api/ursprung/progress ─────────────────────────────
      // Upserts user_ursprung_progress and awards XP on first completion.
      if (path === '/api/ursprung/progress' && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          // Progress and XP belong to the verified caller; module fields are
          // read in snake_case and camelCase.
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an, dann wird dein Fortschritt gespeichert.', 401, 'auth_required');
          const userId = actor.uid;
          const moduleCode = body.module_code || body.moduleCode;
          const theoryRead = body.theory_read ?? body.theoryRead;
          const caseStudyRead = body.case_study_read ?? body.caseStudyRead;
          const exerciseCompleted = body.exercise_completed ?? body.exerciseCompleted;
          const exerciseNotes = body.exercise_notes ?? body.exerciseNotes;
          const testScore = body.test_score ?? body.testScore;
          const testPassed = body.test_passed ?? body.testPassed;
          if (!moduleCode) return errorResponse('module_code ist ein Pflichtfeld', 400, 'MISSING_PARAMS');

          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/ursprung_modules?module_code=eq.${encodeURIComponent(moduleCode)}&select=id,xp_reward,is_boss_module&limit=1`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) return errorResponse('Modul nicht gefunden', 404);
          const modArr = await modRes.json();
          if (!Array.isArray(modArr) || modArr.length === 0) return errorResponse(`Modul '${moduleCode}' nicht gefunden`, 404);
          const moduleId = modArr[0].id;
          const xpReward = modArr[0].xp_reward || 50;

          const exRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_ursprung_progress?user_id=eq.${encodeURIComponent(userId)}&module_code=eq.${encodeURIComponent(moduleCode)}&select=*&limit=1`,
            { headers: sbHeaders }
          );
          let existing = null;
          if (exRes.ok) {
            const arr = await exRes.json();
            if (Array.isArray(arr) && arr.length > 0) existing = arr[0];
          }
          // "already completed" is based on completed_at presence (consistent with
          // Vorhang and with the unlock computation in ursprung_service.dart).
          const alreadyCompleted = !!(existing && existing.completed_at);

          const row = {
            user_id: userId,
            module_id: moduleId,
            module_code: moduleCode,
            theory_read: theoryRead ?? existing?.theory_read ?? false,
            case_study_read: caseStudyRead ?? existing?.case_study_read ?? false,
            exercise_completed: exerciseCompleted ?? existing?.exercise_completed ?? false,
            exercise_notes: exerciseNotes ?? existing?.exercise_notes ?? null,
            test_score: testScore ?? existing?.test_score ?? null,
            test_passed: !!testPassed || existing?.test_passed === true, // once passed stays passed
          };
          const shouldComplete = row.test_passed && !alreadyCompleted;
          if (shouldComplete) row.completed_at = new Date().toISOString();
          else if (existing?.completed_at) row.completed_at = existing.completed_at;

          const upRes = await fetch(
            `${SUPABASE_URL}/rest/v1/user_ursprung_progress?on_conflict=user_id,module_code`,
            {
              method: 'POST',
              headers: { ...sbHeaders, 'Prefer': 'resolution=merge-duplicates,return=representation' },
              body: JSON.stringify(row),
            }
          );
          if (!upRes.ok) {
            const txt = await upRes.text().catch(() => '');
            return errorResponse(`Progress Upsert fehlgeschlagen: ${txt}`, upRes.status);
          }
          const upData = await upRes.json().catch(() => null);
          const progressRow = Array.isArray(upData) ? upData[0] : upData;

          let xpAwarded = 0;
          if (shouldComplete) {
            xpAwarded = await awardModuleXpOnce(sbHeaders, actor, 'ursprung', moduleCode, xpReward);
          }
          // BUGFIX: return xp_awarded + already_completed (snake_case) which the
          // client reads (ursprung_lesson_screen.dart).
          return jsonResponse({
            success: true,
            progress: progressRow,
            xp_awarded: xpAwarded,
            already_completed: alreadyCompleted,
          });
        } catch (e) {
          return errorResponse(`Ursprung-Progress Fehler: ${e.message}`);
        }
      }

      // ── GET /api/ursprung/youtube/:moduleCode ───────────────────
      if (path.startsWith('/api/ursprung/youtube/') && method === 'GET') {
        try {
          const moduleCode = decodeURIComponent(path.split('/api/ursprung/youtube/')[1] || '').trim();
          if (!moduleCode) return errorResponse('module_code fehlt', 400);
          const modRes = await fetch(
            `${SUPABASE_URL}/rest/v1/ursprung_modules?module_code=eq.${encodeURIComponent(moduleCode)}&select=youtube_search_query,title&limit=1`,
            { headers: sbHeaders }
          );
          if (!modRes.ok) return errorResponse('Modul nicht gefunden', 404);
          const arr = await modRes.json();
          if (!Array.isArray(arr) || arr.length === 0) return errorResponse(`Modul '${moduleCode}' nicht gefunden`, 404);
          const q = arr[0].youtube_search_query || arr[0].title || moduleCode;
          const ytKey = env.YOUTUBE_API_KEY;
          if (ytKey) {
            const ytUrl = `https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&maxResults=5&q=${encodeURIComponent(q)}&key=${ytKey}`;
            const ytRes = await fetch(ytUrl);
            if (ytRes.ok) {
              const data = await ytRes.json();
              const videos = (data.items || []).map((i) => ({
                videoId: i.id?.videoId,
                title: i.snippet?.title || '',
                thumbnail: i.snippet?.thumbnails?.medium?.url || '',
                channelTitle: i.snippet?.channelTitle || '',
                description: i.snippet?.description || '',
              }));
              return jsonResponse({ success: true, query: q, videos });
            }
          }
          return jsonResponse({ success: true, query: q, videos: [] });
        } catch (e) {
          return errorResponse(`Ursprung-YouTube Fehler: ${e.message}`);
        }
      }

      // ── POST /api/ursprung/gateway-session ──────────────────────
      // Logs a Gateway-Kammer meditation session.
      if (path === '/api/ursprung/gateway-session' && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an, dann klappt es wieder.', 401, 'auth_required');
          const userId = actor.uid;
          const { focusLevel, durationMinutes, notes, biometricBefore, biometricAfter } = body || {};
          if (!focusLevel) return errorResponse('focusLevel erforderlich', 400);
          const row = {
            user_id: userId,
            focus_level_reached: focusLevel,
            duration_minutes: durationMinutes || 0,
            notes: notes || null,
            biometric_before: biometricBefore || null,
            biometric_after: biometricAfter || null,
          };
          const res = await fetch(`${SUPABASE_URL}/rest/v1/ursprung_gateway_sessions`, {
            method: 'POST',
            headers: { ...sbHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify(row),
          });
          if (!res.ok) {
            const txt = await res.text().catch(() => '');
            return errorResponse(`Gateway-Session Insert fehlgeschlagen: ${txt}`, res.status);
          }
          const data = await res.json();
          return jsonResponse({ success: true, session: Array.isArray(data) ? data[0] : data });
        } catch (e) {
          return errorResponse(`Gateway-Session Fehler: ${e.message}`);
        }
      }

      // ── POST /api/ursprung/pattern ──────────────────────────────
      // Saves a Realitäts-Architekt pattern (Patterning/Manifestation).
      if (path === '/api/ursprung/pattern' && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an, dann klappt es wieder.', 401, 'auth_required');
          const userId = actor.uid;
          const { category, goalText, presentTense, senses, emotion, emotionIntensity, targetDate, status, notes } = body || {};
          if (!goalText) return errorResponse('goalText erforderlich', 400);
          const row = {
            user_id: userId,
            category: category || 'general',
            goal_text: goalText,
            present_tense: presentTense || null,
            senses: senses || null,
            emotion: emotion || null,
            emotion_intensity: emotionIntensity || null,
            target_date: targetDate || null,
            status: status || 'active',
            notes: notes || null,
          };
          const res = await fetch(`${SUPABASE_URL}/rest/v1/ursprung_patterns`, {
            method: 'POST',
            headers: { ...sbHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify(row),
          });
          if (!res.ok) {
            const txt = await res.text().catch(() => '');
            return errorResponse(`Pattern Insert fehlgeschlagen: ${txt}`, res.status);
          }
          const data = await res.json();
          return jsonResponse({ success: true, pattern: Array.isArray(data) ? data[0] : data });
        } catch (e) {
          return errorResponse(`Pattern Fehler: ${e.message}`);
        }
      }

      // ── GET /api/ursprung/patterns?userId=<uuid> ────────────────
      if (path === '/api/ursprung/patterns' && method === 'GET') {
        try {
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an, dann klappt es wieder.', 401, 'auth_required');
          const userId = actor.uid;
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/ursprung_patterns?user_id=eq.${encodeURIComponent(userId)}&select=*&order=created_at.desc`,
            { headers: sbHeaders }
          );
          if (!res.ok) {
            const txt = await res.text().catch(() => '');
            return errorResponse(`Patterns Query fehlgeschlagen: ${txt}`, res.status);
          }
          const patterns = await res.json();
          return jsonResponse({ success: true, count: patterns.length, patterns });
        } catch (e) {
          return errorResponse(`Patterns Fehler: ${e.message}`);
        }
      }

      // ── GET /api/ursprung/rv-target/random ──────────────────────
      // Returns a random RV-Target WITHOUT revealing image/name.
      if (path === '/api/ursprung/rv-target/random' && method === 'GET') {
        try {
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/rv_targets?select=id,target_number,target_category&limit=200`,
            { headers: sbHeaders }
          );
          if (!res.ok) {
            const txt = await res.text().catch(() => '');
            return errorResponse(`RV-Target Query fehlgeschlagen: ${txt}`, res.status);
          }
          const arr = await res.json();
          if (!Array.isArray(arr) || arr.length === 0) return errorResponse('Keine RV-Targets vorhanden', 404);
          const pick = arr[Math.floor(Math.random() * arr.length)];
          return jsonResponse({
            success: true,
            target: { id: pick.id, target_number: pick.target_number, target_category_hint: null }
          });
        } catch (e) {
          return errorResponse(`RV-Target Fehler: ${e.message}`);
        }
      }

      // ── GET /api/ursprung/rv-target/:id/reveal ──────────────────
      // Reveals the full target after the RV session is completed.
      if (path.startsWith('/api/ursprung/rv-target/') && path.endsWith('/reveal') && method === 'GET') {
        try {
          const idPart = path.replace('/api/ursprung/rv-target/', '').replace('/reveal', '').trim();
          if (!idPart) return errorResponse('target id fehlt', 400);
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/rv_targets?id=eq.${encodeURIComponent(idPart)}&select=*&limit=1`,
            { headers: sbHeaders }
          );
          if (!res.ok) {
            const txt = await res.text().catch(() => '');
            return errorResponse(`Target-Reveal fehlgeschlagen: ${txt}`, res.status);
          }
          const arr = await res.json();
          if (!Array.isArray(arr) || arr.length === 0) return errorResponse('Target nicht gefunden', 404);
          return jsonResponse({ success: true, target: arr[0] });
        } catch (e) {
          return errorResponse(`RV-Target-Reveal Fehler: ${e.message}`);
        }
      }

      // ── POST /api/ursprung/rv-session ───────────────────────────
      // Logs an RV session (stage1/2/3 + score).
      if (path === '/api/ursprung/rv-session' && method === 'POST') {
        try {
          const body = await request.json().catch(() => ({}));
          const actor = await resolveActor(request, env);
          if (!actor) return errorResponse('Bitte melde dich neu an, dann klappt es wieder.', 401, 'auth_required');
          const userId = actor.uid;
          const { targetId, stage1Response, stage2Response, stage3SketchUrl, scorePercent, sessionMode, durationSeconds } = body || {};
          if (!targetId) return errorResponse('targetId erforderlich', 400);
          const row = {
            user_id: userId,
            target_id: targetId,
            stage1_response: stage1Response || null,
            stage2_response: stage2Response || null,
            stage3_sketch_url: stage3SketchUrl || null,
            score_percent: scorePercent ?? null,
            session_mode: sessionMode || 'training',
            duration_seconds: durationSeconds || null,
          };
          const res = await fetch(`${SUPABASE_URL}/rest/v1/rv_sessions`, {
            method: 'POST',
            headers: { ...sbHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify(row),
          });
          if (!res.ok) {
            const txt = await res.text().catch(() => '');
            return errorResponse(`RV-Session Insert fehlgeschlagen: ${txt}`, res.status);
          }
          const data = await res.json();
          return jsonResponse({ success: true, session: Array.isArray(data) ? data[0] : data });
        } catch (e) {
          return errorResponse(`RV-Session Fehler: ${e.message}`);
        }
      }


    }

    // ── AMBIENT SYSTEM: Kontextbewusster Tagespfad (AUFGABE 9A) ─────────────
    if (path === '/api/ambient/daily-path' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const {
          userId = null,
          timeOfDay = null,
          lastModules = [],
          streak = 0,
          level = 1,
          dominantWorld = 'materie',
          hrvBaseline = null,
          moodCheckIn = null,
        } = body;

        // 1. Wetter via Open-Meteo
        //    Priorität für die Koordinaten:
        //    a) Client-übergebene lat/lon (echtes GPS)  → genauester Wert
        //    b) Cloudflare-IP-Geolokation              → ungenau (Carrier)
        //    c) Hardcoded Wien-Fallback
        const cf = request.cf || {};
        const clientCoords = (typeof body.lat === 'number' && typeof body.lon === 'number');
        const lat = clientCoords ? body.lat : (cf.latitude ?? 48.2082);
        const lon = clientCoords ? body.lon : (cf.longitude ?? 16.3738);
        // Wenn Client-GPS gegeben: cf.city ist FALSCH (Carrier-Gateway).
        // Dann lieber reverse-geocoden — sonst cf.city nutzen.
        let city = clientCoords ? null : (cf.city || 'unbekannt');

        let weather = body.weather || null;
        if (!weather) {
          try {
            const tasks = [
              fetch(
                `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m&timezone=auto`,
                { signal: AbortSignal.timeout(8000) }
              ),
            ];
            // Reverse-Geocode nur wenn Client-GPS gegeben und city fehlt.
            // Open-Meteo Geocoding hat keinen reverse-endpoint; daher BigDataCloud
            // free tier — limit 50k/Monat ohne Key.
            if (clientCoords) {
              tasks.push(fetch(
                `https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=${lat}&longitude=${lon}&localityLanguage=de`,
                { signal: AbortSignal.timeout(5000) }
              ));
            }
            const [wRes, geoRes] = await Promise.all(tasks);
            const wData = await wRes.json().catch(() => ({}));
            const cur = wData.current || {};
            const codes = { 0:'klar', 1:'überwiegend klar', 2:'teilweise bewölkt', 3:'bewölkt',
              45:'neblig', 48:'dichter Nebel', 51:'leichter Nieselregen', 53:'Nieselregen',
              55:'starker Nieselregen', 61:'leichter Regen', 63:'Regen', 65:'starker Regen',
              71:'leichter Schnee', 73:'Schnee', 75:'starker Schnee', 80:'Regenschauer',
              81:'starke Regenschauer', 82:'heftige Regenschauer', 95:'Gewitter', 96:'Gewitter mit Hagel', 99:'starkes Gewitter'};
            if (clientCoords && geoRes && geoRes.ok) {
              const g = await geoRes.json().catch(() => ({}));
              city = g.city || g.locality || g.principalSubdivision || 'Position';
            }
            weather = {
              temp: cur.temperature_2m ?? null,
              humidity: cur.relative_humidity_2m ?? null,
              condition: codes[cur.weather_code] || 'unbekannt',
              wind: cur.wind_speed_10m ?? null,
              city: city || 'unbekannt',
              source: clientCoords ? 'gps' : 'ip',
            };
          } catch (e) {
            weather = { temp: null, condition: 'unbekannt', city: city || 'unbekannt', source: clientCoords ? 'gps' : 'ip' };
          }
        }

        // 2. Tageszeit ableiten falls nicht gegeben
        const tod = timeOfDay || (() => {
          const h = berlinHour();
          if (h < 6) return 'night';
          if (h < 12) return 'morning';
          if (h < 18) return 'afternoon';
          if (h < 22) return 'evening';
          return 'night';
        })();

        // 3. AI-Tagesplan generieren (Groq → Workers AI Fallback)
        const ctx = {
          tageszeit: tod, wetter: weather, level, streak,
          welt: dominantWorld, hrv: hrvBaseline, stimmung: moodCheckIn,
          letzteModule: lastModules,
        };

        const prompt = `Du bist der Weltenbibliothek-Begleiter. Erstelle einen personalisierten Tagespfad für einen User.

Kontext: ${JSON.stringify(ctx)}

Antworte AUSSCHLIESSLICH mit gültigem JSON im Format:
{
  "activities": [
    { "title": "...", "description": "...", "duration_min": 10, "module_code": "U-QC-XX", "world": "ursprung", "icon": "🌀" },
    { "title": "...", "description": "...", "duration_min": 15, "module_code": "V-XX", "world": "vorhang", "icon": "👁️" },
    { "title": "...", "description": "...", "duration_min": 5, "module_code": null, "world": "energie", "icon": "💨" }
  ],
  "dailyInsight": "Ein persönlicher, motivierender Satz auf Deutsch (max 200 Zeichen)",
  "ambientFrequency": 7.83
}

Wichtig:
- 3 Aktivitäten, abgestimmt auf Tageszeit, Wetter, Welt
- Bei morgens & gutem Wetter: Energie/Bewegung
- Bei abends & Regen: Reflektion/Meditation
- Frequenz: 7.83 Hz (Erde), 432 Hz (Heilung), 528 Hz (Liebe), 8 Hz (Alpha), 4 Hz (Theta)
- Auf Deutsch, prägnant, mystisch-poetisch im Weltenbibliothek-Stil`;

        let aiResponse = null;
        if (!aiResponse) {
          aiResponse = (await frageKis(env, [{ role: 'user', content: prompt }], {
            maxTokens: 800, temperature: 0.7, privat: true, gesamt: 20_000, pruefe: extractJson,
          })).wert || null;
        }

        // Fallback wenn AI nicht verfügbar
        if (!aiResponse) {
          aiResponse = {
            activities: [
              { title: 'Atemmeister 4-7-8', description: 'Beruhige dein Nervensystem mit der 4-7-8 Methode',
                duration_min: 5, module_code: null, world: 'ursprung', icon: '💨' },
              { title: 'Tagesreflexion', description: 'Was hat dich heute bewegt? Drei Worte.',
                duration_min: 10, module_code: null, world: dominantWorld, icon: '✍️' },
              { title: 'Frequenz-Reise 432 Hz', description: 'Lass die Heilungsfrequenz wirken',
                duration_min: 15, module_code: 'U-FR-432', world: 'ursprung', icon: '🎵' },
            ],
            dailyInsight: 'Heute beobachte, was zwischen den Gedanken liegt.',
            ambientFrequency: 7.83,
          };
        }

        return jsonResponse({
          success: true,
          context: { timeOfDay: tod, weather, level, streak, dominantWorld },
          ...aiResponse,
          generatedAt: new Date().toISOString(),
        });
      } catch (e) {
        return errorResponse(`Ambient Fehler: ${e.message}`, 500);
      }
    }
    return NO_MATCH;
}
