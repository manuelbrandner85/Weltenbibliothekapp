// One Claude Code session (subscription, headless). Texts and tool calls are
// handed to callbacks, the raw output never reaches the public run log. The
// admin can speak into a running session with nachreichen().
import { spawn } from 'node:child_process';

const LESEN = ['Read', 'Grep', 'Glob'];
const PLANEN = [...LESEN, 'Write'];
const BAUEN = [...LESEN, 'Write', 'Edit', 'MultiEdit', 'Bash', 'Skill', 'Task', 'Agent', 'TodoWrite'];
export const WERKZEUGE = { lesen: LESEN, planen: PLANEN, bauen: BAUEN };
const VERBOTEN = {
  lesen: ['Bash', 'Edit', 'MultiEdit', 'Write', 'NotebookEdit', 'WebFetch', 'WebSearch'],
  planen: ['Bash', 'Edit', 'MultiEdit', 'NotebookEdit', 'WebFetch', 'WebSearch'],
  bauen: ['WebFetch', 'WebSearch'],
};

/** Claude gets no database key, no GitHub token and no pay-per-use key. */
export function umgebung(env) {
  const out = {};
  for (const [k, v] of Object.entries(env)) {
    if (/^(GH_PAT|GIT_TOKEN|GITHUB_TOKEN|GH_TOKEN|SUPABASE_.*|ANTHROPIC_.*|[A-Z]+_API_KEY|ACTIONS_.*|GITHUB_(ENV|PATH|OUTPUT|STATE|STEP_SUMMARY))$/.test(k)) continue;
    out[k] = v;
  }
  return out;
}

export class Sitzung {
  /**
   * @param {{art: 'lesen'|'planen'|'bauen', cwd?: string, befehl?: string[], huelle?: string[],
   *   ruhe?: number, beiText?: Function, beiWerkzeug?: Function}} o
   * @param {Object<string, string>=} ersatz environment of the stand-in, see ersatz.mjs
   */
  constructor(o, ersatz = null) {
    this.o = o;
    this.auftrag = '';
    this.#start(ersatz);
  }

  #start(ersatz) {
    const o = this.o;
    this.ersatz = !!ersatz;
    this.limit = null;
    this.ende = false;
    this.warter = null;
    this.ergebnis = null;
    this.letzterText = '';
    const befehl = o.befehl || ['claude'];
    const env = umgebung(process.env);
    if (ersatz) {
      delete env.CLAUDE_CODE_OAUTH_TOKEN;
      Object.assign(env, ersatz);
    }
    const [prog, ...vorn] = [...(o.huelle || []), ...befehl];
    const p = spawn(prog, [...vorn,
      '-p', '--model', 'claude-opus-5-5',
      '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose',
      '--setting-sources', 'project', '--strict-mcp-config',
      '--permission-mode', 'acceptEdits',
      '--allowedTools', WERKZEUGE[o.art].join(','),
      '--disallowedTools', VERBOTEN[o.art].join(','),
    ], { cwd: o.cwd, env, stdio: ['pipe', 'pipe', 'ignore'] });
    this.p = p;
    // What a replaced process still says does not count any more.
    p.stdin.on('error', () => {});
    p.on('error', (e) => { if (p === this.p) this.#schluss(`Claude startet nicht: ${e.message}`); });
    p.on('close', (code) => { if (p === this.p) this.#schluss(`Claude wurde beendet (${code}).`); });
    let rest = '';
    p.stdout.setEncoding('utf8');
    p.stdout.on('data', (d) => {
      if (p !== this.p) return;
      rest += d;
      let i;
      while ((i = rest.indexOf('\n')) >= 0) {
        const zeile = rest.slice(0, i).trim();
        rest = rest.slice(i + 1);
        if (!zeile) continue;
        let e;
        try { e = JSON.parse(zeile); } catch (_) { continue; }
        this.#ereignis(e);
      }
    });
  }

  /** Goes on with the stand-in: new process, no memory of the talk so far. */
  wechsle(ersatz) {
    const alt = this.p;
    clearTimeout(this.uhr);
    this.#start(ersatz);
    alt.kill('SIGTERM');
  }

  #ereignis(e) {
    if (e.type === 'rate_limit_event') {
      this.limit = e.rate_limit_info || null;
      return;
    }
    if (e.type === 'result') {
      // A message that arrived at the very end starts one more turn. Wait a
      // moment before calling the work done.
      this.ergebnis = e;
      clearTimeout(this.uhr);
      this.uhr = setTimeout(() => this.#fertig(e), e.is_error ? 0 : this.o.ruhe ?? 6000);
      return;
    }
    if (e.type !== 'assistant' && e.type !== 'user' && !(e.type === 'system' && e.subtype === 'init')) return;
    clearTimeout(this.uhr);
    if (e.type !== 'assistant' || !Array.isArray(e.message?.content)) return;
    const neben = !!e.parent_tool_use_id;
    for (const b of e.message.content) {
      if (b.type === 'text' && b.text && !neben) {
        this.letzterText = b.text;
        this.o.beiText?.(b.text);
      } else if (b.type === 'tool_use') {
        this.o.beiWerkzeug?.(b.name, b.input || {});
      }
    }
  }

  #fertig(e) {
    const w = this.warter;
    this.warter = null;
    w?.(e);
  }

  #schluss(grund) {
    if (this.ende) return;
    this.ende = true;
    clearTimeout(this.uhr);
    this.#fertig(this.ergebnis?.is_error ? this.ergebnis : { type: 'result', is_error: true, result: grund, beendet: true });
  }

  #schreibe(text) {
    this.p.stdin.write(`${JSON.stringify({ type: 'user', message: { role: 'user', content: [{ type: 'text', text }] } })}\n`);
  }

  /** Sends a task and resolves with the result event. Never rejects. */
  sende(text) {
    if (this.ende) return Promise.resolve({ type: 'result', is_error: true, result: 'Claude läuft nicht mehr.', beendet: true });
    this.ergebnis = null;
    this.auftrag ||= text;
    return new Promise((ok) => {
      this.warter = ok;
      this.#schreibe(text);
    });
  }

  get arbeitet() { return !this.ende && !!this.warter; }

  /** Adds a message to the running turn. False when nothing is running. */
  nachreichen(text) {
    if (!this.arbeitet) return false;
    this.#schreibe(text);
    return true;
  }

  schliessen() {
    if (this.ende) return;
    this.p.stdin.end();
    setTimeout(() => this.p.kill('SIGTERM'), 5000).unref();
  }

  abbrechen() { if (!this.ende) this.p.kill('SIGTERM'); }
}
