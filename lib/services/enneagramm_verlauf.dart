// Enneagram: the points of every run, so a new run can be compared with the
// last one, and personal steps built from the own points (type, wing, the
// line of stress and the line of growth). Kept only on this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/enneagramm.dart';

/// One finished run: points per type, type 1 first (0 to 12 each).
class EnneagrammDurchgang {
  const EnneagrammDurchgang(this.wann, this.punkte);

  final DateTime wann;
  final List<int> punkte;

  /// Type (1 to 9) with the most points, the lowest number on a tie.
  int get staerkster {
    var best = 0;
    for (var i = 1; i < 9; i++) {
      if (punkte[i] > punkte[best]) best = i;
    }
    return best + 1;
  }

  Map<String, dynamic> toJson() =>
      {'wann': wann.toIso8601String(), 'punkte': punkte};

  static EnneagrammDurchgang? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final wann = DateTime.tryParse('${raw['wann']}');
    final p = raw['punkte'];
    if (wann == null || p is! List || p.length != 9) return null;
    final punkte = <int>[];
    for (final v in p) {
      if (v is! num) return null;
      punkte.add(v.toInt().clamp(0, enneagrammHoechstwert));
    }
    return EnneagrammDurchgang(wann, punkte);
  }
}

/// Four statements per type, each 0 to 3 points.
const enneagrammHoechstwert = 12;

/// The usual line of stress: type → type it slides to under pressure.
/// Type 1 first. (Growth is [EnneagrammTyp.wachstum].)
const enneagrammStress = [4, 8, 9, 2, 7, 3, 1, 5, 6];

int _nachbarLinks(int typ) => typ == 1 ? 9 : typ - 1;
int _nachbarRechts(int typ) => typ == 9 ? 1 : typ + 1;

/// Plain words for how the points came about, one line per type.
List<String> enneagrammRechenweg(List<int> punkte) => [
      for (var i = 0; i < 9; i++)
        'Typ ${i + 1} (${enneagrammTypen[i].name}): ${punkte[i]} von '
            '$enneagrammHoechstwert Punkten',
    ];

/// Steps built from the own points, not from a fixed text.
/// Returns three to five short sentences.
List<String> enneagrammSchritte(List<int> punkte) {
  final d = EnneagrammDurchgang(DateTime(2000), punkte);
  final typ = d.staerkster;
  final t = enneagrammTypen[typ - 1];
  final links = _nachbarLinks(typ);
  final rechts = _nachbarRechts(typ);
  final pl = punkte[links - 1];
  final pr = punkte[rechts - 1];
  final stress = enneagrammStress[typ - 1];
  final wachstum = t.wachstum;
  final ps = punkte[stress - 1];
  final pw = punkte[wachstum - 1];
  final out = <String>[t.schritt];

  if (pl != pr) {
    final f = pl > pr ? links : rechts;
    out.add('Dein Flügel ist Typ $f (${pl > pr ? pl : pr} gegen '
        '${pl > pr ? pr : pl} Punkte). Nutze seine Stärke bewusst: '
        '${enneagrammTypen[f - 1].staerke}');
  } else {
    out.add('Deine beiden Nachbarn (Typ $links und Typ $rechts) haben gleich '
        'viele Punkte. Du kannst dir von beiden etwas nehmen.');
  }

  // Stress line: many points there means that pattern is already familiar.
  if (ps * 3 >= punkte[typ - 1] * 2) {
    out.add('Typ $stress hat bei dir auch viele Punkte ($ps). In diese '
        'Richtung rutscht dein Typ unter Druck. Achte heute darauf: '
        '${enneagrammTypen[stress - 1].falle}');
  } else {
    out.add('Unter Druck rutscht dein Typ oft in Richtung Typ $stress. Bei '
        'dir ist das gerade wenig ausgeprägt ($ps Punkte). Merk dir das '
        'Zeichen dafür: ${enneagrammTypen[stress - 1].falle}');
  }

  // Growth line: few points there means room to practise.
  if (pw * 2 <= punkte[typ - 1]) {
    out.add('Dein Wachstum liegt bei Typ $wachstum, dort hast du erst $pw '
        'Punkte. Übe heute ein wenig davon: '
        '${enneagrammTypen[wachstum - 1].schritt}');
  } else {
    out.add('Typ $wachstum, deine Wachstumsrichtung, ist bei dir schon gut '
        'da ($pw Punkte). Bleib dran: '
        '${enneagrammTypen[wachstum - 1].staerke}');
  }

  // The weakest type, the blind spot.
  var low = 0;
  for (var i = 1; i < 9; i++) {
    if (punkte[i] < punkte[low]) low = i;
  }
  if (low + 1 != typ && punkte[low] < punkte[typ - 1]) {
    out.add('Am wenigsten Punkte hat Typ ${low + 1} '
        '(${enneagrammTypen[low].name}, ${punkte[low]}). Das ist oft eine '
        'Seite, die man bei anderen schwer versteht.');
  }
  return out;
}

/// What changed since the last run, in plain words. Empty if nothing to say.
List<String> enneagrammVergleich(
    EnneagrammDurchgang jetzt, EnneagrammDurchgang vorher) {
  final out = <String>[];
  if (jetzt.staerkster != vorher.staerkster) {
    out.add('Dein stärkster Typ war beim letzten Mal Typ '
        '${vorher.staerkster}, jetzt ist es Typ ${jetzt.staerkster}.');
  } else {
    out.add('Dein stärkster Typ ist gleich geblieben: Typ '
        '${jetzt.staerkster}.');
  }
  var up = 0, down = 0, iu = 0, id = 0;
  for (var i = 0; i < 9; i++) {
    final diff = jetzt.punkte[i] - vorher.punkte[i];
    if (diff > up) {
      up = diff;
      iu = i;
    }
    if (diff < down) {
      down = diff;
      id = i;
    }
  }
  if (up > 0) {
    out.add('Am meisten zugelegt hat Typ ${iu + 1} (+$up Punkte).');
  }
  if (down < 0) {
    out.add('Am meisten abgenommen hat Typ ${id + 1} ($down Punkte).');
  }
  if (up == 0 && down == 0) {
    out.add('Alle Punkte sind genau wie beim letzten Mal.');
  }
  return out;
}

class EnneagrammVerlauf {
  static const schluessel = 'enneagramm_verlauf_v1';
  static const _max = 40;

  /// Oldest first.
  static Future<List<EnneagrammDurchgang>> laden() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(schluessel);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return [
        for (final e in list)
          if (EnneagrammDurchgang.fromJson(e) case final d?) d
      ]..sort((a, b) => a.wann.compareTo(b.wann));
    } catch (_) {
      return [];
    }
  }

  static Future<void> hinzufuegen(EnneagrammDurchgang d) async {
    final alle = await laden();
    alle.add(d);
    while (alle.length > _max) {
      alle.removeAt(0);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        schluessel, jsonEncode([for (final e in alle) e.toJson()]));
  }
}
