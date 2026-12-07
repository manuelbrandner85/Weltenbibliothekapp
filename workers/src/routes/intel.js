import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { proxyToSupabase } from '../lib/supabase.js';
import { fetchSource, loadFeeds, parseIodaEvents, parseKpIndex, parseTagesschau } from '../lib/research.js';

// Newsrooms and associations with open feeds.
const LOBBY = /lobby|parteispende|großspende|nebeneinkünfte|karenzzeit|drehtür|interessenkonflikt|parteienfinanzierung|korruption/i;
const LEAKS = /whistleblow|hinweisgeber|leak|geheim|vertraulich|verschlusssache|enthüll|interne[nrs]? (dokument|papier|unterlage|e-mail)/i;
const NETZPOLITIK = { name: 'netzpolitik.org', url: 'https://netzpolitik.org/feed/' };
const CORRECTIV = { name: 'correctiv.org', url: 'https://correctiv.org/feed/' };
const FRAGDENSTAAT = { name: 'fragdenstaat.de', url: 'https://fragdenstaat.de/artikel/feed/' };
const FEEDS = {
  lobby: [
    { name: 'lobbycontrol.de', url: 'https://www.lobbycontrol.de/feed/' },
    ...[NETZPOLITIK, CORRECTIV, FRAGDENSTAAT].map((f) => ({ ...f, only: LOBBY })),
  ],
  leaks: [
    { name: 'icij.org', url: 'https://www.icij.org/feed/' },
    { name: 'whistleblower-net.de', url: 'https://whistleblower-net.de/feed/' },
    ...[NETZPOLITIK, CORRECTIV, FRAGDENSTAAT].map((f) => ({ ...f, only: LEAKS })),
  ],
};

