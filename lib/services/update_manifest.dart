// UPDATE MANIFEST - the signed description of a release (7.0, item 24).
//
// The release workflow writes the manifest as a JSON text into
// app_config.update_manifest and signs exactly that text with ECDSA P-256
// (.github/scripts/update_manifest.mjs). The public key is compiled into the
// app (--dart-define=UPDATE_PUBKEY). Without a valid signature the app does
// not install an APK, even if app_config was changed by someone else.

import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

class UpdateManifest {
  final String package;
  final String version;
  final int versionCode;
  final String sha256;
  final int size;
  final String url;
  final DateTime? releasedAt;

  const UpdateManifest({
    required this.package,
    required this.version,
    required this.versionCode,
    required this.sha256,
    required this.size,
    required this.url,
    this.releasedAt,
  });

  /// Package name of this app; an update for another app is refused.
  static const expectedPackage = 'com.myapp.mobile';

  /// Public key (base64, 65 bytes uncompressed P-256) of the release key.
  static const pinnedKey = String.fromEnvironment('UPDATE_PUBKEY');

  /// True when this build checks signatures. Builds made before the key
  /// existed (empty define) fall back to the SHA-256 from app_config.
  static bool get enforced => pinnedKey.isNotEmpty;

  /// Returns the manifest when [text] is signed with [publicKeyB64] and
  /// well formed, otherwise null.
  static UpdateManifest? verify(
    String? text,
    String? signatureB64, {
    String publicKeyB64 = pinnedKey,
  }) {
    if (text == null || signatureB64 == null || publicKeyB64.isEmpty) {
      return null;
    }
    try {
      final sig = base64.decode(signatureB64.trim());
      final pub = base64.decode(publicKeyB64.trim());
      if (sig.length != 64 || pub.length != 65 || pub[0] != 0x04) return null;
      final curve = ECCurve_secp256r1();
      final q = curve.curve.decodePoint(pub);
      if (q == null) return null;
      final signer = ECDSASigner(SHA256Digest())
        ..init(false, PublicKeyParameter<ECPublicKey>(ECPublicKey(q, curve)));
      final ok = signer.verifySignature(
        Uint8List.fromList(utf8.encode(text)),
        ECSignature(_int(sig.sublist(0, 32)), _int(sig.sublist(32))),
      );
      if (!ok) return null;
      return _parse(text);
    } catch (_) {
      return null;
    }
  }

  static UpdateManifest? _parse(String text) {
    final m = jsonDecode(text);
    if (m is! Map) return null;
    final sha = (m['sha256'] as String?)?.toLowerCase() ?? '';
    final size = (m['size'] as num?)?.toInt() ?? 0;
    final code = (m['versionCode'] as num?)?.toInt() ?? 0;
    final url = m['url'] as String? ?? '';
    final version = m['version'] as String? ?? '';
    final pkg = m['package'] as String? ?? '';
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha) ||
        size <= 0 ||
        code <= 0 ||
        url.isEmpty ||
        version.isEmpty ||
        pkg.isEmpty) {
      return null;
    }
    return UpdateManifest(
      package: pkg,
      version: version,
      versionCode: code,
      sha256: sha,
      size: size,
      url: url,
      releasedAt: DateTime.tryParse(m['releasedAt'] as String? ?? ''),
    );
  }

  static BigInt _int(List<int> bytes) {
    var r = BigInt.zero;
    for (final b in bytes) {
      r = (r << 8) | BigInt.from(b);
    }
    return r;
  }
}

/// Staged rollout (7.0, item 26): 5 % in the first 6 hours, 25 % up to one
/// day, 50 % up to two days, then everybody. [maxPercent] from app_config
/// caps it, [paused] stops it. Forced updates are not held back.
class UpdateRollout {
  static int stagePercent(DateTime releasedAt, DateTime now) {
    final h = now.difference(releasedAt).inHours;
    if (h < 6) return 5;
    if (h < 24) return 25;
    if (h < 48) return 50;
    return 100;
  }

  static bool allowed({
    required int bucket,
    required DateTime? releasedAt,
    required DateTime now,
    required int maxPercent,
    required bool paused,
    required bool forced,
    bool immediate = false,
  }) {
    if (forced) return true;
    if (paused) return false;
    // The admin can skip the staged rollout and offer it to everybody.
    final stage = immediate || releasedAt == null
        ? 100
        : stagePercent(releasedAt, now);
    final limit = stage < maxPercent ? stage : maxPercent;
    return bucket < limit;
  }
}
