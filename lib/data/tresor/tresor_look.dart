// The Tresor as a place: which room belongs to a section, the entry of the
// week, the ranks and what a person has read. Pure functions, no screen.

import 'tresor_modell.dart';

/// Pictures of the Tresor. They are not bundled (a patch cannot add assets):
/// they live in pages_extra/tresor/ and are served by Cloudflare Pages.
String tresorBild(String name) => 'pages:tresor/$name.webp';

/// Words in the name of a section and the room they lead to, first hit wins.
const _raeume = <String, List<String>>{
  'epstein': ['epstein'],
  'leaks': ['leak', 'enthüllung'],
  'buecher': ['bücher', 'buch'],
  'medizin': [
    'medizin',
    'mkultra',
    'bewusstsein',
    'versuche',
    'gift',
    'erreger'
  ],
  'pharma': ['pharma', 'impf', 'arznei'],
  'forschung': ['forschung', 'tesla', 'patent', 'erfind'],
  'ufo': ['ufo', 'uap', 'außerird'],
  'schriften': ['schrift', 'alte texte', 'funde'],
  'logen': ['loge', 'freimaurer'],
  'kulte': ['zirkel', 'sekte', 'kult', 'netzwerk'],
  'nachrichten': ['sms', 'nachricht', 'absprache', 'chat'],
  'staat': ['staatsstreich', 'putsch', 'krieg', 'politik'],
  'attentate': ['attentat', 'mord', 'todesf', 'kennedy'],
  'geld': ['geld', 'bank', 'finanz', 'gold'],
  'ueberwachung': ['überwach', 'spionage', 'daten'],
  'kirche': ['kirche', 'vatikan', 'religion'],
  'deutschland': ['deutsch', 'stasi', 'bnd'],
  'ton': ['tonb', 'tonauf', 'film', 'aufnahme', 'video'],
  'geheimdienste': ['geheimdienst', 'geheimprogramm', 'cia', 'fbi', 'kgb'],
};

/// Every room there is a photo of.
List<String> get tresorRaeume => [..._raeume.keys, 'machenschaften'];

/// Room of a section; a section nobody planned for gets the reading desk.
String tresorRaum(String rubrik) {
  final r = rubrik.toLowerCase();
  for (final e in _raeume.entries) {
    if (e.value.any(r.contains)) return e.key;
  }
  return 'machenschaften';
}

String tresorRaumBild(String rubrik) =>
    tresorBild('raum_${tresorRaum(rubrik)}');

/// The entry of the week: the same for everybody, a new one every Monday.
/// Proven forgeries are not put on the front page. Null without entries.
TresorAkte? tresorAkteDerWoche(List<TresorAkte> alle, DateTime heute) {
  final wahl =
      alle.where((e) => e.beleg != 'widerlegt' && e.beleg != 'faelschung');
  if (wahl.isEmpty) return null;
  final sortiert = [...wahl]..sort((a, b) => a.id.compareTo(b.id));
  // 1 January 2024 was a Monday. UTC, so summer time never shifts the day.
  final tage = DateTime.utc(heute.year, heute.month, heute.day)
      .difference(DateTime.utc(2024))
      .inDays;
  // The step is a prime number: weeks jump between the sections.
  return sortiert[(tage ~/ 7) * 7919 % sortiert.length];
}

/// What the person has read and solved, counted by the server.
class TresorFortschritt {
  const TresorFortschritt(
      {this.gelesen = const {},
      this.geloest = const {},
      this.ermittelt = const {}});
  final Set<String> gelesen;
  final Set<String> geloest;

  /// Files the person investigated on her own.
  final Set<String> ermittelt;

  static Set<String> _ids(Object? v) =>
      {for (final e in v is List ? v : const []) '$e'};

  factory TresorFortschritt.aus(Object? v) => v is Map
      ? TresorFortschritt(
          gelesen: _ids(v['read']),
          geloest: _ids(v['solved']),
          ermittelt: _ids(v['investigated']))
      : const TresorFortschritt();

  /// A copy with more read, solved or investigated.
  TresorFortschritt mit(
          {Set<String> gelesen = const {},
          Set<String> geloest = const {},
          Set<String> ermittelt = const {}}) =>
      TresorFortschritt(
          gelesen: {...this.gelesen, ...gelesen},
          geloest: {...this.geloest, ...geloest},
          ermittelt: {...this.ermittelt, ...ermittelt});

  /// An own investigation counts like two entries, a solved case like three.
  int get punkte => gelesen.length + ermittelt.length * 2 + geloest.length * 3;
}

class TresorRang {
  const TresorRang(this.name, this.ab, this.satz);
  final String name;

  /// Points from which the rank holds.
  final int ab;
  final String satz;
}

const tresorRaenge = [
  TresorRang('Besucher', 0, 'Du stehst zum ersten Mal im Archiv.'),
  TresorRang('Leser', 3, 'Du hast die ersten Akten geöffnet.'),
  TresorRang('Archivar', 10, 'Du kennst dich zwischen den Regalen aus.'),
  TresorRang('Ermittler', 22, 'Du verbindest Akten und löst Fälle.'),
  TresorRang('Eingeweihter', 40, 'Kaum jemand hat so viel gelesen wie du.'),
  TresorRang('Hüter des Tresors', 60, 'Der höchste Rang. Der Tresor ist dein.'),
];

TresorRang tresorRangFuer(int punkte) => tresorRaenge
    .lastWhere((r) => punkte >= r.ab, orElse: () => tresorRaenge.first);

/// The rank after the one for [punkte], null at the top.
TresorRang? tresorNaechsterRang(int punkte) {
  for (final r in tresorRaenge) {
    if (r.ab > punkte) return r;
  }
  return null;
}

/// Share of the way from the current rank to the next, 1 at the top.
double tresorRangAnteil(int punkte) {
  final n = tresorNaechsterRang(punkte);
  if (n == null) return 1;
  final ab = tresorRangFuer(punkte).ab;
  return (punkte - ab) / (n.ab - ab);
}

/// One heading with its text inside the folder.
class TresorKapitel {
  const TresorKapitel(this.titel, this.text);
  final String titel;
  final String text;
}

/// What stands on the pages of „Ganze Geschichte“: the story, what the files
/// show and always the other side.
List<TresorKapitel> tresorKapitel(TresorAkte e) => [
      if (e.geschichte.trim().isNotEmpty)
        TresorKapitel('Die ganze Geschichte', e.geschichte.trim()),
      if (e.analyse.trim().isNotEmpty)
        TresorKapitel('Was die Akten zeigen', e.analyse.trim()),
      if (e.gegen.trim().isNotEmpty)
        TresorKapitel('Die andere Seite', e.gegen.trim()),
    ];

/// Line under the name on the start page.
String tresorKachelSatz(TresorStatus? s) {
  if (s == null || s.fehler) return 'Exklusiv: die tiefsten Akten';
  if (s.darf) return 'Epstein-Akten, Leaks, verbotene Bücher';
  return s.anfrage == 'offen'
      ? 'Zugang angefragt'
      : 'Exklusiv. Zugang anfragen';
}
