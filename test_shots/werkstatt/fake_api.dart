// Fake Werkstatt backend for tests and preview pictures: records every call
// and answers without a network.
import 'dart:io';
import 'dart:typed_data';

import 'package:weltenbibliothek/services/godmode_service.dart';
import 'package:weltenbibliothek/widgets/werkstatt/werkstatt_auftrag_ansicht.dart';

class FakeWerkstattApi implements WerkstattApi {
  final List<String> calls = [];
  List<WerkstattFrage> lastAnswers = const [];
  String lastFollowup = '';
  String lastText = '';
  GodModeRequest? next;
  List<WerkstattEreignis> events;

  FakeWerkstattApi({this.events = const [], this.next});

  @override
  Future<WerkstattVerlauf?> verlauf(String id, {int nach = 0}) async {
    final n = next;
    return n == null
        ? null
        : WerkstattVerlauf(n, events.where((e) => e.id > nach).toList());
  }

  @override
  Future<WerkstattErgebnis> nachricht(String id, String text) async {
    calls.add('nachricht');
    lastText = text;
    return const WerkstattErgebnis(
        true, 'Claude liest es beim nächsten Schritt.');
  }

  @override
  Future<WerkstattErgebnis> frage(String id, String text) async {
    calls.add('frage');
    lastText = text;
    return const WerkstattErgebnis(true, 'Claude sieht nach.');
  }

  @override
  Future<WerkstattErgebnis> teilen(String id, List<WerkstattFrage> answers,
      {String note = ''}) async {
    calls.add('teilen');
    lastAnswers = answers;
    return const WerkstattErgebnis(true, 'Claude fängt mit Teil 1 an.');
  }

  @override
  Future<WerkstattErgebnis> regel(String id, bool ja) async {
    calls.add('regel $ja');
    return const WerkstattErgebnis(true, 'Gemerkt.');
  }

  @override
  Future<WerkstattErgebnis> answer(String id, List<WerkstattFrage> answers,
      {String note = ''}) async {
    calls.add('answer');
    lastAnswers = answers;
    return const WerkstattErgebnis(true, 'Freigegeben. Claude baut jetzt.');
  }

  @override
  Future<WerkstattErgebnis> followup(String id, String text,
      {List<String> images = const []}) async {
    calls.add('followup');
    lastFollowup = text;
    return const WerkstattErgebnis(true, 'Wunsch übergeben.');
  }

  @override
  Future<WerkstattErgebnis> goLive(String id) async {
    calls.add('live');
    return const WerkstattErgebnis(true, 'Live.');
  }

  @override
  Future<WerkstattErgebnis> cancel(String id) async {
    calls.add('cancel');
    return const WerkstattErgebnis(true, 'Abgebrochen.');
  }

  @override
  Future<WerkstattErgebnis> revert(String id) async {
    calls.add('revert');
    return const WerkstattErgebnis(true, 'Rückgängig gemacht.');
  }

  @override
  Future<WerkstattErgebnis> retry(String id) async {
    calls.add('retry');
    return const WerkstattErgebnis(true, 'Claude plant erneut.');
  }

  @override
  Future<Uint8List?> loadImage(String path) async {
    final f = File('assets/archive/a0${path.length % 5}.webp');
    return f.existsSync() ? f.readAsBytesSync() : null;
  }

  @override
  Future<String?> uploadImage(Uint8List bytes, String mime) async =>
      'uploads/0f8fad5b-d9cb-469f-a165-70867728950e.jpg';
}

/// The diary of a running build.
List<WerkstattEreignis> werkstattTagebuch() => WerkstattEreignis.listFrom([
      for (final z in const [
        ['claude', 'Ich lese zuerst nach, wie die Merkliste heute sortiert.', ''],
        ['aktiv', 'Sieht nach: Bibliothek', 'lib/screens/bibliothek/merkliste.dart'],
        ['aktiv', 'Sucht: wo die Reihenfolge entsteht', 'sort('],
        ['bild', 'So sieht es heute aus: Merkliste', '412/shots/1/alt_x.png'],
        ['claude', 'Heute gibt es nur eine feste Reihenfolge. Ich baue jetzt das Menü darüber ein.', ''],
        ['nachricht', 'Bitte auch nach Welt sortieren können', 'gelesen'],
        ['claude', 'Mache ich. Die Welt kommt als dritte Möglichkeit dazu.', ''],
        ['aktiv', 'Ändert: Bibliothek', 'lib/screens/bibliothek/merkliste.dart'],
      ].indexed)
        {
          'id': z.$1 + 1,
          'kind': z.$2[0],
          'text': z.$2[1],
          'detail': z.$2[2],
          'created_at': DateTime(2026, 12, 13, 14, 20 + z.$1).toIso8601String(),
          'gelesen_at': z.$2[2] == 'gelesen' ? '2026-12-13T14:26:00' : null,
        },
    ]);

