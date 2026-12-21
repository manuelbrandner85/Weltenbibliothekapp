// The investigation notebook: passages marked in a file, with a colour and a
// note. Plain data and the rules for placing marks in a text; the screens and
// the service build on it.

String _s(Object? v) => v == null ? '' : '$v';

int _i(Object? v) => v is num ? v.toInt() : int.tryParse(_s(v)) ?? 0;

/// Colours of the marker pen, in the order they are offered.
const tresorMarkFarben = <String, String>{
  'gelb': 'Gelb',
  'gruen': 'Grün',
  'rosa': 'Rosa',
  'blau': 'Blau',
};

/// ARGB of each colour, see-through so the ink stays readable on paper.
const tresorMarkFarbWerte = <String, int>{
  'gelb': 0x8CF2C94C,
  'gruen': 0x7A7BC67E,
  'rosa': 0x7AF08DA9,
  'blau': 0x7A7FB3E6,
};

/// Where a mark sits. Kinds: `kurz:<heading>` (short version),
/// `kapitel:<chapter>` (whole story) and `stueck:<exhibit id>`.
String tresorOrtKurz(String titel) => 'kurz:$titel';
String tresorOrtKapitel(String titel) => 'kapitel:$titel';
String tresorOrtStueck(String id) => 'stueck:$id';

/// One marked passage.
class TresorMarke {
  const TresorMarke({
    required this.id,
    required this.akteId,
    required this.ort,
    required this.start,
    required this.ende,
    required this.zitat,
    this.akteTitel = '',
    this.ortTitel = '',
    this.farbe = 'gelb',
    this.notiz = '',
    this.geaendert,
  });

  final String id;
  final String akteId;
  final String akteTitel;
  final String ort;

  /// Readable name of the place, for example "Ganze Geschichte · Der Plan".
  final String ortTitel;

  /// Position in the text of the place, [start] inclusive, [ende] exclusive.
  final int start;
  final int ende;

  /// The marked words themselves, so the mark is found again when the text
  /// around it changes.
  final String zitat;
  final String farbe;
  final String notiz;
  final DateTime? geaendert;

  bool get hatNotiz => notiz.trim().isNotEmpty;

  String get ortArt => ort.split(':').first;

  /// The part after the kind: heading, chapter or exhibit id.
  String get ortName {
    final i = ort.indexOf(':');
    return i < 0 ? '' : ort.substring(i + 1);
  }

  TresorMarke mit({String? farbe, String? notiz, DateTime? geaendert}) =>
      TresorMarke(
        id: id,
        akteId: akteId,
        akteTitel: akteTitel,
        ort: ort,
        ortTitel: ortTitel,
        start: start,
        ende: ende,
        zitat: zitat,
        farbe: farbe ?? this.farbe,
        notiz: notiz ?? this.notiz,
        geaendert: geaendert ?? this.geaendert,
      );

  /// Row for the table tresor_marks. The owner is set by the database.
  Map<String, Object?> zeile() => {
        'id': id,
        'entry_id': akteId,
        'entry_title': _kurz(akteTitel, 300),
        'place': _kurz(ort, 200),
        'place_title': _kurz(ortTitel, 300),
        'start_pos': start,
        'end_pos': ende,
        'quote': _kurz(zitat, 5000),
        'color': tresorMarkFarben.containsKey(farbe) ? farbe : 'gelb',
        'note': _kurz(notiz, 4000),
      };

  /// For the copy on the phone.
  Map<String, Object?> json() => {
        ...zeile(),
        'updated_at': geaendert?.toIso8601String(),
      };

  factory TresorMarke.aus(Map m) {
    final farbe = _s(m['color']);
    return TresorMarke(
      id: _s(m['id']),
      akteId: _s(m['entry_id']),
      akteTitel: _s(m['entry_title']),
      ort: _s(m['place']),
      ortTitel: _s(m['place_title']),
      start: _i(m['start_pos']),
      ende: _i(m['end_pos']),
      zitat: _s(m['quote']),
      farbe: tresorMarkFarben.containsKey(farbe) ? farbe : 'gelb',
      notiz: _s(m['note']),
      geaendert: DateTime.tryParse(_s(m['updated_at'])),
    );
  }

  /// False for rows the table would refuse.
  bool get gueltig =>
      id.isNotEmpty &&
      akteId.isNotEmpty &&
      ort.isNotEmpty &&
      start >= 0 &&
      ende > start &&
      ende - start <= 5000 &&
      zitat.trim().isNotEmpty;
}

String _kurz(String s, int n) => s.length <= n ? s : s.substring(0, n);

/// Where [m] stands in [text] today: its old place when the words are still
/// there, otherwise the occurrence of the same words closest to it. Null
/// when the words are gone.
int? tresorMarkeStelle(String text, TresorMarke m) {
  if (m.zitat.isEmpty) return null;
  if (m.start >= 0 &&
      m.ende <= text.length &&
      text.substring(m.start, m.ende) == m.zitat) {
    return m.start;
  }
  int? beste;
  var i = text.indexOf(m.zitat);
  while (i >= 0) {
    if (beste == null || (i - m.start).abs() < (beste - m.start).abs()) {
      beste = i;
    }
    i = text.indexOf(m.zitat, i + 1);
  }
  return beste;
}

