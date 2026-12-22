// "Mein Spirit-Tag": moon, planetary hour, own transit, biorhythm, card and
// number of today in one card, and what they say together. Everything is
// computed here from the same cores the tools use; nothing is made up.

import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../models/energie_profile.dart';
import 'moon_calculator.dart';
import 'personal_transits.dart';
import 'spirit_day.dart';
import 'tag_himmel.dart';

/// State of one biorhythm wave today.
enum BioStand {
  hoch('hoch'),
  tief('tief'),
  wechsel('Wechseltag');

  const BioStand(this.wort);
  final String wort;
}

/// The three classic waves: name and length in days.
const bioWellen = [('Körper', 23), ('Gefühl', 28), ('Geist', 33)];

/// [days] since birth. A day on which the wave crosses the middle line is a
/// change day, as in the biorhythm tool: yesterday and today lie on different
/// sides.
BioStand bioStand(int days, int period) {
  // The rest of the division keeps whole waves exact: sin(2π) is not 0.
  double v(int d) => math.sin(2 * math.pi * (d % period) / period);
  if ((v(days - 1) >= 0) != (v(days) >= 0)) return BioStand.wechsel;
  return v(days) >= 0 ? BioStand.hoch : BioStand.tief;
}

/// Whole days between birth and [now], by calendar day.
int tageSeitGeburt(DateTime birth, DateTime now) =>
    DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(birth.year, birth.month, birth.day))
        .inDays;

/// What a planetary hour is good for, as in the Planetenstunden tool.
const planetenstundeWofuer = {
  'Sonne': 'zeigen, was du kannst',
  'Mond': 'fühlen, Zuhause, Ruhe',
  'Mars': 'anpacken und Sport',
  'Merkur': 'schreiben, reden, lernen',
  'Jupiter': 'planen und Großes wagen',
  'Venus': 'Liebe, Schönes, Freunde',
  'Saturn': 'ordnen und dranbleiben',
};

const _genitiv = {
  'Sonne': 'der Sonne',
  'Mond': 'des Mondes',
  'Mars': 'des Mars',
  'Merkur': 'des Merkur',
  'Jupiter': 'des Jupiter',
  'Venus': 'der Venus',
  'Saturn': 'des Saturn',
};

