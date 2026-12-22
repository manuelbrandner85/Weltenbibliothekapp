// Single reminders of the Spirit tools: one notification at one moment,
// known by a name such as "sigille_ruhe_<id>". Uses the local notifications
// of the app (PushNotificationManager.scheduleOnce), like the new moon
// reminder. On the web, without permission or with notifications switched
// off in the settings, planen() throws a [SpiritErinnerungFehler] with a
// message for the user instead of failing silently.

import 'dart:convert';

import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'push_notification_manager.dart';
import 'push_preferences_service.dart';

/// Why a reminder could not be planned. [meldung] can be shown as it is.
class SpiritErinnerungFehler implements Exception {
  const SpiritErinnerungFehler(this.meldung);
  final String meldung;

  @override
  String toString() => meldung;
}

/// What is planned under one name.
class GeplanteErinnerung {
  const GeplanteErinnerung({
    required this.id,
    required this.nummer,
    required this.titel,
    required this.text,
    required this.wann,
  });

  final String id;

  /// Number of the notification on the phone.
  final int nummer;
  final String titel;
  final String text;
  final DateTime wann;

  Map<String, dynamic> toJson() => {
        'nummer': nummer,
        'titel': titel,
        'text': text,
        'wann': wann.toUtc().toIso8601String(),
      };

  static GeplanteErinnerung? fromJson(String id, Object? roh) {
    if (roh is! Map) return null;
    final nummer = roh['nummer'];
    final wann = DateTime.tryParse('${roh['wann']}');
    if (nummer is! int || wann == null) return null;
    return GeplanteErinnerung(
      id: id,
      nummer: nummer,
      titel: '${roh['titel'] ?? ''}',
      text: '${roh['text'] ?? ''}',
      wann: wann.toLocal(),
    );
  }
}

class SpiritErinnerungen {
  const SpiritErinnerungen._();

  static const schluessel = 'spirit_erinnerungen_v1';

  /// Numbers 779400..779799 belong to these reminders. The other reminders
  /// of the app use 7788xx, 7789xx and 7791xx.
  static const ersteNummer = 779400;
  static const plaetze = 400;

  /// Opens the page of all Spirit reminders when the notification is
  /// tapped (registered in main.dart).
  static const route = 'erinnerungen';

  /// Route of a reminder that opens a Spirit tool: the prefix and its title.
  static const werkzeugPrefix = 'spirit_werkzeug:';

  static Future<Map<String, GeplanteErinnerung>> _lies() async {
    final roh = (await SharedPreferences.getInstance()).getString(schluessel);
    if (roh == null) return {};
    try {
      final m = jsonDecode(roh) as Map<String, dynamic>;
      return {
        for (final e in m.entries)
          if (GeplanteErinnerung.fromJson(e.key, e.value) case final g?)
            e.key: g,
      };
    } catch (_) {
      return {};
    }
  }

  static Future<void> _schreibe(Map<String, GeplanteErinnerung> m) async =>
      (await SharedPreferences.getInstance()).setString(
          schluessel, jsonEncode({for (final e in m.entries) e.key: e.value}));

  /// A free number, or the one [id] had before.
  static int freieNummer(Map<String, GeplanteErinnerung> alle, String id) {
    final alt = alle[id];
    if (alt != null) return alt.nummer;
    final belegt = {for (final g in alle.values) g.nummer};
    // Start at a place that depends on the name, so that names keep their
    // numbers even if the list is lost.
    final start = id.codeUnits.fold(0, (s, c) => (s * 31 + c) % plaetze);
    for (var i = 0; i < plaetze; i++) {
      final n = ersteNummer + (start + i) % plaetze;
      if (!belegt.contains(n)) return n;
    }
    throw const SpiritErinnerungFehler(
        'Es sind zu viele Erinnerungen geplant. Schalte erst ein paar ab.');
  }

  /// Plans one notification at [wann] under [id]. A reminder planned under
  /// the same id before is replaced. Throws [SpiritErinnerungFehler] with a
  /// message if it is not possible.
  static Future<void> planen({
    required String id,
    required String titel,
    required String text,
    required DateTime wann,
    String? werkzeug,
  }) async {
    if (!wann.isAfter(DateTime.now())) {
      throw const SpiritErinnerungFehler('Dieser Zeitpunkt ist schon vorbei.');
    }
    final push = PushNotificationManager.instance;
    try {
      await PushPreferencesService.instance.init();
    } catch (_) {
      // The settings could not be read: the check below decides.
    }
    if (!PushPreferencesService.instance.isMasterEnabled) {
      throw const SpiritErinnerungFehler(
          'Mitteilungen sind in den Einstellungen der App ausgeschaltet. '
          'Schalte sie dort ein, dann klappt die Erinnerung.');
    }
    if (!await push.mayNotify()) {
      try {
        await Permission.notification.request();
      } catch (_) {
        // Not possible here, e.g. in the browser.
      }
      if (!await push.mayNotify()) {
        throw const SpiritErinnerungFehler(
            'Dieses Gerät erlaubt der App keine Mitteilungen. Im Browser gibt '
            'es keine Erinnerungen; auf dem Handy kannst du sie in den '
            'Einstellungen des Telefons erlauben.');
      }
    }
    final alle = await _lies();
    // What has rung already frees its number.
    final vorbei = DateTime.now();
    alle.removeWhere((k, g) => k != id && !g.wann.isAfter(vorbei));
    final nummer = freieNummer(alle, id);
    await push.cancelPlanned(nummer);
    final ok = await push.scheduleOnce(
      id: nummer,
      title: titel,
      body: text,
      when: wann,
      // A tap opens the tool the reminder is about, else this list.
      route: werkzeug == null ? route : '$werkzeugPrefix$werkzeug',
    );
    if (!ok) {
      alle.remove(id);
      await _schreibe(alle);
      throw const SpiritErinnerungFehler(
          'Das Telefon hat die Erinnerung nicht angenommen. Versuch es '
          'später noch einmal.');
    }
    alle[id] = GeplanteErinnerung(
        id: id, nummer: nummer, titel: titel, text: text, wann: wann);
    await _schreibe(alle);
  }

  /// Cancels the reminder [id]. Nothing happens if there is none.
  static Future<void> absagen(String id) async {
    final alle = await _lies();
    final g = alle.remove(id);
    if (g == null) return;
    await PushNotificationManager.instance.cancelPlanned(g.nummer);
    await _schreibe(alle);
  }

  /// Cancels every reminder whose id starts with [anfang].
  static Future<void> absagenAlle(String anfang) async {
    final alle = await _lies();
    final weg = [
      for (final id in alle.keys)
        if (id.startsWith(anfang)) id
    ];
    if (weg.isEmpty) return;
    for (final id in weg) {
      await PushNotificationManager.instance.cancelPlanned(alle[id]!.nummer);
      alle.remove(id);
    }
    await _schreibe(alle);
  }

  /// True while a reminder [id] is planned and still to come.
  static Future<bool> aktiv(String id) async {
    final g = (await _lies())[id];
    return g != null && g.wann.isAfter(DateTime.now());
  }

  /// Everything still to come, the next first.
  static Future<List<GeplanteErinnerung>> geplant() async {
    final now = DateTime.now();
    return [
      for (final g in (await _lies()).values)
        if (g.wann.isAfter(now)) g
    ]..sort((a, b) => a.wann.compareTo(b.wann));
  }
}
