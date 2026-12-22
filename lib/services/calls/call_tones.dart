// The ringtones a person can choose for incoming calls.
//
// The tones lie twice in the app: in res/raw for the ringing screen (which
// also rings in the push isolate and on the lock screen) and in
// assets/sounds for listening to them in the settings. All of them are our
// own synthesised sounds, so there is no licence to keep.
import 'package:shared_preferences/shared_preferences.dart';

class CallTone {
  const CallTone(this.id, this.name, this.note, {this.raw, this.asset});

  /// Kept in the settings.
  final String id;
  final String name;
  final String note;

  /// The res/raw name the ringing screen plays; null for the phone's own.
  final String? raw;

  /// For listening in the settings; null for the phone's own.
  final String? asset;

  bool get phone => raw == null;
}

class CallTones {
  CallTones._();

  static const key = 'call_ringtone_choice';
  static const systemRaw = 'system_ringtone_default';

  static const all = <CallTone>[
    CallTone('weltenbibliothek', 'Weltenbibliothek', 'Der vertraute Ton',
        raw: 'weltenbibliothek_anruf',
        asset: 'sounds/klingel_weltenbibliothek.ogg'),
    CallTone('glocke', 'Glocke', 'Tiefe, warme Glockenschläge',
        raw: 'wb_ton_glocke', asset: 'sounds/klingel_glocke.ogg'),
    CallTone('harfe', 'Harfe', 'Aufsteigende Harfenläufe',
        raw: 'wb_ton_harfe', asset: 'sounds/klingel_harfe.ogg'),
    CallTone('kristall', 'Kristall', 'Helle, klare Klänge',
        raw: 'wb_ton_kristall', asset: 'sounds/klingel_kristall.ogg'),
    CallTone('sanft', 'Sanft', 'Ruhige Holzklänge',
        raw: 'wb_ton_sanft', asset: 'sounds/klingel_sanft.ogg'),
    CallTone('handy', 'Klingelton des Handys',
        'Der Ton aus den Einstellungen deines Handys'),
  ];

  static CallTone byId(String? id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);

  /// The chosen tone. Reloads, because the push isolate reads it while the
  /// app may have changed it.
  static Future<CallTone> chosen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return byId(prefs.getString(key));
    } catch (_) {
      return all.first;
    }
  }

  static Future<void> choose(CallTone tone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, tone.id);
  }

  /// What the ringing screen plays: our tones only where the app carries
  /// them ([ownTones]), otherwise the phone's own.
  static String rawFor(CallTone tone, {required bool ownTones}) =>
      ownTones ? (tone.raw ?? systemRaw) : systemRaw;
}
