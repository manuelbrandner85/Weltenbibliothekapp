// Vorhang-Welt: Machtzentren, Think-Tanks, Geheim-Gesellschaften und
// einflussreiche Institutionen mit globaler Reichweite.
//
// 50+ Einträge mit Foto-URL (Wikimedia Commons thumbnails — stabil,
// kein Hotlink-Block, CDN-cached).
//
// Stil: Quellen verifiziert, kein Verschwörungs-Geschwätz — Fakten +
// dokumentierte Kontroversen. Wo "geheim", wird das als solches benannt.

import 'package:flutter/material.dart';

class PowerCenter {
  final String name;
  final String description;
  final String badge;
  final String founded;
  final String influence;
  final List<String> members;
  final List<String> connections;
  final double lat;
  final double lng;
  final String? imageUrl;
  final String
      category; // 'thinktank' | 'finance' | 'religion' | 'intel' | 'secret' | 'media' | 'tech' | 'edu'

  const PowerCenter({
    required this.name,
    required this.description,
    required this.badge,
    required this.founded,
    required this.influence,
    required this.lat,
    required this.lng,
    this.members = const [],
    this.connections = const [],
    this.imageUrl,
    this.category = 'thinktank',
  });

  IconData get icon {
    switch (category) {
      case 'finance':
        return Icons.account_balance;
      case 'religion':
        return Icons.church;
      case 'intel':
        return Icons.shield;
      case 'secret':
        return Icons.lock;
      case 'media':
        return Icons.broadcast_on_personal;
      case 'tech':
        return Icons.precision_manufacturing;
      case 'edu':
        return Icons.school;
      default:
        return Icons.psychology;
    }
  }
}

