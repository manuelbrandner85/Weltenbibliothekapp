// Pictures, sources and links of the articles, by article id.

import '../akten/akten_modell.dart';
import 'artikel_beilage.dart';

const Map<String, ArtikelBeilage> ursprungBeilagen = {
  'urs_001': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/oetzi.webp',
        breite: 633,
        hoehe: 1000,
        text:
            'Ötzis Kupferbeil, nachgebaut. Das Original liegt in Bozen.',
        herkunft: 'Bullenwächter, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:ReconstructedOetziAxe.jp'
            'g',
      ),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia: Radiokarbonmethode',
          'https://de.wikipedia.org/wiki/Radiokarbonmethode'),
      AktenQuelle(
          'Wikipedia: Dendrochronologie',
          'https://de.wikipedia.org/wiki/Dendrochronologie'),
      AktenQuelle(
          'Wikipedia: Thermolumineszenzdatierung',
          'https://de.wikipedia.org/wiki/Thermolumineszenzdatierung'),
      AktenQuelle(
          'Wikipedia: Ötzi',
          'https://de.wikipedia.org/wiki/%C3%96tzi'),
    ],
    weiter: [
      ArtikelVerweis('Die Zeitleiste der Menschheit', 'seite:zeitleiste'),
      ArtikelVerweis('Woher wir Odin und Thor kennen', 'artikel:urs_006'),
    ],
  ),
  'urs_002': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/uruktafel.webp',
        breite: 1216,
        hoehe: 813,
        text:
            'Tontafel aus der Zeit von Uruk, eine Liste über ausgegebene '
            'Rationen.',
        herkunft: 'Osama Shukir Muhammed Amin FRCP(Glasg), CC BY-SA 4.0, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Clay_tablet,_late_Uruk_p'
            'eriod,_3300-3100_BCE._Proto-cuneiform_signs,_food_issue_list_%22'
            '_rations%22_written_by_combining_a_human_head_and_a_bowl._Purcha'
            'sed_via_Christie%27s_in_1989,_with_contribution_from_the_British'
            '_Museum_Friends.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia: Keilschrift',
          'https://de.wikipedia.org/wiki/Keilschrift'),
      AktenQuelle(
          'Wikipedia: Georg Friedrich Grotefend',
          'https://de.wikipedia.org/wiki/Georg_Friedrich_Grotefend'),
      AktenQuelle(
          'Wikipedia: Henry Creswicke Rawlinson',
          'https://de.wikipedia.org/wiki/Henry_Creswicke_Rawlinson'),
      AktenQuelle(
          'Wikipedia: Behistun-Inschrift',
          'https://de.wikipedia.org/wiki/Behistun-Inschrift'),
      AktenQuelle(
          'Wikipedia: George Smith',
          'https://de.wikipedia.org/wiki/George_Smith_(Assyriologe)'),
    ],
    weiter: [
      ArtikelVerweis('Die Sintfluttafel und andere alte Texte lesen', 'seite:alte_texte'),
      ArtikelVerweis('Warum so viele Völker von einer Flut erzählen', 'artikel:urs_004'),
    ],
  ),
  'urs_003': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/rigveda.webp',
        breite: 960,
        hoehe: 922,
        text:
            'Eine Handschrift des Rigveda aus dem frühen 19. Jahrhundert.',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Rigveda_MS2097.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia: Indogermanische Ursprache',
          'https://de.wikipedia.org/wiki/Indogermanische_Ursprache'),
      AktenQuelle(
          'Wikipedia: Indogermanische Sprachen',
          'https://de.wikipedia.org/wiki/Indogermanische_Sprachen'),
      AktenQuelle(
          'Wikipedia: William Jones',
          'https://de.wikipedia.org/wiki/William_Jones_(Orientalist)'),
      AktenQuelle(
          'Wikipedia: Erste Lautverschiebung',
          'https://de.wikipedia.org/wiki/Erste_Lautverschiebung'),
      AktenQuelle(
          'Wikipedia: Laryngaltheorie',
          'https://de.wikipedia.org/wiki/Laryngaltheorie'),
      AktenQuelle(
          'Wikipedia: Urheimat der Sprache',
          'https://de.wikipedia.org/wiki/Urheimat'),
    ],
    weiter: [
      ArtikelVerweis('Die Geschichte eines Wortes verfolgen', 'seite:wortlinie'),
      ArtikelVerweis('Wenn eine Sprache verstummt und wiederkommt', 'artikel:urs_005'),
    ],
  ),
  'urs_004': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'ursprung/zeit/fluttafel.webp',
        breite: 928,
        hoehe: 1000,
        text:
            'Die elfte Tafel des Gilgamesch-Epos aus Ninive mit der '
            'Erzählung von der Flut.',
        herkunft: 'Photograph by Mike Peel (www.mikepeel.net)., CC BY-SA 4.0, '
            'Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:British_Museum_Flood_Tab'
            'let_1.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia: Sintflut',
          'https://de.wikipedia.org/wiki/Sintflut'),
      AktenQuelle(
          'Wikipedia: Atraḫasis-Epos',
          'https://de.wikipedia.org/wiki/Atra%E1%B8%ABasis-Epos'),
      AktenQuelle(
          'Wikipedia: Deukalion',
          'https://de.wikipedia.org/wiki/Deukalion'),
      AktenQuelle(
          'Wikipedia: Matsya',
          'https://de.wikipedia.org/wiki/Matsya'),
      AktenQuelle(
          'Wikipedia (englisch): Flood myth',
          'https://en.wikipedia.org/wiki/Flood_myth'),
      AktenQuelle(
          'Wikipedia (englisch): Shuruppak',
          'https://en.wikipedia.org/wiki/Shuruppak'),
    ],
    weiter: [
      ArtikelVerweis('Die Flut auf der Tafel und andere alte Texte', 'seite:alte_texte'),
      ArtikelVerweis('Wie die Keilschrift wieder lesbar wurde', 'artikel:urs_002'),
    ],
  ),
  'urs_005': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'ursprung/texte/leningrad.webp',
        breite: 1018,
        hoehe: 1216,
        text:
            'Ein geschmücktes Blatt aus dem Codex Leningradensis von 1008, '
            'der ältesten vollständigen Handschrift der hebräischen Bibel.',
        herkunft: 'Shmuel ben Ya\'akov, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Leningrad_Codex_Folio_47'
            '4a.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia: Bedrohte Sprache',
          'https://de.wikipedia.org/wiki/Bedrohte_Sprache'),
      AktenQuelle(
          'Wikipedia: Hawaiische Sprache',
          'https://de.wikipedia.org/wiki/Hawaiische_Sprache'),
      AktenQuelle(
          'Wikipedia (englisch): Hawaiian language',
          'https://en.wikipedia.org/wiki/Hawaiian_language'),
      AktenQuelle(
          'Wikipedia: Eliezer Ben-Jehuda',
          'https://de.wikipedia.org/wiki/Elieser_Ben-Jehuda'),
      AktenQuelle(
          'Wikipedia: Iwrit',
          'https://de.wikipedia.org/wiki/Iwrit'),
      AktenQuelle(
          'Wikipedia: Europäische Charta der Regional- oder '
          'Minderheitensprachen',
          'https://de.wikipedia.org/wiki/Europ%C3%A4ische_Charta_der_Regional'
          '-_oder_Minderheitensprachen'),
    ],
    weiter: [
      ArtikelVerweis('Die Geschichte eines Wortes verfolgen', 'seite:wortlinie'),
      ArtikelVerweis('Das Sternchen vor dem Wort', 'artikel:urs_003'),
    ],
  ),
  'urs_006': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'ursprung/texte/edda.webp',
        breite: 800,
        hoehe: 525,
        text:
            'Der Codex Regius aus Island, geschrieben um 1270. In ihm stehen '
            'die Lieder der Edda.',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Codex_Regius_of_Eddaic_P'
            'oems.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
          'Wikipedia (englisch): Codex Regius',
          'https://en.wikipedia.org/wiki/Codex_Regius'),
      AktenQuelle(
          'Wikipedia: Lieder-Edda',
          'https://de.wikipedia.org/wiki/Lieder-Edda'),
      AktenQuelle(
          'Wikipedia: Snorra-Edda',
          'https://de.wikipedia.org/wiki/Prosa-Edda'),
      AktenQuelle(
          'Wikipedia: Snorri Sturluson',
          'https://de.wikipedia.org/wiki/Snorri_Sturluson'),
      AktenQuelle(
          'Telegram-Kanal Weltenbibliothek: Erzählreihe zur nordischen '
          'Mythologie',
          'https://t.me/weltenbibliothek/1449'),
    ],
    weiter: [
      ArtikelVerweis('Die ganze Edda im Bücherregal', 'seite:edda'),
      ArtikelVerweis('Die ersten Strophen auf Altnordisch', 'seite:alte_texte'),
    ],
  ),
};
