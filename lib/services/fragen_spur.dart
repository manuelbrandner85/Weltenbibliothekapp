// The way through the great questions: every level opened, own questions and
// the notes to them. Stays on this phone.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SpurPunkt {
  SpurPunkt({
    this.frage = '',
    this.ebene = 0,
    this.eigene = '',
    required this.wann,
    this.notiz = '',
  });

  /// Id of a great question, empty for an own question.
  final String frage;

  /// 1 to 5.
  final int ebene;
  final String eigene;
  final DateTime wann;
  String notiz;

  String get schluessel => eigene.isEmpty ? '$frage/$ebene' : 'eigen/$eigene';

  Map<String, dynamic> toJson() => {
        'f': frage,
        'e': ebene,
        'q': eigene,
        'w': wann.millisecondsSinceEpoch,
        'n': notiz,
      };

  static SpurPunkt? fromJson(Object? j) {
    if (j is! Map) return null;
    final f = j['f'], e = j['e'], q = j['q'], w = j['w'], n = j['n'];
    if (w is! int) return null;
    final p = SpurPunkt(
      frage: f is String ? f : '',
      ebene: e is int ? e : 0,
      eigene: q is String ? q : '',
      wann: DateTime.fromMillisecondsSinceEpoch(w),
      notiz: n is String ? n : '',
    );
    return p.frage.isEmpty && p.eigene.isEmpty ? null : p;
  }
}

class FragenSpur extends ChangeNotifier {
  FragenSpur._();
  static final FragenSpur instance = FragenSpur._();

  static const _key = 'grosse_fragen_spur';
  static const _hoechstens = 200;

  final List<SpurPunkt> _punkte = [];
  Future<void>? _geladen;

  List<SpurPunkt> get punkte => List.unmodifiable(_punkte);

  Future<void> lade() => _geladen ??= _lade();

  Future<void> _lade() async {
    try {
      final p = await SharedPreferences.getInstance();
      final roh = p.getString(_key);
      if (roh == null) return;
      final liste = jsonDecode(roh);
      if (liste is! List) return;
      _punkte
        ..clear()
        ..addAll(liste.map(SpurPunkt.fromJson).whereType<SpurPunkt>());
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('Spur: $e');
    }
  }

  Future<void> _sichere() async {
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _key, jsonEncode([for (final x in _punkte) x.toJson()]));
    } catch (e) {
      if (kDebugMode) debugPrint('Spur: $e');
    }
  }

  bool warSchon(String frage, int ebene) =>
      _punkte.any((p) => p.frage == frage && p.ebene == ebene);

  int tiefe(String frage) => {
        for (final p in _punkte)
          if (p.frage == frage) p.ebene
      }.length;

  SpurPunkt? punkt(String schluessel) {
    for (final p in _punkte) {
      if (p.schluessel == schluessel) return p;
    }
    return null;
  }

  /// Every place stays on the trail once, where it was first reached.
  Future<void> besuche(String frage, int ebene) async {
    await lade();
    if (warSchon(frage, ebene)) return;
    _neu(SpurPunkt(frage: frage, ebene: ebene, wann: DateTime.now()));
    await _sichere();
  }

  Future<void> eigeneFrage(String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    await lade();
    if (punkt('eigen/$t') != null) return;
    _neu(SpurPunkt(eigene: t, wann: DateTime.now()));
    await _sichere();
  }

  void _neu(SpurPunkt p) {
    _punkte.add(p);
    // Places with a note are kept.
    if (_punkte.length > _hoechstens) {
      final i = _punkte.indexWhere((x) => x.notiz.isEmpty);
      if (i >= 0) _punkte.removeAt(i);
    }
  }

  Future<void> notiere(String schluessel, String text) async {
    await lade();
    final p = punkt(schluessel);
    if (p == null) return;
    p.notiz = text.trim();
    await _sichere();
  }

  Future<void> entferne(String schluessel) async {
    await lade();
    _punkte.removeWhere((p) => p.schluessel == schluessel);
    await _sichere();
  }

  Future<void> leere() async {
    await lade();
    _punkte.clear();
    await _sichere();
  }

  @visibleForTesting
  void zuruecksetzen() {
    _punkte.clear();
    _geladen = null;
  }
}