/// Example orders in the states the screen shows.
GodModeRequest werkstattBeispiel(String status,
    {bool gross = false, String? regel, Map<String, dynamic> mehr = const {}}) {
  final fertig = status == 'ready' || status == 'merged';
  return GodModeRequest.fromJson({
    'id': '0f8fad5b-d9cb-469f-a165-70867728950e',
    'category': 'ui',
    'title': 'Merkliste in der Bibliothek sortierbar machen',
    'description':
        'In der Bibliothek soll man die Merkliste nach Datum, Titel und Welt '
            'sortieren können. Die Wahl bleibt beim nächsten Öffnen erhalten.',
    'source': 'manual',
    'status': status,
    'issue_number': 412,
    'issue_url': 'https://github.com/example/app/issues/412',
    'pr_number': status == 'ready' || status == 'merged' ? 418 : null,
    'pr_url': status == 'ready' || status == 'merged'
        ? 'https://github.com/example/app/pull/418'
        : null,
    'kind': 'code',
    'progress': switch (status) {
      'awaiting_answers' => 15,
      'building' => 55,
      _ => 100,
    },
    'step': switch (status) {
      'awaiting_answers' => 'Plan wartet auf deine Freigabe',
      'building' => 'Claude baut: Sortier-Menü und Speicherung',
      'ready' => 'Bereit: Vorschau ansehen und live bringen',
      _ => null,
    },
    'plan': '## Was sich ändert\n'
        '- Über der Merkliste kommt ein Menü „Sortieren“ mit drei Möglichkeiten\n'
        '- Die Wahl wird auf dem Gerät gespeichert\n'
        '## Betroffene Stellen\n'
        '- Bibliothek, Merkliste\n'
        '## Prüfung\n'
        '- Test für die Sortierung und ein Vorschaubild',
    'questions': status == 'awaiting_answers'
        ? [
            {
              'frage': 'Welche Sortierung soll beim ersten Öffnen gelten?',
              'vorschlag': 'Neueste zuerst',
              'optionen': ['Neueste zuerst', 'Von A bis Z', 'Nach Welt'],
            },
            {
              'frage': 'Soll die Welt als farbiger Punkt neben dem Titel stehen?',
              'vorschlag': 'Ja, klein und dezent'
            },
          ]
        : [],
    'answers': status == 'awaiting_answers'
        ? []
        : [
            {
              'frage': 'Welche Sortierung soll beim ersten Öffnen gelten?',
              'antwort': 'Neueste zuerst'
            },
          ],
    'checks': status == 'ready' || status == 'merged'
        ? {
            'records': 'ok',
            'icons': 'ok',
            'analyze': 'ok',
            'tests': 'ok',
            'web': 'ok',
            'shots': 'ok',
            'android': 'übersprungen',
            'worker': 'übersprungen',
          }
        : {},
    'shots': status == 'ready' || status == 'merged'
        ? [
            {'name': 'Merkliste sortiert', 'path': '412/shots/1/merkliste.png'},
            {'name': 'Sortier-Menü', 'path': '412/shots/1/menue.png'},
            {'name': 'Leere Liste', 'path': '412/shots/1/leer_x.png'},
            {
              'name': 'Merkliste sortiert',
              'path': '412/shots/1/alt_x.png',
              'vorher': true,
            },
          ]
        : [],
    'steps': [
      {'text': 'Nachsehen, wie die Liste heute sortiert', 'status': 'fertig'},
      {
        'text': 'Menü „Sortieren“ über der Liste einbauen',
        'status': fertig ? 'fertig' : 'laeuft'
      },
      {
        'text': 'Wahl auf dem Handy merken',
        'status': fertig ? 'fertig' : 'offen'
      },
      {'text': 'Prüfen und Bilder machen', 'status': fertig ? 'fertig' : 'offen'},
    ],
    'wishes': [
      {
        'wunsch': 'Nach Datum, Titel und Welt sortieren',
        'status': fertig ? 'erledigt' : 'offen',
        'bild': 'sortier_menü',
      },
      {
        'wunsch': 'Die Wahl bleibt beim nächsten Öffnen erhalten',
        'status': fertig ? 'teilweise' : 'offen',
        'grund': 'Auf einem neuen Handy beginnt die Liste wieder mit „Neueste zuerst“.',
      },
    ],
    'changes': fertig
        ? [
            {
              'titel': 'Merkliste lässt sich sortieren',
              'vorher': 'Die Liste hatte eine feste Reihenfolge.',
              'jetzt': 'Über der Liste wählst du Datum, Titel oder Welt.',
              'wo': 'Bibliothek, dann Merkliste',
              'bild': 'merkliste_sortiert',
            },
          ]
        : [],
    'parts': gross
        ? [
            {'titel': 'Sortieren einbauen', 'auftrag': 'Menü mit drei Wegen'},
            {'titel': 'Wahl merken', 'auftrag': 'Auf dem Handy speichern'},
          ]
        : [],
    'rule_suggestion': regel,
    ...mehr,
  });
}
