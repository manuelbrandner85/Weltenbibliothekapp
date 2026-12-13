// What members of Materie can talk about in the chat: the subject of the
// day, original documents of the files, and films to watch together.

import 'akten/akten_katalog.dart';
import 'akten/akten_modell.dart';
import 'besondere_orte.dart';
import 'erklaert/enthuellungen.dart';
import 'erklaert/erklaert_katalog.dart';
import 'erklaert/erklaert_modell.dart';
import 'materie_knowledge_complete.dart';

class Gespraechsthema {
  const Gespraechsthema(this.titel, this.kurz, {this.weg, this.geo = ''});
  final String titel;
  final String kurz;

  /// Page of the app, or else [geo] with latitude and longitude.
  final Verweis? weg;
  final String geo;
}

/// Articles, files, explained subjects and places, one list each.
final List<List<Gespraechsthema>> gespraechsthemen = [
  [
    for (final a in materieKnowledgeComplete)
      Gespraechsthema(
          a.title, a.description,
          weg: Verweis(a.title, 'artikel', a.id)),
  ],
  [
    for (final b in aktenMaterie)
      for (final t in b.themen)
        Gespraechsthema(t.titel, t.kurz,
            weg: Verweis(t.titel, 'akte', '${b.id}/${t.id}')),
  ],
  [
    for (final b in alleErklaertBereiche)
      for (final t in b.themen)
        Gespraechsthema(t.titel, t.kurz,
            weg: Verweis(t.titel, 'erklaert', '${b.id}/${t.id}')),
  ],
  [
    for (final o in besondereOrte)
      Gespraechsthema('${o.name}, ${o.land}', ersterSatz(o.text),
          geo: '${o.lat},${o.lng}'),
  ],
];

String ersterSatz(String text) {
  final m = RegExp(r'^.{20,}?[.!?](?=\s|$)', dotAll: true).firstMatch(text);
  return m?.group(0) ?? text;
}

