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
}
