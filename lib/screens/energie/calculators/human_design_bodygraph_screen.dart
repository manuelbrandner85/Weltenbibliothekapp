// 🌀 HUMAN DESIGN BODY-GRAPH · Cinematic Visual Type + 9 Centers + Aspects
//
// Klassischer HD-Körpergraph mit 9 Energie-Zentren an konventionellen Positionen,
// definierte vs undefinierte Zentren visuell unterschieden.
// Type/Authority/Strategy/Profile prominent + Erklärungstexte und Übungen.
// Lexicon, saved charts and charts for other people live in
// HumanDesignToolScreen, linked at the end.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/unified_storage_service.dart';
import '../../../data/hd_coaching.dart';
import '../../../data/spirit_tables.dart';
import '../../../services/birth_chart_texts.dart';
import '../../../services/human_design_service.dart';
import '../../../services/personal_transits.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/timezone_helper.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/personal_transits_panel.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'human_design_tool_screen.dart';

class HumanDesignBodyGraphScreen extends StatefulWidget {
  const HumanDesignBodyGraphScreen({super.key});

  @override
  State<HumanDesignBodyGraphScreen> createState() =>
      _HumanDesignBodyGraphScreenState();
}

class _HumanDesignBodyGraphScreenState extends State<HumanDesignBodyGraphScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF0A080B);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFFA855F7);
  static const Color _accent = Color(0xFFA855F7);
  static const Color _gold = Color(0xFFC79AFF);

  /// Local time at the birth place, noon without a birth time.
  DateTime? _birthDate;
  bool _loaded = false;
  bool _hasTime = true;
  double? _lat;
  double? _lng;
  double? _storedOffset;
  Size _graphSize = Size.zero;
  HumanDesignResult? _hd;

  late final AnimationController _revealCtrl;

  @override
  void initState() {
    super.initState();
    _revealCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000));
    _prefillFromProfile();
  }

  Future<void> _prefillFromProfile() async {
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (!mounted) return;
    setState(() => _loaded = true);
    if (p == null) return;
    _birthDate = birthLocal(p);
    _hasTime = birthTimeKnown(p);
    _lat = p.birthLatitude;
    _lng = p.birthLongitude;
    _storedOffset = p.timezoneOffsetHours;
    _compute();
  }

  @override
  void dispose() {
    _revealCtrl.dispose();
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
                primary: _primary, onPrimary: Colors.white),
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
          colorScheme: const ColorScheme.dark(
              primary: _primary, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (d == null || !mounted) return;
    final time = _hasTime ? await _askTime() : null;
    if (!mounted) return;
    _setBirth(d, time);
  }

  // v95: Tap auf ein Center oeffnet ein Info-Sheet mit der Deutung
  // (definiert vs. offen). Position-Lookup matched die _BodyGraphPainter-
  // Konstanten so gut wie moeglich.
  void _handleCenterTap(Offset local) {
    if (_hd == null) return;
    final ctx = context;
    final w = _graphSize.width;
    final h = _graphSize.height;
    final positions = <String, Offset>{
      'head': Offset(w * 0.5, h * 0.08),
      'ajna': Offset(w * 0.5, h * 0.22),
      'throat': Offset(w * 0.5, h * 0.37),
      'g': Offset(w * 0.5, h * 0.55),
      'heart': Offset(w * 0.75, h * 0.55),
      'spleen': Offset(w * 0.18, h * 0.65),
      'solar_plexus': Offset(w * 0.82, h * 0.65),
      'sacral': Offset(w * 0.5, h * 0.75),
      'root': Offset(w * 0.5, h * 0.92),
    };
    String? hit;
    double bestDist = 40;
    positions.forEach((key, pos) {
      final d = (pos - local).distance;
      if (d < bestDist) {
        bestDist = d;
        hit = key;
      }
    });
    if (hit == null) return;
    HapticFeedback.lightImpact();
    final isDefined = _hd!.definedCenters.contains(hit);
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (_) => _CenterInfoSheet(
          centerKey: hit!, isDefined: isDefined, accent: _gold),
    );
  }

  void _compute() {
    HapticFeedback.mediumImpact();
    final result = HumanDesign.compute(
      birthDateUtc: TimezoneHelper.birthMomentUtc(
        local: _birthDate!,
        latitude: _lat,
        longitude: _lng,
        storedOffsetHours: _storedOffset,
      ),
    );
    setState(() => _hd = result);
    _revealCtrl.forward(from: 0);
  }

  Future<void> _save() async {
    if (_hd == null) return;
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'human_design',
      summary: '🌀 $_typeLabel · ${_hd!.profile} · $_authorityLabel',
      result: {
        'birth_date': _birthDate!.toIso8601String(),
        'type': _hd!.type,
        'authority': _hd!.authority,
        'strategy': _hd!.strategy,
        'profile': _hd!.profile,
        'defined_centers': _hd!.definedCenters.toList(),
        'defined_gates': _hd!.definedGates.toList(),
      },
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved != null
          ? '🌀 Karte gespeichert'
          : '⚠️ Speichern fehlgeschlagen'),
      backgroundColor: _primary,
    ));
  }

  String get _typeLabel => kHdTypeLabels[_hd!.type] ?? _hd!.type;
  String get _authorityLabel =>
      kHdAuthorityLabels[_hd!.authority] ?? _hd!.authority;
  String get _strategyLabel =>
      kHdStrategyLabels[_hd!.strategy] ?? _hd!.strategy;

  String _typeEmoji(String type) {
    switch (type) {
      case 'manifestor':
        return '⚡';
      case 'generator':
        return '🔥';
      case 'manifesting_generator':
        return '⚡🔥';
      case 'projector':
        return '👁️';
      case 'reflector':
        return '🌙';
      default:
        return '🌀';
    }
  }

  String get _birthText {
    final b = _birthDate;
    if (b == null) return 'Geburtsdatum wählen';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(b.day)}.${two(b.month)}.${b.year}'
        '${_hasTime ? ' ${two(b.hour)}:${two(b.minute)}' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Human Design',
        actions: [
          if (_hd != null)
            IconButton(
              icon: const Icon(Icons.bookmark_added_rounded, color: _gold),
              tooltip: 'Karte speichern',
              onPressed: _save,
            ),
        ],
      ),
      body: Stack(fit: StackFit.expand, children: [
        Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            gradient: RadialGradient(
              center: Alignment(0, -0.3),
              radius: 1.5,
              colors: [Color(0x4400796B), Color(0x33041A1F), _bgDark],
            ),
          ),
        ),
        const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 38)),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
            child: Column(children: [
              if (_loaded && _hd == null) ...[
                BirthDateHint(
                  text: 'Trag es in dein Profil ein, dann ist deine Karte '
                      'immer gleich da. Oder wähle unten ein Datum.',
                  onReturn: _prefillFromProfile,
                ),
                const SizedBox(height: 12),
              ],
              _birthCard(),
              const SizedBox(height: 12),
              if (_hd != null) ...[
                _typeCard(),
                const SizedBox(height: 12),
                SpiritForYou(
                  meaning: hdMeaning(_hd!.type, _hd!.authority),
                  today: hdStep(_hd!.type),
                  question: hdQuestion,
                  source: 'Human Design',
                ),
                const SizedBox(height: 12),
                _bodyGraphCard(),
                const SizedBox(height: 12),
                _meaningPanel(),
                const SizedBox(height: 12),
                _detailsCard(),
                const SizedBox(height: 12),
              ],
              _linksPanel(),
            ]),
          ),
        ),
        const IgnorePointer(child: WBVignette()),
      ]),
    );
  }

  Widget _meaningPanel() {
    Map<String, dynamic> row(String category, String key) =>
        spiritTableFallback('hd_meanings', category: category)
            .firstWhere((r) => r['key'] == key);
    final type = row('type', _hd!.type);
    final authority = row('authority', _hd!.authority);
    final coaching = hdCoaching.firstWhere((c) => c.key == _hd!.type);
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _part('Dein Typ: $_typeLabel', [
            type['deep_text'],
            if (type['shadow_text'] != null) type['shadow_text'],
          ]),
          _part('Deine Autorität: $_authorityLabel', [authority['deep_text']]),
          _part('Dein Profil: ${_hd!.profile}', [hdProfileText(_hd!.profile)]),
          _part('Übungen für deinen Typ',
              [for (final u in coaching.uebungen) '• $u']),
        ],
      ),
    );
  }

  Widget _part(String title, List<Object?> texts) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: _gold, fontSize: 16, fontWeight: FontWeight.w600)),
            for (final t in texts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('$t',
                    style: const TextStyle(
                        color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5)),
              ),
          ],
        ),
      );

  Widget _linksPanel() => WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        child: Column(children: [
          _link(Icons.menu_book, 'Nachschlagen', 'Alle Typen, Zentren und Tore',
              2),
          _link(Icons.fitness_center, 'Übungen für alle Typen',
              'Auch für Familie und Freunde', 3),
          _link(
              Icons.history, 'Gespeicherte Karten', 'Ansehen oder löschen', 1),
          _link(Icons.person_add, 'Karte für jemand anderen',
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
              builder: (_) => HumanDesignToolScreen(initialTab: tab),
            ),
          ),
        ),
      );

  Widget _birthCard() {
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
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _primary.withValues(alpha: 0.4)),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_month_rounded, color: _gold, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_birthText,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ),
                  Icon(Icons.edit_rounded, color: _primary, size: 16),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              const Expanded(
                child: Text('Genaue Geburtszeit bekannt',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ),
              Switch(
                value: _hasTime,
                onChanged: _switchTime,
                activeColor: _primary,
              ),
            ]),
            Text(
                _hasTime
                    ? 'Schon eine Stunde Unterschied kann dein Profil ändern.'
                    : 'Ohne Geburtszeit ist die Karte für 12 Uhr mittags '
                        'berechnet. Typ und Profil können anders sein.',
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _birthDate == null ? _pickDate : _compute,
                icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                label: const Text('Body-Graph berechnen',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 0)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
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

  Widget _typeCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [
                _primary.withValues(alpha: 0.3),
                _accent.withValues(alpha: 0.1)
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _primary.withValues(alpha: 0.4)),
          ),
          child: Column(children: [
            WBEmojiIcon(_typeEmoji(_hd!.type), size: 56),
            const SizedBox(height: 6),
            ShaderMask(
              shaderCallback: (r) =>
                  const LinearGradient(colors: [_gold, _primary])
                      .createShader(r),
              child: Text(_typeLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0)),
            ),
            const SizedBox(height: 6),
            Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _chip(_hd!.profile, _accent),
                  _chip(_authorityLabel, _gold),
                  _chip('${_hd!.definedCenters.length} Zentren', _primary),
                  _chip('${_hd!.definedGates.length} Tore', Colors.greenAccent),
                ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _gold.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Icon(Icons.flag_rounded, color: _gold, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Strategie: $_strategyLabel',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 14, fontWeight: FontWeight.bold)),
      );

  Widget _bodyGraphCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(children: [
            const Text('Body-Graph · 9 Zentren',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 0.78,
              child: AnimatedBuilder(
                animation: _revealCtrl,
                builder: (_, __) => GestureDetector(
                  onTapDown: (d) => _handleCenterTap(d.localPosition),
                  child: LayoutBuilder(
                    builder: (_, box) {
                      _graphSize = box.biggest;
                      return CustomPaint(
                        size: box.biggest,
                        painter: _BodyGraphPainter(
                          defined: _hd!.definedCenters,
                          definedGates: _hd!.definedGates,
                          definedChannels: _hd!.definedChannels,
                          reveal: _revealCtrl.value,
                          gold: _gold,
                          accent: _accent,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Gefüllt = definiert (konsistente Energie) · Hohl = undefiniert (offen für Einflüsse)',
              style: TextStyle(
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

  Widget _detailsCard() {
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
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Deine Definition',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _detailRow('Definierte Zentren',
                _hd!.definedCenters.map((c) => _centerLabel(c)).join(' · ')),
            const SizedBox(height: 6),
            _detailRow('Aktive Tore', _hd!.definedGates.toList()..sort()),
            const SizedBox(height: 6),
            _detailRow('Aktive Kanäle',
                _hd!.definedChannels.map((c) => '${c[0]}↔${c[1]}').join(' · ')),
          ]),
        ),
      ),
    );
  }

  Widget _detailRow(String label, dynamic value) {
    final str = value is List
        ? (value.isEmpty ? '—' : value.join(', '))
        : value.toString();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              color: Colors.white60, fontSize: 14, letterSpacing: 0)),
      const SizedBox(height: 2),
      Text(str.isEmpty ? '—' : str,
          style:
              const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
    ]);
  }

  String _centerLabel(String code) =>
      const {
        'head': 'Kopf',
        'ajna': 'Ajna',
        'throat': 'Kehle',
        'g': 'G-Zentrum',
        'heart': 'Herz/Ego',
        'spleen': 'Milz',
        'solar_plexus': 'Solar-Plexus',
        'sacral': 'Sakral',
        'root': 'Wurzel',
      }[code] ??
      code;
}

// ── PAINTER: Body-Graph ──────────────────────────────────────────────────────
class _BodyGraphPainter extends CustomPainter {
  final Set<String> defined;
  final Set<int> definedGates;
  final Set<List<int>> definedChannels;
  final double reveal;
  final Color gold;
  final Color accent;

  _BodyGraphPainter({
    required this.defined,
    this.definedGates = const {},
    this.definedChannels = const {},
    required this.reveal,
    required this.gold,
    required this.accent,
  });

  static const _centerColors = {
    'head': Color(0xFFC79AFF),
    'ajna': Color(0xFF66BB6A),
    'throat': Color(0xFF8D6E63),
    'g': Color(0xFFFFA000),
    'heart': Color(0xFFE53935),
    'spleen': Color(0xFF9CCC65),
    'solar_plexus': Color(0xFFEC407A),
    'sacral': Color(0xFFE53935),
    'root': Color(0xFF8D6E63),
  };

  static const _centerLabels = {
    'head': 'Kopf',
    'ajna': 'Ajna',
    'throat': 'Kehle',
    'g': 'G',
    'heart': 'Ego',
    'spleen': 'Milz',
    'solar_plexus': 'Plexus',
    'sacral': 'Sakral',
    'root': 'Wurzel',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Standard-Positionen (in 0..1 normalisiert auf 0.78 aspect ratio)
    final positions = <String, Offset>{
      'head': Offset(w * 0.5, h * 0.08),
      'ajna': Offset(w * 0.5, h * 0.22),
      'throat': Offset(w * 0.5, h * 0.37),
      'g': Offset(w * 0.5, h * 0.55),
      'heart': Offset(w * 0.75, h * 0.55),
      'spleen': Offset(w * 0.18, h * 0.65),
      'solar_plexus': Offset(w * 0.82, h * 0.65),
      'sacral': Offset(w * 0.5, h * 0.75),
      'root': Offset(w * 0.5, h * 0.92),
    };
    final sizes = <String, double>{
      'head': 50,
      'ajna': 50,
      'throat': 60,
      'g': 56,
      'heart': 44,
      'spleen': 44,
      'solar_plexus': 44,
      'sacral': 60,
      'root': 60,
    };

    // Verbindungslinien: jedes Zentrenpaar, das ein Kanal verbindet.
    final connections = <List<String>>[];
    final seen = <String>{};
    for (final ch in kChannels) {
      final pair = [kGateToCenter[ch[0]]!, kGateToCenter[ch[1]]!]..sort();
      if (seen.add(pair.join('-'))) connections.add(pair);
    }
    for (final c in connections) {
      final p1 = positions[c[0]]!;
      final p2 = positions[c[1]]!;
      final active = _hasActiveChannelBetween(c[0], c[1]);
      final path = Path()..moveTo(p1.dx, p1.dy);
      if (c[0] == 'sacral' && c[1] == 'throat') {
        // Kanal 20-34 läuft am G-Zentrum vorbei.
        path.quadraticBezierTo(w * 0.24, h * 0.56, p2.dx, p2.dy);
      } else {
        path.lineTo(p2.dx, p2.dy);
      }
      // Leuchten auf aktiven Kanälen.
      if (active) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = gold.withValues(alpha: 0.4 * reveal)
            ..strokeWidth = 8
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = active
              ? gold.withValues(alpha: 0.95 * reveal)
              : Colors.white.withValues(alpha: 0.2 * reveal)
          ..strokeWidth = active ? 3.0 : 1.0,
      );
    }

    // v95 Gate-Dots: kleine Punkte fuer aktive Gates pro Center.
    // Vereinfacht: wir verteilen aktive Gates radial um das Center.
    for (final centerKey in _centerLabels.keys) {
      final gates = _gatesForCenter(centerKey);
      final active = gates.where(definedGates.contains).toList();
      if (active.isEmpty) continue;
      final centerPos = positions[centerKey]!;
      final radius = (sizes[centerKey] ?? 50) / 2 + 10;
      for (int i = 0; i < active.length; i++) {
        final angle = (2 * math.pi * i / active.length) - math.pi / 2;
        final dotPos = Offset(
          centerPos.dx + math.cos(angle) * radius,
          centerPos.dy + math.sin(angle) * radius,
        );
        canvas.drawCircle(
          dotPos,
          3.2,
          Paint()
            ..color = gold.withValues(alpha: reveal)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
        );
        // Kleine Gate-Nummer
        final tp = TextPainter(
          text: TextSpan(
              text: '${active[i]}',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95 * reveal),
                  fontSize: 7,
                  fontWeight: FontWeight.w800)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, dotPos.translate(-tp.width / 2, -tp.height / 2));
      }
    }

    // Zentren
    final centerOrder = [
      'head',
      'ajna',
      'throat',
      'heart',
      'g',
      'spleen',
      'solar_plexus',
      'sacral',
      'root'
    ];
    final visibleCount = (centerOrder.length * reveal).ceil();

    for (int i = 0; i < visibleCount && i < centerOrder.length; i++) {
      final key = centerOrder[i];
      final pos = positions[key]!;
      final s = sizes[key]!;
      final isDefined = defined.contains(key);
      final color = _centerColors[key] ?? Colors.white;

      _drawCenter(canvas, pos, s, key, isDefined, color);

      // Label
      final tp = TextPainter(
        text: TextSpan(
          text: _centerLabels[key] ?? key,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9 * reveal),
            fontSize: 9,
            fontWeight: FontWeight.w600,
            shadows: [Shadow(color: Colors.black, blurRadius: 2)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }
  }

  void _drawCenter(Canvas canvas, Offset pos, double s, String key,
      bool isDefined, Color color) {
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = isDefined
          ? color.withValues(alpha: 0.7 * reveal)
          : Colors.black.withValues(alpha: 0.4 * reveal);
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDefined ? 2 : 1.5
      ..color = color.withValues(alpha: reveal);
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
      ..color = color.withValues(alpha: (isDefined ? 0.4 : 0.15) * reveal);

    // Form je nach Center
    if (key == 'head' || key == 'ajna') {
      // Dreieck nach oben
      final path = _triangle(pos, s, up: true);
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    } else if (key == 'heart' || key == 'spleen' || key == 'solar_plexus') {
      // Dreieck nach unten
      final path = _triangle(pos, s, up: false);
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    } else if (key == 'g') {
      // Raute
      final path = _diamond(pos, s);
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    } else {
      // Quadrat (throat, sacral, root)
      final rect = Rect.fromCenter(center: pos, width: s, height: s * 0.65);
      canvas.drawRect(rect, glowPaint);
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, strokePaint);
    }
  }

  Path _triangle(Offset pos, double s, {required bool up}) {
    final half = s / 2;
    final height = s * 0.85;
    if (up) {
      return Path()
        ..moveTo(pos.dx, pos.dy - height / 2)
        ..lineTo(pos.dx - half, pos.dy + height / 2)
        ..lineTo(pos.dx + half, pos.dy + height / 2)
        ..close();
    } else {
      return Path()
        ..moveTo(pos.dx, pos.dy + height / 2)
        ..lineTo(pos.dx - half, pos.dy - height / 2)
        ..lineTo(pos.dx + half, pos.dy - height / 2)
        ..close();
    }
  }

  Path _diamond(Offset pos, double s) {
    final r = s / 2;
    return Path()
      ..moveTo(pos.dx, pos.dy - r)
      ..lineTo(pos.dx + r, pos.dy)
      ..lineTo(pos.dx, pos.dy + r)
      ..lineTo(pos.dx - r, pos.dy)
      ..close();
  }

  List<int> _gatesForCenter(String center) {
    return kGateToCenter.entries
        .where((e) => e.value == center)
        .map((e) => e.key)
        .toList();
  }

  /// Prueft ob ein aktiver Channel zwischen zwei Centern verlaeuft.
  /// Channel = beide Gates definiert. definedChannels enthaelt
  /// List<int> mit 2 Gate-Nummern pro Eintrag.
  bool _hasActiveChannelBetween(String a, String b) {
    for (final channel in definedChannels) {
      if (channel.length < 2) continue;
      final ca = kGateToCenter[channel[0]];
      final cb = kGateToCenter[channel[1]];
      if ((ca == a && cb == b) || (ca == b && cb == a)) return true;
    }
    return false;
  }

  @override
  bool shouldRepaint(_BodyGraphPainter old) =>
      old.defined.length != defined.length ||
      old.definedGates.length != definedGates.length ||
      old.definedChannels.length != definedChannels.length ||
      old.reveal != reveal;
}

