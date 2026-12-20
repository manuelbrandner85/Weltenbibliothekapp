// One admin queue for every kind of report.
//
// Reports live in four tables:
//   user_reports      -- bug, content, feedback, voice (generic inbox)
//   reported_posts    -- community posts reported by members
//   reported_messages -- chat messages reported in the live chats
//   reported_comments -- comments below posts (migration v225)
// The admin inbox (/api/admin/reports) shows all of them in the shape of a
// user_reports row. Post and chat reports get an id prefix so PATCH and
// DELETE know which table to change.

import { SUPABASE_URL } from './http.js';
import { storeNotice } from './notices.js';

export const REPORT_STATUSES = ['open', 'reviewing', 'resolved', 'dismissed'];
export const REPORT_TYPES = ['bug', 'content', 'feedback', 'voice'];
export const REPORT_WORLDS = ['materie', 'energie', 'vorhang', 'ursprung', 'meta'];
const REASON_CODES = ['spam', 'hate', 'abuse', 'misinfo', 'other'];
const REASON_TEXT = { spam: 'Werbung', hate: 'Hass', abuse: 'Beleidigung', misinfo: 'Falsche Angaben' };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
// Chat message ids are UUIDs; very old rows may be numeric.
const MESSAGE_ID = /^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}|[0-9]{1,18})$/i;

// The extra tables, their id prefix and the column with the reported item.
export const EXTRA_SOURCES = {
  post: { table: 'reported_posts', prefix: 'post_', kind: 'community_post' },
  chat: { table: 'reported_messages', prefix: 'chat_', kind: 'chat_message' },
  comment: { table: 'reported_comments', prefix: 'comment_', kind: 'community_comment' },
};

// reported_posts / reported_messages use older status words.
const TO_INBOX = { open: 'open', reviewed: 'reviewing', actioned: 'resolved', dismissed: 'dismissed' };
const FROM_INBOX = { open: 'open', reviewing: 'reviewed', resolved: 'actioned', dismissed: 'dismissed' };

export function inboxStatus(legacy) {
  return TO_INBOX[legacy] || 'open';
}

export function legacyStatus(inbox) {
  return FROM_INBOX[inbox] || null;
}

export function isMessageId(id) {
  return MESSAGE_ID.test(String(id || ''));
}

/**
 * Splits an inbox id into its table and the real row id.
 * Returns null for anything that is not one of our ids.
 */
export function parseReportId(raw) {
  const id = String(raw || '').trim();
  for (const [source, cfg] of Object.entries(EXTRA_SOURCES)) {
    if (id.startsWith(cfg.prefix)) {
      const realId = id.slice(cfg.prefix.length);
      return UUID.test(realId) ? { source, table: cfg.table, id: realId } : null;
    }
  }
  return UUID.test(id) ? { source: 'user', table: 'user_reports', id } : null;
}

function clip(value, max) {
  const s = value == null ? '' : String(value).trim();
  return s.length > max ? s.slice(0, max) : s;
}

/**
 * Row for reported_messages. `message` is the chat row read by the worker
 * (null when it is gone already); `clientText` is what the app showed.
 * Returns { row } or { error, status }.
 */
export function buildChatReportRow(body, reporter, message) {
  const b = body || {};
  const messageId = clip(b.content_id ?? b.message_id, 64);
  if (!isMessageId(messageId)) return { error: 'Welche Nachricht? Die Kennung fehlt.', status: 400 };
  const world = REPORT_WORLDS.includes(b.world) ? b.world : null;
  if (!reporter || !reporter.id) return { error: 'Bitte melde dich erst an.', status: 401 };
  const text = clip(message ? (message.content || message.message) : '', 4000) ||
    clip(b.content_text, 4000);
  if (!text) return { error: 'Die Nachricht gibt es nicht mehr.', status: 404 };
  const note = clip(b.reason, 500);
  const code = REASON_CODES.includes(b.reason_code) ? b.reason_code : 'other';
  return {
    row: {
      message_id: messageId,
      room_id: clip(message?.room_id ?? b.room_id, 120) || null,
      reporter_id: clip(reporter.id, 80),
      reporter_name: clip(reporter.name, 80) || null,
      target_user: clip(message?.username ?? b.content_author_username, 80) || null,
      author_id: clip(message?.user_id ?? b.content_author_id, 80) || null,
      reason: code,
      notes: note || null,
      world,
      content_snapshot: text,
      message_created_at: message?.created_at || null,
    },
  };
}

