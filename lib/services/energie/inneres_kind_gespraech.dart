// Written dialogues with branching questions and letters to the younger
// self. Everything stays on this phone.

import 'fruehere_leben_ablage.dart';
import 'fruehere_leben_reise.dart';

class DialogFrage {
  const DialogFrage(
    this.id,
    this.text, {
    this.tipp = '',
    this.wahl = const [],
    this.weiter,
    this.ende = false,
  });

  final String id;
  final String text;

  /// Help for those who do not know what to write.
  final String tipp;

  /// Buttons that decide how it goes on. Empty: an answer in own words.
  final List<ReiseWahl> wahl;

  /// Next question, without it the following one in the list.
  final String? weiter;
  final bool ende;
}

class Sitzung {
  const Sitzung({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.fragen,
    required this.bedeutet,
    required this.heute,
    this.schatten = false,
    this.schwer = false,
  });

  final String id;
  final String titel;
  final String kurz;
  final List<DialogFrage> fragen;

  /// "Das heißt für dich" and "Das kannst du heute tun".
  final String bedeutet;
  final String heute;

  /// Work with the shadow instead of the inner child.
  final bool schatten;

  /// Touches grief, fear or loneliness: shows where to find somebody.
  final bool schwer;

  DialogFrage frage(String id) => fragen.firstWhere((f) => f.id == id);

  DialogFrage? nach(DialogFrage f) {
    if (f.ende) return null;
    final ziel = f.weiter;
    if (ziel != null) return frage(ziel);
    final i = fragen.indexOf(f) + 1;
    return i < fragen.length ? fragen[i] : null;
  }
}

class DialogAntwort {
  const DialogAntwort(this.id, this.frage, this.antwort);

  /// Id of the question.
  final String id;

  /// The question as it was asked, so that old dialogues stay readable.
  final String frage;
  final String antwort;

  Map<String, dynamic> toJson() => {'id': id, 'f': frage, 'a': antwort};

  static DialogAntwort fromJson(Map<String, dynamic> j) => DialogAntwort(
      j['id'] as String, j['f'] as String, j['a'] as String? ?? '');
}

/// A dialogue, finished or still open.
class Gespraech extends Eintrag {
  const Gespraech({
    required this.id,
    required this.am,
    required this.sitzung,
    required this.antworten,
    this.bei,
  });

  @override
  final String id;
  final DateTime am;
  final String sitzung;
  final List<DialogAntwort> antworten;

  /// Question that is open, null once finished.
  final String? bei;

  bool get fertig => bei == null;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'sitzung': sitzung,
        'antworten': [for (final a in antworten) a.toJson()],
        'bei': bei,
      };

  static Gespraech fromJson(Map<String, dynamic> j) => Gespraech(
        id: j['id'] as String,
        am: DateTime.parse(j['am'] as String).toLocal(),
        sitzung: j['sitzung'] as String,
        antworten: [
          for (final a in j['antworten'] as List? ?? const [])
            DialogAntwort.fromJson(Map<String, dynamic>.from(a as Map)),
        ],
        bei: j['bei'] as String?,
      );
}

/// Leads through a session. Knows nothing about screens.
class DialogLauf {
  DialogLauf(this.sitzung) : _jetzt = sitzung.fragen.first;

  /// Goes on with an open dialogue. If one of its questions no longer
  /// exists, the session starts again.
  factory DialogLauf.aus(Sitzung sitzung, Gespraech g) {
    final lauf = DialogLauf(sitzung);
    final ids = {for (final f in sitzung.fragen) f.id};
    final bei = g.bei;
    if (bei == null ||
        !ids.contains(bei) ||
        !g.antworten.every((a) => ids.contains(a.id))) {
      return lauf;
    }
    lauf._antworten.addAll(g.antworten);
    lauf._jetzt = sitzung.frage(bei);
    return lauf;
  }

  final Sitzung sitzung;
  DialogFrage? _jetzt;
  final List<DialogAntwort> _antworten = [];

  /// Open question, null at the end.
  DialogFrage? get jetzt => _jetzt;
  bool get fertig => _jetzt == null;
  bool get kannZurueck => _antworten.isNotEmpty;
  List<DialogAntwort> get antworten => List.unmodifiable(_antworten);

  void antworte(String text) {
    final f = _jetzt;
    if (f == null || f.wahl.isNotEmpty) return;
    _antworten.add(DialogAntwort(f.id, f.text, text.trim()));
    _jetzt = sitzung.nach(f);
  }

  void waehle(ReiseWahl w) {
    final f = _jetzt;
    if (f == null || !f.wahl.contains(w)) return;
    _antworten.add(DialogAntwort(f.id, f.text, w.text));
    _jetzt = sitzung.frage(w.ziel);
  }

  /// Opens the last question again and returns what stood there.
  String zurueck() {
    if (_antworten.isEmpty) return '';
    final a = _antworten.removeLast();
    _jetzt = sitzung.frage(a.id);
    return a.antwort;
  }
}

/// A letter to the younger self and what that child might write back.
class KindBrief extends Eintrag {
  const KindBrief({
    required this.id,
    required this.am,
    required this.alter,
    required this.text,
    this.antwort = '',
  });

  @override
  final String id;
  final DateTime am;

  /// Age of the child it is written to.
  final int alter;
  final String text;
  final String antwort;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'alter': alter,
        'text': text,
        'antwort': antwort,
      };

  static KindBrief fromJson(Map<String, dynamic> j) => KindBrief(
        id: j['id'] as String,
        am: DateTime.parse(j['am'] as String).toLocal(),
        alter: j['alter'] as int,
        text: j['text'] as String,
        antwort: j['antwort'] as String? ?? '',
      );
}

const gespraecheAblage =
    Ablage<Gespraech>('inneres_kind_gespraeche_v1', Gespraech.fromJson);
const briefeAblage =
    Ablage<KindBrief>('inneres_kind_briefe_v1', KindBrief.fromJson);
