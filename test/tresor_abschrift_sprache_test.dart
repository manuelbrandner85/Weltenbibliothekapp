import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';

void main() {
  const deutsch = [
    TresorAbschnitt(0, 'Guten Abend, liebe Mitbürger.'),
    TresorAbschnitt(8, 'Wir haben die Lage geprüft, und es ist ernst.'),
  ];
  const englisch = [
    TresorAbschnitt(0, 'Good evening, my fellow citizens.'),
    TresorAbschnitt(
        8, 'This is the situation we are in, and it has been hard.'),
  ];

  test('German lines are named German even when English is spoken', () {
    expect(tresorAbschriftSprache(deutsch, gesprochen: 'en'), 'de');
    expect(tresorAbschriftZeile('de', 'en'),
        'Abschrift auf Deutsch, aus dem Englischen übertragen');
  });

  test('English lines stay English', () {
    expect(tresorAbschriftSprache(englisch, gesprochen: 'en'), 'en');
    expect(tresorAbschriftZeile('en', 'en'), 'Abschrift auf Englisch');
  });

  test('the note decides when the words do not', () {
    const kurz = [TresorAbschnitt(0, 'Moskau, 1962.')];
    expect(
        tresorAbschriftSprache(kurz,
            gesprochen: 'ru',
            hinweis: 'Zeitmarken ungefähr, ins Deutsche übertragen.'),
        'de');
    expect(tresorAbschriftSprache(kurz, gesprochen: 'ru'), 'ru');
    expect(tresorAbschriftZeile('de', 'ru'),
        'Abschrift auf Deutsch, aus dem Russischen übertragen');
    expect(tresorAbschriftZeile('de', 'la'),
        'Abschrift auf Deutsch, aus dem Lateinischen übertragen');
    expect(tresorAbschriftZeile('de', 'de'), 'Abschrift auf Deutsch');
  });

  test('lines with their own translation keep the original in the text', () {
    const mitDe = [TresorAbschnitt(0, 'Moskau, 1962.', 'Moskau, 1962.')];
    expect(
        tresorAbschriftSprache(mitDe,
            gesprochen: 'ru', hinweis: 'deutsche Übersetzung'),
        'ru');
  });

  test('a recording carries the note of its transcript', () {
    const akte = TresorAkte(
        id: 'a',
        welt: 'materie',
        rubrik: 'r',
        art: 'ton',
        titel: 'T',
        url: 'https://example.org');
    const s = TresorStueck(
        id: 's',
        teil: 'ton',
        titel: 'Rede',
        sprache: 'en',
        abschrift: deutsch,
        abschriftHinweis: 'Zeitmarken ungefähr, ins Deutsche übertragen.');
    final a = tresorAufnahme(akte, s);
    expect(a.abschriftHinweis, s.abschriftHinweis);
    expect(a.abschriftSprache, 'de');
    expect(
        TresorAkte.aus({'transcript_note': 'Auszug', 'lang': 'en'})
            .abschriftHinweis,
        'Auszug');
  });
}
