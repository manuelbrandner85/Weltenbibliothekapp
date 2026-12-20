// Frame for Spirit tools that need a birth date: takes it from the profile or
// from "Meine Menschen", says plainly what is missing, and shows the result
// below. Also small parts shared by these tools.

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/energie/spirit_people_screen.dart';
import '../../screens/energie/spirit_tool_photos.dart';
import '../../services/device_location_service.dart';
import '../../services/spirit_pair.dart';
import '../../services/spirit_people.dart';
import '../../services/storage_service.dart';
import '../../services/timezone_helper.dart';
import '../personal_transits_panel.dart';
import '../restriction_gate.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_panel.dart';
import '../wb/wb_world_home.dart';

const geburtAkzent = Color(0xFFBB85FF);
const geburtText =
    TextStyle(color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5);
const geburtKlein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

const monatsnamen = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

const wochentage = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];

/// "27. Januar 1990".
String datumLang(DateTime d) =>
    '${d.day}. ${monatsnamen[d.month - 1]} ${d.year}';

/// "09:05".
String uhrzeit(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:'
    '${d.minute.toString().padLeft(2, '0')}';

/// Birth data as the calculations need them.
class GeburtDaten {
  const GeburtDaten({
    required this.person,
    required this.istIch,
    this.offsetStunden,
    this.geschlecht,
  });

  final SpiritPerson person;
  final bool istIch;

  /// UTC offset stored in the profile, used without a birth place.
  final double? offsetStunden;

  /// As in the profile; null for other people.
  final String? geschlecht;

  bool get zeitBekannt => person.hour != null;
  bool get ortBekannt => person.latitude != null && person.longitude != null;

  /// Clock at the birth place, noon without a birth time. Held as UTC so that
  /// no clock change of the phone moves it.
  DateTime get local {
    final b = person.birthDate;
    return DateTime.utc(
        b.year, b.month, b.day, person.hour ?? 12, person.minute ?? 0);
  }

  /// The same moment in UTC.
  DateTime get utc => TimezoneHelper.birthMomentUtc(
        local: local,
        latitude: person.latitude,
        longitude: person.longitude,
        storedOffsetHours: offsetStunden,
      );
}

/// Place of the phone, or null if it is not shared.
Future<DeviceLocation?> handyOrt() async {
  try {
    return await DeviceLocationService.instance.getCurrent();
  } catch (e) {
    debugPrint('handyOrt: $e');
    return null;
  }
}

/// Photo of the tool above its result.
class WerkzeugFoto extends StatelessWidget {
  const WerkzeugFoto(this.titel, {super.key, this.ausschnitt = 0});

  /// Title of the Spirit tool.
  final String titel;

  /// Part of the photo that stays visible, from -1 (top) to 1 (bottom).
  final double ausschnitt;

  @override
  Widget build(BuildContext context) {
    final photo = spiritToolPhoto(titel);
    if (photo == null) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Image.asset(
          photo,
          fit: BoxFit.cover,
          alignment: Alignment(0, ausschnitt),
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) =>
              const ColoredBox(color: Color(0xFF15161A)),
        ),
      ),
    );
  }
}

/// One result: small heading, the result in large letters, then details.
class ZeichenKarte extends StatelessWidget {
  const ZeichenKarte({
    super.key,
    required this.titel,
    required this.wert,
    this.children = const [],
  });

  final String titel;
  final String wert;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: WBPanel(
          world: WBWorld.energie,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titel,
                    style: const TextStyle(
                        color: geburtAkzent,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(wert,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        height: 1.25,
                        fontWeight: FontWeight.w700)),
                for (final c in children) ...[const SizedBox(height: 10), c],
              ],
            ),
          ),
        ),
      );
}

/// Label on the left, value on the right; wraps with large letters.
class ZeichenZeile extends StatelessWidget {
  const ZeichenZeile(this.label, this.wert, {super.key, this.stark = false});

