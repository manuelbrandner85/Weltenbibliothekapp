// Saved things on two phones and a small stand-in for the server.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/mitnahme/mitnahme_dienst.dart';
import 'package:weltenbibliothek/services/mitnahme/mitnahme_speicher.dart';
import 'package:weltenbibliothek/services/mitnahme/mitnahme_stand.dart';

class _Server {
  bool? an;
  bool netz = true;
  int folge = 0;
  int anfragen = 0;

  /// key -> [sequence, entry]
  final eintraege = <String, (int, Daten)>{};

  Future<MitnahmeAntwort> sende(String method, Daten? body) async {
    anfragen++;
    if (!netz) return const MitnahmeAntwort(0);
    if (method == 'DELETE') {
      an = false;
      eintraege.clear();
      return const MitnahmeAntwort(200, {'success': true});
    }
    if (body!['turnOn'] == true) an = true;
    if (an != true) {
      return MitnahmeAntwort(200, {'success': true, 'on': an, 'entries': []});
    }
    final seit = body['since'] as int? ?? 0;
    for (final e in jsonDecode(jsonEncode(body['entries'])) as List) {
      final k = '${e['k']}/${e['i']}';
      final alt = eintraege[k];
      if (alt == null || (alt.$2['t'] as int) < (e['t'] as int)) {
        eintraege[k] = (++folge, Map<String, dynamic>.from(e as Map));
      }
    }
    return MitnahmeAntwort(200, {
      'success': true,
      'on': true,
      'profile': 'p1',
      'epoch': 1,
      'cursor': folge,
      'entries': [
        for (final e in eintraege.values)
          if (e.$1 > seit) e.$2,
      ],
    });
  }
}

const _arten = {'tresor', 'karte', 'merken'};

MitnahmeDienst _handy(_Server s, {int uhr = 1800000000000}) => MitnahmeDienst(
      sende: s.sende,
      hatName: () => true,
      uhr: () => uhr,
      speicher: [
        for (final x in mitnahmeSpeicher)
          if (_arten.contains(x.art)) x,
      ],
    );

String _karten(List<String> fragen) => jsonEncode([
      for (final f in fragen) {'id': 'k$f', 'frage': f, 'stufe': 2},
    ]);

Future<SharedPreferences> _neuesHandy(
    [Map<String, Object> werte = const {}]) async {
  SharedPreferences.setMockInitialValues(werte);
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ohne Zustimmung geht nichts an den Server', () async {
    await _neuesHandy({
      'merkliste_v1': ['lehre:a']
    });
    final s = _Server();
    final d = _handy(s);
    await d.gleicheAb();
    expect(d.lage, MitnahmeLage.ungefragt);
    expect(s.eintraege, isEmpty);
    expect(await d.hatEtwas(), isTrue);
  });

  test('ein neues Handy bekommt alles, auch den Lernstand', () async {
    final s = _Server();
    await _neuesHandy({
      'merkliste_v1': ['lehre:a'],
      'wissen_lernkarten_v1': _karten(['Eins', 'Zwei']),
    });
    final alt = _handy(s);
    await alt.einschalten();
    expect(alt.lage, MitnahmeLage.aktuell);
    expect(alt.offen, 0);

    final p = await _neuesHandy();
    final neu = _handy(s);
    await neu.gleicheAb();
    expect(p.getStringList('merkliste_v1'), ['lehre:a']);
    final karten =
        jsonDecode(p.getString('wissen_lernkarten_v1')!) as List<dynamic>;
    expect(karten.map((k) => k['frage']), unorderedEquals(['Eins', 'Zwei']));
    expect(karten.first['stufe'], 2);
    expect(neu.angekommen.value, 1);
  });

  test('Vorhandenes bleibt, gleiche Karten werden nicht doppelt', () async {
    final s = _Server();
    await _neuesHandy({
      'wissen_lernkarten_v1': jsonEncode([
        {'id': 'a1', 'frage': 'Gleich', 'stufe': 1},
      ]),
    });
    await _handy(s).einschalten();

    final p = await _neuesHandy({
      'wissen_lernkarten_v1': jsonEncode([
        {'id': 'b1', 'frage': 'Gleich', 'stufe': 1},
        {'id': 'b2', 'frage': 'Nur hier', 'stufe': 0},
      ]),
    });
    await _handy(s).gleicheAb();
    final fragen = [
      for (final k in jsonDecode(p.getString('wissen_lernkarten_v1')!) as List)
        k['frage'],
    ];
    expect(fragen, unorderedEquals(['Gleich', 'Nur hier']));
  });

  test('Löschen gilt überall und kommt nicht zurück', () async {
    final s = _Server();
    final p = await _neuesHandy({
      'merkliste_v1': ['lehre:a', 'lehre:b']
    });
    await _handy(s).einschalten();
    await p.setStringList('merkliste_v1', ['lehre:b']);
    await _handy(s, uhr: 1800000001000).gleicheAb();

    final q = await _neuesHandy();
    await _handy(s).gleicheAb();
    expect(q.getStringList('merkliste_v1'), ['lehre:b']);
  });

  test('ohne Internet wartet es und geht später von selbst', () async {
    final s = _Server()..netz = false;
    await _neuesHandy({
      'merkliste_v1': ['lehre:a']
    });
    final d = _handy(s);
    await d.einschalten();
    expect(d.lage, MitnahmeLage.wartet);
    expect(d.offen, 1);
    s.netz = true;
    await d.gleicheAb();
    expect(d.lage, MitnahmeLage.aktuell);
    expect(s.eintraege, hasLength(1));
  });

  test('Ausschalten löscht die Kopie, nicht das Handy', () async {
    final s = _Server();
    final p = await _neuesHandy({
      'merkliste_v1': ['lehre:a']
    });
    final d = _handy(s);
    await d.einschalten();
    expect(await d.ausschalten(), isTrue);
    expect(s.eintraege, isEmpty);
    expect(p.getStringList('merkliste_v1'), ['lehre:a']);
    expect(d.lage, MitnahmeLage.aus);
  });

  test('ein beschädigter Speicher zählt nicht als gelöscht', () async {
    final s = _Server();
    final p = await _neuesHandy({
      'wissen_lernkarten_v1': _karten(['Eins'])
    });
    await _handy(s).einschalten();
    await p.setString('wissen_lernkarten_v1', '{kaputt');
    await _handy(s, uhr: 1800000001000).gleicheAb();
    expect(s.eintraege.values.where((e) => e.$2['x'] == true), isEmpty);
    expect(p.getString('wissen_lernkarten_v1'), contains('Eins'));
  });

  test('die neuere Änderung gewinnt', () {
    final stand = MitnahmeStand()..profil = 'p';
    stand.erfasse(
        'karte',
        {
          '1': {'stufe': 1}
        },
        1000);
    expect(
        stand.uebernimm([
          const Sendung('karte', '1', 900, daten: {'stufe': 9})
        ]),
        isEmpty);
    expect(
        stand.uebernimm([
          const Sendung('karte', '1', 2000, daten: {'stufe': 3})
        ]),
        hasLength(1));
    expect(stand.offen, isEmpty);
  });
}
