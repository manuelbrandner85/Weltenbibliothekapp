// Stage of a live room: who may speak, the topic, recording and streaming.
//
// The stage lives in the room metadata, next to "your turn". Only the
// server writes room metadata, so every phone can trust it. Modes:
//   open  - everybody may speak (the old behaviour)
//   talk  - talk show: the leader and up to MAX_GUESTS guests on the stage
//   event - event: like talk, the audience asks through the question round
// In talk and event mode the worker takes the right to publish from
// everybody who is not on the stage (team members keep it).

export const STAGE_MODES = ['open', 'talk', 'event'];
export const MAX_GUESTS = 4;
export const MAX_TOPIC = 80;
export const MAX_MOMENT_LABEL = 80;

function cleanLine(v, max) {
  return String(v ?? '').replace(/[\u0000-\u001F\u007F]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, max);
}

/// Room metadata as an object; unknown or broken metadata gives {}.
export function parseMetadata(metadata) {
  if (typeof metadata !== 'string' || !metadata) return {};
  try {
    const m = JSON.parse(metadata);
    return m && typeof m === 'object' && !Array.isArray(m) ? m : {};
  } catch (_) {
    return {};
  }
}

/// The stage part of the metadata, always complete and valid.
export function stageOf(metadata) {
  const m = typeof metadata === 'string' ? parseMetadata(metadata) : (metadata || {});
  const mode = STAGE_MODES.includes(m.mode) ? m.mode : 'open';
  const guests = Array.isArray(m.guests)
    ? [...new Set(m.guests.filter((g) => typeof g === 'string' && g && g.length <= 200))].slice(0, MAX_GUESTS)
    : [];
  return { mode, topic: cleanLine(m.topic, MAX_TOPIC), guests };
}

/// Applies a change from the leader. Returns { stage } or { error }.
/// [present] are the identities in the room; guests must be there.
export function changeStage(current, patch, present) {
  const s = stageOf(current);
  const p = patch && typeof patch === 'object' ? patch : {};
  if (p.mode !== undefined) {
    if (!STAGE_MODES.includes(p.mode)) return { error: 'Diese Art von Live gibt es nicht.' };
    s.mode = p.mode;
  }
  if (p.topic !== undefined) s.topic = cleanLine(p.topic, MAX_TOPIC);
  const here = new Set(Array.isArray(present) ? present : []);
  if (typeof p.addGuest === 'string' && p.addGuest) {
    if (!here.has(p.addGuest)) return { error: 'Diese Person ist nicht mehr im Live.' };
    if (!s.guests.includes(p.addGuest)) {
      if (s.guests.length >= MAX_GUESTS) {
        return { error: `Auf der Bühne ist Platz für ${MAX_GUESTS} Gäste.` };
      }
      s.guests.push(p.addGuest);
    }
  }
  if (typeof p.removeGuest === 'string') {
    s.guests = s.guests.filter((g) => g !== p.removeGuest);
  }
  // People who left lose their seat.
  if (present) s.guests = s.guests.filter((g) => here.has(g));
  if (s.mode === 'open') s.guests = [];
  return { stage: s };
}

/// Metadata with a new stage, keeping everything else (turn).
export function withStage(metadata, stage) {
  const m = parseMetadata(metadata);
  const s = stageOf(stage);
  return JSON.stringify({ ...m, mode: s.mode, topic: s.topic, guests: s.guests });
}

/// Metadata with a new turn, keeping the stage.
export function withTurn(metadata, identity, nowMs = Date.now()) {
  const m = parseMetadata(metadata);
  delete m.turn;
  delete m.turnAt;
  return JSON.stringify(identity ? { ...m, turn: identity, turnAt: nowMs } : { ...m, turn: '' });
}