  final String label;
  final String wert;
  final bool stark;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Text(label,
                  style: stark
                      ? geburtKlein.copyWith(color: geburtAkzent)
                      : geburtKlein),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 6,
              child: Text(wert,
                  style: stark
                      ? geburtText.copyWith(fontWeight: FontWeight.w700)
                      : geburtText),
            ),
          ],
        ),
      );
}

/// What is uncertain, in calm words.
class OffenHinweis extends StatelessWidget {
  const OffenHinweis(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.info_outline, size: 18, color: Colors.white54),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: geburtKlein)),
        ],
      );
}

class GeburtSeite extends StatefulWidget {
  const GeburtSeite({
    super.key,
    required this.titel,
    required this.einleitung,
    required this.ergebnis,
    this.seitenname,
    this.ausschnitt = 0,
    this.daten,
  });

  /// Title of the Spirit tool, the key of its photo.
  final String titel;

  /// Shown in the app bar, the title if null.
  final String? seitenname;
  final String einleitung;
  final double ausschnitt;
  final List<Widget> Function(BuildContext context, GeburtDaten daten) ergebnis;

  /// Fixed birth data for pictures and tests; otherwise from the profile.
  final GeburtDaten? daten;

  @override
  State<GeburtSeite> createState() => _GeburtSeiteState();
}

class _GeburtSeiteState extends State<GeburtSeite> {
  GeburtDaten? _ich;
  GeburtDaten? _andere;
  bool _geladen = false;

  @override
  void initState() {
    super.initState();
    if (widget.daten != null) {
      _ich = widget.daten;
      _geladen = true;
    } else {
      _laden();
    }
  }

  Future<void> _laden() async {
    GeburtDaten? ich;
    try {
      final p = await StorageService().loadEnergieProfile();
      final me = spiritMe(p);
      if (me != null) {
        ich = GeburtDaten(
          person: me,
          istIch: true,
          offsetStunden: p?.timezoneOffsetHours,
          geschlecht: p?.gender,
        );
      }
    } catch (e) {
      // Without a readable profile the page asks for the birth date.
      debugPrint('GeburtSeite: $e');
    }
    if (!mounted) return;
    setState(() {
      _ich = ich;
      _geladen = true;
    });
  }

  String _kopf(GeburtDaten d) {
    final ort = d.person.place.trim();
    return [
      datumLang(d.person.birthDate),
      if (d.zeitBekannt) '${uhrzeit(d.local)} Uhr',
      if (ort.isNotEmpty) ort,
    ].join(', ');
  }

  Widget _wer(GeburtDaten d) {
    final name = d.person.firstName.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              d.istIch
                  ? 'Für dich'
                  : 'Für ${name.isEmpty ? 'diesen Menschen' : name}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700)),
          Text(_kopf(d), style: geburtKlein),
          if (!d.istIch)
            const Text('Das „Du“ in den Texten meint jetzt diesen Menschen.',
                style: geburtKlein),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final d = _andere ?? _ich;
    return WBSubPage(
      world: WBWorld.energie,
      title: widget.seitenname ?? widget.titel,
      children: [
        WerkzeugFoto(widget.titel, ausschnitt: widget.ausschnitt),
        const SizedBox(height: 14),
        Text(widget.einleitung, style: geburtText),
        if (d != null) _wer(d) else const SizedBox(height: 14),
        if (d == null && _geladen)
          BirthDateHint(
            text: 'Trag es in dein Profil ein, dann steht dein Ergebnis immer '
                'gleich hier. Oder nimm jemanden aus „Meine Menschen“.',
            onReturn: _laden,
          ),
        if (d != null)
          KeyedSubtree(
            key: ValueKey(d.person.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.ergebnis(context, d),
            ),
          ),
        const SizedBox(height: 8),
        if (_geladen)
          SpiritPersonButton(
            onPicked: (p) => setState(() => _andere =
                p.istIch ? null : GeburtDaten(person: p, istIch: false)),
          ),
        if (_andere != null && _ich != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: geburtAkzent),
              icon: const Icon(Icons.person, size: 20),
              label: const Text('Zurück zu mir'),
              onPressed: () => setState(() => _andere = null),
            ),
          ),
      ],
    );
  }
}
