// What a deity in the Götter-Dialog may know about the reader. Built on the
// phone. Personal values (sun sign, life path, own results, earlier
// concerns, personal day) are only sent after the reader agreed once, and
// that can be switched off at any time. Never sent: name, birth place, full
// birth date. The answer is made by Cloudflare Workers AI; the server keeps
// nothing. Memory per deity is stored only on this phone and can be
// forgotten.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/energie_profile.dart';
import '../widgets/god_aura_avatar.dart' show godAssetSlug;
import 'spirit_calculations/numerology_engine.dart';
import 'spirit_day.dart';
import 'spirit_muster.dart';
import 'tag_himmel.dart';

/// Stable id of a deity, used for files and storage keys.
String gottId(String name) => godAssetSlug(name);

/// German Wikipedia article about a deity, where it differs from the name.
const gottWikipedia = {
  'Thoth': 'Thot',
  'Kali': 'Kali (Göttin)',
  'Freya': 'Freyja',
  'Quetzalcóatl': 'Quetzalcoatl',
  'Maat': 'Maat (Ägyptische Mythologie)',
  'Quan Yin': 'Guanyin',
  'Schamasch': 'Šamaš',
  'Mithras': 'Mithraismus',
};

// Same rules as questionType() in workers/src/routes/welten_wissen.js.
final _krise = RegExp(
    r'(suizid|selbstmord|umbringen|nicht mehr leben|will sterben|sterben will|keinen sinn mehr|kein sinn mehr|ritzen|mich verletzen|selbst verletz|kein ausweg|ausweglos|halte es nicht mehr aus|alles beenden|mein leben beenden|niemand würde mich vermissen|gewalt zu hause|er schlägt mich|sie schlägt mich|missbrauch|panikattacke)',
    caseSensitive: false);
final _uebung = RegExp(
    r'(übung|ritual|meditation|meditier|anleitung|wie kann ich .*(üben|praktizieren|anfangen)|was kann ich (heute )?tun|atem|mantra|gebet|zeremonie|opfergabe|altar|kerze)',
    caseSensitive: false);
final _persoenlich = RegExp(
    r'(^|[^a-zäöüß])(ich|mir|mich|mein|meine|meinen|meinem|meiner|wir|uns|unser)([^a-zäöüß]|$)|aszendent|horoskop|lebenszahl|geburt|sternzeichen|mein weg|soll ich',
    caseSensitive: false);

/// allgemein, persoenlich, uebung or krise.
String frageArt(String text) {
  if (_krise.hasMatch(text)) return 'krise';
  if (_uebung.hasMatch(text)) return 'uebung';
  if (_persoenlich.hasMatch(text)) return 'persoenlich';
  return 'allgemein';
}

const _zeichen = [
  'Widder',
  'Stier',
  'Zwillinge',
  'Krebs',
  'Löwe',
  'Jungfrau',
  'Waage',
  'Skorpion',
  'Schütze',
  'Steinbock',
  'Wassermann',
  'Fische',
];

/// Tropical sun sign from the calendar date (the usual boundaries).
String sonnenzeichen(DateTime d) {
  const starts = [20, 19, 21, 20, 21, 21, 23, 23, 23, 23, 22, 22];
  // Index of the sign that starts in month m (Jan: Wassermann = 10).
  final m = d.month - 1;
  final startsHere = (m + 10) % 12;
  return d.day >= starts[m]
      ? _zeichen[startsHere]
      : _zeichen[(startsHere + 11) % 12];
}

String _datum(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

/// Context for the server. For general questions nothing personal goes out,
/// in a crisis nothing at all.
Map<String, dynamic> goetterKontext({
  required String art,
  required bool mitProfil,
  EnergieProfile? profil,
  List<MusterEintrag> muster = const [],
  List<String> anliegen = const [],
  HeuteHimmel? himmel,
  DateTime? jetzt,
}) {
  if (art == 'krise') return const {};
  final now = jetzt ?? DateTime.now();
  final out = <String, dynamic>{};
  final p = profil?.forCalculation;
  final personal = art != 'allgemein' && mitProfil;
  if (personal && profil != null) {
    // Derived values only.
    out['profil'] = {
      if (p != null) 'sternzeichen': sonnenzeichen(p.birthDate),
      if (p != null)
        'lebenszahl': NumerologyEngine.calculateLifePath(p.birthDate),
      'geburtszeitBekannt': !profil.birthTimeUnknown &&
          (profil.birthTime?.trim().isNotEmpty ?? false),
    };
  }
  if (personal) {
    final latest = [...muster]..sort((a, b) => b.am.compareTo(a.am));
    final seen = <String>{};
    final lines = <String>[];
    for (final e in latest) {
      if (!seen.add(e.schluessel)) continue;
      lines.add('${e.tool}: ${e.label} ${e.wert}'
          '${e.thema.isEmpty ? '' : ' (${e.thema})'}');
      if (lines.length == 10) break;
    }
    if (lines.isNotEmpty) out['berechnungen'] = lines;
    if (anliegen.isNotEmpty) out['anliegen'] = anliegen.take(5).toList();
  }
  final heute = <String, dynamic>{};
  if (himmel != null) {
    heute['mond'] = himmel.mondText;
    final s = himmel.stunde;
    if (s != null) heute['planetenstunde'] = '${s.planet}-Stunde';
  }
  if (personal) {
    final day = spiritDayNumber(profil, now);
    if (day != null)
      heute['persoenlicherTag'] = '$day, ${spiritDayTexts[day - 1]}';
  }
  if (heute.isNotEmpty) out['heute'] = heute;
  return out;
}

/// Earlier concerns per deity, newest first, at most five. Only on this
/// phone.
class GoetterGedaechtnis {
  GoetterGedaechtnis._();

  static String _key(String gott) => 'goetter_anliegen_${gottId(gott)}';

  static Future<List<String>> laden(String gott) async {
    final raw = (await SharedPreferences.getInstance()).getString(_key(gott));
    if (raw == null) return [];
    try {
      return [for (final s in jsonDecode(raw) as List) '$s'];
    } catch (_) {
      return [];
    }
  }

  /// Notes a personal concern in short form.
  static Future<void> merken(String gott, String nachricht) async {
    var t = nachricht.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.length < 8) return;
    if (t.length > 160) t = '${t.substring(0, 157)}…';
    final day = _datum(DateTime.now());
    final list = await laden(gott);
    list.removeWhere((s) => s.endsWith(t));
    list.insert(0, '$day: $t');
    await (await SharedPreferences.getInstance())
        .setString(_key(gott), jsonEncode(list.take(5).toList()));
  }

  static Future<void> vergessen(String gott) async =>
      (await SharedPreferences.getInstance()).remove(_key(gott));
}

/// Whether the reader allowed sending profile values. Null: not asked yet.
class GoetterEinwilligung {
  GoetterEinwilligung._();
  static const key = 'goetter_profil_einwilligung';

  static Future<bool?> laden() async =>
      (await SharedPreferences.getInstance()).getBool(key);

  static Future<void> setzen(bool ja) async =>
      (await SharedPreferences.getInstance()).setBool(key, ja);
}
