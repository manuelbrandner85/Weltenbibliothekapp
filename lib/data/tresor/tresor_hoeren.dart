// Listening in the Tresor: the level bars of a tape, the word being spoken
// and the spoken version of a whole file.

import 'tresor_look.dart' show tresorKapitel;
import 'tresor_modell.dart';
import 'tresor_stuecke.dart';

List<String> _woerter(String text) =>
    text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// Seconds a speaker needs for [text], about two and a half words a second.
double tresorSprechDauer(String text) =>
    (_woerter(text).length / 2.5).clamp(1.5, 600).toDouble();

/// Length of a recording from its transcript, for when the player does not
/// know it yet.
double tresorDauerSchaetzung(List<TresorAbschnitt> teile) {
  if (teile.isEmpty) return 0;
  final letzte = teile.last;
  return letzte.sekunde + tresorSprechDauer(letzte.text);
}

/// Where piece [i] ends: where the next one starts, or after its words.
double tresorAbschnittEnde(List<TresorAbschnitt> teile, int i, double dauer) {
  if (i + 1 < teile.length) return teile[i + 1].sekunde;
  final geschaetzt = teile[i].sekunde + tresorSprechDauer(teile[i].text);
  return dauer > teile[i].sekunde ? dauer : geschaetzt;
}

int _hash(String s, int salz) {
  var h = 0x811c9dc5 ^ salz;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7fffffff;
  }
  return h;
}

/// [balken] level bars between 0 and 1 for a tape of [dauer] seconds.
///
/// The sound itself cannot be read on the phone without another package, so
/// the bars follow the transcript: loud where many words fall into little
/// time, flat in pauses, and the same every time for the same tape.
List<double> tresorPegel(
    List<TresorAbschnitt> teile, double dauer, int balken) {
  if (balken <= 0) return const [];
  if (teile.isEmpty || dauer <= 0) return List.filled(balken, 0.08);
  // Words per second of each piece, scaled to the busiest one.
  final dichte = <double>[];
  for (var i = 0; i < teile.length; i++) {
    final laenge = (tresorAbschnittEnde(teile, i, dauer) - teile[i].sekunde)
        .clamp(0.5, 1e6);
    dichte.add(_woerter(teile[i].text).length / laenge);
  }
  final hoechste = dichte.fold<double>(0.01, (a, b) => b > a ? b : a);
  final aus = <double>[];
  for (var b = 0; b < balken; b++) {
    final t = (b + 0.5) / balken * dauer;
    var i = -1;
    for (var j = 0; j < teile.length; j++) {
      if (teile[j].sekunde <= t) i = j;
    }
    if (i < 0) {
      aus.add(0.06);
      continue;
    }
    final ende = tresorAbschnittEnde(teile, i, dauer);
    final gesprochen = teile[i].sekunde + tresorSprechDauer(teile[i].text);
    // After the words of a piece and before the next one: a pause.
    if (t > ende || t > gesprochen + 1.5) {
      aus.add(0.06 + (_hash('$b', i) % 5) / 100);
      continue;
    }
    final grund = 0.35 + 0.45 * (dichte[i] / hoechste);
    final wackeln = (_hash(teile[i].text, b) % 1000) / 1000 * 0.3 - 0.12;
    aus.add((grund + wackeln).clamp(0.12, 1.0).toDouble());
  }
  return aus;
}

/// The word of [text] spoken at [sekunde], when the piece runs from [von] to
/// [bis]. Estimated from the length of the words; -1 outside the piece.
int tresorWortBei(String text, double von, double bis, double sekunde) {
  final w = _woerter(text);
  if (w.isEmpty || sekunde < von) return -1;
  final gesprochen = tresorSprechDauer(text);
  var ende = von + gesprochen;
  if (bis > von && bis < ende) ende = bis;
  if (sekunde >= ende) return w.length - 1;
  final anteil = (sekunde - von) / (ende - von);
  final gesamt = w.fold<int>(0, (a, x) => a + x.length + 1);
  var lauf = 0;
  for (var i = 0; i < w.length; i++) {
    lauf += w[i].length + 1;
    if (lauf / gesamt > anteil) return i;
  }
  return w.length - 1;
}

