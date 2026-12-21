import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilage.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilagen_energie.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilagen_materie.dart';
import 'package:weltenbibliothek/data/wissen/artikel_beilagen_ursprung.dart';
import 'package:weltenbibliothek/models/knowledge_extended_models.dart';
import 'package:weltenbibliothek/screens/wissen/artikel_verweise.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';

void main() {
  final artikel = UnifiedKnowledgeService.mitgelieferteArtikel;
  final ids = artikel.map((e) => e.id).toSet();

  test('every article is there once, with text and sources', () {
    expect(ids, hasLength(artikel.length));
    for (var i = 1; i <= 50; i++) {
      final n = '$i'.padLeft(3, '0');
      expect(ids, contains('ene_$n'));
      // 14 and 15 never existed.
      if (i != 14 && i != 15) expect(ids, contains('mat_$n'));
    }
    for (final a in artikel) {
      expect(a.title.trim(), isNotEmpty, reason: a.id);
      expect(a.description.trim(), isNotEmpty, reason: a.id);
      expect(a.fullContent.length, greaterThan(1500), reason: a.id);
      expect(beilageFuer(a.id).quellen, isNotEmpty, reason: a.id);
      expect(beilageFuer(a.id).bilder, isNotEmpty, reason: a.id);
    }
    expect({
      ...materieBeilagen.keys,
      ...energieBeilagen.keys,
      ...ursprungBeilagen.keys,
    }, ids);
    expect(artikel.where((a) => a.world == 'ursprung'), hasLength(10));
  });

  test('the reading time follows from the length', () {
    expect(lesezeitMinuten(''), 1);
    expect(lesezeitMinuten('a' * 2200), 2);
    for (final a in artikel) {
      expect(a.readingTimeMinutes, lesezeitMinuten(a.fullContent),
          reason: a.id);
      expect(a.readingTimeMinutes, inInclusiveRange(2, 6), reason: a.id);
    }
  });

  test('sources are secure links and every reference leads somewhere', () {
    for (final a in artikel) {
      final beilage = beilageFuer(a.id);
      final urls = beilage.quellen.map((q) => q.url).toList();
      expect(urls.toSet(), hasLength(urls.length), reason: a.id);
      for (final url in urls) {
        expect(url, startsWith('https://'), reason: a.id);
      }
      for (final v in beilage.weiter) {
        final cut = v.ziel.indexOf(':');
        final id = v.ziel.substring(cut + 1);
        final found = switch (v.ziel.substring(0, cut)) {
          'artikel' => ids.contains(id) && id != a.id,
          'akte' => akteMitId(id) != null,
          'seite' => artikelSeiten.containsKey(id),
          _ => false,
        };
        expect(found, isTrue, reason: '${a.id}: ${v.ziel}');
      }
    }
  });

  test('plain German: umlauts, no labels, no doses, no promises', () {
    final labels = RegExp(
        r'\b(Verschwörungstheorien?|widerlegt|Mythos|Fakt|belegt|berichtet:)\b');
    final dose = RegExp(r'\b\d+([.,]\d+)?\s?(mg|µg|Tropfen)\b');
    final ascii = RegExp(r'\b(fuer|ueber|koennen|muessen|waehrend|moeglich)\b');
    for (final a in artikel) {
      final text = '${a.title} ${a.description} ${a.fullContent}';
      expect(labels.firstMatch(text)?.group(0), isNull, reason: a.id);
      expect(dose.firstMatch(text)?.group(0), isNull, reason: a.id);
      expect(ascii.firstMatch(text)?.group(0), isNull, reason: a.id);
      expect(text, isNot(contains('–')), reason: a.id);
    }
  });

  test('statements that were wrong do not come back', () {
    final all = artikel.map((a) => a.fullContent).join('\n');
    for (final wrong in [
      '1 Stunde Yoga Nidra = 4 Stunden',
      'Wer heilt hat recht',
      'Gebt mir die Kontrolle über die Währung',
    ]) {
      expect(all, isNot(contains(wrong)));
    }
    final plants = artikel.firstWhere((a) => a.id == 'ene_049').fullContent;
    expect(plants, contains('Betäubungsmittelgesetz'));
    expect(plants, contains('112'));
  });

  test('pictures exist, are small and name their origin', () {
    for (final a in artikel) {
      for (final b in beilageFuer(a.id).bilder) {
        final datei = File('pages_extra/${b.datei}');
        expect(datei.existsSync(), isTrue, reason: '${a.id} ${b.datei}');
        expect(datei.lengthSync(), lessThanOrEqualTo(250 * 1024),
            reason: b.datei);
        expect(b.breite <= 1400 && b.hoehe <= 1400, isTrue, reason: b.datei);
        expect(b.text.trim(), isNotEmpty, reason: b.datei);
        expect(b.herkunft.trim(), isNotEmpty, reason: b.datei);
        expect(b.url, startsWith('https://'), reason: b.datei);
      }
    }
  });
}
