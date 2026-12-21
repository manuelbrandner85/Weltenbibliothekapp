// Lights that people light for each other. They live seven days on the server
// (v281) and only carry a first name or occasion, a short text and a rough
// place.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/energie/lichtkreis_orte.dart';
import '../supabase_service.dart' show ensureAnonymousSession;

class KreisLicht {
  const KreisLicht({
    required this.id,
    required this.fuer,
    required this.gruss,
    required this.ort,
    required this.name,
    required this.am,
    required this.bis,
    required this.mit,
    required this.dabei,
    required this.mein,
    required this.entfernbar,
  });

  factory KreisLicht.fromJson(Map<String, dynamic> m) => KreisLicht(
        id: '${m['id']}',
        fuer: '${m['fuer']}',
        gruss: '${m['gruss'] ?? ''}',
        ort: '${m['ort']}',
        name: '${m['name'] ?? ''}',
        am: DateTime.parse('${m['created_at']}').toLocal(),
        bis: DateTime.parse('${m['expires_at']}').toLocal(),
        mit: (m['mit'] as num? ?? 0).toInt(),
        dabei: m['dabei'] == true,
        mein: m['mein'] == true,
        entfernbar: m['entfernbar'] == true,
      );

  final String id;
  final String fuer;
  final String gruss;
  final String ort;

  /// Empty when the person did not want to be named.
  final String name;
  final DateTime am;
  final DateTime bis;
  final int mit;
  final bool dabei;
  final bool mein;

  /// Own light, or the reader looks after the community.
  final bool entfernbar;

  /// Latitude and longitude on the globe: near the middle of the region, a
  /// little apart from others there. The same for everybody.
  (double, double)? get punkt {
    final o = lichtOrt(ort);
    if (o == null) return null;
    // Own sum: hashCode may differ between app versions.
    var h = 7;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    final winkel = (h % 360) * math.pi / 180;
    final weit = (o.region ? .5 : 1.4) * math.sqrt((h ~/ 360 % 100) / 100);
    return (
      o.breite + weit * math.sin(winkel),
      o.laenge + weit * math.cos(winkel) / math.cos(o.breite * math.pi / 180),
    );
  }
}

/// "noch 3 Tage"
String lichtRest(DateTime bis, DateTime jetzt) {
  final d = bis.difference(jetzt);
  if (d.inHours >= 48) return 'noch ${d.inDays} Tage';
  if (d.inHours >= 24) return 'noch 1 Tag';
  if (d.inHours >= 2) return 'noch ${d.inHours} Stunden';
  return d.isNegative ? 'erloschen' : 'geht bald aus';
}

/// Carries a plain German sentence for the page.
class LichtkreisFehler implements Exception {
  const LichtkreisFehler(this.text, {this.konto = false});

  factory LichtkreisFehler.von(Object e, {bool licht = false}) {
    final code = e is PostgrestException ? e.code : null;
    return switch (code) {
      '28000' => const LichtkreisFehler(
          'Dafür brauchst du ein Profil mit Namen.',
          konto: true),
      '42501' => const LichtkreisFehler('Das ist gerade für dich gesperrt.'),
      '54000' => LichtkreisFehler(licht
          ? 'Du hast heute schon drei Lichter angezündet. Morgen geht es '
              'weiter.'
          : 'Das war heute sehr viel. Morgen geht es weiter.'),
      'P0002' || '23503' =>
        const LichtkreisFehler('Dieses Licht ist inzwischen erloschen.'),
      '22023' => const LichtkreisFehler(
          'Bitte ohne Links und ohne Mailadressen.'),
      '23514' => const LichtkreisFehler(
          'Der Name braucht 2 bis 40 Zeichen, der Gruß höchstens 280.'),
      _ => const LichtkreisFehler(
          'Keine Verbindung. Versuch es gleich noch einmal.'),
    };
  }

  final String text;

  /// The person needs a profile first.
  final bool konto;

  @override
  String toString() => text;
}

/// What the page needs from the server; tests bring their own.
abstract class LichtkreisQuelle {
  Future<Map<String, dynamic>> liste();
  Future<void> neu(String fuer, String gruss, String ort,
      {required bool mitName});
  Future<void> mit(String licht, {required bool an});
  Future<void> weg(String licht);
  Future<bool> melde(String licht, String grund, String notiz);

