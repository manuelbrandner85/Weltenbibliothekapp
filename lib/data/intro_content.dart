// Texts of the welcome tour (first start) and the world intros (first visit
// of each world), kept in one place so nothing is said twice: the tour gives
// the overview, each world intro only what is particular to that world.

import 'package:flutter/material.dart';

import '../theme/wb_cinematic_tokens.dart';

String introPhoto(String name) => 'assets/images/tools/$name.webp';
String worldPhoto(WBWorld w) => 'assets/images/world_${w.name}.webp';

class TourPage {
  const TourPage(
      {required this.photo, required this.title, required this.body});
  final String photo;
  final String title;
  final String body;
}

const worldNames = {
  WBWorld.materie: 'Materie',
  WBWorld.energie: 'Energie',
  WBWorld.vorhang: 'Vorhang',
  WBWorld.ursprung: 'Ursprung',
};

/// Pages of the welcome tour. The four worlds follow right after it, as the
/// question "Welche Frage brennt dir gerade am meisten?" (mentor_tour_screen.dart).
final tourPages = [
  TourPage(
    photo: introPhoto('intro_halle'),
    title: 'Willkommen in der Weltenbibliothek',
    body:
        'Eine Bibliothek mit vier Welten. Hier liest du, prüfst Behauptungen, '
        'übst und sprichst mit anderen – alles an einem Ort.',
  ),
  TourPage(
    photo: introPhoto('materie_chat'),
    title: 'Gemeinsam statt allein',
    body: 'Jede Welt hat einen Chatraum und einen Livestream. Dein Profil mit '
        'deiner Statue zeigt den anderen, wer du bist.',
  ),
  TourPage(
    photo: introPhoto('intro_daten'),
    title: 'Behalte, was dich bewegt',
    body: 'Unter „Gespeichert“ sammelst du Artikel, Fälle und Lektionen. Nach '
        'jedem Update zeigt dir die App, was neu ist.',
  ),
];

class WorldHighlight {
  const WorldHighlight(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;
}

class WorldIntroContent {
  const WorldIntroContent({
    required this.title,
    required this.lead,
    required this.highlights,
    required this.mentor,
    required this.secondTab,
  });

  final String title;
  final String lead;
  final List<WorldHighlight> highlights;

  /// Name and kind of the world's mentor.
  final String mentor;

  /// The second tab of the bottom bar, the one that differs per world.
  final (String, String) secondTab;
}

const worldIntros = {
  WBWorld.materie: WorldIntroContent(
    title: 'Materie',
    lead: 'Hier geht es um das, was sich belegen lässt.',
    highlights: [
      WorldHighlight(Icons.gavel, 'Stimmt das?',
          'Eine Behauptung eingeben und sehen, was Faktenprüfer dazu sagen.'),
      WorldHighlight(Icons.timeline_rounded, 'Recherche und Spurensuche',
          'Zu einem Thema oder Namen alles aus offenen Quellen, jeder Punkt mit Beleg.'),
      WorldHighlight(Icons.hub, 'Verflechtungen',
          'Wer gehört zu wem: Firmen, Lobby und Leaks.'),
    ],
    mentor: 'Der Forscher antwortet sachlich und mit Quellen.',
    secondTab: ('Recherche', 'Ein Thema von allen Seiten'),
  ),
  WBWorld.energie: WorldIntroContent(
    title: 'Energie',
    lead: 'Hier geht es um dich, deine Ruhe und deinen Weg.',
    highlights: [
      WorldHighlight(Icons.star_rounded, 'Spirit',
          'Deine persönlichen Berechnungen: Numerologie, Astrologie und mehr.'),
      WorldHighlight(Icons.self_improvement, 'Meditation und Chakren',
          'Geführte Übungen zum Zuhören und Mitmachen.'),
      WorldHighlight(Icons.groups, 'Zusammen meditieren',
          'Mit anderen gleichzeitig still werden.'),
    ],
    mentor: 'Der Heiler hört zu und antwortet einfühlsam.',
    secondTab: ('Spirit', 'Deine Berechnungen'),
  ),
  WBWorld.vorhang: WorldIntroContent(
    title: 'Vorhang',
    lead: 'Hier lernst du, wie Macht wirkt – um dich zu schützen, nicht um zu '
        'manipulieren.',
    highlights: [
      WorldHighlight(Icons.manage_search_rounded, 'Manipulations-Detektor',
          'Einen Text einfügen und sehen, welche Druckmittel darin stecken.'),
      WorldHighlight(Icons.visibility, 'Körpersprache und Symbole',
          'Zeichen lesen, die sonst unbemerkt bleiben.'),
      WorldHighlight(Icons.menu_book, 'Lehren der Macht',
          'Von Machiavelli bis Le Bon, Lektion für Lektion.'),
    ],
    mentor: 'Der Stratege analysiert kühl und ehrlich.',
    secondTab: ('Recherche', 'Hintergründe zu einem Thema'),
  ),
  WBWorld.ursprung: WorldIntroContent(
    title: 'Ursprung',
    lead: 'Hier geht es um Natur, Bewusstsein und alte Übungen.',
    highlights: [
      WorldHighlight(Icons.spa, 'Übungen und Gateway-Kammer',
          'Atem, Frequenzen und Übungen aus freigegebenen Akten.'),
      WorldHighlight(Icons.forest, 'Naturorte und lebendiger Planet',
          'Besondere Orte und die Artenvielfalt der Erde.'),
      WorldHighlight(Icons.nights_stay, 'Sternenhimmel heute',
          'Was heute Nacht über dir zu sehen ist.'),
    ],
    mentor: 'Der Alchemist verbindet altes Wissen mit Wissenschaft.',
    secondTab: ('Kaninchenbau', 'Einem Rätsel auf den Grund gehen'),
  ),
};

/// The bottom bar, the same in every world except for the second tab.
List<(IconData, String, String)> worldTabs(WorldIntroContent c) => [
      (Icons.home, 'Home', 'Der Start der Welt'),
      (Icons.search, c.secondTab.$1, c.secondTab.$2),
      (Icons.people, 'Community', 'Chatraum und Livestream'),
      (Icons.map, 'Karte', 'Orte auf der Weltkarte'),
      (Icons.menu_book, 'Wissen', 'Bücher und Lektionen'),
      (Icons.play_circle_outline, 'Videos', 'Passende Videos'),
    ];
