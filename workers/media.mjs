// Media storage (R2): authenticated uploads and public delivery.
//
// R2 is billed per use, so every upload needs a verified Supabase user, a
// known file type, a size limit and a per-user storage quota.

const MB = 1024 * 1024;
export const USER_QUOTA_BYTES = 250 * MB;
const MAX_BYTES = { image: 5 * MB, audio: 10 * MB, video: 50 * MB };
const FORM_OVERHEAD_BYTES = 64 * 1024;
export const MEDIA_ROUTE = '/api/media/file/';
// Only keys written by this version. Older objects in the bucket carry a content
// type chosen by the client, so they could be HTML.
const PUBLIC_KEY = /^((media|voice)\/[\w-]+\/[0-9a-f-]{36}\.\w+|module-covers\/\w+\/[\w-]+\.png|podcast-covers\/[0-9a-f-]{36}-\d+\.png)$/;

class UploadError extends Error {
  constructor(message, status) {
    super(message);
    this.status = status;
  }
}

/**
 * Detects the type from the file content. The app sends no usable MIME type,
 * and trusting the client would allow uploading HTML or scripts.
 * @returns {{mime: string, ext: string, kind: string}|null}
 */
export function detectType(bytes, voice = false) {
  const text = (from, to) => String.fromCharCode(...bytes.subarray(from, to));
  const type = (kind, ext, mime = `${kind}/${ext}`) => ({ kind, ext, mime });
  if (bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) return type('image', 'jpg', 'image/jpeg');
  if (text(0, 8) === '\x89PNG\r\n\x1a\n') return type('image', 'png');
  if (/^GIF8[79]a$/.test(text(0, 6))) return type('image', 'gif');
  if (text(0, 4) === 'RIFF' && text(8, 12) === 'WEBP') return type('image', 'webp');
  if (text(0, 4) === 'RIFF' && text(8, 12) === 'WAVE') return type('audio', 'wav');
  if (text(0, 4) === 'OggS') return type('audio', 'ogg');
  if (text(0, 3) === 'ID3') return type('audio', 'mp3', 'audio/mpeg');
  // MP4 and WebM are containers for both audio and video.
  if (text(4, 8) === 'ftyp') {
    // HEIC and AVIF photos share the container, but many devices cannot show them.
    if (/^(hei|hev|mif|msf|avi)/.test(text(8, 12))) return null;
    return voice || text(8, 11) === 'M4A' ? type('audio', 'm4a', 'audio/mp4') : type('video', 'mp4');
  }
  if (text(0, 4) === '\x1aE\xdf\xa3') return type(voice ? 'audio' : 'video', 'webm');
  if (bytes[0] === 0xff && (bytes[1] & 0xf6) === 0xf0) return type('audio', 'aac');
  if (bytes[0] === 0xff && (bytes[1] & 0xe6) === 0xe2) return type('audio', 'mp3', 'audio/mpeg');
  return null;
}

/** One IPv6 connection owns a whole /64 network, so use only that part. */
export function rateLimitKey(ip) {
  if (!ip.includes(':')) return ip;
  const [head, tail] = ip.split('::').map((part) => (part ? part.split(':') : []));
  const gap = tail ? Array(8 - head.length - tail.length).fill('0') : [];
  return [...head, ...gap, ...(tail || [])].slice(0, 4).join(':');
}

async function assertQuota(bucket, prefix, size) {
  const stored = await bucket.list({ prefix });
  const used = stored.objects.reduce((sum, object) => sum + object.size, 0);
  if (stored.truncated || used + size > USER_QUOTA_BYTES) {
    throw new UploadError('Dein Speicherplatz für Uploads ist voll', 429);
  }
}

export function publicMediaUrl(request, key) {
  return new URL(MEDIA_ROUTE + key, request.url).toString();
}

/**
 * Stores the uploaded file and returns its key.
 * @param user verified Supabase JWT payload or null
 * @param folder 'media' or 'voice'
 */
