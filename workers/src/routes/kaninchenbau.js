import { fetchNewsRss } from '../lib/ai.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { translateItems } from '../lib/translate.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleKaninchenbauRoutes(request, env, ctx, url, path, method) {

    // ── Deep-Suche: Multi-API Aggregat für ein Thema (Worker-side, async parallel) ──
    if (path === '/api/kaninchenbau/deep' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const t = encodeURIComponent(topic);

      const tasks = await Promise.allSettled([
        // Wikipedia DE Volltext
        fetch(`https://de.wikipedia.org/api/rest_v1/page/summary/${t}`, { signal: AbortSignal.timeout(6000) })
          .then(r => r.ok ? r.json() : null).catch(() => null),
        // Europeana (Kultur, EU)
        fetch(`https://api.europeana.eu/record/v2/search.json?wskey=api2demo&query=${t}&rows=8`, { signal: AbortSignal.timeout(6000) })
          .then(r => r.ok ? r.json() : null).catch(() => null),
        // arXiv (Pre-Prints)
        fetch(`http://export.arxiv.org/api/query?search_query=all:${t}&max_results=6`, { signal: AbortSignal.timeout(6000) })
          .then(r => r.ok ? r.text() : null).catch(() => null),
        // GDELT 2.0 — letzte 24h, alle Sprachen
        fetch(`https://api.gdeltproject.org/api/v2/doc/doc?query=${t}%20sourcelang:german&mode=ArtList&maxrecords=15&format=json&timespan=7d`, { signal: AbortSignal.timeout(6000) })
          .then(r => r.ok ? r.json() : null).catch(() => null),
        // CommonCrawl Index (URL-Erwähnungen)
        fetch(`https://www.crossref.org/works?query=${t}&rows=5`, { signal: AbortSignal.timeout(6000) })
          .then(r => r.ok ? r.json() : null).catch(() => null),
      ]);

      const [wiki, europeana, arxiv, gdelt, _crossref] = tasks.map(t => t.status === 'fulfilled' ? t.value : null);

      // arXiv ist Atom-XML, simple Parse
      const arxivRaw = arxiv ? [...String(arxiv).matchAll(/<entry>([\s\S]*?)<\/entry>/g)].slice(0, 6).map(m => {
        const block = m[1];
        const title = (block.match(/<title>([\s\S]*?)<\/title>/) || [])[1]?.trim();
        const summary = (block.match(/<summary>([\s\S]*?)<\/summary>/) || [])[1]?.trim().slice(0, 200);
        const link = (block.match(/<id>([\s\S]*?)<\/id>/) || [])[1]?.trim();
        return { title, summary, url: link };
      }).filter(p => p.title) : [];
      const arxivPapers = await translateItems(arxivRaw, ['title', 'summary'], env);

      const europeanaRaw = europeana?.items?.slice(0, 5).map(it => ({
        title: it.title?.[0] || '',
        provider: it.dataProvider?.[0] || '',
        year: it.year?.[0] || '',
        url: it.guid,
      })) || [];
      const europeanaTranslated = await translateItems(europeanaRaw, ['title'], env);

      const gdeltRaw = gdelt?.articles?.slice(0, 10).map(a => ({
        title: a.title || '',
        url: a.url,
        domain: a.domain,
        date: a.seendate,
      })) || [];
      const gdeltTranslated = await translateItems(gdeltRaw, ['title'], env);

      return jsonResponse({
        topic,
        wikipedia_de: wiki ? {
          title: wiki.title,
          extract: wiki.extract,
          url: wiki.content_urls?.desktop?.page,
          thumbnail: wiki.thumbnail?.source,
        } : null,
        europeana: europeanaTranslated,
        arxiv: arxivPapers,
        gdelt_news_de: gdeltTranslated,
      });
    }

    // ── Schlüsselpersonen via Wikidata SPARQL (CEO/Vorstand/Gründer einer Org) ──
    if (path === '/api/kaninchenbau/keypersons' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        // 1. Entity-ID finden
        const searchUrl = `https://www.wikidata.org/w/api.php?action=wbsearchentities&search=${encodeURIComponent(topic)}&language=de&limit=1&format=json&origin=*`;
        const sr = await fetch(searchUrl, { signal: AbortSignal.timeout(8000) });
        if (!sr.ok) return jsonResponse({ persons: [] });
        const sd = await sr.json();
        const entityId = sd?.search?.[0]?.id;
        if (!entityId || !/^Q\d+$/.test(entityId)) {
          return jsonResponse({ persons: [], note: 'Keine Entity gefunden' });
        }

        // 2. SPARQL für Schlüsselpersonen + Bilder
        const sparql = `
SELECT DISTINCT ?person ?personLabel ?personDescription ?roleLabel ?image WHERE {
  VALUES ?role {
    wdt:P488 wdt:P169 wdt:P112 wdt:P3320 wdt:P1037 wdt:P39
    wdt:P35 wdt:P6 wdt:P1308
  }
  wd:${entityId} ?role ?person.
  OPTIONAL { ?person wdt:P18 ?image. }
  OPTIONAL { ?person schema:description ?personDescription. FILTER(LANG(?personDescription) = "de") }
  ?roleProp wikibase:directClaim ?role.
  SERVICE wikibase:label {
    bd:serviceParam wikibase:language "de,en".
    ?person rdfs:label ?personLabel.
    ?roleProp rdfs:label ?roleLabel.
  }
}
LIMIT 20`;
        const sparqlUrl = `https://query.wikidata.org/sparql?format=json&query=${encodeURIComponent(sparql)}`;
        const r = await fetch(sparqlUrl, {
          signal: AbortSignal.timeout(15000),
          headers: { 'Accept': 'application/sparql-results+json', 'User-Agent': 'WeltenbibliothekKaninchenbau/1.0' },
        });
        if (!r.ok) return jsonResponse({ persons: [], error: `SPARQL ${r.status}` });
        const data = await r.json();
        const seen = new Set();
        const persons = (data?.results?.bindings || [])
          .map(b => ({
            id: (b.person?.value || '').split('/').pop(),
            name: b.personLabel?.value || '',
            description: b.personDescription?.value || '',
            role: b.roleLabel?.value || '',
            image: b.image?.value || null,
          }))
          .filter(p => p.name && !/^Q\d+$/.test(p.name))
          .filter(p => {
            if (seen.has(p.id)) return false;
            seen.add(p.id);
            return true;
          });
        return jsonResponse({ topic, entityId, persons });
      } catch (e) {
        return errorResponse(`KeyPersons-Fehler: ${e.message}`);
      }
    }

    // ── LobbyFacts.eu — EU-Lobbying-Register (kein Key nötig) ──
    if (path === '/api/kaninchenbau/lobbying' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        // LobbyFacts.eu Search
        const r = await fetch(
          `https://www.lobbyfacts.eu/api/v1/representative?search=${encodeURIComponent(topic)}&limit=10`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) {
          // Fallback: EU Transparency Register Search-Link
          return jsonResponse({
            entries: [],
            fallback: true,
            searchUrl: `https://www.lobbyfacts.eu/representatives?search=${encodeURIComponent(topic)}`,
          });
        }
        const data = await r.json();
        const entries = (data?.results || data || []).slice(0, 10).map(e => ({
          name: e.name || e.organisation_name || '',
          country: e.country || e.head_office_country || '',
          category: e.category || e.legal_status || '',
          budget: e.eu_budget || e.estimated_costs_eur || null,
          fullTimeStaff: e.full_time_employees || null,
          lobbyists: e.lobbyists_with_access || null,
          meetings: e.commission_meetings_count || null,
          url: e.lobbyfacts_url || `https://www.lobbyfacts.eu/representative/${e.identification_code || ''}`,
        }));
        return jsonResponse({ topic, entries });
      } catch (e) {
        return jsonResponse({
          entries: [],
          error: e.message,
          searchUrl: `https://www.lobbyfacts.eu/representatives?search=${encodeURIComponent(topic)}`,
        });
      }
    }

    // ── Abgeordnetenwatch.de — DE Bundestag/EU-Parlament (Open API, kein Key) ──
    if (path === '/api/kaninchenbau/abgeordnete' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        // Politiker-Suche
        const r = await fetch(
          `https://api.abgeordnetenwatch.de/api/v2/politicians?label[cn]=${encodeURIComponent(topic)}&range_end=10`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ politicians: [] });
        const data = await r.json();
        const politicians = (data?.data || []).slice(0, 10).map(p => ({
          id: p.id,
          name: p.label || `${p.first_name || ''} ${p.last_name || ''}`.trim(),
          party: p.party?.label || '',
          birthYear: p.year_of_birth,
          profession: p.occupation,
          url: String(p.abgeordnetenwatch_url || '').replace('://api.abgeordnetenwatch.de', '://www.abgeordnetenwatch.de'),
        }));
        return jsonResponse({ topic, politicians });
      } catch (e) {
        return jsonResponse({ politicians: [], error: e.message });
      }
    }

    // ── Propaganda-Linsen-Analyse: Groq vergleicht Framing zwischen Quellen ──
    if (path === '/api/kaninchenbau/propaganda' && method === 'POST') {
      try {
        const { topic, items } = await request.json();
        if (!topic || !Array.isArray(items) || items.length === 0) {
          return errorResponse('topic + items[] benötigt', 400);
        }
        if (!env.GROQ_API_KEY) {
          return jsonResponse({ analysis: null, fallback: true, reason: 'GROQ_API_KEY fehlt' });
        }

        // Items nach Lens gruppieren
        const byLens = {};
        for (const it of items) {
          const lens = it.lens || 'unbekannt';
          if (!byLens[lens]) byLens[lens] = [];
          if (byLens[lens].length < 4) byLens[lens].push(`- ${it.source}: "${it.title}"`);
        }
        const lensList = Object.entries(byLens)
          .map(([lens, lines]) => `[${lens.toUpperCase()}]\n${lines.join('\n')}`)
          .join('\n\n');

        const sys = 'Du bist ein Medienanalyst im Stil von Walter Lippmann oder Noam Chomsky. Du analysierst Framing, Auslassungen und Narrative-Muster in deutscher Berichterstattung. Sprache: NUR Deutsch. Stil: knapp, präzise, ohne Floskeln, ohne Markdown.';
        const user = `Thema: "${topic}"

Schlagzeilen aus verschiedenen politischen Lagern:

${lensList}

Liefere eine prägnante Framing-Analyse in genau diesem Format:

KERNNARRATIV (Mainstream): [1 Satz]
GEGEN-NARRATIV (Alternativ): [1 Satz]
AUSGELASSEN: [1 Satz — was beide Lager NICHT erwähnen]
PROPAGANDA-MUSTER: [1 Satz — semantische Tricks: Euphemismen, Personalisierung, Zahlen-Manipulation]
EMPFEHLUNG: [1 Satz — was sollte der User selbst recherchieren?]`;

        const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
          method: 'POST',
          headers: {
            'Authorization': `Bearer ${env.GROQ_API_KEY}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            model: 'llama-3.3-70b-versatile',
            messages: [{ role: 'system', content: sys }, { role: 'user', content: user }],
            temperature: 0.7,
            max_tokens: 600,
          }),
        });
        if (!r.ok) return jsonResponse({ analysis: null, error: `Groq ${r.status}` });
        const data = await r.json();
        return jsonResponse({
          analysis: data?.choices?.[0]?.message?.content || '',
          model: 'groq-llama-3.3-70b',
        });
      } catch (e) {
        return errorResponse(`Propaganda-Analyse-Fehler: ${e.message}`);
      }
    }

    // ── Skandale & Kontroversen: GDELT 2.0 mit negativem Sentiment-Filter ──
    if (path === '/api/kaninchenbau/skandale' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        // GDELT GKG-Tone-Filter: nur Artikel mit Tone < -3 (deutlich negativ)
        const r = await fetch(
          `https://api.gdeltproject.org/api/v2/doc/doc?query=${encodeURIComponent(topic)}%20sourcelang:german%20tone%3C-3&mode=ArtList&maxrecords=15&format=json&timespan=180d&sort=tonedesc`,
          { signal: AbortSignal.timeout(3000) }
        ).catch(() => null);
        const data = r && r.ok ? await r.json().catch(() => null) : null;
        if (!data?.articles?.length) {
          const news = await fetchNewsRss(`${topic} Skandal OR Affäre OR Vorwürfe when:180d`, { max: 12 });
          return jsonResponse({ topic, items: news.map((n) => ({ ...n, tone: 0 })), count: news.length, source: 'Google News' });
        }
        const itemsRaw = (data?.articles || []).slice(0, 12).map(a => ({
          title: a.title || '',
          url: a.url,
          domain: a.domain,
          date: a.seendate,
          tone: a.tone || 0,
        }));
        const items = await translateItems(itemsRaw, ['title'], env);
        return jsonResponse({ topic, items, count: items.length });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ══════════════════════════════════════════════════════════════════════
    // DEEP-API LAYER — kostenlose OSINT-Quellen ohne Key
    // ══════════════════════════════════════════════════════════════════════

    // ── ICIJ Offshore Leaks (Panama Papers, Pandora Papers, Paradise Papers) ──
    if (path === '/api/kaninchenbau/offshore' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        const r = await fetch(
          `https://offshoreleaks.icij.org/api/v1/search?q=${encodeURIComponent(topic)}&cat=1,2,3`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ entities: [], fallback: true });
        const data = await r.json();
        const nodes = data?.nodes || data?.data || data || [];
        const entities = (Array.isArray(nodes) ? nodes : []).slice(0, 15).map(n => ({
          name: n.name || n.caption || '',
          type: n.labels?.[0] || n.node_type || '',
          jurisdiction: n.jurisdiction_description || n.jurisdiction || '',
          country: n.country_codes?.[0] || '',
          status: n.status || '',
          linkedTo: n.company_name || '',
          sourceId: n.node_id || n.id || '',
          leakType: n.data_from || n.sourceID || 'ICIJ',
          url: n.node_id ? `https://offshoreleaks.icij.org/nodes/${n.node_id}` : null,
        })).filter(e => e.name);
        return jsonResponse({ topic, entities, total: entities.length });
      } catch (e) {
        return jsonResponse({ entities: [], error: e.message });
      }
    }

    // ── OpenCorporates + GLEIF — Firmenregistrierungen weltweit ──
    if (path === '/api/kaninchenbau/companies' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const t = encodeURIComponent(topic);
      try {
        const [ocRes, gleifRes] = await Promise.allSettled([
          // OpenCorporates (100 req/day ohne Key)
          fetch(`https://api.opencorporates.com/v0.4/companies/search?q=${t}&per_page=8`, {
            signal: AbortSignal.timeout(10000),
            headers: { 'Accept': 'application/json', 'User-Agent': 'WeltenbibliothekApp/1.0' },
          }).then(r => r.ok ? r.json() : null).catch(() => null),
          // GLEIF — Legal Entity Identifiers (komplett kostenlos, kein Key)
          fetch(`https://api.gleif.org/api/v1/lei-records?filter[entity.legalName]=${t}&page[size]=8`, {
            signal: AbortSignal.timeout(10000),
            headers: { 'Accept': 'application/vnd.api+json' },
          }).then(r => r.ok ? r.json() : null).catch(() => null),
        ]);
        const ocData = ocRes.status === 'fulfilled' ? ocRes.value : null;
        const gleifData = gleifRes.status === 'fulfilled' ? gleifRes.value : null;
        const ocCompanies = (ocData?.results?.companies || []).map(c => ({
          name: c.company?.name || '',
          jurisdiction: c.company?.jurisdiction_code || '',
          companyNumber: c.company?.company_number || '',
          status: c.company?.current_status || '',
          registered: c.company?.incorporation_date || '',
          type: c.company?.company_type || '',
          url: c.company?.opencorporates_url || '',
          source: 'OpenCorporates',
        }));
        const gleifCompanies = (gleifData?.data || []).map(r => ({
          name: r.attributes?.entity?.legalName?.name || '',
          jurisdiction: r.attributes?.entity?.legalJurisdiction || '',
          status: r.attributes?.entity?.status || '',
          lei: r.attributes?.lei || '',
          type: r.attributes?.entity?.legalForm?.name || '',
          country: r.attributes?.entity?.headquarters?.country || '',
          source: 'GLEIF',
        }));
        return jsonResponse({
          topic,
          companies: [...ocCompanies, ...gleifCompanies].slice(0, 12),
          total: ocCompanies.length + gleifCompanies.length,
        });
      } catch (e) {
        return jsonResponse({ companies: [], error: e.message });
      }
    }

    // ── OpenSanctions — unified sanctions + PEP aus 100+ Quellen ──
    if (path === '/api/kaninchenbau/opensanctions' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        const r = await fetch(
          `https://api.opensanctions.org/search/?q=${encodeURIComponent(topic)}&limit=15`,
          {
            signal: AbortSignal.timeout(12000),
            headers: {
              'Accept': 'application/json',
              'User-Agent': 'WeltenbibliothekApp/1.0 (non-commercial research)',
            },
          }
        );
        if (!r.ok) return jsonResponse({ results: [], fallback: true });
        const data = await r.json();
        const sanctionsRaw = (data?.results || []).slice(0, 12).map(e => ({
          id: e.id,
          name: e.caption || e.name || '',
          schema: e.schema || '',
          topics: e.properties?.topics || [],
          countries: e.properties?.nationality || e.properties?.country || [],
          birthDate: e.properties?.birthDate?.[0] || null,
          notes: e.properties?.notes?.[0] || null,
          datasets: e.datasets || [],
          score: e.score || 0,
          url: `https://www.opensanctions.org/entities/${e.id}`,
        }));
        const results = await translateItems(sanctionsRaw, ['notes'], env);
        return jsonResponse({ topic, results, total: data?.total?.value || results.length });
      } catch (e) {
        return jsonResponse({ results: [], error: e.message });
      }
    }

    // ── OCCRP Aleph — 300+ Leak-Sammlungen (FinCEN, LuxLeaks, etc.) ──
    if (path === '/api/kaninchenbau/aleph' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        const headers = { 'Accept': 'application/json', 'User-Agent': 'WeltenbibliothekApp/1.0' };
        if (env.ALEPH_API_KEY) headers['Authorization'] = `ApiKey ${env.ALEPH_API_KEY}`;
        const r = await fetch(
          `https://aleph.occrp.org/api/2/search?q=${encodeURIComponent(topic)}&limit=12&facet=collection_id`,
          { signal: AbortSignal.timeout(15000), headers }
        );
        if (!r.ok) return jsonResponse({ results: [], fallback: true, status: r.status });
        const data = await r.json();
        const alephRaw = (data?.results || []).slice(0, 12).map(e => ({
          id: e.id,
          name: e.caption || '',
          schema: e.schema || '',
          collection: e.collection?.label || '',
          country: e.properties?.country?.[0] || '',
          date: e.properties?.date?.[0] || e.updated_at || null,
          summary: e.properties?.summary?.[0] || e.properties?.description?.[0] || '',
          url: e.links?.ui || `https://aleph.occrp.org/entities/${e.id}`,
        }));
        const results = await translateItems(alephRaw, ['name', 'summary'], env);
        return jsonResponse({ topic, results, total: data?.total?.value || results.length });
      } catch (e) {
        return jsonResponse({ results: [], error: e.message });
      }
    }

    // ── PubMed NCBI — 35M+ biomedizinische Studien (kein Key) ──
    if (path === '/api/kaninchenbau/pubmed' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const t = encodeURIComponent(topic);
      try {
        // 1. IDs holen
        const searchR = await fetch(
          `https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=${t}&retmax=8&retmode=json&sort=relevance`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!searchR.ok) return jsonResponse({ papers: [] });
        const searchData = await searchR.json();
        const ids = searchData?.esearchresult?.idlist || [];
        if (ids.length === 0) return jsonResponse({ papers: [], topic });
        // 2. Summaries holen
        const summaryR = await fetch(
          `https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esummary.fcgi?db=pubmed&id=${ids.join(',')}&retmode=json`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!summaryR.ok) return jsonResponse({ papers: [], topic });
        const summaryData = await summaryR.json();
        const papersRaw = ids.map(id => {
          const s = summaryData?.result?.[id];
          if (!s) return null;
          return {
            pmid: id,
            title: s.title || '',
            authors: (s.authors || []).slice(0, 3).map(a => a.name).join(', '),
            journal: s.source || '',
            year: s.pubdate?.slice(0, 4) || '',
            doi: s.articleids?.find(a => a.idtype === 'doi')?.value || '',
            url: `https://pubmed.ncbi.nlm.nih.gov/${id}/`,
          };
        }).filter(Boolean);
        const papers = await translateItems(papersRaw, ['title'], env);
        return jsonResponse({ topic, papers });
      } catch (e) {
        return jsonResponse({ papers: [], error: e.message });
      }
    }

    // ── Semantic Scholar — 200M+ Paper mit Citation-Graph ──
    if (path === '/api/kaninchenbau/semanticpapers' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        const fields = 'title,authors,year,citationCount,influentialCitationCount,externalIds,openAccessPdf,abstract';
        const r = await fetch(
          `https://api.semanticscholar.org/graph/v1/paper/search?query=${encodeURIComponent(topic)}&fields=${fields}&limit=8`,
          {
            signal: AbortSignal.timeout(12000),
            headers: { 'User-Agent': 'WeltenbibliothekApp/1.0' },
          }
        );
        if (!r.ok) return jsonResponse({ papers: [] });
        const data = await r.json();
        const papersRaw = (data?.data || []).map(p => ({
          paperId: p.paperId,
          title: p.title || '',
          authors: (p.authors || []).slice(0, 3).map(a => a.name).join(', '),
          year: p.year || null,
          citations: p.citationCount || 0,
          influential: p.influentialCitationCount || 0,
          doi: p.externalIds?.DOI || null,
          openAccess: p.openAccessPdf?.url || null,
          abstract: (p.abstract || '').slice(0, 250),
          url: `https://www.semanticscholar.org/paper/${p.paperId}`,
        }));
        const papers = await translateItems(papersRaw, ['title', 'abstract'], env);
        return jsonResponse({ topic, papers });
      } catch (e) {
        return jsonResponse({ papers: [], error: e.message });
      }
    }

    // ── Internet Archive Full-Text Search (kein Key) ──
    if (path === '/api/kaninchenbau/archive' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const t = encodeURIComponent(topic);
      try {
        const r = await fetch(
          `https://archive.org/advancedsearch.php?q=${t}&output=json&rows=10&fl[]=identifier&fl[]=title&fl[]=description&fl[]=date&fl[]=creator&fl[]=mediatype&sort[]=downloads+desc`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ docs: [] });
        const data = await r.json();
        const docsRaw = (data?.response?.docs || []).map(d => ({
          id: d.identifier || '',
          title: (Array.isArray(d.title) ? d.title[0] : d.title) || '',
          creator: (Array.isArray(d.creator) ? d.creator[0] : d.creator) || '',
          date: (Array.isArray(d.date) ? d.date[0] : d.date) || '',
          mediatype: d.mediatype || '',
          description: (Array.isArray(d.description) ? d.description[0] : d.description || '').slice(0, 200),
          url: `https://archive.org/details/${d.identifier}`,
        }));
        const docs = await translateItems(docsRaw, ['title', 'description'], env);
        return jsonResponse({ topic, docs });
      } catch (e) {
        return jsonResponse({ docs: [], error: e.message });
      }
    }

    // ── HowTheyVote.eu — EU-Parlament Abstimmungen (kein Key) ──
    if (path === '/api/kaninchenbau/euvotes' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        const r = await fetch(
          `https://howtheyvote.eu/api/votes?search=${encodeURIComponent(topic)}&page_size=10`,
          { signal: AbortSignal.timeout(10000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ votes: [], fallback: true });
        const data = await r.json();
        const votesRaw = (data?.results || data?.items || []).slice(0, 10).map(v => ({
          id: v.id || v.vote_id || '',
          title: v.description || v.title || '',
          date: v.timestamp?.slice(0, 10) || v.date || '',
          result: v.result || '',
          forCount: v.stats?.voted_for || 0,
          againstCount: v.stats?.voted_against || 0,
          abstainCount: v.stats?.abstained || 0,
          url: `https://howtheyvote.eu/votes/${v.id}`,
        }));
        const votes = await translateItems(votesRaw, ['title'], env);
        return jsonResponse({ topic, votes });
      } catch (e) {
        return jsonResponse({ votes: [], error: e.message });
      }
    }

    // ════════════════════════════════════════════════════════════════════════
    // TOPIC-NORMALISIERUNG — Hilfsfunktion für alle Kaninchenbau-Endpoints
    // Extrahiert den Kern-Begriff aus deutschen Compound-Queries.
    // "JFK Akten" → "JFK"  |  "Chemtrails Verschwörung" → "Chemtrails"
    // ════════════════════════════════════════════════════════════════════════
    const normalizeTopicForSearch = (raw) => {
      const stopwords = [
        'akten', 'akte', 'affäre', 'affaere', 'verschwörung', 'verschwoerung',
        'skandal', 'theorie', 'theorien', 'aufdeckung', 'enthüllung', 'enthuellung',
        'geheimnis', 'geheimdokumente', 'dokumente', 'files', 'papers', 'report',
        'leaks', 'leak', 'exposure', 'whistleblower', 'classified', 'declassified',
        'geheimdienstakten', 'freigegebene', 'freigegebenen', 'vertuscht', 'vertuschung',
        'komplott', 'netzwerk', 'operation', 'programm', 'projekt', 'plan',
      ];
      let words = raw.trim().split(/\s+/);
      // Entferne Stopwords am Ende (Compound-Suffix)
      while (words.length > 1 && stopwords.includes(words[words.length - 1].toLowerCase())) {
        words = words.slice(0, -1);
      }
      // Entferne Stopwords am Anfang
      while (words.length > 1 && stopwords.includes(words[0].toLowerCase())) {
        words = words.slice(1);
      }
      return words.join(' ');
    };

    // Wikipedia-zu-Englisch-Mapping für bekannte deutsche Suchbegriffe
    const deToEnMap = {
      'jfk': 'John F. Kennedy assassination',
      'jfk akten': 'JFK assassination',
      'mondlandung': 'Moon landing conspiracy theory',
      'chemtrails': 'chemtrail conspiracy theory',
      '9/11': 'September 11 attacks',
      'nsa': 'National Security Agency',
      'cia': 'Central Intelligence Agency',
      'bilderberg': 'Bilderberg meeting',
      'freimaurer': 'freemasonry',
      'illuminaten': 'illuminati',
      'trilaterale kommission': 'Trilateral Commission',
      'tiefenstaat': 'deep state',
      'deep state': 'deep state',
      'wef': 'World Economic Forum',
      'who': 'World Health Organization',
      'gates': 'Bill Gates',
      'great reset': 'Great Reset',
      'agenda 2030': 'Agenda 2030',
      'agenda 21': 'Agenda 21',
      'mkultra': 'Project MKUltra',
      'mk ultra': 'Project MKUltra',
      'area 51': 'Area 51',
      'roswell': 'Roswell UFO incident',
      'snowden': 'Edward Snowden',
      'assange': 'Julian Assange',
      'wikileaks': 'WikiLeaks',
      'pfizer': 'Pfizer',
      'blackrock': 'BlackRock',
      'vanguard': 'Vanguard Group',
      'rothschild': 'Rothschild family',
      'rockefeller': 'Rockefeller family',
    };

    const getEnglishTopic = (topic) => {
      const lower = topic.toLowerCase();
      return deToEnMap[lower] || normalizeTopicForSearch(topic);
    };

    // ── Wikipedia-Netzwerk — Fallback wenn Wikidata SPARQL leer ──
    if (path === '/api/kaninchenbau/wikipedia-network' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const enTopic = getEnglishTopic(topic);
      const normalized = normalizeTopicForSearch(topic);

      try {
        // 1. Versuche erst Deutsch, dann Englisch
        const langs = [
          { lang: 'de', q: normalized },
          { lang: 'en', q: enTopic },
        ];

        let wikiData = null;
        let links = [];

        for (const { lang, q } of langs) {
          const summaryUrl = `https://${lang}.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(q)}`;
          const r = await fetch(summaryUrl, { signal: AbortSignal.timeout(6000) }).catch(() => null);
          if (r?.ok) {
            wikiData = await r.json();
            // Links aus dem Artikel holen
            const linksUrl = `https://${lang}.wikipedia.org/w/api.php?action=query&titles=${encodeURIComponent(q)}&prop=links&pllimit=30&format=json&origin=*`;
            const lr = await fetch(linksUrl, { signal: AbortSignal.timeout(6000) }).catch(() => null);
            if (lr?.ok) {
              const ld = await lr.json();
              const pages = Object.values(ld?.query?.pages || {});
              links = (pages[0]?.links || []).slice(0, 20).map(l => l.title).filter(t => t && !t.startsWith('Wikipedia:') && !t.startsWith('Kategorie:') && !t.startsWith('Category:'));
            }
            // Kategorien holen
            const catUrl = `https://${lang}.wikipedia.org/w/api.php?action=query&titles=${encodeURIComponent(q)}&prop=categories&cllimit=10&format=json&origin=*`;
            const cr = await fetch(catUrl, { signal: AbortSignal.timeout(5000) }).catch(() => null);
            let categories = [];
            if (cr?.ok) {
              const cd = await cr.json();
              const cpages = Object.values(cd?.query?.pages || {});
              categories = (cpages[0]?.categories || []).slice(0, 8).map(c => c.title.replace(/^(Kategorie:|Category:)/, '')).filter(c => !c.startsWith('!') && !c.includes('Wikipedia'));
            }
            if (wikiData?.title) {
              return jsonResponse({
                topic,
                normalized: q,
                lang,
                title: wikiData.title,
                extract: wikiData.extract?.slice(0, 500) || '',
                thumbnail: wikiData.thumbnail?.source || null,
                url: wikiData.content_urls?.desktop?.page || '',
                links,
                categories,
                found: true,
              });
            }
          }
        }
        return jsonResponse({ topic, found: false, links: [], categories: [] });
      } catch (e) {
        return jsonResponse({ topic, found: false, links: [], error: e.message });
      }
    }

    // ── NARA — National Archives Catalog (US Gov, kein Key) ──
    if (path === '/api/kaninchenbau/nara' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://catalog.archives.gov/api/v1?q=${encodeURIComponent(q)}&resultTypes=item&rows=8&offset=0`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `NARA HTTP ${r.status}` });
        const data = await r.json();
        const results = data?.opaResponse?.results?.result || [];
        const items = results.slice(0, 8).map(item => {
          const d = item?.description || {};
          return {
            naId: item?.naId || '',
            title: d?.item?.title || d?.fileUnit?.title || d?.series?.title || item?.title || '',
            type: d?.item ? 'item' : d?.fileUnit ? 'fileUnit' : 'series',
            date: d?.item?.productionDateArray?.[0]?.logicalDate || d?.item?.coverageStartDate?.logicalDate || '',
            description: d?.item?.scopeAndContentNote?.slice(0, 200) || '',
            url: `https://catalog.archives.gov/id/${item?.naId}`,
            access: d?.item?.accessRestriction || 'Unrestricted',
          };
        }).filter(i => i.title);
        const translated = await translateItems(items, ['title', 'description'], env);
        return jsonResponse({ topic: q, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── USASpending.gov — US-Regierungsausgaben (kein Key) ──
    if (path === '/api/kaninchenbau/usaspending' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const body = {
          filters: { keywords: [q], time_period: [{ start_date: '2007-10-01', end_date: new Date().toISOString().slice(0, 10) }] },
          fields: ['Award ID', 'Recipient Name', 'Award Amount', 'Awarding Agency', 'Award Type', 'Description', 'Period of Performance Start Date'],
          page: 1,
          limit: 8,
          sort: 'Award Amount',
          order: 'desc',
        };
        const r = await fetch('https://api.usaspending.gov/api/v2/search/spending_by_award/', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(body),
          signal: AbortSignal.timeout(15000),
        });
        if (!r.ok) return jsonResponse({ items: [], note: `USASpending HTTP ${r.status}` });
        const data = await r.json();
        const items = (data?.results || []).slice(0, 8).map(a => ({
          awardId: a['Award ID'] || '',
          recipient: a['Recipient Name'] || '',
          amount: a['Award Amount'] || 0,
          agency: a['Awarding Agency'] || '',
          type: a['Award Type'] || '',
          description: (a['Description'] || '').slice(0, 150),
          date: a['Period of Performance Start Date'] || '',
          url: `https://www.usaspending.gov/award/${encodeURIComponent(a['Award ID'] || '')}`,
        })).filter(i => i.recipient);
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── World Bank Projects — entwicklungsbezogene Projekte (kein Key) ──
    if (path === '/api/kaninchenbau/worldbank' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://search.worldbank.org/api/v2/projects?format=json&qterm=${encodeURIComponent(q)}&rows=8&fl=id,project_name,pdo,country_name,totalamt,status,approvaldate,url`,
          { signal: AbortSignal.timeout(12000) }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `WorldBank HTTP ${r.status}` });
        const data = await r.json();
        const projects = Object.values(data?.projects || {}).slice(0, 8);
        const items = projects.map(p => ({
          id: p.id || '',
          name: p.project_name || '',
          description: (p.pdo || '').slice(0, 200),
          country: p.country_name || '',
          amount: p.totalamt || 0,
          status: p.status || '',
          date: p.approvaldate || '',
          url: p.url || `https://projects.worldbank.org/en/projects-operations/project-detail/${p.id}`,
        })).filter(p => p.name);
        const translated = await translateItems(items, ['name', 'description'], env);
        return jsonResponse({ topic: q, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── CourtListener — US-Gerichtsakten + Urteile (Free Law Project) ──
    if (path === '/api/kaninchenbau/courtlistener' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://www.courtlistener.com/api/rest/v4/search/?q=${encodeURIComponent(q)}&type=o&order_by=score+desc&format=json`,
          { signal: AbortSignal.timeout(15000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `CourtListener HTTP ${r.status}` });
        const data = await r.json();
        const items = (data?.results || []).slice(0, 8).map(c => ({
          id: c.id || '',
          caseName: c.caseName || c.case_name || '',
          court: c.court || c.court_id || '',
          date: c.dateFiled || c.date_filed || '',
          type: c.type || 'opinion',
          snippet: (c.snippet || '').replace(/<[^>]*>/g, '').slice(0, 200),
          url: c.absolute_url ? `https://www.courtlistener.com${c.absolute_url}` : '',
          citations: c.citeCount || 0,
        })).filter(c => c.caseName);
        const translated = await translateItems(items, ['caseName', 'snippet'], env);
        return jsonResponse({ topic: q, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── MuckRock — FOIA-Anfragen (öffentliche Datenbank) ──
    if (path === '/api/kaninchenbau/muckrock' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://www.muckrock.com/api_v1/foia/?q=${encodeURIComponent(q)}&format=json&page_size=8`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `MuckRock HTTP ${r.status}` });
        const data = await r.json();
        const items = (data?.results || []).slice(0, 8).map(f => ({
          id: f.id || '',
          title: f.title || '',
          agency: f.agency?.name || f.agency || '',
          status: f.status || '',
          date: f.datetime_submitted?.slice(0, 10) || '',
          description: (f.public_notes || f.description || '').slice(0, 150),
          url: f.absolute_url ? `https://www.muckrock.com${f.absolute_url}` : '',
        })).filter(f => f.title);
        const translated = await translateItems(items, ['title', 'description'], env);
        return jsonResponse({ topic: q, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── LittleSis — Power-Broker-Netzwerk (US-fokussiert) ──
    if (path === '/api/kaninchenbau/littlesis' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://littlesis.org/api/entities/search?q=${encodeURIComponent(q)}&num=8`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `LittleSis HTTP ${r.status}` });
        const data = await r.json();
        const entities = data?.data || data?.entities || [];
        const items = entities.slice(0, 8).map(e => {
          const attrs = e?.attributes || e;
          return {
            id: attrs.id || e.id || '',
            name: attrs.name || '',
            type: attrs.primary_ext || '',
            blurb: (attrs.blurb || '').slice(0, 150),
            summary: (attrs.summary || '').slice(0, 200),
            url: attrs.url || `https://littlesis.org/org/${attrs.id}`,
            relCount: attrs.links_count || 0,
          };
        }).filter(e => e.name);
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── DocumentCloud — Journalisten-Dokumenten-Datenbank ──
    if (path === '/api/kaninchenbau/documentcloud' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://api.documentcloud.org/api/documents/search/?q=${encodeURIComponent(q)}&per_page=8&format=json`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `DocumentCloud HTTP ${r.status}` });
        const data = await r.json();
        const items = (data?.results || []).slice(0, 8).map(d => ({
          id: d.id || '',
          title: d.title || '',
          source: d.source || d.organization?.name || '',
          date: d.created_at?.slice(0, 10) || '',
          description: (d.description || '').slice(0, 150),
          pages: d.page_count || 0,
          url: d.canonical_url || `https://www.documentcloud.org/documents/${d.id}`,
          thumbnail: d.image_url ? d.image_url.replace('{page}', '1').replace('{size}', 'thumbnail') : null,
        })).filter(d => d.title);
        const translated = await translateItems(items, ['title', 'description'], env);
        return jsonResponse({ topic: q, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── CIA CREST / FOIA — Freigegebene CIA-Dokumente ──
    if (path === '/api/kaninchenbau/ciacrest' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      // CIA Reading Room hat keine JSON-API — wir nutzen Internet Archive
      // für CIA-spezifische Dokumente + geben direkten CIA-Such-Link zurück
      try {
        const [archiveR] = await Promise.allSettled([
          fetch(
            `https://archive.org/advancedsearch.php?q=${encodeURIComponent(q)}+AND+mediatype:texts+AND+subject:CIA&fl[]=identifier&fl[]=title&fl[]=date&fl[]=description&fl[]=creator&rows=6&output=json`,
            { signal: AbortSignal.timeout(10000) }
          ).then(r => r.ok ? r.json() : null).catch(() => null),
        ]);

        const archiveDocs = archiveR.status === 'fulfilled' && archiveR.value
          ? (archiveR.value?.response?.docs || []).slice(0, 6).map(d => ({
              id: d.identifier || '',
              title: d.title || '',
              date: d.date?.slice(0, 10) || '',
              description: (Array.isArray(d.description) ? d.description[0] : d.description || '').slice(0, 150),
              creator: Array.isArray(d.creator) ? d.creator[0] : d.creator || 'CIA',
              url: `https://archive.org/details/${d.identifier}`,
              source: 'Internet Archive / CIA',
            })).filter(d => d.title)
          : [];

        // Immer CIA Reading Room Link anhängen
        const links = [
          { title: `CIA Reading Room: ${q}`, url: `https://www.cia.gov/readingroom/search/site/${encodeURIComponent(q)}`, source: 'CIA CREST', description: 'Freigegebene CIA-Dokumente (FOIA)' },
          { title: `NARA JFK Collection: ${q}`, url: `https://catalog.archives.gov/search?q=${encodeURIComponent(q)}&f.levelOfDescription=item`, source: 'NARA', description: 'National Archives JFK Assassination Records' },
          { title: `MFF: ${q}`, url: `https://www.maryferrell.org/search.html#q=${encodeURIComponent(q)}`, source: 'Mary Ferrell Foundation', description: 'JFK/CIA/FBI Aktendatenbank' },
        ];

        const translated = await translateItems([...archiveDocs, ...links.filter(l => !archiveDocs.length)], ['title', 'description'], env);
        return jsonResponse({ topic: q, items: translated.length ? translated : links });
      } catch (e) {
        return jsonResponse({ items: [
          { title: `CIA FOIA: ${topic}`, url: `https://www.cia.gov/readingroom/search/site/${encodeURIComponent(topic)}`, source: 'CIA CREST', description: 'Freigegebene CIA-Dokumente' },
        ], error: e.message });
      }
    }

    // ── Snowden / NSA Files — via Internet Archive + DDoSecrets ──
    if (path === '/api/kaninchenbau/snowden' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://archive.org/advancedsearch.php?q=${encodeURIComponent(q)}+AND+(subject:NSA+OR+subject:Snowden+OR+subject:surveillance)&fl[]=identifier&fl[]=title&fl[]=date&fl[]=description&rows=6&output=json`,
          { signal: AbortSignal.timeout(10000) }
        );
        const data = r.ok ? await r.json() : null;
        const items = (data?.response?.docs || []).slice(0, 6).map(d => ({
          id: d.identifier || '',
          title: d.title || '',
          date: d.date?.slice(0, 10) || '',
          description: (Array.isArray(d.description) ? d.description[0] : d.description || '').slice(0, 150),
          url: `https://archive.org/details/${d.identifier}`,
          source: 'Internet Archive',
        })).filter(d => d.title);

        // Statische Snowden-Quellen immer anhängen
        const staticLinks = [
          { title: `DDoSecrets: ${topic}`, url: `https://ddosecrets.com/search?q=${encodeURIComponent(topic)}`, source: 'DDoSecrets', description: 'BlueLeaks, Hacker-Dumps, Geheimdienstakten' },
          { title: `Snowden NSA Docs (Intercept)`, url: `https://theintercept.com/snowden-sidtoday/`, source: 'The Intercept', description: 'NSA-Interna aus den Snowden-Dokumenten' },
        ];
        const translated = await translateItems(items, ['title', 'description'], env);
        return jsonResponse({ topic: q, items: [...translated, ...staticLinks] });
      } catch (e) {
        return jsonResponse({ items: [
          { title: `DDoSecrets: ${topic}`, url: `https://ddosecrets.com/search?q=${encodeURIComponent(topic)}`, source: 'DDoSecrets', description: 'Geheimdienstakten + Whistleblower' },
        ], error: e.message });
      }
    }

    // ── OpenOwnership — Transparenz Firmenstrukturen (Beneficial Ownership) ──
    if (path === '/api/kaninchenbau/openownership' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://api.openownership.org/entities?q=${encodeURIComponent(q)}&per_page=8`,
          { signal: AbortSignal.timeout(10000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [], note: `OpenOwnership HTTP ${r.status}` });
        const data = await r.json();
        const items = (data?.data || []).slice(0, 8).map(e => ({
          id: e.id || '',
          name: e.name || '',
          type: e.type || '',
          country: e.jurisdiction_code || '',
          source: e.source?.name || 'OpenOwnership',
          url: e.links?.self ? `https://register.openownership.org${e.links.self}` : '',
        })).filter(e => e.name);
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── OpenSpending — Regierungsausgaben weltweit ──
    if (path === '/api/kaninchenbau/openspending' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://openspending.org/search?q=${encodeURIComponent(q)}&type=dataset&format=json&limit=8`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) {
          // Fallback: OpenSpending hat kein stabiles API — statische Links
          return jsonResponse({ items: [
            { id: 'os-1', name: `OpenSpending: ${topic}`, country: 'Global', amount: 0, source: 'OpenSpending', url: `https://openspending.org/s/?q=${encodeURIComponent(topic)}` },
          ]});
        }
        const data = await r.json();
        const items = (data?.results || []).slice(0, 8).map(d => ({
          id: d.id || '',
          name: d.label || d.name || '',
          country: d.territories?.[0] || '',
          amount: d.total_budget || 0,
          source: 'OpenSpending',
          url: `https://openspending.org/${d.id}`,
        })).filter(i => i.name);
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── HUDOC — Europäischer Gerichtshof für Menschenrechte ──
    if (path === '/api/kaninchenbau/hudoc' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://hudoc.echr.coe.int/app/query/results?query=contentsitename:ECHR+AND+%28%22${encodeURIComponent(q)}%22%29&select=itemid,docname,kpdate,article,conclusion&sort=kpdate+Descending&start=0&length=8&language=ger`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [] });
        const data = await r.json();
        const items = (data?.results?.result || []).slice(0, 8).map(c => {
          const cols = c?.columns || {};
          return {
            id: cols?.itemid || '',
            title: cols?.docname || '',
            date: cols?.kpdate?.slice(0, 10) || '',
            articles: cols?.article || '',
            conclusion: (cols?.conclusion || '').slice(0, 150),
            url: `https://hudoc.echr.coe.int/eng#{%22itemid%22:[%22${cols?.itemid}%22]}`,
          };
        }).filter(c => c.title);
        const translated = await translateItems(items, ['title', 'conclusion'], env);
        return jsonResponse({ topic: q, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── EU-Curia — EU-Gerichtshof Urteile ──
    if (path === '/api/kaninchenbau/eucuria' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        // EU-Curia hat kein offenes API — nutzen EUR-Lex als Alternative
        const r = await fetch(
          `https://api.eurlex.europa.eu/rest/eurlex/search?queryText=${encodeURIComponent(topic)}&pageSize=8&pageNum=1&language=de&includeCorrigenda=false`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        let items = [];
        if (r.ok) {
          const data = await r.json();
          items = (data?.results || []).slice(0, 8).map(d => ({
            id: d.celexNumber || d.id || '',
            title: d.title || d.longTitle || '',
            date: d.date || '',
            type: d.documentType || 'Urteil',
            source: 'EUR-Lex',
            url: d.uri || `https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:${d.celexNumber}`,
          })).filter(i => i.title);
        }
        if (!items.length) {
          // Static-Link-Fallback
          items = [
            { id: 'curia-1', title: `EU-Gerichtshof: ${topic}`, date: '', type: 'Suche', source: 'EU-Curia', url: `https://curia.europa.eu/juris/recherche.jsf?language=de&query=${encodeURIComponent(topic)}` },
            { id: 'eurlex-1', title: `EUR-Lex: ${topic}`, date: '', type: 'Suche', source: 'EUR-Lex', url: `https://eur-lex.europa.eu/search.html?text=${encodeURIComponent(topic)}&lang=de` },
          ];
        }
        const translated = await translateItems(items, ['title'], env);
        return jsonResponse({ topic, items: translated });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── OpenSecrets — US-Wahlkampffinanzierung ──
    if (path === '/api/kaninchenbau/opensecrets' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      // OpenSecrets API braucht Key für Daten — wir geben statische Recherche-Links
      const items = [
        { id: 'os-1', name: `OpenSecrets: ${q}`, type: 'Suche', industry: '', amount: 0, year: new Date().getFullYear(), source: 'OpenSecrets', url: `https://www.opensecrets.org/search?q=${encodeURIComponent(q)}&cx=1` },
        { id: 'os-2', name: `FollowTheMoney: ${q}`, type: 'Suche', industry: '', amount: 0, year: new Date().getFullYear(), source: 'FollowTheMoney', url: `https://www.followthemoney.org/show-me?s=${encodeURIComponent(q)}` },
        { id: 'os-3', name: `FEC-Datenbank: ${q}`, type: 'Suche', industry: '', amount: 0, year: new Date().getFullYear(), source: 'FEC', url: `https://www.fec.gov/data/browse-data/?tab=bulk-data` },
      ];
      return jsonResponse({ topic: q, items });
    }

    // ── FEC — Federal Election Commission ──
    if (path === '/api/kaninchenbau/fec' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        // FEC API — Kandidaten-Suche (kein Key für basic)
        const r = await fetch(
          `https://api.open.fec.gov/v1/candidates/search/?q=${encodeURIComponent(q)}&per_page=8&api_key=DEMO_KEY`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        let items = [];
        if (r.ok) {
          const data = await r.json();
          items = (data?.results || []).slice(0, 8).map(c => ({
            id: c.candidate_id || '',
            name: c.name || '',
            party: c.party_full || '',
            office: c.office_full || '',
            state: c.state || '',
            cycles: c.election_years || [],
            url: `https://www.fec.gov/data/candidate/${c.candidate_id}/`,
          })).filter(c => c.name);
        }
        if (!items.length) {
          items = [{ id: 'fec-1', name: `FEC-Suche: ${q}`, party: '', office: '', state: '', cycles: [], url: `https://www.fec.gov/data/browse-data/?tab=candidates` }];
        }
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── EveryPolitician — globale Politiker-Datenbank ──
    if (path === '/api/kaninchenbau/everypolitician' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      // EveryPolitician ist GitHub-based, kein dynamisches Suche-API
      // Wir nutzen Wikidata SPARQL speziell für Politiker
      const q = getEnglishTopic(topic);
      try {
        const sparql = `
SELECT DISTINCT ?person ?personLabel ?countryLabel ?partyLabel ?positionLabel WHERE {
  ?person wdt:P31 wd:Q5.
  ?person wdt:P106 wd:Q82955.
  { ?person rdfs:label ?searchLabel. FILTER(CONTAINS(LCASE(STR(?searchLabel)), "${q.toLowerCase()}")) }
  UNION
  { ?person wdt:P102 ?party. ?party rdfs:label ?partyLabel2. FILTER(CONTAINS(LCASE(STR(?partyLabel2)), "${q.toLowerCase()}")) }
  OPTIONAL { ?person wdt:P27 ?country. }
  OPTIONAL { ?person wdt:P102 ?party. }
  OPTIONAL { ?person wdt:P39 ?position. }
  SERVICE wikibase:label { bd:serviceParam wikibase:language "de,en". }
}
LIMIT 15`;
        const r = await fetch(
          `https://query.wikidata.org/sparql?format=json&query=${encodeURIComponent(sparql)}`,
          { signal: AbortSignal.timeout(15000), headers: { 'Accept': 'application/sparql-results+json', 'User-Agent': 'WeltenbibliothekKaninchenbau/1.0' } }
        );
        if (!r.ok) return jsonResponse({ items: [] });
        const data = await r.json();
        const seen = new Set();
        const items = (data?.results?.bindings || [])
          .map(b => ({
            id: (b.person?.value || '').split('/').pop(),
            name: b.personLabel?.value || '',
            country: b.countryLabel?.value || '',
            party: b.partyLabel?.value || '',
            position: b.positionLabel?.value || '',
            url: b.person?.value || '',
          }))
          .filter(p => p.name && !/^Q\d+$/.test(p.name) && !seen.has(p.id) && seen.add(p.id))
          .slice(0, 12);
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── OC-Network — OpenCorporates Officer-Netzwerk ──
    if (path === '/api/kaninchenbau/oc-network' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      try {
        const r = await fetch(
          `https://api.opencorporates.com/v0.4/officers/search?q=${encodeURIComponent(q)}&per_page=8`,
          { signal: AbortSignal.timeout(12000), headers: { 'Accept': 'application/json' } }
        );
        if (!r.ok) return jsonResponse({ items: [] });
        const data = await r.json();
        const officers = (data?.results?.officers || []).slice(0, 8);
        const items = officers.map(o => {
          const off = o.officer || o;
          return {
            id: off.id || '',
            name: off.name || '',
            position: off.position || '',
            company: off.company?.name || '',
            jurisdiction: off.company?.jurisdiction_code || '',
            startDate: off.start_date || '',
            endDate: off.end_date || '',
            url: off.opencorporates_url || '',
          };
        }).filter(o => o.name);
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── CorpWatch — Unternehmens-Kritik und Compliance-Verletzungen ──
    if (path === '/api/kaninchenbau/corpwatch' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      // CorpWatch API ist veraltet — wir kombinieren mehrere Quellen
      try {
        const [goodJobsR, violarR] = await Promise.allSettled([
          fetch(`https://www.goodjobsfirst.org/violation-tracker-api?company=${encodeURIComponent(q)}&limit=6`, { signal: AbortSignal.timeout(8000) }).then(r => r.ok ? r.json() : null).catch(() => null),
          fetch(`https://api.violationtracker.goodjobsfirst.org/violations?company=${encodeURIComponent(q)}&limit=6`, { signal: AbortSignal.timeout(8000) }).then(r => r.ok ? r.json() : null).catch(() => null),
        ]);
        // Static Recherche-Links als Fallback
        const items = [
          { id: 'cw-1', name: `Violation Tracker: ${q}`, type: 'compliance', description: 'US-Unternehmensstrafen + Compliance-Verletzungen', penalty: 0, year: 0, source: 'Good Jobs First', url: `https://violationtracker.goodjobsfirst.org/?company_search=${encodeURIComponent(q)}` },
          { id: 'cw-2', name: `CorpWatch: ${q}`, type: 'compliance', description: 'Unternehmens-Accountability-Datenbank', penalty: 0, year: 0, source: 'CorpWatch', url: `https://www.corpwatch.org/search/node/${encodeURIComponent(q)}` },
          { id: 'cw-3', name: `OSHA Inspektionen: ${q}`, type: 'safety', description: 'Arbeitssicherheits-Verletzungen (USA)', penalty: 0, year: 0, source: 'OSHA', url: `https://www.osha.gov/pls/imis/establishment.html` },
        ];
        return jsonResponse({ topic: q, items });
      } catch (e) {
        return jsonResponse({ items: [], error: e.message });
      }
    }

    // ── WikiLeaks Direkt-Suche ──
    if (path === '/api/kaninchenbau/wikileaks' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const q = getEnglishTopic(topic);
      // WikiLeaks hat kein öffentliches API — statische Quellen + Archive.org
      try {
        const r = await fetch(
          `https://archive.org/advancedsearch.php?q=${encodeURIComponent(q)}+AND+(subject:WikiLeaks+OR+creator:WikiLeaks)&fl[]=identifier&fl[]=title&fl[]=date&fl[]=description&rows=5&output=json`,
          { signal: AbortSignal.timeout(10000) }
        );
        const data = r.ok ? await r.json() : null;
        const archiveItems = (data?.response?.docs || []).slice(0, 5).map(d => ({
          id: d.identifier || '',
          title: d.title || '',
          date: d.date?.slice(0, 10) || '',
          collection: 'WikiLeaks via Archive.org',
          snippet: (Array.isArray(d.description) ? d.description[0] : d.description || '').slice(0, 150),
          url: `https://archive.org/details/${d.identifier}`,
        })).filter(d => d.title);

        const staticItems = [
          { id: 'wl-1', title: `WikiLeaks-Suche: ${q}`, date: '', collection: 'WikiLeaks', snippet: 'Diplomatische Depeschen, Geheimdienstberichte, interne Firmen-E-Mails', url: `https://search.wikileaks.org/?q=${encodeURIComponent(q)}` },
          { id: 'wl-2', title: `WikiLeaks GI-Files: ${q}`, date: '', collection: 'WikiLeaks / Stratfor', snippet: 'Stratfor Global Intelligence E-Mails', url: `https://search.wikileaks.org/gifiles/?query=${encodeURIComponent(q)}` },
        ];
        const translated = await translateItems(archiveItems, ['title', 'snippet'], env);
        return jsonResponse({ topic: q, items: [...translated, ...staticItems] });
      } catch (e) {
        return jsonResponse({ items: [
          { id: 'wl-1', title: `WikiLeaks: ${q}`, date: '', collection: 'WikiLeaks', snippet: '', url: `https://search.wikileaks.org/?q=${encodeURIComponent(q)}` },
        ], error: e.message });
      }
    }

    // ── Verbesserte keypersons: Wikipedia-Fallback wenn Wikidata leer ──
    // (Bereits implementiert oben — hier zusätzlicher Wikipedia-Extract-Endpoint)
    if (path === '/api/kaninchenbau/keypersons-wiki' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      if (!topic) return errorResponse('topic fehlt', 400);
      const enTopic = getEnglishTopic(topic);
      try {
        // Wikipedia-Artikel holen + Personen-Mentions extrahieren
        const langs = ['de', 'en'];
        for (const lang of langs) {
          const q = lang === 'en' ? enTopic : normalizeTopicForSearch(topic);
          const linksUrl = `https://${lang}.wikipedia.org/w/api.php?action=query&titles=${encodeURIComponent(q)}&prop=links&pllimit=50&plnamespace=0&format=json&origin=*`;
          const lr = await fetch(linksUrl, { signal: AbortSignal.timeout(8000) }).catch(() => null);
          if (!lr?.ok) continue;
          const ld = await lr.json();
          const pages = Object.values(ld?.query?.pages || {});
          const links = pages[0]?.links || [];
          // Filter: nur Links die wie Personennamen aussehen (Großbuchstabe + kein ':')
          const personLinks = links
            .map(l => l.title)
            .filter(t => t && /^[A-ZÜÖÄ][a-züöäß]/.test(t) && !t.includes(':') && !t.includes('(') && t.split(' ').length >= 2)
            .slice(0, 15);
          if (personLinks.length >= 3) {
            const persons = personLinks.map((name, i) => ({
              id: `wiki-${i}`,
              name,
              description: `Erwähnt im Wikipedia-Artikel zu "${q}"`,
              role: 'Erwähnt',
              image: null,
              url: `https://${lang}.wikipedia.org/wiki/${encodeURIComponent(name)}`,
            }));
            return jsonResponse({ topic, lang, persons });
          }
        }
        return jsonResponse({ topic, persons: [] });
      } catch (e) {
        return jsonResponse({ persons: [], error: e.message });
      }
    }

    // ── Google Fact Check Tools (Worker-Proxy mit Server-Key) ──
    if (path === '/api/factcheck/search' && method === 'GET') {
      const q = url.searchParams.get('q');
      if (!q) return errorResponse('q fehlt', 400);

      // Verdict-Mapping: Englische Google-FactCheck-Verdicts → Deutsch
      const verdictDE = v => {
        if (!v) return v;
        const map = {
          'true': 'Wahr', 'mostly true': 'Größtenteils wahr',
          'half true': 'Halb wahr', 'mixture': 'Teils wahr / teils falsch',
          'mostly false': 'Größtenteils falsch', 'false': 'Falsch',
          'pants on fire': 'Nachweislich falsch', 'misleading': 'Irreführend',
          'unverified': 'Nicht verifiziert', 'unproven': 'Nicht bewiesen',
          'disputed': 'Umstritten', 'satire': 'Satire',
          'correct': 'Korrekt', 'incorrect': 'Falsch',
          'accurate': 'Zutreffend', 'inaccurate': 'Unzutreffend',
          'partially true': 'Teilweise wahr', 'partially false': 'Teilweise falsch',
          'missing context': 'Kontext fehlt', 'outdated': 'Veraltet',
          'no evidence': 'Kein Beleg', 'not credible': 'Nicht glaubwürdig',
          'unsupported': 'Nicht belegt', 'exaggerated': 'Übertrieben',
        };
        const key = v.toLowerCase().trim();
        return map[key] || v;
      };

      // Primär: Google FactCheck API (wenn Key vorhanden)
      if (env.GOOGLE_FACTCHECK_API_KEY) {
        try {
          const r = await fetch(
            `https://factchecktools.googleapis.com/v1alpha1/claims:search?query=${encodeURIComponent(q)}&pageSize=10&key=${env.GOOGLE_FACTCHECK_API_KEY}&languageCode=de`,
            { signal: AbortSignal.timeout(12000) }
          );
          if (r.ok) {
            const data = await r.json();
            // Verdicts auf Deutsch übersetzen
            const claims = (data.claims || []).map(c => ({
              ...c,
              claimReview: (c.claimReview || []).map(rv => ({
                ...rv,
                textualRating: verdictDE(rv.textualRating),
              })),
            }));
            return jsonResponse({ claims });
          }
        } catch (_) {}
      }

      // Fallback: Groq-basierte Faktenanalyse (kein Google-Key nötig)
      if (env.GROQ_API_KEY) {
        try {
          const prompt = `Du bist ein Faktenprüfer. Analysiere die folgende Suchanfrage auf bekannte Falschinformationen und Fakten auf Deutsch.
Suchanfrage: "${q}"

Antworte NUR als gültiges JSON-Array mit bis zu 5 Einträgen im Format:
[
  {
    "text": "Behauptung (kurz, konkret)",
    "claimant": "Quelle/Urheber oder 'Verbreitet in sozialen Medien'",
    "claimReview": [{"textualRating": "Wahr|Falsch|Irreführend|Umstritten|Teilweise wahr", "publisher": {"name": "KI-Analyse"}, "url": ""}]
  }
]
Falls keine konkreten Behauptungen bekannt sind, gib 1 allgemeinen Eintrag zum Thema zurück.`;

          const gr = await fetch('https://api.groq.com/openai/v1/chat/completions', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${env.GROQ_API_KEY}` },
            body: JSON.stringify({
              model: 'llama-3.3-70b-versatile',
              messages: [{ role: 'user', content: prompt }],
              max_tokens: 800,
              temperature: 0.2,
            }),
            signal: AbortSignal.timeout(20000),
          });
          if (gr.ok) {
            const gd = await gr.json();
            const raw = gd?.choices?.[0]?.message?.content?.trim() || '[]';
            const jsonStr = raw.replace(/^```json?\s*/i, '').replace(/\s*```$/, '');
            const claims = JSON.parse(jsonStr);
            if (Array.isArray(claims) && claims.length > 0) {
              return jsonResponse({ claims, source: 'groq_analysis' });
            }
          }
        } catch (_) {}
      }

      // Letzter Fallback: leere Liste → Client zeigt Directlinks
      return jsonResponse({ claims: [], fallback: true });
    }

    // ── OpenAlex — akademische Paper mit Übersetzung (DE) ──
    if (path === '/api/kaninchenbau/openalex' && method === 'GET') {
      const topic = url.searchParams.get('topic');
      const limit = parseInt(url.searchParams.get('limit') || '6', 10);
      if (!topic) return errorResponse('topic fehlt', 400);
      try {
        const r = await fetch(
          `https://api.openalex.org/works?search=${encodeURIComponent(topic)}&per_page=${limit}&sort=cited_by_count:desc`,
          { signal: AbortSignal.timeout(12000), headers: { 'User-Agent': 'WeltenbibliothekKaninchenbau/1.0 (mailto:dev@weltenbibliothek.app)' } }
        );
        if (!r.ok) return jsonResponse({ results: [] });
        const data = await r.json();
        const raw = (data.results || []).slice(0, limit).map(m => ({
          title: m.title || m.display_name || '',
          doi: (m.doi || '').replace('https://doi.org/', ''),
          authors: (m.authorships || []).slice(0, 4).map(a => a?.author?.display_name || '').filter(Boolean),
          year: m.publication_year || null,
          citations: m.cited_by_count || 0,
          url: m.doi || m.id || '',
          source: 'OpenAlex',
        }));
        const translated = await translateItems(raw, ['title'], env);
        return jsonResponse({ topic, results: translated });
      } catch (e) {
        return jsonResponse({ results: [], error: e.message });
      }
    }

    // ── Whisper Transcribe (Workers AI, kein API-Key) ──
    if (path === '/api/whisper/transcribe' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const buf = await request.arrayBuffer();
        if (buf.byteLength === 0) return errorResponse('audio fehlt', 400);
        if (buf.byteLength > 25 * 1024 * 1024) {
          return errorResponse('audio zu groß (max 25 MB)', 413);
        }
        const audio = [...new Uint8Array(buf)];
        const res = await env.AI.run('@cf/openai/whisper', { audio });
        return jsonResponse({
          text: res?.text || '',
          duration: res?.vtt ? null : undefined,
          word_count: res?.word_count,
        });
      } catch (e) {
        return errorResponse(`Whisper-Fehler: ${e.message}`);
      }
    }
    return NO_MATCH;
}
