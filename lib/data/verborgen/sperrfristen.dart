// When files open: rules of law that repeat every year and single dates.
// Every entry names the page where the rule or the date stands.

import '../akten/akten_modell.dart';

class Sperrfrist {
  const Sperrfrist({
    required this.id,
    required this.titel,
    required this.text,
    required this.termin,
    required this.quelle,
    this.versatz = 0,
    this.nurJahr = false,
    this.erinnerbar = true,
  });

  final String id;

  /// `{jahr}` stands for the year of the term minus [versatz].
  final String titel;
  final String text;

  /// The next opening, seen from a day. Null once it is over.
  final DateTime? Function(DateTime jetzt) termin;
  final int versatz;

  /// Only the year is known.
  final bool nurJahr;
  final bool erinnerbar;
  final AktenQuelle quelle;

  String titelFuer(DateTime t) => _mit(titel, t);
  String textFuer(DateTime t) => _mit(text, t);

  String _mit(String s, DateTime t) =>
      s.replaceAll('{jahr}', '${t.year - versatz}');
}

DateTime _tag(DateTime d) => DateTime(d.year, d.month, d.day);

/// The next day of this kind, today included.
DateTime _jaehrlich(DateTime jetzt, int monat, int tag) {
  final heute = _tag(jetzt);
  final diesmal = DateTime(heute.year, monat, tag);
  return diesmal.isBefore(heute)
      ? DateTime(heute.year + 1, monat, tag)
      : diesmal;
}

DateTime? _einmal(DateTime jetzt, DateTime t) =>
    t.isBefore(_tag(jetzt)) ? null : t;

DateTime? _silvester(DateTime j) => _jaehrlich(j, 12, 31);
DateTime? _neujahr(DateTime j) => _jaehrlich(j, 1, 1);
DateTime? _king(DateTime j) => _einmal(j, DateTime(2027, 1, 31));
DateTime? _biden(DateTime j) => _einmal(j, DateTime(2030, 1, 20));
DateTime? _zensus(DateTime j) => _einmal(j, DateTime(2032, 4));
DateTime? _trump(DateTime j) => _einmal(j, DateTime(2033, 1, 20));
DateTime? _p26(DateTime j) => j.year > 2041 ? null : DateTime(2041);
DateTime? _krypta(DateTime j) => _einmal(j, DateTime(8113, 5, 28));

