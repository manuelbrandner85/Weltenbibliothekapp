// Password leak check with k-anonymity (Weltenbibliothek 7.0, item 20).
//
// The password is hashed with SHA-1 on the device. Only the first five
// characters of that hash go to the free Pwned Passwords range API; the
// list of matching suffixes comes back and is compared here. The password
// and the full hash never leave the device. The answer is padded by the
// server ("Add-Padding") so its size gives nothing away either.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Upper-case SHA-1 hex of [passwort].
String sha1Hex(String passwort) =>
    sha1.convert(utf8.encode(passwort)).toString().toUpperCase();

/// How often [suffix] (35 hex characters) appears in a range answer.
/// Padding lines have a count of 0 and therefore never count as a hit.
int zaehleInBereich(String antwort, String suffix) {
  final s = suffix.toUpperCase();
  for (final zeile in const LineSplitter().convert(antwort)) {
    final teil = zeile.split(':');
    if (teil.length != 2) continue;
    if (teil[0].trim().toUpperCase() == s) {
      return int.tryParse(teil[1].trim()) ?? 0;
    }
  }
  return 0;
}

class PasswortFehler implements Exception {
  const PasswortFehler();
}

class PasswortCheck {
  PasswortCheck({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Number of known leaks the password appears in, 0 if none.
  Future<int> pruefen(String passwort) async {
    final hash = sha1Hex(passwort);
    final prefix = hash.substring(0, 5);
    try {
      final r = await _client.get(
        Uri.https('api.pwnedpasswords.com', '/range/$prefix'),
        headers: const {
          'Add-Padding': 'true',
          'User-Agent': 'Weltenbibliothek-Passwortpruefung',
        },
      ).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) throw const PasswortFehler();
      return zaehleInBereich(r.body, hash.substring(5));
    } on PasswortFehler {
      rethrow;
    } catch (e) {
      debugPrint('Pwned Passwords: ${e.runtimeType}');
      throw const PasswortFehler();
    }
  }
}

/// Rough strength from length and kinds of characters, 0 (weak) to 4.
/// Only a hint next to the leak check.
int passwortStaerke(String p) {
  if (p.isEmpty) return 0;
  var arten = 0;
  if (RegExp(r'[a-z]').hasMatch(p)) arten++;
  if (RegExp(r'[A-Z]').hasMatch(p)) arten++;
  if (RegExp(r'[0-9]').hasMatch(p)) arten++;
  if (RegExp(r'[^a-zA-Z0-9]').hasMatch(p)) arten++;
  var punkte = 0;
  if (p.length >= 8) punkte++;
  if (p.length >= 12) punkte++;
  if (p.length >= 16) punkte++;
  if (arten >= 3) punkte++;
  if (RegExp(r'^(.)\1+$').hasMatch(p) || p.length < 6) punkte = 0;
  return punkte.clamp(0, 4);
}
