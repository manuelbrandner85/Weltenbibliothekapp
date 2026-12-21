// Size and camera data (EXIF) of an image, read from the first bytes of the
// file. JPEG, PNG, WebP and GIF; everything else yields only what is known.

const ORIENTATION = {
  1: 'normal', 2: 'gespiegelt', 3: '180° gedreht', 4: 'senkrecht gespiegelt',
  5: 'gespiegelt und 90° gedreht', 6: '90° nach rechts gedreht',
  7: 'gespiegelt und 270° gedreht', 8: '90° nach links gedreht',
};
const TYPE_SIZE = { 1: 1, 2: 1, 3: 2, 4: 4, 5: 8, 7: 1, 9: 4, 10: 8 };

const ascii = (b, at, n) => String.fromCharCode(...b.subarray(at, at + n));

/** All tags of one directory as Map(tag -> value or list of values). */
function readIfd(view, base, offset, little) {
  const tags = new Map();
  const at = base + offset;
  if (offset <= 0 || at + 2 > view.byteLength) return tags;
  const count = Math.min(view.getUint16(at, little), 256);
  for (let i = 0; i < count; i++) {
    const e = at + 2 + i * 12;
    if (e + 12 > view.byteLength) break;
    const type = view.getUint16(e + 2, little);
    const n = view.getUint32(e + 4, little);
    const size = TYPE_SIZE[type];
    if (!size || n === 0 || n > 2048) continue;
    const p = size * n <= 4 ? e + 8 : base + view.getUint32(e + 8, little);
    if (p + size * n > view.byteLength) continue;
    let value;
    if (type === 2) {
      value = new TextDecoder().decode(new Uint8Array(view.buffer, view.byteOffset + p, n)).replace(/\0[^]*$/, '').trim();
    } else {
      const one = (q) => {
        switch (type) {
          case 3: return view.getUint16(q, little);
          case 4: return view.getUint32(q, little);
          case 9: return view.getInt32(q, little);
          case 5: return view.getUint32(q, little) / (view.getUint32(q + 4, little) || NaN);
          case 10: return view.getInt32(q, little) / (view.getInt32(q + 4, little) || NaN);
          default: return view.getUint8(q);
        }
      };
      const list = Array.from({ length: n }, (_, k) => one(p + k * size));
      value = n === 1 ? list[0] : list;
    }
    tags.set(view.getUint16(e, little), value);
  }
  return tags;
}

function degrees(value, ref) {
  if (!Array.isArray(value) || value.length < 3 || !value.every(Number.isFinite)) return null;
  const d = value[0] + value[1] / 60 + value[2] / 3600;
  return Number((/[SW]/i.test(ref || '') ? -d : d).toFixed(6));
}

/** EXIF block that starts with the TIFF header ("II*\0" or "MM\0*"). */
export function parseExif(bytes) {
  const out = {};
  if (bytes.length < 8) return out;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const order = ascii(bytes, 0, 2);
  if (order !== 'II' && order !== 'MM') return out;
  const little = order === 'II';
  if (view.getUint16(2, little) !== 42) return out;
  const main = readIfd(view, 0, view.getUint32(4, little), little);
  const photo = readIfd(view, 0, Number(main.get(0x8769)) || 0, little);
  const gps = readIfd(view, 0, Number(main.get(0x8825)) || 0, little);
  const put = (key, value) => {
    if (value !== undefined && value !== null && value !== '' && !Number.isNaN(value)) out[key] = value;
  };
  put('Make', main.get(0x010f));
  put('Model', main.get(0x0110));
  put('DateTime', photo.get(0x9003) || main.get(0x0132));
  put('Software', main.get(0x0131));
  put('Orientation', ORIENTATION[main.get(0x0112)]);
  const exposure = photo.get(0x829a);
  if (exposure > 0 && Number.isFinite(exposure)) put('ExposureTime', exposure < 1 ? `1/${Math.round(1 / exposure)} s` : `${exposure} s`);
  const f = photo.get(0x829d);
  if (f > 0 && Number.isFinite(f)) put('FNumber', `f/${Number(f.toFixed(1))}`);
  const iso = photo.get(0x8827);
  put('ISO', Array.isArray(iso) ? iso[0] : iso);
  const flash = photo.get(0x9209);
  if (Number.isInteger(flash)) put('Flash', flash & 1 ? 'ja' : 'nein');
  put('GPSLatitude', degrees(gps.get(2), gps.get(1)));
  put('GPSLongitude', degrees(gps.get(4), gps.get(3)));
  return out;
}

function parseJpeg(b) {
  const view = new DataView(b.buffer, b.byteOffset, b.byteLength);
  let at = 2;
  const out = { width: null, height: null, exif: {} };
  while (at + 4 <= b.length) {
    if (b[at] !== 0xff) break;
    const marker = b[at + 1];
    if (marker === 0xff) { at++; continue; }
    if (marker === 0xda || marker === 0xd9) break;
    const size = view.getUint16(at + 2);
    if (size < 2) break;
    if (marker === 0xe1 && ascii(b, at + 4, 6) === 'Exif\0\0') {
      out.exif = parseExif(b.subarray(at + 10, Math.min(at + 2 + size, b.length)));
    } else if (marker >= 0xc0 && marker <= 0xcf && ![0xc4, 0xc8, 0xcc].includes(marker) && at + 9 <= b.length) {
      out.height = view.getUint16(at + 5);
      out.width = view.getUint16(at + 7);
      break;
    }
    at += 2 + size;
  }
  return out;
}

function parsePng(b) {
  const view = new DataView(b.buffer, b.byteOffset, b.byteLength);
  const out = { width: view.getUint32(16), height: view.getUint32(20), exif: {} };
  let at = 8;
  while (at + 12 <= b.length) {
    const size = view.getUint32(at);
    if (ascii(b, at + 4, 4) === 'eXIf') {
      out.exif = parseExif(b.subarray(at + 8, Math.min(at + 8 + size, b.length)));
      break;
    }
    at += 12 + size;
  }
  return out;
}

function parseWebp(b) {
  const view = new DataView(b.buffer, b.byteOffset, b.byteLength);
  const kind = ascii(b, 12, 4);
  if (kind === 'VP8X') {
    const u24 = (p) => b[p] | (b[p + 1] << 8) | (b[p + 2] << 16);
    return { width: u24(24) + 1, height: u24(27) + 1, exif: {} };
  }
  if (kind === 'VP8 ') return { width: view.getUint16(26, true) & 0x3fff, height: view.getUint16(28, true) & 0x3fff, exif: {} };
  if (kind === 'VP8L') {
    const bits = view.getUint32(21, true);
    return { width: (bits & 0x3fff) + 1, height: ((bits >>> 14) & 0x3fff) + 1, exif: {} };
  }
  return { width: null, height: null, exif: {} };
}

/** { width, height, exif } of the first bytes of an image file. */
export function readImageMeta(bytes) {
  const none = { width: null, height: null, exif: {} };
  if (!bytes || bytes.length < 32) return none;
  try {
    if (bytes[0] === 0xff && bytes[1] === 0xd8) return parseJpeg(bytes);
    if (ascii(bytes, 1, 3) === 'PNG') return parsePng(bytes);
    if (ascii(bytes, 0, 4) === 'RIFF' && ascii(bytes, 8, 4) === 'WEBP') return parseWebp(bytes);
    if (ascii(bytes, 0, 3) === 'GIF') {
      return { width: bytes[6] | (bytes[7] << 8), height: bytes[8] | (bytes[9] << 8), exif: {} };
    }
  } catch (_) { /* damaged header: nothing readable */ }
  return none;
}
