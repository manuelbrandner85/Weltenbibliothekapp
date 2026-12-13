import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche_live.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche_netz.dart'
    show suchMuster;
import 'package:weltenbibliothek/services/live_transcript.dart';

void main() {
  final now = DateTime(2026, 12, 13, 18, 0);

  test('a planned talk names world, room, time and countdown', () {
    final hit = liveTerminTreffer(
      {
        'id': 'abc',
        'world': 'energie',
        'topic': 'Stille am Abend',
        'starts_at': now.add(const Duration(minutes: 45)).toIso8601String(),
        'name': 'Anna',
      },
      now,
      chat: (welt) => Text(welt),
    );
    expect(hit.id, 'termin:abc');
    expect(hit.titel, 'Stille am Abend');
    expect(hit.welt, 'energie');
    expect(hit.untertitel, contains('Stiller Raum'));
    expect(hit.untertitel, contains('heute, 18:45 Uhr'));
    expect(hit.untertitel, contains('Beginnt in 45 Min.'));
    expect(hit.rang('anna', ['anna']), isNotNull);
  });

  test('shared subtitles show the part with the searched word', () {
    final t = SharedTranscript.fromRow({
      'id': 'x1',
      'world': 'materie',
      'title': 'Lesesaal',
      'body':
          'Anna: ${'Vorrede ' * 10}\nBen: Wir reden über Quellenkritik heute',
      'name': 'Anna',
      'created_by': 'u1',
      'created_at': '2026-12-13T17:00:00Z',
    }, 'u1');
    expect(t.mine, isTrue);
    final hit = liveUntertitelTreffer(t, 'Quellenkritik');
    expect(hit.id, 'untertitel:x1');
    expect(hit.untertitel, contains('Quellenkritik'));
    expect(hit.untertitel, startsWith('Materie · Untertitel'));
    expect(hit.rang('quellenkritik', ['quellenkritik']), isNotNull);
  });

  test('nothing to ask for gives no hits and no request', () async {
    expect(suchMuster('!'), '');
    expect(await liveSuche('', '!', chat: (w) => Text(w)), isEmpty);
  });
}
