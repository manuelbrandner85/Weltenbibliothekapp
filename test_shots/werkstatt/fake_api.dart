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
  GodModeRequest? next;

  @override
  Future<GodModeRequest?> reload(String id) async => next;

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

/// Example orders in the states the screen shows.
GodModeRequest werkstattBeispiel(String status) {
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
              'vorschlag': 'Neueste zuerst'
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
          ]
        : [],
  });
}
