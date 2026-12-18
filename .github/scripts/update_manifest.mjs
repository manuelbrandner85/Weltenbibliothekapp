// Signs the update manifest the app checks before it installs an APK.
// Key: ECDSA P-256, derived from the secret in MANIFEST_SECRET with
// HMAC-SHA256 (domain "weltenbibliothek-update-manifest-v1"); the secret is
// the repository secret UPDATE_SIGNING_KEY, used for nothing else. Nothing is
// stored: the same secret always gives the same key pair.
//
//   node update_manifest.mjs pubkey          -> base64 public key (65 bytes)
//   node update_manifest.mjs sign <json>     -> base64 signature (r||s, 64 bytes)
import crypto from 'node:crypto';

const N = BigInt('0xffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551');

export function keyPair(secret) {
  if (!secret) throw new Error('MANIFEST_SECRET fehlt');
  const h = crypto.createHmac('sha256', secret)
    .update('weltenbibliothek-update-manifest-v1').digest('hex');
  const d = (BigInt('0x' + h) % (N - 1n)) + 1n;
  const dBuf = Buffer.from(d.toString(16).padStart(64, '0'), 'hex');
  const ecdh = crypto.createECDH('prime256v1');
  ecdh.setPrivateKey(dBuf);
  const pub = ecdh.getPublicKey(); // 0x04 || x || y
  const b64u = (b) => b.toString('base64url');
  const priv = crypto.createPrivateKey({
    key: { kty: 'EC', crv: 'P-256', d: b64u(dBuf), x: b64u(pub.subarray(1, 33)), y: b64u(pub.subarray(33)) },
    format: 'jwk',
  });
  return { pub, priv };
}

export function sign(secret, text) {
  const { priv } = keyPair(secret);
  return crypto.sign('sha256', Buffer.from(text, 'utf8'),
    { key: priv, dsaEncoding: 'ieee-p1363' }).toString('base64');
}

if (process.argv[1] && import.meta.url.endsWith(process.argv[1].split(/[\\/]/).pop())) {
  const secret = process.env.MANIFEST_SECRET;
  const [mode, text] = process.argv.slice(2);
  if (mode === 'pubkey') console.log(keyPair(secret).pub.toString('base64'));
  else if (mode === 'sign') console.log(sign(secret, text));
  else { console.error('usage: pubkey | sign <json>'); process.exit(2); }
}
