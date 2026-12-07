// Synastrie-Chart: Partner-Vergleich auf Astrologie-Ebene.
// Bereich B2 -- nutzt NatalAstrology.calculateSynastry().

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/natal_astrology_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../services/timezone_helper.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/profile/birth_place_autocomplete.dart';
import '../../../theme/wb_cinematic_tokens.dart';

class SynastryChartScreen extends StatefulWidget {
  const SynastryChartScreen({super.key});

  @override
  State<SynastryChartScreen> createState() => _SynastryChartScreenState();
}

class _SynastryChartScreenState extends State<SynastryChartScreen> {
  DateTime? _dateA;
  TimeOfDay? _timeA;
  DateTime? _dateB;
  TimeOfDay? _timeB;
  final _latACtrl = TextEditingController();
  final _lngACtrl = TextEditingController();
  final _latBCtrl = TextEditingController();
  final _lngBCtrl = TextEditingController();

  String _placeA = '';
  String _placeB = '';
  double? _offsetA;

  NatalChartResult? _chartA;
  NatalChartResult? _chartB;
  Map<String, dynamic>? _synastry;

  static const _accent = Color(0xFFA855F7);
  static const _gold = Color(0xFFC79AFF);

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('synastry');
    _autofillFromProfile();
  }

  Future<void> _autofillFromProfile() async {
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (p == null || !mounted) return;
    setState(() {
      _dateA = p.birthDate;
      _offsetA = p.timezoneOffsetHours;
      _placeA = p.birthPlace;
      if (p.birthTime != null &&
          p.birthTime!.contains(':') &&
          !p.birthTimeUnknown) {
        final parts = p.birthTime!.split(':');
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (h != null && m != null) _timeA = TimeOfDay(hour: h, minute: m);
      }
      if (p.birthLatitude != null) {
        _latACtrl.text = p.birthLatitude!.toStringAsFixed(4);
      }
      if (p.birthLongitude != null) {
        _lngACtrl.text = p.birthLongitude!.toStringAsFixed(4);
      }
    });
  }

  @override
  void dispose() {
    _latACtrl.dispose();
    _lngACtrl.dispose();
    _latBCtrl.dispose();
    _lngBCtrl.dispose();
    super.dispose();
  }

  double? _number(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _compute() {
    if (_dateA == null || _dateB == null) return;
    final timeA = _timeA ?? const TimeOfDay(hour: 12, minute: 0);
    final timeB = _timeB ?? const TimeOfDay(hour: 12, minute: 0);
    final latA = _number(_latACtrl);
    final lngA = _number(_lngACtrl);
    final latB = _number(_latBCtrl);
    final lngB = _number(_lngBCtrl);
    final dtA = TimezoneHelper.birthMomentUtc(
      local: DateTime(
          _dateA!.year, _dateA!.month, _dateA!.day, timeA.hour, timeA.minute),
      latitude: latA,
      longitude: lngA,
      storedOffsetHours: _offsetA,
    );
    final dtB = TimezoneHelper.birthMomentUtc(
      local: DateTime(
          _dateB!.year, _dateB!.month, _dateB!.day, timeB.hour, timeB.minute),
      latitude: latB,
      longitude: lngB,
    );

    // Ohne Geburtszeit kein Aszendent.
    final a = NatalAstrology.compute(
        birthDateUtc: dtA,
        latitude: _timeA == null ? null : latA,
        longitude: _timeA == null ? null : lngA);
    final b = NatalAstrology.compute(
        birthDateUtc: dtB,
        latitude: _timeB == null ? null : latB,
        longitude: _timeB == null ? null : lngB);
    final s = NatalAstrology.calculateSynastry(chartA: a, chartB: b);
    setState(() {
      _chartA = a;
      _chartB = b;
      _synastry = s;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: true,
      appBar: const WBGlassAppBar(
        title: 'Horoskop zu zweit',
        world: WBWorld.energie,
      ),
      body: Stack(
        children: [
          const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 26),
          ),
          const WBVignette(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 28),
              children: [
                _personBlock(
                    'Person A',
                    _dateA,
                    _timeA,
                    _latACtrl,
                    _lngACtrl,
                    (d) => setState(() => _dateA = d),
                    (t) => setState(() => _timeA = t),
                    _placeA,
                    (p) => setState(() {
                          _placeA = p;
                          _offsetA = null;
                        })),
                const SizedBox(height: 14),
                _personBlock(
                    'Person B',
                    _dateB,
                    _timeB,
                    _latBCtrl,
                    _lngBCtrl,
                    (d) => setState(() => _dateB = d),
                    (t) => setState(() => _timeB = t),
                    _placeB,
                    (p) => setState(() {
                          _placeB = p;
                        })),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        (_dateA != null && _dateB != null) ? _compute : null,
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text('Vergleichen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6),
                    ),
                  ),
                ),
                if (_synastry != null) ...[
                  const SizedBox(height: 22),
                  _scoreCard(),
                  const SizedBox(height: 14),
                  _aspectsList(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _personBlock(
      String label,
      DateTime? date,
      TimeOfDay? time,
      TextEditingController lat,
      TextEditingController lng,
      ValueChanged<DateTime> onDate,
      ValueChanged<TimeOfDay?> onTime,
      String place,
      ValueChanged<String> onPlace) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: const Color(0xFF9B78FF).withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0)),
              SpiritPersonButton(onPicked: (SpiritPerson p) {
                onDate(p.birthDate);
                onTime(p.hour == null
                    ? null
                    : TimeOfDay(hour: p.hour!, minute: p.minute ?? 0));
                lat.text = p.latitude?.toStringAsFixed(4) ?? '';
                lng.text = p.longitude?.toStringAsFixed(4) ?? '';
                onPlace(p.place);
              }),
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                          context: context,
                          initialDate: date ?? DateTime(1990),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now());
                      if (picked != null) onDate(picked);
                    },
                    child: _inputBox(date == null
                        ? 'Geburtsdatum'
                        : '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(
                          context: context,
                          initialTime:
                              time ?? const TimeOfDay(hour: 12, minute: 0));
                      if (picked != null) onTime(picked);
                    },
                    child: _inputBox(time == null
                        ? 'Geburtszeit (freiwillig)'
                        : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              BirthPlaceAutocomplete(
                key: ValueKey('$label$place'),
                initialPlace: place,
                accentColor: _accent,
                label: 'Geburtsort (freiwillig)',
                onSelected: (name, la, lo) {
                  // Leaving the field unchanged keeps the known position.
                  if (la == null && name.trim() == place.trim()) return;
                  lat.text = la?.toStringAsFixed(4) ?? '';
                  lng.text = lo?.toStringAsFixed(4) ?? '';
                  onPlace(name);
                },
              ),
              const SizedBox(height: 6),
              const Text(
                'Ohne Ort rechnen wir mit deutscher Zeit.',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Text(text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 14)),
    );
  }

  Widget _scoreCard() {
    final score = (_synastry!['score'] as int);
    final count = (_synastry!['count'] as int);
    Color tone;
    String label;
    if (score >= 70) {
      tone = const Color(0xFF66BB6A);
      label = 'Stark harmonisch';
    } else if (score >= 55) {
      tone = _gold;
      label = 'Überwiegend harmonisch';
    } else if (score >= 45) {
      tone = const Color(0xFFFFB300);
      label = 'Gemischt';
    } else {
      tone = const Color(0xFFEF5350);
      label = 'Wachstumsbeziehung';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: RadialGradient(colors: [
          tone.withValues(alpha: 0.35),
          tone.withValues(alpha: 0.08),
        ]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tone.withValues(alpha: 0.6), width: 1.4),
        boxShadow: [
          BoxShadow(color: tone.withValues(alpha: 0.35), blurRadius: 24),
        ],
      ),
      child: Column(
        children: [
          Text('Synastrie-Score',
              style: TextStyle(
                  color: tone,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0)),
          const SizedBox(height: 6),
          Text('$score%',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 52,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text('$count Aspekte gefunden',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _aspectsList() {
    final aspects =
        (_synastry!['aspects'] as List).cast<Map<String, dynamic>>();
    if (aspects.isEmpty) {
      return const Center(
        child: Text('Keine starken Aspekte gefunden.',
            style: TextStyle(color: Colors.white60)),
      );
    }
    // Sort by strongest (lowest orb)
    aspects.sort((a, b) => (a['orb'] as double).compareTo(b['orb'] as double));
    final top = aspects.take(15).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Wichtigste Aspekte',
            style: TextStyle(
                color: Color(0xFFC79AFF),
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 0)),
        const SizedBox(height: 10),
        ...top.map((a) {
          final weight = a['weight'] as int;
          final color = weight > 0
              ? const Color(0xFF66BB6A)
              : weight < 0
                  ? const Color(0xFFEF5350)
                  : const Color(0xFF4FC3F7);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_dePlanet(a['planetA'] as String)} ${a['aspect']} '
                    '${_dePlanet(a['planetB'] as String)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                Text('${(a['orb'] as double).toStringAsFixed(1)}°',
                    style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ]),
            ),
          );
        }),
      ],
    );
  }

  String _dePlanet(String key) => switch (key) {
        'sun' => 'Sonne',
        'moon' => 'Mond',
        'mercury' => 'Merkur',
        'venus' => 'Venus',
        'mars' => 'Mars',
        'jupiter' => 'Jupiter',
        'saturn' => 'Saturn',
        'uranus' => 'Uranus',
        'neptune' => 'Neptun',
        'pluto' => 'Pluto',
        _ => key,
      };
}
