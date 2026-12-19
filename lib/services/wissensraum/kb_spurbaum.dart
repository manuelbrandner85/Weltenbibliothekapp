// Weltenbibliothek 7.0, item 30 "Kaninchenbau 3.0": the dig is a tree.
//
// Until now the rabbit hole kept one straight line (the breadcrumb): going
// back and choosing another way lost the first one. A [KbSpur] keeps every
// branch. Each step knows where it came from, why (which card led there),
// which sources were open at that step and a note of the user. Trails are
// kept on this phone (SharedPreferences, at most [KbSpurSpeicher.grenze]),
// can be opened again at any step, exported as text and deleted.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A source seen at one step.
class SpurQuelle {
  const SpurQuelle(this.titel, this.url);
  final String titel;
  final String url;

  Map<String, dynamic> toJson() => {'t': titel, 'u': url};

  static SpurQuelle? fromJson(Object? j) {
    if (j is! Map) return null;
    final u = '${j['u'] ?? ''}';
    if (!erlaubteUrl(u)) return null;
    return SpurQuelle('${j['t'] ?? ''}', u);
  }
}

/// Only web pages are kept as sources.
bool erlaubteUrl(String url) {
  final u = Uri.tryParse(url.trim());
  return u != null &&
      (u.scheme == 'https' || u.scheme == 'http') &&
      u.host.isNotEmpty;
}

/// Sources of one step: web pages only, no duplicates, at most [hoechstens].
List<SpurQuelle> quellenListe(Iterable<SpurQuelle> roh, {int hoechstens = 12}) {
  final gesehen = <String>{};
  final out = <SpurQuelle>[];
  for (final q in roh) {
    final url = q.url.trim();
    if (!erlaubteUrl(url) || !gesehen.add(url)) continue;
    final titel = q.titel.trim().isEmpty ? Uri.parse(url).host : q.titel.trim();
    out.add(
        SpurQuelle(titel.length > 140 ? titel.substring(0, 140) : titel, url));
    if (out.length >= hoechstens) break;
  }
  return out;
}

class SpurKnoten {
  SpurKnoten({
    required this.id,
    required this.thema,
    required this.eltern,
    required this.zeit,
    this.grund = '',
    List<SpurQuelle>? quellen,
    this.notiz = '',
  }) : quellen = quellen ?? [];

  final String id;
  final String thema;

  /// Id of the step before, null for the start.
  final String? eltern;
  final DateTime zeit;

  /// Why this step was taken, e.g. "Pfad: Person".
  final String grund;
  List<SpurQuelle> quellen;
  String notiz;

  Map<String, dynamic> toJson() => {
        'id': id,
        'thema': thema,
        if (eltern != null) 'eltern': eltern,
        'zeit': zeit.toIso8601String(),
        if (grund.isNotEmpty) 'grund': grund,
        if (quellen.isNotEmpty)
          'quellen': [for (final q in quellen) q.toJson()],
        if (notiz.isNotEmpty) 'notiz': notiz,
      };

  static SpurKnoten? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = '${j['id'] ?? ''}';
    final thema = '${j['thema'] ?? ''}'.trim();
    if (id.isEmpty || thema.isEmpty) return null;
    return SpurKnoten(
      id: id,
      thema: thema,
      eltern: j['eltern']?.toString(),
      zeit: DateTime.tryParse('${j['zeit'] ?? ''}') ?? DateTime.now(),
      grund: '${j['grund'] ?? ''}',
      quellen: [
        if (j['quellen'] is List)
          for (final q in j['quellen'] as List)
            if (SpurQuelle.fromJson(q) case final s?) s,
      ],
      notiz: '${j['notiz'] ?? ''}',
    );
  }
}

class KbSpur {
  KbSpur._(this.id, this.erstellt, this.knoten, this.aktiv);

  /// A new trail that starts with [thema].
  factory KbSpur.neu(String thema, {DateTime? jetzt}) {
    final t = jetzt ?? DateTime.now();
    final start = SpurKnoten(
        id: 'k0', thema: thema.trim(), eltern: null, zeit: t, grund: 'Start');
    return KbSpur._('s${t.microsecondsSinceEpoch}', t, [start], start.id);
  }

  final String id;
  final DateTime erstellt;
  final List<SpurKnoten> knoten;

  /// The step the user stands on.
  String aktiv;

  SpurKnoten get start => knoten.first;
  String get titel => start.thema;
  SpurKnoten? knotenMit(String id) {
    for (final k in knoten) {
      if (k.id == id) return k;
    }
    return null;
  }

  SpurKnoten get aktuell => knotenMit(aktiv) ?? start;
  DateTime get geaendert =>
      knoten.map((k) => k.zeit).reduce((a, b) => a.isAfter(b) ? a : b);

  List<SpurKnoten> kinder(String id) => [
        for (final k in knoten)
          if (k.eltern == id) k,
      ];

