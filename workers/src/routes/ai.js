import { aiText, runWorkersAiVision } from '../lib/ai.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleAiRoutes(request, env, ctx, url, path, method) {

    // ── Knowledge-Graph Auto-Connect (L4) ─────────────────────
    // POST /api/knowledge/connect-suggest  { nodes: [{id, label, description?}, ...] }
    // Schlägt sinnvolle Verbindungen zwischen vorhandenen Knoten vor.
    if (path === '/api/knowledge/connect-suggest' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { nodes } = await request.json();
        if (!Array.isArray(nodes) || nodes.length < 2) {
          return errorResponse('Mindestens 2 Knoten erforderlich', 400);
        }
        const list = nodes
          .slice(0, 30)
          .map((n) => `- ${n.id}: ${n.label || ''}${n.description ? ' — ' + n.description.substring(0, 120) : ''}`)
          .join('\n');
        const systemPrompt = 'Du erkennst nicht-triviale Verbindungen zwischen Wissens-Knoten. Antworte AUSSCHLIESSLICH als JSON-Array mit Objekten {"from": "<id>", "to": "<id>", "reason": "<kurzer Grund>"}, maximal 8 Verbindungen, keine Erklärungen drumherum.';
        const userMsg = `Knoten:\n${list}\n\nWelche Verbindungen siehst du?`;
        const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
          messages: [
            { role: 'system', content: systemPrompt },
            { role: 'user', content: userMsg },
          ],
          max_tokens: 500,
        });
        const raw = (res?.response || '').trim();
        let suggestions = [];
        try {
          const m = raw.match(/\[[\s\S]*\]/);
          if (m) {
            const arr = JSON.parse(m[0]);
            suggestions = arr
              .filter((s) => s && s.from && s.to && s.from !== s.to)
              .slice(0, 8);
          }
        } catch (_) { /* empty fallback */ }
        return jsonResponse({ suggestions, model: 'llama-3.1-8b-instruct' });
      } catch (e) {
        return errorResponse(`Connect-Suggest fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Crystal-Identifier via Workers AI Vision (H4) ─────────
    // POST /api/crystal/identify  { imageBase64 } → { name, confidence, properties }
    if (path === '/api/crystal/identify' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { imageBase64 } = await request.json();
        if (!imageBase64) return errorResponse('imageBase64 fehlt', 400);
        const raw = (await runWorkersAiVision(
          env,
          String(imageBase64).replace(/^data:[^,]*,/, ''),
          'image/jpeg',
          'You see a crystal or gemstone. Identify it. Reply ONLY in this JSON format with no extra prose: {"name": "...", "confidence": 0.0-1.0, "properties": ["...", "..."]}. The name and properties must be in German (e.g. "Amethyst", "Rosenquarz").',
          300,
        )).trim();
        let parsed = { name: 'Unbekannt', confidence: 0, properties: [] };
        try {
          const m = raw.match(/\{[\s\S]*\}/);
          if (m) parsed = JSON.parse(m[0]);
        } catch (_) {
          parsed = { name: raw.substring(0, 60), confidence: 0.3, properties: [] };
        }
        return jsonResponse({ ...parsed, model: 'gemma-4-26b' });
      } catch (e) {
        return errorResponse(`Crystal-Vision fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Spirit: Combo-Synthese aus mehreren Tool-Ergebnissen (G2) ──
    // POST /api/spirit/synthesize  { readings: [{tool, summary}, ...] }
    if (path === '/api/spirit/synthesize' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { readings } = await request.json();
        if (!Array.isArray(readings) || readings.length === 0) {
          return errorResponse('readings fehlen', 400);
        }
        const text = readings
          .filter((r) => r && r.tool && r.summary)
          .map((r) => `[${r.tool}] ${r.summary}`)
          .join('\n');
        const systemPrompt = 'Du bist ein erfahrener spiritueller Mentor und Synthesizer. Aus mehreren Tool-Ergebnissen erkennst du das übergreifende Thema, die zentrale Lebensaufgabe und einen konkreten nächsten Schritt für die Person. Antworte auf Deutsch, maximal 4 Absätze, warmherzig aber präzise.';
        const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
          messages: [
            { role: 'system', content: systemPrompt },
            { role: 'user', content: `Hier sind meine letzten Readings:\n\n${text}\n\nWas sagen sie zusammen?` },
          ],
          max_tokens: 600,
        });
        return jsonResponse({
          synthesis: (res?.response || '').trim(),
          model: 'llama-3.1-8b-instruct',
        });
      } catch (e) {
        return errorResponse(`Synthese fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Spirit TTS via Workers AI (G3) ────────────────────────
    // POST /api/spirit/tts  { text, voice }
    // Workers AI MeloTTS: @cf/myshell-ai/melotts
    if (path === '/api/spirit/tts' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { text, voice } = await request.json();
        if (!text) return errorResponse('text fehlt', 400);
        const clamped = String(text).substring(0, 1500);
        // MeloTTS was retired (2026-11-20); Workers AI only offers EN/ES
        // voices now, so German text is left to the on-device TTS.
        if (!(voice || '').toLowerCase().startsWith('en')) {
          return errorResponse('Server-Sprachausgabe nur fuer Englisch verfuegbar', 501, 'tts_lang_unsupported');
        }
        const res = await env.AI.run('@cf/deepgram/aura-2-en', {
          text: clamped,
          encoding: 'mp3',
        });
        let b64 = null;
        if (res && typeof res.audio === 'string') {
          b64 = res.audio;
        } else if (res) {
          const raw = res.audio ?? res;
          const bytes = raw instanceof ReadableStream
            ? new Uint8Array(await new Response(raw).arrayBuffer())
            : new Uint8Array(raw);
          let bin = '';
          for (let i = 0; i < bytes.length; i += 0x8000) {
            bin += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
          }
          b64 = btoa(bin);
        }
        const audioUrl = b64 ? `data:audio/mpeg;base64,${b64}` : null;
        return jsonResponse({ audioUrl, model: 'aura-2-en' });
      } catch (e) {
        return errorResponse(`TTS fehlgeschlagen: ${e.message}`);
      }
    }

    // ── OSINT-Proxy (D3 Privacy-Mode) ─────────────────────────
    // GET /api/osint/proxy?url=<encoded>
    // Leitet eine GET-Anfrage mit anonymisiertem User-Agent weiter und
    // entfernt Referrer. Cookies werden NICHT durchgereicht. Nur
    // HTTPS-Targets. Response-Body wird transparent zurückgegeben.
    if (path === '/api/osint/proxy' && method === 'GET') {
      try {
        const target = url.searchParams.get('url');
        if (!target) return errorResponse('url-Parameter fehlt', 400);
        let parsed;
        try { parsed = new URL(target); } catch (_) {
          return errorResponse('Ungültige URL', 400);
        }
        if (parsed.protocol !== 'https:') {
          return errorResponse('Nur HTTPS erlaubt', 400);
        }
        // Block-List für lokale Subnets / Cloud-Metadaten:
        const host = parsed.hostname;
        const blocked = [
          '127.0.0.1', '0.0.0.0', '169.254.169.254', 'localhost',
        ];
        if (blocked.includes(host) || host.startsWith('192.168.')
            || host.startsWith('10.') || host.startsWith('172.16.')) {
          return errorResponse('Privates Netz nicht erlaubt', 403);
        }
        const res = await fetch(parsed.toString(), {
          headers: {
            'User-Agent': 'Mozilla/5.0 (Anonymous; OSINT-Proxy)',
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'Accept-Language': 'de-DE,de;q=0.9,en;q=0.8',
          },
          cf: { cacheTtl: 30, cacheEverything: false },
          redirect: 'follow',
        });
        const body = await res.text();
        return new Response(body, {
          status: res.status,
          headers: {
            'Content-Type': res.headers.get('content-type') || 'text/plain',
            'X-Proxy': 'wb-osint',
            'Access-Control-Allow-Origin': '*',
          },
        });
      } catch (e) {
        return errorResponse(`Proxy-Fehler: ${e.message}`, 502);
      }
    }

    // ── Workers AI: Tag-Vorschläge für Research-Texte (C4) ──
    // POST /api/ai/tags  { text, limit }  →  { tags: [{ tag, confidence }] }
    if (path === '/api/ai/tags' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { text, limit } = await request.json();
        if (!text) return errorResponse('text fehlt', 400);
        const max = Math.min(parseInt(limit || 8, 10) || 8, 20);
        const systemPrompt = 'Du extrahierst die wichtigsten Schlagworte (Substantive, Eigennamen, Themen) aus deutschsprachigen Recherche-Texten. Antworte AUSSCHLIESSLICH als JSON-Array von Strings, sortiert nach Wichtigkeit, lowercase, ohne Erklärungen.';
        const userMsg = `Extrahiere max ${max} Tags aus diesem Text:\n\n${text.substring(0, 4000)}`;
        const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
          messages: [
            { role: 'system', content: systemPrompt },
            { role: 'user', content: userMsg },
          ],
          max_tokens: 200,
        });
        const raw = (res?.response || '').trim();
        let tags = [];
        try {
          // Llama gibt oft ```json\n[...]\n``` zurück — säubern.
          const jsonMatch = raw.match(/\[[\s\S]*\]/);
          const arr = jsonMatch ? JSON.parse(jsonMatch[0]) : [];
          tags = arr
            .filter((t) => typeof t === 'string' && t.length > 1 && t.length < 40)
            .slice(0, max)
            .map((tag, i) => ({
              tag: tag.toLowerCase().trim(),
              confidence: parseFloat((1 - i / (max * 2)).toFixed(2)),
            }));
        } catch (_) { /* fall through with empty tags */ }
        return jsonResponse({ tags, model: 'llama-3.1-8b-instruct' });
      } catch (e) {
        return errorResponse(`Tag-Extraktion fehlgeschlagen: ${e.message}`);
      }
    }

    // ── Workers AI: Freie Frage per Llama (kein API-Key nötig) ──
    if (path === '/api/ai/ask' && method === 'POST') {
      if (!env.AI) return errorResponse('Workers AI nicht konfiguriert', 503);
      try {
        const { question, system, max_tokens } = await request.json();
        if (!question) return errorResponse('question fehlt', 400);
        const systemPrompt = system ||
          'Du bist ein hilfreicher Assistent der Weltenbibliothek. Antworte präzise auf Deutsch.';
        const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
          messages: [
            { role: 'system', content: systemPrompt },
            { role: 'user', content: question },
          ],
          max_tokens: Math.min(max_tokens || 400, 800),
        });
        return jsonResponse({ answer: res?.response || '', model: 'llama-3.1-8b-instruct' });
      } catch (e) {
        return errorResponse(`Workers AI Fehler: ${e.message}`);
      }
    }

    // ══════════════════════════════════════════════════════════
    // KANINCHENBAU OSINT / AI ENDPUNKTE
    // ══════════════════════════════════════════════════════════

    // ── Virgil-Chat: Groq Llama 3 70B (falls Key vorhanden) ──
    if (path === '/api/virgil/chat' && method === 'POST') {
      try {
        const body = await request.json();
        const messages = Array.isArray(body.messages) ? body.messages : [];
        const maxTokens = Math.min(body.max_tokens || 700, 1500);

        // A4 (2026-06-07): RAG-Kontext. Der Client kann `context` (Zusammen-
        // fassung der geladenen Recherche-Karten) + `topic` mitschicken.
        // Virgil beantwortet Fragen dann AUF BASIS dieser Daten statt generisch.
        const topic = (body.topic || '').toString().trim();
        const context = (body.context || '').toString().slice(0, 8000);

        let system = body.system || 'Du bist VIRGIL, ein investigativer KI-Begleiter der Weltenbibliothek. Antworte auf Deutsch, knapp, praezise und sachlich.';
        if (context) {
          system += `\n\nDir liegen aktuelle Recherche-Daten${topic ? ` zum Thema "${topic}"` : ''} vor. ` +
            'Beziehe deine Antwort primaer auf diese Daten. Wenn etwas nicht in den Daten steht, sage das offen statt zu spekulieren. ' +
            'Nenne bei konkreten Aussagen die jeweilige Quelle/Karte.\n\n--- RECHERCHE-DATEN ---\n' + context + '\n--- ENDE DATEN ---';
        }

        // Konversation zu einem User-Prompt verflachen (aiText nimmt 1 User-Msg).
        let userMsg;
        if (messages.length <= 1) {
          userMsg = (messages[0]?.content || '').toString();
        } else {
          userMsg = messages
            .map((m) => `${m.role === 'assistant' ? 'VIRGIL' : 'NUTZER'}: ${m.content}`)
            .join('\n') + '\n\nVIRGIL:';
        }
        if (!userMsg.trim()) return errorResponse('Keine Nachricht', 400);

        // 5-Quellen-Kette (Groq -> Gemini -> OpenRouter -> Workers-AI).
        const answer = await aiText(env, system, userMsg, maxTokens);
        return jsonResponse({ answer, model: 'multi-source-chain' });
      } catch (e) {
        return errorResponse(`Virgil-Chat-Fehler: ${e.message}`);
      }
    }

    // ── Sherlock-Lite: Username in 25 populären Netzwerken prüfen ──
    if (path === '/api/sherlock/check' && method === 'POST') {
      try {
        const { username } = await request.json();
        if (!username || !/^[a-zA-Z0-9._-]{2,30}$/.test(username)) {
          return errorResponse('Ungültiger Username', 400);
        }
        const u = encodeURIComponent(username);
        const sites = [
          { name: 'GitHub', url: `https://github.com/${u}`, check: 'status' },
          { name: 'Twitter/X', url: `https://twitter.com/${u}`, check: 'status' },
          { name: 'Instagram', url: `https://www.instagram.com/${u}/`, check: 'status' },
          { name: 'TikTok', url: `https://www.tiktok.com/@${u}`, check: 'status' },
          { name: 'YouTube', url: `https://www.youtube.com/@${u}`, check: 'status' },
          { name: 'Reddit', url: `https://www.reddit.com/user/${u}`, check: 'status' },
          { name: 'Mastodon (mastodon.social)', url: `https://mastodon.social/@${u}`, check: 'status' },
          { name: 'Telegram', url: `https://t.me/${u}`, check: 'status' },
          { name: 'Twitch', url: `https://www.twitch.tv/${u}`, check: 'status' },
          { name: 'Medium', url: `https://medium.com/@${u}`, check: 'status' },
          { name: 'Substack', url: `https://${u}.substack.com`, check: 'status' },
          { name: 'Patreon', url: `https://www.patreon.com/${u}`, check: 'status' },
          { name: 'Pinterest', url: `https://www.pinterest.com/${u}`, check: 'status' },
          { name: 'SoundCloud', url: `https://soundcloud.com/${u}`, check: 'status' },
          { name: 'GitLab', url: `https://gitlab.com/${u}`, check: 'status' },
          { name: 'Bitbucket', url: `https://bitbucket.org/${u}`, check: 'status' },
          { name: 'StackOverflow', url: `https://stackoverflow.com/users/${u}`, check: 'status' },
          { name: 'Steam', url: `https://steamcommunity.com/id/${u}`, check: 'status' },
          { name: 'Vimeo', url: `https://vimeo.com/${u}`, check: 'status' },
          { name: 'DEV.to', url: `https://dev.to/${u}`, check: 'status' },
          { name: 'HackerNews', url: `https://news.ycombinator.com/user?id=${u}`, check: 'status' },
          { name: 'Linktree', url: `https://linktr.ee/${u}`, check: 'status' },
          { name: 'BlueSky', url: `https://bsky.app/profile/${u}.bsky.social`, check: 'status' },
          { name: 'Threads', url: `https://www.threads.net/@${u}`, check: 'status' },
          { name: 'OnlyFans', url: `https://onlyfans.com/${u}`, check: 'status' },
        ];

        const results = await Promise.all(sites.map(async (s) => {
          try {
            const r = await fetch(s.url, {
              method: 'HEAD',
              redirect: 'manual',
              signal: AbortSignal.timeout(4000),
              headers: { 'User-Agent': 'Mozilla/5.0 WeltenbibliothekKaninchenbau/1.0' },
            });
            return { name: s.name, url: s.url, status: r.status, found: r.status >= 200 && r.status < 400 };
          } catch (e) {
            return { name: s.name, url: s.url, status: 0, found: false, error: e.message };
          }
        }));

        return jsonResponse({
          username,
          checked: results.length,
          found: results.filter(r => r.found).length,
          results,
        });
      } catch (e) {
        return errorResponse(`Sherlock-Fehler: ${e.message}`);
      }
    }

    // ── Translate-Endpoint: Workers-AI m2m100 primary, LibreTranslate fallback ──
    // Workers-AI ist kostenlos (gehoert zum Free-Plan-Kontingent), m2m100 ist
    // ein Multi-Sprach-Modell von Meta. Bei Fehler: LibreTranslate als Backup.
    if (path === '/api/translate' && method === 'POST') {
      try {
        const { text, source = 'en', target = 'de' } = await request.json();
        if (!text) return errorResponse('text fehlt', 400);

        // 1) Primary: Workers-AI (kostenlos, schnell, zuverlaessig)
        if (env.AI) {
          try {
            const aiRes = await env.AI.run('@cf/meta/m2m100-1.2b', {
              text: String(text).slice(0, 4000),
              source_lang: source === 'auto' ? 'en' : source,
              target_lang: target,
            });
            const translated = aiRes?.translated_text || '';
            if (translated) {
              return jsonResponse({ translated, source, target, model: 'workers-ai-m2m100' });
            }
          } catch (_) { /* fall through */ }
        }

        // 2) Fallback: LibreTranslate public instance
        try {
          const r = await fetch('https://libretranslate.de/translate', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ q: text, source: source === 'en' ? 'auto' : source, target, format: 'text' }),
            signal: AbortSignal.timeout(12000),
          });
          if (r.ok) {
            const data = await r.json();
            return jsonResponse({ translated: data.translatedText || '', source, target, model: 'libretranslate' });
          }
        } catch (_) { /* fall through */ }

        return errorResponse('Keine Uebersetzung verfuegbar', 503);
      } catch (e) {
        return errorResponse(`Translate-Fehler: ${e.message}`);
      }
    }

    // ── RSS-Aggregator: 20+ Quellen, gefiltert nach Topic ──
    if (path === '/api/rss/aggregate' && method === 'GET') {
      try {
        const topic = (url.searchParams.get('topic') || '').toLowerCase().trim();
        if (!topic) return errorResponse('topic fehlt', 400);
        const feeds = [
          { name: 'Spiegel', url: 'https://www.spiegel.de/index.rss', lens: 'establishment-left' },
          { name: 'FAZ', url: 'https://www.faz.net/rss/aktuell/politik/', lens: 'establishment-right' },
          { name: 'Welt', url: 'https://www.welt.de/feeds/section/politik.rss', lens: 'establishment-right' },
          { name: 'Tichys', url: 'https://www.tichyseinblick.de/feed/', lens: 'alt-right' },
          { name: 'NachDenkSeiten', url: 'https://www.nachdenkseiten.de/?feed=rss2', lens: 'alt-left' },
          { name: 'Telepolis', url: 'https://www.telepolis.de/news-atom.xml', lens: 'alt' },
          { name: 'Multipolar', url: 'https://multipolar-magazin.de/artikel.atom', lens: 'alt' },
          { name: 'BBC', url: 'http://feeds.bbci.co.uk/news/world/rss.xml', lens: 'establishment' },
          { name: 'Guardian', url: 'https://www.theguardian.com/world/rss', lens: 'establishment-left' },
          { name: 'RT DE', url: 'https://de.rt.com/feeds/all.rss', lens: 'state-russia' },
          { name: 'Reuters World', url: 'https://feeds.reuters.com/reuters/worldNews', lens: 'wire' },
        ];

        const all = [];
        await Promise.allSettled(feeds.map(async (f) => {
          try {
            const r = await fetch(f.url, {
              signal: AbortSignal.timeout(8000),
              headers: { 'User-Agent': 'WeltenbibliothekKaninchenbau/1.0' },
            });
            if (!r.ok) return;
            const xml = await r.text();
            // Simple Item-Parser (kein DOMParser in Workers, RegEx-basiert)
            const items = [...xml.matchAll(/<(item|entry)[\s\S]*?<\/\1>/g)];
            for (const m of items.slice(0, 30)) {
              const block = m[0];
              const title = (block.match(/<title[^>]*>([\s\S]*?)<\/title>/) || [])[1] || '';
              const link = (block.match(/<link[^>]*?>([\s\S]*?)<\/link>/) || block.match(/<link[^>]*href="([^"]+)"/) || [])[1] || '';
              const date = (block.match(/<(pubDate|published|updated)[^>]*>([\s\S]*?)<\/\1>/) || [])[2] || '';
              const cleanTitle = title.replace(/<!\[CDATA\[|\]\]>/g, '').replace(/<[^>]+>/g, '').trim();
              if (cleanTitle.toLowerCase().includes(topic)) {
                all.push({
                  title: cleanTitle,
                  url: link.replace(/<!\[CDATA\[|\]\]>/g, '').trim(),
                  date,
                  source: f.name,
                  lens: f.lens,
                });
              }
            }
          } catch (_) {}
        }));

        all.sort((a, b) => (b.date || '').localeCompare(a.date || ''));
        return jsonResponse({ topic, count: all.length, items: all.slice(0, 50) });
      } catch (e) {
        return errorResponse(`RSS-Fehler: ${e.message}`);
      }
    }

    // ── Batch-Übersetzung Englisch→Deutsch ──
    // Priority: Groq (1 Call) -> Workers-AI llama (1 Call) -> Items unuebersetzt
    if (path === '/api/translate/batch' && method === 'POST') {
      try {
        const { items } = await request.json();
        if (!Array.isArray(items) || items.length === 0) {
          return jsonResponse({ translated: [] });
        }
        const numbered = items.map((s, i) => `${i + 1}. ${String(s).replace(/\n/g, ' ').slice(0, 300)}`).join('\n');
        const systemMsg = 'Du übersetzt nummerierte englische Texte ins Deutsche. Gib NUR die Übersetzungen in der gleichen Nummerierung zurück, ohne Kommentare. Behalte Eigennamen und Firmennamen unverändert.';
        const parseNumbered = (text) => items.map((orig, i) => {
          const match = text.match(new RegExp(`(?:^|\\n)\\s*${i + 1}\\.\\s*(.+?)(?=(?:\\n\\s*\\d+\\.)|$)`, 's'));
          return match ? match[1].trim() : orig;
        });

        // 1) Primary: Groq (am schnellsten + akkuratesten)
        if (env.GROQ_API_KEY) {
          try {
            const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
              method: 'POST',
              headers: {
                'Authorization': `Bearer ${env.GROQ_API_KEY}`,
                'Content-Type': 'application/json',
              },
              body: JSON.stringify({
                model: 'llama-3.3-70b-versatile',
                messages: [
                  { role: 'system', content: systemMsg },
                  { role: 'user', content: numbered },
                ],
                temperature: 0.3,
                max_tokens: 1500,
              }),
              signal: AbortSignal.timeout(20000),
            });
            if (r.ok) {
              const data = await r.json();
              const text = data?.choices?.[0]?.message?.content || '';
              if (text) return jsonResponse({ translated: parseNumbered(text), model: 'groq-llama-3.3-70b' });
            }
          } catch (_) { /* fall through */ }
        }

        // 2) Fallback: Workers-AI llama-3.1-8b (kostenlos)
        if (env.AI) {
          try {
            const aiRes = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
              messages: [
                { role: 'system', content: systemMsg },
                { role: 'user', content: numbered },
              ],
              max_tokens: 1500,
            });
            const text = aiRes?.response || '';
            if (text) return jsonResponse({ translated: parseNumbered(text), model: 'workers-ai-llama-3.1-8b' });
          } catch (_) { /* fall through */ }
        }

        // 3) Letzte Option: unuebersetzt zurueck
        return jsonResponse({ translated: items, fallback: true });
      } catch (e) {
        return errorResponse(`Translate-Fehler: ${e.message}`);
      }
    }
    return NO_MATCH;
}
