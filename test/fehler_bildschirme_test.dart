import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/config/wb_design.dart';
import 'package:weltenbibliothek/screens/shared/advanced_search_delegate.dart';
import 'package:weltenbibliothek/screens/shared/profile_editor_input.dart';
import 'package:weltenbibliothek/widgets/user_quick_profile_sheet.dart';
import 'package:weltenbibliothek/widgets/wb/wb_world_meta.dart';

void main() {
  group('parseGermanDate', () {
    test('accepts real dates', () {
      expect(parseGermanDate('15.03.1990'), DateTime(1990, 3, 15));
      expect(parseGermanDate('29.02.2000'), DateTime(2000, 2, 29));
      expect(parseGermanDate('31.12.1999'), DateTime(1999, 12, 31));
    });

    test('rejects impossible dates instead of rolling over', () {
      expect(parseGermanDate('31.02.1990'), isNull);
      expect(parseGermanDate('30.02.2001'), isNull);
      expect(parseGermanDate('29.02.1900'), isNull);
      expect(parseGermanDate('31.04.1990'), isNull);
      expect(parseGermanDate('15.13.1990'), isNull);
      expect(parseGermanDate('00.05.1990'), isNull);
      expect(parseGermanDate('12.00.1990'), isNull);
    });

    test('rejects malformed input', () {
      expect(parseGermanDate(''), isNull);
      expect(parseGermanDate('1.3.1990'), isNull);
      expect(parseGermanDate('15-03-1990'), isNull);
    });
  });

  group('remoteAvatarUrlOrNull', () {
    test('keeps remote URLs', () {
      expect(remoteAvatarUrlOrNull('https://cdn.example.org/a.jpg'),
          'https://cdn.example.org/a.jpg');
    });

    test('drops local file paths and empty values', () {
      expect(remoteAvatarUrlOrNull('/data/user/0/app/cache/img.jpg'), isNull);
      expect(remoteAvatarUrlOrNull('file:///tmp/x.png'), isNull);
      expect(remoteAvatarUrlOrNull(''), isNull);
      expect(remoteAvatarUrlOrNull(null), isNull);
    });
  });

  group('escapeLikePattern', () {
    test('escapes LIKE wildcards', () {
      expect(escapeLikePattern('max_mustermann'), r'max\_mustermann');
      expect(escapeLikePattern('100%'), r'100\%');
      expect(escapeLikePattern(r'a\b'), r'a\\b');
      expect(escapeLikePattern('Anna'), 'Anna');
    });
  });

  group('advanced search per world', () {
    test('Materie and Energie keep their fixed categories', () {
      expect(fixedSearchCategories('materie'), contains('conspiracy'));
      expect(fixedSearchCategories('energie'), contains('meditation'));
      expect(fixedPopularSearches('materie'), isNotEmpty);
    });

    test('Vorhang and Ursprung use their own data instead of Energie', () {
      for (final w in ['vorhang', 'ursprung']) {
        expect(fixedSearchCategories(w), isNull);
        expect(fixedPopularSearches(w), isNull);
      }
    });

    test('topSearchTerms orders by frequency and dedupes', () {
      final terms = topSearchTerms(
          ['power', 'secret', 'Power', 'shadow', 'secret', 'power', ' '],
          max: 2);
      expect(terms, ['power', 'secret']);
    });

    test('category labels cover Vorhang/Ursprung categories', () {
      expect(searchCategoryLabel('power'), 'Macht');
      expect(searchCategoryLabel('indigenous'), 'Naturvölker');
      expect(searchCategoryLabel('ancient_wisdom'), 'Alte Weisheit');
      expect(searchCategoryLabel('unbekannt'), 'unbekannt');
    });
  });

  group('wbWorld meta', () {
    test('names all four worlds', () {
      expect(wbWorldName('materie'), 'Materie');
      expect(wbWorldName('energie'), 'Energie');
      expect(wbWorldName('vorhang'), 'Vorhang');
      expect(wbWorldName('ursprung'), 'Ursprung');
      expect(wbWorldName(null), '');
    });

    test('emoji and colours are distinct per world', () {
      final emojis = wbWorldKeys.map(wbWorldEmoji).toSet();
      expect(emojis.length, 4);
      expect(wbWorldColor('vorhang'), WbDesign.accent('vorhang'));
      expect(wbWorldColor('ursprung'), WbDesign.accent('ursprung'));
      expect(wbWorldColor('ursprung'), isNot(WbDesign.accent('energie')));
      expect(wbWorldColor('xyz'), Colors.blueGrey);
    });
  });
}
