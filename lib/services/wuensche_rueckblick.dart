// One look back at all wishes: new moon wishes, sigils and bind runes.
// Reads the three stores as they are and keeps only what is new here: the
// state of sigils and bind runes in this look back, and the weeks of bind
// runes that are over. Nothing is renamed, old data is read on.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/saved_entries.dart';
import 'energie/sigillen.dart';
import 'neumond_wuensche.dart';

enum RueckblickStand {
  offen('Offen'),
  erfuellt('Erfüllt'),
  losgelassen('Losgelassen');

  const RueckblickStand(this.titel);
  final String titel;
}

enum RueckblickQuelle {
  neumond('Neumond-Wunsch'),
  sigille('Sigille'),
  binderune('Binderune');

  const RueckblickQuelle(this.titel);
  final String titel;
}

class RueckblickEintrag {
  const RueckblickEintrag({
    required this.quelle,
    required this.id,
    required this.text,
    required this.am,
    required this.stand,
    this.hinweis = '',
  });

  final RueckblickQuelle quelle;

  /// Id inside its own store.
  final String id;
  final String text;
  final DateTime am;
  final RueckblickStand stand;

  /// e.g. "Ruht noch bis 3. Januar" or "Läuft gerade, Tag 4 von 7".
  final String hinweis;

  String get schluessel => '${quelle.name}:$id';
}

/// A bind rune whose week is over.
class BinderuneWoche {
  const BinderuneWoche({
    required this.start,
    required this.glyphen,
    required this.namen,
    required this.wunsch,
  });

  /// Day as in dayKey.
  final String start;
  final String glyphen;
  final List<String> namen;
  final String wunsch;

  String get id => 'w$start${namen.join()}';

  Map<String, dynamic> toJson() => {
        'start': start,
        'glyphs': glyphen,
        'names': namen,
        'wish': wunsch,
      };

  /// Same shape as the running week in bind_rune_week_v1. Throws if damaged.
  factory BinderuneWoche.fromJson(Map<String, dynamic> m) {
    final start = m['start'] as String;
    DateTime.parse(start);
    return BinderuneWoche(
      start: start,
      glyphen: '${m['glyphs'] ?? ''}',
      namen: [for (final n in (m['names'] as List?) ?? const []) '$n'],
      wunsch: '${m['wish'] ?? ''}',
    );
  }
}

/// Pure mapping of the three stores, so it can be tested.
class RueckblickRegel {
  const RueckblickRegel._();

  static RueckblickStand ausWunsch(WunschStand s) => switch (s) {
        WunschStand.offen || WunschStand.unterwegs => RueckblickStand.offen,
        WunschStand.erfuellt => RueckblickStand.erfuellt,
        WunschStand.losgelassen => RueckblickStand.losgelassen,
      };

  static WunschStand zuWunsch(RueckblickStand s, WunschStand alt) =>
      switch (s) {
        // A wish under way stays under way when it is still open.
        RueckblickStand.offen =>
          alt.laeuft ? alt : WunschStand.offen,
        RueckblickStand.erfuellt => WunschStand.erfuellt,
        RueckblickStand.losgelassen => WunschStand.losgelassen,
      };

  /// What was marked here wins, else the result noted at the sigil.
  static RueckblickStand ausSigille(Sigille s, RueckblickStand? markiert) =>
      markiert ??
      (s.ergebnis == SigillenErgebnis.ja
          ? RueckblickStand.erfuellt
          : RueckblickStand.offen);
}

class WuenscheRueckblick {
  const WuenscheRueckblick._();

  static const standSchluessel = 'wuensche_rueckblick_stand_v1';
  static const binderuneVerlaufSchluessel = 'bind_rune_verlauf_v1';
  static const binderuneWocheSchluessel = 'bind_rune_week_v1';

  static Future<Map<String, RueckblickStand>> _staende() async {
    final roh =
        (await SharedPreferences.getInstance()).getString(standSchluessel);
    if (roh == null) return {};
    try {
      final m = jsonDecode(roh) as Map<String, dynamic>;
      return {
        for (final e in m.entries)
          for (final s in RueckblickStand.values)
            if (s.name == e.value) e.key: s,
      };
    } catch (_) {
      return {};
    }
  }

  static Future<bool> _schreibeStaende(Map<String, RueckblickStand> m) async =>
      (await SharedPreferences.getInstance()).setString(standSchluessel,
          jsonEncode({for (final e in m.entries) e.key: e.value.name}));

