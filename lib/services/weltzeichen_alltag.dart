// "Dein Zeichen im Alltag": today's Maya day next to your own, the star of
// this year in Nine Star Ki next to yours, and when your next vedic period
// begins. Pure calculations, no texts that frighten.

import 'chinesischer_kalender.dart';
import 'feng_shui.dart';
import 'maya_kalender.dart';
import 'sonnenlauf.dart';
import 'vedisch.dart';

// ── Maya ───────────────────────────────────────────────────────────────────

class MayaVergleich {
  const MayaVergleich(this.heute, this.deiner, this.tageBis);

  final MayaTag heute;
  final MayaTag deiner;

  /// Days until your day comes back, 0 if it is today.
  final int tageBis;

  bool get gleicherTag => tageBis == 0;
  bool get gleichesZeichen => heute.zeichen == deiner.zeichen;
  bool get gleicherTon => heute.zahl == deiner.zahl;
}

/// Compares the Maya day of [jetzt] with the one of [geburt]. Only the
/// calendar date counts.
MayaVergleich mayaVergleich(DateTime geburt, DateTime jetzt) {
  final g = DateTime.utc(geburt.year, geburt.month, geburt.day);
  final h = DateTime.utc(jetzt.year, jetzt.month, jetzt.day);
  final bis = (julianischerTag(g) - julianischerTag(h)) % 260;
  return MayaVergleich(mayaTag(h), mayaTag(g), bis);
}

// ── Nine Star Ki ───────────────────────────────────────────────────────────

/// Element of each star 1 to 9 (index 0 is star 1).
const sternElemente = [
  'Wasser',
  'Erde',
  'Holz',
  'Holz',
  'Erde',
  'Metall',
  'Metall',
  'Erde',
  'Feuer',
];

/// Direction of the nine houses of the Lo Shu square, house 1 to 9.
const hausRichtungen = [
  'Norden',
  'Südwesten',
  'Osten',
  'Südosten',
  'der Mitte',
  'Nordwesten',
  'Westen',
  'Nordosten',
  'Süden',
];

/// How two elements stand to each other in the cycle of the five elements.
enum ElementBezug { gleich, naehrtDich, duNaehrst, bremstDich, duBremst }

/// Holz nährt Feuer, Feuer nährt Erde, Erde nährt Metall, Metall nährt
/// Wasser, Wasser nährt Holz. Holz bremst Erde, Erde bremst Wasser, Wasser
/// bremst Feuer, Feuer bremst Metall, Metall bremst Holz.
ElementBezug elementBezug(String jahr, String deins) {
  const kreis = ['Holz', 'Feuer', 'Erde', 'Metall', 'Wasser'];
  final a = kreis.indexOf(jahr);
  final b = kreis.indexOf(deins);
  if (a < 0 || b < 0) {
    throw ArgumentError('Unbekanntes Element: $jahr oder $deins');
  }
  if (a == b) return ElementBezug.gleich;
  if ((a + 1) % 5 == b) return ElementBezug.naehrtDich;
  if ((b + 1) % 5 == a) return ElementBezug.duNaehrst;
  if ((a + 2) % 5 == b) return ElementBezug.bremstDich;
  return ElementBezug.duBremst;
}

class JahresSternVergleich {
  const JahresSternVergleich({
    required this.jahr,
    required this.jahresStern,
    required this.deinStern,
    required this.haus,
  });

  /// Solar year, starting about 4 February.
  final int jahr;

  /// Star in the middle this year.
  final int jahresStern;
  final int deinStern;

  /// House 1 to 9 of the Lo Shu square where your star stands this year.
  final int haus;

  ElementBezug get bezug => elementBezug(
      sternElemente[jahresStern - 1], sternElemente[deinStern - 1]);

  bool get inDerMitte => haus == 5;
}

/// House of [stern] in a year with [mitte] in the middle: every star moves
/// by the same step, so star 5 stands where [mitte] stands normally.
int hausImJahr(int stern, int mitte) => (stern - mitte + 4) % 9 + 1;

JahresSternVergleich jahresSternVergleich(int deinStern, DateTime jetztUtc) {
  final jahr = sonnenjahr(jetztUtc);
  final mitte = jahresstern(jahr);
  return JahresSternVergleich(
    jahr: jahr,
    jahresStern: mitte,
    deinStern: deinStern,
    haus: hausImJahr(deinStern, mitte),
  );
}

// ── Vedic periods ──────────────────────────────────────────────────────────

class NaechstePhase {
  const NaechstePhase(
      this.jetzt, this.naechste, this.teilJetzt, this.teilNaechste);

  /// Main period now and the next one, null after 120 years.
  final Lebensphase? jetzt;
  final Lebensphase? naechste;

  /// The smaller part within the main period, now and next.
  final Lebensphase? teilJetzt;
  final Lebensphase? teilNaechste;
}

NaechstePhase naechstePhase(DateTime birthUtc, DateTime jetztUtc) {
  final alle = lebensphasen(birthUtc);
  final i = alle.indexWhere((p) => p.enthaelt(jetztUtc));
  if (i < 0) return const NaechstePhase(null, null, null, null);
  final jetzt = alle[i];
  final naechste = i + 1 < alle.length ? alle[i + 1] : null;
  final teile = teilphasen(jetzt);
  final t = teile.indexWhere((p) => p.enthaelt(jetztUtc));
  final teilJetzt = t < 0 ? null : teile[t];
  final teilNaechste = t >= 0 && t + 1 < teile.length
      ? teile[t + 1]
      : naechste == null
          ? null
          : teilphasen(naechste).first;
  return NaechstePhase(jetzt, naechste, teilJetzt, teilNaechste);
}