  /// Steps from the start to [id].
  List<SpurKnoten> pfad(String id) {
    final out = <SpurKnoten>[];
    var k = knotenMit(id);
    final gesehen = <String>{};
    while (k != null && gesehen.add(k.id)) {
      out.insert(0, k);
      k = k.eltern == null ? null : knotenMit(k.eltern!);
    }
    return out;
  }

  /// Number of separate ways (ends of branches).
  int get aeste => knoten.where((k) => kinder(k.id).isEmpty).length;

  static String _norm(String s) => s.trim().toLowerCase();

  /// Goes to [thema] from the current step. A topic already on the way
  /// back is reached again instead of added; a topic already tried from
  /// here is opened again; anything else is a new branch.
  SpurKnoten oeffne(String thema, {String grund = '', DateTime? jetzt}) {
    final n = _norm(thema);
    for (final k in pfad(aktiv)) {
      if (_norm(k.thema) == n) {
        aktiv = k.id;
        return k;
      }
    }
    for (final k in kinder(aktiv)) {
      if (_norm(k.thema) == n) {
        aktiv = k.id;
        return k;
      }
    }
    final neu = SpurKnoten(
      id: 'k${knoten.length}',
      thema: thema.trim(),
      eltern: aktiv,
      zeit: jetzt ?? DateTime.now(),
      grund: grund,
    );
    knoten.add(neu);
    aktiv = neu.id;
    return neu;
  }

  /// One step back towards the start.
  void zurueck() {
    final e = aktuell.eltern;
    if (e != null) aktiv = e;
  }

  void gehe(String id) {
    if (knotenMit(id) != null) aktiv = id;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'erstellt': erstellt.toIso8601String(),
        'aktiv': aktiv,
        'knoten': [for (final k in knoten) k.toJson()],
      };

  static KbSpur? fromJson(Object? j) {
    if (j is! Map || j['knoten'] is! List) return null;
    final knoten = [
      for (final k in j['knoten'] as List)
        if (SpurKnoten.fromJson(k) case final s?) s,
    ];
    if (knoten.isEmpty) return null;
    final s = KbSpur._(
      '${j['id'] ?? 's0'}',
      DateTime.tryParse('${j['erstellt'] ?? ''}') ?? knoten.first.zeit,
      knoten,
      '${j['aktiv'] ?? knoten.first.id}',
    );
    if (s.knotenMit(s.aktiv) == null) s.aktiv = knoten.first.id;
    return s;
  }

  /// The trail as plain text with its sources, to share or keep.
  String alsText() {
    final b = StringBuffer('Kaninchenbau-Spur: $titel\n')
      ..writeln('${knoten.length} Schritte, $aeste Wege\n');
    void schreibe(SpurKnoten k, int tiefe) {
      final einzug = '  ' * tiefe;
      b.writeln('$einzug- ${k.thema}'
          '${k.grund.isEmpty || k.grund == 'Start' ? '' : ' (${k.grund})'}');
      if (k.notiz.isNotEmpty) b.writeln('$einzug  Notiz: ${k.notiz}');
      for (final q in k.quellen) {
        b.writeln('$einzug  Quelle: ${q.titel} ${q.url}');
      }
      for (final c in kinder(k.id)) {
        schreibe(c, tiefe + 1);
      }
    }

    schreibe(start, 0);
    return b.toString();
  }
}

/// The trails on this phone, newest first.
class KbSpurSpeicher {
  KbSpurSpeicher._();

  static const grenze = 30;
  static const _key = 'kb_spuren_v1';

  static Future<List<KbSpur>> alle() async {
    try {
      final p = await SharedPreferences.getInstance();
      final roh = p.getString(_key);
      if (roh == null) return [];
      final liste = jsonDecode(roh);
      if (liste is! List) return [];
      return [
        for (final j in liste)
          if (KbSpur.fromJson(j) case final s?) s,
      ];
    } catch (e) {
      debugPrint('KbSpurSpeicher laden: ${e.runtimeType}');
      return [];
    }
  }

  static Future<void> _schreibe(List<KbSpur> liste) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode([for (final s in liste) s.toJson()]));
  }

  /// Saves [spur] in front; trails with a single step are not worth
  /// keeping and are skipped.
  static Future<bool> sichern(KbSpur spur) async {
    if (spur.knoten.length < 2) return false;
    try {
      final alt = await alle();
      await _schreibe([
        spur,
        for (final s in alt)
          if (s.id != spur.id) s,
      ].take(grenze).toList());
      return true;
    } catch (e) {
      debugPrint('KbSpurSpeicher sichern: ${e.runtimeType}');
      return false;
    }
  }

  static Future<void> loeschen(String id) async {
    try {
      await _schreibe([
        for (final s in await alle())
          if (s.id != id) s,
      ]);
    } catch (e) {
      debugPrint('KbSpurSpeicher loeschen: ${e.runtimeType}');
    }
  }
}