/** A reported_messages row in the shape of a user_reports row. */
export function chatReportToInbox(r) {
  const text = r.content_snapshot || '';
  return {
    id: EXTRA_SOURCES.chat.prefix + r.id,
    source: 'chat',
    type: 'content',
    severity: 'medium',
    title: `Chat-Nachricht gemeldet${r.target_user ? ` (von @${r.target_user})` : ''}`,
    body: [text ? `Nachricht: "${text}"` : 'Nachricht: (kein Text gespeichert)',
      r.notes ? `Grund: ${r.notes}` : null].filter(Boolean).join('\n\n'),
    user_id: r.reporter_id || null,
    username: r.reporter_name || r.reporter_id || null,
    target_id: r.message_id || null,
    status: inboxStatus(r.status),
    reviewed_by: r.reviewed_by || null,
    reviewed_at: r.reviewed_at || null,
    resolution_note: r.resolution_note || null,
    created_at: r.created_at,
    context: {
      kind: EXTRA_SOURCES.chat.kind,
      world: r.world || null,
      room_id: r.room_id || null,
      author: r.target_user || null,
      author_id: r.author_id || null,
      reason: r.reason || 'other',
    },
  };
}

/** A reported_comments row in the shape of a user_reports row. */
export function commentReportToInbox(r) {
  return {
    ...chatReportToInbox(r),
    id: EXTRA_SOURCES.comment.prefix + r.id,
    source: 'comment',
    title: `Kommentar gemeldet${r.target_user ? ` (von @${r.target_user})` : ''}`,
    body: [r.content_snapshot ? `Kommentar: "${r.content_snapshot}"` : 'Kommentar: (kein Text gespeichert)',
      r.reason && r.reason !== 'other' ? `Grund: ${REASON_TEXT[r.reason] || r.reason}` : null,
      r.notes ? `Notiz: ${r.notes}` : null].filter(Boolean).join('\n\n'),
    target_id: r.comment_id || null,
    context: {
      kind: EXTRA_SOURCES.comment.kind,
      world: r.world || null,
      post_id: r.post_id || null,
      author: r.target_user || null,
      author_id: r.author_id || null,
      reason: r.reason || 'other',
    },
  };
}

/** A reported_posts row in the shape of a user_reports row. */
export function postReportToInbox(r, post) {
  const text = post ? (post.content || '') : '';
  return {
    id: EXTRA_SOURCES.post.prefix + r.id,
    source: 'post',
    type: 'content',
    severity: 'medium',
    title: `Beitrag gemeldet${r.author_username ? ` (von @${r.author_username})` : ''}`,
    body: [post ? `Beitrag: "${text}"` : 'Beitrag: (nicht mehr vorhanden)',
      r.reason && r.reason !== 'other' ? `Grund: ${REASON_TEXT[r.reason] || r.reason}` : null,
      r.notes ? `Notiz: ${r.notes}` : null].filter(Boolean).join('\n\n'),
    user_id: r.reporter_id || null,
    username: r.reporter_name || r.reporter_id || null,
    target_id: r.post_id || null,
    status: inboxStatus(r.status),
    reviewed_by: r.reviewed_by || null,
    reviewed_at: r.reviewed_at || null,
    resolution_note: r.resolution_note || null,
    created_at: r.created_at,
    context: {
      kind: EXTRA_SOURCES.post.kind,
      world: post?.world || null,
      author: r.author_username || null,
      author_id: post?.user_id || null,
      reason: r.reason || 'other',
    },
  };
}

/** Counts per inbox status and per type over all tables. */
export function countReports(userRows, postRows, chatRows, commentRows) {
  const counts = { open: 0, reviewing: 0, resolved: 0, dismissed: 0 };
  const byType = { bug: 0, content: 0, feedback: 0, voice: 0 };
  for (const x of userRows || []) {
    if (counts[x.status] != null) counts[x.status]++;
    if (byType[x.type] != null) byType[x.type]++;
  }
  for (const x of [...(postRows || []), ...(chatRows || []), ...(commentRows || [])]) {
    counts[inboxStatus(x.status)]++;
    byType.content++;
  }
  return { counts, by_type: byType };
}

