// Parts shared by "Kraftort in deiner Nähe", "Atem und Herz",
// "Sternenhimmel live", "Deine Orte auf der Welt" and "Pilgerwege": page
// frame, photo at the top, button style and the choice of a place.

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/device_location_service.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/profile/birth_place_autocomplete.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';

const ausbauGold = Color(0xFFEBBE3A);
const ausbauFlaeche = Color(0xFF15161A);

const ausbauStark = TextStyle(
    color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600);

/// Main button of these pages.
final ausbauKnopf = FilledButton.styleFrom(
  backgroundColor: geburtAkzent,
  foregroundColor: const Color(0xFF16121C),
  disabledBackgroundColor: const Color(0xFF3A3144),
  disabledForegroundColor: Colors.white70,
  minimumSize: const Size(0, 52),
  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
);

/// Quiet second button.
final ausbauLeise = OutlinedButton.styleFrom(
  foregroundColor: geburtAkzent,
  side: const BorderSide(color: Color(0x66BB85FF)),
  minimumSize: const Size(0, 48),
  textStyle: const TextStyle(fontSize: 16),
);

/// Page frame: respects a lock of the Spirit tools like every other tool.
class AusbauSeite extends StatelessWidget {
  const AusbauSeite({super.key, required this.titel, required this.children});

  final String titel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
            world: WBWorld.energie, title: titel, children: children),
      );
}

/// Photo at the top of a page, `pages_extra/energie/<key>/<name>.webp`.
class AusbauFoto extends StatelessWidget {
  const AusbauFoto(this.schluessel,
      {super.key, this.name = 'kopf', this.verhaeltnis = 16 / 10, this.label});

  final String schluessel;
  final String name;
  final double verhaeltnis;

  /// Read aloud; a mere decoration has none.
  final String? label;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final breite = c.maxWidth.isFinite ? c.maxWidth : 360.0;
        final hoehe = breite / verhaeltnis;
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: WBRemotePicture(
            'pages:energie/$schluessel/$name.webp',
            width: breite,
            height: hoehe,
            fit: BoxFit.cover,
            semanticLabel: label,
            fallback: SizedBox(
              width: breite,
              height: hoehe,
              child: const ColoredBox(color: ausbauFlaeche),
            ),
          ),
        );
      });
}

/// "Das heißt für dich" without the diary, for texts that need no answer.
class AusbauBlock extends StatelessWidget {
  const AusbauBlock(this.titel, this.text, {super.key});

  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titel,
                style: const TextStyle(
                    color: geburtAkzent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(text, style: geburtText),
          ],
        ),
      );
}

/// A place the person chose, kept on the phone.
class MeinOrt {
  const MeinOrt(this.name, this.lat, this.lng, {this.vomHandy = false});

  final String name;
  final double lat;
  final double lng;
  final bool vomHandy;

  Map<String, Object?> toJson() =>
      {'name': name, 'lat': lat, 'lng': lng, 'vomHandy': vomHandy};

  static MeinOrt? ausJson(Object? j) {
    if (j is! Map) return null;
    final lat = j['lat'];
    final lng = j['lng'];
    if (lat is! num || lng is! num) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return MeinOrt('${j['name'] ?? 'Mein Ort'}', lat.toDouble(), lng.toDouble(),
        vomHandy: j['vomHandy'] == true);
  }

  static const _schluessel = 'energie_mein_ort_v1';

  static Future<MeinOrt?> laden() async {
    try {
      final p = await SharedPreferences.getInstance();
      final roh = p.getString(_schluessel);
      return roh == null ? null : ausJson(jsonDecode(roh));
    } on FormatException {
      return null;
    }
  }

  Future<void> merken() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_schluessel, jsonEncode(toJson()));
  }
}

/// Asks for a place: from the phone or typed. The phone is only asked for
/// its place when the person taps on it. Null if nothing was chosen.
///
/// [merken] keeps it as the person's own place for all these pages.
Future<MeinOrt?> ortWaehlen(BuildContext context,
        {String? wozu, bool merken = true}) =>
    showModalBottomSheet<MeinOrt>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ausbauFlaeche,
      builder: (_) => _OrtBlatt(wozu: wozu, merken: merken),
    );

class _OrtBlatt extends StatefulWidget {
  const _OrtBlatt({this.wozu, required this.merken});
  final String? wozu;
  final bool merken;

  @override
  State<_OrtBlatt> createState() => _OrtBlattState();
}

class _OrtBlattState extends State<_OrtBlatt> {
  bool _sucht = false;
  String? _meldung;
  MeinOrt? _gewaehlt;

  Future<void> _handy() async {
    setState(() {
      _sucht = true;
      _meldung = null;
    });
    DeviceLocation? ort;
    try {
      // The tap is a fresh wish, an earlier "no" does not count any more.
      await DeviceLocationService.instance.clearDeniedFlag();
      ort = await DeviceLocationService.instance.getCurrent(forceRefresh: true);
    } catch (e) {
      debugPrint('ortWaehlen: $e');
    }
    if (!mounted) return;
    if (ort == null) {
      setState(() {
        _sucht = false;
        _meldung = 'Dein Standort kam nicht an. Schalte den Standort am Handy '
            'ein und erlaube ihn der App, oder tipp unten deinen Ort ein.';
      });
      return;
    }
    final neu = MeinOrt('Dein Standort', ort.lat, ort.lng, vomHandy: true);
    if (widget.merken) await neu.merken();
    if (mounted) Navigator.pop(context, neu);
  }

  Future<void> _nehmen() async {
    final ort = _gewaehlt;
    if (ort == null) return;
    if (widget.merken) await ort.merken();
    if (mounted) Navigator.pop(context, ort);
  }

  @override
  Widget build(BuildContext context) {
    final meldung = _meldung;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 18, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Welcher Ort?', style: ausbauStark),
              const SizedBox(height: 6),
              Text(
                  widget.wozu ??
                      'Der Ort bleibt auf deinem Handy. Beim Eintippen fragt '
                          'die App nur den freien Kartendienst OpenStreetMap '
                          'nach dem Namen.',
                  style: geburtKlein),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: ausbauKnopf,
                onPressed: _sucht ? null : _handy,
                icon: const Icon(Icons.my_location, size: 20),
                label: Text(_sucht ? 'Ich suche …' : 'Standort vom Handy'),
              ),
              if (meldung != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(meldung, style: geburtText),
                ),
              const SizedBox(height: 16),
              BirthPlaceAutocomplete(
                accentColor: geburtAkzent,
                label: 'Oder Ort eintippen',
                hintText: 'Stadt oder Dorf',
                onSelected: (name, lat, lng) => setState(() {
                  _gewaehlt = lat == null || lng == null
                      ? null
                      : MeinOrt(name, lat, lng);
                  _meldung = _gewaehlt == null && name.trim().isNotEmpty
                      ? 'Tipp bitte auf einen der Vorschläge.'
                      : null;
                }),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                style: ausbauLeise,
                onPressed: _gewaehlt == null ? null : _nehmen,
                child: const Text('Diesen Ort nehmen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small sentence with an icon, for hints in a list.
class AusbauHinweis extends StatelessWidget {
  const AusbauHinweis(this.text, {super.key, this.icon = Icons.info_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 18, color: Colors.white60),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: geburtKlein)),
          ],
        ),
      );
}
