// Preview data for the interactive parts of the Tresor: network, timeline,
// cases, pinboard, chat, search and the recording with transcript.
import 'package:weltenbibliothek/data/tresor/tresor_interaktiv.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';

import 'tresor_fixture.dart';

/// Same entry with its date, as the migration has it.
TresorAkte _mitDatum(TresorAkte a, DateTime von) => TresorAkte(
      id: a.id,
      welt: a.welt,
      rubrik: a.rubrik,
      art: a.art,
      titel: a.titel,
      url: a.url,
      kurz: a.kurz,
      analyse: a.analyse,
      gegen: a.gegen,
      einordnung: a.einordnung,
      auszug: a.auszug,
      sprache: a.sprache,
      herkunft: a.herkunft,
      von: von,
      zeit: a.zeit,
      ortName: a.ortName,
      lat: a.lat,
      lng: a.lng,
      beleg: a.beleg,
      quellen: a.quellen,
      personen: a.personen,
      sortierung: a.sortierung,
    );

const _daten = <String, String>{
  'epstein-bibliothek': '2025-12-19',
  'epstein-video': '2019-08-09',
  'epstein-abkommen': '2007-09-24',
  'northwoods-original': '1962-03-13',
  'protokolle-original': '1903-08-26',
  'mkultra-rockefeller': '1953-04-13',
  'vdl-sms': '2025-05-14',
  'majestic-12': '1947-09-24',
};

const _jfkHelsinki = 'CIA-Notiz über Oswald in Helsinki (1964)';
const _jfkAusschnitt =
    'CIA-Ausschnitt: Der Kennedy-Mord und die Geheimdienste (1964)';
const _nara = 'https://www.archives.gov/files/research/jfk/releases';

final jfkAkte = TresorAkte(
  id: 'jfk-2025',
  welt: 'materie',
  rubrik: 'Machenschaften',
  art: 'archiv',
  titel: 'Die JFK-Akten ohne Schwärzungen (2025)',
  url: 'https://www.archives.gov/research/jfk/release-2025',
  kurz: 'Im März 2025 gab das Nationalarchiv rund 80.000 Seiten zum Kennedy-Mord ohne die bisherigen Schwärzungen frei.',
  herkunft: 'US-Nationalarchiv',
  zeit: '18. März 2025',
  von: DateTime(2025, 3, 18),
  beleg: 'belegt',
  ortName: 'College Park',
  lat: 38.9897,
  lng: -76.9378,
  quellen: const [
    TresorQuelle('Freigabe 2025 beim Nationalarchiv', 'https://www.archives.gov/research/jfk/release-2025'),
  ],
  versionen: const [
    TresorVersion(_jfkHelsinki, '$_nara/104-10004-10143.pdf', '2017', 'mit Schwärzungen'),
    TresorVersion(_jfkHelsinki, '$_nara/2022/104-10004-10143%5Bc06932208%5D.pdf', '2022', 'mit Schwärzungen'),
    TresorVersion(_jfkHelsinki, '$_nara/2025/0318/104-10004-10143%20(C06932208).pdf', '2025', 'ohne Schwärzung'),
    TresorVersion(_jfkAusschnitt, '$_nara/104-10003-10041.pdf', '2017', 'mit Schwärzungen'),
    TresorVersion(_jfkAusschnitt, '$_nara/2022/104-10003-10041.pdf', '2022', 'mit Schwärzungen'),
    TresorVersion(_jfkAusschnitt, '$_nara/2025/0318/104-10003-10041.pdf', '2025', 'ohne Schwärzung'),
  ],
  personen: const [
    TresorPerson(id: 'kennedy', name: 'John F. Kennedy', rolle: 'Präsident der USA 1961 bis 1963', rolleHier: 'Opfer des Attentats'),
  ],
  sortierung: 3300,
);

