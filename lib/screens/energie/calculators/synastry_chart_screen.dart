// Synastrie-Chart: Partner-Vergleich auf Astrologie-Ebene.
// Rechnung und Texte: services/spirit_pair.dart.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/services/spirit_pair.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/profile/birth_place_autocomplete.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';

class SynastryChartScreen extends StatefulWidget {
  const SynastryChartScreen({super.key, this.other});

  /// Fills person B; person A is the profile.
  final SpiritPerson? other;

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

  List<PairAspect>? _aspects;

  static const _accent = Color(0xFF9E38FF);

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('synastry');
    final b = widget.other;
    if (b != null) {
      _dateB = b.birthDate;
      if (b.hour != null) {
        _timeB = TimeOfDay(hour: b.hour!, minute: b.minute ?? 0);
      }
      _placeB = b.place;
      _latBCtrl.text = b.latitude?.toStringAsFixed(4) ?? '';
      _lngBCtrl.text = b.longitude?.toStringAsFixed(4) ?? '';
    }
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
    if (widget.other != null) _compute();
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
    SpiritPerson person(DateTime date, TimeOfDay? time,
            TextEditingController lat, TextEditingController lng) =>
        SpiritPerson(
          id: '',
          firstName: '',
          birthDate: date,
          hour: time?.hour,
          minute: time?.minute,
          latitude: _number(lat),
          longitude: _number(lng),
        );
    setState(() {
      _aspects = pairAspects(
        pairChart(person(_dateA!, _timeA, _latACtrl, _lngACtrl),
            storedOffsetHours: _offsetA),
        pairChart(person(_dateB!, _timeB, _latBCtrl, _lngBCtrl)),
      );
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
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
                        }),
                    onMe: _autofillFromProfile),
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
                if (_aspects != null) ...[
                  const SizedBox(height: 22),
                  _summary(_aspects!),
                  const SizedBox(height: 18),
                  _aspectsList(_aspects!),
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
      ValueChanged<String> onPlace,
      {VoidCallback? onMe}) {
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
                // Keeps the time zone stored in the profile.
                if (p.istIch) onMe?.call();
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

  Widget _summary(List<PairAspect> aspects) {
    final easy = aspects.where((a) => a.easy).length;
    final open = aspects.length - easy;
    final tone = easy >= open
        ? 'Vieles geht bei euch von selbst.'
        : 'Ihr fordert euch heraus und könnt viel voneinander lernen.';
    PairAspect? ask;
    for (final a in aspects) {
      if (!a.easy && a.personal) {
        ask = a;
        break;
      }
    }
    return SpiritForYou(
      meaning: aspects.isEmpty
          ? 'Zwischen euren Planeten gibt es keine enge Verbindung. Das ist '
              'weder gut noch schlecht.'
          : 'Zwischen euren Planeten gibt es $easy leichte '
              '${easy == 1 ? 'Verbindung' : 'Verbindungen'} und $open, über '
              'die ihr reden solltet. $tone',
      today: ask == null
          ? 'Sag diesem Menschen heute eine Sache, die du an ihm schätzt.'
          : 'Stell diesem Menschen heute die Frage, die hier steht. Hör zu, '
              'ohne gleich zu antworten.',
      question: ask?.text,
      source: 'Horoskop zu zweit',
    );
  }

  Widget _aspectsList(List<PairAspect> aspects) {
    if (aspects.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Eure engsten Verbindungen',
            style: TextStyle(
                color: Color(0xFFBB85FF),
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text(
          'Zuerst steht der Planet von Person A, dann der von Person B. Wo '
          'die Geburtszeit fehlt, lassen wir den Mond weg.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 10),
        for (final a in aspects.take(15))
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${pairPlanetNames[a.planetA]}, ${a.aspect}, '
                  '${pairPlanetNames[a.planetB]}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  '${a.easy ? 'Läuft leicht' : 'Darüber reden'}, '
                  'Abweichung ${a.orb.toStringAsFixed(1).replaceAll('.', ',')}°',
                  style:
                      const TextStyle(color: Color(0xFFBB85FF), fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(a.text,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.4)),
              ],
            ),
          ),
      ],
    );
  }
}
