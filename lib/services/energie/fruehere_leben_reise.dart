// A guided journey: spoken steps with silence in between and choices on the
// way. Also used for meeting a spirit guide.

import '../../widgets/wb/wb_ambient.dart';
import 'einschlafreisen_stimme.dart';

class ReiseWahl {
  const ReiseWahl(this.text, this.ziel);

  /// What stands on the button.
  final String text;

  /// Id of the step it leads to.
  final String ziel;
}

class ReiseSchritt {
  const ReiseSchritt(
    this.id,
    this.text, {
    this.pause = 12,
    this.weiter,
    this.wahl = const [],
    this.ende = false,
  });

  final String id;
  final String text;

  /// Seconds of silence after the text.
  final int pause;

  /// Next step. Without it the following one in the list.
  final String? weiter;

  /// Waits for one of these. Empty: goes on by itself.
  final List<ReiseWahl> wahl;

  /// Last step of the journey.
  final bool ende;
}

class Reise {
  const Reise({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.bild,
    required this.bildText,
    required this.schritte,
    required this.rueckweg,
    this.klang = WBSound.stille,
  });

  final String id;
  final String titel;
  final String kurz;

  /// Picture below pages_extra/ and what it shows.
  final String bild;
  final String bildText;
  final List<ReiseSchritt> schritte;

  /// Id of the step with which the way back begins.
  final String rueckweg;

  /// Background sound that fits. Can be changed before the start.
  final WBSound klang;

  int _platz(String id) => schritte.indexWhere((s) => s.id == id);

  ReiseSchritt schritt(String id) => schritte[_platz(id)];

  /// The step after [s] when nothing is chosen, null at the end.
  ReiseSchritt? nach(ReiseSchritt s) {
    if (s.ende) return null;
    final ziel = s.weiter;
    if (ziel != null) return schritt(ziel);
    final i = _platz(s.id) + 1;
    return i < schritte.length ? schritte[i] : null;
  }

  /// Rough length in minutes along the first choices.
  int get minuten {
    var sekunden = 0;
    ReiseSchritt? s = schritte.first;
    final gesehen = <String>{};
    while (s != null && gesehen.add(s.id)) {
      sekunden += leseSekunden(s.text) + s.pause;
      s = s.wahl.isEmpty ? nach(s) : schritt(s.wahl.first.ziel);
    }
    return (sekunden / 60).round();
  }
}

/// Where somebody is on the journey. Knows nothing about sound or screens.
class ReiseLauf {
  /// Starts at the step [ab], without it at the first one.
  ReiseLauf(this.reise, {String? ab})
      : _jetzt = ab == null ? reise.schritte.first : reise.schritt(ab);

  final Reise reise;
  ReiseSchritt _jetzt;
  bool _fertig = false;
  final List<ReiseSchritt> _weg = [];

  /// For every step in [_weg]: whether it was left by a choice.
  final List<bool> _perWahl = [];

  /// What was chosen on the way, in order.
  final List<String> gewaehlt = [];

  ReiseSchritt get jetzt => _jetzt;
  bool get fertig => _fertig;
  bool get wartet => !_fertig && _jetzt.wahl.isNotEmpty;
  bool get kannZurueck => _weg.isNotEmpty && !_fertig;

  /// True from the first step of the way back on.
  bool get aufRueckweg {
    ReiseSchritt? s = reise.schritt(reise.rueckweg);
    while (s != null) {
      if (s.id == _jetzt.id) return true;
      s = s.wahl.isEmpty ? reise.nach(s) : null;
    }
    return false;
  }

  /// Goes on by itself. Does nothing while a choice is open.
  void weiter() {
    if (_fertig || wartet) return;
    final naechster = reise.nach(_jetzt);
    if (naechster == null) {
      _fertig = true;
      return;
    }
    _geh(naechster);
  }

  void waehle(ReiseWahl wahl) {
    if (!_jetzt.wahl.contains(wahl)) return;
    gewaehlt.add(wahl.text);
    _geh(reise.schritt(wahl.ziel), perWahl: true);
  }

  /// Back to the step before, to hear it again.
  void schrittZurueck() {
    if (!kannZurueck) return;
    _jetzt = _weg.removeLast();
    // The choice made there is open again.
    if (_perWahl.removeLast()) gewaehlt.removeLast();
  }

  /// Leaves at any point, over the calm way back.
  void sanftZurueck() {
    if (_fertig || aufRueckweg) return;
    _geh(reise.schritt(reise.rueckweg));
  }

  void _geh(ReiseSchritt s, {bool perWahl = false}) {
    _weg.add(_jetzt);
    _perWahl.add(perWahl);
    _jetzt = s;
  }
}