const sperrfristen = <Sperrfrist>[
  Sperrfrist(
    id: 'usa_25',
    titel: 'Geheimakten der USA aus dem Jahr {jahr}',
    text: 'Nach 25 Jahren verlieren geheime Akten der US-Regierung am 31. '
        'Dezember automatisch ihren Stempel. Die Behörden dürfen Ausnahmen '
        'verlangen, zum Beispiel um Quellen zu schützen.',
    termin: _silvester,
    versatz: 25,
    quelle: AktenQuelle('US-Nationalarchiv, Executive Order 13526',
        'https://www.archives.gov/isoo/policy-documents/cnsi-eo.html'),
  ),
  Sperrfrist(
    id: 'nobel',
    titel: 'Nobelpreis: wer {jahr} vorgeschlagen war',
    text: 'Vorschläge und Gutachten bleiben 50 Jahre unter Verschluss. Danach '
        'kann jeder nachsehen, wer fast gewonnen hätte und wer dagegen war.',
    termin: _neujahr,
    versatz: 51,
    quelle: AktenQuelle('Nobelpreis, Archiv der Vorschläge (englisch)',
        'https://www.nobelprize.org/nomination/archive/'),
  ),
  Sperrfrist(
    id: 'bundesarchiv',
    titel: 'Akten des Bundes aus dem Jahr {jahr}',
    text: 'Für Unterlagen im Bundesarchiv gilt eine Schutzfrist von 30 '
        'Jahren. Bei Akten über eine Person endet sie erst zehn Jahre nach '
        'deren Tod, bei geheimen Unterlagen nach 60 Jahren.',
    termin: _neujahr,
    versatz: 31,
    quelle: AktenQuelle('Bundesarchivgesetz, Paragraf 11',
        'https://www.gesetze-im-internet.de/barchg_2017/__11.html'),
  ),
  Sperrfrist(
    id: 'king',
    titel: 'Die Abhörbänder über Martin Luther King',
    text: 'Das FBI hörte King jahrelang ab. Ein Gericht ließ Bänder und '
        'Abschriften 1977 für 50 Jahre im Nationalarchiv wegschließen. Über '
        '230.000 Seiten Akten kamen schon am 21. Juli 2025 frei. Ob und wann '
        'auch die Aufnahmen öffentlich werden, ist offen.',
    termin: _king,
    quelle: AktenQuelle('US-Nationalarchiv, Akten zu Martin Luther King',
        'https://www.archives.gov/research/mlk'),
  ),
  Sperrfrist(
    id: 'biden',
    titel: 'Das Weiße Haus unter Joe Biden',
    text: 'Fünf Jahre nach dem Ende einer Amtszeit darf jeder die Papiere '
        'des Präsidenten anfordern. Manches bleibt bis zu zwölf Jahre '
        'gesperrt.',
    termin: _biden,
    quelle: AktenQuelle('US-Nationalarchiv, Presidential Records Act',
        'https://www.archives.gov/presidential-libraries/laws/1978-act.html'),
  ),
  Sperrfrist(
    id: 'zensus',
    titel: 'Die Volkszählung der USA von 1960',
    text: 'Die Bögen mit allen Namen bleiben 72 Jahre lang zu. Die Zählung '
        'von 1950 öffnete sich am 1. April 2022. Nach derselben Regel ist '
        '1960 im April 2032 an der Reihe. Der Tag ist so berechnet, noch '
        'nicht angekündigt.',
    termin: _zensus,
    quelle: AktenQuelle('US-Nationalarchiv, Volkszählungen',
        'https://www.archives.gov/research/census'),
  ),
  Sperrfrist(
    id: 'trump',
    titel: 'Letzte Sperren aus Trumps erster Amtszeit',
    text: 'Zwölf Jahre nach dem Ende der Amtszeit laufen die Sperren aus, die '
        'ein Präsident selbst verhängen darf, etwa für vertrauliche '
        'Ratschläge.',
    termin: _trump,
    quelle: AktenQuelle('US-Nationalarchiv, Presidential Records Act',
        'https://www.archives.gov/presidential-libraries/laws/1978-act.html'),
  ),
  Sperrfrist(
    id: 'p26',
    titel: 'Die Schweizer Geheimarmee P-26',
    text: 'Der Bericht des Richters Pierre Cornu untersucht, welche '
        'Verbindungen die geheime Truppe ins Ausland hatte. Eine geschwärzte '
        'Fassung gibt es seit April 2018. Der volle Text bleibt bis 2041 '
        'gesperrt.',
    termin: _p26,
    nurJahr: true,
    quelle: AktenQuelle('Schweizer Regierung, Mitteilung von 2018',
        'https://www.admin.ch/de/nsb?id=70559'),
  ),
  Sperrfrist(
    id: 'krypta',
    titel: 'Die Krypta der Zivilisation',
    text: 'Unter der Oglethorpe-Universität in Atlanta liegt seit 1940 ein '
        'versiegelter Raum mit Büchern, Filmen und Tonaufnahmen. Er soll erst '
        'nach mehr als 6.000 Jahren geöffnet werden.',
    termin: _krypta,
    erinnerbar: false,
    quelle: AktenQuelle(
        'Oglethorpe University (englisch)', 'https://crypt.oglethorpe.edu/'),
  ),
];

/// One entry with its next day.
class OffeneFrist {
  const OffeneFrist(this.frist, this.am);
  final Sperrfrist frist;
  final DateTime am;
}

/// What is still to come, the nearest first.
List<OffeneFrist> kommendeFristen(DateTime jetzt) {
  final liste = <OffeneFrist>[];
  for (final f in sperrfristen) {
    final t = f.termin(jetzt);
    if (t != null) liste.add(OffeneFrist(f, t));
  }
  return liste..sort((a, b) => a.am.compareTo(b.am));
}

const _monate = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', //
  'August', 'September', 'Oktober', 'November', 'Dezember',
];

String fristDatum(OffeneFrist f) => f.frist.nurJahr
    ? 'Im Jahr ${f.am.year}'
    : '${f.am.day}. ${_monate[f.am.month - 1]} ${f.am.year}';

/// How long it still takes, in words.
String fristDauer(OffeneFrist f, DateTime jetzt) {
  final tage = DateTime.utc(f.am.year, f.am.month, f.am.day)
      .difference(DateTime.utc(jetzt.year, jetzt.month, jetzt.day))
      .inDays;
  if (tage <= 0) return f.frist.nurJahr ? 'in diesem Jahr' : 'heute';
  if (tage == 1) return 'morgen';
  if (tage < 60) return 'in $tage Tagen';
  if (tage < 730) return 'in ${(tage / 30.44).round()} Monaten';
  return 'in ${(tage / 365.25).floor()} Jahren';
}
