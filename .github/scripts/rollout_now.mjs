// Offers the current release to every device at once. Builds up to 5.81 only
// know the staged rollout, which depends on `releasedAt` in the signed
// manifest; without that field they offer the update to everybody.
//
// Nothing from the database is trusted: the manifest is only signed again
// when its present signature is valid and it describes this version. The
// file, its checksum and its address stay exactly as they were signed.
//
//   MANIFEST_SECRET=... node rollout_now.mjs <version> < row.json
//     -> {"update_manifest":"...","update_signature":"..."} or nothing to do
import crypto from 'node:crypto';
import { readFileSync } from 'node:fs';
import { keyPair, sign } from './update_manifest.mjs';

export function verified(secret, text, signature) {
  if (!text || !signature) return false;
  const pub = crypto.createPublicKey(keyPair(secret).priv);
  return crypto.verify('sha256', Buffer.from(text, 'utf8'),
    { key: pub, dsaEncoding: 'ieee-p1363' }, Buffer.from(signature, 'base64'));
}

/** Returns the new manifest pair, or null when there is nothing to do. */
export function withoutStages(secret, row, version) {
  if (row?.rollout_immediate !== true || !row.update_manifest) return null;
  if (!verified(secret, row.update_manifest, row.update_signature)) {
    throw new Error('Unterschrift der vorhandenen Update-Angaben ist ungueltig');
  }
  const m = JSON.parse(row.update_manifest);
  if (m.version !== version || !('releasedAt' in m)) return null;
  delete m.releasedAt;
  const text = JSON.stringify(m);
  return { update_manifest: text, update_signature: sign(secret, text) };
}

if (process.argv[1] && import.meta.url.endsWith('/' + process.argv[1].split(/[\\/]/).pop())) {
  const row = JSON.parse(readFileSync(0, 'utf8'))[0];
  const out = withoutStages(process.env.MANIFEST_SECRET, row, process.argv[2]);
  if (out) console.log(JSON.stringify(out));
}
