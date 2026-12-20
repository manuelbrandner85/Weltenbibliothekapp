// "Wissenstresor": own passages and notes, kept on this phone. With the
// person's consent a copy moves along with the account (mitnahme/).
//
// A passage is text the person marked while reading (a page of a complete
// book, a part of a lesson), with where it came from, so it opens again at
// the same place. A note is free text, optionally about a source. Saved
// entries of the app (Merkliste, bookmarks) stay in their own stores; the
// vault screen shows them together and can export everything as Markdown.

import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../mitnahme/mitnahme_signal.dart';

class TresorEintrag {
  const TresorEintrag({
    required this.id,
    required this.art,
    required this.text,
    required this.zeit,
    this.notiz = '',
    this.titel = '',
    this.welt = '',
    this.quelle = '',
    this.ref = const {},
  });

  final String id;

  /// 'stelle' (marked passage) or 'notiz' (own note).
  final String art;
  final String text;
  final DateTime zeit;

  /// Own words about a passage.
  final String notiz;

  /// Title of the book, lesson or page it comes from.
  final String titel;
  final String welt;

  /// 'buch' (ref: buch, kapitel, zeichen), a source of the search register
  /// (ref: id) or empty.
  final String quelle;
  final Map<String, dynamic> ref;

  TresorEintrag mitNotiz(String n) => TresorEintrag(
        id: id,
        art: art,
        text: text,
        zeit: zeit,
        notiz: n,
        titel: titel,
        welt: welt,
        quelle: quelle,
        ref: ref,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'a': art,
        'x': text,
        'z': zeit.toIso8601String(),
        if (notiz.isNotEmpty) 'n': notiz,
        if (titel.isNotEmpty) 't': titel,
        if (welt.isNotEmpty) 'w': welt,
        if (quelle.isNotEmpty) 'q': quelle,
        if (ref.isNotEmpty) 'r': ref,
      };

  static TresorEintrag? fromJson(Object? j) {
    if (j is! Map) return null;
    final zeit = DateTime.tryParse('${j['z'] ?? ''}');
    final text = '${j['x'] ?? ''}';
    if (zeit == null || (text.trim().isEmpty && '${j['n'] ?? ''}'.isEmpty)) {
      return null;
    }
    final r = j['r'];
    return TresorEintrag(
      id: '${j['id'] ?? zeit.microsecondsSinceEpoch}',
      art: j['a'] == 'notiz' ? 'notiz' : 'stelle',
      text: text,
      zeit: zeit,
      notiz: '${j['n'] ?? ''}',
      titel: '${j['t'] ?? ''}',
      welt: '${j['w'] ?? ''}',
      quelle: '${j['q'] ?? ''}',
      ref: r is Map ? Map<String, dynamic>.from(r) : const {},
    );
  }
}

class Tresor {
  Tresor._();

  static const _key = 'mein_wissen_tresor_v1';

  /// Longest passage that is kept.
  static const maxText = 4000;

  static final _zufall = math.Random();

  static Future<List<TresorEintrag>> alle() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null || raw.isEmpty) return const [];
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [
        for (final j in list)
          if (TresorEintrag.fromJson(j) case final e?) e,
      ]..sort((a, b) => b.zeit.compareTo(a.zeit));
    } catch (_) {
      return const [];
    }
  }

  static Future<void> _speichern(List<TresorEintrag> e) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode([for (final x in e) x.toJson()]));
    MitnahmeSignal.melde();
  }

  static String neueId() =>
      '${DateTime.now().microsecondsSinceEpoch}${_zufall.nextInt(1 << 20)}';

  /// Adds a passage or note and returns it. The same passage of the same
  /// source is kept once.
  static Future<TresorEintrag> lege({
    required String art,
    required String text,
    String notiz = '',
    String titel = '',
    String welt = '',
    String quelle = '',
    Map<String, dynamic> ref = const {},
  }) async {
    final t = text.trim();
    final e = TresorEintrag(
      id: neueId(),
      art: art == 'notiz' ? 'notiz' : 'stelle',
      text: t.length > maxText ? '${t.substring(0, maxText)} …' : t,
      zeit: DateTime.now(),
      notiz: notiz.trim(),
      titel: titel.trim(),
      welt: welt,
      quelle: quelle,
      ref: ref,
    );
    final alt = await alle();
    final doppelt = alt.any((x) =>
        x.art == e.art &&
        x.text == e.text &&
        x.titel == e.titel &&
        e.text.isNotEmpty);
    if (doppelt)
      return alt.firstWhere((x) => x.text == e.text && x.titel == e.titel);
    await _speichern([e, ...alt]);
    return e;
  }

  static Future<void> aendere(TresorEintrag e) async => _speichern([
        for (final x in await alle()) x.id == e.id ? e : x,
      ]);

  static Future<void> entferne(String id) async => _speichern([
        for (final x in await alle())
          if (x.id != id) x,
      ]);

  static Future<void> loeschen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    MitnahmeSignal.melde();
  }
}

/// A saved entry of another store, for the export.
class TresorZeile {
  const TresorZeile(this.titel, this.unter);
  final String titel;
  final String unter;
}

String _datum(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

/// Everything of the vault as Markdown, to share or keep elsewhere.
String tresorAlsMarkdown({
  required List<TresorEintrag> eigene,
  List<TresorZeile> gemerkt = const [],
  List<TresorZeile> lesezeichen = const [],
  DateTime? stand,
}) {
  final b = StringBuffer()
    ..writeln('# Mein Wissenstresor')
    ..writeln()
    ..writeln(
        'Aus der Weltenbibliothek, Stand ${_datum(stand ?? DateTime.now())}.')
    ..writeln();
  final stellen = eigene.where((e) => e.art == 'stelle').toList();
  final notizen = eigene.where((e) => e.art == 'notiz').toList();
  if (stellen.isNotEmpty) {
    b
      ..writeln('## Markierte Stellen')
      ..writeln();
    for (final e in stellen) {
      for (final zeile in e.text.split('\n')) {
        b.writeln('> $zeile');
      }
      b.writeln();
      final herkunft = [
        if (e.titel.isNotEmpty) e.titel,
        _datum(e.zeit),
      ].join(', ');
      b
        ..writeln('— $herkunft')
        ..writeln();
      if (e.notiz.isNotEmpty) {
        b
          ..writeln('Meine Notiz: ${e.notiz}')
          ..writeln();
      }
    }
  }
  if (notizen.isNotEmpty) {
    b
      ..writeln('## Notizen')
      ..writeln();
    for (final e in notizen) {
      final kopf =
          e.titel.isEmpty ? _datum(e.zeit) : '${e.titel}, ${_datum(e.zeit)}';
      b
        ..writeln('### $kopf')
        ..writeln()
        ..writeln(e.notiz.isNotEmpty ? e.notiz : e.text)
        ..writeln();
    }
  }
  void liste(String kopf, List<TresorZeile> z) {
    if (z.isEmpty) return;
    b
      ..writeln('## $kopf')
      ..writeln();
    for (final x in z) {
      b.writeln(x.unter.isEmpty ? '- ${x.titel}' : '- ${x.titel} (${x.unter})');
    }
    b.writeln();
  }

  liste('Gemerkt', gemerkt);
  liste('Lesezeichen in Büchern', lesezeichen);
  if (stellen.isEmpty &&
      notizen.isEmpty &&
      gemerkt.isEmpty &&
      lesezeichen.isEmpty) {
    b.writeln('Noch leer.');
  }
  return b.toString().trimRight();
}