  /// Calls [neu] when a light appears or goes out; returns how to stop.
  void Function() hoere(void Function() neu);
}

class LichtkreisServer implements LichtkreisQuelle {
  const LichtkreisServer();

  static SupabaseClient get _db => Supabase.instance.client;

  @override
  Future<Map<String, dynamic>> liste() async {
    // Guests see the lights too, with a session that has no name.
    await ensureAnonymousSession(maxAttempts: 1);
    return Map<String, dynamic>.from(await _db.rpc('lichtkreis_liste') as Map);
  }

  @override
  Future<void> neu(String fuer, String gruss, String ort,
          {required bool mitName}) =>
      _db.from('lichtkreis_lichter').insert(
          {'fuer': fuer, 'gruss': gruss, 'ort': ort, 'mit_name': mitName});

  @override
  Future<void> mit(String licht, {required bool an}) async {
    if (!an) {
      // The rules only ever reach the own row.
      await _db.from('lichtkreis_mit').delete().eq('licht_id', licht);
      return;
    }
    try {
      await _db.from('lichtkreis_mit').insert({'licht_id': licht});
    } on PostgrestException catch (e) {
      // Already burning with it.
      if (e.code != '23505') rethrow;
    }
  }

  @override
  Future<void> weg(String licht) =>
      _db.from('lichtkreis_lichter').delete().eq('id', licht);

  @override
  Future<bool> melde(String licht, String grund, String notiz) async =>
      await _db.rpc('lichtkreis_melden', params: {
        'p_licht': licht,
        'p_grund': grund,
        'p_notiz': notiz,
      }) ==
      true;

  @override
  void Function() hoere(void Function() neu) {
    try {
      final kanal = _db
          .channel('lichtkreis')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'lichtkreis_lichter',
            callback: (_) => neu(),
          )
          .subscribe();
      return () => unawaited(kanal.unsubscribe());
    } catch (e) {
      debugPrint('Lichtkreis: $e');
      return () {};
    }
  }
}

/// All lights burning now, kept up to date while the page is open.
class Lichtkreis extends ChangeNotifier {
  Lichtkreis([this.quelle = const LichtkreisServer()]) {
    unawaited(lade());
    _stopp = quelle.hoere(() => unawaited(lade()));
    // Lighting along does not arrive by itself.
    _uhr = Timer.periodic(
        const Duration(minutes: 1), (_) => unawaited(lade()));
  }

  final LichtkreisQuelle quelle;
  late final void Function() _stopp;
  late final Timer _uhr;
  bool _zu = false;

  /// Null until the first answer.
  List<KreisLicht>? lichter;
  bool konto = false;
  bool fehler = false;

  Future<void> lade() async {
    try {
      final m = await quelle.liste();
      if (_zu) return;
      lichter = [
        for (final l in m['lichter'] as List)
          KreisLicht.fromJson(Map<String, dynamic>.from(l as Map)),
      ];
      konto = m['konto'] == true;
      fehler = false;
    } catch (e) {
      debugPrint('Lichtkreis: $e');
      if (_zu) return;
      // Lights that are already there stay visible.
      fehler = lichter == null;
    }
    notifyListeners();
  }

  /// Throws a [LichtkreisFehler] with a sentence for the page.
  Future<void> _tu(Future<void> Function() was, {bool licht = false}) async {
    try {
      await was();
    } catch (e) {
      debugPrint('Lichtkreis: $e');
      throw LichtkreisFehler.von(e, licht: licht);
    }
    if (!_zu) await lade();
  }

  Future<void> zuende(String fuer, String gruss, String ort,
          {required bool mitName}) =>
      _tu(() => quelle.neu(fuer.trim(), gruss.trim(), ort, mitName: mitName),
          licht: true);

  Future<void> leuchteMit(KreisLicht l) =>
      _tu(() => quelle.mit(l.id, an: !l.dabei));

  Future<void> entferne(KreisLicht l) => _tu(() => quelle.weg(l.id));

  Future<void> melde(KreisLicht l, String grund, String notiz) => _tu(() async {
        if (!await quelle.melde(l.id, grund, notiz)) {
          throw const PostgrestException(message: 'gone', code: 'P0002');
        }
      });

  @override
  void dispose() {
    _zu = true;
    _uhr.cancel();
    _stopp();
    super.dispose();
  }
}