final kennedyRede = TresorAkte(
  id: 'kennedy-rede-1961',
  welt: 'materie',
  rubrik: 'Reden im Original',
  art: 'video',
  titel: 'Kennedy: Der Präsident und die Presse (1961)',
  url: 'https://archive.org/details/youtube-D4IMewacE_A',
  medienUrl: 'https://archive.org/download/youtube-D4IMewacE_A/D4IMewacE_A.mp4',
  kurz: 'Rede vor den Zeitungsverlegern der USA am 27. April 1961, mit Originalton und mitlaufendem Text.',
  sprache: 'en',
  herkunft: 'Aufnahme der Rede, Text bei der Kennedy-Bibliothek',
  zeit: '27. April 1961',
  von: DateTime(1961, 4, 27),
  beleg: 'belegt',
  quellen: const [
    TresorQuelle('Text der Rede bei der Kennedy-Bibliothek', 'https://www.jfklibrary.org/archives/other-resources/john-f-kennedy-speeches/american-newspaper-publishers-association-19610427'),
  ],
  transkript: const [
    TresorAbschnitt(0.7, 'I want to talk about our common responsibilities in the face of a common danger.', 'Ich möchte über unsere gemeinsame Verantwortung angesichts einer gemeinsamen Gefahr sprechen.'),
    TresorAbschnitt(6.6, 'The events of recent weeks may have helped to illuminate that challenge for some; but the dimensions of its threat have loomed large on the horizon for many years.', 'Die Ereignisse der letzten Wochen haben diese Herausforderung manchen vielleicht deutlicher gemacht; doch das Ausmaß der Bedrohung zeichnet sich schon seit vielen Jahren groß am Horizont ab.'),
    TresorAbschnitt(18.8, 'Whatever our hopes may be for the future for reducing this threat or living with it there is no escaping either the gravity or the totality of its challenge to our survival and to our', 'Was immer wir für die Zukunft hoffen, ob wir diese Bedrohung verringern oder mit ihr leben: Es gibt kein Entkommen vor dem Ernst und der Reichweite dieser Herausforderung für unser Überleben und für unsere'),
    TresorAbschnitt(33.1, 'security a challenge that confronts us in unaccustomed ways in every sphere of human activity.', 'Sicherheit, einer Herausforderung, die uns auf ungewohnte Weise in jedem Bereich des menschlichen Handelns begegnet.'),
    TresorAbschnitt(42.1, 'This deadly challenge imposes upon our society two requirements of direct concern both to the press and to the President–two requirements that may seem almost contradictory in tone,', 'Diese tödliche Herausforderung stellt unsere Gesellschaft vor zwei Anforderungen, die Presse und Präsident unmittelbar betreffen, zwei Anforderungen, die im Ton fast widersprüchlich wirken mögen,'),
    TresorAbschnitt(56.4, 'but which must be reconciled and fulfilled if we are to meet this national peril.', 'die aber miteinander vereinbart und erfüllt werden müssen, wenn wir dieser nationalen Gefahr begegnen wollen.'),
    TresorAbschnitt(62.8, 'I refer, first, to the need for a far greater public information; and, second, to the need for far greater official secrecy.', 'Ich meine erstens die Notwendigkeit, die Öffentlichkeit weit besser zu informieren, und zweitens die Notwendigkeit weit größerer amtlicher Geheimhaltung.'),
    TresorAbschnitt(72.6, 'The very word "secrecy" is repugnant in a free and open society; and we are as a people inherently and historically opposed to secret societies, to secret oaths and to secret proceedings.', 'Schon das Wort „Geheimhaltung“ ist in einer freien und offenen Gesellschaft abstoßend; und wir sind als Volk von Natur aus und durch unsere Geschichte gegen geheime Gesellschaften, geheime Eide und geheime Verfahren.'),
    TresorAbschnitt(88.3, 'We decided long ago that the dangers of excessive and unwarranted concealment of pertinent facts far outweighed the dangers which are cited to justify it.', 'Wir haben vor langer Zeit entschieden, dass die Gefahren einer übermäßigen und ungerechtfertigten Verheimlichung wichtiger Tatsachen die Gefahren weit überwiegen, mit denen man sie rechtfertigt.'),
    TresorAbschnitt(101.0, 'Even today, there is little value in opposing the threat of a closed society by imitating its arbitrary restrictions.', 'Auch heute hat es wenig Wert, der Bedrohung durch eine geschlossene Gesellschaft entgegenzutreten, indem man ihre willkürlichen Beschränkungen nachahmt.'),
    TresorAbschnitt(110.2, 'Even today, there is little value in insuring the survival of our nation if our traditions do not survive with it.', 'Auch heute hat es wenig Wert, das Überleben unserer Nation zu sichern, wenn unsere Traditionen nicht mit ihr überleben.'),
    TresorAbschnitt(119.1, 'And there is very grave danger that an announced need for increased security will be seized upon by those anxious to expand its meaning to the very limits of official censorship', 'Und es besteht die sehr ernste Gefahr, dass ein verkündeter Bedarf an mehr Sicherheit von denen ausgenutzt wird, die seine Bedeutung bis an die äußersten Grenzen der amtlichen Zensur'),
    TresorAbschnitt(132.1, 'and concealment.', 'und der Verheimlichung ausdehnen wollen.'),
    TresorAbschnitt(134.1, 'That I do not intend to permit to the extent that it is in my control.', 'Das werde ich nicht zulassen, soweit es in meiner Macht steht.'),
    TresorAbschnitt(138.8, 'And no official of my Administration, whether his rank is high or low, civilian or military, should interpret my words here tonight as an excuse to censor the news, to stifle dissent,', 'Und kein Beamter meiner Regierung, ob von hohem oder niedrigem Rang, ob zivil oder militärisch, sollte meine Worte heute Abend als Vorwand verstehen, Nachrichten zu zensieren, abweichende Meinungen zu ersticken,'),
    TresorAbschnitt(152.2, 'to cover up our mistakes or to withhold from the press and the public the facts they deserve to know.', 'unsere Fehler zu vertuschen oder der Presse und der Öffentlichkeit Tatsachen vorzuenthalten, die sie wissen sollten.'),
    TresorAbschnitt(160.1, 'But I do  ask every publisher, every editor, and every newsman in the nation to reexamine his own standards, and to recognize the nature of', 'Aber ich bitte jeden Verleger, jeden Redakteur und jeden Journalisten im Land, die eigenen Maßstäbe neu zu prüfen und zu erkennen, von welcher Art'),
    TresorAbschnitt(176.7, 'our country\'s peril.', 'die Gefahr für unser Land ist.'),
    TresorAbschnitt(178.7, 'In time of war, the government and the press have customarily joined in an effort based largely on self-discipline, to prevent unauthorized disclosures to the enemy.', 'In Kriegszeiten haben sich Regierung und Presse gewöhnlich zusammengetan, weitgehend aus Selbstdisziplin, um zu verhindern, dass der Feind unerlaubt etwas erfährt.'),
    TresorAbschnitt(192.4, 'In time of "clear and present danger," the courts have held that even the privileged rights of the First Amendment must yield to the public\'s need for national security.', 'In Zeiten einer „klaren und gegenwärtigen Gefahr“ haben die Gerichte entschieden, dass selbst die besonderen Rechte des Ersten Verfassungszusatzes hinter dem Bedürfnis der Öffentlichkeit nach nationaler Sicherheit zurückstehen müssen.'),
    TresorAbschnitt(203.7, 'Today no war has been declared and however fierce the struggle may be, it may never be declared in the traditional fashion.', 'Heute ist kein Krieg erklärt, und so heftig der Kampf auch sein mag, vielleicht wird er nie auf die herkömmliche Weise erklärt.'),
    TresorAbschnitt(213.2, 'Our way of life is under attack.', 'Unsere Lebensweise wird angegriffen.'),
    TresorAbschnitt(216.9, 'Those who make themselves our enemy are advancing around the globe.', 'Die, die sich zu unserem Feind machen, rücken rund um den Globus vor.'),
    TresorAbschnitt(222.0, 'The survival of our friends is in danger.', 'Das Überleben unserer Freunde ist in Gefahr.'),
    TresorAbschnitt(225.3, 'And yet no war has been declared, no borders have been crossed by marching troops, no missiles have been fired.', 'Und doch wurde kein Krieg erklärt, keine marschierenden Truppen haben Grenzen überschritten, keine Raketen wurden abgefeuert.'),
    TresorAbschnitt(234.3, 'If the press is awaiting a declaration of war before it imposes the self-discipline of combat conditions, then I can only say that no war ever posed a greater threat to', 'Wenn die Presse auf eine Kriegserklärung wartet, bevor sie sich die Selbstdisziplin des Kampfes auferlegt, dann kann ich nur sagen: Kein Krieg war je eine größere Bedrohung für'),
    TresorAbschnitt(245.8, 'our security.', 'unsere Sicherheit.'),
    TresorAbschnitt(247.8, 'If you are awaiting a finding of "clear and present danger," then I can only say that the danger has never been more clear and its presence has never been more imminent.', 'Wenn Sie auf die Feststellung einer „klaren und gegenwärtigen Gefahr“ warten, dann kann ich nur sagen: Die Gefahr war nie klarer, und sie stand nie unmittelbarer bevor.'),
    TresorAbschnitt(258.7, 'It requires a change in outlook, a change in tactics, a change in missions by the government, by the people, by every businessman or labor leader, and by every newspaper.', 'Das verlangt ein anderes Denken, ein anderes Vorgehen, andere Aufgaben: von der Regierung, vom Volk, von jedem Unternehmer und Gewerkschaftsführer und von jeder Zeitung.'),
    TresorAbschnitt(272.0, 'For we are opposed around the world by a monolithic and ruthless conspiracy that relies primarily on covert means for expanding its sphere of influence on infiltration instead of invasion,', 'Denn uns steht auf der ganzen Welt eine geschlossene und rücksichtslose Verschwörung gegenüber, die sich vor allem auf verdeckte Mittel stützt, um ihren Einflussbereich auszuweiten: auf Unterwanderung statt Einmarsch,'),
  ],
  personen: const [
    TresorPerson(id: 'kennedy', name: 'John F. Kennedy', rolle: 'Präsident der USA 1961 bis 1963', rolleHier: 'Redner'),
  ],
  sortierung: 3400,
);

