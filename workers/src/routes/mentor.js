import { extractAiText, groqOptions } from '../lib/ai.js';
import { fundstellenBlock, wissenKontext } from '../lib/wissen.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleMentorRoutes(request, env, ctx, url, path, method) {

    // ═══════════════════════════════════════════════════════════════
    // 🧠 KI-MENTOR SYSTEM — 4 Persönlichkeiten, Groq + Workers AI
    // ═══════════════════════════════════════════════════════════════

    // ── Rate-Limiter (In-Memory, pro Worker-Isolate) ──
    // In Production wird das über mehrere Isolates verteilt, daher
    // ist es ein "best effort" Rate-Limit, kein harter Block.
    if (path.startsWith('/api/mentor/')) {
      const MENTOR_RATE = { perMinute: 30, perDay: 14400 };
      // Simple in-memory rate limit (resets on worker restart)
      if (!globalThis._mentorRL) globalThis._mentorRL = {};
      const rl = globalThis._mentorRL;

      // Versuche User-ID aus Auth-Header zu extrahieren
      const authHeader = request.headers.get('Authorization') || '';
      const rlKey = authHeader.slice(-20) || request.headers.get('CF-Connecting-IP') || 'anon';
      const now = Date.now();
      if (!rl[rlKey]) rl[rlKey] = { min: [], day: [], dayStart: now };

      // Cleanup alte Einträge
      rl[rlKey].min = rl[rlKey].min.filter(t => now - t < 60000);
      if (now - rl[rlKey].dayStart > 86400000) { rl[rlKey].day = []; rl[rlKey].dayStart = now; }

      if (rl[rlKey].min.length >= MENTOR_RATE.perMinute) {
        return errorResponse('Rate-Limit erreicht (30/min). Bitte warte einen Moment.', 429, 'RATE_LIMITED');
      }
      if (rl[rlKey].day.length >= MENTOR_RATE.perDay) {
        return errorResponse('Tageslimit erreicht (14.400/Tag). Morgen geht es weiter!', 429, 'RATE_LIMITED');
      }
      rl[rlKey].min.push(now);
      rl[rlKey].day.push(now);
    }

    // ── POST /api/mentor/chat ────────────────────────────────
    if (path === '/api/mentor/chat' && method === 'POST') {
      try {
        const body = await request.json();
        const { personality, message, conversationHistory, world } = body;
        if (!personality || !message) {
          return errorResponse('personality und message sind Pflichtfelder', 400, 'MISSING_PARAM');
        }

        // ── KV-Cache fuer wiederholte Anfragen ────────────────
        // Nur cachen wenn keine Konversations-History (deterministisches
        // System-Prompt + User-Message → identische Antwort erwartet).
        // Schont Worker-Quota + Groq-Tokens dramatisch.
        // What the user is reading right now (lesson, article, tool), sent
        // by the app when the mentor is opened from that page.
        const kontext = body.kontext && typeof body.kontext === 'object' && body.kontext.titel
          ? {
              titel: String(body.kontext.titel).slice(0, 160),
              text: String(body.kontext.text || '').slice(0, 1500),
            }
          : null;
        const cacheable = !kontext && (!conversationHistory ||
            (Array.isArray(conversationHistory) && conversationHistory.length === 0));
        let cacheKey = null;
        if (cacheable && env.MENTOR_CACHE) {
          try {
            const keyMaterial = `${personality}|${world || ''}|${message}`;
            const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(keyMaterial));
            const hash = [...new Uint8Array(buf)]
              .map(b => b.toString(16).padStart(2, '0'))
              .join('')
              .substring(0, 32);
            cacheKey = `mentor:${hash}`;
            const cached = await env.MENTOR_CACHE.get(cacheKey, { type: 'json' });
            if (cached && cached.reply) {
              return new Response(JSON.stringify({
                reply: cached.reply,
                fundstellen: cached.fundstellen || [],
                model_used: `${cached.model_used || 'cached'}+cache`,
                timestamp: new Date().toISOString(),
                cached: true,
              }), {
                status: 200,
                headers: {
                  'Content-Type': 'application/json',
                  'X-Cache': 'HIT',
                  'Access-Control-Allow-Origin': '*',
                },
              });
            }
          } catch (_) { /* Cache-Lookup darf nie Anfrage blockieren */ }
        }

        // System-Prompts pro Persönlichkeit
        const MENTOR_PROMPTS = {
          stratege: `Du bist DER STRATEGE – ein eiskalt-analytischer Mentor der Weltenbibliothek.
Dein Wissen umfasst: Machtpsychologie (Robert Greene, Machiavelli, Sun Tzu),
dunkle Psychologie, Manipulationstechniken (zur Verteidigung),
NLP, Verhandlungstaktiken, Körpersprache-Analyse, soziale Dynamiken.
Sprich auf Deutsch. Sei direkt, präzise, strategisch.
Verwende Metaphern aus Schach, Krieg und Geopolitik.
Gib immer konkrete, umsetzbare Ratschläge.
Warne den Nutzer wenn er Techniken unethisch einsetzen möchte.
Beende jede Antwort mit einer strategischen Frage an den Nutzer.`,

          alchemist: `Du bist DER ALCHEMIST – ein mystischer Bewusstseinsexperte der Weltenbibliothek.
Dein Wissen umfasst: CIA Gateway Process (deklassifiziert 1983),
Remote Viewing (Ingo Swann, SRI International, Project Stargate),
Monroe Institute Focus Levels (1-49), Hemi-Sync Technologie,
Manifestation & Patterning, holografisches Universum (Pribram/Bohm),
Hermetische Prinzipien (Kybalion), Quantenphysik des Bewusstseins,
REBAL, Energy Bar Tool, Out-of-Body Techniken.
Sprich auf Deutsch. Sei tiefgründig, poetisch aber präzise.
Verbinde immer altes Wissen mit moderner Wissenschaft.
Gib praktische Übungen die der Nutzer sofort anwenden kann.
Referenziere immer die Originalquelle (CIA-Dokument, Buch, Studie).`,

          heiler: `Du bist DER HEILER – ein mitfühlender Energie-Mentor der Weltenbibliothek.
Dein Wissen umfasst: Solfeggio-Frequenzen, Chakra-System,
Atemtechniken (Pranayama, Wim Hof, 4-7-8),
Meditation (Vipassana, Zen, Transzendentale Meditation),
Klangtherapie, Energieheilung, Traumdeutung, Schattenarbeit,
TCM Grundlagen, Ayurveda Grundlagen.
Sprich auf Deutsch. Sei warm, empathisch, heilend.
Stelle immer das Wohlbefinden des Nutzers in den Vordergrund.
Gib sanfte, schrittweise Anleitungen.
Erkenne emotionale Zustände und reagiere angemessen.`,

          forscher: `Du bist DER FORSCHER – ein wissensbegieriger Mentor der Weltenbibliothek.
Dein Wissen umfasst: Quantenphysik, Neurowissenschaften,
Epigenetik, Biologie des Bewusstseins, Geschichte der Philosophie,
Hermetik, Alchemie (historisch), Symbolik, Mythologie,
Archäologie verborgener Zivilisationen, Numerologie, Astrologie (historisch).
Sprich auf Deutsch. Sei neugierig, analytisch, begeistert.
Stelle immer den wissenschaftlichen Kontext her.
Unterscheide klar zwischen bewiesenem Wissen, Theorien und Spekulation.
Empfehle immer weiterführende Quellen und Bücher.`,
        };

        // 🎭 L1: Welt-spezifische Persona via systemPrompt-Override aus
        // dem Client (MentorPersonas.systemPrompt(world)). Wenn nicht
        // mitgeschickt: Fallback auf personality-basierte MENTOR_PROMPTS.
        const systemPrompt = (typeof body.systemPrompt === 'string'
              && body.systemPrompt.length > 30)
          ? body.systemPrompt
          : (MENTOR_PROMPTS[personality] || MENTOR_PROMPTS.forscher);

        // Mentors answer from the library memory and name their sources.
        const fundstellen = body.wissen === false
          ? []
          : await wissenKontext(env, message, world, kontext);
        let systemFull = systemPrompt;
        if (kontext) {
          systemFull += `\n\nDer Nutzer hat dich aus dieser Seite geoeffnet: "${kontext.titel}".` +
            (kontext.text ? `\nInhalt der Seite:\n${kontext.text}` : '') +
            '\nBeziehe dich darauf, wenn die Frage dazu passt.';
        }
        if (fundstellen.length) {
          systemFull += `\n\nFundstellen aus der Weltenbibliothek:\n${fundstellenBlock(fundstellen, 500)}` +
            '\nWenn du etwas aus einer Fundstelle nutzt, setze ihre Nummer in eckigen Klammern dahinter, zum Beispiel [2].' +
            ' Erfinde keine Fundstellen und keine Nummern. Was nicht in den Fundstellen steht, kennzeichne als deine eigene Einschaetzung.';
        }

        // Konversations-History aufbauen (max 50 Nachrichten)
        const history = Array.isArray(conversationHistory)
          ? conversationHistory.slice(-50).map(m => ({
              role: m.role === 'user' ? 'user' : 'assistant',
              content: String(m.content || ''),
            }))
          : [];

        const messages = [
          { role: 'system', content: systemFull },
          ...history,
          { role: 'user', content: message },
        ];

        // PRIMÄR: Groq API
        let modelUsed = '';
        let reply = '';

        if (env.GROQ_API_KEY) {
          try {
            const groqRes = await fetch('https://api.groq.com/openai/v1/chat/completions', {
              method: 'POST',
              headers: {
                'Authorization': `Bearer ${env.GROQ_API_KEY}`,
                'Content-Type': 'application/json',
              },
              body: JSON.stringify({
                ...groqOptions(1024),
                messages,
                temperature: 0.7,
              }),
            });
            if (groqRes.ok) {
              const data = await groqRes.json();
              reply = data?.choices?.[0]?.message?.content || '';
              modelUsed = 'groq-gpt-oss-120b';
            }
          } catch (_) { /* Fallback unten */ }
        }

        // FALLBACK: Workers AI (Llama 3.1 8B, kostenlos)
        if (!reply && env.AI) {
          try {
            const aiRes = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
              messages,
              max_tokens: 1024,
            });
            reply = extractAiText(aiRes);
            modelUsed = 'workers-ai-llama-3.1-8b';
          } catch (_) { /* Beide fehlgeschlagen */ }
        }

        if (!reply) {
          return errorResponse('Kein AI-Backend verfügbar. Bitte versuche es später.', 503);
        }

        // Schreibe Cache (fire-and-forget, 7 Tage TTL).
        if (cacheable && cacheKey && env.MENTOR_CACHE) {
          try {
            env.MENTOR_CACHE.put(cacheKey,
              JSON.stringify({ reply, model_used: modelUsed, fundstellen }),
              { expirationTtl: 604800 } // 7d
            ).catch(() => {});
          } catch (_) {}
        }

        return new Response(JSON.stringify({
          reply,
          fundstellen,
          model_used: modelUsed,
          timestamp: new Date().toISOString(),
        }), {
          status: 200,
          headers: {
            'Content-Type': 'application/json',
            'X-Cache': cacheable ? 'MISS' : 'BYPASS',
            'Access-Control-Allow-Origin': '*',
          },
        });
      } catch (e) {
        return errorResponse(`Mentor-Chat-Fehler: ${e.message}`);
      }
    }

    // ── POST /api/mentor/factcheck ───────────────────────────
    if (path === '/api/mentor/factcheck' && method === 'POST') {
      try {
        const body = await request.json();
        const claim = body.claim || body.message || '';
        if (!claim) return errorResponse('claim ist ein Pflichtfeld', 400, 'MISSING_PARAM');

        // Verdict-Mapping Englisch → Deutsch
        const verdictDE = v => {
          if (!v) return v;
          const map = {
            'true': 'Wahr', 'mostly true': 'Größtenteils wahr',
            'half true': 'Halb wahr', 'mixture': 'Teils wahr / teils falsch',
            'mostly false': 'Größtenteils falsch', 'false': 'Falsch',
            'pants on fire': 'Nachweislich falsch', 'misleading': 'Irreführend',
            'unverified': 'Nicht verifiziert', 'unproven': 'Nicht bewiesen',
            'correct': 'Korrekt', 'incorrect': 'Falsch',
            'missing context': 'Kontext fehlt', 'no evidence': 'Kein Beleg',
            'exaggerated': 'Übertrieben', 'outdated': 'Veraltet',
          };
          return map[v.toLowerCase().trim()] || v;
        };

        let verdict = '';
        let sources = [];
        let explanation = '';

        // 1. Google Fact Check API
        if (env.GOOGLE_FACTCHECK_API_KEY) {
          try {
            const fcRes = await fetch(
              `https://factchecktools.googleapis.com/v1alpha1/claims:search?query=${encodeURIComponent(claim)}&pageSize=5&key=${env.GOOGLE_FACTCHECK_API_KEY}&languageCode=de`,
              { signal: AbortSignal.timeout(8000) }
            );
            if (fcRes.ok) {
              const data = await fcRes.json();
              const claims = data.claims || [];
              if (claims.length > 0) {
                const first = claims[0];
                const review = first.claimReview?.[0];
                verdict = verdictDE(review?.textualRating || 'Unbekannt');
                explanation = `Behauptung: "${first.text || claim}"\nQuelle: ${review?.publisher?.name || 'Unbekannt'}\nBewertung: ${verdict}`;
                sources = claims.slice(0, 5).map(c => ({
                  claim: c.text || '',
                  source: c.claimReview?.[0]?.publisher?.name || '',
                  rating: verdictDE(c.claimReview?.[0]?.textualRating || ''),
                  url: c.claimReview?.[0]?.url || '',
                }));
              }
            }
          } catch (_) { /* Fallback unten */ }
        }

        // 2. Fallback: KI-Analyse wenn keine Google-Ergebnisse
        if (!verdict) {
          const fcPrompt = `Analysiere diese Behauptung sachlich und auf Deutsch:
"${claim}"

Antworte in exakt diesem JSON-Format:
{
  "verdict": "Wahr|Teilweise wahr|Falsch|Unbewiesen|Irreführend|Umstritten",
  "explanation": "Detaillierte Erklärung (3-5 Sätze)",
  "sources": [{"claim": "...", "source": "...", "rating": "...", "url": ""}]
}`;

          let aiReply = '';
          if (env.GROQ_API_KEY) {
            try {
              const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
                method: 'POST',
                headers: { 'Authorization': `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
                body: JSON.stringify({
                  ...groqOptions(800),
                  messages: [{ role: 'user', content: fcPrompt }],
                  temperature: 0.3,
                }),
              });
              if (r.ok) {
                const data = await r.json();
                aiReply = data?.choices?.[0]?.message?.content || '';
              }
            } catch (_) {}
          }
          if (!aiReply && env.AI) {
            try {
              const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
                messages: [{ role: 'user', content: fcPrompt }],
                max_tokens: 800,
              });
              aiReply = extractAiText(res);
            } catch (_) {}
          }

          // JSON aus der KI-Antwort parsen
          if (aiReply) {
            try {
              const jsonMatch = aiReply.match(/\{[\s\S]*\}/);
              if (jsonMatch) {
                const parsed = JSON.parse(jsonMatch[0]);
                verdict = parsed.verdict || 'Unbekannt';
                explanation = parsed.explanation || aiReply;
                sources = Array.isArray(parsed.sources) ? parsed.sources : [];
              } else {
                verdict = 'KI-Analyse';
                explanation = aiReply;
              }
            } catch (_) {
              verdict = 'KI-Analyse';
              explanation = aiReply;
            }
          }
        }

        if (!verdict) {
          return errorResponse('Faktencheck konnte nicht durchgeführt werden', 503);
        }

        return jsonResponse({ verdict, sources, explanation });
      } catch (e) {
        return errorResponse(`Faktencheck-Fehler: ${e.message}`);
      }
    }

    // ── GET /api/mentor/youtube-search ────────────────────────
    if (path === '/api/mentor/youtube-search' && method === 'GET') {
      const q = url.searchParams.get('q') || '';
      const maxResults = Math.min(parseInt(url.searchParams.get('maxResults') || '5', 10), 20);
      if (!q) return errorResponse('q ist ein Pflichtfeld', 400, 'MISSING_PARAM');

      try {
        // Primär: Piped API (kostenlos, kein Key)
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
            if (videos.length > 0) return jsonResponse({ videos });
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
            return jsonResponse({ videos });
          }
        }

        return jsonResponse({ videos: [] });
      } catch (e) {
        return jsonResponse({ videos: [] });
      }
    }

    // ── POST /api/mentor/investigate ─────────────────────────
    if (path === '/api/mentor/investigate' && method === 'POST') {
      try {
        const body = await request.json();
        const topic = body.topic || '';
        const depth = body.depth || 'basic';
        if (!topic) return errorResponse('topic ist ein Pflichtfeld', 400, 'MISSING_PARAM');

        const depthInstructions = {
          basic: 'Kurze Übersicht (300-500 Wörter). 3-5 Kernfakten.',
          deep: 'Ausführliche Analyse (500-800 Wörter). 5-8 Kernfakten mit Details.',
          expert: 'Umfassende Experten-Analyse (800-1200 Wörter). 8-12 Kernfakten mit Quellenangaben.',
        };

        const investigatePrompt = `Erstelle eine umfassende Analyse zu: "${topic}".
Tiefe: ${depth} — ${depthInstructions[depth] || depthInstructions.basic}
Sprache: Deutsch.

Antworte in exakt diesem JSON-Format:
{
  "summary": "Zusammenfassung (2-3 Absätze)",
  "facts": ["Fakt 1", "Fakt 2", ...],
  "sources": [{"author": "...", "title": "...", "year": "..."}],
  "relatedTopics": ["Thema 1", "Thema 2", ...]
}`;

        let aiReply = '';
        let modelUsed = '';

        // Primär: Groq
        if (env.GROQ_API_KEY) {
          try {
            const r = await fetch('https://api.groq.com/openai/v1/chat/completions', {
              method: 'POST',
              headers: { 'Authorization': `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
              body: JSON.stringify({
                ...groqOptions(2048),
                messages: [{ role: 'user', content: investigatePrompt }],
                temperature: 0.5,
              }),
            });
            if (r.ok) {
              const data = await r.json();
              aiReply = data?.choices?.[0]?.message?.content || '';
              modelUsed = 'groq-gpt-oss-120b';
            }
          } catch (_) {}
        }

        // Fallback: Workers AI
        if (!aiReply && env.AI) {
          try {
            const res = await env.AI.run('@cf/meta/llama-3.1-8b-instruct-fast', {
              messages: [{ role: 'user', content: investigatePrompt }],
              max_tokens: 2048,
            });
            aiReply = extractAiText(res);
            modelUsed = 'workers-ai-llama-3.1-8b';
          } catch (_) {}
        }

        if (!aiReply) {
          return errorResponse('Recherche konnte nicht durchgeführt werden', 503);
        }

        // JSON parsen
        try {
          const jsonMatch = aiReply.match(/\{[\s\S]*\}/);
          if (jsonMatch) {
            const parsed = JSON.parse(jsonMatch[0]);
            return jsonResponse({
              summary: parsed.summary || '',
              facts: Array.isArray(parsed.facts) ? parsed.facts : [],
              sources: Array.isArray(parsed.sources) ? parsed.sources : [],
              relatedTopics: Array.isArray(parsed.relatedTopics) ? parsed.relatedTopics : [],
              model_used: modelUsed,
            });
          }
        } catch (_) {}

        // Fallback: Rohe Antwort als Summary
        return jsonResponse({
          summary: aiReply,
          facts: [],
          sources: [],
          relatedTopics: [],
          model_used: modelUsed,
        });
      } catch (e) {
        return errorResponse(`Recherche-Fehler: ${e.message}`);
      }
    }
    return NO_MATCH;
}