/** Newest first, at most `limit`. */
export function mergeReports(lists, limit) {
  return lists.flat()
    .sort((a, b) => Date.parse(b.created_at || 0) - Date.parse(a.created_at || 0))
    .slice(0, limit);
}

async function readRows(path, svcHeaders) {
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${path}`, { headers: svcHeaders });
  if (!r.ok) return { ok: false, status: r.status, rows: [], text: await r.text().catch(() => '') };
  const rows = await r.json().catch(() => []);
  return { ok: true, rows: Array.isArray(rows) ? rows : [] };
}

/**
 * The whole inbox: reports of all tables, filtered by status/type,
 * plus counts that match the list. A missing extra table only drops that
 * source; user_reports failing is an error.
 */
export async function loadReportInbox(svcHeaders, { status, type, limit = 50 } = {}) {
  const wantStatus = status && status !== 'all' ? status : null;
  const wantType = type && type !== 'all' ? type : null;
  const withExtras = !wantType || wantType === 'content';

  let userQ = `user_reports?select=*&order=created_at.desc&limit=${limit}`;
  if (wantStatus) userQ += `&status=eq.${encodeURIComponent(wantStatus)}`;
  if (wantType) userQ += `&type=eq.${encodeURIComponent(wantType)}`;
  const legacy = wantStatus ? legacyStatus(wantStatus) : null;

  const [userList, userAll, postAll, chatAll, commentAll] = await Promise.all([
    readRows(userQ, svcHeaders),
    readRows('user_reports?select=status,type&limit=5000', svcHeaders),
    readRows('reported_posts?select=*&order=created_at.desc&limit=2000', svcHeaders),
    readRows('reported_messages?select=*&order=created_at.desc&limit=2000', svcHeaders),
    readRows('reported_comments?select=*&order=created_at.desc&limit=2000', svcHeaders),
  ]);
  if (!userList.ok) {
    return { error: `Supabase ${userList.status}: ${String(userList.text).slice(0, 200)}` };
  }

  const pick = (rows) => (legacy ? rows.filter((r) => r.status === legacy) : rows);
  let posts = [];
  let chats = [];
  let comments = [];
  if (withExtras && (!wantStatus || legacy)) {
    const postRows = pick(postAll.rows).slice(0, limit);
    const chatRows = pick(chatAll.rows).slice(0, limit);
    // Post text for the shown reports, so admins see what was reported.
    const ids = [...new Set(postRows.map((r) => r.post_id).filter((id) => UUID.test(String(id))))];
    const postsById = {};
    if (ids.length) {
      const res = await readRows(`community_posts?select=id,content,world,username,user_id&id=in.(${ids.join(',')})`, svcHeaders);
      for (const p of res.rows) postsById[p.id] = p;
    }
    posts = postRows.map((r) => postReportToInbox(r, postsById[r.post_id] || null));
    chats = chatRows.map(chatReportToInbox);
    comments = pick(commentAll.rows).slice(0, limit).map(commentReportToInbox);
  }

  const reports = mergeReports([userList.rows, posts, chats, comments], limit);
  const { counts, by_type } = countReports(userAll.rows, postAll.rows, chatAll.rows, commentAll.rows);
  return {
    reports,
    counts,
    by_type,
    sources: { user_reports: userAll.ok, reported_posts: postAll.ok, reported_messages: chatAll.ok, reported_comments: commentAll.ok },
  };
}

/**
 * Sets the status of one report in whichever table it lives.
 * Returns { ok } or { error, status }.
 */
export async function updateReportStatus(svcHeaders, rawId, newStatus, reviewer, note) {
  const ref = parseReportId(rawId);
  if (!ref) return { error: 'Unbekannte Meldung', status: 400 };
  if (!REPORT_STATUSES.includes(newStatus)) return { error: 'status invalid', status: 400 };
  const patch = {
    status: ref.source === 'user' ? newStatus : legacyStatus(newStatus),
    reviewed_by: reviewer,
    reviewed_at: new Date().toISOString(),
  };
  if (note) patch.resolution_note = note;
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${ref.table}?id=eq.${encodeURIComponent(ref.id)}`, {
    method: 'PATCH',
    headers: { ...svcHeaders, 'Prefer': 'return=representation' },
    body: JSON.stringify(patch),
  });
  if (!r.ok) {
    const t = await r.text().catch(() => '');
    return { error: `Supabase ${r.status}: ${t.slice(0, 200)}`, status: 502 };
  }
  const rows = await r.json().catch(() => []);
  if (Array.isArray(rows) && rows.length === 0) return { error: 'Meldung nicht gefunden', status: 404 };
  // Whoever reported hears how it ended, once and without names.
  if (Array.isArray(rows) && rows[0]) await tellReporter(svcHeaders, ref, rows[0], newStatus);
  return { ok: true, ref };
}

