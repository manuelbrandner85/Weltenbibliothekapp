import { logAudit } from '../../lib/admin-helpers.js';
import { aiJson } from '../../lib/ai.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { WORKSHOP_BRANCHES, normWorld } from '../../lib/workshop.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminVideos(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ── VIDEO-ARCHIV (Mediathek) ──────────────────────────────────────
      // Admin pflegt YouTube-Videos in archive_videos ein. Es wird NIE ein
      // Video heruntergeladen/re-gehostet -- nur die YouTube-Video-ID +
      // Metadaten gespeichert, der Client bettet via youtube_player_flutter
      // ein. Nur status='confirmed' ist fuer Nutzer sichtbar (RLS).
      const VIDEO_WORLDS = new Set(['materie', 'energie', 'vorhang', 'ursprung']);
      const VIDEO_STATUSES = new Set(['pending', 'confirmed', 'rejected']);

      // Serien-Erkennung: entfernt Teil/Part/Folge/Episode/Kapitel-Marker +
      // "#N" / "(1/5)" am Titel-Ende, damit "Die Macht Teil 2" auf den
      // Basis-Titel "Die Macht" reduziert wird (= gleicher Stamm wie Teil 1).
      // Gibt den getrimmten Basis-Titel zurueck, oder '' wenn kein Marker da war.
      const stripSeriesMarker = (rawTitle) => {
        const t = String(rawTitle || '').trim();
        if (!t) return '';
        let base = t
          .replace(
            /[\s\-–—|:,.]*\b(teil|part|pt|folge|episode|ep|kapitel|chapter|vol|volume)\.?\s*\d+\b.*$/i,
            ''
          )
          .replace(/[\s\-–—|:,.]*[#(]\s*\d+\s*(\/\s*\d+)?\s*\)?\s*$/i, '')
          .trim();
        // Trailing-Trennzeichen abschneiden.
        base = base.replace(/[\s\-–—|:,.]+$/, '').trim();
        // Nur als Serie werten, wenn ein Marker tatsaechlich entfernt wurde
        // und der Basis-Titel noch sinnvoll lang ist.
        if (base.length >= 4 && base.toLowerCase() !== t.toLowerCase()) {
          return base;
        }
        return '';
      };

      // Extract the 11-char YouTube video id from a URL or raw id.
      const extractYoutubeId = (input) => {
        const s = String(input || '').trim();
        if (!s) return null;
        // Raw 11-char id (allowed chars: A-Za-z0-9_-)
        if (/^[A-Za-z0-9_-]{11}$/.test(s)) return s;
        // Try common URL shapes
        const patterns = [
          /[?&]v=([A-Za-z0-9_-]{11})/, // watch?v=ID
          /youtu\.be\/([A-Za-z0-9_-]{11})/, // youtu.be/ID
          /\/embed\/([A-Za-z0-9_-]{11})/, // /embed/ID
          /\/shorts\/([A-Za-z0-9_-]{11})/, // /shorts/ID
          /\/live\/([A-Za-z0-9_-]{11})/, // /live/ID
        ];
        for (const re of patterns) {
          const m = s.match(re);
          if (m) return m[1];
        }
        return null;
      };

      // Best-effort: fetch title + thumbnail from YouTube oEmbed (no API key).
      const fetchYoutubeOembed = async (videoId) => {
        try {
          const r = await fetch(
            `https://www.youtube.com/oembed?url=${encodeURIComponent(
              'https://www.youtube.com/watch?v=' + videoId
            )}&format=json`
          );
          if (!r.ok) return null;
          const j = await r.json().catch(() => null);
          if (!j) return null;
          return {
            title: j.title || null,
            author_name: j.author_name || null,
            thumbnail_url:
              j.thumbnail_url ||
              `https://img.youtube.com/vi/${videoId}/mqdefault.jpg`,
          };
        } catch (_) {
          return null;
        }
      };

      // Keyword-Heuristik als letzter Fallback (ohne KI). Liefert worlds[] +
      // Kategorie aus dem Titel/Kanalnamen. Bewusst grob -- nur Notnagel.
      const heuristicClassify = (text) => {
        const t = String(text || '').toLowerCase();
        const has = (words) => words.some((w) => t.includes(w));
        const worlds = [];
        if (
          has([
            'ufo', 'ufologie', 'uap', 'beweis', 'doku', 'recherche',
            'geheim', 'akte', 'whistleblow', 'geopolit', 'geschichte',
            'wissenschaft', 'physik', 'experiment', 'studie',
          ])
        ) {
          worlds.push('materie');
        }
        if (
          has([
            'meditation', 'chakra', 'frequenz', 'heilung', 'energie',
            'astral', 'manifest', 'bewusstsein', 'achtsamkeit', 'spirit',
            'aura', 'reiki', 'solfeggio', 'atem',
          ])
        ) {
          worlds.push('energie');
        }
        if (
          has([
            'propaganda', 'manipulation', 'macht', 'elite', 'kontrolle',
            'medien', 'narrativ', 'psychologie', 'strategie', 'agenda',
            'lobby', 'zensur',
          ])
        ) {
          worlds.push('vorhang');
        }
        if (
          has([
            'ursprung', 'remote viewing', 'gateway', 'hermet', 'mystik',
            'holograf', 'hologramm', 'schöpfung', 'schoepfung', 'seele',
            'matrix', 'simulation', 'quelle',
          ])
        ) {
          worlds.push('ursprung');
        }
        if (worlds.length === 0) worlds.push('materie');

        let category = 'Video';
        if (has(['doku', 'dokumentation'])) category = 'Doku';
        else if (has(['interview', 'gespräch', 'gespraech'])) {
          category = 'Interview';
        } else if (has(['vortrag', 'talk', 'lecture'])) category = 'Vortrag';
        else if (has(['meditation', 'geführt', 'gefuehrt'])) {
          category = 'Meditation';
        } else if (has(['wissenschaft', 'physik', 'studie'])) {
          category = 'Wissenschaft';
        }
        return { worlds, category };
      };

      // KI-gestuetzte Klassifikation: Titel + Kanal -> worlds[] + Kategorie.
      // GROQ-first (Llama 3.3 70B), Workers-AI-Fallback (Llama 3.1 8B),
      // Keyword-Heuristik als letzter Notnagel. Gibt immer ein valides
      // Ergebnis zurueck (nie null).
      const classifyVideo = async (title, author) => {
        const text = `${title || ''} ${author ? '(Kanal: ' + author + ')' : ''}`.trim();
        const systemPrompt =
          'Du bist ein Klassifikator fuer eine spirituell-investigative Wissensplattform mit vier Welten. ' +
          'Ordne ein YouTube-Video anhand von Titel und Kanal einer oder mehreren Welten zu und schlage eine kurze deutsche Kategorie vor.\n\n' +
          'Welten:\n' +
          '- materie: harte Recherche, Wissenschaft, Fakten, Geopolitik, Geschichte, UFOs/UAP, investigative Dokus.\n' +
          '- energie: Spiritualitaet, Meditation, Chakren, Frequenzen, Heilung, Astralreisen, Manifestation, Bewusstsein.\n' +
          '- vorhang: verdeckte Machtstrukturen, Propaganda, Medien-Manipulation, Psychologie der Macht, Strategie.\n' +
          '- ursprung: Ursprung von Bewusstsein/Mensch, Remote Viewing, Hermetik, Mystik, holografisches Universum, Simulation.\n\n' +
          'Antworte AUSSCHLIESSLICH mit kompaktem JSON ohne Markdown:\n' +
          '{"worlds":["..."],"category":"..."}\n' +
          'Maximal 2 Welten, nur die Slugs materie/energie/vorhang/ursprung. Kategorie max. 2 Woerter.';

        const parseAi = (raw) => {
          if (!raw) return null;
          try {
            const m = String(raw).match(/\{[\s\S]*\}/);
            if (!m) return null;
            const obj = JSON.parse(m[0]);
            const worlds = Array.isArray(obj.worlds)
              ? obj.worlds
                  .map((w) => String(w).toLowerCase().trim())
                  .filter((w) => VIDEO_WORLDS.has(w))
              : [];
            if (worlds.length === 0) return null;
            const category =
              obj.category && String(obj.category).trim()
                ? String(obj.category).trim().slice(0, 40)
                : null;
            return { worlds: worlds.slice(0, 2), category };
          } catch (_) {
            return null;
          }
        };

        // 1) GROQ
        if (env.GROQ_API_KEY) {
          try {
            const r = await fetch(
              'https://api.groq.com/openai/v1/chat/completions',
              {
                method: 'POST',
                headers: {
                  Authorization: `Bearer ${env.GROQ_API_KEY}`,
                  'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                  model: 'llama-3.3-70b-versatile',
                  messages: [
                    { role: 'system', content: systemPrompt },
                    { role: 'user', content: `Video: "${text}"` },
                  ],
                  max_tokens: 120,
                  temperature: 0.2,
                }),
              }
            );
            if (r.ok) {
              const d = await r.json().catch(() => null);
              const parsed = parseAi(d?.choices?.[0]?.message?.content);
              if (parsed) return { ...parsed, source: 'groq' };
            }
          } catch (_) {}
        }

        // 2) Workers AI
        if (env.AI) {
          try {
            const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
              messages: [
                { role: 'system', content: systemPrompt },
                { role: 'user', content: `Video: "${text}"` },
              ],
              max_tokens: 120,
            });
            const parsed = parseAi(res?.response);
            if (parsed) return { ...parsed, source: 'workers-ai' };
          } catch (_) {}
        }

        // 3) Heuristik
        return { ...heuristicClassify(text), source: 'heuristic' };
      };

      // ── POST /api/admin/videos/suggest  (KI-Vorschlag Welt + Kategorie) ─
      // Body: { youtube_url | youtube_video_id }
      // Liefert Titel/Thumbnail (oEmbed) + vorgeschlagene worlds[] + Kategorie.
      if (method === 'POST' && path === '/api/admin/videos/suggest') {
        try {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const videoId = extractYoutubeId(
            body.youtube_video_id || body.youtube_url
          );
          if (!videoId) {
            return errorResponse(
              'Ungueltige YouTube-URL oder Video-ID',
              400,
              'invalid_youtube_id'
            );
          }
          const meta = await fetchYoutubeOembed(videoId);
          const title = meta?.title || '';
          let suggestion = await classifyVideo(title, meta?.author_name);

          // Serien-Erkennung: wenn der Titel ein "Teil 2"/"Part 3"/... ist,
          // nach einem bereits eingepflegten Geschwister-Video mit gleichem
          // Basis-Titel suchen und dessen Kategorie + Welten uebernehmen.
          // So landet "Teil 2" automatisch in derselben Kategorie wie "Teil 1".
          const base = stripSeriesMarker(title);
          if (base) {
            try {
              const sibRes = await fetch(
                `${SUPABASE_URL}/rest/v1/archive_videos` +
                  `?youtube_title=ilike.${encodeURIComponent(base + '*')}` +
                  `&select=category,worlds,youtube_title&order=created_at.desc&limit=1`,
                { headers: svcHeaders }
              );
              if (sibRes.ok) {
                const sibs = await sibRes.json().catch(() => []);
                if (Array.isArray(sibs) && sibs.length > 0) {
                  const sib = sibs[0];
                  const sibWorlds = Array.isArray(sib.worlds) ? sib.worlds : [];
                  suggestion = {
                    worlds: sibWorlds.length ? sibWorlds : suggestion.worlds,
                    category: sib.category || suggestion.category,
                    source: 'series_sibling',
                  };
                }
              }
            } catch (_) { /* Serie best-effort -- Heuristik bleibt Fallback */ }
          }

          return jsonResponse({
            success: true,
            video_id: videoId,
            title: title || null,
            thumbnail_url:
              meta?.thumbnail_url ||
              `https://img.youtube.com/vi/${videoId}/mqdefault.jpg`,
            worlds: suggestion.worlds,
            category: suggestion.category,
            source: suggestion.source,
            series_base: base || null,
          });
        } catch (e) {
          return errorResponse(`Vorschlag-Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/videos/search  (YouTube-Suche fuer Admin) ──────
      // ?q=Suchbegriff &max_results=8
      // Robust: Piped API zuerst (kostenlos, kein Key, keine Quota), dann
      // YouTube Data API v3 als Fallback (falls YOUTUBE_API_KEY gesetzt).
      // Grund: Die YouTube Data API hat nur 10k Units/Tag -- eine Suche
      // kostet 100 Units -> nach ~100 Suchen liefert sie 403/quotaExceeded
      // und der Admin saehe "keine Videos". Piped umgeht das komplett.
      if (method === 'GET' && path === '/api/admin/videos/search') {
        try {
          const q = (url.searchParams.get('q') || '').trim();
          const maxResults = Math.min(
            10,
            parseInt(url.searchParams.get('max_results') || '8')
          );
          if (!q) {
            return errorResponse('Suchbegriff erforderlich', 400, 'missing_query');
          }

          let videos = [];

          // 1) Piped API (kostenlos, kein API-Key). Mehrere Spiegel, da
          //    einzelne Instanzen zeitweise down/rate-limited sein koennen.
          const pipedHosts = [
            'https://pipedapi.kavin.rocks',
            'https://pipedapi.adminforge.de',
            'https://api-piped.mha.fi',
          ];
          for (const host of pipedHosts) {
            try {
              const pr = await fetch(
                `${host}/search?q=${encodeURIComponent(q)}&filter=videos`,
                {
                  headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' },
                  signal: AbortSignal.timeout(7000),
                }
              );
              if (!pr.ok) continue;
              const pd = await pr.json();
              videos = (pd.items || [])
                .filter((i) => i.url && i.url.startsWith('/watch?v='))
                .slice(0, maxResults)
                .map((i) => {
                  const vid = i.url.replace('/watch?v=', '').split('&')[0];
                  return {
                    video_id: vid,
                    title: i.title || '',
                    thumbnail_url:
                      i.thumbnail ||
                      `https://img.youtube.com/vi/${vid}/mqdefault.jpg`,
                    channel_title: i.uploaderName || null,
                  };
                })
                .filter((v) => v.video_id.length > 0);
              if (videos.length > 0) break;
            } catch (_) { /* naechster Spiegel */ }
          }

          // 2) Fallback: YouTube Data API v3 (falls Key gesetzt + Piped leer).
          if (videos.length === 0 && env.YOUTUBE_API_KEY) {
            try {
              const apiRes = await fetch(
                'https://www.googleapis.com/youtube/v3/search' +
                `?part=snippet&type=video&q=${encodeURIComponent(q)}` +
                `&maxResults=${maxResults}&key=${env.YOUTUBE_API_KEY}`,
                { signal: AbortSignal.timeout(8000) }
              );
              if (apiRes.ok) {
                const apiData = await apiRes.json();
                videos = (apiData.items || []).map((item) => ({
                  video_id: item.id.videoId,
                  title: item.snippet.title,
                  thumbnail_url:
                    item.snippet.thumbnails?.medium?.url ||
                    item.snippet.thumbnails?.default?.url ||
                    null,
                  channel_title: item.snippet.channelTitle || null,
                }));
              }
            } catch (_) { /* Piped war schon leer -> unten leere Liste */ }
          }

          return jsonResponse({ success: true, videos, query: q });
        } catch (e) {
          return errorResponse(`Suche fehlgeschlagen: ${e.message}`);
        }
      }

      // ── POST /api/admin/videos/ai-suggest  (C1: KI-Video-Vorschlaege) ──
      // Body: { world }. KI erzeugt Suchbegriffe pro Branch, sucht via Piped,
      // liefert passende Kandidaten-Videos (mit Branch-Hinweis).
      if (method === 'POST' && path === '/api/admin/videos/ai-suggest') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Content-Editor-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const branches = WORKSHOP_BRANCHES[world] || [];
          // KI: 5 konkrete YouTube-Suchbegriffe (deutsch) fuer diese Welt.
          let queries = [];
          try {
            const sys = `Du schlaegst YouTube-Suchbegriffe fuer Lern-Videos der Welt "${world}" vor ` +
              `(Themen: ${branches.join(', ')}). Antworte als JSON-Array von 5 praezisen deutschen Suchbegriffen (je 2-5 Worte).`;
            const arr = await aiJson(env, sys, 'Schlage 5 Suchbegriffe vor.', 300);
            queries = (Array.isArray(arr) ? arr : []).map(String).slice(0, 5);
          } catch (_) { queries = branches.slice(0, 5); }

          // Bereits vorhandene Video-IDs (Duplikate vermeiden).
          const existR = await fetch(
            `${SUPABASE_URL}/rest/v1/archive_videos?select=youtube_video_id`,
            { headers: svcHeaders });
          const existIds = new Set(
            (existR.ok ? await existR.json().catch(() => []) : [])
              .map((v) => v.youtube_video_id));

          const pipedHosts = ['https://pipedapi.kavin.rocks', 'https://pipedapi.adminforge.de', 'https://api-piped.mha.fi'];
          // Findet 1 noch nicht vorhandenes Video fuer eine Suche.
          // 1) Piped (kostenlos), 2) YouTube Data API (Fallback wenn Key gesetzt).
          const searchOne = async (q) => {
            for (const host of pipedHosts) {
              try {
                const pr = await fetch(`${host}/search?q=${encodeURIComponent(q)}&filter=videos`,
                  { headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' }, signal: AbortSignal.timeout(7000) });
                if (!pr.ok) continue;
                const pd = await pr.json();
                const items = (pd.items || []).filter((i) => i.url && i.url.startsWith('/watch?v='));
                for (const i of items) {
                  const vid = i.url.replace('/watch?v=', '').split('&')[0];
                  if (vid && !existIds.has(vid)) {
                    return { video_id: vid, title: i.title || '',
                      thumbnail_url: i.thumbnail || `https://img.youtube.com/vi/${vid}/mqdefault.jpg`,
                      channel_title: i.uploaderName || null, query: q };
                  }
                }
              } catch (_) { /* naechster Spiegel */ }
            }
            // YouTube Data API Fallback
            if (env.YOUTUBE_API_KEY) {
              try {
                const yr = await fetch(
                  'https://www.googleapis.com/youtube/v3/search' +
                  `?part=snippet&type=video&q=${encodeURIComponent(q)}&maxResults=5&key=${env.YOUTUBE_API_KEY}`,
                  { signal: AbortSignal.timeout(8000) });
                if (yr.ok) {
                  const yd = await yr.json();
                  for (const it of (yd.items || [])) {
                    const vid = it.id?.videoId;
                    if (vid && !existIds.has(vid)) {
                      return { video_id: vid, title: it.snippet?.title || '',
                        thumbnail_url: it.snippet?.thumbnails?.medium?.url || `https://img.youtube.com/vi/${vid}/mqdefault.jpg`,
                        channel_title: it.snippet?.channelTitle || null, query: q };
                    }
                  }
                }
              } catch (_) { /* leer */ }
            }
            return null;
          };

          const candidates = [];
          for (const q of queries) {
            const found = await searchOne(q);
            if (found) { existIds.add(found.video_id); candidates.push(found); }
          }
          // Diagnose-Hinweis wenn gar nichts gefunden (Piped down + kein YT-Key).
          const note = candidates.length === 0
            ? (env.YOUTUBE_API_KEY ? 'Keine neuen Treffer' : 'Piped nicht erreichbar und kein YOUTUBE_API_KEY gesetzt')
            : null;
          return jsonResponse({ success: true, world, candidates, note });
        } catch (e) { return errorResponse(`Video-KI-Vorschlag-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/videos/batch  (C2: Batch-Freigabe/-Ablehnung) ──
      // Body: { ids: [...], action: 'confirm'|'reject'|'delete' }
      //   oder { action, all_pending: true } -> alle pending-Videos.
      if (method === 'POST' && path === '/api/admin/videos/batch') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Content-Editor-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const action = String(body?.action || '');
          if (!['confirm', 'reject', 'delete'].includes(action)) {
            return errorResponse('action muss confirm|reject|delete sein', 400);
          }
          let ids = Array.isArray(body?.ids) ? body.ids.map(String) : [];
          // all_pending: IDs aller pending-Videos laden.
          if (body?.all_pending === true) {
            const pr = await fetch(
              `${SUPABASE_URL}/rest/v1/archive_videos?status=eq.pending&select=id`,
              { headers: svcHeaders });
            ids = (pr.ok ? await pr.json().catch(() => []) : []).map((v) => v.id);
          }
          if (ids.length === 0) return jsonResponse({ success: true, count: 0 });
          const idList = ids.map(encodeURIComponent).join(',');

          let res;
          if (action === 'delete') {
            res = await fetch(`${SUPABASE_URL}/rest/v1/archive_videos?id=in.(${idList})`,
              { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
          } else {
            const status = action === 'confirm' ? 'confirmed' : 'rejected';
            res = await fetch(`${SUPABASE_URL}/rest/v1/archive_videos?id=in.(${idList})`,
              { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify({ status }) });
          }
          if (!res.ok && res.status !== 204) {
            return errorResponse(`Batch-${action} fehlgeschlagen: ${res.status}`);
          }
          logAudit(svcHeaders, { admin_username: caller.username, action: `video_batch_${action}`, details: { count: ids.length } });
          return jsonResponse({ success: true, count: ids.length, action });
        } catch (e) { return errorResponse(`Batch-Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/videos/quality  (C4: KI-Qualitaetscheck) ──
      // Body: { title, channel? } -> { score, verdict, clickbait, reasons }
      if (method === 'POST' && path === '/api/admin/videos/quality') {
        if (!['admin', 'root_admin', 'content_editor', 'moderator'].includes(caller.role)) {
          return errorResponse('Keine Berechtigung', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const title = String(body?.title || '').slice(0, 300);
          const channel = String(body?.channel || '').slice(0, 120);
          if (!title) return errorResponse('title fehlt', 400);
          const sys = [
            'Du bewertest die Serioesitaet eines YouTube-Videos anhand von Titel + Kanal.',
            'Antworte als JSON-Objekt:',
            '{ "score": 0-100 (Serioesitaet/Qualitaet), "verdict": einer aus "serioes"|"unsicher"|"clickbait",',
            '  "clickbait": true|false, "reasons": [ kurze Stichpunkte auf Deutsch, max 4 ] }.',
          ].join('\n');
          const q = await aiJson(env, sys, `Titel: ${title}\nKanal: ${channel || '(unbekannt)'}`, 300);
          return jsonResponse({
            success: true,
            score: Math.max(0, Math.min(100, Math.round(Number(q.score) || 50))),
            verdict: ['serioes', 'unsicher', 'clickbait'].includes((q.verdict || '').toLowerCase()) ? q.verdict.toLowerCase() : 'unsicher',
            clickbait: q.clickbait === true,
            reasons: Array.isArray(q.reasons) ? q.reasons.map(String).slice(0, 4) : [],
          });
        } catch (e) { return errorResponse(`Quality-Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/videos  (Liste fuer Admin-Review, alle Status) ──
      // ?world=... &status=pending|confirmed|rejected|all &limit=200
      if (method === 'GET' && path === '/api/admin/videos') {
        try {
          const world = url.searchParams.get('world');
          const status = url.searchParams.get('status') || 'all';
          const limit = Math.min(
            500,
            parseInt(url.searchParams.get('limit') || '200')
          );
          let filter = '';
          if (world && VIDEO_WORLDS.has(world)) {
            filter += `&worlds=cs.{${world}}`;
          }
          if (status !== 'all' && VIDEO_STATUSES.has(status)) {
            filter += `&status=eq.${status}`;
          }
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/archive_videos?select=*${filter}&order=created_at.desc&limit=${limit}`,
            { headers: svcHeaders }
          );
          if (!res.ok) return errorResponse(`Supabase ${res.status}`, res.status);
          const rows = await res.json().catch(() => []);
          return jsonResponse({
            success: true,
            videos: Array.isArray(rows) ? rows : [],
          });
        } catch (e) {
          return errorResponse(`Video-Liste-Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/videos  (Video einpflegen) ────────────────────
      // Body: { youtube_url|youtube_video_id, raw_title?, youtube_title?,
      //         thumbnail_url?, category?, worlds:[...], status? }
      // Fehlende Titel/Thumbnail werden best-effort via oEmbed gefuellt.
      if (method === 'POST' && path === '/api/admin/videos') {
        try {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}

          const videoId = extractYoutubeId(
            body.youtube_video_id || body.youtube_url
          );
          if (!videoId) {
            return errorResponse(
              'Ungueltige YouTube-URL oder Video-ID',
              400,
              'invalid_youtube_id'
            );
          }

          // Worlds validieren -- mindestens eine gueltige Welt.
          const worlds = Array.isArray(body.worlds)
            ? body.worlds.filter((w) => VIDEO_WORLDS.has(String(w)))
            : [];
          if (worlds.length === 0) {
            return errorResponse(
              'Mindestens eine gueltige Welt erforderlich (materie/energie/vorhang/ursprung)',
              400,
              'invalid_worlds'
            );
          }

          // Status: content_editor darf nur 'pending'/'confirmed' setzen.
          let status = VIDEO_STATUSES.has(body.status) ? body.status : 'pending';
          if (status === 'rejected') status = 'pending';

          // Titel/Thumbnail best-effort aus oEmbed nachladen wenn nicht gesetzt.
          let youtubeTitle = body.youtube_title || null;
          let thumbnailUrl = body.thumbnail_url || null;
          if (!youtubeTitle || !thumbnailUrl) {
            const meta = await fetchYoutubeOembed(videoId);
            if (meta) {
              youtubeTitle = youtubeTitle || meta.title;
              thumbnailUrl = thumbnailUrl || meta.thumbnail_url;
            }
          }
          thumbnailUrl =
            thumbnailUrl ||
            `https://img.youtube.com/vi/${videoId}/mqdefault.jpg`;

          const row = {
            youtube_video_id: videoId,
            raw_title:
              body.raw_title != null
                ? String(body.raw_title).slice(0, 500)
                : youtubeTitle,
            youtube_title: youtubeTitle
              ? String(youtubeTitle).slice(0, 500)
              : null,
            thumbnail_url: thumbnailUrl,
            category: body.category
              ? String(body.category).slice(0, 80)
              : null,
            worlds,
            status,
            created_at: new Date().toISOString(),
          };

          const res = await fetch(`${SUPABASE_URL}/rest/v1/archive_videos`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=representation' },
            body: JSON.stringify(row),
          });
          if (!res.ok) {
            const t = await res.text().catch(() => '');
            return errorResponse(`Insert-Fehler: ${res.status} ${t.slice(0, 200)}`);
          }
          const inserted = await res.json().catch(() => []);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'video_create',
            target_id: Array.isArray(inserted) ? inserted[0]?.id : null,
            details: { youtube_video_id: videoId, worlds, status },
          });
          return jsonResponse({
            success: true,
            video: Array.isArray(inserted) ? inserted[0] : null,
          });
        } catch (e) {
          return errorResponse(`Video-Insert-Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/videos/:id/confirm  (sichtbar schalten) ───────
      if (
        method === 'POST' &&
        path.startsWith('/api/admin/videos/') &&
        path.endsWith('/confirm')
      ) {
        try {
          const id = path.split('/')[4];
          if (!id) return errorResponse('Video-ID fehlt', 400);
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/archive_videos?id=eq.${encodeURIComponent(id)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify({ status: 'confirmed' }),
            }
          );
          if (!res.ok) return errorResponse(`Confirm-Fehler: ${res.status}`);
          const rows = await res.json().catch(() => []);
          if (!Array.isArray(rows) || rows.length === 0) {
            return errorResponse('Video nicht gefunden', 404);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'video_confirm',
            target_id: id,
          });
          return jsonResponse({ success: true, video: rows[0] });
        } catch (e) {
          return errorResponse(`Confirm-Fehler: ${e.message}`);
        }
      }

      // ── PATCH /api/admin/videos/:id  (Kategorie + Welten nachbearbeiten) ─
      // Body: { category?, worlds?: [...] }. Root-Admin/Content-Editor/Admin
      // koennen ein bereits eingepflegtes Video umkategorisieren oder die
      // Welten-Zuordnung aendern.
      if (
        method === 'PATCH' &&
        path.startsWith('/api/admin/videos/') &&
        path.split('/').length === 5
      ) {
        try {
          const id = path.split('/')[4];
          if (!id) return errorResponse('Video-ID fehlt', 400);
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const patch = {};
          if (body.category !== undefined) {
            patch.category = body.category
              ? String(body.category).slice(0, 80)
              : null;
          }
          if (Array.isArray(body.worlds)) {
            const worlds = body.worlds.filter((w) => VIDEO_WORLDS.has(String(w)));
            if (worlds.length === 0) {
              return errorResponse(
                'Mindestens eine gueltige Welt erforderlich',
                400,
                'invalid_worlds'
              );
            }
            patch.worlds = worlds;
          }
          // C3: Video <-> Modul-Verknuepfung. module_code='' loest die Bindung.
          if (body.module_code !== undefined) {
            const code = String(body.module_code || '').trim().toUpperCase();
            patch.module_code = code || null;
            patch.module_world = code
              ? (VIDEO_WORLDS.has(String(body.module_world)) ? String(body.module_world) : null)
              : null;
          }
          if (Object.keys(patch).length === 0) {
            return errorResponse('Nichts zu aendern (category/worlds/module)', 400);
          }
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/archive_videos?id=eq.${encodeURIComponent(id)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify(patch),
            }
          );
          if (!res.ok) {
            const t = await res.text().catch(() => '');
            return errorResponse(`Update-Fehler: ${res.status} ${t.slice(0, 200)}`);
          }
          const rows = await res.json().catch(() => []);
          if (!Array.isArray(rows) || rows.length === 0) {
            return errorResponse('Video nicht gefunden', 404);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'video_update',
            target_id: id,
            details: patch,
          });
          return jsonResponse({ success: true, video: rows[0] });
        } catch (e) {
          return errorResponse(`Update-Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/videos/:id/reject  (ausblenden, nicht loeschen) ─
      if (
        method === 'POST' &&
        path.startsWith('/api/admin/videos/') &&
        path.endsWith('/reject')
      ) {
        try {
          const id = path.split('/')[4];
          if (!id) return errorResponse('Video-ID fehlt', 400);
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/archive_videos?id=eq.${encodeURIComponent(id)}`,
            {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=representation' },
              body: JSON.stringify({ status: 'rejected' }),
            }
          );
          if (!res.ok) return errorResponse(`Reject-Fehler: ${res.status}`);
          const rows = await res.json().catch(() => []);
          if (!Array.isArray(rows) || rows.length === 0) {
            return errorResponse('Video nicht gefunden', 404);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'video_reject',
            target_id: id,
          });
          return jsonResponse({ success: true, video: rows[0] });
        } catch (e) {
          return errorResponse(`Reject-Fehler: ${e.message}`);
        }
      }

      // ── DELETE /api/admin/videos/:id  (endgueltig entfernen) ──────────
      if (
        method === 'DELETE' &&
        path.startsWith('/api/admin/videos/') &&
        path.split('/').length === 5
      ) {
        try {
          const id = path.split('/')[4];
          if (!id) return errorResponse('Video-ID fehlt', 400);
          const res = await fetch(
            `${SUPABASE_URL}/rest/v1/archive_videos?id=eq.${encodeURIComponent(id)}`,
            {
              method: 'DELETE',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            }
          );
          if (!res.ok) return errorResponse(`Delete-Fehler: ${res.status}`);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'video_delete',
            target_id: id,
          });
          return jsonResponse({ success: true, deleted: id });
        } catch (e) {
          return errorResponse(`Delete-Fehler: ${e.message}`);
        }
      }
    return NO_MATCH;
}