async function storeUpload(request, bucket, user, folder, limiter) {
  if (!bucket) throw new UploadError('Kein R2-Bucket konfiguriert', 503);
  // The public anon key is a valid JWT too, but has no user behind it.
  if (user?.role !== 'authenticated' || !/^[\w-]+$/.test(user.sub || '')) {
    throw new UploadError('Anmeldung erforderlich. Bitte App aktualisieren oder neu starten.', 401);
  }
  // Anonymous accounts are free to create, so the user quota alone is no cap.
  if (!limiter) throw new UploadError('Upload-Limit nicht konfiguriert', 503);
  const key = rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown');
  if (!(await limiter.limit({ key })).success) {
    throw new UploadError('Zu viele Uploads. Bitte kurz warten.', 429);
  }
  const voice = folder === 'voice';
  // Check before reading the body. Without a length the size is unknown.
  const limit = voice ? MAX_BYTES.audio : MAX_BYTES.video;
  const length = Number(request.headers.get('Content-Length'));
  if (!length) throw new UploadError('Content-Length fehlt', 411);
  if (length > limit + FORM_OVERHEAD_BYTES) throw new UploadError('Datei ist zu groß', 413);

  const form = await request.formData().catch(() => null);
  const file = form?.get('file') || (voice && form?.get('audio'));
  if (!file || typeof file === 'string' || !file.size) throw new UploadError('Keine Datei', 400);

  const type = detectType(new Uint8Array(await file.slice(0, 16).arrayBuffer()), voice);
  if (!type || (voice && type.kind !== 'audio')) throw new UploadError('Dateityp nicht erlaubt', 415);
  if (file.size > MAX_BYTES[type.kind]) throw new UploadError('Datei ist zu groß', 413);

  const prefix = `${folder}/${user.sub}/`;
  await assertQuota(bucket, prefix, file.size);
  const objectKey = `${prefix}${crypto.randomUUID()}.${type.ext}`;
  await bucket.put(objectKey, file.stream(), { httpMetadata: { contentType: type.mime } });
  return objectKey;
}

/** Runs an upload and maps the result to { status, body }. */
export async function handleUpload(request, bucket, user, folder, limiter) {
  try {
    const key = await storeUpload(request, bucket, user, folder, limiter);
    const url = publicMediaUrl(request, key);
    return { status: 200, body: { media_url: url, url, key } };
  } catch (error) {
    if (error instanceof UploadError) return { status: error.status, body: error.message };
    console.error('media upload failed:', error.message);
    return { status: 500, body: 'Upload fehlgeschlagen' };
  }
}

/** Delivers a stored file. Supports Range, which audio and video players need. */
export async function serveMedia(request, bucket, key) {
  const headers = new Headers({
    'Access-Control-Allow-Origin': '*',
    'X-Content-Type-Options': 'nosniff',
    'Content-Security-Policy': "default-src 'none'; sandbox",
  });
  const fail = (status) => new Response(null, { status, headers });
  if (!bucket) return fail(503);
  if (!PUBLIC_KEY.test(key)) return fail(404);

  if (request.method === 'HEAD') {
    const head = await bucket.head(key);
    if (!head) return fail(404);
    setObjectHeaders(headers, head);
    headers.set('Content-Length', String(head.size));
    return new Response(null, { headers });
  }

  const wantsRange = request.headers.has('Range');
  let object;
  try {
    object = await bucket.get(key, {
      onlyIf: request.headers,
      ...(wantsRange && { range: request.headers }),
    });
  } catch (error) {
    console.error('media read failed:', error.message);
    return fail(wantsRange ? 416 : 500);
  }
  if (!object) return fail(404);
  setObjectHeaders(headers, object);
  if (!object.body) return fail(304);
  if (!wantsRange || !object.range) return new Response(object.body, { headers });

  const { suffix } = object.range;
  const offset = suffix ? Math.max(object.size - suffix, 0) : object.range.offset ?? 0;
  const length = suffix ? object.size - offset : object.range.length ?? object.size - offset;
  headers.set('Content-Range', `bytes ${offset}-${offset + length - 1}/${object.size}`);
  headers.set('Content-Length', String(length));
  return new Response(object.body, { status: 206, headers });
}

function setObjectHeaders(headers, object) {
  object.writeHttpMetadata(headers);
  headers.set('ETag', object.httpEtag);
  headers.set('Accept-Ranges', 'bytes');
  // Keys are random and never reused, so files can be cached for good.
  headers.set('Cache-Control', 'public, max-age=31536000, immutable');
}