const REPORTED = {
  post: 'den Beitrag', chat: 'die Nachricht', comment: 'den Kommentar', user: 'deine Meldung',
};

/** The notice for the person who reported, or null for other states. */
export function reporterNotice(source, newStatus) {
  if (newStatus !== 'resolved' && newStatus !== 'dismissed') return null;
  const what = REPORTED[source] || REPORTED.user;
  return {
    title: 'Deine Meldung wurde bearbeitet',
    body: newStatus === 'resolved'
      ? `Danke für den Hinweis. Das Team hat ${what} geprüft und etwas unternommen.`
      : `Danke für den Hinweis. Das Team hat ${what} geprüft und keinen Verstoß gefunden.`,
  };
}

async function tellReporter(svcHeaders, ref, row, newStatus) {
  const notice = reporterNotice(ref.source, newStatus);
  const who = String(row.reporter_id || row.user_id || '');
  if (!notice || !(UUID.test(who) || /^user_[0-9a-z_]{4,80}$/i.test(who))) return;
  await storeNotice(svcHeaders, who, 'system', notice.title, notice.body, { type: 'report_result' });
}

/** Deletes one report in whichever table it lives. */
export async function deleteReport(svcHeaders, rawId) {
  const ref = parseReportId(rawId);
  if (!ref) return { error: 'Unbekannte Meldung', status: 400 };
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${ref.table}?id=eq.${encodeURIComponent(ref.id)}`, {
    method: 'DELETE',
    headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
  });
  if (!r.ok) {
    const t = await r.text().catch(() => '');
    return { error: `Report-Delete-Fehler: ${r.status} ${t.slice(0, 200)}`, status: 502 };
  }
  return { ok: true, ref };
}

/**
 * Deletes the reports the filter shows, in every table it covers. Reports
 * about posts and chat messages count as "content". Returns { ok, deleted }
 * or { error, status }: a table that failed is never reported as empty.
 */
export async function clearReports(svcHeaders, status, type) {
  const wanted = status && status !== 'all' ? status : null;
  const kind = type && type !== 'all' ? type : null;
  if (wanted && !REPORT_STATUSES.includes(wanted)) return { error: 'Diesen Status gibt es nicht.', status: 400 };
  if (kind && !REPORT_TYPES.includes(kind)) return { error: 'Diese Art gibt es nicht.', status: 400 };
  const extras = !kind || kind === 'content';
  const targets = [
    ['user_reports', [wanted ? `status=eq.${wanted}` : 'id=not.is.null', kind ? `type=eq.${kind}` : ''].filter(Boolean).join('&')],
    ...(extras ? ['reported_posts', 'reported_messages', 'reported_comments'].map((t) =>
      [t, wanted ? `status=eq.${legacyStatus(wanted)}` : 'id=not.is.null']) : []),
  ];
  const results = await Promise.all(targets.map(async ([table, filter]) => {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/${table}?${filter}&select=id`, {
      method: 'DELETE',
      headers: { ...svcHeaders, 'Prefer': 'return=representation' },
    }).catch(() => null);
    const rows = r?.ok ? await r.json().catch(() => []) : [];
    return { table, ok: r?.ok === true, deleted: Array.isArray(rows) ? rows.length : 0 };
  }));
  const deleted = results.reduce((n, x) => n + x.deleted, 0);
  if (results.some((x) => !x.ok)) {
    return { error: `Nicht alle Meldungen ließen sich löschen (${deleted} gelöscht). Bitte nochmal versuchen.`, status: 502 };
  }
  return { ok: true, deleted, results };
}

