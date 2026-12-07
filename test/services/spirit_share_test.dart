import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/human_design_service.dart';
import 'package:weltenbibliothek/services/natal_astrology_service.dart';
import 'package:weltenbibliothek/services/spirit_share.dart';

void main() {
  final birth = DateTime.utc(1990, 5, 17, 6, 30);

  test('natal and Human Design reports have no empty paragraph', () async {
    final natal = natalSections(NatalAstrology.compute(
        birthDateUtc: birth, latitude: 52.52, longitude: 13.405));
    final hd = humanDesignSections(HumanDesign.compute(birthDateUtc: birth));
    expect(natal.length, greaterThan(10));
    for (final s in [...natal, ...hd]) {
      expect(s.text.trim(), isNotEmpty, reason: s.title);
    }
    final pdf = await spiritPdf('Geburtshoroskop Zoë', '17.5.1990', natal);
    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
  });
}