/// All sample entries with dates, plus the two new ones.
final tresorInteraktivAkten = <TresorAkte>[
  for (final a in tresorBeispiel)
    _daten[a.id] == null ? a : _mitDatum(a, DateTime.parse(_daten[a.id]!)),
  jfkAkte,
  kennedyRede,
];

const tresorBeispielPersonen = <TresorPerson>[
  TresorPerson(id: 'epstein', name: 'Jeffrey Epstein', rolle: 'Finanzier, verurteilter Sexualstraftäter'),
  TresorPerson(id: 'maxwell', name: 'Ghislaine Maxwell', rolle: 'Vertraute Epsteins, verurteilt'),
  TresorPerson(id: 'acosta', name: 'Alexander Acosta', rolle: 'US-Staatsanwalt in Südflorida 2005 bis 2009'),
  TresorPerson(id: 'jpmorgan', name: 'JPMorgan Chase', art: 'organisation', rolle: 'Bank'),
  TresorPerson(id: 'lemnitzer', name: 'Lyman Lemnitzer', rolle: 'Vorsitzender der US-Stabschefs 1960 bis 1962'),
  TresorPerson(id: 'mcnamara', name: 'Robert McNamara', rolle: 'US-Verteidigungsminister 1961 bis 1968'),
  TresorPerson(id: 'kennedy', name: 'John F. Kennedy', rolle: 'Präsident der USA 1961 bis 1963'),
];

