import test from 'node:test';
import assert from 'node:assert/strict';
import { sign } from '../.github/scripts/update_manifest.mjs';
import { verified, withoutStages } from '../.github/scripts/rollout_now.mjs';

const secret = 'only-for-this-test';
const manifest = JSON.stringify({ package: 'com.myapp.mobile', version: '5.82.0', versionCode: 1,
  sha256: 'a'.repeat(64), size: 5, url: 'https://example.org/a.apk', releasedAt: '2026-12-20T20:00:00Z' });
const row = (x = {}) => ({ rollout_immediate: true, update_manifest: manifest,
  update_signature: sign(secret, manifest), ...x });

test('the release time is removed and the rest stays signed as it was', () => {
  const out = withoutStages(secret, row(), '5.82.0');
  const { releasedAt, ...rest } = JSON.parse(manifest);
  assert.deepEqual(JSON.parse(out.update_manifest), rest);
  assert.ok(verified(secret, out.update_manifest, out.update_signature));
  assert.equal(withoutStages(secret, row(out), '5.82.0'), null);
});

test('a changed manifest is never signed again', () => {
  assert.throws(() => withoutStages(secret, row({ update_manifest: manifest.replace('example', 'evil') }), '5.82.0'));
  assert.throws(() => withoutStages(secret, row({ update_signature: null }), '5.82.0'));
});

test('nothing happens without the switch or for another version', () => {
  assert.equal(withoutStages(secret, row({ rollout_immediate: false }), '5.82.0'), null);
  assert.equal(withoutStages(secret, row(), '5.83.0'), null);
});
