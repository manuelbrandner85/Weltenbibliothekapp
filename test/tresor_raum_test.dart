import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_raum.dart';

void main() {
  test('a flight place knows the places it was connected with', () {
    final z = TresorRaumZeile.aus(const {
      'id': 'epstein-flug-paris',
      'part': 'flug',
      'title': 'Paris',
      'data': {
        'lat': 48,
        'lng': 2.4,
        'ziele': ['london']
      },
    });
    expect(z.lat, 48.0);
    expect(z.ziele, ['epstein-flug-london']);
  });

  test('a message keeps German and original side by side', () {
    final z = TresorRaumZeile.aus(const {
      'id': 'm',
      'part': 'mail',
      'title': 'T',
      'data': {
        'beleg': 'umstritten',
        'teile': [
          {'wer': 'A', 'wann': '2019', 'de': 'Danke!', 'en': 'Thanks!'}
        ]
      },
    });
    expect(z.briefe.single.deutsch, 'Danke!');
    expect(z.briefe.single.original, 'Thanks!');
    expect(z.beleg, 'umstritten');
  });

  test('broken rows do not crash', () {
    expect(TresorRaumZeile.aus(const {'id': 'x', 'data': 'kaputt'}).briefe,
        isEmpty);
  });

  test('amounts read in German', () {
    expect(tresorBetrag(30.7), '30,7 Mio. \$');
    expect(tresorBetrag(290), '290 Mio. \$');
    expect(tresorBetrag(0.85), '850.000 \$');
  });
}
