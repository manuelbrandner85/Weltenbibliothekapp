// Stand-in for Claude when the subscription is used up or Claude is away.
// Claude Code keeps working as before (tools, rules, live diary); only the
// model behind it changes: this small local server takes its requests and
// passes them on to free models. It listens on 127.0.0.1 and holds the keys,
// the session itself never sees them.
import http from 'node:http';
import { randomUUID } from 'node:crypto';

// Groq's free plan allows 8,000 tokens a minute, one request here is larger.
const REIHE = ['gemini', 'kilo', 'openrouter', 'cerebras'];
const KONTEXT = [[/^gemini|nemotron-3\S*-(ultra|super)|muse/, 900_000], [/cerebras\/gpt-oss/, 60_000], [/gpt-oss/, 120_000]];
const SIEHT = /^gemini|muse|super-vl|gemma/;
const NICHT_BAUEN = /lite|lightning|gpt-oss-20b/;
const schlaf = (ms) => new Promise((r) => setTimeout(r, ms));
const tokens = (o) => Math.ceil(JSON.stringify(o).length / 3.2);

/** Free models for building, best first: the best of every provider, then the rest. */
export async function bauModelle(env = process.env) {
  // Loaded only when needed, so the stand-in can never keep Claude from working.
  const { ANBIETER, holeModelle } = await import('./ki-modelle.mjs').catch(() => import('../../workers/src/lib/ki-modelle.js'));
  const listen = await holeModelle(env);
  const reihen = REIHE.map((n) => ANBIETER.find((a) => a.name === n)).filter((a) => !a.schluessel || env[a.schluessel])
    .map((a) => listen[a.name].filter((m) => !NICHT_BAUEN.test(m)).map((modell) => ({
      name: a.name, url: a.url, key: a.schluessel ? env[a.schluessel] : '', modell,
      kontext: KONTEXT.find(([r]) => r.test(`${a.name}/${modell}`) || r.test(modell))?.[1] || 200_000,
      sieht: SIEHT.test(modell),
    })));
  return [0, 1, 2, 3].flatMap((i) => reihen.map((r) => r[i]).filter(Boolean));
}

// ── Anthropic request -> OpenAI request ─────────────────────────────────

const textAus = (c) => (typeof c === 'string' ? c : (Array.isArray(c) ? c : []).filter((b) => b.type === 'text').map((b) => b.text).join('\n'));
const bildTeil = (b) => ({ type: 'image_url', image_url: { url: b.source?.type === 'base64' ? `data:${b.source.media_type};base64,${b.source.data}` : b.source?.url } });

/** [merk]: tool call id -> extra data a provider wants back with that call. */
export function anOpenAi(q, modell, sieht, merk = new Map()) {
  const messages = [];
  const system = textAus(q.system);
  if (system) messages.push({ role: 'system', content: system });
  for (const m of q.messages || []) {
    const blocks = typeof m.content === 'string' ? [{ type: 'text', text: m.content }] : m.content || [];
    if (m.role === 'system') { messages.push({ role: 'system', content: textAus(blocks) }); continue; }
    if (m.role === 'assistant') {
      const calls = blocks.filter((b) => b.type === 'tool_use').map((b) => ({
        id: b.id, type: 'function', function: { name: b.name, arguments: JSON.stringify(b.input || {}) }, ...(merk.get(b.id) || {}),
      }));
      const text = textAus(blocks);
      if (text || calls.length) messages.push({ role: 'assistant', content: text || null, ...(calls.length && { tool_calls: calls }) });
      continue;
    }
    const rest = [];
    const bild = (b) => (sieht ? bildTeil(b) : { type: 'text', text: '[Bild. Dieses Modell kann es nicht ansehen. Sag das ehrlich, statt zu raten.]' });
    for (const b of blocks) {
      if (b.type === 'tool_result') {
        const bilder = Array.isArray(b.content) ? b.content.filter((x) => x.type === 'image') : [];
        const text = textAus(b.content) || (bilder.length ? 'Siehe Bild.' : 'ok');
        messages.push({ role: 'tool', tool_call_id: b.tool_use_id, content: b.is_error ? `FEHLER: ${text}` : text });
        rest.push(...bilder.map(bild));
      } else if (b.type === 'text') rest.push({ type: 'text', text: b.text });
      else if (b.type === 'image') rest.push(bild(b));
    }
    if (rest.length) messages.push({ role: 'user', content: rest.every((x) => x.type === 'text') ? rest.map((x) => x.text).join('\n') : rest });
  }
  const tools = (q.tools || []).filter((t) => t.input_schema)
    .map((t) => ({ type: 'function', function: { name: t.name, description: t.description || '', parameters: t.input_schema } }));
  return {
    model: modell, messages, max_tokens: Math.min(q.max_tokens || 8000, 16_000), temperature: 0.3,
    ...(tools.length && { tools, tool_choice: q.tool_choice?.type === 'any' ? 'required' : 'auto' }),
  };
}

