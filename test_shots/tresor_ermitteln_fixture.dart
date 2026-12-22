// The Chile file and a few others for preview pictures of the detective
// tools, copied from the migrations v231, v244 and v245.
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';

import 'tresor_fixture.dart';
import 'tresor_interaktiv_fixture.dart';

export 'tresor_ermitteln_rows.dart';

const ermNixon = TresorPerson(
    id: 'nixon',
    name: 'Richard Nixon',
    rolle: 'Präsident der USA 1969 bis 1974',
    kurz: 'Trat nach der Watergate-Affäre zurück. Seine eigenen Tonbänder '
        'belasteten ihn.',
    rolleHier: 'Auftraggeber');
const ermKissinger = TresorPerson(
    id: 'kissinger',
    name: 'Henry Kissinger',
    rolle: 'Sicherheitsberater und Außenminister der USA',
    kurz: 'Prägte von 1969 bis 1977 die Außenpolitik. Er starb 2023.',
    rolleHier: 'Sicherheitsberater');
const ermHelms = TresorPerson(
    id: 'helms',
    name: 'Richard Helms',
    rolle: 'Direktor der CIA 1966 bis 1973',
    kurz: 'Ließ 1973 einen Großteil der MKUltra-Akten vernichten.',
    rolleHier: 'Notierte den Auftrag');
const ermAllende = TresorPerson(
    id: 'allende',
    name: 'Salvador Allende',
    rolle: 'Präsident Chiles 1970 bis 1973',
    kurz: 'Starb beim Putsch vom 11. September 1973.',
    rolleHier: 'Gestürzt');

// The file from 20261221_v244_tresor_energie_vorhang_ursprung.sql.
final ermChile = TresorAkte(
  id: 'chile',
  welt: 'vorhang',
  rubrik: 'Kriege und Vorwände',
  art: 'dokument',
  titel: 'Chile 1973: die Wirtschaft soll schreien',
  url: 'https://nsarchive.gwu.edu/briefing-book/chile/2023-09-08/'
      'chiles-coup-50-countdown-toward-coup',
  kurz: 'Die USA wollten verhindern, dass der gewählte Präsident Allende '
      'regiert. Handschriftliche Notizen des CIA-Chefs belegen den Auftrag.',
  einordnung: 'Seit den 1990er Jahren sind über 20.000 Dokumente '
      'freigegeben, 2023 kamen weitere dazu.',
  gegen: 'Dass die CIA den Putsch am Tag selbst steuerte, ist nicht belegt. '
      'Die Täter waren Chilenen, und das Land war wirtschaftlich und '
      'politisch tief gespalten. Kissinger bestritt eine Beteiligung.',
  herkunft: 'National Security Archive',
  von: DateTime(1973, 9, 11),
  zeit: '1970 bis 1973',
  beleg: 'belegt',
  personen: const [ermNixon, ermKissinger, ermHelms, ermAllende],
  sortierung: 7420,
);

final _libor = TresorAkte(
    id: 'libor',
    welt: 'materie',
    rubrik: 'Banken und Geld',
    art: 'dokument',
    titel: 'LIBOR: der gefälschte Zins',
    url: 'https://www.justice.gov/');
final _cumex = TresorAkte(
    id: 'cumex-files',
    welt: 'materie',
    rubrik: 'Machenschaften',
    art: 'analyse',
    titel: 'Die CumEx-Files',
    url: 'https://cumex-files.com/');
final _guillaume = TresorAkte(
    id: 'guillaume',
    welt: 'materie',
    rubrik: 'Deutschland',
    art: 'dokument',
    titel: 'Der Spion im Kanzleramt',
    url: 'https://dserver.bundestag.de/btd/07/032/0703246.pdf');
final _crypto = TresorAkte(
    id: 'cryptoag',
    welt: 'materie',
    rubrik: 'Geheimdienste',
    art: 'dokument',
    titel: 'Crypto AG: die Geräte, die mitlasen',
    url: 'https://www.parlament.ch/');

final ermittelnAkten = [ermChile, _libor, _cumex, _guillaume, _crypto];
final ermittelnAlle = [...ermittelnAkten, ...tresorBeispiel, ...tresorInteraktivAkten];