/// The positions of the words in [text]: start and end of each.
List<(int, int)> tresorWortStellen(String text) => [
      for (final m in RegExp(r'\S+').allMatches(text)) (m.start, m.end),
    ];

/// One part of the spoken file.
class TresorHoerTeil {
  const TresorHoerTeil(this.titel, this.text);
  final String titel;
  final String text;
}

String _satz(String s) {
  final t = s.trim();
  if (t.isEmpty) return '';
  return RegExp(r'[.!?:…“"]$').hasMatch(t) ? t : '$t.';
}

/// The whole file to listen to: what it is about, the chapters, then the
/// exhibits tray by tray in the order they lie on the table.
List<TresorHoerTeil> tresorHoerfassung(
    TresorAkte e, List<TresorStueck> stuecke) {
  final teile = <TresorHoerTeil>[];
  final anfang = [
    _satz(e.titel),
    if (e.einordnung.trim().isNotEmpty) 'Wichtig vorab: ${_satz(e.einordnung)}',
    if (e.kopfzeile.isNotEmpty) _satz(e.kopfzeile.replaceAll(' · ', ', ')),
    _satz(e.kurz),
  ].where((s) => s.isNotEmpty).join(' ');
  if (anfang.isNotEmpty) teile.add(TresorHoerTeil('Worum es geht', anfang));
  for (final k in tresorLangeKapitel(e, stuecke, tresorKapitel(e))) {
    if (k.text.trim().isNotEmpty) teile.add(TresorHoerTeil(k.titel, k.text));
  }
  // The other side is never left out, even without long chapters.
  if (e.gegen.trim().isNotEmpty &&
      !teile.any((t) => t.titel == 'Die andere Seite')) {
    teile.add(TresorHoerTeil('Die andere Seite', e.gegen.trim()));
  }
  for (final f in tresorFaecher) {
    final drin = tresorImFach(stuecke, f);
    if (drin.isEmpty) continue;
    final b = StringBuffer();
    for (final s in drin) {
      final satz = <String>[
        if (s.teil == 'andere') 'Die andere Version.',
        if (s.teil == 'offiziell') 'Die offizielle Version.',
        if (s.teil == 'nachricht')
          '${tresorFormen[s.form] ?? 'Nachricht'}.',
        _satz(s.titel),
        if (s.wert.isNotEmpty) _satz(s.wert),
        if (s.von.isNotEmpty) 'Von ${_satz(s.von)}',
        if (s.an.isNotEmpty) 'An ${_satz(s.an)}',
        if (s.zeit.isNotEmpty) _satz(s.zeit),
        _satz(s.text),
        if (s.einordnung.isNotEmpty) _satz(s.einordnung),
      ].where((x) => x.isNotEmpty).join(' ');
      if (satz.isEmpty) continue;
      if (b.isNotEmpty) b.write('\n\n');
      b.write(satz);
    }
    if (b.isNotEmpty) teile.add(TresorHoerTeil(f.titel, b.toString()));
  }
  return teile;
}

/// Cuts [text] into pieces of at most [max] signs, at the end of a sentence
/// where possible, because phone voices stop at long texts.
List<String> tresorSprechStuecke(String text, {int max = 1200}) {
  final saetze = text
      .split(RegExp(r'(?<=[.!?…])\s+|\n\s*\n'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty);
  final aus = <String>[];
  final b = StringBuffer();
  void weg() {
    if (b.isNotEmpty) aus.add(b.toString());
    b.clear();
  }

  for (var s in saetze) {
    while (s.length > max) {
      // One very long sentence: cut at the last space before the limit.
      var cut = s.lastIndexOf(' ', max);
      if (cut <= 0) cut = max;
      weg();
      aus.add(s.substring(0, cut).trim());
      s = s.substring(cut).trim();
    }
    if (b.length + s.length + 1 > max) weg();
    if (b.isNotEmpty) b.write(' ');
    b.write(s);
  }
  weg();
  return aus;
}

/// Speed choices of the spoken file and the rate the phone voice gets.
const tresorHoerTempi = <double>[0.75, 1.0, 1.25, 1.5];

/// Rate for the phone voice: 0.5 is normal speech there.
double tresorStimmTempo(double faktor) =>
    (0.48 * faktor).clamp(0.25, 0.9).toDouble();
