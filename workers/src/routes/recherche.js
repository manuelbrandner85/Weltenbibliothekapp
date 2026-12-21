import { aiJson, aiText } from '../lib/ai.js';
import { TON } from '../lib/ton.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleRechercheRoutes(request, env, ctx, url, path, method) {

    // ── Recherche (KI-Suche) ──────────────────────────────────
    if ((path === '/recherche' || path === '/api/recherche') && (method === 'POST' || method === 'GET')) {
      try {
        let query, realm;
        if (method === 'POST') {
          const body = await request.json();
          query = body.query || body.q || '';
          realm = body.realm || 'materie';
        } else {
          query = url.searchParams.get('q') || url.searchParams.get('query') || '';
          realm = url.searchParams.get('realm') || 'materie';
        }
        if (!query) return jsonResponse({ results: [], query: '', error: 'Kein Suchbegriff' });

        // ── PHASE 1: Parallele Suche (DB + Wikipedia DE + DuckDuckGo Instant) ──
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const searchWord = encodeURIComponent(`%${query}%`);

        const [dbRes, wikiDeRes, wikiEnRes, ddgRes] = await Promise.all([
          // 1. Lokale DB: eigene Artikel
          fetch(`${SUPABASE_URL}/rest/v1/articles?select=id,title,content,category,world,created_at&or=(title.ilike.${searchWord},content.ilike.${searchWord})&is_published=eq.true&limit=5`, {
            headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` },
          }).then(r => r.json()).catch(() => []),

          // 2. Wikipedia DE (Deutsch priorisiert)
          fetch(`https://de.wikipedia.org/w/api.php?action=query&list=search&srsearch=${encodeURIComponent(query)}&srlimit=8&format=json&utf8=1`, {
            headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' },
          }).then(r => r.json()).catch(() => ({})),

          // 3. Wikipedia EN (englisch als Ergänzung)
          fetch(`https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=${encodeURIComponent(query)}&srlimit=5&format=json&utf8=1`, {
            headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' },
          }).then(r => r.json()).catch(() => ({})),

          // 4. DuckDuckGo Instant Answer API (kostenlos)
          fetch(`https://api.duckduckgo.com/?q=${encodeURIComponent(query)}&format=json&no_redirect=1&no_html=1&skip_disambig=1`, {
            headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' },
          }).then(r => r.json()).catch(() => ({})),
        ]);

        // Parse Wikipedia DE results (priorisiert)
        const wikiDeResults = ((wikiDeRes?.query?.search) || []).map(r => ({
          title: r.title,
          snippet: (r.snippet || '').replace(/<[^>]+>/g, ''),
          source: 'Wikipedia DE',
          url: `https://de.wikipedia.org/wiki/${encodeURIComponent(r.title.replace(/ /g, '_'))}`,
          type: 'wiki',
          pageId: r.pageid,
        }));

        // Parse Wikipedia EN results (Ergänzung – Duplikate filtern)
        const deTitles = new Set(wikiDeResults.map(r => r.title.toLowerCase()));
        const wikiEnResults = ((wikiEnRes?.query?.search) || [])
          .filter(r => !deTitles.has(r.title.toLowerCase()))
          .map(r => ({
            title: r.title,
            snippet: (r.snippet || '').replace(/<[^>]+>/g, ''),
            source: 'Wikipedia EN',
            url: `https://en.wikipedia.org/wiki/${encodeURIComponent(r.title.replace(/ /g, '_'))}`,
            type: 'wiki_en',
            pageId: r.pageid,
          }));

        const wikiResults = [...wikiDeResults, ...wikiEnResults];

        // Parse DuckDuckGo Instant Answer
        const ddgResults = [];
        if (ddgRes?.Abstract) {
          ddgResults.push({
            title: ddgRes.Heading || query,
            snippet: ddgRes.Abstract,
            source: ddgRes.AbstractSource || 'DuckDuckGo',
            url: ddgRes.AbstractURL || null,
            type: 'instant',
          });
        }
        // DDG Related Topics
        for (const topic of (ddgRes?.RelatedTopics || []).slice(0, 5)) {
          if (topic.Text) {
            ddgResults.push({
              title: topic.Text.split(' - ')[0] || topic.Text.substring(0, 80),
              snippet: topic.Text,
              source: 'DuckDuckGo',
              url: topic.FirstURL || null,
              type: 'related',
            });
          }
        }

        // Lokale DB Ergebnisse
        const safeDb = Array.isArray(dbRes) ? dbRes : [];
        const dbResults = safeDb.map(a => ({
          title: a.title,
          snippet: (a.content || '').substring(0, 300),
          source: 'Weltenbibliothek',
          url: null,
          category: a.category,
          type: 'article',
        }));

        const allResults = [...dbResults, ...ddgResults, ...wikiResults];

        // ── PHASE 2: KI-Zusammenfassung (5-Quellen-Kette: Groq->Gemini->...) ──
        // A3 (2026-06-07): nutzt jetzt aiText statt nur llama-3.1-8b -> deutlich
        // bessere, sachlichere deutsche Zusammenfassungen.
        let aiSummary = null;
        if (allResults.length > 0) {
          try {
            const context = allResults.slice(0, 6).map(r => `${r.title}: ${r.snippet}`).join('\n');
            aiSummary = await aiText(
              env,
              'Du bist ein sachlicher Recherche-Assistent. Fasse die Suchergebnisse in 3-5 Saetzen auf Deutsch zusammen. Nur was in den Ergebnissen steht, keine Floskeln. ' + TON,
              `Suchanfrage: "${query}"\n\nErgebnisse:\n${context}`,
              500,
            );
          } catch (aiErr) {
            // AI ist optional - kein Error
          }
        }

        return jsonResponse({
          results: allResults,
          query,
          total: allResults.length,
          summary: aiSummary,
          sources: { db: dbResults.length, wiki: wikiResults.length, ddg: ddgResults.length },
        });
      } catch (e) {
        return errorResponse(`Recherche-Fehler: ${e.message}`);
      }
    }

    // ── Rabbit-Hole: KI-generierte Kaninchenbau-Pfade (A1, 2026-06-07) ──
    // Vorher nur Stub (leere connections). Jetzt: die KI schlaegt 6 konkrete
    // weiterfuehrende Verbindungen vor, jede mit Typ, Aufhaenger und einem
    // fertigen Suchbegriff zum Tiefer-Graben.
    if (path.startsWith('/api/rabbit-hole')) {
      try {
        let topic = '';
        if (method === 'POST') {
          const body = await request.json().catch(() => ({}));
          topic = (body.topic || body.query || '').toString().trim();
        } else {
          topic = decodeURIComponent(
            path.replace('/api/rabbit-hole/', '').replace('/api/rabbit-hole', '')
          ).trim();
        }
        if (!topic) return jsonResponse({ topic: '', paths: [], connections: [] });

        const system = [
          'Du bist VIRGIL, ein investigativer Recherche-Begleiter.',
          'Zu einem Ausgangsthema schlaegst du weiterfuehrende Recherche-Pfade vor --',
          'das, was einen Menschen "tiefer in den Kaninchenbau" zieht.',
          'Antworte als JSON-Objekt mit dem Feld "paths": Array von genau 6 Objekten.',
          'Jedes Objekt: {',
          '  "label": kurzer Titel der Verbindung (2-5 Worte),',
          '  "type": einer aus "person"|"organisation"|"ereignis"|"ort"|"konzept"|"geldfluss"|"dokument",',
          '  "hook": EIN Satz warum das spannend/relevant ist (sachlich, kein Clickbait),',
          '  "query": ein praeziser Suchbegriff zum Weitergraben (Eigennamen bevorzugt)',
          '}.',
          'Vielfalt: verschiedene Typen mischen. Keine erfundenen Fakten.',
          TON,
          'Alles auf Deutsch.',
        ].join('\n');
        const user = `Ausgangsthema: "${topic}"\nSchlage 6 weiterfuehrende Recherche-Pfade vor.`;

        let paths = [];
        try {
          const parsed = await aiJson(env, system, user, 1000);
          const raw = Array.isArray(parsed) ? parsed : (parsed.paths || parsed.connections || []);
          paths = (Array.isArray(raw) ? raw : []).slice(0, 6).map((p) => ({
            label: (p.label || p.title || '').toString().slice(0, 80),
            type: (p.type || 'konzept').toString().toLowerCase(),
            hook: (p.hook || p.why || p.reason || '').toString().slice(0, 240),
            query: (p.query || p.next_query || p.label || '').toString().slice(0, 120),
          })).filter((p) => p.label && p.query);
        } catch (_) { paths = []; }

        return jsonResponse({ topic, paths, connections: paths, depth: 1 });
      } catch (e) {
        return errorResponse(`Rabbit-Hole-Fehler: ${e.message}`);
      }
    }

    // ── KI-Dossier: strukturierter Recherche-Report (A2, 2026-06-07) ──
    // POST /api/kaninchenbau/dossier  Body: { topic, context }
    //   context = aggregierte Kurzfassung der geladenen Karten (Client baut es).
    // Liefert ein strukturiertes Dossier (Markdown) + Abschnitte als JSON.
    if (path === '/api/kaninchenbau/dossier' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const topic = (body.topic || '').toString().trim();
        const context = (body.context || '').toString().slice(0, 12000);
        if (!topic) return errorResponse('topic fehlt', 400);

        const system = [
          'Du bist ein investigativer Analyst. Erstelle aus den vorliegenden',
          'Recherche-Daten ein strukturiertes Dossier. Nur was die Daten',
          'hergeben; markiere Unsicheres als solches. Kein Clickbait.',
          TON,
          'Antworte als JSON-Objekt:',
          '{',
          '  "summary": 3-4 Saetze Gesamtbild,',
          '  "actors": [ { "name", "role" } ]  (Schluesselakteure, max 8),',
          '  "money": [ String ]  (Geld-/Macht-Verbindungen, max 6),',
          '  "contradictions": [ String ]  (Widersprueche/Ungereimtheiten, max 6),',
          '  "open_questions": [ String ]  (offene Fragen zum Weitergraben, max 6),',
          '  "markdown": vollstaendiges Dossier als Markdown (## Abschnitte)',
          '}.',
          'Alles auf Deutsch.',
        ].join('\n');
        const user = `Thema: "${topic}"\n\nRecherche-Daten:\n${context || '(keine zusaetzlichen Daten -- nutze Allgemeinwissen, kennzeichne das)'}`;

        const d = await aiJson(env, system, user, 2200);
        return jsonResponse({
          success: true,
          topic,
          summary: (d.summary || '').toString(),
          actors: Array.isArray(d.actors) ? d.actors.slice(0, 8) : [],
          money: Array.isArray(d.money) ? d.money.slice(0, 6) : [],
          contradictions: Array.isArray(d.contradictions) ? d.contradictions.slice(0, 6) : [],
          open_questions: Array.isArray(d.open_questions) ? d.open_questions.slice(0, 6) : [],
          markdown: (d.markdown || '').toString(),
        });
      } catch (e) {
        return errorResponse(`Dossier-Fehler: ${e.message}`);
      }
    }
    return NO_MATCH;
}
