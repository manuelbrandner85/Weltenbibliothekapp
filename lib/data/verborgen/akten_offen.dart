// The same page in two releases: first blacked out, later open. The pictures
// are aligned, so that a slider can lay one over the other.

import '../akten/akten_modell.dart';

class SchwaerzungsPaar {
  const SchwaerzungsPaar({
    required this.id,
    required this.titel,
    required this.behoerde,
    required this.breite,
    required this.hoehe,
    required this.altText,
    required this.neuText,
    required this.worum,
    required this.unterschied,
    required this.quelle,
  });

  final String id;
  final String titel;
  final String behoerde;
  final int breite;
  final int hoehe;

  /// Short labels of the two releases.
  final String altText;
  final String neuText;
  final String worum;

  /// What the open version shows.
  final String unterschied;
  final AktenQuelle quelle;

  String get alt => 'verborgen/schwaerzung/${id}_alt.webp';
  String get neu => 'verborgen/schwaerzung/${id}_neu.webp';
}

const _jfk = 'https://www.archives.gov/files/research/jfk/releases/2025/0318';
const _nsa90 = 'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB90/';

const schwaerzungsPaare = <SchwaerzungsPaar>[
  SchwaerzungsPaar(
    id: 'schlesinger',
    titel: 'Wie viele Diplomaten waren Spione?',
    behoerde: 'Berater des Präsidenten, 30.6.1961',
    breite: 1000,
    hoehe: 1317,
    altText: '2018, geschwärzt',
    neuText: '2025, offen',
    worum: 'Arthur Schlesinger warnte Präsident Kennedy in einem langen Papier '
        'vor der Macht der CIA. Eine Seite davon blieb bis 2025 zum großen '
        'Teil schwarz.',
    unterschied: 'Verborgen waren Zahlen. Am Tag von Kennedys Amtseinführung '
        'gehörten 47 Prozent der politischen Mitarbeiter in den '
        'US-Botschaften zur CIA. In Paris waren es 128 Leute, sie belegten das '
        'oberste Stockwerk. In Wien kamen 16 von 20 vom Geheimdienst, in Chile '
        '11 von 13.',
    quelle: AktenQuelle('US-Nationalarchiv, Akte 176-10030-10422, Seite 9',
        '$_jfk/176-10030-10422.pdf'),
  ),
  SchwaerzungsPaar(
    id: 'iran',
    titel: 'Der Umsturz im Iran',
    behoerde: 'CIA, interne Geschichte „The Battle for Iran“',
    breite: 1000,
    hoehe: 1295,
    altText: '1981, geschwärzt',
    neuText: '2013 veröffentlicht',
    worum: '1953 stürzte eine verdeckte Operation den iranischen Premier '
        'Mossadegh. Jahrzehntelang bestätigte die CIA ihre Rolle nicht.',
    unterschied: 'Auf der ersten Seite fehlte der ganze Einstieg. Offen steht '
        'dort, worum es geht: wie Diplomaten und Geheimdienste der USA mit '
        'Iranern zusammenarbeiteten, die dem Schah treu waren. Auch in der '
        'neuen Fassung bleiben kleine Lücken.',
    quelle: AktenQuelle('National Security Archive, Briefing Book 435',
        'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB435/'),
  ),
  SchwaerzungsPaar(
    id: 'kubafluege',
    titel: 'Gerüchte über eine Seuche',
    behoerde: 'US-Regierung, Arbeitspapier zu Kuba',
    breite: 1000,
    hoehe: 1308,
    altText: '2018, geschwärzt',
    neuText: '2025, offen',
    worum: 'Anfang der 1960er-Jahre suchte Washington nach Wegen, Kuba zu '
        'isolieren. Dazu gehörten die Flüge der kubanischen Fluglinie Cubana.',
    unterschied: 'Offen steht jetzt, wer handelte: die Stationen der CIA in '
        'Rio und Mexiko-Stadt. Sie behinderten die Flüge und schoben '
        'Zeitungsberichte über Maul- und Klauenseuche und Pocken auf Kuba an.',
    quelle: AktenQuelle('US-Nationalarchiv, Akte 198-10004-10207, Seite 20',
        '$_jfk/198-10004-10207.pdf'),
  ),
  SchwaerzungsPaar(
    id: 'aufklaerung',
    titel: 'Die Bitte der Briten',
    behoerde: 'Special Group, Protokoll vom 27.6.1963',
    breite: 1000,
    hoehe: 1280,
    altText: '2018, geschwärzt',
    neuText: '2025, offen',
    worum: 'Die Special Group war der kleine Kreis im Weißen Haus, der '
        'geheime Operationen genehmigte.',
    unterschied: 'Ein ganzer Absatz fehlte. Die Briten hatten vorgeschlagen, '
        'die Aufklärungsflüge auszusetzen, solange die Unterhändler Harriman '
        'und Hailsham in Moskau sind. Die Runde lehnte ab.',
    quelle: AktenQuelle('US-Nationalarchiv, Akte 104-10306-10024, Seite 37',
        '$_jfk/104-10306-10024.pdf'),
  ),
  SchwaerzungsPaar(
    id: 'stationen',
    titel: 'Die Liste der Außenstellen',
    behoerde: 'CIA, Verzeichnis interner Geschichten',
    breite: 1000,
    hoehe: 1300,
    altText: '2018, geschwärzt',
    neuText: '2025, offen',
    worum: 'Die CIA schrieb für sich selbst die Geschichte ihrer '
        'Außenstellen auf. Das Verzeichnis dieser Bände war unleserlich '
        'gemacht.',
    unterschied: 'Jetzt stehen die Orte da, unter anderem Helsinki, Madrid, '
        'Ottawa, Lissabon und Den Haag. Dass es dort CIA-Stationen gab, hatte '
        'die Behörde so lange nicht bestätigt.',
    quelle: AktenQuelle('US-Nationalarchiv, Akte 104-10332-10023, Seite 195',
        '$_jfk/104-10332-10023.pdf'),
  ),
  SchwaerzungsPaar(
    id: 'weihnachtsmann',
    titel: 'Der Scherz mit dem Weihnachtsmann',
    behoerde: 'CIA, Wochenbericht zum Terrorismus, 17.12.1974',
    breite: 1000,
    hoehe: 1298,
    altText: '1999, geschwärzt',
    neuText: '1997, offen',
    worum: 'Hier war die offene Fassung zuerst da. Die Ford-Bibliothek gab '
        'die Seite 1997 frei, die CIA schwärzte sie zwei Jahre später.',
    unterschied: 'Geschwärzt wurde ein Witz. Eine „Gruppe des Märtyrers '
        'Ebenezer Scrooge“ wolle den Kurierflug der Regierung des Nordpols '
        'sabotieren. Premierminister und Chefkurier S. Claus sei gewarnt.',
    quelle: AktenQuelle('National Security Archive, Briefing Book 90', _nsa90),
  ),
  SchwaerzungsPaar(
    id: 'elsalvador',
    titel: 'Todesschwadronen in El Salvador',
    behoerde: 'CIA, 20.1.1984',
    breite: 1000,
    hoehe: 1298,
    altText: '1987, geschwärzt',
    neuText: '1993, offen',
    worum: 'Der Reporter Raymond Bonner bekam 1987 diese Fassung. Sechs Jahre '
        'später erhielt die Wahrheitskommission der UNO die offene.',
    unterschied: 'Verborgen war das Urteil der CIA über den Verbündeten: Die '
        'Regierung sei gegen die Mörder kaum vorangekommen. Was sie tat, '
        'sollte fast nur Washington besänftigen.',
    quelle: AktenQuelle('National Security Archive, Briefing Book 90', _nsa90),
  ),
  SchwaerzungsPaar(
    id: 'email',
    titel: 'Ein Prüfer, zwei Meinungen',
    behoerde: 'Weißes Haus, E-Mail vom 21.1.1987 an Colin Powell',
    breite: 1000,
    hoehe: 1298,
    altText: 'Juni 1994, erste Prüfung',
    neuText: 'Juni 1994, zweite Prüfung',
    worum: 'Dieselbe E-Mail über Iran und Irak lag demselben Prüfer im selben '
        'Monat zweimal vor.',
    unterschied: 'Er schwärzte jedes Mal fast genau das, was er beim anderen '
        'Mal offen ließ. Legt man beide Seiten übereinander, liest man fast '
        'alles. Nach einem Hinweis wurde die Mail ganz freigegeben.',
    quelle: AktenQuelle('National Security Archive, Briefing Book 90', _nsa90),
  ),
];
