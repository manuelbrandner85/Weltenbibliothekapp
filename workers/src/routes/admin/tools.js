import { logAudit } from '../../lib/admin-helpers.js';
import { GROQ_MODEL, groqOptions, aiJson, aiText } from '../../lib/ai.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { WORLD_TOOL_CONTEXT } from '../../lib/workshop.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminTools(request, env, ctx, url, path, method, caller, svcKey, svcHeaders, pushNotif) {

      // ── POST /api/admin/module-workshop/tool-spec (Batch2b) ────────────
      // KI-Komplett-Spezifikation aus einem Stichwort/Titel (Markdown-Text).
      if (method === 'POST' && path === '/api/admin/module-workshop/tool-spec') {
        if (!caller.isAdmin) return errorResponse('Admin-Rolle erforderlich', 403);
        let sb = {};
        try { sb = await request.clone().json(); } catch (_) {}
        const sbTitle = String(sb.title || '').trim().slice(0, 160);
        const sbWorld = String(sb.world || '').trim();
        const sbTemplate = String(sb.template || '').trim();
        if (sbTitle.length < 2) return errorResponse('Titel/Stichwort noetig', 400);
        const sp =
          'Erstelle eine vollstaendige, praezise Spezifikation fuer ein INTERAKTIVES Tool ' +
          `in der Flutter-App "Weltenbibliothek" (Welt: ${sbWorld || 'allgemein'}). ` +
          `Stichwort/Titel: "${sbTitle}".` +
          (sbTemplate ? ` Tool-Typ: ${sbTemplate}.` : '') + '\n\n' +
          'Gliedere als Markdown mit GENAU diesen Abschnitten:\n' +
          '## Zweck\n## Eingaben (Feld -> Typ -> Beispiel)\n' +
          '## Logik / Ablauf (Schritt fuer Schritt)\n## UI-Aufbau\n' +
          '## Beispiel-Durchlauf\n## Edge-Cases & Validierung\n\n' +
          'Konkret, umsetzbar, deutsch. Keine Code-Bloecke, nur klare Beschreibung. Max ~400 Woerter.';
        const oaiSpec = async (url, key, model) => {
          if (!key) return null;
          try {
            const r = await fetch(url, {
              method: 'POST',
              headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
              body: JSON.stringify({
                model,
                messages: [{ role: 'user', content: sp }],
                max_tokens: 900, temperature: 0.4,
                ...(model === GROQ_MODEL && groqOptions(900)),
              }),
            });
            if (!r.ok) return null;
            const d = await r.json().catch(() => null);
            return d?.choices?.[0]?.message?.content || null;
          } catch (_) { return null; }
        };
        let spec = await oaiSpec('https://api.groq.com/openai/v1/chat/completions', env.GROQ_API_KEY, GROQ_MODEL);
        if (!spec) spec = await oaiSpec('https://api.cerebras.ai/v1/chat/completions', env.CEREBRAS_API_KEY, 'llama-3.3-70b');
        if (!spec) spec = await oaiSpec('https://openrouter.ai/api/v1/chat/completions', env.OPENROUTER_API_KEY, 'meta-llama/llama-3.3-70b-instruct:free');
        if (!spec && env.AI) {
          try {
            const ar = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
              messages: [{ role: 'user', content: sp }], max_tokens: 900,
            });
            spec = ar?.response || null;
          } catch (_) {}
        }
        if (!spec) return jsonResponse({ success: false, spec: '', message: 'Keine KI verfuegbar.' });
        return jsonResponse({ success: true, spec: String(spec).trim().slice(0, 4000) });
      }

      // ── POST /api/admin/module-workshop/tool-request ───────────────
      // Vorschlag D: LOGIK-Modul anfragen -> GitHub-Issue-Bruecke.
      // Body: { world?, title, description }
      // Wenn env.GITHUB_TOKEN gesetzt: Issue automatisch erstellen.
      // Sonst: vorbefuellte GitHub-Issue-URL zurueckgeben (Admin klickt selbst).
      if (method === 'POST' && path === '/api/admin/module-workshop/tool-request') {
        // Jede Admin-Rolle (admin/moderator/content_editor/root_admin) darf Tools
        // bauen/erweitern lassen. Bei NICHT-Root geht die Anfrage aber zuerst zur
        // Root-Admin-Freigabe (pending_approval) -- erst nach Freigabe wird das
        // Issue erstellt/gebaut. (caller existiert hier nur fuer Admin-Rollen.)
        if (!caller.isAdmin) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const title = String(body?.title || '').trim().slice(0, 120);
          const description = String(body?.description || '').trim().slice(0, 2000);
          const world = body?.world || null;
          const mode = body?.mode === 'extend' ? 'extend' : 'new';
          const target = String(body?.target || '').trim().slice(0, 120);
          const refine = body?.refine !== false; // default: KI-Spezifikation erzeugen
          if (title.length < 3 || description.length < 10) {
            return errorResponse('Titel (min 3) und Beschreibung (min 10) noetig', 400);
          }

          // KI-Spezifikation erzeugen, damit das Issue fuer Claude Code direkt
          // umsetzbar ist (Zweck, Eingaben, Ausgaben, Daten, UI, Akzeptanz).
          let refinedSpec = '';
          if (refine) {
            try {
              const sys = [
                'Du bist Tech-Lead und schreibst eine praezise Umsetzungs-Spezifikation',
                'fuer ein interaktives Flutter-Tool/Feature der Weltenbibliothek-App.',
                mode === 'extend'
                  ? `Es geht um die ERWEITERUNG eines bestehenden Tools: "${target}".`
                  : 'Es geht um ein NEUES Tool/Feature.',
                'Schreibe auf Deutsch, strukturiert in Markdown mit Abschnitten:',
                '## Zweck, ## Nutzer-Interaktion, ## Eingaben, ## Ausgaben/Berechnung,',
                '## Datenquellen/Tabellen (falls noetig), ## UI-Skizze, ## Akzeptanzkriterien.',
                'Konkret, knapp, umsetzbar. Keine Floskeln.',
              ].join('\n');
              // Zeitlich begrenzen (9s): die KI-Spec ist optional -- wenn eine
              // KI-Quelle lahmt, darf der Endpunkt NICHT in den Client-Timeout
              // laufen (sonst "HTTP 0"). Issue wird dann ohne Spec erstellt.
              refinedSpec = await Promise.race([
                aiText(env, sys,
                  `Welt: ${world || 'unbestimmt'}\nTitel: ${title}\nWunsch: ${description}`,
                  900),
                new Promise((resolve) => setTimeout(() => resolve(''), 9000)),
              ]);
            } catch (_) { refinedSpec = ''; }
          }

          // Einfacher Admin: NICHT sofort bauen, sondern zur Root-Admin-Freigabe
          // parken. Spec/mode/target werden gespeichert, damit der Root-Admin bei
          // Freigabe genau dieses Tool bauen lassen kann.
          if (!caller.isRootAdmin) {
            await fetch(`${SUPABASE_URL}/rest/v1/tool_requests`, {
              method: 'POST',
              headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({
                world, title, description, mode, target: target || null,
                spec: refinedSpec || null,
                status: 'pending_approval',
                requested_by: caller.username,
              }),
            }).catch(() => {});
            logAudit(svcHeaders, {
              admin_username: caller.username,
              action: 'tool_request_pending',
              target_id: title,
              details: { world, mode, target },
            });
            return jsonResponse({
              success: true,
              pending_approval: true,
              refined_spec: refinedSpec || null,
              message: 'Zur Freigabe an den Root-Admin gesendet. '
                + 'Das Tool wird nach Freigabe automatisch gebaut.',
            });
          }

          const repo = 'manuelbrandner85/Weltenbibliothekapp';
          const issueTitle = `[${mode === 'extend' ? 'Tool-Erweiterung' : 'Tool-Anfrage'}] ${title}`;
          const issueBody = [
            `## ${mode === 'extend' ? 'Erweiterung eines Tools' : 'Neues interaktives Tool/Feature'}`,
            '',
            `**Welt:** ${world || 'unbestimmt'}`,
            mode === 'extend' && target ? `**Bestehendes Tool:** ${target}` : '',
            `**Angefragt von:** @${caller.username}`,
            '',
            '### Wunsch (Original)',
            description,
            '',
            refinedSpec ? '### KI-Spezifikation' : '',
            refinedSpec,
            '',
            '---',
            '_Erstellt aus der Funktions-Werkstatt im Admin-Dashboard.',
            'Braucht echten Code + App-Build durch Claude Code._',
            '',
            '<!-- claude-code: bitte dieses Tool/Feature implementieren und einen PR oeffnen -->',
          ].filter((l) => l !== '').join('\n');

          let issueUrl = null;
          let autoCreated = false;
          if (env.GITHUB_TOKEN) {
            try {
              const ghR = await fetch(`https://api.github.com/repos/${repo}/issues`, {
                method: 'POST',
                headers: {
                  'Authorization': `Bearer ${env.GITHUB_TOKEN}`,
                  'Accept': 'application/vnd.github+json',
                  'User-Agent': 'WeltenbibliothekWorker',
                  'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                  title: issueTitle,
                  body: issueBody,
                  labels: ['module-tool-request', 'claude-code'],
                }),
              });
              if (ghR.ok) {
                const data = await ghR.json().catch(() => ({}));
                issueUrl = data.html_url || null;
                autoCreated = true;
              } else {
                console.warn(`[tool-request] GitHub API ${ghR.status}`);
              }
            } catch (e) {
              console.warn(`[tool-request] GitHub Fehler: ${e.message}`);
            }
          }

          // Fallback: vorbefuellte "new issue"-URL (kein Secret noetig).
          const prefillUrl = `https://github.com/${repo}/issues/new?title=${encodeURIComponent(issueTitle)}&body=${encodeURIComponent(issueBody)}&labels=module-tool-request,claude-code`;

          // In tool_requests protokollieren.
          await fetch(`${SUPABASE_URL}/rest/v1/tool_requests`, {
            method: 'POST',
            headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              world, title, description,
              status: autoCreated ? 'issue_created' : 'open',
              github_issue_url: issueUrl,
              requested_by: caller.username,
            }),
          }).catch(() => {});

          logAudit(svcHeaders, {
            admin_username: caller.username,
            action: 'tool_request',
            target_id: title,
            details: { world, auto_created: autoCreated },
          });

          return jsonResponse({
            success: true,
            auto_created: autoCreated,
            issue_url: issueUrl,
            refined_spec: refinedSpec || null,
            // Wenn nicht auto-erstellt: Admin oeffnet diese URL und klickt "Submit".
            prefill_url: autoCreated ? null : prefillUrl,
          });
        } catch (e) {
          return errorResponse(`tool-request Fehler: ${e.message}`);
        }
      }

      // ── GET /api/admin/tools/approvals  (Root-Admin: offene Admin-Anfragen) ──
      // Listet Tool-Bau-/Erweiterungs-Anfragen einfacher Admins, die auf
      // Root-Admin-Freigabe warten.
      if (method === 'GET' && path === '/api/admin/tools/approvals') {
        if (!caller.isRootAdmin) return errorResponse('Nur Root-Admin', 403);
        try {
          const world = String(url.searchParams.get('world') || '').toLowerCase();
          const filter = world ? `&world=eq.${encodeURIComponent(world)}` : '';
          const r = await fetch(`${SUPABASE_URL}/rest/v1/tool_requests?select=*&status=eq.pending_approval${filter}&order=created_at.desc`, { headers: svcHeaders });
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({ success: true, approvals: Array.isArray(rows) ? rows : [] });
        } catch (e) { return errorResponse(`tool-approvals Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/tools/approvals/:id/(approve|reject) ──
      // Root-Admin gibt eine Admin-Anfrage frei (-> Issue + Auto-Build) oder lehnt ab.
      if (method === 'POST' && path.startsWith('/api/admin/tools/approvals/') &&
          (path.endsWith('/approve') || path.endsWith('/reject'))) {
        if (!caller.isRootAdmin) return errorResponse('Nur Root-Admin', 403);
        try {
          const parts = path.split('/');
          const id = parts[5];
          const action = parts[6];
          const sr = await fetch(`${SUPABASE_URL}/rest/v1/tool_requests?id=eq.${encodeURIComponent(id)}&limit=1`, { headers: svcHeaders });
          const arr = sr.ok ? await sr.json().catch(() => []) : [];
          const req = Array.isArray(arr) && arr[0];
          if (!req) return errorResponse('Anfrage nicht gefunden', 404);
          if (req.status !== 'pending_approval') {
            return errorResponse('Anfrage ist nicht mehr offen', 409);
          }
          if (action === 'reject') {
            await fetch(`${SUPABASE_URL}/rest/v1/tool_requests?id=eq.${encodeURIComponent(id)}`,
              { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify({ status: 'rejected' }) });
            logAudit(svcHeaders, {
              admin_username: caller.username, action: 'tool_request_rejected', target_id: req.title,
              details: { world: req.world, requested_by: req.requested_by },
            });
            return jsonResponse({ success: true, action: 'rejected' });
          }
          // approve -> Issue erstellen (-> Auto-Build + Auto-Merge greifen).
          const issue = await createToolIssue(env, {
            title: req.title, world: req.world, mode: req.mode || 'new',
            target: req.target, description: req.description, spec: req.spec,
          });
          await fetch(`${SUPABASE_URL}/rest/v1/tool_requests?id=eq.${encodeURIComponent(id)}`, {
            method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
            body: JSON.stringify({
              status: issue ? 'issue_created' : 'open',
              github_issue_url: issue?.url || null,
            }),
          }).catch(() => {});
          logAudit(svcHeaders, {
            admin_username: caller.username, action: 'tool_request_approved', target_id: req.title,
            details: { world: req.world, requested_by: req.requested_by, issue: issue?.url || null },
          });
          return jsonResponse({ success: true, action: 'approved', issue_url: issue?.url || null });
        } catch (e) { return errorResponse(`tool-approval Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // INHALTE-VERWALTUNG (Materie/Energie Tool-Inhalte direkt editieren)
      // Generischer, whitelisted CRUD ueber Inhalts-/Referenz-Tabellen.
      // ════════════════════════════════════════════════════════════════
      // Whitelist je Welt: nur diese Tabellen sind editierbar.
      const CONTENT_TABLES = {
        energie: [
          { table: 'dream_symbols', label: 'Traumsymbole' },
          { table: 'astrology_meanings', label: 'Astrologie-Bedeutungen' },
          { table: 'soul_number_meanings', label: 'Numerologie-Bedeutungen' },
          { table: 'hd_meanings', label: 'Human-Design-Lexikon' },
          { table: 'shamanic_power_animals', label: 'Krafttiere' },
          { table: 'shamanic_journey_guides', label: 'Schamanen-Reisen' },
          { table: 'moon_rituals', label: 'Mond-Rituale' },
          { table: 'ancestral_rituals', label: 'Ahnen-Rituale' },
          { table: 'chakra_symptoms', label: 'Chakra-Symptome' },
        ],
        materie: [],
      };
      const isContentTableAllowed = (world, tbl) =>
        (CONTENT_TABLES[world] || []).some((t) => t.table === tbl);

      // GET /api/admin/content/tables?world=energie
      if (method === 'GET' && path === '/api/admin/content/tables') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Content-Editor-Rolle erforderlich', 403);
        }
        const world = String(url.searchParams.get('world') || '').toLowerCase();
        return jsonResponse({ success: true, tables: CONTENT_TABLES[world] || [] });
      }

      // GET /api/admin/content/rows?world=&table=&limit=
      if (method === 'GET' && path === '/api/admin/content/rows') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Content-Editor-Rolle erforderlich', 403);
        }
        try {
          const world = String(url.searchParams.get('world') || '').toLowerCase();
          const tbl = String(url.searchParams.get('table') || '');
          const limit = Math.min(500, Math.max(1, parseInt(url.searchParams.get('limit') || '200')));
          if (!isContentTableAllowed(world, tbl)) return errorResponse('Tabelle nicht erlaubt', 403);
          const r = await fetch(
            `${SUPABASE_URL}/rest/v1/${tbl}?select=*&limit=${limit}&order=id.desc`,
            { headers: svcHeaders });
          if (!r.ok) {
            // Fallback ohne order (manche Tabellen haben keine id-Spalte)
            const r2 = await fetch(`${SUPABASE_URL}/rest/v1/${tbl}?select=*&limit=${limit}`, { headers: svcHeaders });
            const rows2 = r2.ok ? await r2.json().catch(() => []) : [];
            const cols2 = rows2[0] ? Object.keys(rows2[0]) : [];
            return jsonResponse({ success: true, rows: rows2, columns: cols2 });
          }
          const rows = await r.json().catch(() => []);
          const columns = rows[0] ? Object.keys(rows[0]) : [];
          return jsonResponse({ success: true, rows, columns });
        } catch (e) { return errorResponse(`content rows Fehler: ${e.message}`); }
      }

      // POST /api/admin/content/row  { world, table, row, id? }  -> upsert
      if (method === 'POST' && path === '/api/admin/content/row') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Content-Editor-Rolle erforderlich', 403);
        }
        try {
          const body = await request.clone().json().catch(() => ({}));
          const world = String(body?.world || '').toLowerCase();
          const tbl = String(body?.table || '');
          const row = body?.row && typeof body.row === 'object' ? body.row : null;
          const id = body?.id;
          if (!isContentTableAllowed(world, tbl)) return errorResponse('Tabelle nicht erlaubt', 403);
          if (!row) return errorResponse('row fehlt', 400);
          // id niemals ueberschreiben beim Update
          const payload = { ...row };
          delete payload.created_at;
          let res;
          if (id !== undefined && id !== null && id !== '') {
            delete payload.id;
            res = await fetch(`${SUPABASE_URL}/rest/v1/${tbl}?id=eq.${encodeURIComponent(id)}`,
              { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify(payload) });
          } else {
            delete payload.id;
            res = await fetch(`${SUPABASE_URL}/rest/v1/${tbl}`,
              { method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify(payload) });
          }
          if (!res.ok) { const t = await res.text().catch(() => ''); return errorResponse(`Speichern ${res.status}: ${t.slice(0, 200)}`, res.status); }
          logAudit(svcHeaders, { admin_username: caller.username, action: id ? 'content_update' : 'content_create', target_id: tbl, details: { world } });
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`content row Fehler: ${e.message}`); }
      }

      // DELETE /api/admin/content/row?world=&table=&id=
      if (method === 'DELETE' && path === '/api/admin/content/row') {
        if (!['admin', 'root_admin'].includes(caller.role)) {
          return errorResponse('Admin-Rolle erforderlich', 403);
        }
        try {
          const world = String(url.searchParams.get('world') || '').toLowerCase();
          const tbl = String(url.searchParams.get('table') || '');
          const id = url.searchParams.get('id');
          if (!isContentTableAllowed(world, tbl)) return errorResponse('Tabelle nicht erlaubt', 403);
          if (!id) return errorResponse('id fehlt', 400);
          const res = await fetch(`${SUPABASE_URL}/rest/v1/${tbl}?id=eq.${encodeURIComponent(id)}`,
            { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
          if (!res.ok && res.status !== 204) return errorResponse(`Loeschen ${res.status}`, res.status);
          logAudit(svcHeaders, { admin_username: caller.username, action: 'content_delete', target_id: tbl, details: { world, id } });
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`content delete Fehler: ${e.message}`); }
      }

      // ════════════════════════════════════════════════════════════════
      // TOOL-WERKSTATT (T1-T4): Verzeichnis, KI-Vorschlaege, Auto-Bau, Status
      // ════════════════════════════════════════════════════════════════
      const GH_REPO = 'manuelbrandner85/Weltenbibliothekapp';

      // Hilfs-Funktion: GitHub-Issue automatisch erstellen (Vollautomatik T3).
      // Gibt { url, number } oder null (kein Token / Fehler).
      async function createToolIssue(env, { title, world, mode, target, description, spec }) {
        if (!env.GITHUB_TOKEN) return null;
        const issueTitle = `[${mode === 'extend' ? 'Tool-Erweiterung' : 'Neues Tool'}] ${title}`;
        const issueBody = [
          `## ${mode === 'extend' ? 'Erweiterung eines Tools' : 'Neues interaktives Tool/Feature'}`,
          '', `**Welt:** ${world || 'unbestimmt'}`,
          mode === 'extend' && target ? `**Bestehendes Tool:** ${target}` : '',
          '', '### Wunsch', description || '',
          spec ? '\n### KI-Spezifikation\n' + spec : '',
          '', '---', '<!-- claude-code: bitte dieses Tool/Feature implementieren und einen PR oeffnen -->',
        ].filter((l) => l !== '').join('\n');
        try {
          const r = await fetch(`https://api.github.com/repos/${GH_REPO}/issues`, {
            method: 'POST',
            headers: { 'Authorization': `Bearer ${env.GITHUB_TOKEN}`, 'Accept': 'application/vnd.github+json', 'User-Agent': 'WeltenbibliothekWorker', 'Content-Type': 'application/json' },
            body: JSON.stringify({ title: issueTitle, body: issueBody, labels: ['module-tool-request', 'claude-code'] }),
          });
          if (r.ok) { const d = await r.json().catch(() => ({})); return { url: d.html_url || null, number: d.number || null }; }
        } catch (_) {}
        return null;
      }

      // ── GET /api/admin/tools?world=  (T1: Verzeichnis) ──
      if (method === 'GET' && path === '/api/admin/tools') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) return errorResponse('Keine Berechtigung', 403);
        try {
          const world = String(url.searchParams.get('world') || '').toLowerCase();
          const filter = world ? `&world=eq.${encodeURIComponent(world)}` : '';
          const r = await fetch(`${SUPABASE_URL}/rest/v1/app_tools?select=*${filter}&order=category.asc,name.asc`, { headers: svcHeaders });
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({ success: true, tools: Array.isArray(rows) ? rows : [] });
        } catch (e) { return errorResponse(`tools GET Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/tools  (T1: Tool anlegen/bearbeiten) ──
      if (method === 'POST' && path === '/api/admin/tools') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) return errorResponse('Keine Berechtigung', 403);
        try {
          const b = await request.clone().json().catch(() => ({}));
          const id = b?.id;
          const row = {
            world: String(b?.world || '').toLowerCase(),
            category: String(b?.category || 'Allgemein').slice(0, 60),
            name: String(b?.name || '').slice(0, 120),
            description: String(b?.description || '').slice(0, 600),
            content_table: b?.content_table ? String(b.content_table).slice(0, 80) : null,
            status: ['live', 'geplant', 'im_bau'].includes(b?.status) ? b.status : 'live',
            updated_at: new Date().toISOString(),
          };
          if (!row.world || !row.name) return errorResponse('world + name noetig', 400);
          let res;
          if (id) {
            res = await fetch(`${SUPABASE_URL}/rest/v1/app_tools?id=eq.${encodeURIComponent(id)}`,
              { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify(row) });
          } else {
            res = await fetch(`${SUPABASE_URL}/rest/v1/app_tools?on_conflict=world,name`,
              { method: 'POST', headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' }, body: JSON.stringify(row) });
          }
          if (!res.ok) { const t = await res.text().catch(() => ''); return errorResponse(`tools speichern ${res.status}: ${t.slice(0, 200)}`, res.status); }
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`tools POST Fehler: ${e.message}`); }
      }

      // ── DELETE /api/admin/tools?id=  ──
      if (method === 'DELETE' && path === '/api/admin/tools') {
        if (!['admin', 'root_admin'].includes(caller.role)) return errorResponse('Admin-Rolle erforderlich', 403);
        try {
          const id = url.searchParams.get('id');
          if (!id) return errorResponse('id fehlt', 400);
          await fetch(`${SUPABASE_URL}/rest/v1/app_tools?id=eq.${encodeURIComponent(id)}`,
            { method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=minimal' } });
          return jsonResponse({ success: true });
        } catch (e) { return errorResponse(`tools DELETE Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/tools/idea  (KI-Vorschlag im Erstellen/Aendern-Formular) ──
      // Body: { world, mode: 'new'|'extend', target? }
      // -> { title, description }  (neuer Tool-Vorschlag ODER Verbesserungs-Idee).
      if (method === 'POST' && path === '/api/admin/tools/idea') {
        if (!['admin', 'root_admin', 'content_editor'].includes(caller.role)) {
          return errorResponse('Keine Berechtigung', 403);
        }
        try {
          const b = await request.clone().json().catch(() => ({}));
          const world = String(b?.world || '').toLowerCase();
          const mode = b?.mode === 'extend' ? 'extend' : 'new';
          const target = String(b?.target || '').trim();
          const worldCtx = WORLD_TOOL_CONTEXT[world] || `die "${world}"-Welt`;
          // Bestehende Tools als Kontext (Duplikate vermeiden / passend bleiben).
          const r = await fetch(`${SUPABASE_URL}/rest/v1/app_tools?select=name,description&world=eq.${encodeURIComponent(world)}`, { headers: svcHeaders });
          const existing = r.ok ? await r.json().catch(() => []) : [];
          const names = existing.map((t) => t.name).join(', ');
          let sys, user;
          if (mode === 'extend' && target) {
            const cur = existing.find((t) => String(t.name).toLowerCase() === target.toLowerCase());
            sys = `Du schlaegst eine konkrete, umsetzbare Verbesserung fuer ein bestehendes App-Tool aus ${worldCtx} vor. ` +
              'Antworte als JSON-Objekt: { "title": "kurzer Titel der Verbesserung", "description": "2-4 Saetze was konkret verbessert/ergaenzt wird" }. Deutsch.';
            user = `Welt: ${world}\nTool: ${target}\nAktuelle Beschreibung: ${cur?.description || '(unbekannt)'}\n\nSchlage EINE sinnvolle Verbesserung vor.`;
          } else {
            sys = `Du schlaegst EIN neues, passendes interaktives Tool fuer ${worldCtx} vor (kein Duplikat). ` +
              'Antworte als JSON-Objekt: { "title": "kurzer Tool-Name", "description": "2-4 Saetze was es tut, Eingaben/Ausgaben" }. Deutsch.';
            user = `Bestehende Tools: ${names || '(keine)'}\n\nSchlage ein neues Tool vor das gut zur Welt passt und noch fehlt.`;
          }
          const idea = await aiJson(env, sys, user, 600);
          return jsonResponse({
            success: true,
            title: String(idea.title || '').slice(0, 120),
            description: String(idea.description || '').slice(0, 1500),
          });
        } catch (e) { return errorResponse(`tools idea Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/tools/scan  (T2: KI schlaegt neue Tools vor) ──
      if (method === 'POST' && path === '/api/admin/tools/scan') {
        if (!['admin', 'root_admin'].includes(caller.role)) return errorResponse('Admin-Rolle erforderlich', 403);
        try {
          const b = await request.clone().json().catch(() => ({}));
          const world = String(b?.world || '').toLowerCase();
          if (!['materie', 'energie', 'vorhang', 'ursprung'].includes(world)) return errorResponse('world ungueltig', 400);
          const r = await fetch(`${SUPABASE_URL}/rest/v1/app_tools?select=name,category&world=eq.${world}`, { headers: svcHeaders });
          const existing = r.ok ? await r.json().catch(() => []) : [];
          const names = existing.map((t) => t.name).join(', ');
          const sys = [
            `Du planst neue interaktive Tools/Features fuer ${WORLD_TOOL_CONTEXT[world] || `die "${world}"-Welt`} (Weltenbibliothek-App).`,
            'Schlage GENAU 3 NEUE, konkrete Tools vor, die thematisch zur Welt passen und den Bestand sinnvoll ergaenzen (keine Duplikate).',
            'Antworte als JSON-Array von 3 Objekten:',
            '{ "name": "kurzer Tool-Name", "category": "Kategorie", "description": "1-2 Saetze was es tut", "rationale": "warum es fehlt/passt" }. Deutsch.',
          ].join('\n');
          const arr = await aiJson(env, sys, `Bestehende Tools: ${names || '(keine)'}\n\nWelche 3 Tools fehlen?`, 800);
          const ideas = (Array.isArray(arr) ? arr : []).slice(0, 3)
            .map((i) => ({
              world, category: String(i.category || 'Allgemein').slice(0, 60),
              name: String(i.name || '').slice(0, 120), description: String(i.description || '').slice(0, 400),
              rationale: String(i.rationale || '').slice(0, 400), status: 'pending',
            })).filter((i) => i.name);
          if (ideas.length > 0) {
            await fetch(`${SUPABASE_URL}/rest/v1/tool_suggestions`,
              { method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify(ideas) });
          }
          return jsonResponse({ success: true, created: ideas.length });
        } catch (e) { return errorResponse(`tools scan Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/tools/suggestions?world=  ──
      if (method === 'GET' && path === '/api/admin/tools/suggestions') {
        if (!['admin', 'root_admin'].includes(caller.role)) return errorResponse('Admin-Rolle erforderlich', 403);
        try {
          const world = String(url.searchParams.get('world') || '').toLowerCase();
          const filter = world ? `&world=eq.${encodeURIComponent(world)}` : '';
          const r = await fetch(`${SUPABASE_URL}/rest/v1/tool_suggestions?select=*&status=eq.pending${filter}&order=created_at.desc`, { headers: svcHeaders });
          const rows = r.ok ? await r.json().catch(() => []) : [];
          return jsonResponse({ success: true, suggestions: Array.isArray(rows) ? rows : [] });
        } catch (e) { return errorResponse(`tool-suggestions Fehler: ${e.message}`); }
      }

      // ── POST /api/admin/tools/suggestions/:id/(accept|reject) (T2->T3) ──
      if (method === 'POST' && path.startsWith('/api/admin/tools/suggestions/') &&
          (path.endsWith('/accept') || path.endsWith('/reject'))) {
        if (!caller.isRootAdmin) return errorResponse('Nur Root-Admin', 403);
        try {
          const parts = path.split('/');
          const id = parts[5];
          const action = parts[6];
          const sr = await fetch(`${SUPABASE_URL}/rest/v1/tool_suggestions?id=eq.${encodeURIComponent(id)}&limit=1`, { headers: svcHeaders });
          const arr = sr.ok ? await sr.json().catch(() => []) : [];
          const sug = Array.isArray(arr) && arr[0];
          if (!sug) return errorResponse('Vorschlag nicht gefunden', 404);
          if (action === 'reject') {
            await fetch(`${SUPABASE_URL}/rest/v1/tool_suggestions?id=eq.${encodeURIComponent(id)}`,
              { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify({ status: 'rejected' }) });
            return jsonResponse({ success: true, action: 'rejected' });
          }
          // accept -> Issue auto-erstellen (Vollautomatik) + in app_tools als 'im_bau'
          const issue = await createToolIssue(env, {
            title: sug.name, world: sug.world, mode: 'new',
            description: sug.description, spec: sug.rationale,
          });
          await fetch(`${SUPABASE_URL}/rest/v1/tool_suggestions?id=eq.${encodeURIComponent(id)}`,
            { method: 'PATCH', headers: { ...svcHeaders, 'Prefer': 'return=minimal' }, body: JSON.stringify({ status: 'accepted', github_issue_url: issue?.url || null }) });
          // im Verzeichnis als geplant/im_bau vermerken
          await fetch(`${SUPABASE_URL}/rest/v1/app_tools?on_conflict=world,name`,
            { method: 'POST', headers: { ...svcHeaders, 'Prefer': 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({ world: sug.world, category: sug.category || 'Allgemein', name: sug.name, description: sug.description || '', status: issue ? 'im_bau' : 'geplant' }) }).catch(() => {});
          logAudit(svcHeaders, { admin_username: caller.username, action: 'tool_suggestion_accept', target_id: sug.name, details: { world: sug.world, auto_issue: !!issue } });
          return jsonResponse({ success: true, action: 'accepted', auto_created: !!issue, issue_url: issue?.url || null });
        } catch (e) { return errorResponse(`tool-suggestion accept Fehler: ${e.message}`); }
      }

      // ── GET /api/admin/tools/requests?world=  (T3: Status der Anfragen) ──
      if (method === 'GET' && path === '/api/admin/tools/requests') {
        if (!['admin', 'root_admin'].includes(caller.role)) return errorResponse('Admin-Rolle erforderlich', 403);
        try {
          const world = String(url.searchParams.get('world') || '').toLowerCase();
          const filter = world ? `&world=eq.${encodeURIComponent(world)}` : '';
          const r = await fetch(`${SUPABASE_URL}/rest/v1/tool_requests?select=*${filter}&order=created_at.desc&limit=30`, { headers: svcHeaders });
          const rows = r.ok ? await r.json().catch(() => []) : [];
          // Best-effort: GitHub-Issue-Status nachladen (offen/geschlossen + PR).
          const out = [];
          for (const req of (Array.isArray(rows) ? rows : [])) {
            let state = null, prUrl = null;
            const m = String(req.github_issue_url || '').match(/\/issues\/(\d+)/);
            if (m && env.GITHUB_TOKEN) {
              try {
                const gr = await fetch(`https://api.github.com/repos/${GH_REPO}/issues/${m[1]}`,
                  { headers: { 'Authorization': `Bearer ${env.GITHUB_TOKEN}`, 'Accept': 'application/vnd.github+json', 'User-Agent': 'WeltenbibliothekWorker' } });
                if (gr.ok) { const gd = await gr.json().catch(() => ({})); state = gd.state || null; prUrl = gd.pull_request?.html_url || null; }
              } catch (_) {}
            }
            out.push({ ...req, gh_state: state, pr_url: prUrl });
          }
          return jsonResponse({ success: true, requests: out });
        } catch (e) { return errorResponse(`tool-requests Fehler: ${e.message}`); }
      }
    return NO_MATCH;
}
