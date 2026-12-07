import { detectType, publicMediaUrl } from '../../../media.mjs';
import { logAudit } from '../../lib/admin-helpers.js';
import { aiJson } from '../../lib/ai.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { WORKSHOP_BRANCHES, WORKSHOP_WORLDS, WORLD_CODE_PREFIX, ensureTestQuestions, fetchExistingBranches, matchExistingBranch, normSources, normTestQuestions, normWorld, snapshotModule, tableForWorld } from '../../lib/workshop.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminModuleWorkshop(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ════════════════════════════════════════════════════════════════
      // v128 (2026-06-07): MODUL-WERKSTATT (Task 3)
      // KI-gestuetzte Modul-Erstellung & -Editierung im Admin-Dashboard.
      // ════════════════════════════════════════════════════════════════
      // Endpunkte:
      //   POST /api/admin/module-workshop/topics    -> KI-Themen-Vorschlaege
      //   POST /api/admin/module-workshop/generate  -> Vollst. Modul erstellen
      //   POST /api/admin/module-workshop/expand    -> Inhalte erweitern
      //   POST /api/admin/module-workshop/save      -> Persistieren in Tabelle
      //   GET  /api/admin/module-workshop/list      -> Vollst. Liste fuer Edit
      // Welt-Param: 'vorhang' oder 'ursprung' -> bestimmt die Tabelle.

      // WORKSHOP_BRANCHES / WORKSHOP_WORLDS / normWorld / tableForWorld sind
      // jetzt Top-Level (s.o.) damit auch der Cron-Auto-Scan sie nutzen kann.

      // workshopAiJson -> nutzt jetzt den globalen aiJson-Helper (5-Quellen-Kette).
      // Bleibt als duenner Alias erhalten damit die bestehenden Call-Sites
      // unveraendert weiterlaufen.
      const workshopAiJson = (systemMsg, userMsg, maxTokens = 1200) =>
        aiJson(env, systemMsg, userMsg, maxTokens);

      // ── POST /api/admin/module-workshop/topics ─────────────────────
      // Body: { hint: 'Freitext (kurz)', world: 'vorhang'|'ursprung' }
      // Returns: { suggestions: ['Thema 1', 'Thema 2', ...] }
      if (method === 'POST' && path === '/api/admin/module-workshop/topics') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const hint = String(body?.hint || '').trim().slice(0, 200);
          const world = normWorld(body?.world);
          const worldContextMap = {
            vorhang: 'die "Vorhang"-Welt: Machtpsychologie, Manipulationserkennung, Verhandlung, Koerpersprache, strategisches Denken, Schattenarbeit.',
            ursprung: 'die "Ursprung"-Welt: Bewusstsein, Gateway-Erfahrungen, Focus-Levels, Energie-Tools, Manifestation, Remote Viewing.',
            materie: 'die "Materie"-Welt: Recherche-Techniken, Netzwerk-Analyse, Quellenkritik, Geopolitik & Macht, Wirtschaft & Finanzen, Desinformation erkennen.',
            energie: 'die "Energie"-Welt: Energiearbeit, Meditation & Stille, Chakren & Aura, Manifestation, Intuition & Wahrnehmung, Heilung & Balance.',
          };
          const worldContext = worldContextMap[world] || worldContextMap.vorhang;
          const system = `Du hilfst beim Erstellen von Lern-Modulen fuer ${worldContext} Antworte AUSSCHLIESSLICH als JSON-Array von 5 Strings, je 3-8 Worte, auf Deutsch.`;
          const user = hint
            ? `Schlage 5 konkrete Modul-Themen vor, die zu folgendem Ausgangspunkt passen: "${hint}"`
            : `Schlage 5 spannende, noch nicht offensichtliche Modul-Themen vor.`;
          const arr = await workshopAiJson(system, user, 400);
          const suggestions = (Array.isArray(arr) ? arr : []).map(String).slice(0, 5);
          return jsonResponse({ success: true, suggestions });
        } catch (e) {
          return errorResponse(`Themen-Vorschlaege fehlgeschlagen: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/generate ───────────────────
      // Body: { topic: 'Lehrthema', world: 'vorhang'|'ursprung', branch?: '...' }
      // Returns: { module: { title, subtitle, branch, theory_content, case_study, exercise_description, xp_reward } }
      if (method === 'POST' && path === '/api/admin/module-workshop/generate') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const topic = String(body?.topic || '').trim();
          if (topic.length < 3) return errorResponse('topic fehlt', 400);
          const world = normWorld(body?.world);
          const tbl = tableForWorld(world);
          // Branch-Hinweis darf bestehend ODER ein komplett neues Thema sein.
          const branchHint = body?.branch ? String(body.branch).trim() : null;
          // Wenn der Admin explizit ein neues Thema will:
          const wantNewTheme = body?.new_theme === true;

          // Bestehende Bereiche der Welt laden (echte + Standard) fuer die
          // intelligente Zuordnung.
          const dbBranches = await fetchExistingBranches(tbl, svcHeaders);
          const allBranches = [...new Set([...dbBranches, ...WORKSHOP_BRANCHES[world]])];
          const branchList = allBranches.join(' | ');

          const system = [
            'Du bist Lehrredaktion fuer die Weltenbibliothek-App. Erstellst ein neues Lern-Modul (eine Lerneinheit).',
            'Ein "branch" ist der uebergeordnete Bereich/das Modul-Thema, dem die Lerneinheit zugeordnet wird.',
            'Schreibst praezise, sachlich, lebensnah. Kein Marketing-Sprech, keine Floskeln.',
            'Antworte AUSSCHLIESSLICH als JSON-Objekt mit den Feldern:',
            '  title (max 60 Zeichen),',
            '  subtitle (max 120 Zeichen),',
            wantNewTheme
              ? `  branch (Name eines KOMPLETT NEUEN Bereichs, 2-4 Worte; darf NICHT einer von diesen sein: ${branchList}),`
              : `  branch -- WICHTIG: Wenn der Inhalt thematisch zu einem dieser BESTEHENDEN Bereiche passt, nutze EXAKT diesen Namen: ${branchList}. NUR wenn er zu KEINEM passt, erfinde einen neuen, treffenden Bereich-Namen.`,
            '  theory_content (300-700 Worte, Markdown erlaubt: ## Ueberschriften, **fett**, Listen),',
            '  case_study (eine konkrete Fallgeschichte, 150-350 Worte),',
            '  exercise_description (1-3 praktische Uebungen, 100-300 Worte),',
            '  xp_reward (Integer zwischen 50 und 200, je nach Schwierigkeit),',
            '  test_questions (Array von 3-5 Quiz-Fragen, je { "question": "...", "options": [4 Antworten], "answer_index": 0-3 }),',
            '  sources (Array von 2-4 Quellen/Belegen, je { "title": "...", "url": "..." } -- seriose, real existierende Quellen).',
            'Inhalte auf Deutsch.',
          ].join('\n');
          const user = branchHint
            ? `Thema-Inhalt: ${topic}\nGewuenschter Bereich (branch): ${branchHint}\nErstelle die vollstaendige Lerneinheit.`
            : (wantNewTheme
              ? `Thema-Inhalt: ${topic}\nLege dafuer einen KOMPLETT NEUEN Bereich (branch) an und erstelle die vollstaendige Lerneinheit.`
              : `Thema-Inhalt: ${topic}\nOrdne es dem passenden BESTEHENDEN Bereich zu (oder neu, wenn nichts passt), und erstelle die vollstaendige Lerneinheit.`);
          const moduleData = await workshopAiJson(system, user, 4096);

          // ── Intelligente Bereich-Zuordnung ──
          let branch = String(moduleData.branch || '').trim() || branchHint || allBranches[0];
          if (!wantNewTheme) {
            // Auf bestehenden Bereich normalisieren (Case/Tippfehler-tolerant).
            const matched = matchExistingBranch(branch, allBranches);
            if (matched) branch = matched;
          }

          const xpRaw = Number(moduleData.xp_reward) || 100;
          const xp = Math.max(50, Math.min(200, Math.round(xpRaw)));

          // Tests fuer Vorhang/Ursprung garantieren (Pflicht laut Anforderung).
          let testQuestions = normTestQuestions(moduleData.test_questions);
          if ((world === 'vorhang' || world === 'ursprung') && testQuestions.length < 3) {
            testQuestions = await ensureTestQuestions(env, testQuestions, {
              title: moduleData.title || topic,
              theory_content: moduleData.theory_content || '',
            });
          }

          return jsonResponse({
            success: true,
            module: {
              title: String(moduleData.title || topic).slice(0, 120),
              subtitle: String(moduleData.subtitle || '').slice(0, 240),
              branch,
              theory_content: String(moduleData.theory_content || ''),
              case_study: String(moduleData.case_study || ''),
              exercise_description: String(moduleData.exercise_description || ''),
              xp_reward: xp,
              test_questions: testQuestions,
              sources: normSources(moduleData.sources),
            },
          });
        } catch (e) {
          return errorResponse(`Modul-Generierung fehlgeschlagen: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/expand ─────────────────────
      // Body: { world, current: { title, theory_content, case_study, exercise_description } }
      // Returns: { module: { title, subtitle, branch, theory_content, case_study, exercise_description, xp_reward } }
      if (method === 'POST' && path === '/api/admin/module-workshop/expand') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const branches = WORKSHOP_BRANCHES[world];
          const current = body?.current || {};
          if (!current.title || !current.theory_content) {
            return errorResponse('current.title + current.theory_content noetig', 400);
          }
          const system = [
            'Du verbesserst ein bestehendes Lern-Modul der Weltenbibliothek.',
            'Behalte den Charakter und Schwerpunkt bei, fuege aber substantielle Tiefe hinzu:',
            '  - Theory: ergaenze Mechanismen, Beispiele, Gegenargumente',
            '  - Case Study: konkrete Geschichte mit Personen, Daten, Wendung',
            '  - Uebungen: praxisnah, ohne Plattitueden',
            'Schreibst Deutsch, sachlich, ohne Marketing-Sprech.',
            'Antworte AUSSCHLIESSLICH als JSON-Objekt mit denselben Feldern wie Generate',
            '(inkl. test_questions [3-5 Quiz-Fragen je {question, options[4], answer_index}]',
            ' und sources [2-4 je {title, url}]).',
            `Branches: ${branches.join(' | ')}`,
          ].join('\n');
          const user = `Bestehender Inhalt:\n\nTitel: ${current.title}\nSubtitle: ${current.subtitle || ''}\nBranch: ${current.branch || ''}\n\nTheorie:\n${current.theory_content}\n\nFallstudie:\n${current.case_study || ''}\n\nUebung:\n${current.exercise_description || ''}\n\nBitte ausbauen.`;
          const moduleData = await workshopAiJson(system, user, 4096);
          const branch = branches.includes(moduleData.branch)
            ? moduleData.branch
            : (current.branch && branches.includes(current.branch) ? current.branch : branches[0]);
          const xpRaw = Number(moduleData.xp_reward) || Number(current.xp_reward) || 100;
          const xp = Math.max(50, Math.min(200, Math.round(xpRaw)));
          // Bestehende test_questions/sources behalten falls die KI keine liefert.
          const tq = normTestQuestions(moduleData.test_questions);
          const src = normSources(moduleData.sources);
          return jsonResponse({
            success: true,
            module: {
              title: String(moduleData.title || current.title).slice(0, 120),
              subtitle: String(moduleData.subtitle || current.subtitle || '').slice(0, 240),
              branch,
              theory_content: String(moduleData.theory_content || current.theory_content),
              case_study: String(moduleData.case_study || current.case_study || ''),
              exercise_description: String(moduleData.exercise_description || current.exercise_description || ''),
              xp_reward: xp,
              test_questions: tq.length > 0
                ? tq
                : (Array.isArray(current.test_questions) ? current.test_questions : []),
              sources: src.length > 0
                ? src
                : (Array.isArray(current.sources) ? current.sources : []),
            },
          });
        } catch (e) {
          return errorResponse(`Modul-Ausarbeitung fehlgeschlagen: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/translate (W4) ─────────────
      // Body: { module, target_lang }  -> uebersetzt Modul-Felder per KI.
      if (method === 'POST' && path === '/api/admin/module-workshop/translate') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const mod = body?.module || {};
          const langMap = { en: 'Englisch', tr: 'Tuerkisch', fr: 'Franzoesisch', es: 'Spanisch', ru: 'Russisch', ar: 'Arabisch' };
          const langCode = String(body?.target_lang || 'en').toLowerCase();
          const langName = langMap[langCode] || 'Englisch';
          const system = [
            `Du uebersetzt ein Lern-Modul vollstaendig nach ${langName}.`,
            'Behalte Markdown-Formatierung und Fachbegriffe sinnvoll bei.',
            'Antworte als JSON-Objekt mit EXAKT diesen Schluesseln (Werte uebersetzt):',
            '  title, subtitle, theory_content, case_study, exercise_description,',
            '  test_questions (Array {question, options[], answer_index unveraendert}).',
          ].join('\n');
          const payload = JSON.stringify({
            title: mod.title || '', subtitle: mod.subtitle || '',
            theory_content: mod.theory_content || '', case_study: mod.case_study || '',
            exercise_description: mod.exercise_description || '',
            test_questions: Array.isArray(mod.test_questions) ? mod.test_questions : [],
          });
          const tr = await aiJson(env, system, `Modul (JSON):\n${payload}`, 2600);
          return jsonResponse({
            success: true,
            lang: langCode,
            module: {
              ...mod,
              title: String(tr.title || mod.title || '').slice(0, 120),
              subtitle: String(tr.subtitle || mod.subtitle || '').slice(0, 240),
              theory_content: String(tr.theory_content || mod.theory_content || ''),
              case_study: String(tr.case_study || mod.case_study || ''),
              exercise_description: String(tr.exercise_description || mod.exercise_description || ''),
              test_questions: normTestQuestions(tr.test_questions).length > 0
                ? normTestQuestions(tr.test_questions)
                : (Array.isArray(mod.test_questions) ? mod.test_questions : []),
            },
          });
        } catch (e) {
          return errorResponse(`Uebersetzung fehlgeschlagen: ${e.message}`);
        }
      }

      // ── GET/POST /api/admin/module-workshop/scan-config (W7) ───────
      if (path === '/api/admin/module-workshop/scan-config') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          if (method === 'GET') {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/module_scan_config?id=eq.1&limit=1`,
              { headers: svcHeaders });
            const arr = r.ok ? await r.json().catch(() => []) : [];
            const cfg = (Array.isArray(arr) && arr[0]) || { enabled: true, worlds: WORKSHOP_WORLDS };
            return jsonResponse({ success: true, config: cfg });
          }
          // POST: { enabled?, worlds? }
          const body = await request.clone().json().catch(() => ({}));
          const patch = { updated_at: new Date().toISOString(), updated_by: caller.username };
          if (typeof body?.enabled === 'boolean') patch.enabled = body.enabled;
          if (Array.isArray(body?.worlds)) {
            patch.worlds = body.worlds.filter((w) => WORKSHOP_WORLDS.includes(w));
          }
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/module_scan_config?id=eq.1`,
            { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=representation' }, body: JSON.stringify(patch) });
          if (!r.ok) return errorResponse(`scan-config Update ${r.status}`, r.status);
          const arr = await r.json().catch(() => []);
          return jsonResponse({ success: true, config: (Array.isArray(arr) && arr[0]) || patch });
        } catch (e) {
          return errorResponse(`scan-config Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/module-workshop/list?world=vorhang ──────────
      // Vollstaendige Liste inkl. theory_content fuer Edit-Ansicht.
      if (method === 'GET' && path === '/api/admin/module-workshop/list') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const world = normWorld(url.searchParams.get('world'));
          const tbl = tableForWorld(world);
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?select=module_code,branch,branch_order,title,subtitle,is_boss_module,xp_reward,prerequisites,theory_content,case_study,exercise_description,test_questions,sources,cover_image_url&order=branch_order.asc,module_code.asc`,
            { headers: svcHeaders },
          );
          if (!r.ok) {
            const t = await r.text().catch(() => '');
            return errorResponse(`module-workshop list: ${r.status} ${t.slice(0, 200)}`);
          }
          const rows = await r.json().catch(() => []);
          return jsonResponse({ success: true, modules: Array.isArray(rows) ? rows : [] });
        } catch (e) {
          return errorResponse(`module-workshop list Fehler: ${e.message}`);
        }
      }

      // ── DELETE /api/admin/module-workshop/module?world=&code= (W2) ──
      // Loescht ein Modul endgueltig. Nur Root-Admin.
      if (method === 'DELETE' && path === '/api/admin/module-workshop/module') {
        if (!caller.isRootAdmin) {
          return errorResponse('Nur Root-Admin darf Module loeschen', 403);
        }
        try {
          const world = normWorld(url.searchParams.get('world'));
          const code = String(url.searchParams.get('code') || '').trim().toUpperCase();
          if (!code) return errorResponse('code fehlt', 400);
          const tbl = tableForWorld(world);
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?module_code=eq.${encodeURIComponent(code)}`,
            { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } },
          );
          if (!r.ok && r.status !== 204) {
            const t = await r.text().catch(() => '');
            return errorResponse(`Loeschen fehlgeschlagen: ${r.status} ${t.slice(0, 200)}`);
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'module_workshop_delete',
            target_id: code,
            details: { world },
          });
          return jsonResponse({ success: true, deleted: code });
        } catch (e) {
          return errorResponse(`module-workshop delete Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/reorder (W2) ──
      // Body: { world, order: [{ module_code, branch_order }, ...] }
      if (method === 'POST' && path === '/api/admin/module-workshop/reorder') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const tbl = tableForWorld(world);
          const order = Array.isArray(body?.order) ? body.order : [];
          if (order.length === 0) return errorResponse('order leer', 400);
          let updated = 0;
          for (const item of order) {
            const code = String(item?.module_code || '').trim().toUpperCase();
            const bo = Number(item?.branch_order);
            if (!code || !Number.isFinite(bo)) continue;
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/${tbl}?module_code=eq.${encodeURIComponent(code)}`,
              {
                method: 'PATCH',
                headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
                body: JSON.stringify({ branch_order: Math.round(bo) }),
              },
            );
            if (r.ok || r.status === 204) updated++;
          }
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'module_workshop_reorder',
            target_id: world,
            details: { count: updated },
          });
          return jsonResponse({ success: true, updated });
        } catch (e) {
          return errorResponse(`module-workshop reorder Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/cover (W3: Cover per KI) ────
      // Body: { world, title, hint? } -> generiert ein Bild (Workers-AI),
      // legt es in R2 ab und liefert die oeffentliche URL.
      if (method === 'POST' && path === '/api/admin/module-workshop/cover') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          if (!env.AI) return errorResponse('Workers-AI nicht verfuegbar', 503);
          if (!env.R2_BUCKET) return errorResponse('Kein R2-Bucket konfiguriert', 503);
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const title = String(body?.title || '').trim();
          const hint = String(body?.hint || '').trim();
          if (!title) return errorResponse('title fehlt', 400);
          const styleMap = {
            vorhang: 'dark cinematic, psychological, dramatic lighting, deep red accents',
            ursprung: 'cosmic, ethereal, consciousness, soft glowing light, deep blue and violet',
            materie: 'investigative, documentary, network of connections, muted earthy tones',
            energie: 'spiritual, energy flow, aura, warm golden and turquoise light',
          };
          const prompt = `Cover artwork for a learning module titled "${title}". ${hint ? hint + '. ' : ''}` +
            `Style: ${styleMap[world] || styleMap.vorhang}. Abstract, symbolic, no text, no letters, high detail, 16:9.`;
          // flux-1-schnell liefert { image: base64 }.
          const aiRes = await env.AI.run('@cf/black-forest-labs/flux-1-schnell', {
            prompt: prompt.slice(0, 2000),
          });
          const b64 = aiRes && aiRes.image;
          if (!b64) return errorResponse('Bildgenerierung lieferte kein Bild', 502);
          // base64 -> Bytes
          const bin = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
          const key = `module-covers/${world}/${Date.now()}-${Math.random().toString(36).slice(2, 8)}.png`;
          await env.R2_BUCKET.put(key, bin, { httpMetadata: { contentType: detectType(bin)?.mime || 'image/png' } });
          const publicUrl = publicMediaUrl(request, key);
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'module_cover_generate',
            details: { world, title },
          });
          return jsonResponse({ success: true, cover_image_url: publicUrl });
        } catch (e) {
          return errorResponse(`Cover-Generierung fehlgeschlagen: ${e.message}`);
        }
      }

      // ── GET /api/admin/module-workshop/versions?world=&code= (W5) ──
      if (method === 'GET' && path === '/api/admin/module-workshop/versions') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const world = normWorld(url.searchParams.get('world'));
          const code = String(url.searchParams.get('code') || '').trim().toUpperCase();
          if (!code) return errorResponse('code fehlt', 400);
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/module_versions?world=eq.${encodeURIComponent(world)}&module_code=eq.${encodeURIComponent(code)}&select=id,created_at,created_by&order=created_at.desc&limit=20`,
            { headers: svcHeaders });
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({ success: true, versions: Array.isArray(rows) ? rows : [] });
        } catch (e) {
          return errorResponse(`versions Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/undo (W5) ──────────────────
      // Body: { world, code }. Stellt den letzten Snapshot wieder her und
      // entfernt ihn (mehrfaches Undo geht weiter zurueck).
      if (method === 'POST' && path === '/api/admin/module-workshop/undo') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const code = String(body?.code || '').trim().toUpperCase();
          if (!code) return errorResponse('code fehlt', 400);
          const tbl = tableForWorld(world);
          const vr = await fetch(
            `${SUPABASE_URL}/rest/v1/module_versions?world=eq.${encodeURIComponent(world)}&module_code=eq.${encodeURIComponent(code)}&select=id,snapshot&order=created_at.desc&limit=1`,
            { headers: svcHeaders });
          const varr = vr.ok ? await vr.json().catch(() => []) : [];
          const ver = Array.isArray(varr) && varr[0];
          if (!ver) return errorResponse('Keine fruehere Version vorhanden', 404);
          const snap = ver.snapshot || {};
          // id/created_at aus dem Snapshot entfernen (PK/Timestamps nicht ueberschreiben).
          const restore = { ...snap };
          delete restore.id;
          delete restore.created_at;
          delete restore.updated_at;
          const rr = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?module_code=eq.${encodeURIComponent(code)}`,
            { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify(restore) });
          if (!rr.ok) return errorResponse(`Wiederherstellen ${rr.status}`, rr.status);
          // verbrauchten Snapshot loeschen
          await fetch(`${SUPABASE_URL}/rest/v1/module_versions?id=eq.${encodeURIComponent(ver.id)}`,
            { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'module_workshop_undo',
            target_id: code,
            details: { world },
          });
          return jsonResponse({ success: true, restored: code });
        } catch (e) {
          return errorResponse(`undo Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/save ───────────────────────
      // Body: { world, module: {...}, edit_code?: 'V-31' }
      // Bei edit_code: UPDATE; sonst INSERT mit auto-generiertem module_code.
      // Inhalts-Check: Mindestlaengen + Pflichtfelder + KI-Platzhalter-Warnung.
      if (method === 'POST' && path === '/api/admin/module-workshop/save') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const tbl = tableForWorld(world);
          const mod = body?.module || {};
          const editCode = body?.edit_code ? String(body.edit_code).trim().toUpperCase() : null;

          // ── Inhalts-Check ─────────────────────────────────────────
          const errors = [];
          if (!mod.title || String(mod.title).trim().length < 3) errors.push('title fehlt oder zu kurz');
          // Branch darf bestehend ODER ein komplett neues Thema sein (Freitext).
          const branchName = String(mod.branch || '').trim();
          if (branchName.length < 2 || branchName.length > 60) errors.push('branch (Thema) fehlt oder ungueltig');
          if (!mod.theory_content || String(mod.theory_content).trim().length < 200) {
            errors.push('theory_content zu kurz (min 200 Zeichen)');
          }
          if (!mod.case_study || String(mod.case_study).trim().length < 80) {
            errors.push('case_study zu kurz (min 80 Zeichen)');
          }
          if (!mod.exercise_description || String(mod.exercise_description).trim().length < 50) {
            errors.push('exercise_description zu kurz (min 50 Zeichen)');
          }
          // KI-Platzhalter erkennen
          const placeholderRe = /(\[einfuegen\]|\[bitte ergaenzen\]|\.\.\.tbd|TODO|XXX|Lorem ipsum)/i;
          for (const f of ['title', 'subtitle', 'theory_content', 'case_study', 'exercise_description']) {
            if (mod[f] && placeholderRe.test(String(mod[f]))) {
              errors.push(`${f} enthaelt Platzhalter`);
            }
          }
          if (errors.length > 0) {
            return jsonResponse({ success: false, errors }, 400);
          }

          // ── module_code + branch_order bestimmen ──────────────────
          // Gesamte Tabelle einmal laden (Codes + Branch + Order).
          const allR = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?select=module_code,branch,branch_order`,
            { headers: svcHeaders },
          );
          const allRows = allR.ok ? (await allR.json().catch(() => [])) : [];
          const prefix = WORLD_CODE_PREFIX[world] || 'V-';

          let moduleCode = editCode;
          if (!moduleCode) {
            const nums = allRows
              .map(e => parseInt(String(e.module_code || '').replace(prefix, ''), 10))
              .filter(n => !isNaN(n));
            const nextNum = nums.length > 0 ? Math.max(...nums) + 1 : 1;
            // Zero-padded auf 2 Stellen (V-06) -> konsistent mit Bestand.
            moduleCode = `${prefix}${String(nextNum).padStart(2, '0')}`;
          }

          // branch_order = Position INNERHALB des Branches.
          // FIX: bisher faelschlich der Branch-Index -> Kollision (V-31 unter V-01).
          // Neu: bei neuem Modul ans Ende des (ggf. neuen) Branches; bei Edit
          // bestehende Order behalten.
          let branchOrder;
          if (editCode) {
            const cur = allRows.find(e => String(e.module_code).toUpperCase() === editCode);
            branchOrder = (cur && Number.isFinite(Number(cur.branch_order)))
              ? Number(cur.branch_order)
              : 1;
          } else {
            const inBranch = allRows
              .filter(e => String(e.branch || '').trim() === branchName)
              .map(e => Number(e.branch_order))
              .filter(n => Number.isFinite(n));
            branchOrder = inBranch.length > 0 ? Math.max(...inBranch) + 1 : 1;
          }

          // W5: Vor dem Ueberschreiben eines bestehenden Moduls Snapshot sichern.
          if (editCode) {
            await snapshotModule(world, tbl, moduleCode, svcHeaders, caller.username);
          }

          // Tests fuer Vorhang/Ursprung garantieren (Pflicht).
          let saveTests = normTestQuestions(mod.test_questions);
          if ((world === 'vorhang' || world === 'ursprung') && saveTests.length < 3) {
            saveTests = await ensureTestQuestions(env, saveTests, {
              title: mod.title, theory_content: mod.theory_content,
            });
          }

          // ── Schreiben (UPSERT bei edit, INSERT bei new) ───────────
          const row = {
            module_code: moduleCode,
            branch: branchName,
            branch_order: branchOrder,
            title: String(mod.title).trim(),
            subtitle: String(mod.subtitle || '').trim(),
            is_boss_module: !!mod.is_boss_module,
            xp_reward: Math.max(50, Math.min(200, Math.round(Number(mod.xp_reward) || 100))),
            prerequisites: Array.isArray(mod.prerequisites) ? mod.prerequisites : [],
            theory_content: String(mod.theory_content),
            case_study: String(mod.case_study),
            exercise_description: String(mod.exercise_description),
            // test_questions ist NOT NULL -> immer ein Array mitschicken.
            test_questions: saveTests,
            sources: normSources(mod.sources),
            // W3: Cover-Bild (optional).
            cover_image_url: mod.cover_image_url ? String(mod.cover_image_url).slice(0, 500) : null,
          };

          const saveRes = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?on_conflict=module_code`,
            {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=representation' },
              body: JSON.stringify(row),
            },
          );
          if (!saveRes.ok) {
            const t = await saveRes.text().catch(() => '');
            return errorResponse(`module-workshop save: ${saveRes.status} ${t.slice(0, 300)}`);
          }

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: editCode ? 'module_workshop_edit' : 'module_workshop_create',
            target_id: moduleCode,
            details: { world, branch: row.branch, title: row.title },
          });

          return jsonResponse({
            success: true,
            module_code: moduleCode,
            action: editCode ? 'updated' : 'created',
            world,
          });
        } catch (e) {
          return errorResponse(`module-workshop save Fehler: ${e.message}`);
        }
      }

      // ════════════════════════════════════════════════════════════════
      // v128b (2026-06-07): MODUL-WERKSTATT AUTOMATIK (Vorschlaege A/B/C/D)
      // Manueller Button-Scan statt Cron -> spart Worker-Quota.
      // ════════════════════════════════════════════════════════════════

      // ── POST /api/admin/module-workshop/scan ───────────────────────
      // Body: { world, modes: ['new','improve','quality'] }
      // Analysiert den Modul-Bestand und schreibt Vorschlaege in
      // module_suggestions (status=pending). Returns { created: { new, improve, quality } }.
      if (method === 'POST' && path === '/api/admin/module-workshop/scan') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = normWorld(body?.world);
          const modes = Array.isArray(body?.modes) ? body.modes : ['new', 'improve', 'quality'];
          const tbl = tableForWorld(world);
          const branches = WORKSHOP_BRANCHES[world];

          // Bestehende Module laden (fuer Analyse).
          const listR = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?select=module_code,branch,title,subtitle,xp_reward,theory_content,case_study,exercise_description&order=branch.asc,module_code.asc`,
            { headers: svcHeaders },
          );
          const existing = listR.ok ? (await listR.json().catch(() => [])) : [];
          const created = { new: 0, improve: 0, quality: 0 };
          const rowsToInsert = [];

          // ── Modus A: NEUE Module (Luecken pro Branch finden) ────────
          if (modes.includes('new')) {
            // Branch-Abdeckung zaehlen.
            const perBranch = {};
            for (const b of branches) perBranch[b] = 0;
            for (const m of existing) {
              if (perBranch[m.branch] !== undefined) perBranch[m.branch]++;
            }
            // Schwaechste 2 Branches gezielt fuellen.
            const weakest = Object.entries(perBranch)
              .sort((a, b) => a[1] - b[1])
              .slice(0, 2)
              .map(e => e[0]);
            const titles = existing.map(m => m.title).filter(Boolean).join('; ');
            try {
              const system = [
                'Du planst neue Lern-Module fuer die Weltenbibliothek-App.',
                'Schlage GENAU 2 Vorschlaege vor: 1x ein neues Modul in einem BESTEHENDEN Thema,',
                'und 1x ein komplett NEUES Thema (Bereich), falls ein ganzer Themenbereich fehlt.',
                'Antworte AUSSCHLIESSLICH als JSON-Array mit 2 Objekten:',
                '  { "topic": "...", "branch": "Thema-Name", "is_new_theme": true|false, "rationale": "kurze Begruendung auf Deutsch" }',
                `Bestehende Themen: ${branches.join(' | ')}.`,
                `Bevorzugt schwach abgedeckt: ${weakest.join(', ')}.`,
              ].join('\n');
              const user = `Bereits vorhandene Modul-Titel: ${titles || '(keine)'}\n\nWelche 2 Vorschlaege (1 bestehend, 1 neues Thema)?`;
              const ideas = await workshopAiJson(system, user, 600);
              for (const idea of (Array.isArray(ideas) ? ideas : []).slice(0, 2)) {
                const topic = String(idea.topic || '').trim();
                if (topic.length < 3) continue;
                // Branch darf bestehend ODER neues Thema sein.
                const branch = String(idea.branch || '').trim() || weakest[0];
                const isNewTheme = !branches.includes(branch);
                // Vollstaendiges Modul generieren.
                const genSystem = [
                  'Du bist Lehrredaktion der Weltenbibliothek. Erstelle ein vollstaendiges Lern-Modul.',
                  'Antworte AUSSCHLIESSLICH als JSON-Objekt mit: title, subtitle, theory_content (300-600 Worte, Markdown), case_study (150-300 Worte), exercise_description (100-250 Worte), xp_reward (50-200). Deutsch.',
                ].join('\n');
                const mod = await workshopAiJson(genSystem, `Thema: ${topic}\nBranch/Bereich: ${branch}`, 3000);
                rowsToInsert.push({
                  world, kind: 'new', status: 'pending',
                  title: String(mod.title || topic).slice(0, 120),
                  subtitle: String(mod.subtitle || '').slice(0, 240),
                  branch,
                  theory_content: String(mod.theory_content || ''),
                  case_study: String(mod.case_study || ''),
                  exercise_description: String(mod.exercise_description || ''),
                  xp_reward: Math.max(50, Math.min(200, Math.round(Number(mod.xp_reward) || 100))),
                  rationale: (isNewTheme ? '[NEUES THEMA] ' : '') +
                    String(idea.rationale || `Modul im Bereich "${branch}"`).slice(0, 480),
                  created_by: `scan:${caller.username}`,
                });
                created.new++;
              }
            } catch (e) {
              console.warn(`[scan/new] ${e.message}`);
            }
          }

          // ── Modus B: VERBESSERUNGEN (duenne Module finden) ──────────
          if (modes.includes('improve')) {
            // Module mit kurzem theory_content (< 400 Zeichen) = Kandidaten.
            const thin = existing
              .filter(m => (m.theory_content || '').length < 400)
              .slice(0, 2);
            for (const m of thin) {
              try {
                const system = [
                  'Du verbesserst ein bestehendes, zu duennes Lern-Modul der Weltenbibliothek.',
                  'Baue Theorie, Fallstudie und Uebung substantiell aus. Behalte das Thema bei.',
                  'Antworte AUSSCHLIESSLICH als JSON-Objekt mit: title, subtitle, theory_content (300-600 Worte), case_study (150-300 Worte), exercise_description (100-250 Worte), xp_reward (50-200). Deutsch.',
                ].join('\n');
                const user = `Bestehend:\nTitel: ${m.title}\nTheorie: ${m.theory_content || '(leer)'}\nFallstudie: ${m.case_study || '(leer)'}\nUebung: ${m.exercise_description || '(leer)'}\n\nBaue aus.`;
                const mod = await workshopAiJson(system, user, 3000);
                rowsToInsert.push({
                  world, kind: 'improve', status: 'pending',
                  target_module_code: m.module_code,
                  title: String(mod.title || m.title).slice(0, 120),
                  subtitle: String(mod.subtitle || m.subtitle || '').slice(0, 240),
                  branch: m.branch,
                  theory_content: String(mod.theory_content || ''),
                  case_study: String(mod.case_study || ''),
                  exercise_description: String(mod.exercise_description || ''),
                  xp_reward: Math.max(50, Math.min(200, Math.round(Number(mod.xp_reward) || m.xp_reward || 100))),
                  rationale: `Modul "${m.title}" hatte nur ${(m.theory_content || '').length} Zeichen Theorie -- ausgebaut.`,
                  created_by: `scan:${caller.username}`,
                });
                created.improve++;
              } catch (e) {
                console.warn(`[scan/improve ${m.module_code}] ${e.message}`);
              }
            }
          }

          // ── Modus C: QUALITAETS-CHECK (kein KI-Verbrauch) ───────────
          if (modes.includes('quality')) {
            const placeholderRe = /(\[einfuegen\]|\[bitte ergaenzen\]|\.\.\.tbd|TODO|XXX|Lorem ipsum)/i;
            for (const m of existing) {
              const findings = [];
              if (!m.title || m.title.trim().length < 3) findings.push('Titel fehlt oder zu kurz');
              if (!m.theory_content || m.theory_content.trim().length < 200) {
                findings.push(`Theorie zu kurz (${(m.theory_content || '').length} Zeichen)`);
              }
              if (!m.case_study || m.case_study.trim().length < 80) findings.push('Fallstudie fehlt/zu kurz');
              if (!m.exercise_description || m.exercise_description.trim().length < 50) findings.push('Uebung fehlt/zu kurz');
              if (!branches.includes(m.branch)) findings.push(`Branch "${m.branch}" ist ungueltig`);
              for (const f of ['title', 'subtitle', 'theory_content', 'case_study', 'exercise_description']) {
                if (m[f] && placeholderRe.test(String(m[f]))) findings.push(`${f} enthaelt Platzhalter`);
              }
              if (findings.length > 0) {
                rowsToInsert.push({
                  world, kind: 'quality', status: 'pending',
                  target_module_code: m.module_code,
                  title: m.title || m.module_code,
                  branch: m.branch,
                  quality_findings: findings,
                  rationale: `${findings.length} Qualitaets-Problem(e) in Modul ${m.module_code}`,
                  created_by: `scan:${caller.username}`,
                });
                created.quality++;
              }
            }
          }

          // Vor dem Insert: alte pending-Vorschlaege desselben Scans verwerfen,
          // damit keine Duplikate auflaufen (idempotenter Re-Scan).
          if (rowsToInsert.length > 0) {
            const kinds = [...new Set(rowsToInsert.map(r => r.kind))];
            await fetch(
              `${SUPABASE_URL}/rest/v1/module_suggestions?world=eq.${world}&status=eq.pending&kind=in.(${kinds.join(',')})`,
              { method: 'DELETE', headers: svcHeaders },
            ).catch(() => {});
            const insR = await fetch(`${SUPABASE_URL}/rest/v1/module_suggestions`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify(rowsToInsert),
            });
            if (!insR.ok) {
              const t = await insR.text().catch(() => '');
              return errorResponse(`Vorschlaege speichern fehlgeschlagen: ${insR.status} ${t.slice(0, 200)}`);
            }
          }

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'module_workshop_scan',
            target_id: world,
            details: { modes, created },
          });
          return jsonResponse({ success: true, created });
        } catch (e) {
          return errorResponse(`module-workshop scan Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/module-workshop/suggestions?world=&status= ──
      if (method === 'GET' && path === '/api/admin/module-workshop/suggestions') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const world = normWorld(url.searchParams.get('world'));
          const status = url.searchParams.get('status') || 'pending';
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/module_suggestions?world=eq.${world}&status=eq.${encodeURIComponent(status)}&order=created_at.desc`,
            { headers: svcHeaders },
          );
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({ success: true, suggestions: Array.isArray(rows) ? rows : [] });
        } catch (e) {
          return errorResponse(`suggestions GET Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/suggestions/:id/accept ─────
      // Nur Root-Admin darf Vorschlaege final veroeffentlichen.
      if (method === 'POST' && path.startsWith('/api/admin/module-workshop/suggestions/') && path.endsWith('/accept')) {
        if (!caller.isRootAdmin) {
          return errorResponse('Nur Root-Admin darf Vorschlaege veroeffentlichen', 403);
        }
        try {
          const id = path.split('/')[5];
          if (!id) return errorResponse('id fehlt', 400);
          const sr = await fetch(
            `${SUPABASE_URL}/rest/v1/module_suggestions?id=eq.${encodeURIComponent(id)}&limit=1`,
            { headers: svcHeaders },
          );
          const arr = sr.ok ? await sr.json().catch(() => []) : [];
          const sug = Array.isArray(arr) && arr[0];
          if (!sug) return errorResponse('Vorschlag nicht gefunden', 404);
          if (sug.status !== 'pending') return errorResponse('Vorschlag bereits bearbeitet', 409);

          const world = sug.world;
          const tbl = tableForWorld(world);

          // Quality-Findings haben keinen Inhalt -> nur als erledigt markieren.
          if (sug.kind === 'quality') {
            await fetch(`${SUPABASE_URL}/rest/v1/module_suggestions?id=eq.${encodeURIComponent(id)}`, {
              method: 'PATCH',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({ status: 'accepted', reviewed_at: new Date().toISOString(), reviewed_by: caller.username }),
            });
            return jsonResponse({ success: true, action: 'quality_acknowledged' });
          }

          // new/improve: in die Modul-Tabelle schreiben.
          const branches = WORKSHOP_BRANCHES[world];
          // Branch darf bestehend ODER neues Thema (Freitext aus dem Vorschlag) sein.
          const accBranch = String(sug.branch || '').trim() || branches[0];
          const prefix = WORLD_CODE_PREFIX[world] || 'V-';
          const exR = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?select=module_code,branch,branch_order`,
            { headers: svcHeaders },
          );
          const exAll = exR.ok ? (await exR.json().catch(() => [])) : [];

          let moduleCode = sug.target_module_code;
          if (!moduleCode) {
            const nums = exAll.map(e => parseInt(String(e.module_code || '').replace(prefix, ''), 10)).filter(n => !isNaN(n));
            const nextNum = nums.length > 0 ? Math.max(...nums) + 1 : 1;
            moduleCode = `${prefix}${String(nextNum).padStart(2, '0')}`;
          }
          // branch_order: bei improve bestehende behalten, sonst ans Branch-Ende.
          let accBranchOrder;
          if (sug.target_module_code) {
            const cur = exAll.find(e => String(e.module_code).toUpperCase() === String(moduleCode).toUpperCase());
            accBranchOrder = (cur && Number.isFinite(Number(cur.branch_order))) ? Number(cur.branch_order) : 1;
          } else {
            const inBranch = exAll.filter(e => String(e.branch || '').trim() === accBranch)
              .map(e => Number(e.branch_order)).filter(n => Number.isFinite(n));
            accBranchOrder = inBranch.length > 0 ? Math.max(...inBranch) + 1 : 1;
          }
          // Tests fuer Vorhang/Ursprung garantieren (Pflicht).
          let accTests = normTestQuestions(sug.test_questions);
          if ((world === 'vorhang' || world === 'ursprung') && sug.kind !== 'quality' && accTests.length < 3) {
            accTests = await ensureTestQuestions(env, accTests, {
              title: sug.title || moduleCode, theory_content: sug.theory_content || '',
            });
          }
          const row = {
            module_code: moduleCode,
            branch: accBranch,
            branch_order: accBranchOrder,
            title: sug.title || moduleCode,
            subtitle: sug.subtitle || '',
            is_boss_module: false,
            xp_reward: sug.xp_reward || 100,
            prerequisites: [],
            theory_content: sug.theory_content || '',
            case_study: sug.case_study || '',
            exercise_description: sug.exercise_description || '',
            // test_questions ist NOT NULL -> immer ein Array mitschicken.
            test_questions: accTests,
            sources: normSources(sug.sources),
          };
          // W5: Bei 'improve' (Ueberschreiben) vorher Snapshot sichern.
          if (sug.target_module_code) {
            await snapshotModule(world, tbl, moduleCode, svcHeaders, caller.username);
          }
          const saveR = await fetch(`${SUPABASE_URL}/rest/v1/${tbl}?on_conflict=module_code`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
            body: JSON.stringify(row),
          });
          if (!saveR.ok) {
            const t = await saveR.text().catch(() => '');
            return errorResponse(`Modul speichern fehlgeschlagen: ${saveR.status} ${t.slice(0, 200)}`);
          }
          await fetch(`${SUPABASE_URL}/rest/v1/module_suggestions?id=eq.${encodeURIComponent(id)}`, {
            method: 'PATCH',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({ status: 'accepted', reviewed_at: new Date().toISOString(), reviewed_by: caller.username }),
          });
          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: sug.kind === 'new' ? 'suggestion_accept_new' : 'suggestion_accept_improve',
            target_id: moduleCode,
            details: { world, suggestion_id: id },
          });
          return jsonResponse({ success: true, action: sug.target_module_code ? 'updated' : 'created', module_code: moduleCode });
        } catch (e) {
          return errorResponse(`suggestion accept Fehler: ${e.message}`);
        }
      }

      // ── POST /api/admin/module-workshop/suggestions/:id/reject ─────
      if (method === 'POST' && path.startsWith('/api/admin/module-workshop/suggestions/') && path.endsWith('/reject')) {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const id = path.split('/')[5];
          if (!id) return errorResponse('id fehlt', 400);
          await fetch(`${SUPABASE_URL}/rest/v1/module_suggestions?id=eq.${encodeURIComponent(id)}`, {
            method: 'PATCH',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({ status: 'rejected', reviewed_at: new Date().toISOString(), reviewed_by: caller.username }),
          });
          return jsonResponse({ success: true, action: 'rejected' });
        } catch (e) {
          return errorResponse(`suggestion reject Fehler: ${e.message}`);
        }
      }
    return NO_MATCH;
}