String _uhr(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

class SpiritTagZeile {
  const SpiritTagZeile({
    required this.emoji,
    required this.label,
    required this.text,
    required this.tool,
    this.knopf,
  });

  final String emoji;
  final String label;
  final String text;

  /// Title of the Spirit tool that opens on a tap.
  final String tool;

  /// Label of a button instead of the plain arrow, e.g. "Karte ziehen".
  final String? knopf;
}

class SpiritTag {
  const SpiritTag(this.zeilen, this.satz);

  final List<SpiritTagZeile> zeilen;

  /// "Das heißt für dich heute", built from the lines above.
  final String satz;
}

/// Last place of the phone that the app has stored, without asking for it.
/// Null if there is none.
Future<GeoPunkt?> gespeicherterOrt() async {
  try {
    final raw = (await SharedPreferences.getInstance())
        .getString('device_location_cache_v1');
    if (raw == null) return null;
    final j = jsonDecode(raw);
    if (j is! Map || j['lat'] is! num || j['lng'] is! num) return null;
    return GeoPunkt(
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble()
    );
  } catch (_) {
    return null;
  }
}

const _mondSatz = {
  MondGruppe.neu: 'Es ist Neumond, eine alte Zeit zum Anfangen und Wünschen',
  MondGruppe.zunehmend: 'Der Mond nimmt zu, das gilt als Zeit zum Aufbauen',
  MondGruppe.voll: 'Es ist Vollmond, eine Zeit für Höhepunkte und Abschlüsse',
  MondGruppe.abnehmend: 'Der Mond nimmt ab, das gilt als Zeit zum Loslassen',
};

/// Which parts of the biorhythm say what, in one sentence, or null.
String? _bioSatz(Map<String, BioStand> bio) {
  if (bio.isEmpty) return null;
  List<String> mit(BioStand s) => [
        for (final e in bio.entries)
          if (e.value == s) e.key,
      ];
  String und(List<String> l) => l.length == 1
      ? l.first
      : '${l.sublist(0, l.length - 1).join(', ')} und ${l.last}';
  final wechsel = mit(BioStand.wechsel);
  final tief = mit(BioStand.tief);
  final hoch = mit(BioStand.hoch);
  if (wechsel.isNotEmpty) {
    return 'Bei ${und(wechsel)} ist Wechseltag, überstürze darum nichts';
  }
  if (hoch.length == bio.length) {
    return 'Alle drei Biorhythmus-Kurven sind oben, du hast Kraft für Großes';
  }
  if (tief.length == bio.length) {
    return 'Alle drei Biorhythmus-Kurven sind unten, gönn dir heute Pausen';
  }
  return '${und(hoch)} ${hoch.length == 1 ? 'ist' : 'sind'} oben, '
      '${und(tief)} ${tief.length == 1 ? 'braucht' : 'brauchen'} eher Ruhe';
}

/// The card of today. [karte] is the name of today's tarot card, if it was
/// drawn. [lat]/[lng] is the place for the planetary hour; without it the
/// middle of Germany is used. [transite] can be given when they are already
/// computed, since that takes a moment.
SpiritTag spiritTag(
  DateTime now, {
  EnergieProfile? profile,
  String? karte,
  double? lat,
  double? lng,
  List<PersonalTransit>? transite,
}) {
  final p = profile?.forCalculation;
  final zeilen = <SpiritTagZeile>[];
  final saetze = <String>[];

  // Moon.
  final mond = calculateMoonSnapshot(now.toUtc());
  final gruppe = mondGruppe(mond.phaseKey);
  zeilen.add(SpiritTagZeile(
    emoji: mond.phaseEmoji,
    label: 'Mond heute',
    text: '${mond.phaseLabel} im Zeichen ${mond.moonSignName}, '
        'zu ${(mond.illumination * 100).round()} % beleuchtet.',
    tool: 'Mondkalender',
  ));
  saetze.add(_mondSatz[gruppe]!);

  // Planetary hour.
  final genau = lat != null && lng != null;
  final stunde = planetenstunde(now, lat ?? ersatzLat, lng ?? ersatzLng);
  if (stunde != null) {
    zeilen.add(SpiritTagZeile(
      emoji: '⏳',
      label: 'Planetenstunde jetzt',
      text: 'Die Stunde ${_genitiv[stunde.planet]}, bis '
          '${_uhr(stunde.ende)} Uhr. Gut für: '
          '${planetenstundeWofuer[stunde.planet]}.'
          '${genau ? '' : ' Gerechnet für die Mitte Deutschlands.'}',
      tool: 'Planetenstunden',
    ));
  }

  // Own transit.
  if (p != null) {
    List<PersonalTransit>? liste = transite;
    if (liste == null) {
      try {
        liste = transitsForProfile(p, now);
      } catch (_) {
        liste = null;
      }
    }
    if (liste != null && liste.isNotEmpty) {
      final t = liste.first;
      zeilen.add(SpiritTagZeile(
        emoji: '🪐',
        label: 'Dein Transit heute',
        text: '${t.title} (${t.aspectName}). ${t.when(now)}',
        tool: 'Planeten & Transite',
      ));
      saetze.add(t.demanding
          ? 'Dein stärkster Transit fordert dich, lass dir Zeit'
          : 'Dein stärkster Transit stärkt dich, nutze ihn');
    }

    // Biorhythm.
    final tage = tageSeitGeburt(p.birthDate, now);
    final bio = {
      for (final (name, laenge) in bioWellen) name: bioStand(tage, laenge),
    };
    zeilen.add(SpiritTagZeile(
      emoji: '💗',
      label: 'Biorhythmus heute',
      text:
          [for (final e in bio.entries) '${e.key} ${e.value.wort}'].join(', ') +
              '.',
      tool: 'Biorhythmus',
    ));
    final b = _bioSatz(bio);
    if (b != null) saetze.add(b);
  }

  // Card of the day.
  zeilen.add(SpiritTagZeile(
    emoji: '🃏',
    label: 'Tageskarte',
    text: karte ?? 'Noch nicht gezogen.',
    tool: 'Tarot',
    knopf: karte == null ? 'Karte ziehen' : null,
  ));

  // Number of the day.
  final zahl = spiritDayNumber(p, now);
  if (zahl != null) {
    zeilen.add(SpiritTagZeile(
      emoji: '🔢',
      label: 'Tageszahl $zahl',
      text: spiritDayTexts[zahl - 1],
      tool: 'Numerologie',
    ));
    final thema = spiritDayTexts[zahl - 1].replaceFirst(RegExp(r'\.$'), '');
    saetze.add('Deine Tageszahl $zahl sagt: $thema');
  }

  return SpiritTag(zeilen, '${saetze.join('. ')}.');
}

/// A place on earth.
class GeoPunkt {
  const GeoPunkt({required this.lat, required this.lng});
  final double lat;
  final double lng;
}
