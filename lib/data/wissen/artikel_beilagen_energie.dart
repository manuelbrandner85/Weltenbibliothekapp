// Pictures, sources and links of the articles, by article id.

import '../akten/akten_modell.dart';
import 'artikel_beilage.dart';

const Map<String, ArtikelBeilage> energieBeilagen = {
  'ene_001': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_001.webp',
        breite: 1216,
        hoehe: 912,
        text: 'Die Globale Vipassana-Pagode bei Mumbai.',
        herkunft: 'Pradeep717, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:GlobalVipasanaPagoda.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Dhamma.org: Regeln für die Kurse',
        'https://www.dhamma.org/de/about/code',
      ),
      AktenQuelle(
        'Dhamma.org: Was ist Vipassana?',
        'https://www.dhamma.org/de/about/vipassana',
      ),
      AktenQuelle(
        'Auswertung von 47 Studien zu Meditation (JAMA Internal Medicine, 2014)',
        'https://pubmed.ncbi.nlm.nih.gov/24395196/',
      ),
      AktenQuelle(
        'Hirnscans vor und nach einem Achtsamkeitskurs (2011)',
        'https://pubmed.ncbi.nlm.nih.gov/21071182/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schwierige Zeiten auf dem Weg', 'artikel:ene_050'),
      ArtikelVerweis('Meditation mit Timer beginnen', 'seite:meditation'),
    ],
  ),
  'ene_002': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_009.webp',
        breite: 960,
        hoehe: 1105,
        text:
            'Die Chakren entlang der Körpermitte, aus einer indischen '
            'Yoga-Handschrift von 1899. Nach der Überlieferung steigt die '
            'Kundalini durch sie auf.',
        herkunft: 'Urheber unbekannt, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Sapta_Chakra,_1899_(cropped).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Kundalini',
        'https://en.wikipedia.org/wiki/Kundalini',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Kundalini syndrome',
        'https://en.wikipedia.org/wiki/Kundalini_syndrome',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Gopi Krishna',
        'https://en.wikipedia.org/wiki/Gopi_Krishna_(yogi)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Chakren', 'artikel:ene_009'),
      ArtikelVerweis('Dein Chakra-Bereich', 'seite:chakren'),
      ArtikelVerweis('Schwierige Zeiten auf dem Weg', 'artikel:ene_050'),
    ],
  ),
  'ene_003': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_003.webp',
        breite: 1216,
        hoehe: 977,
        text:
            '„Der Nachtmahr“ von Johann Heinrich Füssli, 1781. Das Bild wird '
            'oft mit der Schlafstarre verbunden.',
        herkunft: 'Johann Heinrich Füssli, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Johann_Heinrich_F%C3%BCssli_-_The_Nightmare_55.5.A-d1-2019-04-15.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Blanke u. a.: Außerkörperliche Erfahrung durch Reizung des Gehirns '
        '(Nature, 2002)',
        'https://pubmed.ncbi.nlm.nih.gov/12239558/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Out-of-body experience',
        'https://en.wikipedia.org/wiki/Out-of-body_experience',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Robert Monroe',
        'https://en.wikipedia.org/wiki/Robert_Monroe',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Sleep paralysis',
        'https://en.wikipedia.org/wiki/Sleep_paralysis',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Astral-Tagebuch', 'seite:astraltagebuch'),
      ArtikelVerweis('Monroe und das Gateway-Programm', 'artikel:ene_042'),
      ArtikelVerweis('Nahtoderfahrungen', 'artikel:ene_044'),
    ],
  ),
  'ene_004': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_004.webp',
        breite: 661,
        hoehe: 1000,
        text:
            'Francisco de Goya: „Der Schlaf der Vernunft gebiert Ungeheuer“, '
            '1799.',
        herkunft: 'Francisco de Goya, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Francisco_Jos%C3%A9_de_Goya_y_Lucientes_-_The_sleep_of_reason_produces_monsters_(No._43),_from_Los_Caprichos_-_Google_Art_Project.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Konkoly u. a.: Gespräche mit Träumenden (Current Biology, 2021)',
        'https://pubmed.ncbi.nlm.nih.gov/33607035/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Lucid dream',
        'https://en.wikipedia.org/wiki/Lucid_dream',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Stephen LaBerge',
        'https://en.wikipedia.org/wiki/Stephen_LaBerge',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Traumtagebuch', 'seite:traumtagebuch'),
      ArtikelVerweis('Astralreisen', 'artikel:ene_003'),
    ],
  ),
  'ene_005': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_005.webp',
        breite: 459,
        hoehe: 668,
        text: 'Mikao Usui, der Begründer des Reiki.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Mikaousui.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NCCIH, US-Gesundheitsbehörde: Reiki',
        'https://www.nccih.nih.gov/health/reiki',
      ),
      AktenQuelle(
        'Cochrane-Auswertung zu Reiki bei Angst und Depression (2015)',
        'https://pubmed.ncbi.nlm.nih.gov/25835541/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Mikao Usui',
        'https://en.wikipedia.org/wiki/Mikao_Usui',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Reiki',
        'https://en.wikipedia.org/wiki/Reiki',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Aura', 'artikel:ene_040'),
      ArtikelVerweis('Die Chakren', 'artikel:ene_009'),
    ],
  ),
  'ene_006': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_006.webp',
        breite: 851,
        hoehe: 1216,
        text: 'Der Zen-Meister Kodo Sawaki im Zazen.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Kodo_Sawaki_Zazen.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Soto-Zen Japan: So geht Zazen',
        'https://www.sotozen.com/eng/zazen/howto/index.html',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Zazen',
        'https://en.wikipedia.org/wiki/Zazen',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Dogen',
        'https://en.wikipedia.org/wiki/D%C5%8Dgen',
      ),
    ],
    weiter: [
      ArtikelVerweis('Meditation mit Timer beginnen', 'seite:meditation'),
      ArtikelVerweis('Gehmeditation', 'artikel:ene_013'),
      ArtikelVerweis('Samadhi', 'akte:bewusstsein_samadhi'),
    ],
  ),
  'ene_007': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_007.webp',
        breite: 734,
        hoehe: 1216,
        text:
            'Stehender Buddha aus Gandhara, 1. bis 2. Jahrhundert, '
            'Nationalmuseum Tokio.',
        herkunft: 'World Imaging, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Gandhara_Buddha_(tnm).jpeg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Das Metta-Sutta in englischer Übersetzung',
        'https://www.accesstoinsight.org/tipitaka/kn/snp/snp.1.08.amar.html',
      ),
      AktenQuelle(
        'Fredrickson u. a.: Wirkung der Metta-Meditation (2008)',
        'https://pubmed.ncbi.nlm.nih.gov/18954193/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Maitri',
        'https://en.wikipedia.org/wiki/Maitr%C4%AB',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schattenarbeit', 'artikel:ene_046'),
      ArtikelVerweis('Meditation mit Timer beginnen', 'seite:meditation'),
    ],
  ),
  'ene_008': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_008.webp',
        breite: 1216,
        hoehe: 802,
        text:
            'Maharishi Mahesh Yogi, rechts, am 1. September 1967 im '
            'Concertgebouw in Amsterdam.',
        herkunft: 'Ben Merk, Anefo, Nationaal Archief, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Maharish_Makesh_Yogi_in_Concertgebouw._Yogi_temidden_van_zijn_volgelingen_terwij,_Bestanddeelnr_920-6595.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Transcendental Meditation technique',
        'https://en.wikipedia.org/wiki/Transcendental_Meditation_technique',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Transcendental Meditation',
        'https://en.wikipedia.org/wiki/Transcendental_Meditation',
      ),
      AktenQuelle(
        'Auswertung von 47 Studien zu Meditation (JAMA Internal Medicine, 2014)',
        'https://pubmed.ncbi.nlm.nih.gov/24395196/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Mantras', 'artikel:ene_012'),
      ArtikelVerweis('Mantra-Begleiter öffnen', 'seite:mantras'),
    ],
  ),
  'ene_009': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_009.webp',
        breite: 960,
        hoehe: 1105,
        text:
            'Ein Yogi mit den Chakren, aus einer indischen Yoga-Handschrift '
            'von 1899. Sie zeigt sieben Chakren, aber ganz andere Farben als '
            'heutige Tafeln.',
        herkunft: 'Urheber unbekannt, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Sapta_Chakra,_1899_(cropped).jpg',
      ),
    ],
    quellen: [
      AktenQuelle('Wikipedia: Chakra', 'https://de.wikipedia.org/wiki/Chakra'),
      AktenQuelle(
        'Wikipedia (englisch): Chakra',
        'https://en.wikipedia.org/wiki/Chakra',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Chakra-Bereich', 'seite:chakren'),
      ArtikelVerweis('Kundalini', 'artikel:ene_002'),
      ArtikelVerweis('Die Aura', 'artikel:ene_040'),
    ],
  ),
  'ene_010': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_010.webp',
        breite: 726,
        hoehe: 1216,
        text: 'Eine Kerzenflamme im Dunkeln.',
        herkunft: 'Leoadec, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:A_Candle_in_the_Dark.jpeg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Trataka',
        'https://en.wikipedia.org/wiki/Trataka',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Hatha Yoga Pradipika',
        'https://en.wikipedia.org/wiki/Hatha_Yoga_Pradipika',
      ),
    ],
    weiter: [
      ArtikelVerweis('Meditation mit Timer beginnen', 'seite:meditation'),
      ArtikelVerweis('Pranayama', 'artikel:ene_031'),
    ],
  ),
  'ene_011': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_011.webp',
        breite: 636,
        hoehe: 911,
        text: 'Jon Kabat-Zinn im Jahr 2018.',
        herkunft: 'ExperienceLifeMag, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Jon_Kabat-Zinn_(2018).png',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Hilton u. a.: Achtsamkeit bei chronischen Schmerzen (2017)',
        'https://pubmed.ncbi.nlm.nih.gov/27658913/',
      ),
      AktenQuelle(
        'NCCIH: Meditation und Achtsamkeit, Wirkung und Sicherheit',
        'https://www.nccih.nih.gov/health/meditation-and-mindfulness-effectiveness-and-safety',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Mindfulness-based stress reduction',
        'https://en.wikipedia.org/wiki/Mindfulness-based_stress_reduction',
      ),
    ],
    weiter: [
      ArtikelVerweis('Geführte Reise durch den Körper', 'seite:bodyscan'),
      ArtikelVerweis('Vipassana', 'artikel:ene_001'),
    ],
  ),
  'ene_012': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_012.webp',
        breite: 1216,
        hoehe: 810,
        text: 'Gebetsketten an einem Stand in Varanasi in Indien.',
        herkunft: 'Suyash Dwivedi, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Different_types_of_Japa_mala_(prayer_beads)_selling_in_Varanasi,_India.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Bernardi u. a.: Rosenkranz und Mantra (British Medical Journal, 2001)',
        'https://pubmed.ncbi.nlm.nih.gov/11751348/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Om',
        'https://en.wikipedia.org/wiki/Om',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Gayatri Mantra',
        'https://en.wikipedia.org/wiki/Gayatri_Mantra',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Om mani padme hum',
        'https://en.wikipedia.org/wiki/Om_mani_padme_hum',
      ),
    ],
    weiter: [
      ArtikelVerweis('Mantra-Begleiter öffnen', 'seite:mantras'),
      ArtikelVerweis('Klang, 432 Hertz und Solfeggio', 'artikel:ene_037'),
    ],
  ),
  'ene_013': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_013.webp',
        breite: 1216,
        hoehe: 884,
        text: 'Das Labyrinth im Boden der Kathedrale von Chartres.',
        herkunft: 'Patrick aus Compiègne, CC BY-SA 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Chartres_(Eure-et-Loir)_-_Cath%C3%A9drale_Notre-Dame_-_Le_labyrinthe_(40894318303).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Plum Village: Gehmeditation',
        'https://plumvillage.org/mindfulness/walking-meditation',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Walking meditation',
        'https://en.wikipedia.org/wiki/Walking_meditation',
      ),
      AktenQuelle(
        'Wikipedia: Labyrinth von Chartres',
        'https://de.wikipedia.org/wiki/Labyrinth_von_Chartres',
      ),
    ],
    weiter: [
      ArtikelVerweis('Zazen', 'artikel:ene_006'),
      ArtikelVerweis('Barfuß auf der Erde', 'artikel:ene_035'),
    ],
  ),
  'ene_014': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_014.webp',
        breite: 1216,
        hoehe: 819,
        text:
            'Eisbaden im finnischen Vaasa. Geh nie allein ins kalte Wasser und '
            'übe dort keine Atemtechnik.',
        herkunft: 'Geoff Jones, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Icehole.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Kox u. a.: Einfluss auf das Immunsystem (PNAS, 2014)',
        'https://pubmed.ncbi.nlm.nih.gov/24799686/',
      ),
      AktenQuelle(
        'Auswertung von acht Studien (PLoS One, 2024)',
        'https://pubmed.ncbi.nlm.nih.gov/38478473/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Wim Hof',
        'https://en.wikipedia.org/wiki/Wim_Hof',
      ),
    ],
    weiter: [
      ArtikelVerweis('Pranayama', 'artikel:ene_031'),
      ArtikelVerweis('Holotropes Atmen', 'artikel:ene_038'),
    ],
  ),
  'ene_015': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_015.webp',
        breite: 500,
        hoehe: 324,
        text:
            'Vishnu ruht auf der Schlange Shesha, neben ihm Lakshmi. Indische '
            'Malerei, um 1870.',
        herkunft: 'Urheber unbekannt, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Vishnu_and_Lakshmi_on_Shesha_Naga,_ca_1870.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Kjaer u. a.: Dopamin bei Yoga Nidra (2002)',
        'https://pubmed.ncbi.nlm.nih.gov/11958969/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Yoga nidra',
        'https://en.wikipedia.org/wiki/Yoga_nidra',
      ),
    ],
    weiter: [
      ArtikelVerweis('Geführte Reise durch den Körper', 'seite:bodyscan'),
      ArtikelVerweis('Luzides Träumen', 'artikel:ene_004'),
    ],
  ),
  'ene_016': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_016.webp',
        breite: 859,
        hoehe: 1216,
        text:
            'Holzschnitt von Erhard Schön zum Horoskop des Leonhard Reymann, '
            '1515. In der Mitte die Erde, darum die Planeten, der Tierkreis '
            'und die zwölf Häuser.',
        herkunft: 'Erhard Schön, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Leonhard-reymann-horoscope-erhard-schoen-1515-strauss.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): House (astrology)',
        'https://en.wikipedia.org/wiki/House_(astrology)',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Astrology and science',
        'https://en.wikipedia.org/wiki/Astrology_and_science',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Geburtshoroskop berechnen', 'seite:horoskop'),
      ArtikelVerweis('Der Aszendent', 'artikel:ene_025'),
      ArtikelVerweis('Die Planeten', 'artikel:ene_017'),
    ],
  ),
  'ene_017': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_017.webp',
        breite: 912,
        hoehe: 1216,
        text:
            'Mond, Jupiter und Venus in der Abenddämmerung über Madrid, 20. '
            'Juni 2015.',
        herkunft: 'Jorge Simonet, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Moon_Jupiter_Venus.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Planets in astrology',
        'https://en.wikipedia.org/wiki/Planets_in_astrology',
      ),
      AktenQuelle(
        'NASA: Die Planeten unseres Sonnensystems',
        'https://science.nasa.gov/solar-system/planets/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Geburtshoroskop berechnen', 'seite:horoskop'),
      ArtikelVerweis('Transite', 'artikel:ene_029'),
    ],
  ),
  'ene_018': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_018.webp',
        breite: 1216,
        hoehe: 1216,
        text:
            'Der Vollmond vom 3. August 2020, aufgenommen durch ein '
            'Spiegelteleskop.',
        herkunft: 'Achituv, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:FullMoon2020.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NASA: Die Mondphasen',
        'https://science.nasa.gov/moon/moon-phases/',
      ),
      AktenQuelle(
        'Casiraghi u. a.: Mond und Schlaf (Science Advances, 2021)',
        'https://pubmed.ncbi.nlm.nih.gov/33571126/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Lunar effect',
        'https://en.wikipedia.org/wiki/Lunar_effect',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Mondkalender', 'seite:mondkalender'),
      ArtikelVerweis('Finsternisse', 'artikel:ene_027'),
    ],
  ),
  'ene_019': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_019.webp',
        breite: 1040,
        hoehe: 1040,
        text: 'Der Planet Merkur, aufgenommen von der Raumsonde MESSENGER.',
        herkunft:
            'NASA, Johns Hopkins University, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mercury_in_true_color.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Apparent retrograde motion',
        'https://en.wikipedia.org/wiki/Apparent_retrograde_motion',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Mercury',
        'https://en.wikipedia.org/wiki/Mercury_(planet)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Die Planeten in der Astrologie', 'artikel:ene_017'),
      ArtikelVerweis('Deine aktuellen Transite', 'seite:transite'),
    ],
  ),
  'ene_020': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_020.webp',
        breite: 1216,
        hoehe: 486,
        text:
            'Saturn mit seinen Ringen, aufgenommen von der Raumsonde Cassini '
            'im Juli 2008.',
        herkunft:
            'NASA, JPL-Caltech, SSI, Gordan Ugarkovic, gemeinfrei, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Saturn_global_view_from_Cassini,_rings_open_Better_Colour.png',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NASA: Fakten zum Saturn',
        'https://science.nasa.gov/saturn/facts/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Saturn return',
        'https://en.wikipedia.org/wiki/Saturn_return',
      ),
    ],
    weiter: [
      ArtikelVerweis('Deine aktuellen Transite', 'seite:transite'),
      ArtikelVerweis('Transite', 'artikel:ene_029'),
    ],
  ),
  'ene_021': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_021.webp',
        breite: 1216,
        hoehe: 486,
        text:
            'Sandro Botticelli: „Venus und Mars“, um 1485, National Gallery '
            'London.',
        herkunft: 'Sandro Botticelli, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Venus_and_Mars_National_Gallery.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Astrological compatibility',
        'https://en.wikipedia.org/wiki/Astrological_compatibility',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Astrology and science',
        'https://en.wikipedia.org/wiki/Astrology_and_science',
      ),
    ],
    weiter: [
      ArtikelVerweis('Euer Partnerhoroskop berechnen', 'seite:partnerhoroskop'),
      ArtikelVerweis('Das Geburtshoroskop verstehen', 'artikel:ene_016'),
    ],
  ),
  'ene_022': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_022.webp',
        breite: 1216,
        hoehe: 705,
        text:
            'Die neun Himmelskörper der indischen Astrologie als Figuren. '
            'Relief aus Bihar, 10. Jahrhundert, San Diego Museum of Art.',
        herkunft: 'Daderot, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Navagraha_(anthropomorphic_forms_of_astronomical_bodies),_Bihar,_India,_10th_century_AD,_schist_-_San_Diego_Museum_of_Art_-_DSC06389.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Hindu astrology',
        'https://en.wikipedia.org/wiki/Hindu_astrology',
      ),
      AktenQuelle(
        'Jayant Narlikar: Ein indischer Test der indischen Astrologie (2013)',
        'https://skepticalinquirer.org/2013/03/an-indian-test-of-indian-astrology/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Ayanamsa',
        'https://en.wikipedia.org/wiki/Ayanamsa',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Dasha',
        'https://en.wikipedia.org/wiki/Dasha_(astrology)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Das Geburtshoroskop verstehen', 'artikel:ene_016'),
      ArtikelVerweis('Mondknoten', 'artikel:ene_026'),
    ],
  ),
  'ene_023': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_023.webp',
        breite: 1000,
        hoehe: 993,
        text:
            'Der Kentaur Chiron lehrt den jungen Achill das Spiel auf der '
            'Lyra. Wandbild aus Herculaneum.',
        herkunft: 'Wikimedia-Nutzer muesse, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Achilleus_Lyra.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): 2060 Chiron',
        'https://en.wikipedia.org/wiki/2060_Chiron',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Chiron',
        'https://en.wikipedia.org/wiki/Chiron',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schattenarbeit', 'artikel:ene_046'),
      ArtikelVerweis('Dein Geburtshoroskop berechnen', 'seite:horoskop'),
    ],
  ),
  'ene_024': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_024.webp',
        breite: 912,
        hoehe: 1216,
        text:
            'Das Burney-Relief aus Babylonien, um 1800 v. Chr. Ob es Lilith '
            'zeigt, ist umstritten. Viele sehen darin Ischtar oder Ereschkigal.',
        herkunft: 'Gennadii Saus i Segura, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Relieve_Reina_de_la_Noche_(ca._1800_a.C).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Lilith',
        'https://en.wikipedia.org/wiki/Lilith',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Black Moon Lilith',
        'https://en.wikipedia.org/wiki/Black_Moon_Lilith',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schattenarbeit', 'artikel:ene_046'),
      ArtikelVerweis('Dein Geburtshoroskop berechnen', 'seite:horoskop'),
    ],
  ),
  'ene_025': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_025.webp',
        breite: 1216,
        hoehe: 1170,
        text:
            'Der Tierkreis von der Decke des Tempels in Dendera in Ägypten, '
            'heute im Louvre in Paris.',
        herkunft: 'Shonagon, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Zodiaque_de_Dend%C3%A9ra_-_Mus%C3%A9e_du_Louvre_Antiquit%C3%A9s_Egyptiennes_D_38_;_E_13482.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Ascendant',
        'https://en.wikipedia.org/wiki/Ascendant',
      ),
    ],
    weiter: [
      ArtikelVerweis('Deinen Aszendenten berechnen', 'seite:horoskop'),
      ArtikelVerweis('Das Geburtshoroskop verstehen', 'artikel:ene_016'),
    ],
  ),
  'ene_026': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_026.webp',
        breite: 1216,
        hoehe: 790,
        text: 'Rahu und andere Himmelsgestalten. Malerei aus Chamba in Indien.',
        herkunft:
            'Mahesh von Chamba zugeschrieben, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:The_Planet_Rahu_and_other_Astral_Figures.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Lunar node',
        'https://en.wikipedia.org/wiki/Lunar_node',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Lunar month',
        'https://en.wikipedia.org/wiki/Lunar_month',
      ),
    ],
    weiter: [
      ArtikelVerweis('Finsternisse', 'artikel:ene_027'),
      ArtikelVerweis('Jyotish', 'artikel:ene_022'),
      ArtikelVerweis('Dein Geburtshoroskop berechnen', 'seite:horoskop'),
    ],
  ),
  'ene_027': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_027.webp',
        breite: 1216,
        hoehe: 1197,
        text:
            'Die totale Sonnenfinsternis vom August 1999, aufgenommen in '
            'Frankreich.',
        herkunft: 'Luc Viatour, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Solar_eclipse_1999_4.jpg',
      ),
    ],
    quellen: [
      AktenQuelle('NASA: Finsternisse', 'https://science.nasa.gov/eclipses/'),
      AktenQuelle(
        'Wikipedia (englisch): Sonnenfinsternis am 2. August 2027',
        'https://en.wikipedia.org/wiki/Solar_eclipse_of_August_2,_2027',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Sonnenfinsternis am 12. August 2026',
        'https://en.wikipedia.org/wiki/Solar_eclipse_of_August_12,_2026',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Eclipse season',
        'https://en.wikipedia.org/wiki/Eclipse_season',
      ),
    ],
    weiter: [
      ArtikelVerweis('Mondknoten', 'artikel:ene_026'),
      ArtikelVerweis('Dein Mondkalender', 'seite:mondkalender'),
    ],
  ),
  'ene_028': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_028.webp',
        breite: 812,
        hoehe: 1216,
        text:
            'Die astronomische Uhr am Rathaus in Prag zeigt die Stellung von '
            'Sonne und Mond im Tierkreis.',
        herkunft: 'Steve Collis, CC BY 2.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Astronomical_Clock_(8341899828).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Astrological progression',
        'https://en.wikipedia.org/wiki/Astrological_progression',
      ),
    ],
    weiter: [
      ArtikelVerweis('Transite', 'artikel:ene_029'),
      ArtikelVerweis('Die Rückkehr des Saturn', 'artikel:ene_020'),
      ArtikelVerweis('Dein Geburtshoroskop berechnen', 'seite:horoskop'),
    ],
  ),
  'ene_029': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_029.webp',
        breite: 836,
        hoehe: 1200,
        text:
            'Johannes Kepler. Er berechnete Planetenbahnen und stellte auch '
            'Horoskope.',
        herkunft: 'August Köhler, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:JKepler.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Astrological transit',
        'https://en.wikipedia.org/wiki/Astrological_transit',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Astrological aspect',
        'https://en.wikipedia.org/wiki/Astrological_aspect',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Astrology and science',
        'https://en.wikipedia.org/wiki/Astrology_and_science',
      ),
    ],
    weiter: [
      ArtikelVerweis('Deine aktuellen Transite', 'seite:transite'),
      ArtikelVerweis('Die Rückkehr des Saturn', 'artikel:ene_020'),
      ArtikelVerweis('Rückläufiger Merkur', 'artikel:ene_019'),
    ],
  ),
  'ene_030': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_030.webp',
        breite: 1216,
        hoehe: 1216,
        text: 'Der Asteroid Vesta, aufgenommen von der Raumsonde Dawn.',
        herkunft:
            'NASA, JPL, MPS, DLR, IDA, Björn Jónsson, gemeinfrei, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Vesta_in_natural_color.jpg',
      ),
      AktenBild(
        datei: 'artikel/ene_030_2.webp',
        breite: 500,
        hoehe: 491,
        text: 'Der Zwergplanet Ceres, aufgenommen von der Raumsonde Dawn.',
        herkunft:
            'NASA, JPL-Caltech, UCLA, MPS, DLR, IDA, Justin Cowart, '
            'gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ceres_-_RC3_-_Haulani_Crater_(22381131691)_(cropped).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Asteroids in astrology',
        'https://en.wikipedia.org/wiki/Asteroids_in_astrology',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Ceres',
        'https://en.wikipedia.org/wiki/Ceres_(dwarf_planet)',
      ),
      AktenQuelle(
        'Wikipedia (englisch): 4 Vesta',
        'https://en.wikipedia.org/wiki/4_Vesta',
      ),
    ],
    weiter: [
      ArtikelVerweis('Lilith', 'artikel:ene_024'),
      ArtikelVerweis('Chiron', 'artikel:ene_023'),
    ],
  ),
  'ene_031': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_031.webp',
        breite: 1216,
        hoehe: 808,
        text: 'Wechselatmung bei einer Feier zum Welttag des Yoga in Kalkutta.',
        herkunft: 'Biswarup Ganguly, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Nadishodhana_Pranayama_-_International_Day_of_Yoga_Celebration_-_NCSM_-_Kolkata_2017-06-21_2455.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Pranayama',
        'https://en.wikipedia.org/wiki/Pranayama',
      ),
      AktenQuelle(
        'Cramer u. a.: Verletzungen beim Yoga, eine Auswertung (2013)',
        'https://pubmed.ncbi.nlm.nih.gov/24146758/',
      ),
      AktenQuelle(
        'Bernardi u. a.: Langsames Atmen und Kreislauf (2001)',
        'https://pubmed.ncbi.nlm.nih.gov/11751348/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Mantras', 'artikel:ene_012'),
      ArtikelVerweis('Atem und Kälte', 'artikel:ene_014'),
      ArtikelVerweis('Kriya Yoga', 'artikel:ene_036'),
    ],
  ),
  'ene_032': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'akten/bewusstsein_9.webp',
        breite: 1400,
        hoehe: 560,
        text:
            'Die erhaltenen Bruchstücke der Übungstafel Daoyin tu auf Seide. '
            'Sie lag in einem Grab von Mawangdui und ist über 2.100 Jahre alt.',
        herkunft: 'Wellcome Collection, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Daoyin_tu_-_chart_for_leading_and_guiding_people_in_exercise_Wellcome_L0040263.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NCCIH: Was man über Qigong wissen sollte',
        'https://www.nccih.nih.gov/health/qigong-what-you-need-to-know',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Qigong',
        'https://en.wikipedia.org/wiki/Qigong',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Daoyin',
        'https://en.wikipedia.org/wiki/Daoyin',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Baduanjin qigong',
        'https://en.wikipedia.org/wiki/Baduanjin_qigong',
      ),
    ],
    weiter: [
      ArtikelVerweis('Tai Chi', 'artikel:ene_033'),
      ArtikelVerweis('Leitbahnen und Akupunktur', 'artikel:ene_039'),
      ArtikelVerweis('Die Akte Qigong', 'akte:bewusstsein_qigong'),
    ],
  ),
  'ene_033': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_033.webp',
        breite: 400,
        hoehe: 468,
        text: 'Yang Chengfu in der Haltung „Einfache Peitsche“.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Yang-single_(restoration).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NCCIH: Was man über Tai Chi wissen sollte',
        'https://www.nccih.nih.gov/health/tai-chi-what-you-need-to-know',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Tai chi',
        'https://en.wikipedia.org/wiki/Tai_chi',
      ),
    ],
    weiter: [
      ArtikelVerweis('Qigong', 'artikel:ene_032'),
      ArtikelVerweis('Gehmeditation', 'artikel:ene_013'),
    ],
  ),
  'ene_034': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_034.webp',
        breite: 811,
        hoehe: 1216,
        text:
            'Druck auf den Punkt Hegu zwischen Daumen und Zeigefinger. Das '
            'Klopfen bei EFT benutzt Stellen aus derselben Lehre.',
        herkunft: 'Mk2010, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Acupuncture_point_Hegu_(LI_4).jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Emotional Freedom Techniques',
        'https://en.wikipedia.org/wiki/Emotional_Freedom_Techniques',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Thought Field Therapy',
        'https://en.wikipedia.org/wiki/Thought_Field_Therapy',
      ),
    ],
    weiter: [
      ArtikelVerweis('Leitbahnen und Akupunktur', 'artikel:ene_039'),
      ArtikelVerweis('Schattenarbeit', 'artikel:ene_046'),
    ],
  ),
  'ene_035': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_035.webp',
        breite: 1216,
        hoehe: 912,
        text: 'Eine Blumenwiese bei Obermaiselstein im Allgäu.',
        herkunft: 'Nikater, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Blumenwiese_bei_Obermaiselstein05.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Chevalier u. a.: Übersicht zum Earthing (2012)',
        'https://pubmed.ncbi.nlm.nih.gov/22291721/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Nature therapy',
        'https://en.wikipedia.org/wiki/Nature_therapy',
      ),
    ],
    weiter: [
      ArtikelVerweis('Gehmeditation', 'artikel:ene_013'),
      ArtikelVerweis('Qigong', 'artikel:ene_032'),
    ],
  ),
  'ene_036': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_036.webp',
        breite: 960,
        hoehe: 1174,
        text:
            'Lahiri Mahasaya, der das Kriya Yoga im 19. Jahrhundert weitergab.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Lahiri_Mahasaya.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Yogananda: Autobiography of a Yogi, voller Text bei Project Gutenberg',
        'https://www.gutenberg.org/ebooks/7452',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Kriya Yoga school',
        'https://en.wikipedia.org/wiki/Kriya_Yoga_school',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Autobiography of a Yogi',
        'https://en.wikipedia.org/wiki/Autobiography_of_a_Yogi',
      ),
    ],
    weiter: [
      ArtikelVerweis('Pranayama', 'artikel:ene_031'),
      ArtikelVerweis('Kundalini', 'artikel:ene_002'),
      ArtikelVerweis('Die Chakren', 'artikel:ene_009'),
    ],
  ),
  'ene_037': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_037.webp',
        breite: 500,
        hoehe: 561,
        text:
            'Sand auf einer schwingenden Metallplatte ordnet sich zu einer '
            'Klangfigur nach Chladni.',
        herkunft: 'High Contrast, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Quadratic_Chladni_plate_cropped_version.jpg',
      ),
      AktenBild(
        datei: 'artikel/ene_037_2.webp',
        breite: 1216,
        hoehe: 912,
        text: 'Eine große Klangschale im Tempel Kiyomizu-dera in Kyoto.',
        herkunft: 'MichaelMaggs, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Rin_gong_at_Kiyomizu-dera,_Kyoto.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia: Kammerton',
        'https://de.wikipedia.org/wiki/Kammerton',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Concert pitch',
        'https://en.wikipedia.org/wiki/Concert_pitch',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Ernst Chladni',
        'https://en.wikipedia.org/wiki/Ernst_Chladni',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Masaru Emoto',
        'https://en.wikipedia.org/wiki/Masaru_Emoto',
      ),
    ],
    weiter: [
      ArtikelVerweis('Töne zum Anhören', 'seite:toene'),
      ArtikelVerweis('Mantras', 'artikel:ene_012'),
    ],
  ),
  'ene_038': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_038.webp',
        breite: 960,
        hoehe: 1128,
        text: 'Der Psychiater Stanislav Grof.',
        herkunft: 'Anton Nossik, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Stanislav_Grof_by_Anton_Nossik_crop.JPG',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Breathwork',
        'https://en.wikipedia.org/wiki/Breathwork_(New_Age)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Pranayama', 'artikel:ene_031'),
      ArtikelVerweis('Atem und Kälte', 'artikel:ene_014'),
      ArtikelVerweis('Schwierige Zeiten auf dem Weg', 'artikel:ene_050'),
    ],
  ),
  'ene_039': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_039.webp',
        breite: 811,
        hoehe: 1216,
        text:
            'Akupunkturpunkte an der Seite des Kopfes. Chinesischer '
            'Holzschnitt aus einem Druck von 1591.',
        herkunft: 'Wellcome Collection, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Acupuncture_chart;_side_of_the_head,_Chinese_woodcut_Wellcome_L0037840.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'NCCIH: Akupunktur, Wirkung und Sicherheit',
        'https://www.nccih.nih.gov/health/acupuncture-effectiveness-and-safety',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Acupuncture',
        'https://en.wikipedia.org/wiki/Acupuncture',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Meridian',
        'https://en.wikipedia.org/wiki/Meridian_(Chinese_medicine)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Qigong', 'artikel:ene_032'),
      ArtikelVerweis('EFT', 'artikel:ene_034'),
    ],
  ),
  'ene_040': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_040.webp',
        breite: 1002,
        hoehe: 669,
        text:
            'Kirlian-Fotografie zweier Münzen. Auch ein Stück Metall hat also '
            'diesen Strahlenkranz.',
        herkunft: 'Chemikus69, CC BY-SA 2.0 de, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Kirl66_g.png',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Aura',
        'https://en.wikipedia.org/wiki/Aura_(paranormal)',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Kirlian photography',
        'https://en.wikipedia.org/wiki/Kirlian_photography',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Walter John Kilner',
        'https://en.wikipedia.org/wiki/Walter_John_Kilner',
      ),
    ],
    weiter: [
      ArtikelVerweis('Aura-Bereich öffnen', 'seite:aura'),
      ArtikelVerweis('Die Chakren', 'artikel:ene_009'),
      ArtikelVerweis('Reiki', 'artikel:ene_005'),
    ],
  ),
  'ene_041': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_041.webp',
        breite: 850,
        hoehe: 1216,
        text:
            'Mönche steigen auf der Himmelsleiter empor. Ikone aus dem '
            'Katharinenkloster am Sinai, 12. Jahrhundert.',
        herkunft:
            'Urheber unbekannt, Katharinenkloster, gemeinfrei, Wikimedia '
            'Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:The_Ladder_of_Divine_Ascent_Monastery_of_St_Catherine_Sinai_12th_century.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia: David R. Hawkins',
        'https://de.wikipedia.org/wiki/David_R._Hawkins',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Applied kinesiology',
        'https://en.wikipedia.org/wiki/Applied_kinesiology',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schattenarbeit', 'artikel:ene_046'),
      ArtikelVerweis('Wohlwollen üben', 'artikel:ene_007'),
    ],
  ),
  'ene_042': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_042.webp',
        breite: 800,
        hoehe: 790,
        text:
            'Ein Tonbandgerät von Sony. Mit solcher Technik arbeitete Robert '
            'Monroe an seinen Klängen.',
        herkunft: 'Nixdorf, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Reel-to-reel_recorder_tc-630.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'CIA-Lesesaal: Analysis and Assessment of Gateway Process, 1983',
        'https://www.cia.gov/readingroom/document/cia-rdp96-00788r001700210016-5',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Robert Monroe',
        'https://en.wikipedia.org/wiki/Robert_Monroe',
      ),
      AktenQuelle(
        'Auswertung von 14 Studien zu binauralen Beats (2023)',
        'https://pubmed.ncbi.nlm.nih.gov/37205669/',
      ),
    ],
    weiter: [
      ArtikelVerweis('Zum Gateway-Bereich', 'seite:gateway'),
      ArtikelVerweis('Das CIA-Papier Seite für Seite', 'seite:cia_papier'),
      ArtikelVerweis('Astralreisen', 'artikel:ene_003'),
      ArtikelVerweis('Fernwahrnehmung', 'artikel:ene_043'),
    ],
  ),
  'ene_043': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_043.webp',
        breite: 1216,
        hoehe: 698,
        text:
            'Der Sitz von SRI International in Menlo Park. Hier begann die '
            'Forschung in den 1970er Jahren.',
        herkunft: 'Coolcaesar, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:SRI_International_HQ.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'CIA-Lesesaal: Sammlung Stargate',
        'https://www.cia.gov/readingroom/collection/stargate',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Stargate Project',
        'https://en.wikipedia.org/wiki/Stargate_Project_(U.S._Army_unit)',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Remote viewing',
        'https://en.wikipedia.org/wiki/Remote_viewing',
      ),
    ],
    weiter: [
      ArtikelVerweis('Fernwahrnehmung selbst üben', 'seite:fernwahrnehmung'),
      ArtikelVerweis('Monroe und das Gateway-Programm', 'artikel:ene_042'),
      ArtikelVerweis('MKUltra', 'akte:massenlenkung_mkultra'),
    ],
  ),
  'ene_044': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_044.webp',
        breite: 532,
        hoehe: 1216,
        text: '„Der Aufstieg der Seligen“ von Hieronymus Bosch, um 1500.',
        herkunft: 'Hieronymus Bosch, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Hieronymus_Bosch_013.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'van Lommel u. a.: Studie in niederländischen Kliniken (Lancet, 2001)',
        'https://pubmed.ncbi.nlm.nih.gov/11755611/',
      ),
      AktenQuelle(
        'Parnia u. a.: AWARE-Studie (Resuscitation, 2014)',
        'https://pubmed.ncbi.nlm.nih.gov/25301715/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Near-death experience',
        'https://en.wikipedia.org/wiki/Near-death_experience',
      ),
    ],
    weiter: [
      ArtikelVerweis('Das Übernatürliche', 'seite:uebernatuerliches'),
      ArtikelVerweis('Astralreisen', 'artikel:ene_003'),
    ],
  ),
  'ene_045': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_045.webp',
        breite: 862,
        hoehe: 1216,
        text:
            'Edgar Cayce im Oktober 1910. Das Foto erschien in der New York '
            'Times.',
        herkunft: 'Fotograf unbekannt, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Cayce_1910.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Akashic records',
        'https://en.wikipedia.org/wiki/Akashic_records',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Edgar Cayce',
        'https://en.wikipedia.org/wiki/Edgar_Cayce',
      ),
    ],
    weiter: [
      ArtikelVerweis('Zum Akasha-Bereich', 'seite:akasha'),
      ArtikelVerweis('Fernwahrnehmung', 'artikel:ene_043'),
      ArtikelVerweis('Atlantis im Wortlaut', 'akte:versunkene_welten_atlantis'),
    ],
  ),
  'ene_046': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_046.webp',
        breite: 960,
        hoehe: 1184,
        text: 'Der Psychiater Carl Gustav Jung.',
        herkunft:
            'ETH-Bibliothek Zürich, Bildarchiv, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:ETH-BIB-Jung,_Carl_Gustav_(1875-1961)-Portrait-Portr_14163_(cropped).tif',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia: Schatten (Archetyp)',
        'https://de.wikipedia.org/wiki/Schatten_(Archetyp)',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Shadow',
        'https://en.wikipedia.org/wiki/Shadow_(psychology)',
      ),
    ],
    weiter: [
      ArtikelVerweis('Dein Traumtagebuch', 'seite:traumtagebuch'),
      ArtikelVerweis('Wohlwollen üben', 'artikel:ene_007'),
      ArtikelVerweis('Schwierige Zeiten auf dem Weg', 'artikel:ene_050'),
    ],
  ),
  'ene_047': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_047.webp',
        breite: 960,
        hoehe: 1131,
        text:
            'Keplers Modell des Sonnensystems aus ineinander gesetzten '
            'Körpern, aus seinem Werk „Mysterium Cosmographicum“.',
        herkunft: 'Johannes Kepler, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mysterium_Cosmographicum_solar_system_model.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Overlapping circles grid',
        'https://en.wikipedia.org/wiki/Overlapping_circles_grid',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Golden ratio',
        'https://en.wikipedia.org/wiki/Golden_ratio',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Platonic solid',
        'https://en.wikipedia.org/wiki/Platonic_solid',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Sacred geometry',
        'https://en.wikipedia.org/wiki/Sacred_geometry',
      ),
    ],
    weiter: [
      ArtikelVerweis('Heilige Geometrie zum Anschauen', 'seite:geometrie'),
      ArtikelVerweis('Klang und Chladni-Figuren', 'artikel:ene_037'),
    ],
  ),
  'ene_048': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_048.webp',
        breite: 395,
        hoehe: 607,
        text:
            'Ein Schamane aus dem Altai mit seiner Trommel. Postkarte aus dem '
            'frühen 20. Jahrhundert.',
        herkunft: 'Sergei Borissow, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:SB_-_Altay_shaman_with_drum.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Wikipedia (englisch): Shamanism',
        'https://en.wikipedia.org/wiki/Shamanism',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Michael Harner',
        'https://en.wikipedia.org/wiki/Michael_Harner',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Neoshamanism',
        'https://en.wikipedia.org/wiki/Neoshamanism',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schamanische Reise', 'seite:schamanenreise'),
      ArtikelVerweis('Ayahuasca, Kambo und San Pedro', 'artikel:ene_049'),
    ],
  ),
  'ene_049': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_049.webp',
        breite: 800,
        hoehe: 600,
        text: 'Die Liane Banisteriopsis caapi.',
        herkunft: 'Wowbobwow12, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Caapi.jpg',
      ),
      AktenBild(
        datei: 'artikel/ene_049_2.webp',
        breite: 912,
        hoehe: 1216,
        text: 'Der San-Pedro-Kaktus, Echinopsis pachanoi.',
        herkunft: 'Forest und Kim Starr, CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Starr_070320-5799_Echinopsis_pachanoi.jpg',
      ),
      AktenBild(
        datei: 'artikel/ene_049_3.webp',
        breite: 768,
        hoehe: 512,
        text:
            'Der Frosch Phyllomedusa bicolor, aus dessen Hautgift Kambo '
            'gewonnen wird.',
        herkunft: 'Jean-Marc Hero, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Phyllomedusa_bicolor01a.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Betäubungsmittelgesetz, Anlage I',
        'https://www.gesetze-im-internet.de/btmg_1981/anlage_i.html',
      ),
      AktenQuelle(
        'Betäubungsmittelgesetz, Paragraf 29',
        'https://www.gesetze-im-internet.de/btmg_1981/__29.html',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Ayahuasca',
        'https://en.wikipedia.org/wiki/Ayahuasca',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Kambo',
        'https://en.wikipedia.org/wiki/Kambo_(drug)',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Echinopsis pachanoi',
        'https://en.wikipedia.org/wiki/Echinopsis_pachanoi',
      ),
    ],
    weiter: [
      ArtikelVerweis('Schamanismus', 'artikel:ene_048'),
      ArtikelVerweis('Schwierige Zeiten auf dem Weg', 'artikel:ene_050'),
    ],
  ),
  'ene_050': ArtikelBeilage(
    bilder: [
      AktenBild(
        datei: 'artikel/ene_050.webp',
        breite: 1216,
        hoehe: 635,
        text:
            'Das Gehirn mit der Zirbeldrüse in einem Buch von René Descartes, '
            '17. Jahrhundert. Er hielt sie für den Sitz der Seele.',
        herkunft: 'Wellcome Collection, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Descartes;_The_Nervous_System._Diagram_of_the_brain_Wellcome_L0006584.jpg',
      ),
    ],
    quellen: [
      AktenQuelle(
        'Lindahl u. a.: Schwierige Erfahrungen beim Meditieren (2017)',
        'https://pubmed.ncbi.nlm.nih.gov/28542181/',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Spiritual bypass',
        'https://en.wikipedia.org/wiki/Spiritual_bypass',
      ),
      AktenQuelle(
        'Wikipedia (englisch): Pineal gland',
        'https://en.wikipedia.org/wiki/Pineal_gland',
      ),
    ],
    weiter: [
      ArtikelVerweis('Vipassana', 'artikel:ene_001'),
      ArtikelVerweis('Schattenarbeit', 'artikel:ene_046'),
      ArtikelVerweis('Meditation mit Timer beginnen', 'seite:meditation'),
    ],
  ),
};