// Names that the app sends, as German and English newsrooms write them.
const COUNTRY_NAMES = {
  Syria: 'Syrien', Yemen: 'Jemen', Ethiopia: 'Äthiopien', Palestine: 'Gaza',
  'Democratic Republic of Congo': 'Kongo', Afghanistan: 'Afghanistan', Russia: 'Russland', Libya: 'Libyen',
};

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleIntelRoutes(request, env, ctx, url, path, method) {

    // ── BIBLIOTHEK (AUFGABE 9B/9C) ──────────────────────────────────────────
    if (path === '/api/bibliothek/books' && method === 'GET') {
      const category = url.searchParams.get('category');
      const moduleCode = url.searchParams.get('module');
      const anonKey = env.SUPABASE_ANON_KEY || '';
      let supaPath = `/rest/v1/bibliothek_books?select=*&order=year.asc`;
      if (category) supaPath += `&category=eq.${encodeURIComponent(category)}`;
      if (moduleCode) supaPath += `&related_modules=cs.{${encodeURIComponent(moduleCode)}}`;
      return proxyToSupabase(request, env, supaPath, 'GET');
    }

    if (path.startsWith('/api/bibliothek/book/') && method === 'GET') {
      const bookId = path.split('/').pop();
      const supaPath = `/rest/v1/bibliothek_books?select=*&id=eq.${encodeURIComponent(bookId)}&limit=1`;
      return proxyToSupabase(request, env, supaPath, 'GET');

    }

    // ── R-X10: Konflikt-Datenbank (ACLED bevorzugt, GDELT als freier Fallback) ─
    // GET /api/intel/conflict?country=Ukraine&limit=50
    if (path === '/api/intel/conflict' && method === 'GET') {
      const country = url.searchParams.get('country') || '';
      const limit = Math.min(parseInt(url.searchParams.get('limit') || '50'), 100);

      // Premium path: ACLED (wenn Secrets gesetzt)
      if (env.ACLED_ACCESS_TOKEN && env.ACLED_EMAIL) {
        try {
          const params = new URLSearchParams({
            key: env.ACLED_ACCESS_TOKEN,
            email: env.ACLED_EMAIL,
            limit: String(limit),
            fields: 'event_date|event_type|sub_event_type|country|location|latitude|longitude|fatalities|notes',
            'order': 'event_date:desc',
          });
          if (country) params.set('country', country);
          const r = await fetch(`https://api.acleddata.com/acled/read?${params}`, {
            signal: AbortSignal.timeout(10000),
          });
          if (!r.ok) return jsonResponse({ error: `ACLED HTTP ${r.status}`, unavailable: true, events: [] });
          const data = await r.json();
          return jsonResponse({ events: data.data || [], count: data.count || 0 });
        } catch (e) {
          return errorResponse(`ACLED-Abfrage fehlgeschlagen: ${e.message}`, 502);
        }
      }

      // Without ACLED: news reports of the last weeks
      const classify = (title) => {
        const t = title.toLowerCase();
        if (/explos|bomb|rakete|missile|airstrike|luftangriff|drohne|drone/.test(t)) return 'Explosion/Remote violence';
        if (/(battle|fighting|war)|gefecht|kämpfe|krieg/.test(t)) return 'Battle';
        if (/protest|demonstr/.test(t)) return 'Protests';
        if (/riots?|unruhen|aufstand/.test(t)) return 'Riots';
        if (/attack|angriff|gewalt|violence|shooting|schüsse/.test(t)) return 'Violence against civilians';
        return 'Meldung';
      };
      const toEvent = (a) => ({
        event_type: classify(a.title),
        sub_event_type: a.domain,
        location: country || a.country || '',
        event_date: a.date,
        fatalities: 0,
        notes: a.title,
        url: a.url,
      });
      const name = COUNTRY_NAMES[country] || country;
      const escaped = [name, country, ...(country === 'Palestine' ? ['Westjordanland', 'Palästin'] : [])]
        .map((n) => n.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'));
      const only = country ? new RegExp(escaped.join('|'), 'i') : undefined;
      const answers = await Promise.allSettled([
        (async () => parseTagesschau(await fetchSource(
          `https://www.tagesschau.de/api2u/search/?searchText=${encodeURIComponent(name || 'Krieg')}&pageSize=30&resultPage=0`,
          { ttl: 900 },
        ), 1, 30).items)(),
        loadFeeds([
          { name: 'tagesschau.de', url: 'https://www.tagesschau.de/ausland/index~rss2.xml', only },
          { name: 'dw.com', url: 'https://rss.dw.com/rdf/rss-de-all', only },
          { name: 'news.un.org', url: 'https://news.un.org/feed/subscribe/en/news/topic/peace-and-security/feed/rss.xml', only },
        ]),
      ]);
      if (answers.every((a) => a.status === 'rejected')) {
        return jsonResponse({ events: [], count: 0, unavailable: true, error: answers[0].reason.message });
      }
      const seen = new Set();
      const events = answers.flatMap((a) => a.value || [])
        .filter((a) => !seen.has(a.title) && seen.add(a.title))
        .sort((a, b) => b.date.localeCompare(a.date))
        .slice(0, limit)
        .map(toEvent);
      return jsonResponse({ events, count: events.length, source: 'tagesschau, DW, UN News' });
    }

    // ── R-X11: Waldbrand-Satelliten (NASA FIRMS bevorzugt, EONET als freier Fallback)
    // GET /api/intel/wildfires?days=1&region=world
    if (path === '/api/intel/wildfires' && method === 'GET') {
      const days = Math.min(parseInt(url.searchParams.get('days') || '1'), 7);

      // Premium path: NASA FIRMS (wenn API-Key gesetzt)
      if (env.NASA_FIRMS_API_KEY) {
        const region = url.searchParams.get('region') || 'world';
        try {
          const csvUrl = `https://firms.modaps.eosdis.nasa.gov/api/area/csv/${env.NASA_FIRMS_API_KEY}/VIIRS_SNPP_NRT/${region}/${days}`;
          const r = await fetch(csvUrl, { signal: AbortSignal.timeout(12000) });
          if (!r.ok) return jsonResponse({ error: `FIRMS HTTP ${r.status}`, fires: [] });
          const text = await r.text();
          const lines = text.trim().split('\n');
          if (lines.length < 2) return jsonResponse({ fires: [], count: 0 });
          const headers = lines[0].split(',').map(h => h.trim());
          const fires = [];
          for (let i = 1; i < Math.min(lines.length, 301); i++) {
            const cols = lines[i].split(',');
            if (cols.length < headers.length) continue;
            const entry = {};
            headers.forEach((h, idx) => { entry[h] = cols[idx]?.trim() || ''; });
            fires.push(entry);
          }
          return jsonResponse({ fires, count: fires.length, totalRows: lines.length - 1 });
        } catch (e) {
          return errorResponse(`FIRMS-Abfrage fehlgeschlagen: ${e.message}`, 502);
        }
      }

      // Free fallback: NASA EONET (kein API-Key noetig, offizielle NASA-Events)
      try {
        const eonetDays = Math.max(days * 30, 30); // EONET nutzt Tage seit Beginn
        const r = await fetch(
          `https://eonet.gsfc.nasa.gov/api/v3/events?category=wildfires&status=open&limit=200&days=${eonetDays}`,
          { signal: AbortSignal.timeout(12000) }
        );
        if (!r.ok) return jsonResponse({ fires: [], count: 0 });
        const data = await r.json();
        const fires = (data.events || []).flatMap(ev => {
          // EONET events can have multiple geometry points (track); use the latest
          const geoms = ev.geometry || [];
          const geom = geoms[geoms.length - 1] || {};
          const coords = geom.coordinates || [0, 0];
          return [{
            latitude: String(coords[1] || 0),
            longitude: String(coords[0] || 0),
            frp: '120',  // EONET hat kein FRP; Median-Wert als Platzhalter
            acq_date: (geom.date || new Date().toISOString()).slice(0, 10),
            acq_time: '0000',
            country_id: '',
            confidence: 'n',
            title: ev.title || '',
          }];
        });
        return jsonResponse({ fires, count: fires.length, totalRows: fires.length, source: 'NASA EONET' });
      } catch (e) {
        return jsonResponse({ fires: [], count: 0, error: `EONET: ${e.message}` });
      }
    }

    // ── R-X12: Luftqualitaet (OpenAQ v3 bevorzugt, v2 als freier Fallback) ────
    // GET /api/intel/airquality?city=Berlin&limit=20
    if (path === '/api/intel/airquality' && method === 'GET') {
      const city = url.searchParams.get('city') || '';
      const limit = Math.min(parseInt(url.searchParams.get('limit') || '20'), 100);

      // Premium path: OpenAQ v3 (wenn API-Key gesetzt)
      if (env.OPENAQ_API_KEY) {
        try {
          const params = new URLSearchParams({ limit: String(limit), order_by: 'lastUpdated', sort_order: 'desc' });
          if (city) params.set('city', city);
          const r = await fetch(`https://api.openaq.org/v3/locations?${params}`, {
            headers: { 'X-API-Key': env.OPENAQ_API_KEY },
            signal: AbortSignal.timeout(10000),
          });
          if (!r.ok) return jsonResponse({ error: `OpenAQ HTTP ${r.status}`, results: [] });
          const data = await r.json();
          const results = (data.results || []).map(loc => ({
            id: loc.id,
            name: loc.name,
            city: loc.locality || loc.city || '',
            country: loc.country?.code || '',
            lat: loc.coordinates?.latitude,
            lon: loc.coordinates?.longitude,
            lastUpdated: loc.datetimeLast?.local || loc.lastUpdated || '',
            sensors: (loc.sensors || []).map(s => ({
              name: s.name,
              parameter: s.parameter?.name || '',
              unit: s.parameter?.units || '',
            })),
          }));
          return jsonResponse({ results, count: results.length });
        } catch (e) {
          return errorResponse(`OpenAQ-Abfrage fehlgeschlagen: ${e.message}`, 502);
        }
      }

      // Free fallback: OpenAQ v2 (kein API-Key noetig)
      try {
        const params = new URLSearchParams({
          limit: String(limit),
          order_by: 'lastUpdated',
          sort: 'desc',
        });
        if (city) params.set('city', city);
        const r = await fetch(`https://api.openaq.org/v2/latest?${params}`, {
          headers: { 'Accept': 'application/json' },
          signal: AbortSignal.timeout(10000),
        });
        if (!r.ok) return jsonResponse({ results: [], error: `OpenAQ v2 HTTP ${r.status}` });
        const data = await r.json();
        const results = (data.results || []).map(loc => ({
          id: loc.id || 0,
          name: loc.location || loc.name || '',
          city: loc.city || '',
          country: loc.country || '',
          lat: loc.coordinates?.latitude,
          lon: loc.coordinates?.longitude,
          lastUpdated: loc.lastUpdated || '',
          sensors: (loc.parameters || []).map(p => ({
            name: p.parameter || '',
            parameter: p.parameter || '',
            unit: p.unit || '',
          })),
        }));
        return jsonResponse({ results, count: results.length, source: 'OpenAQ v2' });
      } catch (e) {
        return jsonResponse({ results: [], error: `OpenAQ v2: ${e.message}` });
      }
    }

    // ── R-X13: Internet-Ausfaelle (CF Radar bevorzugt, IODA als freier Fallback)
    // GET /api/intel/outages?limit=20
    if (path === '/api/intel/outages' && method === 'GET') {
      const limit = Math.min(parseInt(url.searchParams.get('limit') || '20'), 100);

      // Premium path: Cloudflare Radar (wenn Token gesetzt)
      if (env.CLOUDFLARE_RADAR_API_TOKEN) {
        try {
          const params = new URLSearchParams({ limit: String(limit), format: 'json' });
          const r = await fetch(`https://api.cloudflare.com/client/v4/radar/annotations/outages?${params}`, {
            headers: {
              'Authorization': `Bearer ${env.CLOUDFLARE_RADAR_API_TOKEN}`,
              'Content-Type': 'application/json',
            },
            signal: AbortSignal.timeout(10000),
          });
          if (!r.ok) return jsonResponse({ error: `CF Radar HTTP ${r.status}`, unavailable: true, outages: [] });
          const data = await r.json();
          const outages = (data.result?.annotations || []).map(a => ({
            id: a.id,
            asn: a.asn,
            asnName: a.asnName || '',
            location: a.locationName || '',
            country: a.countryCode || '',
            startDate: a.startDate || '',
            endDate: a.endDate || '',
            description: a.description || '',
            scope: a.scope || '',
            eventType: a.eventType || '',
          }));
          return jsonResponse({ outages, count: outages.length });
        } catch (e) {
          return errorResponse(`CF-Radar-Abfrage fehlgeschlagen: ${e.message}`, 502);
        }
      }

      // Free fallback: IODA (Internet Outage Detection and Analysis, Georgia Tech)
      try {
        // Full hours keep the address stable, so that the answer can be cached.
        const until = Math.floor(Date.now() / 3600000) * 3600;
        const d = await fetchSource(
          `https://api.ioda.inetintel.cc.gatech.edu/v2/outages/events?entityType=country&from=${until - 7 * 86400}&until=${until}&limit=${limit}`,
          { timeout: 25000, ttl: 3600 },
        );
        const outages = parseIodaEvents(d);
        return jsonResponse({ outages, count: outages.length, source: 'IODA, Georgia Tech' });
      } catch (e) {
        return jsonResponse({ outages: [], count: 0, unavailable: true, error: `IODA: ${e.message}` });
      }
    }

    // ═══════════════════════════════════════════════════════════════════════
    // R-WELT: Key-freie Welt-Werkzeuge (alle ohne API-Key, offene Datenquellen)
    // Einheitliche Antwort: { items: [...], count, source }
    // ═══════════════════════════════════════════════════════════════════════

    // ── MATERIE: Erdbeben-Radar (USGS, kein Key) ─────────────────────────────
    // GET /api/intel/earthquakes?min=2.5
    if (path === '/api/intel/earthquakes' && method === 'GET') {
      const min = url.searchParams.get('min') || '2.5';
      const feed = ['1.0', '2.5', '4.5', 'significant'].includes(min) ? min : '2.5';
      try {
        const r = await fetch(
          `https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/${feed}_day.geojson`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const items = (data.features || []).slice(0, 120).map(f => {
          const p = f.properties || {};
          const c = (f.geometry && f.geometry.coordinates) || [0, 0, 0];
          return {
            title: p.place || 'Unbekannter Ort',
            mag: p.mag,
            time: p.time ? new Date(p.time).toISOString() : '',
            lat: c[1], lon: c[0], depth: c[2],
            tsunami: p.tsunami === 1,
            url: p.url || '',
          };
        });
        return jsonResponse({ items, count: items.length, source: 'USGS' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `USGS: ${e.message}` });
      }
    }

    // ── MATERIE: Asteroiden-Anflug (JPL SSD Close-Approach, kein Key) ─────────
    // GET /api/intel/asteroids
    if (path === '/api/intel/asteroids' && method === 'GET') {
      try {
        const r = await fetch(
          'https://ssd-api.jpl.nasa.gov/cad.api?date-min=now&date-max=%2B60&dist-max=0.05&sort=date',
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const fields = data.fields || [];
        const idx = (n) => fields.indexOf(n);
        const iDes = idx('des'), iCd = idx('cd'), iDist = idx('dist'),
          iV = idx('v_rel'), iH = idx('h');
        const items = (data.data || []).slice(0, 80).map(row => {
          const distAu = parseFloat(row[iDist] || '0');
          return {
            name: row[iDes] || '?',
            date: row[iCd] || '',
            distLd: +(distAu * 389.17).toFixed(2), // Mond-Distanzen
            distKm: Math.round(distAu * 149597871),
            vRel: +(parseFloat(row[iV] || '0')).toFixed(1),
            h: parseFloat(row[iH] || '0'), // absolute Helligkeit ~ Groesse
          };
        });
        return jsonResponse({ items, count: items.length, source: 'NASA/JPL SSD' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `JPL: ${e.message}` });
      }
    }

    // ── MATERIE: Vulkan-Aktivitaet (NASA EONET, kein Key) ────────────────────
    // GET /api/intel/volcanoes
    if (path === '/api/intel/volcanoes' && method === 'GET') {
      try {
        const r = await fetch(
          'https://eonet.gsfc.nasa.gov/api/v3/events?category=volcanoes&status=open&limit=100',
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const items = (data.events || []).map(ev => {
          const g = (ev.geometry || [])[((ev.geometry || []).length - 1)] || {};
          const c = g.coordinates || [0, 0];
          return {
            title: ev.title || 'Vulkan',
            date: (g.date || '').slice(0, 10),
            lat: c[1], lon: c[0],
            link: (ev.sources && ev.sources[0] && ev.sources[0].url) || ev.link || '',
          };
        });
        return jsonResponse({ items, count: items.length, source: 'NASA EONET' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `EONET: ${e.message}` });
      }
    }

    // ── MATERIE+ENERGIE: Weltraumwetter / Geomagnetik (NOAA SWPC, kein Key) ───
    // GET /api/intel/spaceweather
    if (path === '/api/intel/spaceweather' && method === 'GET') {
      try {
        const r = await fetch(
          'https://services.swpc.noaa.gov/products/noaa-planetary-k-index.json',
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) throw new Error(`HTTP ${r.status}`);
        const items = parseKpIndex(await r.json());
        if (!items.length) throw new Error('ohne Messwerte');
        return jsonResponse({ items, count: items.length, source: 'NOAA SWPC' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, unavailable: true, error: `SWPC: ${e.message}` });
      }
    }

    // ── ENERGIE: Mondphasen (FarmSense, kein Key) ────────────────────────────
    // GET /api/intel/moon
    if (path === '/api/intel/moon' && method === 'GET') {
      try {
        const now = Math.floor(Date.now() / 1000);
        const ds = [];
        for (let i = 0; i < 8; i++) ds.push(`d=${now + i * 86400}`);
        const r = await fetch(
          `https://api.farmsense.net/v1/moonphases/?${ds.join('&')}`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const phaseDe = {
          'New Moon': 'Neumond', 'Waxing Crescent': 'Zunehmende Sichel',
          'First Quarter': 'Erstes Viertel', 'Waxing Gibbous': 'Zunehmender Mond',
          'Full Moon': 'Vollmond', 'Waning Gibbous': 'Abnehmender Mond',
          'Last Quarter': 'Letztes Viertel', 'Waning Crescent': 'Abnehmende Sichel',
          '3rd Quarter': 'Letztes Viertel',
        };
        const items = (Array.isArray(data) ? data : []).map((m, i) => ({
          date: new Date((now + i * 86400) * 1000).toISOString().slice(0, 10),
          phase: phaseDe[m.Phase] || m.Phase || '',
          illumination: Math.round((parseFloat(m.Illumination || '0')) * 100),
          age: Math.round(parseFloat(m.Age || '0')),
          name: (m.Moon && m.Moon[0]) || '',
        }));
        return jsonResponse({ items, count: items.length, source: 'FarmSense' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `Moon: ${e.message}` });
      }
    }

    // ── ENERGIE: Tages-Mantra / Zitate (ZenQuotes, kein Key) ─────────────────
    // GET /api/intel/mantra
    if (path === '/api/intel/mantra' && method === 'GET') {
      try {
        const r = await fetch('https://zenquotes.io/api/quotes', {
          signal: AbortSignal.timeout(10000),
        });
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const items = (Array.isArray(data) ? data : []).slice(0, 20).map(q => ({
          quote: q.q || '',
          author: q.a || 'Unbekannt',
        })).filter(x => x.quote);
        return jsonResponse({ items, count: items.length, source: 'ZenQuotes' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `Mantra: ${e.message}` });
      }
    }

    // ── VORHANG: Lobby-Radar und Leaks-Suche (offene Feeds, kein Key) ────────
    // GET /api/intel/lobby, GET /api/intel/leaks
    if ((path === '/api/intel/lobby' || path === '/api/intel/leaks') && method === 'GET') {
      try {
        const items = await loadFeeds(FEEDS[path.split('/').pop()]);
        return jsonResponse({ items, count: items.length, source: [...new Set(items.map((i) => i.domain))].join(', ') });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, unavailable: true, error: `Feeds: ${e.message}` });
      }
    }

    // ── URSPRUNG: Artenvielfalt (GBIF, kein Key) ─────────────────────────────
    // GET /api/intel/species?q=
    if (path === '/api/intel/species' && method === 'GET') {
      const q = url.searchParams.get('q') || '';
      try {
        const params = new URLSearchParams({
          limit: '50', mediaType: 'StillImage',
        });
        if (q) params.set('q', q);
        const r = await fetch(`https://api.gbif.org/v1/occurrence/search?${params}`, {
          signal: AbortSignal.timeout(10000),
        });
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const seen = new Set();
        const items = [];
        for (const o of (data.results || [])) {
          const name = o.species || o.scientificName || '';
          if (!name || seen.has(name)) continue;
          seen.add(name);
          const media = (o.media || [])[0] || {};
          items.push({
            species: name,
            sciName: o.scientificName || '',
            kingdom: o.kingdom || '',
            country: o.country || '',
            date: (o.eventDate || '').slice(0, 10),
            img: media.identifier || '',
          });
          if (items.length >= 40) break;
        }
        return jsonResponse({ items, count: items.length, source: 'GBIF' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `GBIF: ${e.message}` });
      }
    }

    // ── URSPRUNG: Sternenhimmel heute (visibleplanets.dev, kein Key) ──────────
    // GET /api/intel/starsky?lat=51&lon=10
    if (path === '/api/intel/starsky' && method === 'GET') {
      const lat = url.searchParams.get('lat') || '51.16';
      const lon = url.searchParams.get('lon') || '10.45';
      try {
        const r = await fetch(
          `https://api.visibleplanets.dev/v3?latitude=${lat}&longitude=${lon}`,
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const items = (data.data || []).map(p => ({
          name: p.name || '',
          constellation: p.constellation || '',
          altitude: typeof p.altitude === 'number' ? +p.altitude.toFixed(1) : null,
          azimuth: typeof p.azimuth === 'number' ? +p.azimuth.toFixed(0) : null,
          magnitude: p.magnitude,
          nakedEye: p.nakedEyeObject === true,
        }));
        return jsonResponse({ items, count: items.length, source: 'visibleplanets.dev' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `Sky: ${e.message}` });
      }
    }

    // ── URSPRUNG: Naturphaenomene weltweit (NASA EONET, kein Key) ─────────────
    // GET /api/intel/naturevents
    if (path === '/api/intel/naturevents' && method === 'GET') {
      try {
        const r = await fetch(
          'https://eonet.gsfc.nasa.gov/api/v3/events?status=open&limit=100',
          { signal: AbortSignal.timeout(10000) }
        );
        if (!r.ok) return jsonResponse({ items: [], count: 0 });
        const data = await r.json();
        const catDe = {
          'Severe Storms': 'Schwerer Sturm', 'Sea and Lake Ice': 'Meer-/See-Eis',
          'Drought': 'Duerre', 'Floods': 'Ueberschwemmung', 'Earthquakes': 'Erdbeben',
          'Landslides': 'Erdrutsch', 'Snow': 'Schnee', 'Dust and Haze': 'Staub/Dunst',
          'Water Color': 'Wasserfaerbung', 'Temperature Extremes': 'Temperatur-Extrem',
          'Manmade': 'Menschgemacht', 'Wildfires': 'Waldbrand', 'Volcanoes': 'Vulkan',
        };
        const items = (data.events || [])
          .filter(ev => !(ev.categories || []).some(c => c.title === 'Wildfires'))
          .map(ev => {
            const g = (ev.geometry || [])[((ev.geometry || []).length - 1)] || {};
            const c = g.coordinates || [0, 0];
            const cat = (ev.categories || [])[0] || {};
            return {
              title: ev.title || '',
              category: catDe[cat.title] || cat.title || 'Ereignis',
              date: (g.date || '').slice(0, 10),
              lat: c[1], lon: c[0],
            };
          });
        return jsonResponse({ items, count: items.length, source: 'NASA EONET' });
      } catch (e) {
        return jsonResponse({ items: [], count: 0, error: `EONET: ${e.message}` });
      }
    }
    return NO_MATCH;
}
