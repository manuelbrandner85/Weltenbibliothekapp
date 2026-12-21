// Guided tours of the world maps. Each tour names five to eight places of
// one map; the map reads them out one after another. Names must exist on
// the map (checked in test/karten_logik_test.dart).

class KartenTour {
  const KartenTour(this.id, this.welt, this.titel, this.text, this.orte);
  final String id;
  final String welt;
  final String titel;
  final String text;
  final List<String> orte;
}

const kartenTouren = <KartenTour>[
  // Vorhang
  KartenTour('vh_geld', 'vorhang', 'Wo das Geld der Welt verwaltet wird',
      'Zentralbanken und die großen Geldhäuser, von Basel bis London.', [
    'Bank für Internationalen Zahlungsausgleich',
    'Europäische Zentralbank',
    'Bank of England',
    'City of London',
    'Federal Reserve System',
    'Internationaler Währungsfonds',
    'Weltbank',
  ]),
  KartenTour('vh_denken', 'vorhang', 'Denkfabriken',
      'Wo Fachleute Politik beraten und wer sie bezahlt.', [
    'Chatham House',
    'Club of Rome',
    'Council on Foreign Relations',
    'Brookings Institution',
    'Atlantic Council',
    'RAND Corporation',
  ]),
  KartenTour(
      'vh_dienste',
      'vorhang',
      'Geheimdienste',
      'Die Zentralen der großen Nachrichtendienste und was über sie bekannt ist.',
      [
        'BND',
        'GCHQ',
        'MI6',
        'Mossad',
        'CIA-Zentrale',
        'NSA-Zentrale',
      ]),
  KartenTour(
      'vh_buende',
      'vorhang',
      'Logen, Orden und Bünde',
      'Was diese Gemeinschaften sind, was belegt ist und was nur behauptet wird.',
      [
        'Vereinigte Großloge von England',
        'Souveräner Malteserorden',
        'Opus Dei',
        'Jesuiten',
        'Rosenkreuzerorden AMORC',
        'Skull & Bones',
      ]),
  KartenTour('vh_medien', 'vorhang', 'Wer die Nachrichten macht',
      'Agenturen und Medienhäuser, aus denen viele Meldungen stammen.', [
    'Reuters',
    'BBC',
    'Deutsche Presse-Agentur',
    'Axel Springer',
    'Bertelsmann',
    'Associated Press',
  ]),
  // Ursprung
  KartenTour('ur_stein', 'ursprung', 'Rätsel der Steinzeit',
      'Die ältesten großen Bauten der Menschheit.', [
    'Göbekli Tepe',
    'Karahan Tepe',
    'Tempel von Malta',
    'Newgrange',
    'Stonehenge',
    'Osterinsel',
  ]),
  KartenTour('ur_ufo', 'materie', 'UFO-Akten',
      'Bekannte Fälle und die Stellen, die sie untersuchen.', [
    'Wald von Rendlesham',
    'Roswell UFO Crash - New Mexico',
    'Area 51 Gründung - Nevada',
    'Skinwalker-Ranch',
    'AATIP, das UFO-Programm des Pentagons',
    'AARO, heutige UFO-Stelle der USA',
  ]),
  KartenTour('ur_geist', 'ursprung', 'Forschung am Bewusstsein',
      'Labore, die Wahrnehmung und Bewusstsein messen wollen.', [
    'Koestler-Institut in Edinburgh',
    'PEAR-Labor in Princeton',
    'Rhine-Forschungszentrum',
    'Monroe-Institut',
    'Institut für Noetische Wissenschaften',
    'HeartMath-Institut',
  ]),
  KartenTour('ur_voelker', 'ursprung', 'Altes Wissen der Völker',
      'Völker, die ihre Überlieferung bis heute weitergeben.', [
    'San in der Kalahari',
    'Traumpfade der Aborigines',
    'Māori in Aotearoa',
    'Hopi',
    'Lakota in Pine Ridge',
    'Q’ero in den Anden',
  ]),
  KartenTour('ur_anden', 'ursprung', 'Alte Bauten in den Anden',
      'Steinbauten und Linien in Peru und Bolivien.', [
    'Caral',
    'Nazca-Linien',
    'Sacsayhuamán',
    'Machu Picchu',
    'Puma Punku',
  ]),
  // Materie
  KartenTour('ma_kalt', 'materie', 'Der Kalte Krieg',
      'Von der geteilten Stadt bis zum Fall der Mauer.', [
    'Kalter Krieg Beginn - Berlin',
    'Sputnik 1 Start - Weltraumrennen',
    'Kubakrise - Raketenstellungen bei San Cristóbal',
    'Vietnam-Krieg - Saigon',
    'Apollo 11 Mondlandung',
    'Stasi-Zentrale - Berlin-Lichtenberg',
    'Berliner Mauerfall',
  ]),
  KartenTour('ma_atom', 'materie', 'Das Atomzeitalter',
      'Von der ersten Bombe bis zu den großen Reaktorunfällen.', [
    'Los Alamos - Manhattan-Projekt',
    'Hiroshima Atombombe',
    'Three Mile Island - Reaktorunfall 1979',
    'Tschernobyl Reaktor-Katastrophe - Ukraine',
    'Fukushima Nuklearkatastrophe - Japan',
  ]),
  KartenTour('ma_abhoeren', 'materie', 'Überwachung',
      'Wer mithört und wie es bekannt wurde.', [
    'Bletchley Park - Enigma-Entschlüsselung',
    'GCHQ - Cheltenham',
    'NSA Hauptquartier - Fort Meade',
    'Abhörstation Bad Aibling',
    'Edward Snowden NSA-Leaks',
    'Cambridge Analytica Skandal',
  ]),
  KartenTour('ma_geld', 'materie', 'Geld und Macht',
      'Die großen Finanzplätze und die Banken der Banken.', [
    'Wall Street - New York',
    'Federal Reserve - Washington',
    'City of London - Finanzdistrikt',
    'Europäische Zentralbank - Frankfurt',
    'Bank für Internationalen Zahlungsausgleich - Basel',
    'Davos - World Economic Forum',
  ]),
  KartenTour('ma_krieg', 'materie', 'Wie Kriege begannen',
      'Vorwände, Überfälle und was man heute darüber weiß.', [
    'Erster Weltkrieg Beginn',
    'Reichstagsbrand - Berlin 1933',
    'Sender Gleiwitz - Überfall 1939',
    'Pearl Harbor Angriff - Hawaii',
    'Golf von Tonkin - Zwischenfall 1964',
  ]),
  // Energie
  KartenTour('en_michael', 'energie', 'Die Michaelslinie',
      'Orte des Erzengels Michael, die auf einer Linie liegen sollen.', [
    'Skellig Michael',
    'St Michael’s Mount',
    'Mont-Saint-Michel',
    'Sacra di San Michele',
    'Monte Sant’Angelo',
    'Delphi',
  ]),
  KartenTour('en_steine', 'energie', 'Steinkreise und Steinreihen',
      'Die großen Steinsetzungen Europas.', [
    'Steine von Callanish',
    'Newgrange',
    'Avebury',
    'Stonehenge',
    'Carnac',
    'Externsteine',
  ]),
  KartenTour('en_berge', 'energie', 'Heilige Berge',
      'Berge, die Menschen seit Jahrhunderten verehren.', [
    'Untersberg',
    'Berg Athos',
    'Kailash',
    'Fuji',
    'Uluru',
    'Mount Shasta',
  ]),
  KartenTour('en_tempel', 'energie', 'Tempel der Alten',
      'Große Tempel von Ägypten bis Mittelamerika.', [
    'Karnak',
    'Dendera',
    'Angkor Wat',
    'Borobudur',
    'Teotihuacán',
    'Chichén Itzá',
  ]),
  KartenTour('en_pilger', 'energie', 'Pilgerwege',
      'Orte, zu denen Menschen bis heute pilgern.', [
    'Santiago de Compostela',
    'Lourdes',
    'Kathedrale von Chartres',
    'Bodhgaya',
    'Goldener Tempel in Amritsar',
    'Potala in Lhasa',
  ]),
];