const tresorBeispielVerbindungen = <TresorVerbindung>[
  TresorVerbindung('epstein', 'maxwell', 'Vertraute und Mittäterin', 'Urteil im Strafverfahren gegen Maxwell, New York 2021', 'https://www.justice.gov/epstein/doj-disclosures/court-records-united-states-v-maxwell-no-120-cr-00330-sdny-2020'),
  TresorVerbindung('acosta', 'epstein', 'Nichtverfolgungsabkommen 2007', 'Bericht der Berufsaufsicht des US-Justizministeriums 2020', 'https://www.justice.gov/opr/page/file/1336471/download'),
  TresorVerbindung('jpmorgan', 'epstein', 'Bankkunde 1998 bis 2013', 'Klage der US-Jungferninseln gegen JPMorgan, Vergleich 2023', 'https://www.justice.gov/epstein/doj-disclosures/court-records-government-united-states-virgin-islands-v-jpmorgan-chase-bank-na-no-122-cv-10904-sdny-2022'),
  TresorVerbindung('lemnitzer', 'mcnamara', 'Vorlage Northwoods an den Minister', 'Vorlage der Stabschefs vom 13. März 1962', 'https://nsarchive2.gwu.edu/news/20010430/northwoods.pdf'),
  TresorVerbindung('kennedy', 'mcnamara', 'Präsident und Verteidigungsminister', 'Vorlage Northwoods, an den Minister gerichtet', 'https://nsarchive2.gwu.edu/news/20010430/northwoods.pdf'),
];

