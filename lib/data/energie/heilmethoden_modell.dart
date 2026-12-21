// Building blocks of "Unterdrückte Heilmethoden".

import '../akten/akten_modell.dart';
import '../verborgene_lehren/modell.dart';

/// An original paper: what is written there and where it lies.
class HeilDokument {
  const HeilDokument({
    required this.titel,
    required this.text,
    required this.url,
    this.zitat = '',
    this.deutsch = '',
    this.bild,
    this.fund,
  });

  final String titel;

  /// What it is and why it matters.
  final String text;
  final String url;

  /// Verbatim, in the language of the paper.
  final String zitat;

  /// Translation made for this app. Empty for German papers.
  final String deutsch;
  final AktenBild? bild;

  /// Page of the scan that opens inside the app. Without it the address
  /// opens.
  final Fund? fund;
}

enum HeilAntwort {
  ja('Ja'),
  nein('Nein'),
  unklar('Unklar');

  const HeilAntwort(this.label);
  final String label;
}

/// The same five questions for every case.
class HeilFrage {
  const HeilFrage(this.text, this.warum);
  final String text;

  /// Why the question helps to judge.
  final String warum;
}

const heilFragen = <HeilFrage>[
  HeilFrage(
      'Hat jemand Unabhängiges die Heilung wiederholt?',
      'Eine Entdeckung wird stark, wenn auch andere sie finden, die nichts '
          'davon haben.'),
  HeilFrage(
      'Lagen genügend Krankenakten zur Prüfung offen?',
      'Ohne Diagnose, Befund und Verlauf kann niemand sagen, was geholfen '
          'hat.'),
  HeilFrage(
      'Wurde damit Geld verdient?',
      'Geld macht eine Sache nicht falsch. Es zeigt aber, wer ein Interesse '
          'hat, und zwar auf beiden Seiten.'),
  HeilFrage(
      'Haben Behörden eingegriffen?',
      'Ein Verbot sagt noch nicht, ob etwas wirkt. Es zeigt, wie der Staat '
          'mit dem Fall umging.'),
  HeilFrage(
      'Kamen nach den Quellen Menschen zu Schaden?',
      'Auch wer Gutes wollte, muss sich fragen lassen, was mit den Kranken '
          'geschah.'),
];

/// What the sources answer to one of the [heilFragen].
class HeilBefund {
  const HeilBefund(this.antwort, this.text);
  final HeilAntwort antwort;
  final String text;
}

/// A link into the app: anything the file links know, such as `akte:…`.
class HeilWeg {
  const HeilWeg(this.text, this.ziel);
  final String text;
  final String ziel;
}

class HeilFall {
  const HeilFall({
    required this.id,
    required this.name,
    required this.titel,
    required this.wann,
    required this.kurz,
    this.warnung = '',
    this.bild,
    required this.behauptung,
    required this.heute,
    required this.ablauf,
    required this.dokumente,
    required this.andere,
    required this.offiziell,
    required this.offen,
    required this.geld,
    required this.befunde,
    required this.heisst,
    required this.tun,
    required this.frage,
    this.wege = const [],
    required this.quellen,
  });

  final String id;
  final String name;
  final String titel;
  final String wann;
  final String kurz;

  /// Stands on top in its own box.
  final String warnung;
  final AktenBild? bild;

  /// What the person claimed.
  final String behauptung;

  /// Who still says so.
  final String heute;
  final List<AktenStation> ablauf;
  final List<HeilDokument> dokumente;
  final String andere;
  final String offiziell;
  final List<String> offen;
  final String geld;

  /// One for each of the [heilFragen].
  final List<HeilBefund> befunde;
  final String heisst;
  final String tun;
  final String frage;
  final List<HeilWeg> wege;
  final List<AktenQuelle> quellen;
}
