import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/besondere_orte.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/data/datenschutz.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/data/vier_linsen.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche_quellen.dart';
import 'package:weltenbibliothek/services/merkliste.dart';
import 'package:weltenbibliothek/widgets/global_search_sheet.dart';

SuchTreffer _t(String id, String titel, {String worte = ''}) => SuchTreffer(
      id: id,
      titel: titel,
      untertitel: 'Vorhang · Probe',
      welt: 'vorhang',
      worte: worte,
      oeffnen: (_) {},
    );

LokaleQuelle _lokal(List<SuchTreffer> e) => LokaleQuelle(
    id: 'probe', name: 'Probe', icon: Icons.search, eintraege: () => e);

NetzQuelle _netz(String name, Future<List<SuchTreffer>> Function() f) =>
    NetzQuelle(id: name, name: name, icon: Icons.search, frage: (_) => f());

LokaleQuelle _quelle(String id) => appSuche.quelle(id)! as LokaleQuelle;

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('der beste Treffer steht oben', () async {
    final q = _lokal([
      _t('c', 'Etwas anderes', worte: 'über die Pyramide'),
      _t('b', 'Die Pyramide von Gizeh'),
      _t('a', 'Pyramide'),
    ]);
    expect((await q.suche('pyramide')).map((t) => t.id), ['a', 'b', 'c']);
    expect(await q.suche('zebra'), isEmpty);
  });

  test('ein Ausfall wird genannt und verdeckt die anderen nicht', () async {
    final s = AppSuche([
      _lokal([_t('a', 'Pyramide')]),
      _netz('Videos', () async => throw const SocketException('kein Netz')),
      _netz('Beiträge', () => Completer<List<SuchTreffer>>().future),
    ], geduld: const Duration(milliseconds: 20));
    final letzt = await s.suche('pyramide').last;
    expect(letzt.anzahl, 1);
    expect(letzt.offen, 0);
    expect(letzt.ausgefallen.map((q) => q.name), ['Videos', 'Beiträge']);
  });

  test('jede Quelle und jeder Eintrag ist eindeutig und beschriftet', () {
    final ids = appSuche.quellen.map((q) => q.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    for (final q in appSuche.quellen.whereType<LokaleQuelle>()) {
      expect(q.eintraege, isNotEmpty, reason: q.id);
      final gesehen = <String>{};
      for (final t in q.eintraege) {
        expect(gesehen.add(t.id), isTrue, reason: '${q.id}: ${t.id}');
        expect(t.titel.trim(), isNotEmpty, reason: '${q.id}: ${t.id}');
        expect(const ['', 'materie', 'energie', 'vorhang', 'ursprung'],
            contains(t.welt));
      }
    }
  });

  test('alle Akten, Bücher, Lehren und Symbole sind dabei', () {
    for (final b in alleAktenBereiche) {
      expect(_quelle('akte').nachId(b.id), isNotNull, reason: b.id);
      for (final t in b.themen) {
        expect(_quelle('akte').nachId('${b.id}/${t.id}'), isNotNull);
      }
    }
    for (final b in buchKatalog) {
      expect(_quelle('buch').nachId(b.id), isNotNull, reason: b.id);
    }
    for (final l in alleLehren) {
      expect(_quelle('lehre').nachId(l.id), isNotNull, reason: l.id);
    }
    for (final s in alleSymbole) {
      expect(_quelle('symbol').nachId(s.id), isNotNull, reason: s.id);
    }
  });

  test('jeder Name auf den Startseiten der Welten wird gefunden', () async {
    for (final f in const [
      'lib/screens/materie/home_tab_v5.dart',
      'lib/screens/energie/home_tab_v5.dart',
      'lib/screens/vorhang/vorhang_home_tab.dart',
      'lib/screens/ursprung/ursprung_home_tab.dart',
    ]) {
      final namen = RegExp(r"label: '([^']+)'")
          .allMatches(File(f).readAsStringSync())
          .map((m) => m.group(1)!);
      expect(namen, isNotEmpty, reason: f);
      for (final n in namen) {
        final treffer = [
          ...await _quelle('werkzeug').suche(n),
          ...await _quelle('akte').suche(n),
        ];
        expect(treffer, isNotEmpty, reason: '$f: $n');
      }
    }
  });

  test('umbenannte Seiten findet man auch unter dem alten Namen', () async {
    const namen = {
      'RV-Trainer': 'Fernwahrnehmung',
      'CO2-Toleranz': 'Atem anhalten',
      'Als Lernpfad ansehen': 'Lernen in Ursprung',
      'Bibliothek Ursprung': 'Lehren Ursprung',
      'Abschlussprüfung': 'Lernen in Vorhang',
      'Übungen': 'Übungen',
    };
    for (final e in namen.entries) {
      final titel =
          (await _quelle('werkzeug').suche(e.key)).map((t) => t.titel);
      expect(titel, contains(e.value), reason: e.key);
    }
    // The id stays, it may be on a saved list.
    expect(
        _quelle('werkzeug').nachId('ursprung/Bibliothek Ursprung'), isNotNull);
  });

  test('Versuche, Körpersprache und Mudras werden gefunden', () async {
    for (final (quelle, wort) in const [
      ('vorhang_mehr', 'Milgram'),
      ('vorhang_mehr', 'Stanford-Experiment'),
      ('vorhang_mehr', 'Retusche'),
      ('spirit', 'Mudra'),
    ]) {
      expect(await _quelle(quelle).suche(wort), isNotEmpty, reason: wort);
    }
  });

  test('die Karten-Verweise der besonderen Orte führen zu einem Ort', () {
    final wege = [
      for (final o in besondereOrte)
        for (final v in o.verweise)
          if (v.quelle == 'ort') v.id,
    ];
    expect(wege, isNotEmpty);
    for (final id in wege) {
      expect(_quelle('ort').nachId(id), isNotNull, reason: id);
    }
  });

  test('die vier Blickwinkel führen zu Inhalten, die es gibt', () {
    for (final l in linsen) {
      for (final v in l.wege.values) {
        if (v.quelle == 'artikel') continue;
        expect(_quelle(v.quelle).nachId(v.id), isNotNull,
            reason: '${l.slug}: ${v.quelle}/${v.id}');
      }
    }
  });

  test('gemerkte Lehren, Akten und Symbole stehen in ihrer Welt', () async {
    final akte = alleAktenBereiche.first.themen.first;
    final lehre = alleLehren.first;
    await Merkliste.setze('akte', akte.id, true);
    await Merkliste.setze('lehre', lehre.id, true);
    await Merkliste.setze('lehre', 'gibt_es_nicht', true);
    final inWelt = await Merkliste.inWelt(lehre.world);
    expect(inWelt.map((e) => e.$2.titel), contains(lehre.title));
    final materie = await Merkliste.inWelt('materie');
    final (quelle, t) =
        materie.firstWhere((e) => e.$1 == 'akte', orElse: () => throw 'fehlt');
    expect(t.titel, akte.titel);
    await Merkliste.entferne(quelle, t);
    expect(await Merkliste.istGemerkt('akte', akte.id), isFalse);
  });

  test('der Datenschutztext verspricht kein reines Gerät mehr', () {
    final alles = datenschutzAbsaetze.map((a) => '${a.$1} ${a.$2}').join(' ');
    expect(alles, contains('auf dem Server'));
    expect(alles, isNot(contains('keine Cloud')));
  });

  testWidgets('das Suchfenster nennt einen Ausfall und passt aufs Handy',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    final suche = AppSuche([
      _lokal([_t('a', 'Die Pyramide mit einem sehr langen Namen aus Gizeh')]),
      _netz('Videos', () async => throw const SocketException('kein Netz')),
    ]);
    await tester.pumpWidget(MaterialApp(
      theme: EnhancedAppThemes.darkTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: GlobalSearchView(frage: 'pyramide', suche: suche),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Gizeh'), findsWidgets);
    expect(find.textContaining('Hier konnten wir gerade nicht suchen: Videos'),
        findsOneWidget);
  });
}