/// The same subject for everybody on one day. The lists take turns.
Gespraechsthema themaDesTages(DateTime tag) {
  final n = DateTime.utc(tag.year, tag.month, tag.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  final liste = gespraechsthemen[n % gespraechsthemen.length];
  // Steps, so neighbours in a list are weeks apart and all take their turn.
  final schritt = [7, 5, 3, 1].firstWhere((s) => s.gcd(liste.length) == 1);
  return liste[n ~/ gespraechsthemen.length * schritt % liste.length];
}

class Originaldokument {
  const Originaldokument(this.name, this.url, this.thema, this.weg);
  final String name;
  final String url;

  /// Title of the file it belongs to.
  final String thema;
  final Verweis weg;
}

/// Papers kept by archives, parliaments and courts, not pages about them.
bool istOriginal(String url) {
  final u = Uri.tryParse(url);
  if (u == null) return false;
  const archive = [
    'archives.gov',
    'cia.gov',
    'nsarchive.gwu.edu',
    'nsarchive2.gwu.edu',
    'govinfo.gov',
    'vault.fbi.gov',
    'dserver.bundestag.de',
    'senate.gov',
    'curia.europa.eu',
    'assets.gov.ie',
  ];
  return archive.any((a) => u.host == a || u.host.endsWith('.$a'));
}

final List<Originaldokument> originaldokumente = _originale();

List<Originaldokument> _originale() {
  final da = <String>{};
  return [
    for (final e in enthuellungen)
      if (!e.dokument.url.contains('wikipedia.org') && da.add(e.dokument.url))
        Originaldokument(e.dokument.name, e.dokument.url, e.titel,
            Verweis(e.titel, 'erklaert', 'zeitleiste/${e.id}')),
    for (final b in alleAktenBereiche)
      for (final t in b.themen)
        for (final q in _quellen(t.quellen, t.abschnitte))
          if (istOriginal(q.url) && da.add(q.url))
            Originaldokument(q.name, q.url, t.titel,
                Verweis(t.titel, 'akte', '${b.id}/${t.id}')),
    for (final b in alleErklaertBereiche)
      for (final t in b.themen)
        for (final q in _quellen(const [], t.abschnitte))
          if (istOriginal(q.url) && da.add(q.url))
            Originaldokument(q.name, q.url, t.titel,
                Verweis(t.titel, 'erklaert', '${b.id}/${t.id}')),
  ];
}

Iterable<AktenQuelle> _quellen(
        List<AktenQuelle> eigene, List<AktenAbschnitt> abschnitte) =>
    [...eigene, for (final a in abschnitte) ...a.quellen];

/// A film on the own channel of a broadcaster. Title and channel were
/// compared with YouTube's public embed data in December 2026.
class FreieDoku {
  const FreieDoku(this.thema, this.videoId, this.titel, this.sender);
  final String thema;
  final String videoId;
  final String titel;
  final String sender;
}

const freieDokus = <FreieDoku>[
  FreieDoku('Geld und Macht', 'Hnx5KYva8nQ',
      'BlackRock: Wie der Investorengigant die Finanzwelt lenkt', 'DW Deutsch'),
  FreieDoku('Geld und Macht', 'qDWRPFwPsWw',
      'Whistleblower Rudolf Elmer: der Kampf gegen Steueroasen', 'DW Deutsch'),
  FreieDoku('Pharma', 'rWvV65JI0Fo', 'Medikamente: Ein globaler Markt', 'ARTE'),
  FreieDoku('Pharma', 'Hru0npm2inQ',
      'Wenn Krebstherapien unbezahlbar werden', 'SRF Dok'),
  FreieDoku('Pharma', 'QLy81cMxjkc',
      'Hightech oder Hausapotheke: Droht ein Medikamenten-Notstand?', 'SWR'),
  FreieDoku('Zeit und Weltall', 'Rw3A2ZancpQ', 'Können wir Zeit fühlen?',
      'ARTE'),
  FreieDoku('Zeit und Weltall', 'MG9IVDRBCx0', 'Was war vor dem Urknall?',
      'ARTE'),
  FreieDoku('Zeit und Weltall', 'Wbfp4_HQQPM',
      'Die Reise zum Rand der Welt', 'Terra X, ZDF'),
  FreieDoku('Erster Weltkrieg', 'QbzNPFJ-PMQ',
      'Die Jahre 1910 bis 1919: Sommerzeit und Weltkrieg', 'Terra X, ZDF'),
  FreieDoku('Erster Weltkrieg', 'jzT2vtnppZM', 'Die Schlacht von Verdun 1916',
      'MrWissen2go, Terra X'),
  FreieDoku('Erster Weltkrieg', '2p6n9i0sNOo',
      'Deutsche und Franzosen: vom Erbfeind zum Verbündeten', 'Terra X, ZDF'),
  FreieDoku('Blackout', '900V7NEzHno', 'Droht uns wirklich ein Blackout?',
      'Quarks, WDR'),
  FreieDoku('Blackout', 'zhea0oirCl0',
      'Wenn in Deutschland der Strom ausfällt', 'ZDFheute'),
  FreieDoku('Blackout', 'o5cMVXqVjK0', 'Bricht unser Stromnetz zusammen?',
      'Terra X, ZDF'),
  FreieDoku('Bilder und Wahrheit', 'HZ8a77MpAFk',
      'Achtung KI-Fake: Was können wir noch glauben?', 'Terra X, ZDF'),
  FreieDoku('Bilder und Wahrheit', 'aUWBKT4lWck', 'Die Wahrheit über Ufos',
      'Terra X, ZDF'),
];

const materieFragen = [
  'Welche Nachricht hat dich zuletzt zweifeln lassen?',
  'Wem glaubst du mehr als früher, und wem weniger?',
  'Bei welchem Thema hast du deine Meinung geändert?',
  'Welches geheime Papier würdest du gern lesen?',
  'Welche Frage stellt in den Nachrichten niemand?',
  'Was sollte in der Schule über Geld gelehrt werden?',
  'Welche Erfindung hätte die Welt anders gemacht?',
  'Was hast du zuletzt selbst nachgeprüft?',
  'Welcher Skandal wurde zu schnell vergessen?',
  'Welche Doku hat dir die Augen geöffnet?',
  'Wo hört für dich gute Sicherheit auf und fängt Überwachung an?',
  'Welche Behauptung stimmt, obwohl kaum jemand sie glaubt?',
  'Welche Behauptung stimmt nicht, obwohl sie fast jeder kennt?',
  'Wer verdient an deiner Aufmerksamkeit?',
  'Was würdest du den Chef eines großen Konzerns fragen?',
  'Welcher Ort auf der Karte lässt dir keine Ruhe?',
  'Was darf ein Staat geheim halten, und wie lange?',
  'Welches Buch hat deinen Blick auf die Welt verändert?',
  'Wie erklärst du einem Freund, der anders denkt, deine Sicht?',
  'Wovon hättest du gern das Original gesehen?',
  'Was müsste passieren, damit du wieder mehr vertraust?',
];

String materieFrage(DateTime tag) => materieFragen[
    DateTime.utc(tag.year, tag.month, tag.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay %
        materieFragen.length];