const tresorBeispielFall = TresorFall(
  id: 'fall-northwoods',
  welt: 'materie',
  titel: 'Der Plan Northwoods',
  einleitung: '1962 legten die Stabschefs der USA dem Verteidigungsminister ein Papier vor. Was stand darin, und was wurde daraus?',
  schritte: [
    TresorFallSchritt('Wer unterschrieb die Vorlage?', ['J. Edgar Hoover', 'Lyman Lemnitzer, Vorsitzender der Stabschefs', 'Richard Helms'], 1, 'Lemnitzer unterschrieb für die Vereinigten Stabschefs.', 'northwoods-original'),
    TresorFallSchritt('Was schlug das Papier vor?', ['Vorgetäuschte Anschläge, die man Kuba anlasten wollte', 'Ein Friedensabkommen mit Kuba', 'Den Abzug der Truppen aus Europa'], 0, 'Genannt werden unter anderem ein gesprengtes Schiff in Guantanamo und inszenierte Anschläge in Miami.', 'northwoods-original'),
    TresorFallSchritt('Was wurde daraus?', ['Der Plan wurde 1963 ausgeführt', 'Die Regierung Kennedy lehnte ab, nichts davon geschah', 'Er wurde nie jemandem vorgelegt'], 1, 'Kennedy und McNamara lehnten ab. Lemnitzer verlor noch 1962 den Vorsitz und ging zur NATO.', 'northwoods-original'),
  ],
  loesung: 'Northwoods zeigt, dass die Militärführung 1962 Täuschungen der eigenen Bevölkerung plante. Bekannt wurde das Papier erst 1997, als die Prüfstelle für die JFK-Akten es freigab. Ausgeführt wurde es nie.',
  beleg: 'northwoods-original',
  punkte: 50,
  sortierung: 2,
);

const tresorBeispielFaelle = <TresorFall>[
  TresorFall(id: 'fall-epstein-abkommen', welt: 'materie', titel: 'Wie kam Epstein 2008 so mild davon?', einleitung: '', schritte: [TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'epstein-abkommen'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'epstein-abkommen'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'epstein-abkommen')], loesung: '', beleg: 'epstein-abkommen', punkte: 60, sortierung: 1),
  tresorBeispielFall,
  TresorFall(id: 'fall-mkultra', welt: 'energie', titel: 'Die Spur von MKUltra', einleitung: '', schritte: [TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'mkultra-rockefeller'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'mkultra-rockefeller'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'mkultra-rockefeller')], loesung: '', beleg: 'mkultra-rockefeller', punkte: 60, sortierung: 5),
  TresorFall(id: 'fall-sms', welt: 'vorhang', titel: 'Die verschwundenen SMS', einleitung: '', schritte: [TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'vdl-sms'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'vdl-sms'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'vdl-sms')], loesung: '', beleg: 'vdl-sms', punkte: 40, sortierung: 7),
  TresorFall(id: 'fall-majestic', welt: 'ursprung', titel: 'Echt oder gefälscht: Majestic 12', einleitung: '', schritte: [TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'majestic-12'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'majestic-12'), TresorFallSchritt('?', ['a', 'b', 'c'], 0, '', 'majestic-12')], loesung: '', beleg: 'majestic-12', punkte: 40, sortierung: 8),
];

