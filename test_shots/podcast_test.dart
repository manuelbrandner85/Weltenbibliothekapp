// Preview pictures of the podcast (user list, player, admin list, editor,
// new episode form) with sample data and no backend.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/admin/podcast_admin_section.dart';
import 'package:weltenbibliothek/screens/shared/podcast/podcast_screen.dart';
import 'package:weltenbibliothek/services/podcast_service.dart';

import 'werkstatt/shot.dart';

const _gold = Color(0xFFEBBE3A);

PodcastEpisode _ep(String id, String topic, int no, String title,
        {String status = 'freigegeben', int sec = 734}) =>
    PodcastEpisode.fromJson({
      'id': id,
      'world': 'vorhang',
      'topic': topic,
      'episode_no': no,
      'title': title,
      'summary': 'Lena und Jonas gehen den bekanntesten Berichten nach: was '
          'Zeugen erzählen, was Fachleute dazu sagen und was offen bleibt.',
      'format': 'gespraech',
      'minutes': 12,
      'speakers': ['Lena', 'Jonas'],
      'status': status,
      'cover_url': 'https://example.org/c.png',
      if (status == 'fertig') 'cover_candidate': 'https://example.org/n.png',
      'audio_url': status == 'skript' ? null : 'https://example.org/a.mp3',
      'duration_sec': sec,
      'sources': [
        {'art': 'link', 'wert': 'https://de.wikipedia.org/wiki/Poveglia', 'titel': ''},
        {'art': 'text', 'wert': 'Spukorte', 'titel': 'App-Text: Spukorte'},
      ],
      'script': [
        {'sprecher': 'Lena', 'text': 'Willkommen beim Podcast der Weltenbibliothek, Welt Vorhang. Ich bin Lena.'},
        {'sprecher': 'Jonas', 'text': 'Und ich bin Jonas. Heute geht es um eine kleine Insel in der Lagune von Venedig.'},
        {'sprecher': 'Lena', 'text': 'Poveglia. Viele nennen sie die unheimlichste Insel der Welt. Was weiß man wirklich?'},
        {'sprecher': 'Jonas', 'text': 'Sicher ist: Dort gab es lange eine Quarantänestation für Kranke.'},
      ],
    });

final _list = [
  _ep('1', 'Spukorte', 1, 'Poveglia – die Insel, die keiner betritt'),
  _ep('2', 'Spukorte', 2, 'Der Tower von London', sec: 905),
  _ep('3', 'Rätsel der Welt', 1, 'Das Wow!-Signal', sec: 612),
];

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('podcast list', (tester) async {
    await werkstattShot(
        tester,
        'podcast_liste',
        Scaffold(
            backgroundColor: const Color(0xFF0D0B0A),
            body: SafeArea(
                child: PodcastListe(world: 'vorhang', primary: _gold, demo: _list))),
        folder: 'podcast');
  });

  testWidgets('podcast player', (tester) async {
    await werkstattShot(tester, 'podcast_player',
        PodcastPlayerScreen(episode: _list.first, primary: _gold, demo: true),
        height: 3200, folder: 'podcast');
  });

  testWidgets('admin list', (tester) async {
    await werkstattShot(
        tester,
        'podcast_admin',
        Scaffold(
            backgroundColor: const Color(0xFF0A0907),
            body: SafeArea(
                child: PodcastAdminSection(accent: _gold, demo: [
              _list[0],
              _ep('4', 'Spukorte', 3, 'Schottlands Spukschlösser', status: 'fertig'),
              _ep('5', 'Spukorte', 4, 'Burg Houska', status: 'skript'),
              _list[2],
            ]))),
        folder: 'podcast');
  });

  testWidgets('admin editor', (tester) async {
    await werkstattShot(
        tester,
        'podcast_editor',
        podcastEditorPreview(
            _ep('4', 'Spukorte', 3, 'Schottlands Spukschlösser', status: 'fertig')),
        height: 3000,
        folder: 'podcast');
  });

  testWidgets('admin upload from Wondercraft', (tester) async {
    await werkstattShot(tester, 'podcast_neu', podcastUploadPreview('vorhang', _list),
        height: 4200, folder: 'podcast');
  });

  testWidgets('admin voice choice', (tester) async {
    await werkstattShot(tester, 'podcast_stimmen', podcastVoiceChoicePreview('vorhang'),
        height: 1800, folder: 'podcast');
  });

  testWidgets('admin new episode with own voice', (tester) async {
    await werkstattShot(
        tester,
        'podcast_eigene_stimme',
        podcastNewEpisodePreview('vorhang', speakers: const ['Manuel', 'Trendonix']),
        height: 3400,
        folder: 'podcast');
  });
}
