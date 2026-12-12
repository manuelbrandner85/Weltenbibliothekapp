// Run: node --test workers/media.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { USER_QUOTA_BYTES, detectType, handleUpload, rateLimitKey, serveMedia } from './media.mjs';

const USER = { role: 'authenticated', sub: '11111111-2222-3333-4444-555555555555' };
const PNG = Buffer.from('\x89PNG\r\n\x1a\nrest-of-file', 'latin1');
const M4A = Buffer.from('\0\0\0\x18ftypisomrest-of-file', 'latin1');

const limit = (success) => ({ limit: async () => ({ success }) });

function fakeBucket(stored = []) {
  return {
    puts: [],
    list: async () => ({ objects: stored, truncated: false }),
    async put(key, _body, options) {
      this.puts.push({ key, type: options.httpMetadata.contentType });
    },
  };
}

async function upload(bytes, { bucket = fakeBucket(), user = USER, folder = 'media', length, limiter = limit(true) } = {}) {
  const form = new FormData();
  form.set('file', new Blob([bytes]), '../../evil.html');
  const raw = new Response(form);
  const body = await raw.arrayBuffer();
  const request = new Request('https://api.test/api/media/upload', {
    method: 'POST',
    body,
    headers: {
      'Content-Type': raw.headers.get('Content-Type'),
      'Content-Length': String(length ?? body.byteLength),
    },
  });
  return { ...(await handleUpload(request, bucket, user, folder, limiter)), bucket };
}

test('stores an image under a random key of the user', async () => {
  const { status, body, bucket } = await upload(PNG);
  assert.equal(status, 200);
  assert.match(body.key, new RegExp(`^media/${USER.sub}/[0-9a-f-]{36}\\.png$`));
  assert.equal(body.url, `https://api.test/api/media/file/${body.key}`);
  assert.deepEqual(bucket.puts, [{ key: body.key, type: 'image/png' }]);
});

test('stores a voice message as audio', async () => {
  const { bucket } = await upload(M4A, { folder: 'voice' });
  assert.equal(bucket.puts[0].type, 'audio/mp4');
});

// The app records voice messages as raw AAC (ADTS), see android_voice_recorder.dart.
const ADTS = Buffer.from([0xff, 0xf1, 0x50, 0x80, 0x02, 0x1f, 0xfc, 0x21, 0, 0, 0, 0, 0, 0, 0, 0]);

test('stores a recorded AAC voice message', async () => {
  const { status, body, bucket } = await upload(ADTS, { folder: 'voice' });
  assert.equal(status, 200);
  assert.match(body.key, new RegExp(`^voice/${USER.sub}/[0-9a-f-]{36}\\.aac$`));
  assert.deepEqual(bucket.puts, [{ key: body.key, type: 'audio/aac' }]);
});

test('voice messages up to 10 MB pass, larger ones are rejected', async () => {
  const nine = Buffer.concat([ADTS, Buffer.alloc(9 * 1024 * 1024)]);
  assert.equal((await upload(nine, { folder: 'voice' })).status, 200);
  const eleven = Buffer.concat([ADTS, Buffer.alloc(11 * 1024 * 1024)]);
  assert.equal((await upload(eleven, { folder: 'voice' })).status, 413);
});

test('rejects bad uploads without storing anything', async () => {
  const full = fakeBucket([{ size: USER_QUOTA_BYTES }]);
  const cases = [
    [401, PNG, { user: null }],
    [401, PNG, { user: { role: 'anon' } }],
    [411, PNG, { length: 0 }],
    [413, PNG, { length: 60 * 1024 * 1024 }],
    [413, Buffer.concat([PNG, Buffer.alloc(5 * 1024 * 1024)]), {}],
    [415, Buffer.from('<html><script>alert(1)</script>'), {}],
    [415, PNG, { folder: 'voice' }],
    [429, PNG, { bucket: full }],
    [429, PNG, { limiter: limit(false) }],
    [503, PNG, { limiter: null }],
    [503, PNG, { bucket: null }],
  ];
  for (const [expected, bytes, options] of cases) {
    const { status, bucket } = await upload(bytes, options);
    assert.equal(status, expected);
    assert.equal(bucket?.puts.length ?? 0, 0);
  }
});

test('groups IPv6 addresses by network', () => {
  assert.equal(rateLimitKey('203.0.113.7'), '203.0.113.7');
  assert.equal(rateLimitKey('2001:db8:1:2:3:4:5:6'), '2001:db8:1:2');
  assert.equal(rateLimitKey('2001:db8::6'), '2001:db8:0:0');
});

test('does not treat HEIC photos as video', () => {
  assert.equal(detectType(Buffer.from('\0\0\0\x18ftypheic', 'latin1')), null);
});

test('only serves keys written by this version', async () => {
  for (const key of ['private/x.png', 'media/1700000000000_old.html', 'module-covers/a/../x.png']) {
    const response = await serveMedia(new Request('https://api.test/'), {}, key);
    assert.equal(response.status, 404);
  }
});