const tresorBeispielBrett = TresorBrett(
  id: 'b1',
  titel: 'Wer wusste von Northwoods?',
  besitzer: 'ich',
  besitzerName: 'Ben',
  geteilt: true,
);

final tresorBeispielBretter = <TresorBrett>[
  tresorBeispielBrett,
  TresorBrett(id: 'b2', titel: 'Epstein und das Geld', besitzer: 'ich', besitzerName: 'Ben', geaendert: DateTime(2026, 12, 20)),
  TresorBrett(id: 'b3', titel: 'Die SMS der Kommission', besitzer: 'dora', besitzerName: 'Dora', geteilt: true, geaendert: DateTime(2026, 12, 19)),
];

const tresorBeispielZettel = <TresorZettel>[
  TresorZettel(id: 'z1', art: 'akte', ref: 'northwoods-original', x: 60, y: 60),
  TresorZettel(id: 'z2', art: 'person', ref: 'lemnitzer', x: 300, y: 40),
  TresorZettel(id: 'z3', art: 'person', ref: 'mcnamara', x: 300, y: 250),
  TresorZettel(id: 'z4', art: 'notiz', text: 'Freigegeben erst 1997 durch die Prüfstelle für die JFK-Akten. Warum so spät?', x: 60, y: 270),
  TresorZettel(id: 'z5', art: 'person', ref: 'kennedy', x: 180, y: 470),
];

const tresorBeispielFaeden = <TresorFaden>[
  TresorFaden('f1', 'z1', 'z2'),
  TresorFaden('f2', 'z2', 'z3'),
  TresorFaden('f3', 'z3', 'z5'),
  TresorFaden('f4', 'z1', 'z4'),
];

final tresorBeispielChat = <TresorNachricht>[
  TresorNachricht(1, 'dora', 'Dora', 'Hat jemand die Northwoods-Vorlage im Original gelesen? Seite 8 ist heftig.', 'northwoods-original', DateTime(2026, 12, 20, 18, 4)),
  TresorNachricht(2, 'dora', 'Dora', 'Da steht wirklich, man könnte ein Schiff in Guantanamo sprengen.', null, DateTime(2026, 12, 20, 18, 5)),
  TresorNachricht(3, 'ich', 'Ben', 'Ja. Wichtig ist aber auch: Kennedy und McNamara haben abgelehnt.', null, DateTime(2026, 12, 20, 18, 9)),
  TresorNachricht(4, 'clara', 'Clara', 'Ich hab die Schwärzungen der JFK-Akten verglichen, 2025 ist alles offen.', 'jfk-2025', DateTime(2026, 12, 20, 19, 30)),
];

const tresorBeispielFunde = <TresorFund>[
  TresorFund('northwoods-original', 'materie', 'Machenschaften', 'dokument', 'Operation Northwoods im Original',
      '… schlugen vor, ein Schiff in der Bucht von «Guantanamo» zu sprengen und Kuba die Schuld zu geben …'),
  TresorFund('folter-bericht', 'materie', 'Machenschaften', 'dokument', 'Der Folterbericht des US-Senats',
      '… Gefangene in «Guantanamo» und in geheimen Gefängnissen der CIA …'),
];

const tresorBeispielAnalyse = TresorAnalyse(
  '- Die Stabschefs schlugen 1962 vor, Anschläge vorzutäuschen und sie Kuba anzulasten.\n- Genannt werden ein gesprengtes Schiff in Guantanamo, falsche Flugzeugabstürze und Anschläge in Miami.\n- Ziel war ein Grund für einen Krieg gegen Kuba.',
  '- Das Papier ist vollständig freigegeben.\n- Offen bleibt, wie weit der Plan in der Regierung besprochen wurde.',
  '- Kennedy und McNamara lehnten den Plan ab.\n- Nichts davon wurde ausgeführt.',
);