const allVorhangCenters = <PowerCenter>[
  // ── INTERNATIONAL POLICY / THINK TANKS ──────────────────────────
  PowerCenter(
    name: 'World Economic Forum',
    badge: 'WEF',
    founded: 'Gegründet 1971, Klaus Schwab',
    description:
        'Jährliches Treffen in Davos. ~3.000 Führungspersönlichkeiten aus Wirtschaft, Politik, Medien. Bekannt für "Great Reset" und "Fourth Industrial Revolution"-Narrative.',
    influence: 'Wirtschaft · Politik · Medien',
    lat: 46.80,
    lng: 9.84,
    members: [
      'Klaus Schwab',
      'Bill Gates',
      'Christine Lagarde',
      'Xi Jinping (2017)'
    ],
    connections: ['Trilaterale Kommission', 'CFR', 'BIS'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/World_Economic_Forum_headquarters_%28cropped%29.jpg/960px-World_Economic_Forum_headquarters_%28cropped%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Bilderberg-Gruppe',
    badge: 'Bilderberg',
    founded: 'Gegründet 1954, Prinz Bernhard',
    description:
        'Jährliches Geheimtreffen ~150 Eingeladener aus Westeuropa und Nordamerika. Keine offizielle Agenda, keine Presse. Kritiker: informelle Steuerungsinstanz transatlantischer Politik.',
    influence: 'Politik · Finanzen · Medien',
    lat: 51.98,
    lng: 5.83,
    members: [
      'Henry Kissinger',
      'David Rockefeller',
      'George Soros',
      'Premiers + CEOs'
    ],
    connections: ['CFR', 'Trilaterale Kommission', 'Chatham House'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Bilderberg_-_Oosterbeek.jpg/960px-Bilderberg_-_Oosterbeek.jpg',
    category: 'secret',
  ),
  PowerCenter(
    name: 'Council on Foreign Relations',
    badge: 'CFR',
    founded: '1921, New York',
    description:
        'Einflussreichste außenpolitische Denkfabrik der USA. Fast alle US-Außenminister seit 1945 Mitglieder. Herausgeber "Foreign Affairs".',
    influence: 'US-Außenpolitik · Medien',
    lat: 40.769,
    lng: -73.966,
    members: [
      'Henry Kissinger',
      'Zbigniew Brzezinski',
      'George H.W. Bush',
      'Bill Clinton'
    ],
    connections: ['Bilderberg', 'Trilaterale Kommission', 'Brookings'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/Harold_Pratt_House_004.JPG/960px-Harold_Pratt_House_004.JPG',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Trilaterale Kommission',
    badge: 'Trilateral',
    founded: '1973, David Rockefeller',
    description:
        'Koordination Nordamerika · Westeuropa · Japan. Reaktion auf Ende von Bretton Woods. Kritiker: supranationale Schatten-Steuerung.',
    influence: 'Transatlantische Koordination',
    lat: 50.85,
    lng: 4.35,
    members: [
      'David Rockefeller',
      'Jimmy Carter',
      'George H.W. Bush',
      'Bill Clinton'
    ],
    connections: ['CFR', 'Bilderberg', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a3/David_Rockefeller%2C_1984_%28cropped%29_%282%29.jpg/960px-David_Rockefeller%2C_1984_%28cropped%29_%282%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Chatham House',
    badge: 'RIIA',
    founded: 'Royal Institute of International Affairs, 1920',
    description:
        'Britisches Pendant zum CFR. "Chatham House Rule": Infos aus Meetings nutzbar, aber nicht zuordenbar. Prägt britische Außenpolitik seit 1WK.',
    influence: 'Britische Außenpolitik',
    lat: 51.507,
    lng: -0.135,
    members: [
      'Boris Johnson',
      'Tony Blair',
      'MI6-Direktoren',
      'Top-Journalisten'
    ],
    connections: ['Bilderberg', 'CFR', 'Five Eyes'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Chatham_House_over_the_Jubilee_weekend_%287345325368%29.jpg/960px-Chatham_House_over_the_Jubilee_weekend_%287345325368%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Mont Pelerin Society',
    badge: 'MPS',
    founded: '1947, Friedrich Hayek',
    description:
        'Neoliberale Denker-Vereinigung. Gegründet als Antwort auf Keynes & Staatswirtschaft. Schaltzentrale der Chicago-School-Ökonomie.',
    influence: 'Wirtschaftsideologie',
    lat: 46.50,
    lng: 6.62,
    members: ['Hayek', 'Friedman', 'Mises', 'Buchanan'],
    connections: ['Heritage Foundation', 'Cato Institute', 'IEA London'],
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/7/7f/Friedrich_Hayek_portrait.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Atlantic Council',
    badge: 'AC',
    founded: '1961, Washington DC',
    description:
        'Transatlantische Denkfabrik mit NATO-nahem Profil. Großspender: Lockheed Martin, Raytheon, Saudi-Arabien.',
    influence: 'NATO · Verteidigungspolitik',
    lat: 38.901,
    lng: -77.038,
    members: ['Brent Scowcroft', 'Wesley Clark', 'Henry Kissinger'],
    connections: ['NATO', 'CFR', 'Rüstungskonzerne'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/72/Atlantic_Council_%2855265049794%29.jpg/960px-Atlantic_Council_%2855265049794%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Brookings Institution',
    badge: 'Brookings',
    founded: '1916, Washington DC',
    description:
        'Älteste US-Denkfabrik. Gilt als Brain Trust der Demokratischen Partei. Massive Wirkung auf Wirtschaftspolitik.',
    influence: 'US-Innen- und Wirtschaftspolitik',
    lat: 38.906,
    lng: -77.040,
    members: ['Strobe Talbott', 'Kemal Derviş', 'Janet Yellen'],
    connections: ['CFR', 'Atlantic Council', 'Carnegie'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/The_Brookings_Institution_%2853822779298%29.jpg/960px-The_Brookings_Institution_%2853822779298%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'RAND Corporation',
    badge: 'RAND',
    founded: '1948, Santa Monica',
    description:
        'Aus US-Air-Force-Projekt hervorgegangen. Erste moderne Think Tank. Spieltheorie, Kriegssimulation, Internet-Architektur.',
    influence: 'Militär · Geopolitik · KI',
    lat: 34.013,
    lng: -118.491,
    members: [
      'John Nash',
      'Herman Kahn',
      'Daniel Ellsberg',
      'Condoleezza Rice'
    ],
    connections: ['DARPA', 'Pentagon', 'CIA'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Randcorporationsantamonica.JPG/960px-Randcorporationsantamonica.JPG',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Heritage Foundation',
    badge: 'Heritage',
    founded: '1973, Washington DC',
    description:
        'Konservative Denkfabrik. Autor des "Project 2025"-Programms (2024). Reagan-Administration baute auf Heritage-Vorlagen.',
    influence: 'US-Konservative · Politik',
    lat: 38.892,
    lng: -77.005,
    members: ['Edwin Feulner', 'Kevin Roberts', 'Reagan-Berater'],
    connections: ['MPS', 'AEI', 'Federalist Society'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/The_Heritage_Foundation_%2855266725606%29.jpg/960px-The_Heritage_Foundation_%2855266725606%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'CSIS',
    badge: 'CSIS',
    founded: 'Center for Strategic and International Studies, 1962',
    description:
        'Außen- und Verteidigungspolitik-Denkfabrik. Sponsoren: Saudi-Arabien, Rüstung, Big Pharma. Inoffizielles US-Außenministerium.',
    influence: 'Geopolitik · Rüstung',
    lat: 38.902,
    lng: -77.044,
    members: ['Zbigniew Brzezinski', 'Henry Kissinger', 'James Schlesinger'],
    connections: ['CFR', 'Atlantic Council', 'Pentagon'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Center_for_Strategic_and_International_Studies_%28CSIS%29_%2853820665676%29.jpg/960px-Center_for_Strategic_and_International_Studies_%28CSIS%29_%2853820665676%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Hoover Institution',
    badge: 'Hoover',
    founded: '1919, Stanford University',
    description:
        'Konservative Denkfabrik an Stanford. Archiv mit Geheim-Dokumenten aus Osteuropa & Sowjetunion.',
    influence: 'Konservative US-Politik',
    lat: 37.428,
    lng: -122.166,
    members: ['Condoleezza Rice', 'George Shultz', 'Niall Ferguson'],
    connections: ['CFR', 'MPS', 'Heritage'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1e/Hoover_Tower_Stanford_January_2013.jpg/960px-Hoover_Tower_Stanford_January_2013.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Club of Rome',
    badge: 'CoR',
    founded: '1968, Aurelio Peccei',
    description:
        '"Grenzen des Wachstums" (1972) prägte Umwelt-Diskurs. Heute Mitglied weltweit. Kritiker: Bevölkerungs-Kontroll-Narrativ.',
    influence: 'Umweltpolitik · Globalismus',
    lat: 47.495,
    lng: 8.728,
    members: [
      'Aurelio Peccei',
      'Dennis Meadows',
      'Ernst Ulrich von Weizsäcker'
    ],
    connections: ['UN', 'WWF', 'IPCC'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Aurelio_Peccei_%281976%29.jpg/960px-Aurelio_Peccei_%281976%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Aspen Institute',
    badge: 'Aspen',
    founded: '1949, Aspen Colorado',
    description:
        'Elite-Konferenzort für Politik-Tech-Medien-Crossover. Wirth-Daniels-Murdoch-Verbindungen.',
    influence: 'US-Elite-Networking',
    lat: 39.190,
    lng: -106.825,
    members: ['Walter Isaacson', 'Madeleine Albright', 'Eric Schmidt'],
    connections: ['Davos', 'Bilderberg', 'Big Tech'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Aspen_Institute_HQ_%2855264579171%29.jpg/960px-Aspen_Institute_HQ_%2855264579171%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Wilson Center',
    badge: 'Wilson',
    founded: '1968, Washington DC',
    description:
        'Halb-staatliche Denkfabrik. Wissenschaft-Politik-Schnittstelle. Bipartisan-Fassade, etablierte Kontinuitäts-Politik.',
    influence: 'Bipartisan Konsens',
    lat: 38.894,
    lng: -77.029,
    connections: ['Brookings', 'CFR'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/Ronald_Reagan_Building_-_Washington%2C_DC.jpg/960px-Ronald_Reagan_Building_-_Washington%2C_DC.jpg',
    category: 'thinktank',
  ),

  // ── SECRET SOCIETIES / FRATERNAL ────────────────────────────────
  PowerCenter(
    name: 'Skull & Bones',
    badge: 'Order 322',
    founded: '1832, Yale University',
    description:
        'Geheimer Studentenbund. 15 neue Mitglieder pro Jahr. Alumni dominieren CIA, Supreme Court, Wall Street. 2004 beide Präsidentschaftskandidaten Mitglied.',
    influence: 'US-Elite · Geheimdienste',
    lat: 41.311,
    lng: -72.928,
    members: [
      'George H.W. Bush',
      'George W. Bush',
      'John Kerry',
      'William Taft'
    ],
    connections: ['CIA', 'CFR'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Yale_Skull_and_Bones_facade_from_angle.JPG/960px-Yale_Skull_and_Bones_facade_from_angle.JPG',
    category: 'secret',
  ),
  PowerCenter(
    name: 'Bohemian Grove',
    badge: 'Bohemian Club',
    founded: 'Seit 1878, Monte Rio CA',
    description:
        'Jährliches Männer-Treffen (~2.500 Personen) im Redwood-Wald. Zwei Wochen im Juli. Nixon: "Frömmste Verdammtheit der Erde."',
    influence: 'US-Politik · Tech · Finanzen',
    lat: 38.527,
    lng: -123.003,
    members: ['Nixon', 'Reagan', 'Kissinger', 'Eastwood', 'CEOs'],
    connections: ['CFR', 'Skull & Bones', 'Bilderberg'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Owl_Shrine.jpg/960px-Owl_Shrine.jpg',
    category: 'secret',
  ),
  PowerCenter(
    name: 'United Grand Lodge of England',
    badge: 'UGLE',
    founded: '1717, London',
    description:
        'Mutter aller modernen Freimaurer-Logen. Great Queen Street. ~200.000 aktive Mitglieder. Eliten-Netzwerk seit 300 Jahren.',
    influence: 'Globale Freimaurer-Hierarchie',
    lat: 51.515,
    lng: -0.122,
    members: ['Winston Churchill', 'Theodore Roosevelt', 'King Edward VII'],
    connections: ['Skull & Bones', 'Royal Society', 'Rosicrucians'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Freemasons_Hall_%28West_Entrance_-_01%29.jpg/960px-Freemasons_Hall_%28West_Entrance_-_01%29.jpg',
    category: 'secret',
  ),
  PowerCenter(
    name: 'Rosicrucian Order AMORC',
    badge: 'AMORC',
    founded: '1915 / San Jose',
    description:
        'Geheim-Wissenschaft + Mystik. Wurzeln zurückgeführt auf 17. Jh. ("Fama Fraternitatis"). Hermetik, Alchemie, Heilige Geometrie.',
    influence: 'Esoterische Tradition',
    lat: 37.336,
    lng: -121.911,
    connections: ['Theosophie', 'OTO', 'Freimaurer'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Rosicrucian_Egyptian_Museum_entrance.jpg/960px-Rosicrucian_Egyptian_Museum_entrance.jpg',
    category: 'secret',
  ),
  PowerCenter(
    name: 'Theosophische Gesellschaft Adyar',
    badge: 'TS Adyar',
    founded: '1875 NY → 1882 Adyar',
    description:
        'Helena Blavatsky + Henry Steel Olcott. "Geheime Lehre". Beeinflusste Anthroposophie, New Age, Yoga im Westen.',
    influence: 'Esoterik · New Age',
    lat: 13.011,
    lng: 80.255,
    members: ['Blavatsky', 'Annie Besant', 'C.W. Leadbeater'],
    connections: ['Anthroposophie', 'OTO', 'Lucis Trust'],
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/5/5a/Adyar_TG.jpg',
    category: 'secret',
  ),
  PowerCenter(
    name: 'Anthroposophische Gesellschaft / Goetheanum',
    badge: 'Anthroposophie',
    founded: '1913, Rudolf Steiner',
    description:
        'Geistige Wissenschaft. Goetheanum als Sitz. Waldorf, Demeter, biodynamische Landwirtschaft entstammen daraus.',
    influence: 'Bildung · Landwirtschaft',
    lat: 47.486,
    lng: 7.626,
    members: ['Rudolf Steiner', 'Ita Wegman'],
    connections: ['Theosophie', 'Waldorfschulen', 'Demeter'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Goetheanum_Dornach2.jpg/960px-Goetheanum_Dornach2.jpg',
    category: 'secret',
  ),
  PowerCenter(
    name: 'Sovereign Military Order of Malta',
    badge: 'SMOM',
    founded: 'ca. 1099, kreuzritterlicher Orden',
    description:
        'Souverän, ohne Territorium. Diplomatische Beziehungen zu 110 Staaten. UN-Beobachter. Wohlfahrt + Geheimnetzwerk.',
    influence: 'Geheimdiplomatie · Wohltätigkeit',
    lat: 41.905,
    lng: 12.484,
    members: ['Päpstliche Eliten', 'Habsburger', 'CIA-Direktoren (historisch)'],
    connections: ['Vatikan', 'CIA', 'Templer-Erbe'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Palazzo_Magistrale_%28Rome%29_1.jpg/960px-Palazzo_Magistrale_%28Rome%29_1.jpg',
    category: 'religion',
  ),
  PowerCenter(
    name: 'Opus Dei',
    badge: 'Opus Dei',
    founded: '1928, José María Escrivá',
    description:
        'Katholische Personalprälatur. Strenges Glaubensregime. Einfluss auf spanische, italienische, lateinamerikanische Politik.',
    influence: 'Katholische Politik',
    lat: 41.917,
    lng: 12.479,
    members: ['Spanische Franco-Eliten', 'Joaquin Navarro-Valls'],
    connections: ['Vatikan', 'SMOM'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/Opusdeicentralhqrome.jpg/960px-Opusdeicentralhqrome.jpg',
    category: 'religion',
  ),
  PowerCenter(
    name: 'Jesuiten-Orden',
    badge: 'SJ',
    founded: '1540, Ignatius von Loyola',
    description:
        'Gegenreformation. Bildung weltweit (Universitäten). Erster Jesuit als Papst: Franziskus (2013).',
    influence: 'Bildung · Mission · Geopolitik',
    lat: 41.901,
    lng: 12.476,
    members: ['Ignatius von Loyola', 'Papst Franziskus', 'Jorge Bergoglio'],
    connections: ['Vatikan', 'Universitäten weltweit'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c0/Church_of_the_Ges%C3%B9%2C_Rome.jpg/960px-Church_of_the_Ges%C3%B9%2C_Rome.jpg',
    category: 'religion',
  ),
  PowerCenter(
    name: 'Pilgrims Society',
    badge: 'Pilgrims',
    founded: '1902, London / NY',
    description:
        'Anglo-amerikanische Elite-Verbindung. Britische Royals + US-CEOs. Wenig öffentlich bekannt.',
    influence: 'Anglo-US-Establishment',
    lat: 51.508,
    lng: -0.075,
    members: ['Britische Royals', 'CFR-Spitze'],
    connections: ['CFR', 'Chatham House'],
    category: 'secret',
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/H%C3%B4tel_Savoy_The_Strand_Londres_-_edited.jpg/960px-H%C3%B4tel_Savoy_The_Strand_Londres_-_edited.jpg',
  ),

  // ── FINANCE / CENTRAL BANKS / IMF / WB ──────────────────────────
  PowerCenter(
    name: 'Bank für Internationalen Zahlungsausgleich',
    badge: 'BIS',
    founded: '1930, Basel',
    description:
        '"Zentralbank der Zentralbanken". Diplomatische Immunität. Kein Staat darf ihre Räume durchsuchen.',
    influence: 'Globale Geldpolitik',
    lat: 47.544,
    lng: 7.601,
    members: ['Fed', 'EZB', 'BoE', '60+ Zentralbanken'],
    connections: ['IMF', 'Weltbank', 'City of London'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Bank_for_International_Settlements_in_the_late_afternoon.jpg/960px-Bank_for_International_Settlements_in_the_late_afternoon.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'Federal Reserve System',
    badge: 'Fed',
    founded: '1913, Jekyll Island Geheimtreffen',
    description:
        'US-Zentralbank. Privatrechtlich strukturierte 12 Regional-Banken. Größter Inhaber von US-Treasuries.',
    influence: 'USD · Weltwährungs-Reserve',
    lat: 38.892,
    lng: -77.045,
    members: ['Jerome Powell', 'Janet Yellen', 'Ben Bernanke'],
    connections: ['BIS', 'Treasury', 'Wall Street'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/Eccles_Building_%2826088200676%29.jpg/960px-Eccles_Building_%2826088200676%29.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'Europäische Zentralbank',
    badge: 'EZB',
    founded: '1998, Frankfurt',
    description:
        'EU-Zentralbank. Steuert Euro-Geldpolitik für 20 Staaten. Politische Unabhängigkeit umstritten (Lagarde→Davos).',
    influence: 'Euro-Zone',
    lat: 50.109,
    lng: 8.701,
    members: ['Christine Lagarde', 'Mario Draghi', 'Jean-Claude Trichet'],
    connections: ['BIS', 'Bundesbank', 'EU-Kommission'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Europ%C3%A4ische_Zentralbank_-_European_Central_Bank_%2819190136328%29_%28cropped%29.jpg/960px-Europ%C3%A4ische_Zentralbank_-_European_Central_Bank_%2819190136328%29_%28cropped%29.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'IMF',
    badge: 'IMF',
    founded: 'Bretton Woods 1944',
    description:
        'Internationaler Währungsfonds. Kreditkonditionen erzwingen Strukturanpassungen. Kritik: postkoloniales Macht-Werkzeug.',
    influence: 'Globale Kreditpolitik',
    lat: 38.899,
    lng: -77.043,
    members: ['Kristalina Georgieva', 'Christine Lagarde'],
    connections: ['Weltbank', 'BIS', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/International_Monetary_Fund_%28IMF%29_%2853844898894%29.jpg/960px-International_Monetary_Fund_%28IMF%29_%2853844898894%29.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'Weltbank',
    badge: 'World Bank',
    founded: '1944, Washington DC',
    description:
        'Bretton-Woods-Schwester des IMF. Großkredite für Infrastruktur. Joseph Stiglitz: Strukturen begünstigen Konzerne.',
    influence: 'Entwicklungs-Politik',
    lat: 38.899,
    lng: -77.043,
    members: ['Robert Zoellick', 'Jim Yong Kim', 'David Malpass'],
    connections: ['IMF', 'BIS', 'Pentagon'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/The_World_Bank_Group_%2853844804648%29.jpg/960px-The_World_Bank_Group_%2853844804648%29.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'BlackRock',
    badge: 'BLK',
    founded: '1988, Larry Fink',
    description:
        'Größter Vermögensverwalter der Welt. ~10 Billionen USD AuM. Aladdin-Risiko-Plattform überwacht ~21 Bio. Vermögen.',
    influence: 'Globaler Kapital-Markt',
    lat: 40.760,
    lng: -73.971,
    members: ['Larry Fink', 'Rob Kapito'],
    connections: ['WEF', 'Federal Reserve (Aladdin)', 'Konzern-Aufsichtsräte'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4b/50_Hudson_Yards_%2855379880087%29.jpg/960px-50_Hudson_Yards_%2855379880087%29.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'Vanguard Group',
    badge: 'Vanguard',
    founded: '1975, Malvern PA',
    description:
        'Mit BlackRock + State Street: "Big Three" — die anonyme Steuerung der ETF-Welt. Eigentümer fast aller großen Konzerne.',
    influence: 'Passive Investments',
    lat: 40.082,
    lng: -75.430,
    members: ['John Bogle', 'Mortimer Buckley'],
    connections: ['BlackRock', 'State Street'],
    category: 'finance',
  ),
  PowerCenter(
    name: 'Goldman Sachs',
    badge: 'GS',
    founded: '1869, New York',
    description:
        '"Vampir-Tintenfisch" (Rolling Stone). Alumni: 4 US-Finanzminister, EZB-Chefs, italienische Premiers.',
    influence: 'Investment Banking',
    lat: 40.715,
    lng: -74.014,
    members: [
      'Lloyd Blankfein',
      'Henry Paulson',
      'Steven Mnuchin',
      'Mario Draghi'
    ],
    connections: ['Fed', 'Treasury', 'EZB'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/Goldman_Sachs_%2855312935052%29.jpg/960px-Goldman_Sachs_%2855312935052%29.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'City of London',
    badge: 'Square Mile',
    founded: 'Eigenständig seit 1067',
    description:
        'Stadtstaat innerhalb Londons mit eigener Polizei, Lord Mayor, 500+ Banken. Unternehmen haben Wahlrecht.',
    influence: 'Globales Finanzzentrum',
    lat: 51.5155,
    lng: -0.092,
    members: ['Bank of England', 'Lloyd\'s', 'LSE'],
    connections: ['BIS', 'Federal Reserve', 'Rothschild'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Banco_de_Inglaterra%2C_Londres%2C_Inglaterra%2C_2014-08-11%2C_DD_141.JPG/960px-Banco_de_Inglaterra%2C_Londres%2C_Inglaterra%2C_2014-08-11%2C_DD_141.JPG',
    category: 'finance',
  ),
  PowerCenter(
    name: 'Bank of England',
    badge: 'BoE',
    founded: '1694, William Paterson',
    description:
        'Älteste Zentralbank im Westen. Prägt britische Geldpolitik. Sitzt mit BIS am internationalen Tisch.',
    influence: 'GBP · UK-Wirtschaft',
    lat: 51.514,
    lng: -0.088,
    members: ['Andrew Bailey', 'Mark Carney'],
    connections: ['BIS', 'City of London'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/A_view_of_the_Bank_of_England%2C_Threadneedle_Street%2C_London_%28NYPL_Hades-280166-1253467%29.tiff/lossy-page1-960px-A_view_of_the_Bank_of_England%2C_Threadneedle_Street%2C_London_%28NYPL_Hades-280166-1253467%29.tiff.jpg',
    category: 'finance',
  ),

  // ── INTELLIGENCE ────────────────────────────────────────────────
  PowerCenter(
    name: 'CIA HQ',
    badge: 'Langley',
    founded: '1947, National Security Act',
    description:
        'Central Intelligence Agency. Berüchtigt für Coups (Iran 1953, Chile 1973). MKULTRA, Operation Mockingbird.',
    influence: 'US-Geheimdienst',
    lat: 38.952,
    lng: -77.146,
    members: ['Allen Dulles', 'George H.W. Bush', 'William Burns'],
    connections: ['NSA', 'Pentagon', 'Mossad'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Original_Headquarters_Building_%28OHB%29_-_Flickr_-_The_Central_Intelligence_Agency_%282%29.jpg/960px-Original_Headquarters_Building_%28OHB%29_-_Flickr_-_The_Central_Intelligence_Agency_%282%29.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'NSA HQ',
    badge: 'Fort Meade',
    founded: '1952, Truman (geheim)',
    description:
        'National Security Agency. Snowden-Enthüllungen 2013: globale Massenüberwachung (PRISM, XKeyscore).',
    influence: 'Signal-Aufklärung',
    lat: 39.108,
    lng: -76.771,
    members: ['Keith Alexander', 'Mike Rogers'],
    connections: ['CIA', 'GCHQ', 'BND'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/National_Security_Agency_headquarters%2C_Fort_Meade%2C_Maryland.jpg/960px-National_Security_Agency_headquarters%2C_Fort_Meade%2C_Maryland.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'MI6 / SIS',
    badge: 'MI6',
    founded: '1909, Mansfield Cumming',
    description:
        'Secret Intelligence Service. Vauxhall-Gebäude am Themse-Ufer. Inspiriert James-Bond-Mythos.',
    influence: 'Britischer Auslands-Geheimdienst',
    lat: 51.487,
    lng: -0.124,
    connections: ['CIA', 'GCHQ', 'Five Eyes'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/01/SIS_building_%2826327425611%29.jpg/960px-SIS_building_%2826327425611%29.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'GCHQ Cheltenham',
    badge: 'GCHQ',
    founded: '1919, Cheltenham',
    description:
        'Government Communications HQ. Britisches SIGINT-Pendant zur NSA. "Doughnut"-Bau. Tempora-Programm.',
    influence: 'UK-Signalspionage',
    lat: 51.899,
    lng: -2.124,
    connections: ['NSA', 'Five Eyes'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/72/GCHQ-aerial.jpg/960px-GCHQ-aerial.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'Mossad / Glilot',
    badge: 'Mossad',
    founded: '1949, David Ben-Gurion',
    description:
        'Israelischer Auslands-Geheimdienst. Gegen-Spionage + verdeckte Operationen. Eichmann-Entführung, Stuxnet.',
    influence: 'Naher Osten · Globale Operationen',
    lat: 32.157,
    lng: 34.831,
    connections: ['CIA', 'BND'],
    category: 'intel',
  ),
  PowerCenter(
    name: 'BND',
    badge: 'BND',
    founded: '1956, Reinhard Gehlen (Gehlen-Org.)',
    description:
        'Bundesnachrichtendienst. Aus der Wehrmacht-Ostabteilung über CIA-Patenschaft entstanden. Neuer Sitz Berlin (2019).',
    influence: 'Deutsche Auslands-Aufklärung',
    lat: 52.534,
    lng: 13.371,
    members: ['Reinhard Gehlen', 'Bruno Kahl'],
    connections: ['CIA', 'Mossad', 'NSA'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Zentrale_des_Bundesnachrichtendienst%2C_Berlin.jpg/960px-Zentrale_des_Bundesnachrichtendienst%2C_Berlin.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'FSB Lubjanka',
    badge: 'FSB',
    founded: '1995, aus KGB hervorgegangen',
    description:
        'Russischer Inlands-Geheimdienst. Sitz in der Lubjanka. KGB-Nachfolge. Putin war FSB-Direktor 1998-99.',
    influence: 'Russischer Sicherheitsapparat',
    lat: 55.760,
    lng: 37.628,
    members: ['Wladimir Putin', 'Nikolai Patrushev', 'Alexander Bortnikov'],
    connections: ['SVR', 'GRU'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Lubyanka_Building.jpg/960px-Lubyanka_Building.jpg',
    category: 'intel',
  ),

  // ── BIG TECH / MEDIA / CULTURE INDUSTRY ─────────────────────────
  PowerCenter(
    name: 'Pentagon',
    badge: 'DoD',
    founded: '1943, Arlington VA',
    description:
        'US-Verteidigungsministerium. Größtes Bürogebäude der Welt (60.000 Räume). Budget: ~900 Mrd USD jährlich.',
    influence: 'US-Militär',
    lat: 38.871,
    lng: -77.056,
    connections: ['CIA', 'DARPA', 'Rüstung'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg/960px-The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'DARPA',
    badge: 'DARPA',
    founded: '1958, Sputnik-Reaktion',
    description:
        'Defense Advanced Research Projects Agency. Erfinder von ARPANET (Internet-Vorgänger), GPS, Drohnen, Stealth.',
    influence: 'Militär-Technologie',
    lat: 38.881,
    lng: -77.108,
    connections: ['Pentagon', 'Silicon Valley', 'CIA'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5d/DARPA_HQ_%2852368078715%29.jpg/960px-DARPA_HQ_%2852368078715%29.jpg',
    category: 'tech',
  ),
  PowerCenter(
    name: 'Google HQ Mountain View',
    badge: 'Googleplex',
    founded: '2000 / Mountain View',
    description:
        'Größter Werbevermarkter. ~90% Suchmaschinen-Markt. Eric Schmidt sass im Bilderberg. PRISM-Beteiligung.',
    influence: 'Suchmaschine · Werbe-Markt',
    lat: 37.422,
    lng: -122.084,
    members: ['Sundar Pichai', 'Eric Schmidt', 'Larry Page'],
    connections: ['Bilderberg', 'Aspen', 'DARPA'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/Google_Campus%2C_Mountain_View%2C_CA.jpg/960px-Google_Campus%2C_Mountain_View%2C_CA.jpg',
    category: 'tech',
  ),
  PowerCenter(
    name: 'Meta HQ Menlo Park',
    badge: 'Meta',
    founded: '2004, Mark Zuckerberg',
    description:
        'Facebook, Instagram, WhatsApp. 3+ Mrd User. Cambridge-Analytica, Algorithmus-Polarisierung, Whistleblower (Haugen).',
    influence: 'Soziale Medien',
    lat: 37.485,
    lng: -122.148,
    members: ['Mark Zuckerberg', 'Sheryl Sandberg'],
    connections: ['WEF', 'DARPA', 'CIA (In-Q-Tel-Vorläufer)'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Meta_Platforms_Headquarters_Menlo_Park_California.jpg/960px-Meta_Platforms_Headquarters_Menlo_Park_California.jpg',
    category: 'tech',
  ),
  PowerCenter(
    name: 'Microsoft HQ Redmond',
    badge: 'MSFT',
    founded: '1975, Bill Gates + Paul Allen',
    description:
        'Größter Software-Konzern. OpenAI-Großinvestor. Gates verließ Board 2020. Stiftung mit globalem Gesundheits-Einfluss.',
    influence: 'Software · KI · Gesundheit (Gates Foundation)',
    lat: 47.640,
    lng: -122.130,
    members: ['Bill Gates', 'Satya Nadella'],
    connections: ['Gates Foundation', 'OpenAI', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Microsoft_Redmond_Campus_redevelopment_aerial_view%2C_Sept._2021.jpg/960px-Microsoft_Redmond_Campus_redevelopment_aerial_view%2C_Sept._2021.jpg',
    category: 'tech',
  ),
  PowerCenter(
    name: 'Bill & Melinda Gates Foundation',
    badge: 'Gates Foundation',
    founded: '2000, Seattle',
    description:
        'Größte private Stiftung. Massiver Einfluss auf WHO + globale Impfprogramme. Kontroverse Patentanträge.',
    influence: 'Globale Gesundheit · Impfungen',
    lat: 47.622,
    lng: -122.349,
    members: ['Bill Gates', 'Melinda French Gates'],
    connections: ['WHO', 'GAVI', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Bill_%26_Melinda_Gates_Foundation_NE.jpg/960px-Bill_%26_Melinda_Gates_Foundation_NE.jpg',
    category: 'tech',
  ),
  PowerCenter(
    name: 'Rockefeller Foundation',
    badge: 'Rockefeller',
    founded: '1913, John D. Rockefeller',
    description:
        'Älteste US-Großstiftung. Finanzierte Eugenik-Forschung in den 30ern (Kaiser-Wilhelm-Institut). 2010-Lock-Step-Szenario.',
    influence: 'Gesundheit · Wissenschaft · Globalismus',
    lat: 40.760,
    lng: -73.978,
    members: ['John D. Rockefeller', 'David Rockefeller'],
    connections: ['Gates Foundation', 'CFR', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/John_D._Rockefeller%2C_full-length_portrait%2C_walking_on_street_with_John_D._Rockefeller%2C_Jr._LCCN2005685460.tif/lossy-page1-960px-John_D._Rockefeller%2C_full-length_portrait%2C_walking_on_street_with_John_D._Rockefeller%2C_Jr._LCCN2005685460.tif.jpg',
    category: 'finance',
  ),
  PowerCenter(
    name: 'Open Society Foundations',
    badge: 'OSF',
    founded: '1979, George Soros',
    description:
        'Größtes Netz politisch-aktivistischer NGOs. Demokratie-Förderung lt. Soros, "Farbrevolutionen"-Treiber lt. Kritikern.',
    influence: 'NGOs · Demokratie-Diskurs',
    lat: 40.762,
    lng: -73.965,
    members: ['George Soros', 'Alexander Soros'],
    connections: ['EU-Kommission', 'UN'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/97/George_Soros%2C_Founder_and_Chairman_of_the_Open_Society_Foundations%2C_visits_the_EC_%283x4_cropped%29.jpg/960px-George_Soros%2C_Founder_and_Chairman_of_the_Open_Society_Foundations%2C_visits_the_EC_%283x4_cropped%29.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Tavistock Institute',
    badge: 'Tavistock',
    founded: '1947, London',
    description:
        'Sozialpsychologische Forschungs-Einrichtung. WK2-Propaganda-Wurzeln. Beratung für PR, Marketing, "Wahlmanipulation".',
    influence: 'Psychologische Operationen',
    lat: 51.527,
    lng: -0.131,
    connections: ['MI6', 'CIA', 'Frankfurt School'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/The_office_of_the_Tavistock_Institute_of_Human_Relations.jpg/960px-The_office_of_the_Tavistock_Institute_of_Human_Relations.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'Frankfurt School',
    badge: 'IfS',
    founded: '1923, Frankfurt',
    description:
        'Institut für Sozialforschung. Kritische Theorie. Marcuse, Adorno, Horkheimer. Wurzeln des modernen Diskurs-Korrekt.',
    influence: 'Kulturphilosophie',
    lat: 50.121,
    lng: 8.647,
    members: ['Adorno', 'Horkheimer', 'Habermas', 'Marcuse'],
    connections: ['Tavistock', 'Columbia University'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Institut_fuer_Sozialforschung_02_%28fcm%29.jpg/960px-Institut_fuer_Sozialforschung_02_%28fcm%29.jpg',
    category: 'edu',
  ),

  // ── RELIGION / DIPLOMACY ────────────────────────────────────────
  PowerCenter(
    name: 'Vatikan',
    badge: 'Heiliger Stuhl',
    founded: 'Lateranvertrag 1929',
    description:
        'Kleinster Souveränstaat (0,44 km²). Globaler Einfluss auf 1,3 Mrd Katholiken. Vatikanbank-Skandale.',
    influence: 'Religion · Diplomatie · Finanzen',
    lat: 41.902,
    lng: 12.453,
    members: ['Papst Franziskus', 'Opus Dei', 'Jesuiten', 'IOR'],
    connections: ['SMOM', 'Freimaurer', 'CIA (historisch)'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d6/St_Peter%27s_Square%2C_Vatican_City_-_April_2007.jpg/960px-St_Peter%27s_Square%2C_Vatican_City_-_April_2007.jpg',
    category: 'religion',
  ),

  // ── EU / UN / NATO ──────────────────────────────────────────────
  PowerCenter(
    name: 'EU-Kommission',
    badge: 'EU',
    founded: '1958 (EWG) → 1993 (EU)',
    description:
        'Exekutive der EU. Berlaymont-Gebäude. Nicht direkt gewählt — Vorschlagsmonopol für EU-Gesetze.',
    influence: 'EU-Gesetzgebung',
    lat: 50.844,
    lng: 4.382,
    members: ['Ursula von der Leyen', 'Jean-Claude Juncker'],
    connections: ['EZB', 'NATO', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Belgique_-_Bruxelles_-_Schuman_-_Berlaymont_-_01.jpg/960px-Belgique_-_Bruxelles_-_Schuman_-_Berlaymont_-_01.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'NATO HQ',
    badge: 'NATO',
    founded: '1949, Washington-Vertrag',
    description:
        'Militärbündnis. 32 Mitgliedsstaaten. Neuer HQ in Brüssel seit 2018. Osterweiterung seit 1999.',
    influence: 'Trans-atlantische Verteidigung',
    lat: 50.879,
    lng: 4.420,
    connections: ['Pentagon', 'EU', 'Atlantic Council'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/New_NATO_HQ.jpg/960px-New_NATO_HQ.jpg',
    category: 'intel',
  ),
  PowerCenter(
    name: 'UN HQ NYC',
    badge: 'UN',
    founded: '1945, San Francisco-Charta',
    description:
        'Hauptsitz der Vereinten Nationen. 193 Staaten. Sicherheitsrat mit 5 Vetomächten. Kritik: Reform-Resistenz.',
    influence: 'Internationale Politik',
    lat: 40.749,
    lng: -73.968,
    connections: ['WHO', 'IMF', 'Weltbank'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/UN_HQ_NYC.jpg/960px-UN_HQ_NYC.jpg',
    category: 'thinktank',
  ),
  PowerCenter(
    name: 'WHO Genf',
    badge: 'WHO',
    founded: '1948, Genf',
    description:
        'Weltgesundheitsorganisation. Größte Spender: USA + Gates Foundation. Pandemie-Vertrag 2024 umstritten.',
    influence: 'Globale Gesundheits-Politik',
    lat: 46.232,
    lng: 6.142,
    connections: ['Gates Foundation', 'GAVI', 'WEF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/88/World_Health_Organization_%40_Pregny-Chamb%C3%A9sy_%2850636746028%29.jpg/960px-World_Health_Organization_%40_Pregny-Chamb%C3%A9sy_%2850636746028%29.jpg',
    category: 'thinktank',
  ),

  // ── EDU / RESEARCH ──────────────────────────────────────────────
  PowerCenter(
    name: 'Harvard Kennedy School',
    badge: 'HKS',
    founded: '1936, Cambridge MA',
    description:
        'US-Elite-Schmiede für Politiker und Berater. Ban Ki-moon, Felipe Calderón, etc. Belfer Center für Geopolitik.',
    influence: 'US-Elite-Bildung',
    lat: 42.372,
    lng: -71.121,
    connections: ['CFR', 'Aspen', 'Trilateral'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/02/Harvard_Kennedy_School_Littauer_Building.jpg/960px-Harvard_Kennedy_School_Littauer_Building.jpg',
    category: 'edu',
  ),
  PowerCenter(
    name: 'Yale University',
    badge: 'Yale',
    founded: '1701, New Haven',
    description:
        'Ivy League. Sitz von Skull & Bones. Schmiede für CIA, Wall Street, Supreme Court.',
    influence: 'US-Elite',
    lat: 41.311,
    lng: -72.927,
    connections: ['Skull & Bones', 'CIA', 'Harvard'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Harkness_Tower_in_full.jpg/960px-Harkness_Tower_in_full.jpg',
    category: 'edu',
  ),
  PowerCenter(
    name: 'University of Oxford / All Souls',
    badge: 'Oxford',
    founded: 'um 1096 / All Souls 1438',
    description:
        'Älteste Uni des englischsprachigen Raums. All Souls als Fellowship-Elite. Bullingdon Club (Cameron, Johnson).',
    influence: 'Britische Elite-Bildung',
    lat: 51.7548,
    lng: -1.2544,
    connections: ['Royal Society', 'Chatham House'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/UK-2014-Oxford-All_Souls_College_03.jpg/960px-UK-2014-Oxford-All_Souls_College_03.jpg',
    category: 'edu',
  ),
  PowerCenter(
    name: 'London School of Economics',
    badge: 'LSE',
    founded: '1895, Fabian Society',
    description:
        'Gegründet von den Fabians (Webbs, G.B. Shaw). Wirtschaftspolitische Schmiede. Mick Jagger, JFK studierten hier.',
    influence: 'Europäische Wirtschafts-Politik',
    lat: 51.514,
    lng: -0.117,
    connections: ['Chatham House', 'Bank of England'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/LSE_main_entrance.jpg/960px-LSE_main_entrance.jpg',
    category: 'edu',
  ),
  PowerCenter(
    name: 'Sciences Po',
    badge: 'Sciences Po',
    founded: '1872, Paris',
    description:
        'Französische Elite-Schmiede. Macron, Hollande, Chirac, EU-Kommissare. ENA-Tradition.',
    influence: 'Französische Elite',
    lat: 48.854,
    lng: 2.328,
    connections: ['EU-Kommission', 'IMF'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Entree_scpo.jpg/960px-Entree_scpo.jpg',
    category: 'edu',
  ),
  PowerCenter(
    name: 'Eton College',
    badge: 'Eton',
    founded: '1440, Windsor',
    description:
        'Britisches Internat — 20 UK-Premierminister gingen hier zur Schule. Reproduziert das britische Establishment.',
    influence: 'Britische Politik',
    lat: 51.4845,
    lng: -0.609,
    members: ['Boris Johnson', 'David Cameron', 'George Orwell'],
    connections: ['Oxford', 'Bullingdon'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Eton_College.jpg/960px-Eton_College.jpg',
    category: 'edu',
  ),
  PowerCenter(
    name: 'Royal Society',
    badge: 'FRS',
    founded: '1660, London',
    description:
        'Älteste wissenschaftliche Vereinigung. Newton, Darwin, Hawking. Globaler Wissenschafts-Konsens-Setter.',
    influence: 'Wissenschaft',
    lat: 51.506,
    lng: -0.131,
    connections: ['Oxford', 'Cambridge', 'Royals'],
    imageUrl:
        'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/Royal_Society_entrance.jpg/960px-Royal_Society_entrance.jpg',
    category: 'edu',
  ),
];