/// A run of text, marked or not.
class TresorTextLauf {
  const TresorTextLauf(this.text, this.start, [this.marke]);
  final String text;

  /// Position of the run inside the piece that is shown.
  final int start;
  final TresorMarke? marke;
}

/// Cuts the piece [stueck] into runs. [stueck] stands at [versatz] inside
/// [quelle], the text the positions of [marken] refer to. Where marks
/// overlap, the one changed last lies on top.
List<TresorTextLauf> tresorTextLaeufe(
    String stueck, List<TresorMarke> marken,
    {String? quelle, int versatz = 0}) {
  final ganz = quelle ?? stueck;
  if (stueck.isEmpty) return const [];
  final oben = List<TresorMarke?>.filled(stueck.length, null);
  final reihe = [...marken]..sort((a, b) {
      final x = a.geaendert, y = b.geaendert;
      if (x == null || y == null) return 0;
      return x.compareTo(y);
    });
  for (final m in reihe) {
    final at = tresorMarkeStelle(ganz, m);
    if (at == null) continue;
    final von = (at - versatz).clamp(0, stueck.length);
    final bis = (at + m.zitat.length - versatz).clamp(0, stueck.length);
    for (var i = von; i < bis; i++) {
      oben[i] = m;
    }
  }
  final laeufe = <TresorTextLauf>[];
  var anfang = 0;
  for (var i = 1; i <= stueck.length; i++) {
    if (i == stueck.length || oben[i] != oben[anfang]) {
      laeufe.add(TresorTextLauf(
          stueck.substring(anfang, i), anfang, oben[anfang]));
      anfang = i;
    }
  }
  return laeufe;
}

/// The mark under position [stelle] of the piece shown, or null.
TresorMarke? tresorMarkeBei(List<TresorTextLauf> laeufe, int stelle) {
  for (final l in laeufe) {
    if (stelle >= l.start && stelle < l.start + l.text.length) return l.marke;
  }
  return null;
}

/// Brings the copy on the phone and the rows of the server together.
/// [offen] were changed on the phone and not yet sent: the phone wins.
/// [weg] were deleted on the phone and not yet on the server.
List<TresorMarke> tresorHeftMischen(List<TresorMarke> lokal,
    List<TresorMarke> fern, Set<String> offen, Set<String> weg) {
  final aus = <String, TresorMarke>{
    for (final m in fern)
      if (!weg.contains(m.id)) m.id: m,
  };
  for (final m in lokal) {
    if (offen.contains(m.id)) aus[m.id] = m;
  }
  return aus.values.toList();
}

/// Marks of one file, in reading order.
class TresorHeftGruppe {
  const TresorHeftGruppe(this.akteId, this.titel, this.marken);
  final String akteId;
  final String titel;
  final List<TresorMarke> marken;
}

int _ortRang(String art) => switch (art) {
      'kurz' => 0,
      'kapitel' => 1,
      _ => 2,
    };

/// Groups by file, files by title; inside a file short version first, then
/// chapters, then exhibits, each by position. [titel] gives the current name
/// of a file where it is known.
List<TresorHeftGruppe> tresorHeftGruppen(List<TresorMarke> marken,
    {Map<String, String> titel = const {}}) {
  final nach = <String, List<TresorMarke>>{};
  for (final m in marken) {
    nach.putIfAbsent(m.akteId, () => []).add(m);
  }
  final gruppen = [
    for (final e in nach.entries)
      TresorHeftGruppe(
        e.key,
        titel[e.key] ??
            e.value
                .map((m) => m.akteTitel)
                .firstWhere((t) => t.isNotEmpty, orElse: () => e.key),
        e.value
          ..sort((a, b) {
            final r = _ortRang(a.ortArt).compareTo(_ortRang(b.ortArt));
            if (r != 0) return r;
            final o = a.ort.compareTo(b.ort);
            return o != 0 ? o : a.start.compareTo(b.start);
          }),
      ),
  ]..sort((a, b) => a.titel.toLowerCase().compareTo(b.titel.toLowerCase()));
  return gruppen;
}

/// One line of the export.
class TresorHeftZeile {
  const TresorHeftZeile(this.ort, this.zitat, this.farbe, this.notiz);
  final String ort;
  final String zitat;
  final String farbe;
  final String notiz;
}

/// The notebook as plain lines; the PDF and the tests use the same content.
List<MapEntry<String, List<TresorHeftZeile>>> tresorHeftExport(
        List<TresorMarke> marken,
        {Map<String, String> titel = const {}}) =>
    [
      for (final g in tresorHeftGruppen(marken, titel: titel))
        MapEntry(g.titel, [
          for (final m in g.marken)
            TresorHeftZeile(m.ortTitel, m.zitat,
                tresorMarkFarben[m.farbe] ?? m.farbe, m.notiz.trim()),
        ]),
    ];

/// A new id for a mark (random UUID version 4).
String tresorNeueId(int Function(int max) zufall) {
  final b = List<int>.generate(16, (_) => zufall(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}