/// Id of a picture shown in the live (participant attribute showPic): only
/// files from our own upload route, else ''.
export function shownPictureId(url) {
  const m = /^https:\/\/[^/?#]+\/api\/media\/file\/media\/[^/?#]+\/([0-9a-f-]{36})\.(?:jpg|png|gif|webp)$/
    .exec(typeof url === 'string' && url.length <= 400 ? url : '');
  return m ? m[1] : '';
}

/// Metadata with a picture made small (or big again). Pictures start big;
/// the list holds the ones the team made small.
export function withPictureSize(metadata, pictureId, small) {
  const m = parseMetadata(metadata);
  const list = (Array.isArray(m.smallPics) ? m.smallPics : [])
    .filter((x) => typeof x === 'string' && x !== pictureId);
  if (small) list.push(pictureId);
  return JSON.stringify({ ...m, smallPics: list.slice(-12) });
}

/// May [identity] speak on this stage? The leader and guests may; in open
/// mode everybody. Team members are checked by the caller.
export function maySpeakOnStage(stage, identity, leader) {
  const s = stageOf(stage);
  if (s.mode === 'open') return true;
  if (identity && identity === leader) return true;
  return s.guests.includes(identity);
}

/// World of a room name like "wb-materie-live".
export function worldOfRoom(roomName) {
  const m = String(roomName || '').match(/(?:^|-)(materie|energie|vorhang|ursprung)(?:-|$)/);
  return m ? m[1] : '';
}

/// Egress (recording, streaming) needs the egress runner on the LiveKit
/// server. Until it runs, LIVEKIT_EGRESS_READY stays unset and the app
/// hides the buttons instead of offering something that cannot work.
export function egressReady(env) {
  return String(env?.LIVEKIT_EGRESS_READY || '').trim().toLowerCase() === 'true';
}

/// Checks the address of a live stream server (RTMP). Returns the full
/// address with key or null. Only rtmp(s), no local or private hosts.
export function streamTarget(serverUrl, streamKey) {
  const url = String(serverUrl || '').trim();
  const key = String(streamKey || '').trim();
  if (!url || !key || url.length > 300 || key.length > 300) return null;
  if (!/^[A-Za-z0-9_\-.=?&]+$/.test(key)) return null;
  let u;
  try {
    u = new URL(url);
  } catch (_) {
    return null;
  }
  if (u.protocol !== 'rtmp:' && u.protocol !== 'rtmps:') return null;
  const host = u.hostname.toLowerCase();
  if (!host.includes('.') || host === 'localhost' || /^\d+\.\d+\.\d+\.\d+$/.test(host)
      || host.endsWith('.local') || host.endsWith('.internal')) {
    return null;
  }
  if (u.username || u.password) return null;
  return `${url.replace(/\/+$/, '')}/${key}`;
}

/// Time in seconds from LiveKit (nanoseconds as string or number).
function nsToMs(v) {
  const n = Number(v);
  if (!Number.isFinite(n) || n <= 0) return 0;
  // Nanoseconds since 1970 are far above 1e15.
  return n > 1e15 ? Math.round(n / 1e6) : n > 1e12 ? n : n * 1000;
}

/// Row for live_recordings from an "egress_ended" webhook, or null when
/// the egress did not produce a file (failed, stream only).
export function recordingRowFromEgress(ev, { publicBase = '' } = {}) {
  const info = ev?.egressInfo || ev?.egress_info || ev?.egress;
  if (!info || typeof info !== 'object') return null;
  const egressId = String(info.egress_id || info.egressId || '');
  const roomName = String(info.room_name || info.roomName || '');
  if (!egressId || !roomName) return null;
  const status = String(info.status ?? '');
  // 3 = EGRESS_COMPLETE in the protobuf enum.
  if (!(status === 'EGRESS_COMPLETE' || status === '3')) return null;
  const files = info.file_results || info.fileResults || (info.file ? [info.file] : []);
  const file = Array.isArray(files) ? files.find((f) => f && (f.location || f.filename)) : null;
  if (!file) return null;
  let location = String(file.location || '');
  if (!/^https:\/\//i.test(location)) {
    const name = String(file.filename || '').replace(/^\/+/, '');
    const base = String(publicBase || '').replace(/\/+$/, '');
    location = base && name ? `${base}/${name.split('/').map(encodeURIComponent).join('/')}` : '';
  }
  if (!location) return null;
  const startMs = nsToMs(file.started_at ?? file.startedAt ?? info.started_at ?? info.startedAt);
  const endMs = nsToMs(file.ended_at ?? file.endedAt ?? info.ended_at ?? info.endedAt);
  const durNs = Number(file.duration ?? 0);
  const durationSec = Number.isFinite(durNs) && durNs > 0
    ? Math.round(durNs / 1e9)
    : (startMs && endMs ? Math.round((endMs - startMs) / 1000) : 0);
  return {
    egress_id: egressId,
    room_name: roomName,
    world: worldOfRoom(roomName),
    started_at: new Date(startMs || Date.now()).toISOString(),
    ended_at: endMs ? new Date(endMs).toISOString() : null,
    duration_sec: Math.max(0, durationSec),
    recording_url: location,
  };
}

/// Highlights of a recording from the moments the leader marked during it.
export function highlightsFrom(moments, startedAtIso, durationSec) {
  const start = Date.parse(startedAtIso || '');
  if (!Number.isFinite(start)) return [];
  const out = [];
  for (const m of Array.isArray(moments) ? moments : []) {
    const at = Date.parse(m?.at || '');
    if (!Number.isFinite(at)) continue;
    const sec = Math.round((at - start) / 1000);
    if (sec < 0 || (durationSec > 0 && sec > durationSec)) continue;
    const text = cleanLine(m.label, MAX_MOMENT_LABEL);
    if (text) out.push({ timestamp_sec: sec, text });
  }
  return out.sort((a, b) => a.timestamp_sec - b.timestamp_sec).slice(0, 50);
}

export function cleanMomentLabel(v) {
  return cleanLine(v, MAX_MOMENT_LABEL);
}
