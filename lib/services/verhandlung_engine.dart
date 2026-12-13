// Rules of the negotiation simulator. Pure Dart, no Flutter, no network:
// the reader picks a move, the other side answers by fixed rules that depend
// on its tactic, the trust and how often a move was used already.

import 'dart:math' as math;

import '../data/vorhang/verhandlungen.dart';

enum VerhandlungsEnde { laeuft, einigung, planB, abbruch }

/// What happened in one round.
class Runde {
  const Runde({
    required this.zug,
    required this.gesagt,
    required this.antwort,
    required this.erklaerung,
    required this.angebotVorher,
    required this.angebotNachher,
    required this.vertrauenVorher,
    required this.vertrauenNachher,
  });

  final ZugArt zug;

  /// What you said, numbers filled in at the time of the move.
  final String gesagt;

  /// What the other side says.
  final String antwort;

  /// Short note on why the move worked or not.
  final String erklaerung;
  final int angebotVorher;
  final int angebotNachher;
  final int vertrauenVorher;
  final int vertrauenNachher;
}

/// Result page.
class Auswertung {
  const Auswertung({
    required this.ende,
    required this.wert,
    required this.ergebnis,
    required this.beziehung,
    required this.taktiken,
    required this.gesamt,
    required this.urteil,
    required this.schlechterAlsPlanB,
    required this.tipps,
    required this.lektionen,
  });

  final VerhandlungsEnde ende;

  /// Agreed number, or the walk-away point when Plan B was taken.
  final int wert;

  /// 0..100: how close to your goal (0 = Plan B level).
  final int ergebnis;

  /// 0..100: trust at the end.
  final int beziehung;

  /// 0..100: how many good tools were used.
  final int taktiken;
  final int gesamt;
  final String urteil;
  final bool schlechterAlsPlanB;
  final List<String> tipps;

  /// Lesson indices in 'verhandeln' worth reading next.
  final List<int> lektionen;
}

/// Moves that count as good negotiation tools.
const guteZuege = <ZugArt>{
  ZugArt.fragen,
  ZugArt.kriterium,
  ZugArt.eigenesAngebot,
  ZugArt.schweigen,
  ZugArt.planB,
};

class VerhandlungEngine {
  VerhandlungEngine(this.v)
      : angebot = v.start,
        vertrauen = startVertrauen;

  static const startVertrauen = 50;

  /// Below this trust the other side walks away after pressure.
  static const abbruchVertrauen = 25;

  final Verhandlung v;
  int angebot;
  int vertrauen;

  /// Your own stated number, null until you name one.
  int? deinAngebot;
  VerhandlungsEnde ende = VerhandlungsEnde.laeuft;
  final List<Runde> verlauf = [];
  final Map<ZugArt, int> _genutzt = {};

  int get runde => verlauf.length;
  bool get vorbei => ende != VerhandlungsEnde.laeuft;

  /// In the last round only accept or walk away are left.
  bool get letzteRunde => !vorbei && runde >= v.maxRunden - 1;

  int genutzt(ZugArt a) => _genutzt[a] ?? 0;

  /// Higher is better for you.
  int nutzen(int x) => v.duWillstMehr ? x : -x;

  /// Current offer is at least as good as your walk-away point.
  bool get angebotUeberGrenze => nutzen(angebot) >= nutzen(v.grenze);

  List<ZugArt> get erlaubteZuege {
    if (vorbei) return const [];
    if (letzteRunde) return const [ZugArt.annehmen, ZugArt.aussteigen];
    return ZugArt.values
        .where((a) => !(a == ZugArt.eigenesAngebot && deinAngebot != null))
        .toList();
  }

  /// Text a move says, with numbers filled in.
  String sagst(ZugArt a) {
    final z = zugFuer(a);
    return z.sagst
        .replaceAll('{ziel}', zahl(v.ziel))
        .replaceAll('{dein}', zahl(_entgegenWert()));
  }

  String zahl(int x) => '${_tausend(x)} ${v.einheit}';

