import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';

import '../test_shots/tresor_stuecke_fixture.dart';

void main() {
  final alle = tresorBeispielStuecke;

  test('every exhibit but chapters and figures lies in exactly one tray', () {
    for (final s in alle) {
      final n = tresorFaecher.where((f) => f.teile.contains(s.teil)).length;
      expect(n, const {'kapitel', 'zahl'}.contains(s.teil) ? 0 : 1,
          reason: s.teil);
    }
  });

  test('photos only from known places and with a credit', () {
    TresorStueck bild(String url, String credit) => TresorStueck.aus({
          'id': 'x',
          'part': 'bild',
          'title': 'x',
          'image_url': url,
          'image_credit': credit,
        });
    const gut = 'https://upload.wikimedia.org/a.jpg';
    expect(bild(gut, 'NASA').hatBild, isTrue);
    expect(bild(gut, '').hatBild, isFalse);
    expect(bild('https://example.org/a.jpg', 'NASA').hatBild, isFalse);
  });

  test('the long story replaces the short one and keeps the other side', () {
    const kurz = [TresorKapitel('Kurz', 'x')];
    const akte = TresorAkte(
        id: 'a',
        welt: 'materie',
        rubrik: 'r',
        art: 'dokument',
        titel: 't',
        url: 'https://example.org',
        kurz: 'k',
        gegen: 'g');
    expect(tresorLangeKapitel(akte, const [], kurz), same(kurz));
    expect([
      for (final k in tresorLangeKapitel(akte, alle, kurz)) k.titel
    ], [
      'Der Plan auf dem Schreibtisch',
      'Wie er ans Licht kam',
      'Die andere Seite'
    ]);
  });

  test('a recording plays without a transcript', () {
    final ton = alle.firstWhere((s) => s.teil == 'ton');
    const akte = TresorAkte(
        id: 'a',
        welt: 'materie',
        rubrik: 'r',
        art: 'dokument',
        titel: 't',
        url: 'https://example.org',
        kurz: 'k');
    final a = tresorAufnahme(akte, ton);
    expect(a.medienUrl, startsWith('https://archive.org/'));
    expect(a.art, 'ton');
  });

  TresorStueck stueck(String teil,
          {String medien = '',
          String quelle = 'https://example.org/q',
          Map<String, Object?> data = const {}}) =>
      TresorStueck.aus({
        'id': 's',
        'part': teil,
        'title': 'T',
        'body': 'Kurz.',
        'media_url': medien,
        'source_title': 'Q',
        'source_url': quelle,
        'data': data,
      });

  const akte = TresorAkte(
      id: 'a',
      welt: 'materie',
      rubrik: 'r',
      art: 'dokument',
      titel: 't',
      url: 'https://example.org',
      kurz: 'k');

  test('a full text is read with its long original', () {
    final s = stueck('dokument', data: {
      'sprache': 'en',
      'original_lang': 'en',
      'full_de': 'Erster Satz. Zweiter Satz.',
      'original': 'First sentence. Second sentence.',
    });
    expect(s.hatVolltext, isTrue);
    expect(s.volltext, 'Erster Satz. Zweiter Satz.');
    expect(s.hatVolltextOriginal, isTrue);
    expect(s.volltextOriginal, 'First sentence. Second sentence.');
    expect(s.hatKurzOriginal, isFalse);
    // Marks of description and full text share one source.
    expect(s.markierQuelle, 'Kurz.\n\nErster Satz. Zweiter Satz.');
    expect(s.markierQuelle.substring(s.volltextVersatz), s.volltext);
  });

  test('a short quotation is no full original', () {
    final s = stueck('dokument', data: {
      'sprache': 'en',
      'full_de': 'Ein langer deutscher Volltext. ' * 20,
      'original': 'A quote.',
    });
    expect(s.hatVolltext, isTrue);
    expect(s.hatVolltextOriginal, isFalse);
    expect(s.hatKurzOriginal, isTrue);
  });

  test('a German document is not shown twice', () {
    final s = stueck('dokument', data: {
      'sprache': 'de',
      'full_de': 'Der Bericht.',
      'original': 'Der Bericht.',
    });
    expect(s.hatVolltext, isTrue);
    expect(s.hatVolltextOriginal, isFalse);
    expect(s.hatKurzOriginal, isFalse);
  });

  test('transcript and summary of a recording are read', () {
    final s = stueck('ton',
        medien: 'https://archive.org/download/x/rede.mp3',
        data: {
          'sprache': 'en',
          'summary': 'Worum es geht.',
          'transcript_note': 'Zeitmarken ungefähr',
          'transcript': [
            {'t': 0, 'text': 'Guten Abend.'},
            {'t': 4.5, 'text': 'Heute spreche ich.', 'de': ''},
            {'t': 9, 'text': ' '},
            'kein Abschnitt',
          ],
        });
    expect([for (final t in s.abschrift) t.sekunde], [0, 4.5]);
    expect(s.abschrift.first.text, 'Guten Abend.');
    expect(s.abschriftHinweis, 'Zeitmarken ungefähr');
    expect(s.zusammenfassung, 'Worum es geht.');
    expect(s.spielbar, isTrue);
    final a = tresorAufnahme(akte, s);
    expect(a.transkript, hasLength(2));
    expect(a.medienUrl, 'https://archive.org/download/x/rede.mp3');
    expect(a.kurz, contains('Worum es geht.'));
  });

  test('a recording without a file opens its source instead', () {
    final ohne = stueck('video');
    expect(ohne.spielbar, isFalse);
    expect(ohne.aufnahmeSeite, 'https://example.org/q');
    expect(tresorAufnahme(akte, ohne).medienUrl, isNull);

    // A web page is no file either: it opens outside.
    final seite =
        stueck('video', medien: 'https://www.youtube.com/watch?v=abc');
    expect(seite.spielbar, isFalse);
    expect(seite.aufnahmeSeite, 'https://www.youtube.com/watch?v=abc');
    expect(tresorAufnahme(akte, seite).medienUrl, isNull);

    expect(stueck('ton', quelle: '').aufnahmeSeite, isEmpty);
    expect(stueck('ton', medien: 'http://x.org/a.mp3').spielbar, isFalse);
    expect(
        stueck('video', medien: 'https://x.org/a.MP4?s=1').aufnahmeSeite, '');
  });

  test('the sample has a full text and a transcript', () {
    expect(alle.where((s) => s.hatVolltext), hasLength(1));
    final video = alle.firstWhere((s) => s.teil == 'video');
    expect(video.abschrift, isNotEmpty);
    expect(video.spielbar, isFalse);
  });

  test('names of the languages', () {
    expect(tresorSprachen['cs'], 'Tschechisch');
    expect(tresorSprachen['pl'], 'Polnisch');
    expect(tresorSprachen['sv'], 'Schwedisch');
  });
}