class _CenterInfoSheet extends StatelessWidget {
  final String centerKey;
  final bool isDefined;
  final Color accent;
  const _CenterInfoSheet({
    required this.centerKey,
    required this.isDefined,
    required this.accent,
  });

  static const _info = <String, Map<String, String>>{
    'head': {
      'name': 'Kopf',
      'defined':
          'Konstante Inspiration und mentaler Druck. Du hast feste Fragen.',
      'open':
          'Du nimmst die Fragen anderer auf. Unterscheide eigene von fremden Gedanken.',
    },
    'ajna': {
      'name': 'Ajna',
      'defined': 'Feste Art zu denken und Konzepte zu verarbeiten.',
      'open': 'Flexibles Denken. Viele Perspektiven möglich.',
    },
    'throat': {
      'name': 'Kehle',
      'defined': 'Konsistente Manifestation und Ausdruck.',
      'open': 'Sprich nur wenn eingeladen. Dein Timing ist entscheidend.',
    },
    'g': {
      'name': 'Selbst/G',
      'defined': 'Feste Identität und Lebensrichtung.',
      'open': 'Chamäleon. Identität variiert je nach Umgebung.',
    },
    'heart': {
      'name': 'Herz/Ego',
      'defined': 'Konsistente Willenskraft. Halte Versprechen.',
      'open': 'Beweise niemandem deinen Wert. Du bist genug.',
    },
    'sacral': {
      'name': 'Sakral',
      'defined': 'Generator-Energie. Reagiere mit Bauchgefühl (uh-huh/uh-uh).',
      'open': 'Nicht zum Marathon-Arbeiten gemacht. Kenne dein Limit.',
    },
    'spleen': {
      'name': 'Milz',
      'defined': 'Spontane Intuition. Vertraue dem ersten Impuls.',
      'open': 'Festhalte-Tendenz. Lass los was nicht gut ist.',
    },
    'solar_plexus': {
      'name': 'Solar Plexus',
      'defined':
          'Emotionale Autorität. Warte auf Klarheit, keine spontanen Entscheidungen.',
      'open': 'Empathie-Schwamm. Unterscheide eigene von fremden Emotionen.',
    },
    'root': {
      'name': 'Wurzel',
      'defined': 'Konstanter Antriebsdruck. Lass dich nicht hetzen.',
      'open': 'Stress-anfällig durch äußeren Druck. Setze Grenzen.',
    },
  };

  @override
  Widget build(BuildContext context) {
    final info =
        _info[centerKey] ?? const {'name': 'Center', 'defined': '', 'open': ''};
    final body = isDefined ? info['defined']! : info['open']!;
    final status = isDefined ? 'DEFINIERT' : 'OFFEN';
    final statusColor =
        isDefined ? const Color(0xFFC79AFF) : const Color(0xFF4FC3F7);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          decoration: BoxDecoration(
            color: const Color(0xFF0B090C).withValues(alpha: 0.96),
            border: Border(
                top: BorderSide(
                    color: accent.withValues(alpha: 0.4), width: 1.4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 4,
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Text(info['name']!,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900)),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: statusColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: statusColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(status,
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0)),
                ),
              ]),
              const SizedBox(height: 14),
              Text(body,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.55)),
            ],
          ),
        ),
      ),
    );
  }
}