  static String _tausend(int x) {
    final s = x.abs().toString();
    final b = StringBuffer(x < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  /// Share of the remaining room the other side gives up for [a].
  double _faktor(ZugArt a) {
    var f = zugFuer(a).wirkung;
    switch (v.typ) {
      case GegenTyp.anker:
        if (a == ZugArt.kriterium) f += 0.15;
        if (a == ZugArt.eigenesAngebot) f += 0.1;
      case GegenTyp.zeitdruck:
        if (a == ZugArt.planB) f += 0.15;
        if (a == ZugArt.schweigen) f += 0.05;
        if (a == ZugArt.druck) f -= 0.2;
      case GegenTyp.gutBoese:
        if (a == ZugArt.fragen) f += 0.1;
        if (a == ZugArt.kriterium) f += 0.1;
      case GegenTyp.schweigen:
        if (a == ZugArt.schweigen) f = 0.05;
        if (a == ZugArt.kriterium) f += 0.1;
      case GegenTyp.fair:
        if (a == ZugArt.fragen || a == ZugArt.entgegenkommen) f += 0.15;
        if (a == ZugArt.druck) f -= 0.2;
    }
    // Every repeat counts half as much.
    f = f / math.pow(2, genutzt(a));
    // More trust, more room.
    f = f * (0.5 + vertrauen / 100);
    return f.clamp(0.0, 0.9).toDouble();
  }

  int _vertrauenDelta(ZugArt a) {
    var d = zugFuer(a).vertrauen;
    if (a == ZugArt.druck &&
        (v.typ == GegenTyp.fair || v.typ == GegenTyp.gutBoese)) {
      d -= 10;
    }
    if (a == ZugArt.fragen && v.typ == GegenTyp.gutBoese) d += 5;
    // Saying the same thing again wears thin.
    if (d > 0 && genutzt(a) > 0) d = d ~/ 2;
    return d;
  }

  int _runden(double x) {
    final s = v.schritt;
    return (x / s).round() * s;
  }

  /// Moves the offer of the other side towards its limit by [f].
  int _naechstesAngebot(double f) {
    final rest = v.gegenGrenze - angebot;
    if (rest == 0 || f <= 0) return angebot;
    var neu = _runden(angebot + rest * f);
    if (neu == angebot) neu = angebot + (rest > 0 ? v.schritt : -v.schritt);
    // Never past the hidden limit.
    if (rest > 0) return math.min(neu, v.gegenGrenze);
    return math.max(neu, v.gegenGrenze);
  }

  /// Your number after meeting the other side halfway.
  int _entgegenWert() {
    final mein = deinAngebot ?? v.ziel;
    return _runden((mein + angebot) / 2);
  }

  /// Applies [a] and returns the round. Throws when the move is not allowed.
  Runde zug(ZugArt a) {
    if (!erlaubteZuege.contains(a)) {
      throw StateError('Zug $a ist gerade nicht möglich');
    }
    final z = zugFuer(a);
    final gesagt = sagst(a);
    final vorher = angebot;
    final vVorher = vertrauen;
    var antwort = '';
    var erklaerung = z.erklaerung;

    switch (a) {
      case ZugArt.annehmen:
        ende = VerhandlungsEnde.einigung;
        antwort = 'Schön, dann sind wir uns einig.';
        vertrauen = (vertrauen + z.vertrauen).clamp(0, 100);
        if (!angebotUeberGrenze) {
          erklaerung = 'Achtung: Das ist schlechter als dein Plan B. '
              'Aussteigen wäre besser gewesen.';
        }
      case ZugArt.aussteigen:
        ende = VerhandlungsEnde.planB;
        antwort = 'Schade. Dann vielleicht ein anderes Mal.';
        if (angebotUeberGrenze) {
          erklaerung = 'Das Angebot war schon besser als dein Plan B. '
              'Annehmen wäre hier gut gewesen.';
        }
      default:
        final f = _faktor(a);
        vertrauen = (vertrauen + _vertrauenDelta(a)).clamp(0, 100);
        if (a == ZugArt.eigenesAngebot) deinAngebot = v.ziel;
        if (a == ZugArt.entgegenkommen) deinAngebot = _entgegenWert();
        angebot = _naechstesAngebot(f);
        _genutzt[a] = genutzt(a) + 1;

        if (a == ZugArt.druck && vertrauen < abbruchVertrauen) {
          ende = VerhandlungsEnde.abbruch;
          antwort = 'So rede ich nicht weiter. Wir sind fertig.';
          erklaerung = 'Zu viel Druck: Das Gegenüber hat abgebrochen. '
              'Dir bleibt nur dein Plan B.';
        } else if (deinAngebot != null &&
            nutzen(deinAngebot!) <= nutzen(v.gegenGrenze) &&
            vertrauen >= 40) {
          // Your number is within reach of the other side: it says yes.
          angebot = deinAngebot!;
          ende = VerhandlungsEnde.einigung;
          antwort = 'Gut, ${zahl(angebot)}. Damit kann ich leben.';
        } else {
          antwort = _antwort(a, vorher);
        }
    }

    final r = Runde(
      zug: a,
      gesagt: gesagt,
      antwort: antwort,
      erklaerung: erklaerung,
      angebotVorher: vorher,
      angebotNachher: angebot,
      vertrauenVorher: vVorher,
      vertrauenNachher: vertrauen,
    );
    verlauf.add(r);
    return r;
  }

  String _antwort(ZugArt a, int vorher) {
    final satz = v.saetze[runde % v.saetze.length];
    if (angebot == vorher) {
      if (angebot == v.gegenGrenze) {
        return '$satz Weiter kann ich wirklich nicht gehen: ${zahl(angebot)}.';
      }
      return '$satz Es bleibt bei ${zahl(angebot)}.';
    }
    final wenig = (angebot - vorher).abs() <= v.schritt;
    return wenig
        ? '$satz Na gut, ${zahl(angebot)}.'
        : '$satz Ich könnte auf ${zahl(angebot)} gehen.';
  }

  /// Hint for the last round.
  String get letzteRundeHinweis =>
      'Letzte Runde: ${zahl(angebot)} ist das letzte Angebot. '
      '${angebotUeberGrenze ? 'Es ist besser als dein Plan B.' : 'Es ist schlechter als dein Plan B.'}';

  Auswertung auswertung() {
    final einig = ende == VerhandlungsEnde.einigung;
    final wert = einig ? angebot : v.grenze;
    final spanne = nutzen(v.ziel) - nutzen(v.grenze);
    final anteil =
        spanne == 0 ? 0.0 : (nutzen(wert) - nutzen(v.grenze)) / spanne;
    final schlechter = einig && nutzen(wert) < nutzen(v.grenze);
    final ergebnis = (anteil.clamp(0.0, 1.0) * 100).round();
    final beziehung = vertrauen;
    final gute = guteZuege.where((a) => genutzt(a) > 0).length;
    final taktiken = math.min(100, gute * 25);
    final gesamt = ((ergebnis * 2 + beziehung + taktiken) / 4).round();

    final tipps = <String>[];
    final lektionen = <int>[];
    void tipp(String t, int l) {
      tipps.add(t);
      if (!lektionen.contains(l)) lektionen.add(l);
    }

    if (schlechter) {
      tipp(
        'Du hast weniger angenommen, als dein Plan B bringt. Kenne deine '
        'Grenze vorher genau.',
        VerhandelnLektion.alternative,
      );
    }
    if (ende == VerhandlungsEnde.planB && angebotUeberGrenze) {
      tipp(
        'Das letzte Angebot war besser als dein Plan B. Hier hättest du '
        'zusagen können.',
        VerhandelnLektion.alternative,
      );
    }
    if (genutzt(ZugArt.druck) > 0) {
      tipp(
        'Druck kostet Vertrauen. Bleib in der Sache klar und zum Menschen '
        'freundlich.',
        VerhandelnLektion.menschen,
      );
    }
    if (genutzt(ZugArt.fragen) == 0) {
      tipp(
        'Frag nach dem Warum. Hinter Forderungen stecken Interessen.',
        VerhandelnLektion.interessen,
      );
    }
    if (genutzt(ZugArt.kriterium) == 0) {
      tipp(
        'Ein neutraler Maßstab hilft: ${v.massstab}.',
        VerhandelnLektion.kriterien,
      );
    }
    if (genutzt(ZugArt.eigenesAngebot) == 0) {
      tipp(
        'Nenne früh eine eigene, begründete Zahl als Gegen-Anker.',
        VerhandelnLektion.anker,
      );
    }
    if (v.typ != GegenTyp.fair) {
      lektionen.add(
        v.typ == GegenTyp.anker
            ? VerhandelnLektion.anker
            : VerhandelnLektion.harteTaktiken,
      );
    }

    final String urteil;
    if (ende == VerhandlungsEnde.abbruch) {
      urteil = 'Das Gespräch ist abgebrochen. Dir bleibt dein Plan B.';
    } else if (ende == VerhandlungsEnde.planB) {
      urteil = 'Du bist ausgestiegen und nimmst deinen Plan B.';
    } else if (schlechter) {
      urteil = 'Einigung, aber unter deiner Schmerzgrenze.';
    } else if (ergebnis >= 70 && beziehung >= 50) {
      urteil = 'Stark verhandelt: gutes Ergebnis, gute Beziehung.';
    } else if (ergebnis >= 70) {
      urteil = 'Gutes Ergebnis, aber die Beziehung hat gelitten.';
    } else if (beziehung >= 60) {
      urteil = 'Faire Einigung mit guter Beziehung. Da war noch mehr drin.';
    } else {
      urteil = 'Einigung über deinem Plan B. Da war noch mehr drin.';
    }

    return Auswertung(
      ende: ende,
      wert: wert,
      ergebnis: ergebnis,
      beziehung: beziehung,
      taktiken: taktiken,
      gesamt: gesamt,
      urteil: urteil,
      schlechterAlsPlanB: schlechter,
      tipps: tipps.take(3).toList(),
      lektionen: lektionen.toSet().toList(),
    );
  }
}
