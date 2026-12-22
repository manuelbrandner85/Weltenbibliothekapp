// ♓ GEBURTSHOROSKOP 360° · Cinematic Visual-Chart mit Aspekten
//
// Klassisches Astrologie-Rad: Außen Tierkreis (12 Zeichen), innen Planeten an
// ihren Längengrad-Positionen, Aspekt-Linien (Konjunktion, Opposition, Trigon,
// Quadrat, Sextil) zwischen Planeten.
//
// Optional: Transit-Overlay (heutige Planetenpositionen als zweiter Ring).
// A tap on a planet opens its meaning. Lexicon, saved charts and charts for
// other people live in NatalChartToolScreen, linked at the end.

import 'package:weltenbibliothek/widgets/wb/wb_remote_picture.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/unified_storage_service.dart';
import '../../../data/astrology_houses.dart';
import '../../../data/geburt_extra_texte.dart';
import '../../../data/mondknoten.dart';
import '../../../data/spirit_tables.dart';
import '../../../services/birth_chart_texts.dart';
import '../../../services/lilith_chiron.dart';
import '../../../services/moon_calculator.dart' show calculateMoonSnapshot;
import '../../../services/natal_astrology_service.dart';
import '../../../services/personal_transits.dart';
import '../../../services/spirit_calculations/sterne_mond.dart';
import '../../../services/spirit_people.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/timezone_helper.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/personal_transits_panel.dart';
import '../../../widgets/energie/fuer_wen.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit/fachwort.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_pictures.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../ausbau/kraftort_heute_teile_screen.dart' show ortWaehlen;
import '../jahreslauf/sternnamen_screen.dart';
import 'haeuser_screen.dart';
import 'natal_chart_tool_screen.dart';
import '../../../widgets/restriction_gate.dart';

class BirthChart360Screen extends StatefulWidget {
  const BirthChart360Screen({super.key});

  @override
  State<BirthChart360Screen> createState() => _BirthChart360ScreenState();
}

