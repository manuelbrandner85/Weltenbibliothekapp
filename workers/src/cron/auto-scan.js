import { aiJson } from '../lib/ai.js';
import { SUPABASE_URL } from '../lib/http.js';
import { WORKSHOP_BRANCHES, WORKSHOP_WORLDS, tableForWorld } from '../lib/workshop.js';


// ══════════════════════════════════════════════════════════════════════════
// B1: KI-AUTO-SCAN (Cron, 2026-06-07)
// Periodischer Hintergrund-Scan, der pro Tag EINE Welt prueft und Modul-
// Vorschlaege in module_suggestions schreibt (Status pending) -- erscheinen
// dann automatisch im Admin-Dashboard zur Bestaetigung. Quota-schonend:
// nur 1 Welt/Tag, Quality-Check (gratis) + 1 KI-Vorschlag.
// ══════════════════════════════════════════════════════════════════════════
export async function runAutoScanCron(env, svcHeaders) {
  // W7: Konfiguration beachten (enabled + erlaubte Welten).
  let allowedWorlds = WORKSHOP_WORLDS;
  try {
    const cr = await fetch(`${SUPABASE_URL}/rest/v1/module_scan_config?id=eq.1&limit=1`, { headers: svcHeaders });
    const carr = cr.ok ? await cr.json().catch(() => []) : [];
    const cfg = Array.isArray(carr) && carr[0];
    if (cfg) {
      if (cfg.enabled === false) return { skipped: 'disabled' };
      if (Array.isArray(cfg.worlds) && cfg.worlds.length > 0) {
        allowedWorlds = cfg.worlds.filter((w) => WORKSHOP_WORLDS.includes(w));
        if (allowedWorlds.length === 0) allowedWorlds = WORKSHOP_WORLDS;
      }
    }
  } catch (_) { /* Default: alle Welten, aktiviert */ }

  // Welt rotiert nach Tag-im-Jahr -> jede erlaubte Welt der Reihe nach.
  const dayOfYear = Math.floor((Date.now() - Date.UTC(new Date().getUTCFullYear(), 0, 0)) / 86400000);
  const world = allowedWorlds[dayOfYear % allowedWorlds.length];
  const tbl = tableForWorld(world);
  const branches = WORKSHOP_BRANCHES[world];

  const listR = await fetch(
    `${SUPABASE_URL}/rest/v1/${tbl}?select=module_code,branch,title,subtitle,xp_reward,theory_content,case_study,exercise_description&order=branch.asc`,
    { headers: svcHeaders },
  );
  const existing = listR.ok ? (await listR.json().catch(() => [])) : [];
  const rowsToInsert = [];

  // Quality-Check (gratis, keine KI).
  const placeholderRe = /(\[einfuegen\]|\[bitte ergaenzen\]|\.\.\.tbd|TODO|XXX|Lorem ipsum)/i;
  for (const m of existing) {
    const findings = [];
    if (!m.theory_content || m.theory_content.trim().length < 200) findings.push(`Theorie zu kurz (${(m.theory_content || '').length} Zeichen)`);
    if (!m.case_study || m.case_study.trim().length < 80) findings.push('Fallstudie fehlt/zu kurz');
    if (!m.exercise_description || m.exercise_description.trim().length < 50) findings.push('Uebung fehlt/zu kurz');
    for (const f of ['title', 'theory_content', 'case_study', 'exercise_description']) {
      if (m[f] && placeholderRe.test(String(m[f]))) findings.push(`${f} enthaelt Platzhalter`);
    }
    if (findings.length > 0) {
      rowsToInsert.push({
        world, kind: 'quality', status: 'pending', target_module_code: m.module_code,
        title: m.title || m.module_code, branch: m.branch, quality_findings: findings,
        rationale: `${findings.length} Qualitaets-Problem(e) in ${m.module_code}`, created_by: 'cron:auto-scan',
      });
    }
  }

  // 1 neues Modul fuer den schwaechsten Branch (KI).
  try {
    const perBranch = {};
    for (const b of branches) perBranch[b] = 0;
    for (const m of existing) if (perBranch[m.branch] !== undefined) perBranch[m.branch]++;
    const weakest = Object.entries(perBranch).sort((a, b) => a[1] - b[1])[0]?.[0] || branches[0];
    const titles = existing.map(m => m.title).filter(Boolean).join('; ');
    const idea = await aiJson(env,
      `Du planst ein neues Lern-Modul fuer die Weltenbibliothek (Welt: ${world}, Branch: ${weakest}). ` +
      'Antworte als JSON-Objekt: { "topic": "...", "rationale": "kurze Begruendung auf Deutsch" }.',
      `Bereits vorhanden: ${titles || '(keine)'}\n\nWelches Modul fehlt im Branch "${weakest}"?`, 400);
    const topic = String(idea.topic || '').trim();
    if (topic.length >= 3) {
      const mod = await aiJson(env,
        'Du bist Lehrredaktion der Weltenbibliothek. Erstelle ein vollstaendiges Lern-Modul. ' +
        'Antworte als JSON: title, subtitle, theory_content (300-600 Worte, Markdown), case_study (150-300 Worte), exercise_description (100-250 Worte), xp_reward (50-200). Deutsch.',
        `Thema: ${topic}\nBranch: ${weakest}`, 3000);
      rowsToInsert.push({
        world, kind: 'new', status: 'pending', branch: weakest,
        title: String(mod.title || topic).slice(0, 120),
        subtitle: String(mod.subtitle || '').slice(0, 240),
        theory_content: String(mod.theory_content || ''),
        case_study: String(mod.case_study || ''),
        exercise_description: String(mod.exercise_description || ''),
        xp_reward: Math.max(50, Math.min(200, Math.round(Number(mod.xp_reward) || 100))),
        rationale: String(idea.rationale || `Fuellt Luecke im Branch "${weakest}"`).slice(0, 500),
        created_by: 'cron:auto-scan',
      });
    }
  } catch (e) { console.warn(`[auto-scan/new] ${e.message}`); }

  if (rowsToInsert.length > 0) {
    // Alte cron-Vorschlaege dieser Welt verwerfen (idempotent).
    await fetch(
      `${SUPABASE_URL}/rest/v1/module_suggestions?world=eq.${world}&status=eq.pending&created_by=eq.cron:auto-scan`,
      { method: 'DELETE', headers: svcHeaders },
    ).catch(() => {});
    await fetch(`${SUPABASE_URL}/rest/v1/module_suggestions`, {
      method: 'POST', headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
      body: JSON.stringify(rowsToInsert),
    });
  }
  return { world, created: rowsToInsert.length };
}
