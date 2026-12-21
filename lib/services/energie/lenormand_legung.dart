// Spreads of the Lenormand cards: shuffling, places in the big table and the
// journal. Everything stays on this phone.

import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/energie/lenormand.dart';
import '../../utils/saved_entries.dart';

enum LenormandArt {
  tag('Tageskarte', 'Eine Karte für heute', 1),
  drei('Drei Karten', 'Was war, was ist, was kommt', 3),
  neun('Neun Karten', 'Dein Thema in der Mitte, acht Karten darum', 9),
  tafel('Große Tafel', 'Alle 36 Karten mit ihren Häusern', 36);

  const LenormandArt(this.titel, this.kurz, this.anzahl);
  final String titel;
  final String kurz;
  final int anzahl;
}

/// The well shuffled deck, 1 to 36.
List<int> lenormandMischen([math.Random? zufall]) =>
    [for (var i = 1; i <= 36; i++) i]..shuffle(zufall ?? math.Random.secure());

/// A place in the big table: four rows of eight and four cards in the middle
/// below.
class TafelPlatz {
  const TafelPlatz(this.spalte, this.reihe);
  factory TafelPlatz.von(int index) => index < 32
      ? TafelPlatz(index % 8, index ~/ 8)
      : TafelPlatz(index - 32 + 2, 4);
  final int spalte;
  final int reihe;
}

enum TafelNaehe {
  selbst('Das ist deine Karte.'),
  nah('Sie liegt direkt bei dir und wirkt stark.'),
  mittel('Sie liegt ein Stück von dir entfernt.'),
  fern('Sie liegt weit weg von dir und wirkt nur schwach.');

  const TafelNaehe(this.text);
  final String text;
}

/// Where a card of the big table lies, seen from the person card.
class TafelLage {
  const TafelLage(this.schritte, this.dx, this.dy);

  factory TafelLage.von(int person, int karte) {
    final p = TafelPlatz.von(person);
    final k = TafelPlatz.von(karte);
    final dx = k.spalte - p.spalte;
    final dy = k.reihe - p.reihe;
    return TafelLage(math.max(dx.abs(), dy.abs()), dx, dy);
  }

  /// Steps to the person card, diagonal steps count as one.
  final int schritte;
  final int dx;
  final int dy;

  TafelNaehe get naehe => switch (schritte) {
        0 => TafelNaehe.selbst,
        1 => TafelNaehe.nah,
        2 || 3 => TafelNaehe.mittel,
        _ => TafelNaehe.fern,
      };

  /// "rechts über dir", empty for the person card itself.
  String get richtung {
    final seite = dx < 0 ? 'links' : (dx > 0 ? 'rechts' : '');
    final hoehe = dy < 0 ? 'über dir' : (dy > 0 ? 'unter dir' : '');
    if (seite.isEmpty) return hoehe;
    return hoehe.isEmpty ? '$seite von dir' : '$seite $hoehe';
  }

  /// How this app reads the direction.
  String get richtungHeisst => [
        if (dx < 0) 'Links liegt, was schon war.',
        if (dx > 0) 'Rechts liegt, was kommt.',
        if (dy < 0) 'Oben liegt, was dir durch den Kopf geht.',
        if (dy > 0) 'Unten liegt, worauf es ruht.',
      ].join(' ');
}

class LenormandLegung {
  const LenormandLegung({
    required this.id,
    required this.am,
    required this.art,
    required this.karten,
    this.person = 29,
    this.frage = '',
    this.notiz = '',
  });

  factory LenormandLegung.neu(LenormandArt art,
          {int person = 29,
          String frage = '',
          DateTime? jetzt,
          math.Random? zufall}) =>
      LenormandLegung(
        id: 'l${DateTime.now().microsecondsSinceEpoch}',
        am: jetzt ?? DateTime.now(),
        art: art,
        karten: lenormandMischen(zufall).take(art.anzahl).toList(),
        person: person,
        frage: frage.trim(),
      );