class _BirthChart360ScreenState extends State<BirthChart360Screen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF09070A);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _accent = Color(0xFF9E38FF);
  static const Color _gold = Color(0xFFBB85FF);

  /// Local time at the birth place, noon without a birth time.
  DateTime? _birthDate;

  /// Somebody from "Meine Menschen"; null means the user.
  SpiritPerson? _person;

  bool _loaded = false;
  // v95: Geburtsort-Koordinaten fuer Haeuser-Berechnung
  double? _profileLat;
  double? _profileLng;
  double? _profileOffset;

  /// Name of the birth place that belongs to the date shown. A typed date
  /// does not take the place of the profile; it gets its own or none.
  String? _ortName;
  bool _hasTime = true;
  NatalChartResult? _chart;
  List<PersonalTransit> _today = const [];

  /// Signs in which each planet can stand, see [possibleSigns].
  Map<String, List<int>> _signs = const {};

  /// Only with birth time and place.
  Map<String, dynamic>? _houses;
  NatalChartResult? _transit;
  bool _showTransits = false;

  late final AnimationController _wheelCtrl;

  @override
  void initState() {
    super.initState();
    _wheelCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000));
    _prefillFromProfile();
  }

  void _choose(SpiritPerson? p) {
    setState(() => _person = p);
    _prefillFromProfile();
  }

  Future<void> _prefillFromProfile() async {
    final person = _person;
    final p = person?.alsProfil ??
        (await StorageService().loadEnergieProfile())?.forCalculation;
    // Somebody else may have been chosen meanwhile.
    if (!mounted || person != _person) return;
    setState(() => _loaded = true);
    if (p == null) {
      // Back to a user without a birth date: nothing to show.
      setState(() {
        _birthDate = null;
        _chart = null;
        _houses = null;
      });
      return;
    }
    _birthDate = birthLocal(p);
    _hasTime = birthTimeKnown(p);
    _profileLat = p.birthLatitude;
    _profileLng = p.birthLongitude;
    _profileOffset = p.timezoneOffsetHours;
    _ortName = p.birthPlace.trim().isEmpty ? null : p.birthPlace.trim();
    _compute();
  }

  /// A new date belongs to another birth: the place of the profile no longer
  /// fits, so it is cleared until a place is chosen.
  void _ortLeeren() {
    _profileLat = null;
    _profileLng = null;
    _profileOffset = null;
    _ortName = null;
  }

  Future<void> _ortWaehlen() async {
    final ort = await ortWaehlen(context,
        merken: false,
        wozu: 'Wo wurde dieser Mensch geboren? Der Ort bestimmt Zeitzone, '
            'Aszendent und Häuser. Er bleibt auf deinem Handy. Beim '
            'Eintippen fragt die App nur den freien Kartendienst '
            'OpenStreetMap nach dem Namen.');
    if (ort == null || !mounted) return;
    _profileLat = ort.lat;
    _profileLng = ort.lng;
    _profileOffset = null;
    _ortName = ort.name;
    if (_birthDate != null) _compute();
  }

  @override
  void dispose() {
    _wheelCtrl.dispose();
    super.dispose();
  }

  Future<TimeOfDay?> _askTime() => showTimePicker(
        context: context,
        helpText: 'Uhrzeit der Geburt',
        initialTime:
            TimeOfDay.fromDateTime(_birthDate ?? DateTime(1990, 1, 1, 12)),
        builder: (ctx, child) => Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.dark(
                primary: _accent, onPrimary: Colors.white),
          ),
          child: child!,
        ),
      );

  void _setBirth(DateTime day, TimeOfDay? time) {
    _hasTime = time != null;
    _birthDate = DateTime(
        day.year, day.month, day.day, time?.hour ?? 12, time?.minute ?? 0);
    _compute();
  }

  Future<void> _switchTime(bool on) async {
    final day = _birthDate;
    if (day == null) {
      setState(() => _hasTime = on);
      return;
    }
    final time = on ? await _askTime() : null;
    if (!mounted || (on && time == null)) return;
    _setBirth(day, time);
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final d = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.dark(primary: _accent, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (d == null || !mounted) return;
    final time = _hasTime ? await _askTime() : null;
    if (!mounted) return;
    final b = _birthDate;
    if (b == null || b.year != d.year || b.month != d.month || b.day != d.day) {
      _ortLeeren();
    }
    _setBirth(d, time);
  }

  DateTime get _birthUtc => TimezoneHelper.birthMomentUtc(
        local: _birthDate!,
        latitude: _profileLat,
        longitude: _profileLng,
        storedOffsetHours: _profileOffset,
      );

  void _compute() {
    HapticFeedback.mediumImpact();
    final birth = _birthUtc;
    final chart = NatalAstrology.compute(birthDateUtc: birth);
    final transit =
        NatalAstrology.compute(birthDateUtc: DateTime.now().toUtc());
    final lat = _profileLat;
    final lng = _profileLng;
    setState(() {
      _chart = chart;
      _today = personalTransits(
        birthUtc: birth,
        timeKnown: _hasTime,
        latitude: lat,
        longitude: lng,
        now: DateTime.now(),
      );
      _signs = {
        for (final p in kPlanetNames)
          p: possibleSigns(p, birth, timeKnown: _hasTime),
      };
      _houses = _hasTime && lat != null && lng != null
          ? NatalAstrology.calculateHouses(
              birthDateUtc: birth, latitude: lat, longitude: lng)
          : null;
      _transit = transit;
    });
    _wheelCtrl.forward(from: 0);
  }

  Future<void> _save() async {
    if (_chart == null) return;
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'birth_chart',
      summary:
          '♓ $_birthText · Sonne in ${kZodiacSigns[_chart!.planets["sun"]!.sign]}',
      result: {
        'birth_date': _birthDate!.toIso8601String(),
        'planets': _chart!.planets.map((k, v) => MapEntry(k, v.toJson())),
      },
      onlyHere: _person != null,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved != null
          ? 'Geburtshoroskop gespeichert'
          : 'Speichern fehlgeschlagen'),
      backgroundColor: _accent,
    ));
  }

  String get _birthText {
    final b = _birthDate;
    if (b == null) return 'Geburtsdatum wählen';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(b.day)}.${two(b.month)}.${b.year}'
        '${_hasTime ? ' ${two(b.hour)}:${two(b.minute)}' : ''}';
  }

  int? get _moonSign => _hasTime ? _chart!.planets['moon']!.sign : null;

  /// "Stier", or "Stier oder Zwillinge" when the birth time is missing.
  String _signText(String planet) =>
      _signs[planet]!.map((s) => kZodiacSigns[s]).join(' oder ');

  Map<String, int> get _planetHouses =>
      (_houses?['planetHouses'] as Map?)?.cast<String, int>() ?? const {};

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Geburtshoroskop 360°',
        actions: [
          if (_chart != null) ...[
            IconButton(
              icon: Icon(
                  _showTransits
                      ? Icons.layers_clear_rounded
                      : Icons.layers_rounded,
                  color: _showTransits ? _gold : Colors.white70),
              tooltip: _showTransits
                  ? 'Nur Geburt zeigen'
                  : 'Planeten von heute zeigen',
              onPressed: () {
                HapticFeedback.selectionClick();
                setState(() => _showTransits = !_showTransits);
              },
            ),
            IconButton(
              icon: const Icon(Icons.bookmark_added_rounded, color: _gold),
              tooltip: 'Speichern',
              onPressed: _save,
            ),
          ],
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const WBBoxDecoration(
              world: WBWorld.energie,
              gradient: RadialGradient(
                center: Alignment(0, -0.3),
                radius: 1.5,
                colors: [Color(0x551A237E), Color(0x3306040F), _bgDark],
              ),
            ),
          ),
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 50)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
              child: Column(children: [
                SizedBox(
                  width: double.infinity,
                  child: FuerWen(person: _person, onGewaehlt: _choose),
                ),
                const SizedBox(height: 4),
                if (_chart != null) ...[
                  PersonalTransitsPanel(transits: _today, timeKnown: _hasTime),
                  const SizedBox(height: 12),
                ] else if (_loaded) ...[
                  BirthDateHint(
                    text: 'Trag es in dein Profil ein, dann ist dein Horoskop '
                        'immer gleich da. Oder wähle unten ein Datum.',
                    onReturn: _prefillFromProfile,
                  ),
                  const SizedBox(height: 12),
                ],
                _birthDateCard(),
                const SizedBox(height: 12),
                if (_chart != null) ...[
                  _chartWheel(),
                  const SizedBox(height: 14),
                  SpiritForYou(
                    meaning: natalMeaning(
                      _chart!.planets['sun']!.sign,
                      moon: _moonSign,
                      ascendant:
                          (_houses?['ascendant'] as PlanetPosition?)?.sign,
                    ),
                    // Personal: from today's transits to this birth chart.
                    today: transitSchritt(_today) ??
                        natalStep(_chart!.planets['sun']!.sign,
                            moon: _moonSign),
                    question: natalQuestion,
                    source: 'Geburtshoroskop',
                  ),
                  RechenwegBox(
                    tool: 'Geburtshoroskop',
                    ueberlieferung: 'horoskop',
                    accent: const Color(0xFFBB85FF),
                    merken: _person == null,
                    schritte: [
                      RechenSchritt('Sonnenzeichen',
                          tierkreisName(_chart!.planets['sun']!.longitude),
                          rechnung:
                              tierkreisWeg(_chart!.planets['sun']!.longitude)),
                      if (_hasTime)
                        RechenSchritt('Mondzeichen',
                            tierkreisName(_chart!.planets['moon']!.longitude),
                            rechnung: tierkreisWeg(
                                _chart!.planets['moon']!.longitude)),
                      if (_houses?['ascendant'] case final PlanetPosition asc)
                        RechenSchritt('Aszendent', tierkreisName(asc.longitude),
                            rechnung: tierkreisWeg(asc.longitude)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _planetTable(),
                  const SizedBox(height: 14),
                  _aspectList(),
                  const SizedBox(height: 14),
                  _housesCard(),
                  const SizedBox(height: 14),
                ],
                if (_chart != null) ...[
                  _geburtsmondPanel(),
                  const SizedBox(height: 14),
                  _knotenPanel(),
                  const SizedBox(height: 14),
                  _lilithChironPanel(),
                  const SizedBox(height: 14),
                ],
                _linksPanel(),
              ]),
            ),
          ),
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }

  /// Both lunar nodes with sign and, when known, house.
  Widget _knotenPanel() {
    final lons = NatalAstrology.longitudesAtJd(
        NatalAstrology.julianDayFromUtc(_birthUtc));
    final asc = (_houses?['ascendant'] as PlanetPosition?)?.longitude;
    Widget knoten(String title, double lon, String Function(List<int>) text) {
      final signs = knotenZeichen(lon, exact: _hasTime);
      final house =
          asc == null ? null : houseFor(((lon - asc) % 360) ~/ 30 + 1);
      return _part(
        '$title: ${signs.map((s) => kZodiacSigns[s]).join(' oder ')}'
        '${house == null ? '' : ', ${house.name}'}',
        text(signs),
      );
    }

    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Deine Mondknoten',
              style: TextStyle(
                  color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(mondknotenErklaerung,
              style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
          knoten('Nordknoten', lons['north_node']!, nordknotenText),
          knoten('Südknoten', lons['south_node']!, suedknotenText),
          const SizedBox(height: 14),
          const AktenBildKarte(WBWorld.energie, mondknotenBild),
          const QuelleLink('Wikipedia: Mondknoten', mondknotenQuelle),
        ],
      ),
    );
  }

  /// The moon as it stood in the sky at birth.
  Widget _geburtsmondPanel() {
    final utc = _birthUtc;
    final moon = calculateMoonSnapshot(utc);
    const half = Duration(hours: 12);
    final sure = _hasTime ||
        calculateMoonSnapshot(utc.subtract(half)).phaseKey ==
            calculateMoonSnapshot(utc.add(half)).phaseKey;
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Der Mond bei deiner Geburt',
              style: TextStyle(
                  color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
          _part(
            '${moon.phaseLabel}, etwa ${moon.illuminationPercent} hell',
            geburtsmondTexte[moon.phaseKey]!,
          ),
          if (!sure)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                  'An diesem Tag wechselte die Mondphase. Ohne Geburtszeit '
                  'gilt das Ergebnis für die Mittagszeit.',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5)),
            ),
        ],
      ),
    );
  }

  Widget _lilithChironPanel() {
    final utc = _birthUtc;
    final asc = (_houses?['ascendant'] as PlanetPosition?)?.longitude;
    Widget punkt(String title, double? Function(DateTime) at,
        String Function(List<int>) text) {
      final lon = at(utc);
      if (lon == null) {
        return _part(title, 'Für dieses Jahr fehlen uns die Bahndaten.');
      }
      final signs = moeglicheZeichen(utc, at, zeitBekannt: _hasTime);
      final house =
          asc == null ? null : houseFor(((lon - asc) % 360) ~/ 30 + 1);
      return _part(
        '$title: ${signs.map((s) => kZodiacSigns[s]).join(' oder ')}'
        '${house == null ? '' : ', ${house.name}'}',
        text(signs),
      );
    }

    const klein = TextStyle(color: Colors.white, fontSize: 14, height: 1.5);
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lilith und Chiron',
              style: TextStyle(
                  color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
          punkt('Lilith', lilithLaenge, lilithText),
          const SizedBox(height: 6),
          const Text(lilithErklaerung, style: klein),
          punkt('Chiron', chironLaenge, chironText),
          const SizedBox(height: 6),
          const Text(chironErklaerung, style: klein),
          const SizedBox(height: 8),
          const QuelleLink('Wikipedia: Lilith in der Astrologie', lilithQuelle),
          const QuelleLink('Wikipedia: Chiron', chironQuelle),
        ],
      ),
    );
  }

  Widget _linksPanel() => WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        child: Column(children: [
          _link(Icons.menu_book, 'Nachschlagen',
              'Was Zeichen und Planeten bedeuten', 2),
          WBLinkRow(
            accent: _gold,
            link: WBTodayLink(
              icon: Icons.home_rounded,
              label: 'Die zwölf Häuser',
              sub: 'Wofür jedes Feld im Horoskop steht',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => HaeuserScreen(planetHouses: _planetHouses),
                ),
              ),
            ),
          ),
          WBLinkRow(
            accent: _gold,
            link: WBTodayLink(
              icon: Icons.public_rounded,
              label: 'Planetennamen und alte Sternkarten',
              sub: 'Woher die Namen und die Wochentage kommen',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const SternnamenScreen()),
              ),
            ),
          ),
          _link(Icons.history, 'Gespeicherte Horoskope', 'Ansehen oder löschen',
              1),
          _link(Icons.person_add, 'Horoskop für jemand anderen',
              'Mit Geburtsort, zum Speichern', 0),
        ]),
      );

  WBLinkRow _link(IconData icon, String label, String sub, int tab) =>
      WBLinkRow(
        accent: _gold,
        link: WBTodayLink(
          icon: icon,
          label: label,
          sub: sub,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => NatalChartToolScreen(initialTab: tab),
            ),
          ),
        ),
      );

  void _openPlanet(String planet) {
    HapticFeedback.selectionClick();
    Map<String, dynamic> row(String category, String key) =>
        spiritTableFallback('astrology_meanings', category: category)
            .firstWhere((r) => r['key'] == key);
    String words(Map<String, dynamic> r) =>
        (r['keywords'] as List).take(3).join(', ');
    final p = row('planet', planet);
    final label = kPlanetLabels[planet]!;
    final signs = _signs[planet]!;
    final house = houseFor(_planetHouses[planet] ?? 0);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF141016),
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$label in ${_signText(planet)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              if (signs.length > 1)
                _part(
                    'Zwei Zeichen sind möglich',
                    'An diesem Tag gab es einen Wechsel. Mit der Geburtszeit '
                        'zeigt sich, welches Zeichen stimmt.'),
              _part('Dafür steht: $label',
                  '${p['short_text']} ${p['deep_text']}'),
              for (final s in signs.map((s) => row('sign', '$s')))
                _part(
                  'Im Zeichen ${s['title']}',
                  'Deine Themen hier: ${words(p)}. Du lebst sie mit: '
                      '${words(s)}. '
                      '${planet == 'sun' ? s['deep_text'] : s['short_text']}',
                ),
              if (house != null)
                _part('Im Lebensbereich: ${house.name}', house.text),
              if (p['shadow_text'] != null)
                _part('Darauf kannst du achten', '${p['shadow_text']}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _part(String title, String text) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: _gold, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(text,
                style: const TextStyle(
                    color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5)),
          ],
        ),
      );

  void _tapWheel(Offset at, Size size) {
    String? hit;
    var best = 28.0;
    for (final e in _chart!.planets.entries) {
      final d =
          (_ZodiacWheelPainter.planetAt(size, e.value.longitude) - at).distance;
      if (d < best) {
        best = d;
        hit = e.key;
      }
    }
    if (hit != null) _openPlanet(hit);
  }

  Widget _birthDateCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Geburtszeitpunkt',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _accent.withValues(alpha: 0.4)),
                    ),
                    child: Row(children: [
                      Icon(Icons.calendar_month_rounded,
                          color: _gold, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_birthText,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: _ortWaehlen,
                borderRadius: BorderRadius.circular(10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(children: [
                    const Icon(Icons.place, color: _gold, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _ortName == null
                            ? (_profileLat == null
                                ? 'Geburtsort fehlt. Tippe hier, um ihn zu '
                                    'wählen. Ohne Ort gibt es keinen '
                                    'Aszendenten und keine Häuser.'
                                : 'Geburtsort gewählt')
                            : 'Geburtsort: $_ortName',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.4),
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: Colors.white54, size: 20),
                  ]),
                ),
              ),
            ),
            Row(children: [
              const Expanded(
                child: Text('Genaue Uhrzeit bekannt',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ),
              Switch(
                value: _hasTime,
                onChanged: _switchTime,
                activeColor: _accent,
              ),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _birthDate == null ? _pickDate : _compute,
                icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                label: const Text('Horoskop berechnen',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 0)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _chartWheel() {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0xCC000000),
              blurRadius: 22,
              offset: Offset(4, 10),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (_, box) => Stack(
            fit: StackFit.expand,
            children: [
              WBRemotePicture(
                'assets/images/spirit/scene_brass.webp',
                width: box.maxWidth,
                height: box.maxHeight,
                fallback: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF5E5238),
                  ),
                ),
              ),
              Padding(
                // Inside the raised rim of the disc.
                padding: EdgeInsets.all(box.maxWidth * 0.035),
                child: AnimatedBuilder(
                  animation: _wheelCtrl,
                  builder: (_, __) => GestureDetector(
                    onTapUp: (d) => _tapWheel(
                        d.localPosition, Size.square(box.maxWidth * 0.93)),
                    child: CustomPaint(
                      painter: _ZodiacWheelPainter(
                        chart: _chart!,
                        transit: _showTransits ? _transit : null,
                        reveal: _wheelCtrl.value,
                        accent: _accent,
                        gold: _gold,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // v95: Haeuser-Card. Erfordert Geburtsort-Koordinaten -- ohne wird
  // ein erklaerender Hinweis statt der Haeuser angezeigt.
  Widget _housesCard() {
    final houses = _houses;
    if (houses == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Color(0xFFBB85FF).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Color(0xFFBB85FF).withValues(alpha: 0.4)),
        ),
        child: Row(children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFBB85FF), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _hasTime
                  ? 'Für Aszendent und Häuser wähle oben den Geburtsort.'
                  : 'Aszendent und Häuser brauchen die genaue Geburtszeit.',
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.45),
            ),
          ),
        ]),
      );
    }
    final asc = houses['ascendant'] as PlanetPosition;
    final mc = houses['midheaven'] as PlanetPosition;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Häuser (Equal-House)',
              style: TextStyle(
                  color: _gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0)),
          const SizedBox(height: 10),
          _angleRow('Aszendent', kZodiacSigns[asc.sign],
              '${asc.degree.toStringAsFixed(1)}°'),
          _angleRow('Medium Coeli', kZodiacSigns[mc.sign],
              '${mc.degree.toStringAsFixed(1)}°'),
          const SizedBox(height: 10),
          const Text('Planeten in Häusern',
              style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _planetHouses.entries.map((e) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${kPlanetGlyphs[e.key]} ${kPlanetLabels[e.key]} → ${e.value}. Haus',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _angleRow(String label, String sign, String deg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700)),
          const Spacer(),
          Text('$sign · $deg',
              style: const TextStyle(
                  color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  static Color _aspectColor(int winkel, Color gold) => switch (winkel) {
        0 => gold,
        180 => Colors.redAccent,
        120 => Colors.greenAccent,
        90 => Colors.orangeAccent,
        _ => Colors.cyanAccent,
      };

  /// The lines of the wheel as a list: planet, aspect, planet, orb, meaning.
  Widget _aspectList() {
    final list = geburtsAspekte(_chart!.planets, zeitBekannt: _hasTime);
    String grad(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')}°';
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aspekte',
              style: TextStyle(
                  color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text(
              'Die Linien im Rad, hier als Liste. Ein Aspekt ist ein '
              'besonderer Winkel zwischen zwei Planeten. Tippe auf ein '
              'unterstrichenes Wort, dann erklären wir es.',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                  'Zwischen deinen Planeten gibt es keinen der fünf '
                  'großen Aspekte.',
                  style: TextStyle(color: Colors.white, fontSize: 15)),
            ),
          for (final a in list)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6, right: 10),
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _aspectColor(a.art.winkel, _gold),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: [
                            Text(kPlanetLabels[a.a] ?? a.a,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            Fachwort(a.art.name,
                                erklaerung: a.art.erklaerung,
                                style: TextStyle(
                                    color: _aspectColor(a.art.winkel, _gold),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            Text(kPlanetLabels[a.b] ?? a.b,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                        Row(children: [
                          Fachwort('Orbis',
                              erklaerung: orbisErklaerung,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          Text(
                              ' ${grad(a.orbis)}'
                              '${a.unsicher ? ' (ohne Geburtszeit unsicher)' : ''}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ]),
                        Text(a.bedeutung,
                            style: const TextStyle(
                                color: Color(0xFFF3ECE0),
                                fontSize: 15,
                                height: 1.45)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _planetTable() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(children: [
            const Text('Deine Planeten',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Tippe auf einen Planeten, hier oder im Rad.',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            for (final p in kPlanetNames) _planetRow(p),
            const SizedBox(height: 10),
            Text(
              _showTransits
                  ? 'Innen: Geburt · Außen: Planeten von heute'
                  : 'Tippe oben auf das Ebenen-Symbol, um die Planeten von heute zu sehen',
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                  fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
      ),
    );
  }

  Widget _planetRow(String p) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _openPlanet(p),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              WBRemotePicture(
                wbPlanetAsset(p)!,
                width: 30,
                height: 30,
                fallback: const SizedBox.square(dimension: 30),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('${kPlanetLabels[p]} in ${_signText(p)}',
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
              // Without a birth time the moon can be several degrees off.
              if (_hasTime || p != 'moon')
                Text('${_chart!.planets[p]!.degree.toStringAsFixed(1)}°',
                    style: const TextStyle(color: _gold, fontSize: 14)),
              const Icon(Icons.chevron_right, color: Colors.white54, size: 20),
            ]),
          ),
        ),
      );
}

// ── PAINTER: Zodiac Wheel + Planeten + Aspekte ───────────────────────────────
class _ZodiacWheelPainter extends CustomPainter {
  final NatalChartResult chart;
  final NatalChartResult? transit;
  final double reveal; // 0..1 Animation
  final Color accent;
  final Color gold;

  _ZodiacWheelPainter({
    required this.chart,
    required this.transit,
    required this.reveal,
    required this.accent,
    required this.gold,
  }) : super(repaint: WBPictures.changes);

  /// Engraved lines.
  static const _ink = Color(0xFF141016);

  static const _signColors = [
    Color(0xFFE53935),
    Color(0xFF8D6E63),
    Color(0xFFFDD835),
    Color(0xFF42A5F5),
    Color(0xFFFF7043),
    Color(0xFF66BB6A),
    Color(0xFF9E38FF),
    Color(0xFF871AB5),
    Color(0xFFEF6C00),
    Color(0xFF4E342E),
    Color(0xFF1EDCF4),
    Color(0xFF7C4DFF),
  ];

  static double _radius(Size size) => math.min(size.width, size.height) / 2 - 8;

  /// Middle of the disc of a planet at [longitude].
  static Offset planetAt(Size size, double longitude) {
    final angle = _degreeToAngle(longitude);
    return size.center(Offset.zero) +
        Offset(math.cos(angle), math.sin(angle)) * (_radius(size) * 0.78);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = _radius(size);
    final outerR = maxR;
    final signR = maxR - 16;
    final innerR = maxR * 0.7;
    final transitR = maxR * 0.88;

    // 1. Außen-Ring: Zeichen-Sektoren als Tortenstücke
    for (int i = 0; i < 12; i++) {
      final startAngle = _signStartAngle(i);
      const sweep = math.pi / 6;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = _signColors[i].withValues(alpha: 0.10 * reveal);
      canvas.drawArc(Rect.fromCircle(center: center, radius: outerR),
          startAngle, sweep, true, paint);
      // Trennlinie
      final lineEnd =
          center + Offset(math.cos(startAngle), math.sin(startAngle)) * outerR;
      canvas.drawLine(
          center,
          lineEnd,
          Paint()
            ..color = _ink.withValues(alpha: 0.75)
            ..strokeWidth = 1.1);
      // Zeichen-Glyph
      final glyphAngle = startAngle + sweep / 2;
      final glyphPos =
          center + Offset(math.cos(glyphAngle), math.sin(glyphAngle)) * signR;
      final tp = TextPainter(
        text: TextSpan(
            text: kZodiacGlyphs[i],
            style: TextStyle(
                fontFamily: kWBSymbolFamily,
                color: _ink.withValues(alpha: reveal),
                fontSize: maxR * 0.1,
                fontWeight: FontWeight.bold,
                // Lit lower edge of the engraving.
                shadows: const [
                  Shadow(color: Color(0x80FFE9B8), offset: Offset(0.8, 0.8)),
                ])),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, glyphPos - Offset(tp.width / 2, tp.height / 2));
    }

    // 2. Inner-Kreis (Erde)
    canvas.drawCircle(center, innerR, Paint()..color = const Color(0xD914110C));
    canvas.drawCircle(
        center,
        innerR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = gold.withValues(alpha: 0.7 * reveal));

    // Grad-Markierungen (alle 5°)
    for (int d = 0; d < 360; d += 5) {
      final angle = _degreeToAngle(d.toDouble());
      final isMajor = d % 30 == 0;
      final r1 = innerR + (isMajor ? 0 : 4);
      final r2 = innerR + (isMajor ? 10 : 7);
      final p1 = center + Offset(math.cos(angle), math.sin(angle)) * r1;
      final p2 = center + Offset(math.cos(angle), math.sin(angle)) * r2;
      canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = _ink.withValues(alpha: isMajor ? 0.9 : 0.6 * reveal)
            ..strokeWidth = isMajor ? 1 : 0.5);
    }

    // 3. Aspekt-Linien (Verbindungen zwischen Planeten in bestimmten Winkeln)
    final pos = chart.planets;
    final entries = pos.entries.toList();
    for (int i = 0; i < entries.length; i++) {
      for (int j = i + 1; j < entries.length; j++) {
        final lon1 = entries[i].value.longitude;
        final lon2 = entries[j].value.longitude;
        final art = aspektZwischen(lon1, lon2);
        final Color? aspectColor = art == null
            ? null
            : _BirthChart360ScreenState._aspectColor(art.winkel, gold);
        final aspectAlpha = switch (art?.winkel) {
          0 => 0.6,
          180 || 120 => 0.5,
          90 => 0.4,
          _ => 0.35,
        };
        if (aspectColor != null) {
          final a1 = _degreeToAngle(lon1);
          final a2 = _degreeToAngle(lon2);
          final p1 = center + Offset(math.cos(a1), math.sin(a1)) * innerR;
          final p2 = center + Offset(math.cos(a2), math.sin(a2)) * innerR;
          canvas
            ..drawLine(
                p1 + const Offset(0.8, 1.6),
                p2 + const Offset(0.8, 1.6),
                Paint()
                  ..color = Color.fromRGBO(0, 0, 0, 0.7 * reveal)
                  ..strokeWidth = 1.6)
            ..drawLine(
                p1,
                p2,
                Paint()
                  ..color =
                      Color.lerp(aspectColor, const Color(0xFF6E5A3A), 0.3)!
                          .withValues(alpha: (aspectAlpha + 0.25) * reveal)
                  ..strokeWidth = 1.3);
        }
      }
    }

    // 4. Planeten an ihren Positionen
    for (final e in pos.entries) {
      final pPos = planetAt(size, e.value.longitude);
      if (!craftPlanet(canvas, e.key, pPos, 13, opacity: reveal)) {
        canvas.drawCircle(pPos, 13,
            Paint()..color = const Color(0xFF4A4038).withValues(alpha: reveal));
      }
      // Sign of the planet further in, engraved into the dark disc.
      final out = (pPos - center) / (pPos - center).distance;
      _glyph(canvas, kPlanetGlyphs[e.key] ?? '', center + out * (maxR * 0.62),
          gold.withValues(alpha: reveal));
    }

    // 5. Transit-Overlay (heute)
    if (transit != null) {
      for (final e in transit!.planets.entries) {
        final angle = _degreeToAngle(e.value.longitude);
        final tPos =
            center + Offset(math.cos(angle), math.sin(angle)) * transitR;
        // Today's planets stand on a narrow ring in the accent colour.
        canvas.drawCircle(
            tPos, 11, Paint()..color = accent.withValues(alpha: 0.85 * reveal));
        if (!craftPlanet(canvas, e.key, tPos, 9, opacity: reveal)) {
          canvas.drawCircle(
              tPos,
              9,
              Paint()
                ..color = const Color(0xFF4A4038).withValues(alpha: reveal));
        }
      }
    }

    // 6. Zentrum: Sonne
    if (pos['sun'] != null) {
      craftPlanet(canvas, 'sun', center, 16, opacity: reveal);
    }
  }

  void _glyph(Canvas canvas, String text, Offset at, Color color) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              fontFamily: kWBSymbolFamily,
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  // Konversion: Longitude → Mathematik-Winkel (im Tierkreis 0° = links/Aszendent, gegen-Uhr)
  // Astrologisch konventionell: 0° Widder oben/rechts, Bewegung gegen Uhrzeigersinn.
  // Hier: 0° = 9 Uhr Position (Aszendent links), und wir gehen mit Sonnenrichtung.
  double _signStartAngle(int signIndex) {
    // signIndex 0=Widder. Wir platzieren Widder rechts-mittig, dann gegen-Uhr durch die Zeichen.
    // canvas 0° ist rechts, +pi/2 = unten. astro 0° (Widder-Anfang) → canvas-Winkel π (links)
    // sodass das Chart Aszendent-links ist.
    final astroDeg = signIndex * 30.0;
    return _degreeToAngle(astroDeg);
  }

  static double _degreeToAngle(double astroDeg) {
    // Aszendent rechts (0° = 0 Uhrzeit-Position):
    // canvas: 0 = right, π/2 = down, π = left, 3π/2 = up
    // Wir wollen astro 0° = canvas π (links) und Bewegung gegen Uhr → +
    return math.pi + (astroDeg * math.pi / 180);
  }

  @override
  bool shouldRepaint(_ZodiacWheelPainter old) =>
      old.chart != chart || old.transit != transit || old.reveal != reveal;
}

// ── PAINTER: Chart-Orbs ──────────────────────────────────────────────────────