// ── Chat reports from the live chats (/api/moderation/*) ──────────────

const FLAG_STATUS = { pending: 'open', open: 'open', resolved: 'actioned', dismissed: 'dismissed' };

/** flag ids from the app may come with or without the chat_ prefix. */
export function chatFlagId(raw) {
  const id = String(raw ?? '').trim();
  return id.startsWith(EXTRA_SOURCES.chat.prefix) ? id : EXTRA_SOURCES.chat.prefix + id;
}

/**
 * Stores one report of a chat message. `reporter` is { id, name } from a
 * verified session or the app. The text is read from chat_messages, so the
 * copy is what was really written, not what the reporter claims.
 */
export async function fileChatReport(svcHeaders, body, reporter) {
  const messageId = String(body?.content_id ?? body?.message_id ?? '').trim();
  let message = null;
  if (isMessageId(messageId)) {
    const res = await readRows(
      `chat_messages?id=eq.${encodeURIComponent(messageId)}&select=id,room_id,user_id,username,content,message,created_at&limit=1`,
      svcHeaders);
    message = res.rows[0] || null;
  }
  const built = buildChatReportRow(body, reporter, message);
  if (built.error) return built;
  const row = built.row;

  // The same person reporting the same message twice is one report.
  const dup = await readRows(
    `reported_messages?message_id=eq.${encodeURIComponent(row.message_id)}&reporter_id=eq.${encodeURIComponent(row.reporter_id)}&status=eq.open&select=id&limit=1`,
    svcHeaders);
  if (dup.rows[0]) {
    return { ok: true, already: true, flag_id: EXTRA_SOURCES.chat.prefix + dup.rows[0].id };
  }

  const r = await fetch(`${SUPABASE_URL}/rest/v1/reported_messages`, {
    method: 'POST',
    headers: { ...svcHeaders, 'Content-Type': 'application/json', 'Prefer': 'return=representation' },
    body: JSON.stringify(row),
  });
  if (!r.ok) {
    const t = await r.text().catch(() => '');
    console.error('fileChatReport failed:', r.status, t.slice(0, 200));
    return { error: 'Die Meldung konnte nicht gespeichert werden. Bitte versuch es gleich noch einmal.', status: 502 };
  }
  const saved = await r.json().catch(() => []);
  const id = Array.isArray(saved) && saved[0] ? saved[0].id : null;
  return { ok: true, flag_id: id ? EXTRA_SOURCES.chat.prefix + id : null };
}

/** Reported chat messages for the old flagged-content view. */
export async function listChatFlags(svcHeaders, { world, status = 'pending', limit = 50 } = {}) {
  let q = `reported_messages?select=*&order=created_at.desc&limit=${Math.max(1, Math.min(200, Number(limit) || 50))}`;
  if (world && world !== 'all' && REPORT_WORLDS.includes(world)) q += `&world=eq.${world}`;
  if (status !== 'all') q += `&status=eq.${FLAG_STATUS[status] || 'open'}`;
  const res = await readRows(q, svcHeaders);
  if (!res.ok) return { error: `Supabase ${res.status}`, status: 502 };
  const toFlag = { open: 'pending', reviewed: 'pending', actioned: 'resolved', dismissed: 'dismissed' };
  return {
    flagged_content: res.rows.map((m) => ({
      id: EXTRA_SOURCES.chat.prefix + m.id,
      flag_id: EXTRA_SOURCES.chat.prefix + m.id,
      content_id: m.message_id,
      content_type: 'chat_message',
      content_text: m.content_snapshot || '',
      flagged_by_id: m.reporter_id,
      flagged_by_username: m.reporter_name || m.reporter_id,
      reason: m.notes || m.reason || 'other',
      status: toFlag[m.status] || 'pending',
      created_at: m.created_at,
      content_author_id: m.author_id || null,
      content_author_username: m.target_user || null,
      author_username: m.target_user || null,
      room_id: m.room_id || null,
      world: m.world || null,
      resolved_by: m.reviewed_by || null,
      resolved_at: m.reviewed_at || null,
      resolution_notes: m.resolution_note || null,
    })),
  };
}

