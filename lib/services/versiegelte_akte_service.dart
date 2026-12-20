// Which sealed file belongs to which week, and which ones this phone solved.
// Works without a server: the week of German time decides, so everybody sees
// the same file.

import 'package:shared_preferences/shared_preferences.dart';

import '../data/versiegelt/versiegelte_akte.dart';
import '../data/versiegelt/versiegelte_akten.dart';
import 'points_service.dart';

/// German time, also on phones that are set to another zone. Summer time runs
/// from the last Sunday in March to the last Sunday in October, 1:00 UTC.
DateTime deutscheZeit(DateTime moment) {
  final utc = moment.toUtc();
  DateTime letzterSonntag(int monat) {
    final ende = DateTime.utc(utc.year, monat + 1, 0, 1);
    return ende.subtract(Duration(days: ende.weekday % 7));
  }

  final sommer =
      !utc.isBefore(letzterSonntag(3)) && utc.isBefore(letzterSonntag(10));
  return utc.add(Duration(hours: sommer ? 2 : 1));
}

DateTime _montag(DateTime tag) => DateTime.utc(tag.year, tag.month, tag.day)
    .subtract(Duration(days: tag.weekday - 1));

/// ISO week: the week belongs to the year of its Thursday.
int kalenderwoche(DateTime moment) {
  final donnerstag = _montag(deutscheZeit(moment)).add(const Duration(days: 3));
  final neujahr = DateTime.utc(donnerstag.year);
  return donnerstag.difference(neujahr).inDays ~/ 7 + 1;
}

class VersiegelteWoche {
  VersiegelteWoche(DateTime jetzt, {List<VersiegelteAkte>? akten})
      : akten = akten ?? versiegelteAkten,
        montag = _montag(deutscheZeit(jetzt)),
        kw = kalenderwoche(jetzt);

  /// Monday of the first file.
  static final erste = DateTime.utc(2026, 12, 14);

  final List<VersiegelteAkte> akten;
  final DateTime montag;
  final int kw;

  /// Weeks since the first file, never negative on phones with a wrong clock.
  int get nummer {
    final wochen = montag.difference(erste).inDays ~/ 7;
    return wochen < 0 ? 0 : wochen;
  }

  VersiegelteAkte get akte => akten[nummer % akten.length];

  DateTime get letzterTag => montag.add(const Duration(days: 6));

  /// After the last file the row starts again. Then the file of the week is
  /// one that everybody could already read.
  bool get schonEinmalOffen => nummer >= akten.length;

  /// All files whose week is over, the newest first.
  List<VersiegelteAkte> get fruehere => [
        for (var i = 1; i <= nummer && i <= akten.length; i++)
          akten[(nummer - i) % akten.length],
      ];
}

/// Solved files are kept on the phone. Points come once per file; the server
/// counts the same reference only once as well.
class VersiegelteAkteService {
  VersiegelteAkteService._();

  static const punkte = 30;
  static const _schluessel = 'versiegelte_akten_geloest';

  static Future<Set<String>> geloest() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_schluessel) ?? const []).toSet();
  }

  /// True when the file was not solved before and points were given.
  static Future<bool> loesen(VersiegelteAkte akte) async {
    final prefs = await SharedPreferences.getInstance();
    final bisher = prefs.getStringList(_schluessel) ?? const [];
    if (bisher.contains(akte.id)) return false;
    await prefs.setStringList(_schluessel, [...bisher, akte.id]);
    PointsService.instance
        .add('once', 'versiegelte_akte_${akte.id}', punkte, world: akte.welt)
        .ignore();
    return true;
  }
}

const _monate = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', //
  'September', 'Oktober', 'November', 'Dezember',
];

String tagUndMonat(DateTime tag) =>
    '${tag.day}.\u00A0${_monate[tag.month - 1]}';