  /// Bind runes whose week is over, the newest first.
  static Future<List<BinderuneWoche>> binderunenVerlauf() async =>
      savedEntries(await SharedPreferences.getInstance(),
          binderuneVerlaufSchluessel, BinderuneWoche.fromJson)
        ..sort((a, b) => b.start.compareTo(a.start));

  /// Keeps a finished week of a bind rune for the look back.
  static Future<bool> binderuneAblegen(BinderuneWoche w) async {
    final alle = [
      w,
      for (final x in await binderunenVerlauf())
        if (x.id != w.id) x,
    ];
    return (await SharedPreferences.getInstance()).setString(
        binderuneVerlaufSchluessel,
        jsonEncode([for (final x in alle.take(200)) x.toJson()]));
  }

  /// Everything, the newest first.
  static Future<List<RueckblickEintrag>> alle({DateTime? jetzt}) async {
    final now = jetzt ?? DateTime.now();
    final staende = await _staende();
    final out = <RueckblickEintrag>[];
    for (final w in await NeumondWuensche.alle()) {
      out.add(RueckblickEintrag(
        quelle: RueckblickQuelle.neumond,
        id: w.id,
        text: w.text,
        am: w.am,
        stand: RueckblickRegel.ausWunsch(w.stand),
        hinweis: w.stand == WunschStand.unterwegs ? 'Ist unterwegs' : '',
      ));
    }
    for (final s in await SigillenBuch.alle()) {
      out.add(RueckblickEintrag(
        quelle: RueckblickQuelle.sigille,
        id: s.id,
        text: s.wunsch,
        am: s.am,
        stand: RueckblickRegel.ausSigille(
            s, staende['${RueckblickQuelle.sigille.name}:${s.id}']),
        hinweis: s.ruht(now)
            ? 'Ruht noch bis ${_datum(s.ruhtBis!)}'
            : s.ergebnis != null
                ? s.ergebnis!.titel
                : '',
      ));
    }
    final p = await SharedPreferences.getInstance();
    final laufend = p.getString(binderuneWocheSchluessel);
    if (laufend != null) {
      try {
        final w = BinderuneWoche.fromJson(
            jsonDecode(laufend) as Map<String, dynamic>);
        final tag = now.difference(DateTime.parse(w.start)).inDays + 1;
        out.add(_binderune(w, staende,
            tag <= 7 ? 'Läuft gerade, Tag $tag von 7' : 'Läuft gerade'));
      } catch (_) {
        // Unreadable: the bind rune page shows it as not started.
      }
    }
    for (final w in await binderunenVerlauf()) {
      out.add(_binderune(w, staende, 'Woche vorbei'));
    }
    out.sort((a, b) => b.am.compareTo(a.am));
    return out;
  }

  static RueckblickEintrag _binderune(BinderuneWoche w,
          Map<String, RueckblickStand> staende, String hinweis) =>
      RueckblickEintrag(
        quelle: RueckblickQuelle.binderune,
        id: w.id,
        text: w.wunsch.isEmpty
            ? 'Binderune ${w.glyphen} (${w.namen.join(', ')})'
            : '${w.wunsch} (${w.glyphen})',
        am: DateTime.parse(w.start),
        stand: staende['${RueckblickQuelle.binderune.name}:${w.id}'] ??
            RueckblickStand.offen,
        hinweis: hinweis,
      );

  /// Marks one entry. False if the phone did not accept it.
  static Future<bool> markiere(RueckblickEintrag e, RueckblickStand s) async {
    switch (e.quelle) {
      case RueckblickQuelle.neumond:
        for (final w in await NeumondWuensche.alle()) {
          if (w.id != e.id) continue;
          return NeumondWuensche.aendere(w.mit(
              stand: RueckblickRegel.zuWunsch(s, w.stand),
              zuletzt: DateTime.now()));
        }
        return false;
      case RueckblickQuelle.sigille:
        if (s == RueckblickStand.erfuellt) {
          for (final x in await SigillenBuch.alle()) {
            if (x.id == e.id && x.ergebnis == null) {
              await SigillenBuch.sichere(
                  x.mit(ergebnis: SigillenErgebnis.ja));
            }
          }
        }
        final m = await _staende();
        m[e.schluessel] = s;
        return _schreibeStaende(m);
      case RueckblickQuelle.binderune:
        final m = await _staende();
        m[e.schluessel] = s;
        return _schreibeStaende(m);
    }
  }

  static const _monate = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', //
    'August', 'September', 'Oktober', 'November', 'Dezember',
  ];

  static String _datum(DateTime d) => '${d.day}. ${_monate[d.month - 1]}';
}