/** OpenAI answer -> Anthropic message. Throws when it is of no use. */
export function anAnthropic(d, q, merk = new Map()) {
  const c = d?.choices?.[0];
  if (!c?.message) throw new Error('leer');
  const namen = new Set((q.tools || []).map((t) => t.name));
  const content = [];
  const text = String(c.message.content || '').replace(/^\s*<think>[\s\S]*?<\/think>\s*/i, '').trim();
  if (text) content.push({ type: 'text', text });
  for (const t of c.message.tool_calls || []) {
    const { name, arguments: args } = t.function || {};
    if (!namen.has(name)) throw new Error('unbekanntes Werkzeug');
    const input = typeof args === 'string' ? JSON.parse(args || '{}') : args || {};
    const id = /^[\w-]{6,64}$/.test(t.id || '') ? t.id : `toolu_${randomUUID().replace(/-/g, '')}`;
    const { id: _i, type: _t, function: _f, index: _x, ...extra } = t;
    if (Object.keys(extra).length) merk.set(id, extra);
    content.push({ type: 'tool_use', id, name, input });
  }
  if (!content.length) throw new Error('leer');
  const werkzeug = content.some((b) => b.type === 'tool_use');
  return {
    id: `msg_${randomUUID().replace(/-/g, '')}`, type: 'message', role: 'assistant', model: q.model, content,
    stop_reason: werkzeug ? 'tool_use' : c.finish_reason === 'length' ? 'max_tokens' : 'end_turn', stop_sequence: null,
    usage: { input_tokens: d.usage?.prompt_tokens || tokens(q), output_tokens: d.usage?.completion_tokens || tokens(content), cache_creation_input_tokens: 0, cache_read_input_tokens: 0 },
  };
}

/** The message as the event stream Claude Code expects. */
export function alsStrom(m) {
  const aus = [];
  const ev = (type, o) => aus.push(`event: ${type}\ndata: ${JSON.stringify({ type, ...o })}\n\n`);
  ev('message_start', { message: { ...m, content: [], stop_reason: null, usage: { ...m.usage, output_tokens: 1 } } });
  m.content.forEach((b, index) => {
    ev('content_block_start', { index, content_block: b.type === 'text' ? { type: 'text', text: '' } : { ...b, input: {} } });
    ev('content_block_delta', { index, delta: b.type === 'text' ? { type: 'text_delta', text: b.text } : { type: 'input_json_delta', partial_json: JSON.stringify(b.input) } });
    ev('content_block_stop', { index });
  });
  ev('message_delta', { delta: { stop_reason: m.stop_reason, stop_sequence: null }, usage: { output_tokens: m.usage.output_tokens } });
  ev('message_stop', {});
  return aus.join('');
}

// ── Server ──────────────────────────────────────────────────────────────

/**
 * Starts the stand-in. Returns { env, name(), schliessen() } or null when no
 * free model is there. [beiWechsel] gets the name of the model now working.
 */