/** Stores one report of a comment; the text is read from the database. */
export async function fileCommentReport(svcHeaders, body, reporter) {
  const id = String(body?.comment_id || '').trim();
  if (!UUID.test(id)) return { error: 'Welcher Kommentar? Die Kennung fehlt.', status: 400 };
  const found = await readRows(
    `community_post_comments?id=eq.${id}&select=id,post_id,user_id,username,content,community_posts(world)&limit=1`,
    svcHeaders);
  if (!found.ok) return { error: 'Das geht gerade nicht. Bitte gleich noch einmal.', status: 502 };
  const c = found.rows[0];
  if (!c) return { error: 'Den Kommentar gibt es nicht mehr.', status: 404 };
  const r = await fetch(`${SUPABASE_URL}/rest/v1/reported_comments`, {
    method: 'POST',
    headers: { ...svcHeaders, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
    body: JSON.stringify({
      comment_id: id,
      post_id: c.post_id,
      world: c.community_posts?.world || null,
      reporter_id: clip(reporter.id, 80),
      reporter_name: clip(reporter.name, 80) || null,
      target_user: clip(c.username, 80) || null,
      author_id: c.user_id || null,
      content_snapshot: clip(c.content, 4000),
      reason: REASON_CODES.includes(body.reason) ? body.reason : 'other',
      notes: clip(body.notes, 500) || null,
    }),
  });
  // 409: the same person has an open report of this comment already.
  if (r.status === 409) return { ok: true, already: true };
  if (!r.ok) {
    console.error('fileCommentReport failed:', r.status);
    return { error: 'Die Meldung konnte nicht gespeichert werden. Bitte versuch es gleich noch einmal.', status: 502 };
  }
  return { ok: true };
}

const COMMUNITY = {
  post: { table: 'community_posts', report: 'reported_posts', column: 'post_id', what: 'Beitrag' },
  comment: { table: 'community_post_comments', report: 'reported_comments', column: 'comment_id', what: 'Kommentar' },
};

/** The post or comment the team wants to remove, or { error, status }. */
export async function findCommunityItem(svcHeaders, kind, id) {
  const cfg = COMMUNITY[kind];
  if (!cfg || !UUID.test(String(id || ''))) return { error: 'Was soll entfernt werden?', status: 400 };
  const r = await readRows(`${cfg.table}?id=eq.${id}&select=*&limit=1`, svcHeaders);
  if (!r.ok) return { error: 'Das geht gerade nicht. Bitte gleich noch einmal.', status: 502 };
  if (!r.rows[0]) return { error: `Der ${cfg.what} ist schon weg.`, status: 404 };
  return { row: r.rows[0], what: cfg.what };
}

/**
 * Removes a post or comment for everybody, tells the author why and closes
 * the open reports about it. Rights are checked by the caller.
 */
export async function removeCommunityItem(svcHeaders, kind, row, { reason, reviewer }) {
  const cfg = COMMUNITY[kind];
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${cfg.table}?id=eq.${row.id}`, {
    method: 'DELETE', headers: { ...svcHeaders, 'Prefer': 'return=representation' },
  });
  const gone = r.ok ? await r.json().catch(() => []) : [];
  if (!Array.isArray(gone) || gone.length === 0) {
    return { error: 'Das Entfernen hat nicht geklappt. Bitte gleich noch einmal.', status: 502 };
  }
  if (row.user_id) {
    await storeNotice(svcHeaders, String(row.user_id), 'system', `Dein ${cfg.what} wurde entfernt`,
      `Grund: ${reason}`, { type: 'content_removed' });
  }
  const open = await readRows(`${cfg.report}?${cfg.column}=eq.${row.id}&status=in.(open,reviewed)&select=id`, svcHeaders);
  const prefix = EXTRA_SOURCES[kind].prefix;
  await Promise.all(open.rows.map((x) =>
    updateReportStatus(svcHeaders, prefix + x.id, 'resolved', reviewer, `Entfernt: ${reason}`)));
  return { ok: true, closed: open.rows.length };
}
