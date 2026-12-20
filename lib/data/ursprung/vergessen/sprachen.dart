// Sterbende Sprachen: short excerpts to hear, number of speakers and one piece
// of knowledge. The excerpts are cut from recordings with a free licence.

class SterbendeSprache {
  const SterbendeSprache({
    required this.id,
    required this.name,
    required this.ort,
    required this.sprecher,
    required this.text,
    required this.tonText,
    required this.urheber,
    required this.lizenz,
    required this.tonQuelle,
    required this.wiki,
    required this.glottolog,
    this.wort = '',
    this.bedeutung = '',
  });

  final String id;
  final String name;
  final String ort;
  final String sprecher;

  /// A word of the language and its meaning. Empty when none is proven.
  final String wort;
  final String bedeutung;
  final String text;

  /// Who speaks in the recording.
  final String tonText;
  final String urheber;
  final String lizenz;
  final String tonQuelle;
  final String wiki;
  final String glottolog;

  /// File below pages_extra/.
  String get ton => 'sprachen/$id.mp3';
}

const sterbendeSprachen = <SterbendeSprache>[
  SterbendeSprache(
      id: 'tasmanisch',
      name: 'Tasmanisch',
      ort: 'Tasmanien',
      sprecher: 'Seit 1905 niemand mehr als Muttersprache',
      wort: 'palawa kani',
      bedeutung: 'So heißt die Sprache, die Nachfahren heute aus alten '
          'Wortlisten wieder aufbauen.',
      text: 'Fanny Cochrane Smith sang 1899 und 1903 in einen Trichter. Die '
          'Wachswalzen sind die einzigen Aufnahmen einer Sprache '
          'Tasmaniens. Es rauscht stark, und das gehört dazu.',
      tonText: 'Fanny Cochrane Smith singt',
      urheber: 'Fanny Cochrane Smith and Horace Watson',
      lizenz: 'gemeinfrei',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Fanny_Cochrane_Smith.oga',
      wiki: 'https://en.wikipedia.org/wiki/Tasmanian_languages',
      glottolog: 'https://glottolog.org/resource/languoid/id/tasm1247'),
  SterbendeSprache(
      id: 'ainu',
      name: 'Ainu',
      ort: 'Hokkaido, Japan',
      sprecher: 'Nur noch wenige haben es als Kind gehört',
      wort: 'yukar',
      bedeutung: 'Heldensagen, auswendig vorgetragen bei Festen, die Stunden '
          'oder Tage dauerten.',
      text: 'Ainu ist mit keiner bekannten Sprache verwandt. In den Schulen '
          'durften Ainu-Kinder nur Japanisch lernen. Heute lernen Jüngere '
          'es neu.',
      tonText: 'Teruyo spricht Ainu',
      urheber: 'Wikitongues',
      lizenz: 'CC BY 3.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:WIKITONGUES-_Teruyo_speaking_Ainu.webm',
      wiki: 'https://en.wikipedia.org/wiki/Ainu_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/ainu1240'),
  SterbendeSprache(
      id: 'kildinsamisch',
      name: 'Kildinsamisch',
      ort: 'Halbinsel Kola, Russland',
      sprecher: 'Rund 340 Menschen, Stand 2020',
      wort: '',
      bedeutung: '',
      text: 'Die Sprache der Rentierzüchter im äußersten Nordwesten '
          'Russlands. Viele Familien wurden umgesiedelt. Im Dorf Lowosero '
          'wird sie noch gesprochen.',
      tonText: 'Anna spricht Kildinsamisch',
      urheber: 'Wikitongues, Inc',
      lizenz: 'CC BY 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Anna_Speaking_Kildin_S%C3%A1mi_and_Russian.webm',
      wiki: 'https://en.wikipedia.org/wiki/Kildin_S%C3%A1mi',
      glottolog: 'https://glottolog.org/resource/languoid/id/kild1236'),
  SterbendeSprache(
      id: 'mandaeisch',
      name: 'Neumandäisch',
      ort: 'Ahwas im Iran und Sydney',
      sprecher: 'Vermutlich 100 bis 200 Menschen',
      wort: 'yardena',
      bedeutung:
          'Jordan. So heißt bei den Mandäern jedes Wasser, in dem getauft '
          'wird.',
      text: 'Die Mandäer gelten als letzte lebende Gemeinschaft aus der '
          'Welt der antiken Gnosis. Ihre Alltagssprache ist ein später '
          'Nachfahre des Aramäischen.',
      tonText: 'Hussam spricht Neumandäisch',
      urheber: 'Wikitongues, Inc',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Hussam_speaking_Mandaic.webm',
      wiki: 'https://en.wikipedia.org/wiki/Neo-Mandaic',
      glottolog: 'https://glottolog.org/resource/languoid/id/nucl1706'),
  SterbendeSprache(
      id: 'wymysorys',
      name: 'Wymysorys',
      ort: 'Wilamowice, Polen',
      sprecher: 'Rund 20 Muttersprachler, Stand 2017',
      wort: 'łiwa',
      bedeutung: 'Liebe. Und hymuł heißt Himmel. Hör hin, du wirst einiges '
          'verstehen.',
      text: 'Eine germanische Sprache in einer einzigen kleinen Stadt. Nach '
          'dem Zweiten Weltkrieg war sie bis 1956 verboten. Anfang der '
          '2000er Jahre begann der junge Tymoteusz Król, sie '
          'aufzuzeichnen und zu unterrichten.',
      tonText: 'Eine Sprecherin aus Wilamowice erzählt',
      urheber: 'Wikitongues',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:N%C3%BC%C5%9Ba_20090101_Wym_1.webm',
      wiki: 'https://en.wikipedia.org/wiki/Wymysorys_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/wymy1235'),
  SterbendeSprache(
      id: 'wepsisch',
      name: 'Wepsisch',
      ort: 'zwischen Ladoga- und Onegasee, Russland',
      sprecher: 'Je nach Zählung 1300 bis 3600 Menschen',
      wort: 'jogi',
      bedeutung: 'Fluss. Im Finnischen heißt er joki.',
      text: 'Der östlichste lebende Verwandte des Finnischen.',
      tonText: 'Eniisi und Lisika sprechen Wepsisch',
      urheber: 'Wikitongues',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Eniisi_Lisika_Vep.webm',
      wiki: 'https://en.wikipedia.org/wiki/Veps_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/veps1250'),
  SterbendeSprache(
      id: 'manx',
      name: 'Manx',
      ort: 'Isle of Man',
      sprecher: '2223 Menschen können es, Stand 2021',
      wort: 'Gailck',
      bedeutung: 'So nennt sich die Sprache selbst. Verwandt mit Gälisch.',
      text: 'Der Fischer Ned Maddrell war der letzte Muttersprachler. Er '
          'starb 1974. Forscher hatten ihn vorher aufgenommen. 2009 '
          'erklärte die UNESCO die Sprache für ausgestorben, obwohl '
          'Hunderte sie sprachen. Heute gibt es eine Grundschule auf '
          'Manx.',
      tonText: 'Owen spricht Manx',
      urheber: 'Wikitongues, Owen Williams',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:WIKITONGUES-_Owen_speaking_Manx.webm',
      wiki: 'https://en.wikipedia.org/wiki/Manx_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/manx1243'),
  SterbendeSprache(
      id: 'kornisch',
      name: 'Kornisch',
      ort: 'Cornwall, England',
      sprecher: '563 Menschen sprechen es fließend, Stand 2021',
      wort: 'gogow',
      bedeutung: 'Höhle. Vielleicht kommt daher fogou, der Name für '
          'unterirdische Steingänge aus der Eisenzeit, deren Zweck '
          'niemand kennt.',
      text: 'Im 18. und 19. Jahrhundert starb die Sprache aus. Um 1900 '
          'baute man sie aus alten Theaterstücken wieder auf. 2010 strich '
          'die UNESCO das Wort ausgestorben.',
      tonText: 'Elizabeth spricht Kornisch',
      urheber: 'Wikitongues',
      lizenz: 'CC BY 3.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:WIKITONGUES-_Elizabeth_speaking_Cornish.webm',
      wiki: 'https://en.wikipedia.org/wiki/Cornish_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/corn1251'),
  SterbendeSprache(
      id: 'boruca',
      name: 'Boruca',
      ort: 'Costa Rica',
      sprecher: 'Seit 2018 niemand mehr mit guten Kenntnissen',
      wort: 'morén',
      bedeutung: 'Gut. Die Antwort auf die Frage, wie es geht.',
      text: '1986 sprachen noch fünf Frauen fließend Boruca, dazu ein paar '
          'Dutzend Menschen ein wenig. Heute lernen Kinder einzelne '
          'Wörter in der Schule.',
      tonText: 'Jemand ohne Namen spricht Boruca',
      urheber: 'Wikitongues',
      lizenz: 'gemeinfrei',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Anonymous_speaking_Boruca.webm',
      wiki: 'https://en.wikipedia.org/wiki/Boruca_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/boru1252'),
  SterbendeSprache(
      id: 'mendriq',
      name: 'Mendriq',
      ort: 'Regenwald von Kelantan, Malaysia',
      sprecher: 'Rund 100 Menschen, Stand 2007',
      wort: '',
      bedeutung: '',
      text: 'Die Sprache einer kleinen Gemeinschaft im Regenwald. Aus der '
          'Nachbarschaft kennt man Erstaunliches: Das verwandte Jahai hat '
          'eigene Wörter für Gerüche, so wie wir für Farben.',
      tonText: 'Narita erzählt von sich und ihrem Dorf',
      urheber: 'Farouk Azim',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Narita_Mendriq_(no_sub).webm',
      wiki: 'https://en.wikipedia.org/wiki/Mendriq_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/minr1238'),
  SterbendeSprache(
      id: 'noongar',
      name: 'Noongar',
      ort: 'Südwesten Australiens',
      sprecher: 'Rund 440 Menschen, Stand 2016',
      wort: 'karrik',
      bedeutung:
          'Rauch. Danach heißen die Karrikine, Stoffe im Rauch, die Samen '
          'nach einem Buschfeuer keimen lassen.',
      text: 'Das Jahr hat sechs Jahreszeiten: Birak, Bunuru, Djeran, '
          'Makuru, Djilba und Kambarang. Auch das Quokka hat seinen Namen '
          'von hier.',
      tonText: 'Ingrid erzählt vom Dingo, ihrem Totem',
      urheber: 'Wikitongues',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Ingid_20190816_Eng%2BNys.webm',
      wiki: 'https://en.wikipedia.org/wiki/Noongar_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/nyun1247'),
  SterbendeSprache(
      id: 'juhuri',
      name: 'Juhuri',
      ort: 'Dagestan und Aserbaidschan, heute vor allem Israel',
      sprecher: 'Rund 30.000 Menschen',
      wort: '',
      bedeutung: '',
      text: 'Die Sprache der Bergjuden im Kaukasus. Sie ist mit dem '
          'Persischen verwandt und hat einen tiefen Kehllaut bewahrt, den '
          'man sonst aus dem Arabischen kennt. Keine Nachbarsprache hat '
          'ihn.',
      tonText: 'Vera Moiseyeva spricht Juhuri',
      urheber: 'Wikitongues',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Vera_Moiseyeva_Jdt-Rus-Eng.webm',
      wiki: 'https://en.wikipedia.org/wiki/Judeo-Tat',
      glottolog: 'https://glottolog.org/resource/languoid/id/jude1256'),
  SterbendeSprache(
      id: 'miyako',
      name: 'Miyako',
      ort: 'Miyako-Inseln, Japan',
      sprecher: 'Wie viele es können, weiß niemand genau',
      wort: 'pstu',
      bedeutung: 'Mensch. Und ksmu heißt Leber. Beide Wörter kommen fast ohne '
          'Vokal aus.',
      text: 'Auf den kleinen Inseln südlich von Okinawa spricht man anders '
          'als im übrigen Japan. Wer nur Japanisch kann, versteht nichts.',
      tonText: 'Hiroyuki spricht Miyako',
      urheber: 'Wikitongues, A. Douglas Callendar',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:WIKITONGUES-_Hiroyuki_speaking_Miyako.webm',
      wiki: 'https://en.wikipedia.org/wiki/Miyakoan_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/miya1259'),
  SterbendeSprache(
      id: 'lehali',
      name: 'Lehali',
      ort: 'Insel Ureparapara, Vanuatu',
      sprecher: 'Rund 200 Menschen, Stand 2010',
      wort: '',
      bedeutung: '',
      text: 'Statt links und rechts sagt man hier, ob etwas zum Meer oder '
          'zum Land hin liegt. Die Insel selbst ist der Kompass.',
      tonText: 'Anna spricht Lehali',
      urheber: 'Wikitongues, Sarah Doyle',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:WIKITONGUES-_Anna_speaking_Tehali.webm',
      wiki: 'https://en.wikipedia.org/wiki/Lehali_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/leha1243'),
  SterbendeSprache(
      id: 'cherokee',
      name: 'Cherokee',
      ort: 'North Carolina und Oklahoma, USA',
      sprecher: '1520 bis 2100 Menschen',
      wort: 'Ꮳ',
      bedeutung:
          'Das Zeichen tsa, der Anfang von Tsalagi, dem eigenen Namen der '
          'Sprache.',
      text: 'Sequoyah konnte nicht lesen und erfand um 1820 trotzdem eine '
          'Schrift mit 85 Zeichen, eines für jede Silbe. Schon 1825 '
          'konnten die meisten Cherokee sie lesen und schreiben.',
      tonText: 'Jerry Wolf spricht Cherokee',
      urheber: 'Spoken by Jerry Wolf; recorded and published by Wikitongues',
      lizenz: 'CC BY 3.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Wikitongues_Jerry_speaking_Cherokee.mp3',
      wiki: 'https://en.wikipedia.org/wiki/Cherokee_language',
      glottolog: 'https://glottolog.org/resource/languoid/id/cher1273'),
  SterbendeSprache(
      id: 'lishandidan',
      name: 'Lishan Didan',
      ort: 'früher Iran und Türkei, heute Israel',
      sprecher: 'Rund 4450 Menschen, Stand 2001',
      wort: 'lišān didān',
      bedeutung: 'Unsere Sprache. Es gibt dort zwei Wörter für unser. Dieses '
          'hier schließt den Zuhörer aus.',
      text: 'Neuaramäisch der Juden aus der Gegend um den Urmiasee. '
          'Aramäisch war einmal die Sprache, die fast der ganze Nahe '
          'Osten verstand.',
      tonText: 'Rahel Gadi spricht Lishan Didan',
      urheber: 'Interviewer: Samuel Miller Interviewee: Rahel Gadi',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Rahel_speaking_Jewish_Neo-Aramaic_(Lishan_Didan).webm',
      wiki: 'https://en.wikipedia.org/wiki/Lishan_Didan',
      glottolog: 'https://glottolog.org/resource/languoid/id/lish1246'),
  SterbendeSprache(
      id: 'ladino',
      name: 'Ladino',
      ort: 'Istanbul, Israel und viele andere Orte',
      sprecher: 'Rund 51.000 Menschen, Stand 2018',
      wort: 'Djudeo-Espanyol',
      bedeutung: 'Jüdisches Spanisch, einer von vielen Namen der Sprache.',
      text: '1492 vertrieb Spanien seine Juden. Sie nahmen ihr Altspanisch '
          'mit und sprachen es fünfhundert Jahre weiter. Die meisten '
          'Sprecher sind heute alt.',
      tonText: 'Isaac spricht Ladino',
      urheber: 'Wikitongues',
      lizenz: 'CC BY-SA 4.0',
      tonQuelle:
          'https://commons.wikimedia.org/wiki/File:Isaac_20210219_Lad.webm',
      wiki: 'https://en.wikipedia.org/wiki/Judaeo-Spanish',
      glottolog: 'https://glottolog.org/resource/languoid/id/ladi1251'),
];