export async function starteErsatz({ modelle, beiWechsel, geduld = 8 * 60_000, ms = 240_000 } = {}) {
  const alle = modelle || await bauModelle();
  if (!alle.length) return null;
  const merk = new Map();
  const pause = new Map();
  let aktiv = null;

  async function eine(k, q, bildDabei) {
    const r = await fetch(`${k.url}/chat/completions`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...(k.key && { Authorization: `Bearer ${k.key}` }) },
      body: JSON.stringify(anOpenAi(q, k.modell, k.sieht && bildDabei, merk)),
      signal: AbortSignal.timeout(ms),
    });
    if (!r.ok) {
      const warte = Number(r.headers.get('retry-after')) || (r.status === 429 ? 60 : [401, 402, 403, 404, 410].includes(r.status) ? 3600 : 30);
      throw Object.assign(new Error(`HTTP ${r.status}`), { warte });
    }
    return anAnthropic(await r.json(), q, merk);
  }

  async function frage(q) {
    const bis = Date.now() + geduld;
    const groesse = tokens(q);
    const bildDabei = JSON.stringify(q.messages || []).includes('"type":"image"');
    for (;;) {
      // Stay with the model that works; it knows its own way of speaking.
      const liste = [...new Set([aktiv, ...alle])].filter((k) => k && k.kontext > groesse && !(pause.get(k) > Date.now()))
        .sort((a, b) => (bildDabei ? Number(b.sieht) - Number(a.sieht) : 0));
      for (const k of liste) {
        try {
          const m = await eine(k, q, bildDabei);
          if (aktiv !== k) { aktiv = k; beiWechsel?.(name(k)); }
          return m;
        } catch (e) {
          console.log(`Ersatz ${k.name}/${k.modell}: ${/^HTTP \d+$/.test(e.message) ? e.message : e.name}`);
          pause.set(k, Date.now() + (e.warte || 45) * 1000);
        }
      }
      const naechste = Math.min(...alle.filter((k) => k.kontext > groesse).map((k) => pause.get(k) || 0));
      if (!Number.isFinite(naechste) || naechste > bis) return null;
      await schlaf(Math.max(500, naechste - Date.now()));
    }
  }

  const server = http.createServer((rein, raus) => {
    let d = '';
    rein.on('data', (c) => { d += c; }).on('end', async () => {
      const json = (status, o) => { raus.writeHead(status, { 'content-type': 'application/json' }); raus.end(JSON.stringify(o)); };
      const pfad = String(rein.url).split('?')[0];
      if (rein.method !== 'POST' || !pfad.startsWith('/v1/messages')) return json(404, { type: 'error', error: { type: 'not_found_error', message: 'not found' } });
      let q;
      try { q = JSON.parse(d); } catch (_) { return json(400, { type: 'error', error: { type: 'invalid_request_error', message: 'json' } }); }
      if (pfad.endsWith('/count_tokens')) return json(200, { input_tokens: tokens(q) });
      const m = await frage(q).catch(() => null);
      // 400 instead of 529: waiting has already happened here.
      if (!m) return json(400, { type: 'error', error: { type: 'invalid_request_error', message: 'Keine Ersatz-KI verfuegbar' } });
      if (!q.stream) return json(200, m);
      raus.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-cache' });
      raus.end(alsStrom(m));
    });
  });
  server.requestTimeout = 0;
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  return {
    env: {
      ANTHROPIC_BASE_URL: `http://127.0.0.1:${server.address().port}`,
      ANTHROPIC_AUTH_TOKEN: 'ersatz',
      CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC: '1',
      CLAUDE_CODE_MAX_OUTPUT_TOKENS: '16000',
      CLAUDE_CODE_AUTO_COMPACT_WINDOW: '150000',
      CLAUDE_CODE_MAX_RETRIES: '2',
      MAX_THINKING_TOKENS: '0',
      API_TIMEOUT_MS: String(geduld + ms + 60_000),
      NO_PROXY: '127.0.0.1,localhost',
    },
    name: () => (aktiv ? name(aktiv) : ''),
    schliessen() { server.close(); server.closeAllConnections(); },
  };
}

/** "nvidia/nemotron-3-ultra-550b-a55b:free" -> "Nemotron 3 Ultra" */
export function name(k) {
  return k.modell.replace(/^.*\//, '').replace(/:free$/, '').replace(/-latest$/, '').replace(/-(\d+b|a\d+b|it)(?=-|$)/g, '')
    .split('-').map((w) => (/^gpt$|^oss$|^vl$/.test(w) ? w.toUpperCase() : w.charAt(0).toUpperCase() + w.slice(1))).join(' ');
}
