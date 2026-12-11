import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/live/wb_call_avatar.dart';

void main() {
  test('same person always gets the same figure', () {
    expect(wbCallAvatarAsset('energie', 'user-42', WbGender.female),
        wbCallAvatarAsset('energie', 'user-42', WbGender.female));
    // Known value: protects against a silent change of the hash, which would
    // give everybody a new figure.
    expect(wbStableHash('a'), 0xe40c292c);
  });

  test('figure matches the gender and every group is used', () {
    for (final g in WbGender.values) {
      final seen = <int>{
        for (var i = 0; i < 300; i++) wbCallAvatarIndex('nutzer_$i', g),
      };
      expect(seen, wbCallFigures[g]!.toSet(), reason: g.name);
    }
  });

  test('groups cover all sixteen figures exactly once', () {
    final all = [for (final l in wbCallFigures.values) ...l]..sort();
    expect(all, List.generate(16, (i) => i + 1));
  });

  test('codes round trip, unknown means neutral', () {
    for (final g in WbGender.values) {
      expect(WbGender.fromCode(g.code), g);
    }
    expect(WbGender.fromCode(null), WbGender.none);
    expect(WbGender.fromCode('x'), WbGender.none);
  });

  test('path format and unknown world', () {
    expect(wbCallAvatarAsset('vorhang', '', WbGender.male),
        'assets/images/avatars3d/avatar_vorhang_03.webp');
    expect(wbCallAvatarAsset('irgendwas', 'x'),
        startsWith('assets/images/avatars3d/avatar_materie_'));
  });

  test('shared figure number is checked', () {
    expect(wbParseFigure('7'), 7);
    expect(wbParseFigure('0'), isNull);
    expect(wbParseFigure('17'), isNull);
    expect(wbParseFigure('m'), isNull);
    expect(wbParseFigure(null), isNull);
    expect(wbCallFigureAsset('ursprung', 4),
        'assets/images/avatars3d/avatar_ursprung_04.webp');
  });
}