  /// Throws if the entry is damaged.
  factory LenormandLegung.fromJson(Map<String, dynamic> m) {
    final art = LenormandArt.values.byName(m['art'] as String);
    final karten = [for (final k in m['karten'] as List) k as int];
    if (karten.length != art.anzahl ||
        karten.toSet().length != karten.length ||
        karten.any((k) => k < 1 || k > 36)) {
      throw const FormatException('cards');
    }
    return LenormandLegung(
      id: m['id'] as String,
      am: DateTime.parse(m['am'] as String).toLocal(),
      art: art,
      karten: karten,
      person: m['person'] == 28 ? 28 : 29,
      frage: '${m['frage'] ?? ''}',
      notiz: '${m['notiz'] ?? ''}',
    );
  }

  final String id;
  final DateTime am;
  final LenormandArt art;

  /// Card numbers in the order they were laid out.
  final List<int> karten;

  /// 28 (Herr) or 29 (Dame) stands for the person who asks.
  final int person;
  final String frage;
  final String notiz;

  LenormandLegung mitNotiz(String n) => LenormandLegung(
      id: id,
      am: am,
      art: art,
      karten: karten,
      person: person,
      frage: frage,
      notiz: n);

  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'art': art.name,
        'karten': karten,
        'person': person,
        'frage': frage,
        'notiz': notiz,
      };

  /// Friendly minus heavy cards, in the big table near cards only.
  int get stimmung {
    final wo = karten.indexOf(person);
    var s = 0;
    for (var i = 0; i < karten.length; i++) {
      if (art == LenormandArt.tafel && TafelLage.von(wo, i).schritte > 1) {
        continue;
      }
      s += lenormandKarte(karten[i]).ton;
    }
    return s;
  }

  /// The reading in one to three sentences.
  String get deutung {
    final k = [for (final n in karten) lenormandKarte(n)];
    final ton = stimmung > 1
        ? 'Insgesamt liegt hier viel Freundliches.'
        : stimmung < -1
            ? 'Insgesamt liegt hier einiges, das Geduld braucht.'
            : 'Leichtes und Schweres halten sich ungefähr die Waage.';
    switch (art) {
      case LenormandArt.tag:
        return k.first.text;
      case LenormandArt.drei:
        return 'Es begann mit „${k[0].name}“: ${k[0].kern}. Jetzt zeigt sich '
            '„${k[1].name}“: ${k[1].kern}. Als Nächstes kommt '
            '„${k[2].name}“: ${k[2].kern}. $ton';
      case LenormandArt.neun:
        return 'Dein Thema ist „${k[4].name}“: ${k[4].kern}. Links davon '
            'wirkt „${k[3].name}“ nach, rechts kommt „${k[5].name}“ dazu. $ton';
      case LenormandArt.tafel:
        final wo = karten.indexOf(person);
        final haus = lenormandKarte(wo + 1);
        final nah = [
          for (var i = 0; i < 36; i++)
            if (i != wo && TafelLage.von(wo, i).schritte == 1) k[i].name,
        ];
        return 'Deine Karte liegt im Haus „${haus.name}“. Es steht für: '
            '${haus.haus}. Direkt bei dir liegen: ${nah.join(', ')}. $ton';
    }
  }
}

class LenormandTagebuch {
  const LenormandTagebuch._();

  static const schluessel = 'lenormand_legungen_v1';

  /// The newest first.
  static Future<List<LenormandLegung>> alle() async => savedEntries(
      await SharedPreferences.getInstance(),
      schluessel,
      LenormandLegung.fromJson)
    ..sort((a, b) => b.am.compareTo(a.am));

  static Future<bool> _schreibe(List<LenormandLegung> l) async =>
      (await SharedPreferences.getInstance())
          .setString(schluessel, jsonEncode([for (final x in l) x.toJson()]));

  /// Adds the spread or replaces it.
  static Future<bool> sichere(LenormandLegung l) async => _schreibe([
        l,
        for (final x in await alle())
          if (x.id != l.id) x,
      ]);

  static Future<bool> loesche(String id) async => _schreibe([
        for (final x in await alle())
          if (x.id != id) x,
      ]);

  /// The card of the day stays the same until midnight.
  static Future<LenormandLegung?> heute(DateTime jetzt) async {
    for (final l in await alle()) {
      if (l.art == LenormandArt.tag &&
          l.am.year == jetzt.year &&
          l.am.month == jetzt.month &&
          l.am.day == jetzt.day) {
        return l;
      }
    }
    return null;
  }
}
