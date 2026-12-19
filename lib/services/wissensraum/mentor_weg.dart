// Weltenbibliothek 7.0, item 32 "Vier KI-Mentoren 2.0": the mentors remember
// the user's path through the library.
//
// What is kept: the titles of pages the user read (lessons, books, articles,
// tools that report MentorKontext) and the short questions asked to a
// mentor. Only on this phone (SharedPreferences), at most [MentorWeg.grenze]
// steps, visible and deletable one by one or all at once, and it can be
// switched off. When asking a mentor, the last few steps go along so the
// answer can build on what was read before; nothing else leaves the phone.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One step on the path: a page read or a question asked.
class WegSchritt {
  const WegSchritt({
    required this.welt,
    required this.titel,
    required this.art,
    required this.zeit,
  });

  final String welt;
  final String titel;

  /// 'gelesen' or 'gefragt'.
  final String art;
  final DateTime zeit;

  Map<String, dynamic> toJson() => {
        'welt': welt,
        'titel': titel,
        'art': art,
        'zeit': zeit.toIso8601String(),
      };

  static WegSchritt? fromJson(Object? j) {
    if (j is! Map) return null;
    final titel = '${j['titel'] ?? ''}'.trim();
    if (titel.isEmpty) return null;
    return WegSchritt(
      welt: '${j['welt'] ?? ''}',
      titel: titel,
      art: j['art'] == 'gefragt' ? 'gefragt' : 'gelesen',
      zeit: DateTime.tryParse('${j['zeit'] ?? ''}') ?? DateTime.now(),
    );
  }
}

const _welten = {'materie', 'energie', 'vorhang', 'ursprung'};

/// Shortens a title or question for storing and sending.
String wegText(String s, {int laenge = 80}) {
  final t = s
      .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return t.length <= laenge ? t : '${t.substring(0, laenge - 1).trim()}…';
}

class MentorWeg {
  MentorWeg._();

  static const grenze = 40;
  static const _key = 'mentor_weg_v1';
  static const _anKey = 'mentor_weg_an';

  /// Newest step first.
  static final ValueNotifier<List<WegSchritt>> schritte =
      ValueNotifier<List<WegSchritt>>(const []);
  static final ValueNotifier<bool> an = ValueNotifier<bool>(true);
  static bool _geladen = false;

  static Future<void> laden() async {
    if (_geladen) return;
    try {
      final p = await SharedPreferences.getInstance();
      an.value = p.getBool(_anKey) ?? true;
      final roh = p.getString(_key);
      if (roh != null) {
        final liste = jsonDecode(roh);
        if (liste is List) {
          schritte.value = [
            for (final j in liste)
              if (WegSchritt.fromJson(j) case final s?) s,
          ];
        }
      }
    } catch (e) {
      debugPrint('MentorWeg laden: ${e.runtimeType}');
    }
    _geladen = true;
  }

  static Future<void> _sichern() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _key, jsonEncode([for (final s in schritte.value) s.toJson()]));
    } catch (e) {
      debugPrint('MentorWeg sichern: ${e.runtimeType}');
    }
  }

  /// Remembers a step. The same title moves to the front instead of
  /// standing twice.
  static Future<void> merken({
    required String welt,
    required String titel,
    String art = 'gelesen',
    DateTime? zeit,
  }) async {
    await laden();
    if (!an.value) return;
    final t = wegText(titel);
    if (t.length < 3) return;
    final neu = WegSchritt(
      welt: _welten.contains(welt) ? welt : '',
      titel: t,
      art: art == 'gefragt' ? 'gefragt' : 'gelesen',
      zeit: zeit ?? DateTime.now(),
    );
    schritte.value = [
      neu,
      for (final s in schritte.value)
        if (s.titel != t) s,
    ].take(grenze).toList();
    await _sichern();
  }

  static Future<void> entfernen(WegSchritt s) async {
    await laden();
    schritte.value = [
      for (final x in schritte.value)
        if (!(x.titel == s.titel && x.zeit == s.zeit)) x,
    ];
    await _sichern();
  }

  static Future<void> loeschen() async {
    schritte.value = const [];
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (e) {
      debugPrint('MentorWeg loeschen: ${e.runtimeType}');
    }
  }

  /// Switching off also deletes what was kept.
  static Future<void> setzeAn(bool wert) async {
    an.value = wert;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_anKey, wert);
    } catch (e) {
      debugPrint('MentorWeg schalten: ${e.runtimeType}');
    }
    if (!wert) await loeschen();
  }

  /// The last steps for the mentor, newest first.
  static List<Map<String, String>> fuerMentor({int anzahl = 8}) => [
        if (an.value)
          for (final s in schritte.value.take(anzahl))
            {'welt': s.welt, 'titel': s.titel, 'art': s.art},
      ];

  @visibleForTesting
  static void zuruecksetzen() {
    _geladen = false;
    schritte.value = const [];
    an.value = true;
  }
}
