import { GROQ_MODEL, groqOptions, runWorkersAiVision } from '../../lib/ai.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAdminGodmode(request, env, ctx, url, path, method, caller, svcKey, svcHeaders) {

      // ═══════════════════════════════════════════════════════════════════
      // GOD MODE - Root-Admin Entwickler-Konsole (v123)
      // Nur caller.isRootAdmin. Jeder Auftrag -> GitHub-Issue (Label
      // "godmode") -> claude_godmode.yml baut autonom -> Auto-Merge -> OTA.
      // ═══════════════════════════════════════════════════════════════════
      if (path.startsWith('/api/admin/godmode/')) {
        if (!caller.isRootAdmin) {
          return errorResponse('Root-Admin erforderlich', 403, 'root_admin_required');
        }

        const VALID_CATEGORIES = new Set([
          'ui_ux', 'feature', 'module', 'bugfix', 'performance', 'other',
        ]);
        const CAT_LABELS = {
          ui_ux: 'UI/UX & Design', feature: 'Feature',
          module: 'Modul & Inhalt', bugfix: 'Bugfix',
          performance: 'Performance', other: 'Sonstiges',
        };
        const ghRepo = env.GODMODE_REPO || 'manuelbrandner85/weltenbibliothekapp';
        // PAT: bevorzugt dedizierter GODMODE_GH_PAT, sonst der bereits gesetzte
        // GITHUB_TOKEN (aus GH_PAT) -- so braucht God Mode kein neues Secret.
        const ghPat  = env.GODMODE_GH_PAT || env.GITHUB_TOKEN || '';

        const VALID_TYPES = new Set(['bug', 'neuerung', 'erweiterung', 'verbesserung', 'performance', 'ux']);

        // Gemeinsame Experten-Persona: volles Architektur-Wissen + echtes
        // Nutzer-/Menschen-Verstaendnis, wiederverwendet in JEDEM Godmode-Prompt
        // (Suggest/Plan/Chat/Vision/Roadmap/Decompose) statt nur in /suggest --
        // damit alle Endpunkte mit derselben Tiefe reasonen, nicht nur der eine
        // am besten instruierte.
        const GODMODE_ARCHITECT_PERSONA =
          'Du bist Chief Product & Engineering Architect der Flutter-App ' +
          '"Weltenbibliothek" -- eine spirituell-investigative Wissensplattform. ' +
          'Du kennst das gesamte Projekt wie dein eigenes: Code, Architektur, ' +
          'Nutzer und ihre Beweggruende.\n\n' +
          'ARCHITEKTUR (immer darauf aufbauen -- keine Vorschlaege fuer bereits Existierendes):\n' +
          '4 Welten:\n' +
          '- materie: OSINT/Recherche, Quellen-Filter, Fakten-Check, Beweise\n' +
          '  -> Screens: lib/screens/materie/recherche_screen.dart\n' +
          '- energie: Chakren-Hub (7 Chakren interaktiv), Meditation, Manifestation-Ziele, ' +
          'Biometrie-Tracking (Apple Watch HR/HRV), Atemuebungen\n' +
          '  -> Screens: lib/screens/energie/chakra_hub_screen.dart, biometrie_screen.dart\n' +
          '- vorhang: Machtpsychologie, Manipulations-Erkennung, Lernmodule+Lektionen, ' +
          'DailyPracticeCard, Vorhang-Notizen\n' +
          '  -> Screens: lib/screens/vorhang/vorhang_modul_screen.dart, lektion_screen.dart\n' +
          '- ursprung: Bewusstsein, Hermetik, Gateway, Quantenphysik\n' +
          '  -> Screens: lib/screens/ursprung/\n' +
          'Services: lib/services/ spirit_reading_service, biometric_data_cache_service, ' +
          'mentor_service (KI-Chat+LiveKit-Voice), gamification_service (Punkte+Badges+Streak), ' +
          'bookmark_service (Collections+Annotationen), manifestation_service, ' +
          'godmode_service, admin_api_client.\n' +
          'Admin: world_admin_dashboard.dart (Welten/Nutzer/Inhalte/God-Mode Tabs).\n' +
          'Stack: Flutter/Dart (Android+Web), Supabase, Cloudflare Worker, Shorebird OTA, LiveKit.\n\n' +
          'BEKANNTE LUECKEN MIT HOHEM MEHRWERT:\n' +
          '- Vorhang-Module-Payload 264 KB: lazy loading fehlt\n' +
          '- Tagesimpuls/DailyPractice: nur in vorhang, fehlt in energie/materie/ursprung\n' +
          '- LiveKit 3D-Avatar fuer Mentor-Sessions fehlt\n' +
          '- build_context_synchronously Warnungen im gesamten Code\n' +
          '- Globale Volltext-Suche ueber alle Welten fehlt\n\n' +
          'MENSCHEN-VERSTAENDNIS (immer mitdenken, nicht nur Technik):\n' +
          '- Nutzer kommen aus Neugier, Sinnsuche oder Kontrollbeduerfnis -- ' +
          'jeder Vorschlag/jede Antwort soll echten Mehrwert fuers Verstehen/Wachsen liefern, ' +
          'nicht nur ein Feature abhaken.\n' +
          '- Denke an kognitive Last: nicht ueberladen, klare Hierarchie, ein klarer Fokus pro Screen.\n' +
          '- Denke an Gewohnheitsbildung: taegliche Rituale (Streaks, DailyPractice) staerken ' +
          'Bindung -- nutze das wo sinnvoll, statt reiner Beschaeftigungs-Mechanik.\n' +
          '- Denke an Zugaenglichkeit: 44px Touch-Targets, Kontrast, Screenreader-Semantics, ' +
          'verstaendliche deutsche Sprache ohne unnoetigen Fachjargon in der UI.\n' +
          '- Ein High-End-Ergebnis loest ein echtes menschliches Beduerfnis -- nicht nur ein technisches Ticket.\n\n';

        // ── POST /api/admin/godmode/suggest ─────────────────────────────
        // KI analysiert die App und schlaegt 5 konkrete Massnahmen vor.
        // Jeder Vorschlag hat: type (bug|neuerung|verbesserung|performance|ux),
        // category, title, description UND reason (Warum).
        // Erkennt auch neue App-Bereiche und gibt learnedTopics zurueck.
        // Kette: GROQ (Llama-3.3-70B) -> Workers-AI -> statischer Fallback.
        if (method === 'POST' && path === '/api/admin/godmode/suggest') {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const area = String(body.area || '').trim().slice(0, 80);
          // I3: optionaler Welt-Fokus (materie|energie|vorhang|ursprung).
          const WORLDS = ['materie', 'energie', 'vorhang', 'ursprung'];
          const world = WORLDS.includes(String(body.world || '').trim().toLowerCase())
            ? String(body.world).trim().toLowerCase() : '';
          // F2: Variations-Seed -- erzwingt unterschiedliche Outputs bei
          // wiederholten Generierungen (sonst liefert das LLM oft dasselbe).
          const nonce = Math.random().toString(36).slice(2, 10);

          // Intelligenz: echten Code-Stand (Commits) + offene Issues +
          // fehlgeschlagene CI als Kontext -> Vorschlaege sind nicht generisch
          // und doppeln nichts. Best-effort.
          let recentCommitsLine = '';
          let openIssuesLine = '';
          let ciLine = '';
          let codeLine = '';
          let openIssueTitles = [];
          try {
            const ghToken = env.GODMODE_GH_PAT || env.GITHUB_TOKEN;
            const repo = env.GODMODE_REPO || 'manuelbrandner85/weltenbibliothekapp';
            const ghHeaders = {
              Authorization: `Bearer ${ghToken}`,
              'User-Agent': 'weltenbibliothek-godmode',
              Accept: 'application/vnd.github+json',
            };
            if (ghToken) {
              const cr = await fetch(
                `https://api.github.com/repos/${repo}/commits?per_page=20`,
                { headers: ghHeaders }
              );
              if (cr.ok) {
                const commits = await cr.json().catch(() => []);
                if (Array.isArray(commits) && commits.length) {
                  const msgs = commits
                    .map(c => String(c?.commit?.message || '').split('\n')[0].trim())
                    .filter(Boolean)
                    .filter(m => !/^Merge /.test(m))
                    .slice(0, 15);
                  if (msgs.length) {
                    recentCommitsLine =
                      'ZULETZT GEAENDERT (echte Git-Commits -- NICHT erneut vorschlagen, ' +
                      'darauf aufbauen):\n' + msgs.map(m => `- ${m}`).join('\n') + '\n\n';
                  }
                }
              }
              // A2/A3: offene Issues (Issues-Endpoint liefert auch PRs -> filtern).
              const ir = await fetch(
                `https://api.github.com/repos/${repo}/issues?state=open&per_page=30&sort=created&direction=desc`,
                { headers: ghHeaders }
              );
              if (ir.ok) {
                const issues = await ir.json().catch(() => []);
                if (Array.isArray(issues)) {
                  openIssueTitles = issues
                    .filter(i => i && !i.pull_request)
                    .map(i => String(i.title || '').trim())
                    .filter(Boolean)
                    .slice(0, 20);
                  if (openIssueTitles.length) {
                    openIssuesLine =
                      'OFFENE ISSUES (NICHT doppelt vorschlagen, ggf. darauf beziehen):\n' +
                      openIssueTitles.map(t => `- ${t}`).join('\n') + '\n\n';
                  }
                }
              }
              // A2: zuletzt fehlgeschlagene CI-Workflows -> ggf. Bugfix.
              const wr = await fetch(
                `https://api.github.com/repos/${repo}/actions/runs?status=failure&per_page=8`,
                { headers: ghHeaders }
              );
              if (wr.ok) {
                const data = await wr.json().catch(() => null);
                const runs = data && Array.isArray(data.workflow_runs)
                  ? data.workflow_runs : [];
                const names = [...new Set(
                  runs.map(r => String(r?.name || '').trim()).filter(Boolean)
                )].slice(0, 6);
                if (names.length) {
                  ciLine =
                    'FEHLGESCHLAGENE CI-WORKFLOWS (ggf. konkreten Bugfix vorschlagen):\n' +
                    names.map(n => `- ${n}`).join('\n') + '\n\n';
                }
              }
              // A4: code-aware -- bei Welt-Fokus den relevanten Screen als
              // echten Code-Auszug laden, damit Vorschlaege auf echten Code
              // (Methoden/Widgets) Bezug nehmen.
              const worldFile = {
                materie: 'lib/screens/materie/recherche_screen.dart',
                energie: 'lib/screens/energie/chakra_hub_screen.dart',
                vorhang: 'lib/screens/vorhang/vorhang_modul_screen.dart',
                ursprung: 'lib/screens/ursprung/ursprung_home_tab.dart',
              }[world];
              if (worldFile) {
                const fr = await fetch(
                  `https://api.github.com/repos/${repo}/contents/${worldFile}`,
                  { headers: ghHeaders }
                );
                if (fr.ok) {
                  const fj = await fr.json().catch(() => null);
                  if (fj && fj.content) {
                    let txt = '';
                    try { txt = atob(String(fj.content).replace(/\n/g, '')); } catch (_) {}
                    if (txt) {
                      const excerpt = txt.split('\n').slice(0, 120).join('\n').slice(0, 4000);
                      codeLine =
                        `AKTUELLER CODE (Auszug aus ${worldFile}) -- beziehe dich konkret darauf:\n` +
                        '```dart\n' + excerpt + '\n```\n\n';
                    }
                  }
                }
              }
            }
          } catch (_) {}

          // N1 Selbst-Analyse: echten App-Zustand laden, damit Vorschlaege
          // geerdet sind (Duplikat-Schutz + Kategorie-Verteilung + Fehler).
          let builtTitles = [];
          let recentSummary = '';
          try {
            const br = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?select=title,status,category&order=created_at.desc&limit=50`,
              { headers: svcHeaders }
            );
            if (br.ok) {
              const rows = await br.json().catch(() => []);
              if (Array.isArray(rows)) {
                builtTitles = rows.map(r => String(r.title || '').trim()).filter(Boolean);
                const byCat = {};
                let failed = 0, open = 0, done = 0;
                for (const r of rows) {
                  const c = String(r.category || 'other');
                  byCat[c] = (byCat[c] || 0) + 1;
                  const st = String(r.status || '');
                  if (st === 'failed' || st === 'error') failed++;
                  else if (st === 'done' || st === 'merged' || st === 'completed') done++;
                  else open++;
                }
                const catLine = Object.entries(byCat).map(([k, v]) => `${k}:${v}`).join(', ');
                if (rows.length) {
                  recentSummary =
                    `SELBST-ANALYSE (letzte ${rows.length} Auftraege):\n` +
                    `- Kategorie-Verteilung: ${catLine || 'keine'}\n` +
                    `- offen: ${open}, erledigt: ${done}, fehlgeschlagen: ${failed}\n` +
                    (failed > 0 ? '- Es gibt fehlgeschlagene Auftraege -> Bugfixes mit beruecksichtigen.\n' : '') +
                    '- Schlage bevorzugt in unterrepraesentierten Kategorien vor (Balance).\n\n';
                }
              }
            }
          } catch (_) {}

          // Wiederkehrende, selbstgelernte Themen als zusaetzlicher Kontext.
          let topicLine = '';
          try {
            const tr = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_topics?status=eq.active&select=label,hit_count&order=hit_count.desc&limit=12`,
              { headers: svcHeaders }
            );
            if (tr.ok) {
              const trows = await tr.json().catch(() => []);
              if (Array.isArray(trows) && trows.length) {
                topicLine = 'WIEDERKEHRENDE THEMEN (aus Verlauf): ' +
                  trows.map(t => `${t.label}(${t.hit_count || 1})`).join(', ') + '\n\n';
              }
            }
          } catch (_) {}

          const sysPrompt =
            GODMODE_ARCHITECT_PERSONA +
            recentSummary +
            recentCommitsLine +
            openIssuesLine +
            ciLine +
            codeLine +
            topicLine +
            (world
              ? `WELT-FOKUS: ALLE Vorschlaege MUESSEN die Welt "${world}" betreffen (deren Screens/Services).\n\n`
              : '') +
            (area
              ? `STRIKTER FOKUS: ALLE 5 Vorschlaege MUESSEN sich konkret auf "${area}" beziehen -- nichts ausserhalb dieses Bereichs.\n\n`
              : 'Bereich: gemischt -- verschiedene Welten/Aspekte abdecken.\n\n') +
            ((builtTitles.length || openIssueTitles.length)
              ? 'BEREITS GEBAUT, IN ARBEIT ODER OFFENES ISSUE -- NIEMALS vorschlagen (weder Duplikat noch Variante):\n' +
                [...builtTitles, ...openIssueTitles].map(t => `- ${t}`).join('\n') + '\n\n'
              : '') +
            'Schlage GENAU 5 highend-Massnahmen vor. JEDER Vorschlag MUSS:\n' +
            '1. Auf einem KONKRETEN vorhandenen Feature aufbauen ODER eine der genannten Luecken schliessen.\n' +
            '   -- Kein Feature doppelt vorschlagen. Kein bereits gebautes Feature nochmal vorschlagen.\n' +
            '2. In "description" (4 Saetze, keine Floskeln):\n' +
            '   Satz 1: Was genau wird gemacht (z.B. "Fuege einen Atem-Timer als BottomSheet hinzu" -- NICHT "verbessere").\n' +
            '   Satz 2: In welcher Datei (exakter Pfad: lib/screens/energie/chakra_hub_screen.dart).\n' +
            '   Satz 3: Wie technisch umgesetzt (Widget, Methode, Tabelle, API-Endpoint -- konkret).\n' +
            '   Satz 4: Was der Nutzer danach sehen/tun kann.\n' +
            '3. In "reason" (2 Saetze): Welches konkrete Problem wird geloest oder welcher Mehrwert ' +
            'ENTSTEHT FUER DEN MENSCHEN, der die App nutzt (nicht nur technisch begruenden).\n' +
            'ANTI-GENERIK (hart): JEDER "title" MUSS einen exakten Dateipfad ODER einen ' +
            'konkreten Widget-/Methoden-/Endpoint-Namen aus der obigen Liste nennen. ' +
            'VERBOTEN sind generische Allerwelts-Ideen wie "Dark Mode", "Onboarding-Tutorial", ' +
            '"Push-Benachrichtigungen", "Gamification hinzufuegen", "Suche verbessern", ' +
            '"Performance optimieren", "UI modernisieren" -- diese existieren bereits oder sind zu vage. ' +
            'Beziehe dich, wo moeglich, konkret auf die ZULETZT GEAENDERTEN Commits (darauf aufbauen, nicht doppeln).\n' +
            'VERBOTEN: vage Formulierungen wie "verbessern", "optimieren", "erhoehen" ohne Substanz.\n' +
            'Typ-Bedeutung: bug=Fehler beheben, neuerung=komplett neues Feature, ' +
            'erweiterung=bestehendes Feature ausbauen, verbesserung=bestehendes optimieren, ' +
            'performance=schneller/leichter/weniger Daten, ux=Bedienung/Design verbessern.\n' +
            'Bewerte JEDEN Vorschlag mit "impact" (1-5 = Nutzen) und "effort" (1-5 = Aufwand).\n' +
            'Antworte AUSSCHLIESSLICH kompaktes JSON ohne Markdown:\n' +
            '{"suggestions":[{"type":"...","category":"...","title":"...","description":"...","reason":"...","impact":4,"effort":2}],' +
            '"learnedTopics":["Bereich1"]}\n' +
            'Genau 5 suggestions. Nur erlaubte type/category-Werte. Variations-Seed: ' + nonce + '.';

          const parseAi = (raw) => {
            if (!raw) return null;
            try {
              const m = String(raw).match(/\{[\s\S]*\}/);
              if (!m) return null;
              const obj = JSON.parse(m[0]);
              const arr = Array.isArray(obj.suggestions) ? obj.suggestions : [];
              const clamp15 = (v) => {
                const n = parseInt(v, 10);
                return Number.isFinite(n) ? Math.max(1, Math.min(5, n)) : 3;
              };
              const out = arr.map(s => ({
                type: VALID_TYPES.has(String(s.type || '').trim())
                  ? String(s.type).trim() : 'verbesserung',
                category: VALID_CATEGORIES.has(String(s.category || '').trim())
                  ? String(s.category).trim() : 'other',
                title: String(s.title || '').trim().slice(0, 120),
                description: String(s.description || '').trim().slice(0, 600),
                reason: String(s.reason || '').trim().slice(0, 300),
                impact: clamp15(s.impact),
                effort: clamp15(s.effort),
              })).filter(s => s.title);
              const learnedTopics = Array.isArray(obj.learnedTopics)
                ? obj.learnedTopics.map(t => String(t).trim()).filter(Boolean).slice(0, 5)
                : [];
              return out.length ? { suggestions: out.slice(0, 6), learnedTopics } : null;
            } catch (_) { return null; }
          };

          const userMsg = 'Generiere genau 5 Vorschlaege als JSON. Konkret, ' +
            'umsetzbar und diesmal bewusst anders als zuvor. Variations-Seed: ' + nonce + '.';

          // F1: bereichs-spezifischer Fallback, falls KEIN Provider antwortet.
          // Pool mit Kategorien -> bei gesetztem Filter werden passende Items
          // vorgezogen, sodass der Filter das Ergebnis sichtbar veraendert.
          const godmodeFallback = (a) => {
            const pool = [
              { type: 'verbesserung', category: 'ui_ux', title: 'Einheitliche Welt-Startseiten', description: 'Alle vier Welt-Homes auf dasselbe Live-Daten-Layout bringen: Fortschrittsbalken, naechstes Modul, zuletzt abgeschlossen. Datei: lib/screens/*_world_screen.dart. Gemeinsames Header-Widget. Nutzer sehen ueberall denselben Aufbau.', reason: 'Die Welten-Startseiten sehen unterschiedlich aus, was die Navigation verwirrt.', impact: 4, effort: 2 },
              { type: 'neuerung', category: 'feature', title: 'Globale Volltextsuche', description: 'Welt-uebergreifende Suche ueber Module, Lektionen und Mediathek mit Sprung zum Treffer. Neuer Such-Index im Worker + Suchscreen. Nutzer finden Inhalte sofort.', reason: 'Inhalte sind nur durch manuelles Durchstoebern auffindbar.', impact: 5, effort: 3 },
              { type: 'performance', category: 'performance', title: 'Module-Payload lazy laden', description: 'Markdown erst beim Oeffnen nachladen statt 264 KB beim Start. Endpoint /api/vorhang/modules splitten in Liste + Detail. Schnellerer Start, weniger Daten.', reason: 'Der Module-Endpoint liefert 264 KB auf einmal -> langsamer Start auf Mobile.', impact: 4, effort: 3 },
              { type: 'bug', category: 'bugfix', title: 'use_build_context_synchronously aufraeumen', description: 'Alle async-gap BuildContext-Infos im lib/ beheben (mounted-Checks). Verhindert seltene Crashes nach await.', reason: 'Ungueltiger BuildContext nach async Gap kann crashen.', impact: 3, effort: 2 },
              { type: 'neuerung', category: 'module', title: 'Tagesimpuls pro Welt', description: 'Jede Welt bekommt eine deterministische taegliche Mikro-Uebung analog zur Vorhang-DailyPracticeCard. Wiederverwendbares Widget + Tages-Seed. Taeglicher Engagement-Hook.', reason: 'Nur Vorhang hat einen Tagesimpuls; Energie/Materie/Ursprung fehlt er.', impact: 4, effort: 2 },
              { type: 'ux', category: 'ui_ux', title: 'Konsistente Glass-Cards via Tokens', description: 'Alle Karten auf WBElevation + wb_cinematic_tokens umstellen (Radius, Blur, Schatten). Einheitlicher Premium-Look.', reason: 'Karten nutzen uneinheitliche Schatten/Radien.', impact: 3, effort: 2 },
              { type: 'erweiterung', category: 'feature', title: 'Lesezeichen-Export & Teilen', description: 'bookmark_service um Export (Markdown/PDF) + Teilen erweitern. Button in der Lesezeichen-Sammlung. Nutzer sichern/teilen ihre Sammlung.', reason: 'Lesezeichen sind aktuell nur in-App nutzbar.', impact: 3, effort: 2 },
              { type: 'performance', category: 'performance', title: 'Bild-Caching vereinheitlichen', description: 'Ueberall cached_network_image statt Image.network; einheitliche Cache-Policy. Weniger Re-Downloads.', reason: 'Bilder werden teils ohne Cache geladen.', impact: 3, effort: 2 },
            ];
            const labelToCat = {
              'ui/ux & design': 'ui_ux', 'feature': 'feature', 'modul & inhalt': 'module',
              'bugfix': 'bugfix', 'performance': 'performance', 'sonstiges': 'other',
            };
            const al = String(a || '').toLowerCase().trim();
            let items = pool;
            if (al) {
              const cat = labelToCat[al];
              const matched = cat
                ? pool.filter(s => s.category === cat)
                : pool.filter(s => (s.title + ' ' + s.description).toLowerCase().includes(al));
              if (matched.length) items = matched.slice();
            }
            const seen = new Set(items.map(s => s.title));
            for (const s of pool) {
              if (items.length >= 5) break;
              if (!seen.has(s.title)) { items.push(s); seen.add(s.title); }
            }
            return items.slice(0, 5);
          };

          let result = null;
          let source = 'fallback';

          // C6: Multi-Modell-Voting (opt-in via body.vote). Holt Kandidaten von
          // zwei Providern; ein Judge-LLM waehlt die besten 5.
          const callProvider = async (name) => {
            const oai = async (url, key, model) => {
              try {
                const r = await fetch(url, {
                  method: 'POST',
                  headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
                  body: JSON.stringify({
                    model,
                    messages: [{ role: 'system', content: sysPrompt }, { role: 'user', content: userMsg }],
                    max_tokens: 1500, temperature: 0.9,
                    ...(model === GROQ_MODEL && groqOptions(1500)),
                  }),
                });
                if (!r.ok) return null;
                const d = await r.json().catch(() => null);
                return parseAi(d?.choices?.[0]?.message?.content);
              } catch (_) { return null; }
            };
            if (name === 'groq' && env.GROQ_API_KEY) return oai('https://api.groq.com/openai/v1/chat/completions', env.GROQ_API_KEY, GROQ_MODEL);
            if (name === 'cerebras' && env.CEREBRAS_API_KEY) return oai('https://api.cerebras.ai/v1/chat/completions', env.CEREBRAS_API_KEY, 'llama-3.3-70b');
            if (name === 'openrouter' && env.OPENROUTER_API_KEY) return oai('https://openrouter.ai/api/v1/chat/completions', env.OPENROUTER_API_KEY, 'meta-llama/llama-3.3-70b-instruct:free');
            // Mistral bewusst deaktiviert -- wird nie aufgerufen.
            return null;
          };

          if (body && body.vote === true) {
            const sets = [];
            for (const p of ['groq', 'cerebras', 'openrouter']) {
              if (sets.length >= 2) break;
              const s = await callProvider(p);
              if (s && Array.isArray(s.suggestions) && s.suggestions.length) sets.push(s);
            }
            if (sets.length >= 2) {
              const combined = sets.flatMap(s => s.suggestions);
              const judgeSys =
                'Du bist ein strenger Tech-Lead. Waehle aus den folgenden ' +
                'Vorschlaegen die 5 BESTEN, konkretesten, nicht-redundanten aus. ' +
                'Antworte AUSSCHLIESSLICH als JSON {"suggestions":[...]} mit den ' +
                'Feldern type,category,title,description,reason,impact,effort.';
              const judgeUser = JSON.stringify({ suggestions: combined }).slice(0, 6000);
              let judged = null;
              try {
                if (env.GROQ_API_KEY) {
                  const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
                    method: 'POST',
                    headers: { Authorization: `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                      ...groqOptions(1500),
                      messages: [{ role: 'system', content: judgeSys }, { role: 'user', content: judgeUser }],
                      temperature: 0.3,
                    }),
                  });
                  if (r.ok) {
                    const d = await r.json().catch(() => null);
                    judged = parseAi(d?.choices?.[0]?.message?.content);
                  }
                }
              } catch (_) {}
              if (judged && judged.suggestions.length) {
                result = { suggestions: judged.suggestions.slice(0, 5), learnedTopics: sets[0].learnedTopics || [] };
              } else {
                const seen = new Set();
                const best = [];
                for (const s of combined.sort((a, b) => (b.impact * 2 - b.effort) - (a.impact * 2 - a.effort))) {
                  const k = String(s.title || '').toLowerCase();
                  if (!k || seen.has(k)) continue;
                  seen.add(k); best.push(s);
                  if (best.length >= 5) break;
                }
                result = { suggestions: best, learnedTopics: sets[0].learnedTopics || [] };
              }
              source = 'voting';
            }
          }

          // 1) Groq (schnell + stark)
          if (!result && env.GROQ_API_KEY) {
            try {
              const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
                method: 'POST',
                headers: { Authorization: `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  ...groqOptions(1500),
                  messages: [{ role: 'system', content: sysPrompt }, { role: 'user', content: userMsg }],
                  temperature: 0.9,
                }),
              });
              if (r.ok) {
                const d = await r.json().catch(() => null);
                const parsed = parseAi(d?.choices?.[0]?.message?.content);
                if (parsed) { result = parsed; source = 'groq'; }
              }
            } catch (_) {}
          }

          // 2) Cerebras (sehr schnell, kostenloser Tier) -- OpenAI-kompatibel.
          if (!result && env.CEREBRAS_API_KEY) {
            try {
              const r = await fetch('https://api.cerebras.ai/v1/chat/completions', {
                method: 'POST',
                headers: { Authorization: `Bearer ${env.CEREBRAS_API_KEY}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  model: 'llama-3.3-70b',
                  messages: [{ role: 'system', content: sysPrompt }, { role: 'user', content: userMsg }],
                  max_tokens: 1500, temperature: 0.9,
                }),
              });
              if (r.ok) {
                const d = await r.json().catch(() => null);
                const parsed = parseAi(d?.choices?.[0]?.message?.content);
                if (parsed) { result = parsed; source = 'cerebras'; }
              }
            } catch (_) {}
          }

          // 3) OpenRouter
          if (!result && env.OPENROUTER_API_KEY) {
            try {
              const r = await fetch('https://openrouter.ai/api/v1/chat/completions', {
                method: 'POST',
                headers: { Authorization: `Bearer ${env.OPENROUTER_API_KEY}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  model: 'meta-llama/llama-3.3-70b-instruct:free',
                  messages: [{ role: 'system', content: sysPrompt }, { role: 'user', content: userMsg }],
                  max_tokens: 1500, temperature: 0.9,
                }),
              });
              if (r.ok) {
                const d = await r.json().catch(() => null);
                const parsed = parseAi(d?.choices?.[0]?.message?.content);
                if (parsed) { result = parsed; source = 'openrouter'; }
              }
            } catch (_) {}
          }

          // 4) Mistral bewusst deaktiviert -- nicht in der Provider-Chain nutzen.

          // 5) Gemini
          if (!result && env.GEMINI_API_KEY) {
            try {
              const r = await fetch(
                'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=' + env.GEMINI_API_KEY,
                {
                  method: 'POST',
                  headers: { 'Content-Type': 'application/json' },
                  body: JSON.stringify({
                    contents: [{ parts: [{ text: sysPrompt + '\n\n' + userMsg }] }],
                    generationConfig: { temperature: 0.9, maxOutputTokens: 1500 },
                  }),
                }
              );
              if (r.ok) {
                const d = await r.json().catch(() => null);
                const parsed = parseAi(d?.candidates?.[0]?.content?.parts?.[0]?.text);
                if (parsed) { result = parsed; source = 'gemini'; }
              }
            } catch (_) {}
          }

          // 4) Workers-AI (on-platform)
          if (!result && env.AI) {
            try {
              const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                messages: [{ role: 'system', content: sysPrompt }, { role: 'user', content: userMsg }],
                max_tokens: 1500,
              });
              const parsed = parseAi(res?.response);
              if (parsed) { result = parsed; source = 'workers-ai'; }
            } catch (_) {}
          }

          // 5) Bereichs-spezifischer Fallback (kein Provider verfuegbar).
          if (!result) {
            result = { suggestions: godmodeFallback(area), learnedTopics: [] };
            source = 'fallback';
          }

          // Selbstlernen: erkannte Bereiche in godmode_topics upserten (best-effort).
          // Bei Wiederholung hit_count hochzaehlen + last_seen aktualisieren.
          const learned = Array.isArray(result.learnedTopics) ? result.learnedTopics : [];
          if (learned.length) {
            const slugify = (s) => String(s).toLowerCase()
              .replace(/ä/g, 'ae').replace(/ö/g, 'oe').replace(/ü/g, 'ue').replace(/ß/g, 'ss')
              .replace(/[^a-z0-9]+/g, '-').replace(/(^-|-$)/g, '').slice(0, 60);
            for (const label of learned.slice(0, 5)) {
              const slug = slugify(label);
              if (!slug) continue;
              try {
                // Existiert das Topic schon? Dann hit_count++, sonst anlegen.
                const ex = await fetch(
                  `${SUPABASE_URL}/rest/v1/godmode_topics?slug=eq.${encodeURIComponent(slug)}&select=id,hit_count`,
                  { headers: svcHeaders }
                );
                const rows = ex.ok ? await ex.json().catch(() => []) : [];
                if (Array.isArray(rows) && rows.length) {
                  await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics?id=eq.${rows[0].id}`, {
                    method: 'PATCH',
                    headers: { ...svcHeaders, Prefer: 'return=minimal' },
                    body: JSON.stringify({
                      hit_count: (rows[0].hit_count || 1) + 1,
                      last_seen_at: new Date().toISOString(),
                    }),
                  }).catch(() => {});
                } else {
                  await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics`, {
                    method: 'POST',
                    headers: { ...svcHeaders, Prefer: 'return=minimal' },
                    body: JSON.stringify({ slug, label: String(label).slice(0, 120), origin: 'ai' }),
                  }).catch(() => {});
                }
              } catch (_) {}
            }
          }

          return jsonResponse({
            success: true, source,
            suggestions: result.suggestions,
            learnedTopics: learned,
          });
        }

        // ── GET /api/admin/godmode/topics ────────────────────────────────
        // Selbstgelernte + manuelle Bereiche (aktive zuerst, haeufigste oben).
        if (method === 'GET' && path === '/api/admin/godmode/topics') {
          try {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_topics?status=eq.active&select=*&order=hit_count.desc,last_seen_at.desc&limit=40`,
              { headers: svcHeaders }
            );
            const rows = r.ok ? await r.json().catch(() => []) : [];
            return jsonResponse({ success: true, topics: Array.isArray(rows) ? rows : [] });
          } catch (e) {
            return errorResponse(`Fehler: ${e.message}`);
          }
        }

        // ── POST /api/admin/godmode/topics ───────────────────────────────
        // Manuell einen Bereich anlegen oder archivieren.
        // Body: { label } -> anlegen | { slug, status:'archived'|'active' } -> aendern
        if (method === 'POST' && path === '/api/admin/godmode/topics') {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const newLabel = String(body.label || '').trim().slice(0, 120);
          const tgtSlug  = String(body.slug || '').trim();
          const intoSlug = String(body.into || '').trim();
          const action   = String(body.action || '').trim();
          const newStatus = body.status === 'archived' ? 'archived' : 'active';

          try {
            // B1: Bereich umbenennen.
            if (action === 'rename' && tgtSlug && newLabel) {
              await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics?slug=eq.${encodeURIComponent(tgtSlug)}`, {
                method: 'PATCH',
                headers: { ...svcHeaders, Prefer: 'return=minimal' },
                body: JSON.stringify({ label: newLabel }),
              });
              return jsonResponse({ success: true, slug: tgtSlug, label: newLabel });
            }
            // B1: Bereich in einen anderen zusammenfuehren (hit_count addieren,
            // Quelle archivieren).
            if (action === 'merge' && tgtSlug && intoSlug && tgtSlug !== intoSlug) {
              const rd = await fetch(
                `${SUPABASE_URL}/rest/v1/godmode_topics?slug=in.(${encodeURIComponent(tgtSlug)},${encodeURIComponent(intoSlug)})&select=slug,hit_count`,
                { headers: svcHeaders }
              );
              const rows = rd.ok ? await rd.json().catch(() => []) : [];
              const from = Array.isArray(rows) ? rows.find(r => r.slug === tgtSlug) : null;
              const into = Array.isArray(rows) ? rows.find(r => r.slug === intoSlug) : null;
              const sum = ((from && from.hit_count) || 0) + ((into && into.hit_count) || 0);
              await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics?slug=eq.${encodeURIComponent(intoSlug)}`, {
                method: 'PATCH',
                headers: { ...svcHeaders, Prefer: 'return=minimal' },
                body: JSON.stringify({ hit_count: sum, last_seen_at: new Date().toISOString() }),
              });
              await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics?slug=eq.${encodeURIComponent(tgtSlug)}`, {
                method: 'PATCH',
                headers: { ...svcHeaders, Prefer: 'return=minimal' },
                body: JSON.stringify({ status: 'archived' }),
              });
              return jsonResponse({ success: true, merged: tgtSlug, into: intoSlug, hit_count: sum });
            }
            if (tgtSlug) {
              await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics?slug=eq.${encodeURIComponent(tgtSlug)}`, {
                method: 'PATCH',
                headers: { ...svcHeaders, Prefer: 'return=minimal' },
                body: JSON.stringify({ status: newStatus }),
              });
              return jsonResponse({ success: true, slug: tgtSlug, status: newStatus });
            }
            if (!newLabel) return errorResponse('label oder slug erforderlich', 400, 'label_required');
            const slug = newLabel.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/(^-|-$)/g, '').slice(0, 60);
            await fetch(`${SUPABASE_URL}/rest/v1/godmode_topics`, {
              method: 'POST',
              headers: { ...svcHeaders, Prefer: 'resolution=merge-duplicates,return=minimal' },
              body: JSON.stringify({ slug, label: newLabel, origin: 'manual' }),
            });
            return jsonResponse({ success: true, slug, label: newLabel, status: 'active' });
          } catch (e) {
            return errorResponse(`Fehler: ${e.message}`);
          }
        }

        // ── POST /api/admin/godmode/plan ─────────────────────────────────
        // G1: kurze Umsetzungs-Plan-Vorschau fuer einen Vorschlag (vor dem Bauen).
        // Body: { title, description } -> { success, plan }
        if (method === 'POST' && path === '/api/admin/godmode/plan') {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const title = String(body.title || '').trim().slice(0, 200);
          const desc = String(body.description || '').trim().slice(0, 1500);
          if (!title) return errorResponse('title erforderlich', 400, 'title_required');

          const planSys =
            GODMODE_ARCHITECT_PERSONA +
            'Erstelle einen KURZEN, konkreten Umsetzungsplan fuer den Auftrag -- KEIN Code, ' +
            'nur der Plan, auf Deutsch.\n' +
            'Format (knappes Markdown):\n' +
            '**Dateien:** wahrscheinliche Pfade (lib/...).\n' +
            '**Schritte:** 3-6 nummerierte konkrete Schritte.\n' +
            '**Risiken:** 1-2 Punkte (Migration noetig? nativ -> neuer Release, sonst OTA-ok).\n' +
            '**Nutzer-Effekt:** 1 Satz -- was der Mensch am Ende konkret spuert/kann.\n' +
            '**Aufwand:** S / M / L.';
          const planUser = `Auftrag: ${title}\n\n${desc}`;
          let plan = '';

          if (env.GROQ_API_KEY) {
            try {
              const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
                method: 'POST',
                headers: { Authorization: `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  ...groqOptions(800),
                  messages: [{ role: 'system', content: planSys }, { role: 'user', content: planUser }],
                  temperature: 0.4,
                }),
              });
              if (r.ok) {
                const d = await r.json().catch(() => null);
                plan = String(d?.choices?.[0]?.message?.content || '').trim();
              }
            } catch (_) {}
          }
          if (!plan && env.OPENROUTER_API_KEY) {
            try {
              const r = await fetch('https://openrouter.ai/api/v1/chat/completions', {
                method: 'POST',
                headers: { Authorization: `Bearer ${env.OPENROUTER_API_KEY}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  model: 'meta-llama/llama-3.3-70b-instruct:free',
                  messages: [{ role: 'system', content: planSys }, { role: 'user', content: planUser }],
                  max_tokens: 800, temperature: 0.4,
                }),
              });
              if (r.ok) {
                const d = await r.json().catch(() => null);
                plan = String(d?.choices?.[0]?.message?.content || '').trim();
              }
            } catch (_) {}
          }
          if (!plan && env.AI) {
            try {
              const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                messages: [{ role: 'system', content: planSys }, { role: 'user', content: planUser }],
                max_tokens: 800,
              });
              plan = String(res?.response || '').trim();
            } catch (_) {}
          }

          // B1: passende pub.dev-Packages vorschlagen (kostenlos, kein Key).
          let packages = [];
          try {
            const q = encodeURIComponent(title.split(/\s+/).slice(0, 4).join(' '));
            const pr = await fetch(`https://pub.dev/api/search?q=${q}`, {
              headers: { 'User-Agent': 'weltenbibliothek-godmode' },
            });
            if (pr.ok) {
              const pd = await pr.json().catch(() => null);
              const names = (pd && Array.isArray(pd.packages))
                ? pd.packages.map(p => String(p.package || '').trim()).filter(Boolean).slice(0, 5)
                : [];
              packages = names.map(n => ({ name: n, url: `https://pub.dev/packages/${n}` }));
            }
          } catch (_) {}

          // B2: passende Referenz-Repos via GitHub Repo-Suche (kostenlos).
          let repos = [];
          try {
            const ghToken = env.GODMODE_GH_PAT || env.GITHUB_TOKEN;
            const q = encodeURIComponent(
              title.split(/\s+/).slice(0, 4).join(' ') + ' flutter');
            const rr = await fetch(
              `https://api.github.com/search/repositories?q=${q}&sort=stars&order=desc&per_page=3`,
              {
                headers: {
                  'User-Agent': 'weltenbibliothek-godmode',
                  Accept: 'application/vnd.github+json',
                  ...(ghToken ? { Authorization: `Bearer ${ghToken}` } : {}),
                },
              }
            );
            if (rr.ok) {
              const rd = await rr.json().catch(() => null);
              const items = (rd && Array.isArray(rd.items)) ? rd.items : [];
              repos = items.map(i => ({
                name: String(i.full_name || ''),
                url: String(i.html_url || ''),
                stars: i.stargazers_count || 0,
              })).filter(r => r.name);
            }
          } catch (_) {}

          let planOut = plan || 'Plan konnte gerade nicht erstellt werden -- spaeter erneut.';
          if (packages.length) {
            planOut += '\n\n**Evtl. passende Packages (pub.dev):** ' +
              packages.map(p => p.name).join(', ');
          }
          if (repos.length) {
            planOut += '\n\n**Referenz-Repos (GitHub):** ' +
              repos.map(r => `${r.name} (${r.stars}*)`).join(', ');
          }

          return jsonResponse({
            success: plan.length > 0,
            plan: planOut,
            packages,
            repos,
          });
        }

        // ── POST /api/admin/godmode/chat ─────────────────────────────────
        // Konversationale Schnittstelle: Root-Admin beschreibt Auftrag im Chat.
        // KI stellt Rueckfragen, formuliert Auftrag und fragt um Bestaetigung.
        // Body: { messages: [{role:'user'|'assistant', content:'...'}] }
        // Response: { success, message, readyToSubmit?: {category,type,title,description} }
        if (method === 'POST' && path === '/api/admin/godmode/chat') {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}

          const msgs = Array.isArray(body.messages) ? body.messages : [];
          const chatMessages = msgs.slice(-12).map(m => ({
            role: m.role === 'user' ? 'user' : 'assistant',
            content: String(m.content || '').trim().slice(0, 2000),
          })).filter(m => m.content);

          const chatSys =
            GODMODE_ARCHITECT_PERSONA +
            'Aufgabe: Dem Root-Admin helfen, einen Entwicklungsauftrag klar zu formulieren.\n' +
            'Verhalte dich wie ein erfahrener Produktberater -- kurze, klare Antworten auf Deutsch.\n' +
            'Stelle gezielte Rueckfragen wenn der Auftrag unklar ist -- frage auch nach dem ' +
            'Nutzer-Nutzen, wenn der Admin nur eine technische Idee nennt.\n' +
            'Wenn du genug Informationen hast (Ziel + Kontext + Bereich klar), formuliere den Auftrag ' +
            'strukturiert und frage: "Auftrag so absetzen?"\n\n' +
            'WICHTIG: Wenn du den Auftrag fertig formuliert hast, schreibe ZUERST exakt:\n' +
            'BEREIT:{"category":"feature|ui_ux|module|bugfix|performance|other",' +
            '"type":"neuerung|erweiterung|verbesserung|bug|performance|ux",' +
            '"title":"Kurztitel max 100 Zeichen",' +
            '"description":"Detaillierte Beschreibung was gemacht werden soll"}\n' +
            'Dann stelle auf einer neuen Zeile die Frage: "Auftrag so absetzen?"\n' +
            'Wenn der Admin "Nein" sagt: frage was angepasst werden soll.\n' +
            'Wenn der Admin "Ja" sagt: antworte kurz positiv (z.B. "Super! Auftrag wird abgesetzt.")';

          let reply = '';

          if (!chatMessages.length) {
            reply = 'Hallo! Was soll ich fuer die Weltenbibliothek bauen, verbessern oder fixen? Beschreib einfach deine Idee.';
          } else {
            if (env.GROQ_API_KEY) {
              try {
                const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
                  method: 'POST',
                  headers: { Authorization: `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
                  body: JSON.stringify({
                    ...groqOptions(700),
                    messages: [{ role: 'system', content: chatSys }, ...chatMessages],
                    temperature: 0.5,
                  }),
                });
                if (r.ok) {
                  const d = await r.json().catch(() => null);
                  reply = String(d?.choices?.[0]?.message?.content || '').trim();
                }
              } catch (_) {}
            }

            if (!reply && env.AI) {
              try {
                const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                  messages: [{ role: 'system', content: chatSys }, ...chatMessages],
                  max_tokens: 700,
                });
                reply = String(res?.response || '').trim();
              } catch (_) {}
            }

            if (!reply) {
              reply = 'Bitte beschreibe deinen Auftrag genauer -- was soll gebaut, gefixt oder verbessert werden?';
            }
          }

          // Parse BEREIT:{...} marker aus der KI-Antwort
          let readyToSubmit = null;
          const bereitMatch = reply.match(/BEREIT:(\{[^}]+\})/);
          if (bereitMatch) {
            try {
              const obj = JSON.parse(bereitMatch[1]);
              if (obj.title && obj.category) {
                readyToSubmit = {
                  category: VALID_CATEGORIES.has(String(obj.category)) ? obj.category : 'other',
                  type: VALID_TYPES.has(String(obj.type || '')) ? obj.type : 'verbesserung',
                  title: String(obj.title).slice(0, 160),
                  description: String(obj.description || '').slice(0, 4000),
                };
              }
            } catch (_) {}
            // Marker aus der angezeigten Nachricht entfernen
            reply = reply.replace(/BEREIT:\{[^}]+\}/, '').replace(/^\n+/, '').trim();
          }

          return jsonResponse({ success: true, message: reply, readyToSubmit });
        }

        // ── POST /api/admin/godmode/vision (Screenshot-zu-Auftrag) ──────
        // Multimodal: Bild (base64) -> fertiger Auftrag. Gemini Vision, Fallback
        // Workers-AI (llava).
        if (method === 'POST' && path === '/api/admin/godmode/vision') {
          let vbody = {};
          try { vbody = await request.clone().json(); } catch (_) {}
          const image = String(vbody.image || '');
          const mime = String(vbody.mime || 'image/png');
          const hint = String(vbody.hint || '').slice(0, 500);
          if (!image) return errorResponse('Kein Bild', 400, 'no_image');

          const vPrompt =
            GODMODE_ARCHITECT_PERSONA +
            'Du analysierst einen Screenshot der App. ' +
            'Der Root-Admin moechte etwas an dem aendern/verbessern/reparieren, was im Bild zu sehen ist. ' +
            (hint ? `Zusatz-Hinweis des Admins: "${hint}". ` : '') +
            'Erkenne das Problem oder den Wunsch praezise -- auch aus Sicht des Menschen, der ' +
            'diesen Screen gerade nutzt (was wirkt verwirrend/ueberladen/unklar?) -- und formuliere ' +
            'einen umsetzbaren God-Mode-Auftrag. ' +
            'category MUSS eine von: ui_ux, feature, module, bugfix, performance, other. ' +
            'type MUSS eine von: bug, neuerung, erweiterung, verbesserung, performance, ux. ' +
            'Antworte NUR als JSON ohne Markdown: ' +
            '{"category":"...","type":"...","title":"kurzer Titel",' +
            '"description":"konkret was zu tun ist, inkl. sichtbarer Hinweise aus dem Bild"}';

          const extractObj = (raw) => {
            if (!raw) return null;
            const s = String(raw);
            const a = s.indexOf('{');
            const b = s.lastIndexOf('}');
            if (a === -1 || b <= a) return null;
            try { return JSON.parse(s.slice(a, b + 1)); } catch (_) { return null; }
          };

          let parsed = null;
          if (env.GEMINI_API_KEY) {
            try {
              const gr = await fetch(
                `https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=${env.GEMINI_API_KEY}`,
                {
                  method: 'POST',
                  headers: { 'Content-Type': 'application/json' },
                  body: JSON.stringify({
                    contents: [{
                      parts: [
                        { text: vPrompt },
                        { inline_data: { mime_type: mime, data: image } },
                      ],
                    }],
                  }),
                });
              if (gr.ok) {
                const gd = await gr.json().catch(() => null);
                const txt = (gd?.candidates?.[0]?.content?.parts || [])
                  .map((p) => p.text || '').join('');
                parsed = extractObj(txt);
              }
            } catch (_) {}
          }
          if (!parsed && env.AI) {
            try {
              const vtxt = await runWorkersAiVision(env, image, mime, vPrompt, 512);
              parsed = extractObj(vtxt);
            } catch (_) {}
          }
          if (!parsed || !parsed.title) {
            return jsonResponse({
              success: false, order: null,
              message: 'Kein Auftrag aus dem Bild erkannt.',
            });
          }
          return jsonResponse({
            success: true,
            order: {
              category: VALID_CATEGORIES.has(String(parsed.category))
                ? parsed.category : 'other',
              type: VALID_TYPES.has(String(parsed.type || ''))
                ? parsed.type : 'ux',
              title: String(parsed.title).slice(0, 160),
              description: String(parsed.description || '').slice(0, 4000),
            },
          });
        }

        // ── GET /api/admin/godmode/requests ─────────────────────────────
        // Liste der letzten 50 Auftraege (Status, Issue/PR-Links).
        if (method === 'GET' && path === '/api/admin/godmode/requests') {
          try {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?select=*&order=created_at.desc&limit=50`,
              { headers: svcHeaders }
            );
            const rows = r.ok ? await r.json().catch(() => []) : [];
            return jsonResponse({ success: true, requests: Array.isArray(rows) ? rows : [] });
          } catch (e) {
            return errorResponse(`Fehler: ${e.message}`);
          }
        }

        // ── GET /api/admin/godmode/coverage (Batch D: App-Abdeckung) ────
        // Bereiche der App (aus Live-Dateibaum) + wie oft/zuletzt per God-Mode
        // verbessert. Zeigt Luecken (lange nicht angefasste Bereiche).
        if (method === 'GET' && path === '/api/admin/godmode/coverage') {
          const ghToken = env.GODMODE_GH_PAT || env.GITHUB_TOKEN;
          const repo = env.GODMODE_REPO || 'manuelbrandner85/weltenbibliothekapp';
          const areas = {
            materie: { label: 'Materie', screens: 0 },
            energie: { label: 'Energie', screens: 0 },
            vorhang: { label: 'Vorhang', screens: 0 },
            ursprung: { label: 'Ursprung', screens: 0 },
            shared: { label: 'Geteilt/Admin', screens: 0 },
          };
          // 1) Screens pro Welt aus dem Live-Dateibaum.
          if (ghToken) {
            try {
              const tr = await fetch(
                `https://api.github.com/repos/${repo}/git/trees/HEAD?recursive=1`,
                { headers: { Authorization: `Bearer ${ghToken}`, Accept: 'application/vnd.github+json', 'User-Agent': 'weltenbibliothek-godmode' } });
              if (tr.ok) {
                const td = await tr.json().catch(() => null);
                for (const n of (td?.tree || [])) {
                  const p = n && n.path;
                  if (typeof p !== 'string' || !p.startsWith('lib/screens/') || !p.endsWith('.dart')) continue;
                  const seg = p.split('/')[2] || '';
                  if (areas[seg]) areas[seg].screens++;
                  else areas.shared.screens++;
                }
              }
            } catch (_) {}
          }
          // 2) God-Mode-Auftraege pro Bereich (Anzahl + letzter Zeitpunkt).
          const reqCount = {};
          const reqLast = {};
          try {
            const sr = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?select=title,created_at&order=created_at.desc&limit=500`,
              { headers: svcHeaders });
            if (sr.ok) {
              const rows = await sr.json().catch(() => []);
              for (const r of (Array.isArray(rows) ? rows : [])) {
                const t = `${r.title || ''}`.toLowerCase();
                for (const key of Object.keys(areas)) {
                  if (t.includes(key) || (key === 'shared' && /admin|dashboard|profil|chat/.test(t))) {
                    reqCount[key] = (reqCount[key] || 0) + 1;
                    if (!reqLast[key]) reqLast[key] = r.created_at || null;
                  }
                }
              }
            }
          } catch (_) {}
          const out = Object.entries(areas).map(([key, v]) => ({
            key, label: v.label, screens: v.screens,
            requests: reqCount[key] || 0, last_touched: reqLast[key] || null,
          }));
          return jsonResponse({ success: true, areas: out });
        }

        // ── GET /api/admin/godmode/insights (Batch E: Crash-getrieben) ──
        // Haeufigste Client-Laufzeitfehler aus 'client_errors' aggregiert ->
        // Basis fuer datengetriebene Fix-Auftraege.
        if (method === 'GET' && path === '/api/admin/godmode/insights') {
          let rows = [];
          try {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/client_errors?select=error,library,context,received_at&order=received_at.desc&limit=500`,
              { headers: svcHeaders });
            if (r.ok) rows = await r.json().catch(() => []);
          } catch (_) {}
          const groups = {};
          for (const e of (Array.isArray(rows) ? rows : [])) {
            // Normalisieren: Zahlen/Hex raus, erste ~90 Zeichen als Schluessel.
            const norm = String(e.error || '')
              .replace(/0x[0-9a-fA-F]+/g, '0x')
              .replace(/\d+/g, '#')
              .trim()
              .slice(0, 90);
            if (!norm) continue;
            if (!groups[norm]) {
              groups[norm] = {
                error: String(e.error || '').slice(0, 200),
                library: String(e.library || '').slice(0, 120),
                context: String(e.context || '').slice(0, 200),
                count: 0,
                last: e.received_at || null,
              };
            }
            groups[norm].count++;
          }
          const top = Object.values(groups)
            .sort((a, b) => b.count - a.count)
            .slice(0, 8);
          return jsonResponse({ success: true, errors: top, total: rows.length });
        }

        // ── GET /api/admin/godmode/roadmap (Batch3) ─────────────────────
        // KI-priorisierte Roadmap aus den offenen Auftraegen (Epics + Reihenfolge).
        if (method === 'GET' && path === '/api/admin/godmode/roadmap') {
          let rows = [];
          try {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?select=title,category,wb_type,status&order=created_at.desc&limit=80`,
              { headers: svcHeaders });
            if (r.ok) rows = await r.json().catch(() => []);
          } catch (_) {}
          const done = new Set(['merged', 'done', 'completed', 'failed', 'error', 'rejected']);
          const open = (Array.isArray(rows) ? rows : [])
            .filter((x) => !done.has(String(x.status || '').toLowerCase()));
          if (!open.length) {
            return jsonResponse({ success: true, roadmap: '', count: 0 });
          }
          const list = open
            .map((x, i) => `${i + 1}. [${x.wb_type || '?'}/${x.category || '?'}] ${String(x.title || '').slice(0, 120)}`)
            .join('\n');
          const rp =
            GODMODE_ARCHITECT_PERSONA +
            'Offene God-Mode-Auftraege:\n\n' +
            list + '\n\n' +
            'Erstelle eine priorisierte Roadmap als Markdown: gruppiere verwandte Auftraege ' +
            'zu Epics (## Ueberschrift), ordne Quick-Wins (hoher Nutzen fuer den Menschen, ' +
            'niedriger Aufwand) zuerst, nenne je Eintrag kurz Nutzen + geschaetzten Aufwand (S/M/L). ' +
            'Schliesse mit "## Naechste Schritte" (3-5 empfohlene Auftraege in Reihenfolge). ' +
            'Deutsch, kompakt.';
          const oaiRoad = async (url, key, model) => {
            if (!key) return null;
            try {
              const rr = await fetch(url, {
                method: 'POST',
                headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  model, messages: [{ role: 'user', content: rp }],
                  max_tokens: 1000, temperature: 0.3,
                  ...(model === GROQ_MODEL && groqOptions(1000)),
                }),
              });
              if (!rr.ok) return null;
              const d = await rr.json().catch(() => null);
              return d?.choices?.[0]?.message?.content || null;
            } catch (_) { return null; }
          };
          let text = await oaiRoad('https://api.groq.com/openai/v1/chat/completions', env.GROQ_API_KEY, GROQ_MODEL);
          if (!text) text = await oaiRoad('https://api.cerebras.ai/v1/chat/completions', env.CEREBRAS_API_KEY, 'llama-3.3-70b');
          if (!text) text = await oaiRoad('https://openrouter.ai/api/v1/chat/completions', env.OPENROUTER_API_KEY, 'meta-llama/llama-3.3-70b-instruct:free');
          if (!text && env.AI) {
            try {
              const ar = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                messages: [{ role: 'user', content: rp }], max_tokens: 1000,
              });
              text = ar?.response || null;
            } catch (_) {}
          }
          return jsonResponse({
            success: true,
            roadmap: text ? String(text).trim().slice(0, 6000) : '',
            count: open.length,
          });
        }

        // ── GET /api/admin/godmode/repo ──────────────────────────────────
        // A1: Live-Repo-Insights (offene PRs, fehlgeschlagene CI, offene
        // Issues, letzte Commits) fuer den Repo-Tab.
        if (method === 'GET' && path === '/api/admin/godmode/repo') {
          const ghToken = env.GODMODE_GH_PAT || env.GITHUB_TOKEN;
          const repo = env.GODMODE_REPO || 'manuelbrandner85/weltenbibliothekapp';
          if (!ghToken) {
            return jsonResponse({
              success: false, pulls: [], runs: [], issues: [], commits: [],
              message: 'Kein GitHub-PAT im Worker.',
            });
          }
          const gh = {
            Authorization: `Bearer ${ghToken}`,
            'User-Agent': 'weltenbibliothek-godmode',
            Accept: 'application/vnd.github+json',
          };
          const safe = async (url, map) => {
            try {
              const r = await fetch(url, { headers: gh });
              if (!r.ok) return [];
              const d = await r.json().catch(() => null);
              return map(d) || [];
            } catch (_) { return []; }
          };
          const pulls = await safe(
            `https://api.github.com/repos/${repo}/pulls?state=open&per_page=20`,
            (d) => Array.isArray(d) ? d.map(p => ({
              number: p.number, title: String(p.title || ''), url: p.html_url,
              draft: p.draft === true,
            })) : []);
          const runs = await safe(
            `https://api.github.com/repos/${repo}/actions/runs?status=failure&per_page=10`,
            (d) => (d && Array.isArray(d.workflow_runs)) ? d.workflow_runs.map(r => ({
              name: String(r.name || ''), url: r.html_url, sha: String(r.head_sha || '').slice(0, 7),
            })) : []);
          const issues = await safe(
            `https://api.github.com/repos/${repo}/issues?state=open&per_page=30&sort=created&direction=desc`,
            (d) => Array.isArray(d) ? d.filter(i => i && !i.pull_request).map(i => ({
              number: i.number, title: String(i.title || ''), url: i.html_url,
            })) : []);
          const commits = await safe(
            `https://api.github.com/repos/${repo}/commits?per_page=15`,
            (d) => Array.isArray(d) ? d.map(c => ({
              message: String(c?.commit?.message || '').split('\n')[0], url: c.html_url,
            })).filter(c => !/^Merge /.test(c.message)) : []);
          // C5: konfigurierte KI-Provider + Auftrag-Statistik (Health).
          const providers = {
            groq: !!env.GROQ_API_KEY,
            cerebras: !!env.CEREBRAS_API_KEY,
            openrouter: !!env.OPENROUTER_API_KEY,
            mistral: false, // bewusst deaktiviert
            gemini: !!env.GEMINI_API_KEY,
            'workers-ai': !!env.AI,
          };
          let stats = { total: 0, open: 0, done: 0, failed: 0 };
          try {
            const sr = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?select=status&limit=500`,
              { headers: svcHeaders }
            );
            if (sr.ok) {
              const rows = await sr.json().catch(() => []);
              if (Array.isArray(rows)) {
                stats.total = rows.length;
                for (const r of rows) {
                  const st = String(r.status || '').toLowerCase();
                  if (['merged', 'done', 'completed'].includes(st)) stats.done++;
                  else if (['failed', 'error', 'rejected'].includes(st)) stats.failed++;
                  else stats.open++;
                }
              }
            }
          } catch (_) {}
          // D: Pipeline-Cockpit -- letztes Release + aktuelle App-Version + Modell.
          let release = null;
          try {
            const rr = await fetch(
              `https://api.github.com/repos/${repo}/releases/latest`, { headers: gh });
            if (rr.ok) {
              const d = await rr.json().catch(() => null);
              if (d && d.tag_name) {
                release = {
                  tag: String(d.tag_name),
                  name: String(d.name || ''),
                  url: d.html_url || '',
                  published_at: d.published_at || '',
                };
              }
            }
          } catch (_) {}
          let appVersion = null;
          try {
            const ac = await fetch(
              `${SUPABASE_URL}/rest/v1/app_config?platform=eq.android&select=latest_version,min_version`,
              { headers: svcHeaders });
            if (ac.ok) {
              const rows = await ac.json().catch(() => []);
              if (Array.isArray(rows) && rows[0]) appVersion = rows[0];
            }
          } catch (_) {}
          return jsonResponse({
            success: true, repo, pulls, runs, issues, commits, providers, stats,
            release, app_version: appVersion,
            // `model` bleibt aus Kompatibilitaetsgruenden ein String (Flutter-Client
            // parsed ihn als `String`). `model_note` ergaenzt zusaetzlich die Wahrheit:
            // der BUILD (Issue -> PR -> Merge) laeuft ausschliesslich auf Claude, die
            // Worker-seitigen Reasoning-Endpoints (Suggest/Plan/Chat/Vision/Roadmap/
            // Decompose) laufen ueber die Multi-Provider-Kette oben (`providers`) --
            // vorher stand hier faelschlich derselbe Claude-String fuer beides.
            model: 'claude-opus-4-8',
            model_note: 'Build (Issue->PR->Merge): claude-opus-4-8. ' +
              'Reasoning (Suggest/Plan/Chat/Vision/Roadmap/Decompose): Multi-Provider, siehe providers.',
          });
        }

        // ── POST /api/admin/godmode/decompose (Batch A: Epic-Zerlegung) ──
        // Grossen Auftrag in geordnete Teilaufgaben zerlegen (Preview, legt
        // noch keine Issues an). Body: { title, description }.
        if (method === 'POST' && path === '/api/admin/godmode/decompose') {
          let db = {};
          try { db = await request.clone().json(); } catch (_) {}
          const dTitle = String(db.title || '').trim().slice(0, 200);
          const dDesc = String(db.description || '').trim().slice(0, 4000);
          if (dTitle.length < 3) return errorResponse('Titel noetig', 400);
          const dp =
            GODMODE_ARCHITECT_PERSONA +
            'Zerlege diesen groesseren Auftrag in 2-6 kleine, unabhaengig baubare ' +
            'Teilaufgaben in sinnvoller Reihenfolge (jede ein eigener God-Mode-Auftrag, ' +
            'je ~1 PR). Jede Teilaufgabe braucht einen praezisen Titel + konkrete ' +
            'Beschreibung, die auch benennt, was der Mensch danach anders erlebt.\n\n' +
            `Auftrag: ${dTitle}\n${dDesc}\n\n` +
            'Antworte NUR als JSON ohne Markdown: ' +
            '{"subtasks":[{"title":"...","description":"..."}]}';
          const extractObj = (raw) => {
            if (!raw) return null;
            const s = String(raw);
            const a = s.indexOf('{');
            const b = s.lastIndexOf('}');
            if (a === -1 || b <= a) return null;
            try { return JSON.parse(s.slice(a, b + 1)); } catch (_) { return null; }
          };
          const oaiDec = async (url, key, model) => {
            if (!key) return null;
            try {
              const r = await fetch(url, {
                method: 'POST',
                headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  model, messages: [{ role: 'user', content: dp }],
                  max_tokens: 1200, temperature: 0.3,
                  ...(model === GROQ_MODEL && groqOptions(1200)),
                }),
              });
              if (!r.ok) return null;
              const d = await r.json().catch(() => null);
              return d?.choices?.[0]?.message?.content || null;
            } catch (_) { return null; }
          };
          let raw = await oaiDec('https://api.groq.com/openai/v1/chat/completions', env.GROQ_API_KEY, GROQ_MODEL);
          if (!raw) raw = await oaiDec('https://api.cerebras.ai/v1/chat/completions', env.CEREBRAS_API_KEY, 'llama-3.3-70b');
          if (!raw) raw = await oaiDec('https://openrouter.ai/api/v1/chat/completions', env.OPENROUTER_API_KEY, 'meta-llama/llama-3.3-70b-instruct:free');
          if (!raw && env.AI) {
            try {
              const ar = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                messages: [{ role: 'user', content: dp }], max_tokens: 1200,
              });
              raw = ar?.response || null;
            } catch (_) {}
          }
          const parsed = extractObj(raw);
          const subs = Array.isArray(parsed?.subtasks)
            ? parsed.subtasks
                .filter((s) => s && String(s.title || '').trim().length > 2)
                .slice(0, 6)
                .map((s) => ({
                  title: String(s.title).trim().slice(0, 160),
                  description: String(s.description || '').trim().slice(0, 2000),
                }))
            : [];
          return jsonResponse({ success: subs.length > 0, subtasks: subs });
        }

        // ── POST /api/admin/godmode/request ─────────────────────────────
        // Auftrag absetzen. Legt GitHub-Issue (Label "godmode") an.
        // Body: { category, type?, title, description, source? }
        if (method === 'POST' && path === '/api/admin/godmode/request') {
          let body = {};
          try { body = await request.clone().json(); } catch (_) {}
          const category = VALID_CATEGORIES.has(String(body.category || '').trim())
            ? String(body.category).trim() : 'other';
          const wbType = VALID_TYPES.has(String(body.type || '').trim())
            ? String(body.type).trim() : '';
          const title       = String(body.title || '').trim().slice(0, 160);
          const description = String(body.description || '').trim().slice(0, 4000);
          const source      = body.source === 'ai_suggestion'
            ? 'ai_suggestion'
            : (body.source === 'chat' ? 'chat' : 'manual');

          const TYPE_LABELS = {
            bug: 'Fehler/Bug', neuerung: 'Neuerung', erweiterung: 'Erweiterung',
            verbesserung: 'Verbesserung', performance: 'Performance', ux: 'UX/Design',
          };

          if (!title) return errorResponse('Titel erforderlich', 400, 'title_required');
          if (!ghPat) return errorResponse(
            'Kein GitHub-PAT im Worker. ' +
            'GH_PAT (oder GODMODE_GH_PAT) als GitHub-Secret hinterlegen ' +
            'und Worker neu deployen.',
            500, 'godmode_pat_missing'
          );

          const srcLabel = source === 'ai_suggestion'
            ? 'KI-Vorschlag'
            : (source === 'chat' ? 'Chat-Dialog' : 'Manuell');

          // KI expandiert die Beschreibung zu praezisen Implementierungsdetails
          // damit Claude Code den Auftrag ohne Rueckfragen umsetzen kann.
          // Robuste Multi-Provider-Kette (Groq -> Cerebras -> OpenRouter ->
          // Workers-AI) + garantierter Fallback: der Auftrag MUSS immer praezise
          // formuliert sein, sonst bricht der Builder mit "Auftrag praezisieren" ab.
          let implDetails = null;
          // Balanced-brace Extraktion (robuster als Regex bei verschachteltem JSON).
          const extractJsonObject = (raw) => {
            if (!raw) return null;
            const s = String(raw);
            const a = s.indexOf('{');
            const b = s.lastIndexOf('}');
            if (a === -1 || b <= a) return null;
            try { return JSON.parse(s.slice(a, b + 1)); } catch (_) { return null; }
          };
          // Volles Codebase-Verstaendnis: Live-Dateibaum (lib/) vom Repo holen,
          // damit die KI die betroffenen Dateien praezise + real benennt.
          let appStructure = '';
          try {
            const tr = await fetch(
              `https://api.github.com/repos/${ghRepo}/git/trees/HEAD?recursive=1`,
              {
                headers: {
                  Authorization: `Bearer ${ghPat}`,
                  Accept: 'application/vnd.github+json',
                  'User-Agent': 'weltenbibliothek-godmode/1.0',
                },
              });
            if (tr.ok) {
              const td = await tr.json().catch(() => null);
              const paths = (td?.tree || [])
                .map((n) => n && n.path)
                .filter((p) => typeof p === 'string' && p.startsWith('lib/') && p.endsWith('.dart'));
              const screens = paths.filter((p) => p.startsWith('lib/screens/')).slice(0, 140);
              const services = paths.filter((p) => p.startsWith('lib/services/')).slice(0, 90);
              if (screens.length || services.length) {
                appStructure = 'Screens:\n' + screens.join('\n') +
                  '\nServices:\n' + services.join('\n');
              }
            }
          } catch (_) {}

          try {
            const implPrompt =
              GODMODE_ARCHITECT_PERSONA +
              'Analysiere diesen God-Mode-Auftrag und generiere praezise ' +
              'Implementierungsdetails damit Claude Code autonom umsetzen kann.\n\n' +
              `Titel: ${title}\nTyp: ${TYPE_LABELS[wbType] || 'Verbesserung'}\n` +
              `Bereich: ${CAT_LABELS[category]}\nBeschreibung:\n${(description || title).slice(0, 800)}\n\n` +
              (appStructure
                ? ('Echte Projektdateien (live, waehle affected_files NUR hieraus):\n' +
                    appStructure + '\n\n')
                : ('Vorhandene Screens (lib/screens/): energie/chakra_hub_screen.dart, ' +
                    'vorhang/vorhang_modul_screen.dart, materie/recherche_screen.dart, ' +
                    'ursprung/ (mehrere), shared/world_admin_dashboard.dart.\n' +
                    'Vorhandene Services (lib/services/): mentor_service.dart, ' +
                    'gamification_service.dart, godmode_service.dart, admin_api_client.dart.\n\n')) +
              'Sei konkret und umsetzbar. Wenn der Auftrag vage ist, triff sinnvolle, zum ' +
              'bestehenden Code passende Annahmen statt Platzhalter. Mindestens 3 testbare ' +
              'Abnahmekriterien -- davon MINDESTENS eines aus Sicht des Menschen, der die App ' +
              'nutzt (was sieht/kann er danach konkret, nicht nur "Code kompiliert").\n' +
              'Antworte NUR als JSON ohne Markdown, keine Erklaerungen:\n' +
              '{"affected_files":["lib/pfad/datei.dart","lib/pfad/datei2.dart"],' +
              '"acceptance_criteria":["[ ] Konkretes Kriterium 1 (testbar)",' +
              '"[ ] Konkretes Kriterium 2","[ ] Konkretes Kriterium 3"],' +
              '"implementation_notes":"2-3 Saetze wichtige Hinweise zur Umsetzung",' +
              '"out_of_scope":"Was explizit NICHT geaendert werden soll"}';

            // OpenAI-kompatibler Aufruf (Mistral bewusst NICHT in der Kette).
            const oaiEnrich = async (url, key, model) => {
              if (!key) return null;
              try {
                const r = await fetch(url, {
                  method: 'POST',
                  headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
                  body: JSON.stringify({
                    model,
                    messages: [{ role: 'user', content: implPrompt }],
                    max_tokens: 800, temperature: 0.2,
                    ...(model === GROQ_MODEL && groqOptions(800)),
                  }),
                });
                if (!r.ok) return null;
                const d = await r.json().catch(() => null);
                return d?.choices?.[0]?.message?.content || null;
              } catch (_) { return null; }
            };

            const attempts = [
              () => oaiEnrich('https://api.groq.com/openai/v1/chat/completions', env.GROQ_API_KEY, GROQ_MODEL),
              () => oaiEnrich('https://api.cerebras.ai/v1/chat/completions', env.CEREBRAS_API_KEY, 'llama-3.3-70b'),
              () => oaiEnrich('https://openrouter.ai/api/v1/chat/completions', env.OPENROUTER_API_KEY, 'meta-llama/llama-3.3-70b-instruct:free'),
              async () => {
                if (!env.AI) return null;
                try {
                  const ar = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                    messages: [{ role: 'user', content: implPrompt }],
                    max_tokens: 800,
                  });
                  return ar?.response || null;
                } catch (_) { return null; }
              },
            ];

            for (const attempt of attempts) {
              const parsed = extractJsonObject(await attempt());
              if (parsed &&
                  (Array.isArray(parsed.affected_files) ||
                   Array.isArray(parsed.acceptance_criteria))) {
                implDetails = parsed;
                break;
              }
            }
          } catch (_) {}

          // Garantierter Fallback: auch wenn ALLE LLMs ausfallen, bekommt der
          // Builder eine praezise, testbare Struktur statt nur den Rohtext --
          // damit nie "Auftrag praezisieren" zurueckkommt.
          if (!implDetails || (!Array.isArray(implDetails.acceptance_criteria) &&
                               !Array.isArray(implDetails.affected_files))) {
            implDetails = {
              acceptance_criteria: [
                '[ ] Auftrag wie im Abschnitt "Auftrag" beschrieben vollstaendig umgesetzt',
                '[ ] Neue/geaenderte UI in der App registriert und erreichbar (Route/Tab/Button)',
                '[ ] flutter analyze = 0 Errors, dart format . angewendet',
                '[ ] Aenderung manuell nachvollziehbar (Fundort im PR-Body genannt)',
              ],
              implementation_notes:
                'Fehlende Details mit sinnvollen, zum bestehenden Code passenden Annahmen ' +
                'fuellen, diese im PR-Body dokumentieren und TROTZDEM vollstaendig umsetzen. ' +
                'Keine Rueckfragen, kein Abbruch wegen Unklarheit.',
            };
          }

          // Kontext-Anreicherung (RAG-light): relevante Datei-Ausschnitte aus dem
          // Repo anhaengen, damit Claude zielgenau baut (weniger Fehlversuche).
          let codeContext = '';
          try {
            const files = Array.isArray(implDetails?.affected_files)
              ? implDetails.affected_files.slice(0, 3)
              : [];
            for (const f of files) {
              if (typeof f !== 'string' || !f.startsWith('lib/')) continue;
              const cr = await fetch(
                `https://api.github.com/repos/${ghRepo}/contents/${f.split('/').map(encodeURIComponent).join('/')}`,
                {
                  headers: {
                    Authorization: `Bearer ${ghPat}`,
                    Accept: 'application/vnd.github.raw',
                    'User-Agent': 'weltenbibliothek-godmode/1.0',
                  },
                });
              if (!cr.ok) continue;
              let txt = await cr.text().catch(() => '');
              if (!txt) continue;
              // Auf die ersten ~120 Zeilen / 4000 Zeichen kuerzen (Issue-Limit schonen).
              txt = txt.split('\n').slice(0, 120).join('\n').slice(0, 4000);
              codeContext += `\n### ${f}\n\`\`\`dart\n${txt}\n\`\`\`\n`;
            }
          } catch (_) {}

          // Lernender Feedback-Loop: aus der Historie lernen. Zieht zuletzt
          // erfolgreich gemergte (Vorbilder) + gescheiterte Auftraege (Fehler
          // vermeiden) und gibt sie dem Builder als Kontext mit.
          let historyContext = '';
          try {
            const hr = await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?select=title,status,error&order=created_at.desc&limit=60`,
              { headers: svcHeaders });
            if (hr.ok) {
              const rows = await hr.json().catch(() => []);
              if (Array.isArray(rows)) {
                const merged = rows
                  .filter((r) => String(r.status || '').toLowerCase() === 'merged')
                  .slice(0, 8).map((r) => `- ${String(r.title || '').slice(0, 90)}`);
                const failed = rows
                  .filter((r) => ['failed', 'rejected'].includes(String(r.status || '').toLowerCase()))
                  .slice(0, 5)
                  .map((r) => `- ${String(r.title || '').slice(0, 80)}${r.error ? ` (Fehler: ${String(r.error).slice(0, 40)})` : ''}`);
                if (merged.length || failed.length) {
                  historyContext = '## Aus der Projekt-Historie (zum Lernen)\n';
                  if (merged.length) {
                    historyContext += 'Zuletzt erfolgreich gebaut -- halte denselben Stil/Qualitaet:\n' +
                      merged.join('\n') + '\n';
                  }
                  if (failed.length) {
                    historyContext += 'Zuletzt gescheitert -- vermeide diese Fehler bewusst:\n' +
                      failed.join('\n') + '\n';
                  }
                }
              }
            }
          } catch (_) {}

          const bodyParts = [
            `**God-Mode-Auftrag von @${caller.username || 'root-admin'}**`,
            '',
            wbType ? `**Typ:** ${TYPE_LABELS[wbType]}` : null,
            `**Bereich:** ${CAT_LABELS[category]}`,
            `**Quelle:** ${srcLabel}`,
            '',
            '## Auftrag',
            description || title,
            '',
          ];
          if (Array.isArray(implDetails?.affected_files) && implDetails.affected_files.length) {
            bodyParts.push('## Betroffene Dateien');
            for (const f of implDetails.affected_files) bodyParts.push(`- \`${f}\``);
            bodyParts.push('');
          }
          if (Array.isArray(implDetails?.acceptance_criteria) && implDetails.acceptance_criteria.length) {
            bodyParts.push('## Abnahmekriterien');
            for (const c of implDetails.acceptance_criteria) bodyParts.push(String(c));
            bodyParts.push('');
          }
          if (implDetails?.implementation_notes) {
            bodyParts.push('## Implementierungshinweise');
            bodyParts.push(String(implDetails.implementation_notes));
            bodyParts.push('');
          }
          if (implDetails?.out_of_scope) {
            bodyParts.push('## Nicht aendern (Out of Scope)');
            bodyParts.push(String(implDetails.out_of_scope));
            bodyParts.push('');
          }
          if (codeContext) {
            bodyParts.push(
              '## Code-Kontext (Auszug, Stand bei Auftragserstellung)',
              'Nutze diese vorhandenen Dateien als Ausgangspunkt -- passe dich dem ' +
                'bestehenden Stil an, erfinde keine Strukturen neu:',
              codeContext,
              '',
            );
          }
          if (historyContext) {
            bodyParts.push(historyContext, '');
          }
          bodyParts.push(
            '## Umsetzungs-Direktive (verbindlich)',
            '- Diesen Auftrag IMMER umsetzen und einen PR gegen main oeffnen.',
            '- Fehlende Details mit sinnvollen, zum bestehenden Code passenden Annahmen ' +
              'fuellen und im PR-Body unter "Annahmen" dokumentieren -- NIEMALS wegen ' +
              'Unklarheit abbrechen oder nur kommentieren.',
            '- Nur als allerletzte Option (technisch unmoeglich, z.B. fehlende externe ' +
              'Credentials) ohne PR das Issue kommentieren.',
            '',
            '## Build-Hinweise',
            '- CLAUDE.md Kernregeln: ASCII-Commits, keine Named Dart-3 Records, deutsche UI-Texte.',
            '- Skills in .claude/skills/ nutzen (flutter-*, supabase, cloudflare, shorebird-ota).',
            '- flutter analyze = 0 Errors, dart format . vor Commit.',
            '- Neue Features in der App registrieren/verlinken -- nicht nur den Code schreiben.',
            '- PR-Body: "Closes #<issue>", was geaendert, Fundort, Patch-kompatibel.',
          );
          const issueBody = bodyParts.filter(Boolean).join('\n');

          let issueNumber = null;
          let issueUrl    = null;
          try {
            const ghRes = await fetch(`https://api.github.com/repos/${ghRepo}/issues`, {
              method: 'POST',
              headers: {
                Authorization: `Bearer ${ghPat}`,
                Accept: 'application/vnd.github+json',
                'Content-Type': 'application/json',
                'User-Agent': 'weltenbibliothek-godmode/1.0',
                'X-GitHub-Api-Version': '2022-11-28',
              },
              body: JSON.stringify({
                title: `[God Mode] ${title}`,
                body: issueBody,
                labels: ['godmode'],
              }),
            });
            if (!ghRes.ok) {
              const txt = await ghRes.text().catch(() => '');
              return errorResponse(
                `GitHub-Issue fehlgeschlagen (HTTP ${ghRes.status}): ${txt.slice(0, 200)}`,
                502, 'github_issue_failed'
              );
            }
            const issue = await ghRes.json();
            issueNumber = issue.number;
            issueUrl    = issue.html_url;
          } catch (e) {
            return errorResponse(`GitHub-Fehler: ${e.message}`, 502, 'github_error');
          }

          // C4: Auto-Triage -- Labels (Kategorie/Typ/Prioritaet) best-effort
          // nachreichen. Schlaegt das fehl, bleibt das Issue trotzdem bestehen.
          try {
            const triage = [];
            if (category && category !== 'other') triage.push(`cat:${category}`);
            if (wbType) triage.push(`type:${wbType}`);
            triage.push(wbType === 'bug'
              ? 'priority:high'
              : (wbType === 'performance' ? 'priority:medium' : 'priority:normal'));
            await fetch(
              `https://api.github.com/repos/${ghRepo}/issues/${issueNumber}/labels`,
              {
                method: 'POST',
                headers: {
                  Authorization: `Bearer ${ghPat}`,
                  Accept: 'application/vnd.github+json',
                  'Content-Type': 'application/json',
                  'User-Agent': 'weltenbibliothek-godmode/1.0',
                  'X-GitHub-Api-Version': '2022-11-28',
                },
                body: JSON.stringify({ labels: triage }),
              }
            );
          } catch (_) {}

          // In godmode_requests persistieren (best-effort).
          let row = null;
          try {
            const ins = await fetch(`${SUPABASE_URL}/rest/v1/godmode_requests`, {
              method: 'POST',
              headers: { ...svcHeaders, Prefer: 'return=representation' },
              body: JSON.stringify({
                requested_by: caller.username || 'root-admin',
                category, title, description, source,
                wb_type: wbType || null,
                status: 'issue_created',
                issue_number: issueNumber,
                issue_url: issueUrl,
              }),
            });
            if (ins.ok) {
              const arr = await ins.json().catch(() => []);
              row = Array.isArray(arr) ? arr[0] : arr;
            }
          } catch (_) {}

          return jsonResponse({
            success: true,
            issue_number: issueNumber,
            issue_url: issueUrl,
            status: 'issue_created',
            request: row,
            message: `Auftrag #${issueNumber} angelegt -- Claude baut autonom, Auto-Merge nach gruenem CI.`,
          });
        }

        // ── DELETE /api/admin/godmode/request/:id ────────────────────────
        // Auftrag aus der Datenbank loeschen (z.B. fehlgeschlagene bereinigen).
        if (method === 'DELETE' && path.startsWith('/api/admin/godmode/request/') &&
            !path.endsWith('/retry')) {
          const id = path.split('/').pop();
          if (!id || id.length < 4) return errorResponse('Ungueltige ID', 400, 'invalid_id');
          try {
            await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?id=eq.${encodeURIComponent(id)}`,
              { method: 'DELETE', headers: { ...svcHeaders, Prefer: 'return=minimal' } }
            );
            return jsonResponse({ success: true, id });
          } catch (e) {
            return errorResponse(`Fehler: ${e.message}`);
          }
        }

        // ── POST /api/admin/godmode/request/:id/retry ────────────────────
        // Fehlgeschlagenen Auftrag erneut als GitHub-Issue absetzen.
        if (method === 'POST' && path.startsWith('/api/admin/godmode/request/') &&
            path.endsWith('/retry')) {
          const parts = path.split('/');
          const id = parts[parts.length - 2];
          if (!id || id.length < 4) return errorResponse('Ungueltige ID', 400, 'invalid_id');
          if (!ghPat) return errorResponse('Kein GitHub-PAT', 500, 'godmode_pat_missing');

          const origR = await fetch(
            `${SUPABASE_URL}/rest/v1/godmode_requests?id=eq.${encodeURIComponent(id)}&select=*`,
            { headers: svcHeaders }
          );
          const rows = origR.ok ? await origR.json().catch(() => []) : [];
          if (!Array.isArray(rows) || !rows.length) {
            return errorResponse('Auftrag nicht gefunden', 404, 'not_found');
          }
          const orig = rows[0];
          const origType = String(orig.wb_type || '');
          const TYPE_LABELS_RETRY = {
            bug: 'Fehler/Bug', neuerung: 'Neuerung', erweiterung: 'Erweiterung',
            verbesserung: 'Verbesserung', performance: 'Performance', ux: 'UX/Design',
          };
          const origSrcLabel = orig.source === 'ai_suggestion' ? 'KI-Vorschlag'
            : (orig.source === 'chat' ? 'Chat-Dialog' : 'Manuell');

          const retryBody = [
            `**God-Mode-Wiederholung von @${caller.username || 'root-admin'}**`,
            orig.issue_number ? `*(urspruenglich Issue #${orig.issue_number})*` : null,
            '',
            origType ? `**Typ:** ${TYPE_LABELS_RETRY[origType] || origType}` : null,
            `**Bereich:** ${CAT_LABELS[orig.category] || orig.category}`,
            `**Quelle:** ${origSrcLabel}`,
            '',
            '## Auftrag',
            orig.description || orig.title,
            '',
            '## Build-Hinweise',
            '- CLAUDE.md Kernregeln: ASCII-Commits, keine Named Dart-3 Records, deutsche UI-Texte.',
            '- Skills in .claude/skills/ nutzen (flutter-*, supabase, cloudflare, shorebird-ota).',
            '- flutter analyze = 0 Errors, dart format . vor Commit.',
            '- Neue Features registrieren/verlinken -- nicht nur den Code schreiben.',
            '- PR-Body: "Closes #<issue>", was geaendert, Fundort, Patch-kompatibel.',
          ].filter(Boolean).join('\n');

          let newIssueNumber = null, newIssueUrl = null;
          try {
            const ghRes = await fetch(`https://api.github.com/repos/${ghRepo}/issues`, {
              method: 'POST',
              headers: {
                Authorization: `Bearer ${ghPat}`,
                Accept: 'application/vnd.github+json',
                'Content-Type': 'application/json',
                'User-Agent': 'weltenbibliothek-godmode/1.0',
                'X-GitHub-Api-Version': '2022-11-28',
              },
              body: JSON.stringify({
                title: `[God Mode] ${orig.title}`,
                body: retryBody,
                labels: ['godmode'],
              }),
            });
            if (!ghRes.ok) {
              const txt = await ghRes.text().catch(() => '');
              return errorResponse(
                `GitHub-Issue fehlgeschlagen (HTTP ${ghRes.status}): ${txt.slice(0, 200)}`,
                502, 'github_issue_failed'
              );
            }
            const issue = await ghRes.json();
            newIssueNumber = issue.number;
            newIssueUrl = issue.html_url;
          } catch (e) {
            return errorResponse(`GitHub-Fehler: ${e.message}`, 502, 'github_error');
          }

          try {
            await fetch(
              `${SUPABASE_URL}/rest/v1/godmode_requests?id=eq.${encodeURIComponent(id)}`,
              {
                method: 'PATCH',
                headers: { ...svcHeaders, Prefer: 'return=minimal' },
                body: JSON.stringify({
                  status: 'issue_created',
                  issue_number: newIssueNumber,
                  issue_url: newIssueUrl,
                  error: null,
                  pr_number: null,
                  pr_url: null,
                }),
              }
            );
          } catch (_) {}

          return jsonResponse({
            success: true,
            issue_number: newIssueNumber,
            issue_url: newIssueUrl,
            message: `Auftrag erneut angelegt -- Issue #${newIssueNumber}.`,
          });
        }

        return errorResponse('Unbekannter God-Mode-Endpoint', 404, 'not_found');
      }
    return NO_MATCH;
}
