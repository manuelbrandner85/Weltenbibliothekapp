import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche.dart';
import 'package:weltenbibliothek/services/error_reporting_service.dart';
import 'package:weltenbibliothek/utils/suche.dart';

SuchTreffer _t(String titel) => SuchTreffer(
    id: titel, titel: titel, untertitel: '', welt: '', oeffnen: (_) {});

void main() {
  test('umlauts and order do not matter', () {
    expect(sucheTrifft('kraeuter alte', ['Alte Kräuter']), isTrue);
    expect(sucheTrifft('KRÄUTER', ['kräuter', null]), isTrue);
    expect(sucheTrifft('  ', ['x']), isTrue);
    expect(sucheTrifft('stein', ['Kräuter']), isFalse);
  });

  test('a typing error is forgiven, short words are not guessed', () {
    expect(tippfehler('pyramide', 'pyramide'), 0);
    expect(tippfehler('pyramdie', 'pyramide'), 1);
    expect(sucheAehnlich('Pyrmide', 'Die Pyramide von Gizeh'), isTrue);
    expect(sucheAehnlich('Haus', 'Maus'), isFalse);
    expect(sucheAehnlich('Zebra', 'Pyramide'), isFalse);
  });

  test('exact hits win, guesses only without them', () {
    final alle = [_t('Pyramide'), _t('Pyramiden in Mexiko'), _t('Runen')];
    expect(ordneTreffer(alle, 'pyramide').length, 2);
    expect(ordneTreffer(alle, 'pyrmaide').first.titel, 'Pyramide');
    expect(ordneTreffer(alle, 'qqqqqq'), isEmpty);
  });

  test('marked parts keep the original text', () {
    for (final t in ['Die Kräuter-Straße', 'Größe ß', 'x']) {
      for (final q in ['kraeuter', 'strasse', 'oe', 'ss', '']) {
        final s = sucheMarkiert(t, q,
            stil: const TextStyle(), farbe: const Color(0xFFFFFFFF));
        expect(s.toPlainText(), t);
      }
    }
    final s = sucheMarkiert('Die Kräuter', 'kraeuter',
        stil: const TextStyle(), farbe: const Color(0xFFFFFFFF));
    expect((s.children!.last as TextSpan).text, 'Kräuter');
  });

  test('an error is sent once, missing internet never', () {
    final r = ErrorReportingService();
    expect(r.worthSending('RangeError 3'), isTrue);
    expect(r.worthSending('RangeError 4'), isFalse);
    expect(r.worthSending('SocketException: no'), isFalse);
    expect(r.worthSending(''), isFalse);
  });
}
