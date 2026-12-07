import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../data/mantras_extended.dart';
import '../../../services/moon_calculator.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/intel/intel_list_screen.dart' show IntelRow;
import '../../../widgets/materie/osint_source_banner.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Energie-Werkzeuge ohne Schlüssel. Mondphasen und Bio-Rhythmus werden auf dem
// Gerät berechnet. Erd-Resonanz (NOAA) und Tages-Mantra (ZenQuotes) zeigen ohne
// Netz ihren eingebauten Teil.
// ─────────────────────────────────────────────────────────────────────────────

const Color _kEnergie = Color(0xFF7C4DFF);
const Color _kEnSurface = Color(0xFF141117);
const Color _kEnBg = Color(0xFF0B090C);

String _two(int n) => n.toString().padLeft(2, '0');

/// Liste mit eingebauten Zeilen und, falls [endpoint] gesetzt ist, Live-Zeilen
/// darüber. Dadurch ist die Seite auch ohne Internet nie leer.
class _EnergieListScreen extends StatefulWidget {
  const _EnergieListScreen({
    required this.title,
    required this.icon,
    required this.sourceText,
    required this.localTitle,
    required this.localRows,
    this.sources = const [],
    this.endpoint,
    this.mapper,
    this.liveTitle = '',
    this.offlineText = '',
  });

  final String title;
  final IconData icon;
  final String sourceText;
  final List<OsintSource> sources;
  final String localTitle;
  final List<IntelRow> localRows;
  final String? endpoint;
  final IntelRow Function(Map<String, dynamic>)? mapper;
  final String liveTitle;
  final String offlineText;

  @override
  State<_EnergieListScreen> createState() => _EnergieListScreenState();
}

class _EnergieListScreenState extends State<_EnergieListScreen> {
  bool _loading = false;
  List<IntelRow> _live = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final endpoint = widget.endpoint;
    final mapper = widget.mapper;
    if (endpoint == null || mapper == null) return;
    setState(() => _loading = true);
    var rows = const <IntelRow>[];
    try {
      final resp = await http
          .get(Uri.parse('${ApiConfig.workerUrl}$endpoint'))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        rows = [
          for (final e in (data['items'] as List?) ?? const [])
            if (e is Map) mapper(Map<String, dynamic>.from(e)),
        ];
      }
    } catch (_) {
      // Ohne Netz bleibt der eingebaute Teil stehen.
    }
    if (!mounted) return;
    setState(() {
      _live = rows;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasLive = widget.endpoint != null;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _kEnBg,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        titleWidget: Row(children: [
          Icon(widget.icon, color: const Color(0xFF9B78FF), size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(widget.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          if (hasLive)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFF9B78FF)),
              tooltip: 'Aktualisieren',
              onPressed: _loading ? null : _load,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OsintSourceBanner(
            source: widget.sourceText,
            accent: _kEnergie,
            sources: widget.sources,
          ),
          if (hasLive) ...[
            _heading(widget.liveTitle),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child:
                    Center(child: CircularProgressIndicator(color: _kEnergie)),
              )
            else if (_live.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 2),
                child: Text(widget.offlineText,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.4)),
              )
            else
              ..._live.map(_row),
            const SizedBox(height: 8),
          ],
          _heading(widget.localTitle),
          ...widget.localRows.map(_row),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 2),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      );

  Widget _row(IntelRow r) {
    final color = r.badgeColor ?? _kEnergie;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _kEnSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kEnergie.withValues(alpha: 0.22)),
      ),
      child: Row(children: [
        Icon(r.icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              if (r.subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(r.subtitle,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.35)),
              ],
            ],
          ),
        ),
        if (r.badge.isNotEmpty) ...[
          const SizedBox(width: 8),
          Text(r.badge,
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ]),
    );
  }
}

/// Mondphasen, auf dem Gerät berechnet.
class MoonPhaseScreen extends StatelessWidget {
  const MoonPhaseScreen({super.key});

  static const _weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  IconData _phaseIcon(String key) => switch (key) {
        'new_moon' => Icons.brightness_3_rounded,
        'full_moon' => Icons.brightness_1_rounded,
        'first_quarter' || 'last_quarter' => Icons.brightness_2_rounded,
        _ => Icons.nightlight_round,
      };

  String _date(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${_two(d.day)}.${_two(d.month)}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final rows = <IntelRow>[];
    for (var i = 0; i < 8; i++) {
      final day = i == 0 ? now : DateTime(now.year, now.month, now.day + i, 12);
      final moon = calculateMoonSnapshot(day.toUtc());
      rows.add(IntelRow(
        title: i == 0 ? 'Heute: ${moon.phaseLabel}' : moon.phaseLabel,
        subtitle: '${_date(day)} · Mond in ${moon.moonSignName}',
        badge: moon.illuminationPercent,
        badgeColor: _kEnergie,
        icon: _phaseIcon(moon.phaseKey),
      ));
    }
    final next = nextFourMoonPhases(now.toUtc()).entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    for (final e in next) {
      final t = e.value.toLocal();
      rows.add(IntelRow(
        title: 'Nächster Termin: ${moonPhaseLabels[e.key] ?? e.key}',
        subtitle: '${_date(t)} um ${_two(t.hour)}:${_two(t.minute)} Uhr',
        icon: _phaseIcon(e.key),
      ));
    }
    return _EnergieListScreen(
      title: 'Mondphasen',
      icon: Icons.nightlight_round,
      sourceText: 'Mondphase heute, 7-Tage-Vorschau und die nächsten '
          'Haupttermine, auf deinem Gerät berechnet. Neumond steht für '
          'Neuanfänge, Vollmond für Fülle und Loslassen.',
      localTitle: 'Die Prozentzahl ist der beleuchtete Anteil',
      localRows: rows,
    );
  }
}

/// Erd-Resonanz / Geomagnetik (NOAA Kp-Index).
class SchumannResonanceScreen extends StatelessWidget {
  const SchumannResonanceScreen({super.key});

  static Color _kpColor(double kp) {
    if (kp >= 7) return const Color(0xFFE040FB);
    if (kp >= 5) return const Color(0xFFFF6F00);
    if (kp >= 4) return const Color(0xFFFFC107);
    return const Color(0xFF66BB6A);
  }

  static IntelRow _scale(String badge, double kp, String title, String text) =>
      IntelRow(
        title: title,
        subtitle: text,
        badge: badge,
        badgeColor: _kpColor(kp),
        icon: Icons.graphic_eq_rounded,
      );

  @override
  Widget build(BuildContext context) {
    return _EnergieListScreen(
      title: 'Erd-Resonanz',
      icon: Icons.graphic_eq_rounded,
      sourceText: 'Der Kp-Index der NOAA misst, wie stark das Erdmagnetfeld '
          'gerade schwankt. In der spirituellen Deutung gelten Tage mit hohen '
          'Werten als besonders feinfühlig.',
      sources: const [OsintSource('NOAA SWPC', 'https://www.swpc.noaa.gov')],
      endpoint: '/api/intel/spaceweather',
      liveTitle: 'Aktuelle Messwerte',
      offlineText: 'Die Messwerte sind gerade nicht erreichbar. Tippe oben auf '
          'Aktualisieren, sobald du wieder online bist.',
      mapper: (e) {
        final kp = (e['kp'] as num?)?.toDouble() ?? 0;
        final time = (e['time'] ?? '').toString();
        return _scale(
            'Kp ${kp.toStringAsFixed(0)}',
            kp,
            (e['level'] ?? 'Ruhig').toString(),
            time.length >= 16 ? time.substring(0, 16) : time);
      },
      localTitle: 'So liest du die Skala',
      localRows: [
        _scale('Kp 0-3', 0, 'Ruhig',
            'Das Magnetfeld schwankt kaum. Guter Rahmen für Alltag und Schlaf.'),
        _scale('Kp 4', 4, 'Aktiv', 'Leichte Unruhe, noch kein Sturm.'),
        _scale('Kp 5-6', 5, 'Geomagnetischer Sturm (G1-G2)',
            'Polarlichter sind in Nordeuropa möglich.'),
        _scale('Kp 7-9', 7, 'Starker bis extremer Sturm (G3-G5)',
            'Polarlichter sind auch in Mitteleuropa möglich. Funk und GPS können gestört sein.'),
      ],
    );
  }
}

/// Tages-Mantra aus der eingebauten Sammlung, dazu Zitate (ZenQuotes).
class DailyMantraScreen extends StatelessWidget {
  const DailyMantraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(2024))
        .inDays;
    final mantra = mantraLibrary[day % mantraLibrary.length];
    return _EnergieListScreen(
      title: 'Tages-Mantra',
      icon: Icons.self_improvement_rounded,
      sourceText: 'Ein Mantra für heute und kurze Zitate als Impuls für '
          'Meditation und Reflexion.',
      sources: const [OsintSource('ZenQuotes', 'https://zenquotes.io')],
      endpoint: '/api/intel/mantra',
      liveTitle: 'Zitate (meist auf Englisch)',
      offlineText: 'Die Zitate sind gerade nicht erreichbar. Dein Mantra für '
          'heute steht hier darunter.',
      mapper: (e) => IntelRow(
        title: (e['quote'] ?? '').toString(),
        subtitle: '— ${e['author'] ?? 'Unbekannt'}',
        icon: Icons.format_quote_rounded,
        badgeColor: _kEnergie,
      ),
      localTitle: 'Dein Mantra für heute',
      localRows: [
        IntelRow(
          title: mantra.translit,
          subtitle: mantra.simpleTranslation.replaceAll('--', '–'),
          icon: Icons.self_improvement_rounded,
        ),
        IntelRow(
          title: 'Aussprache',
          subtitle: mantra.pronunciation,
          icon: Icons.record_voice_over_rounded,
        ),
        IntelRow(
          title: 'Bedeutung',
          subtitle: mantra.beginnerExplanation.replaceAll('--', '–'),
          icon: Icons.menu_book_rounded,
        ),
      ],
    );
  }
}

/// Bio-Rhythmus — lokale Berechnung (Koerper/Seele/Geist-Zyklen).
class BiorhythmScreen extends StatefulWidget {
  const BiorhythmScreen({super.key});

  @override
  State<BiorhythmScreen> createState() => _BiorhythmScreenState();
}

class _BiorhythmScreenState extends State<BiorhythmScreen> {
  DateTime? _birth;

  /// Kalendertage über UTC, damit die Sommerzeit keinen Tag kostet.
  int get _daysAlive {
    final birth = _birth;
    if (birth == null) return 0;
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(birth.year, birth.month, birth.day))
        .inDays;
  }

  double _cycle(int period) =>
      math.sin(2 * math.pi * (_daysAlive % period) / period);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _kEnergie,
            surface: _kEnSurface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _birth = picked);
  }

  @override
  Widget build(BuildContext context) {
    final muted = Colors.white.withValues(alpha: 0.55);
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _kEnBg,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        titleWidget: Row(children: const [
          Icon(Icons.favorite_rounded,
              color: const Color(0xFF9B78FF), size: 22),
          SizedBox(width: 8),
          Text('Bio-Rhythmus',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OsintSourceBanner(
            source:
                'Bio-Rhythmus nach der klassischen Drei-Zyklen-Lehre: Körper '
                '(23 Tage), Seele (28 Tage), Geist (33 Tage). Berechnet aus '
                'deinem Geburtsdatum - rein lokal, keine Datenübertragung.',
            accent: _kEnergie,
          ),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _kEnSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kEnergie.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.cake_rounded,
                    color: Color(0xFF9B78FF), size: 22),
                const SizedBox(width: 12),
                Text(
                  _birth == null
                      ? 'Geburtsdatum wählen'
                      : '${_birth!.day.toString().padLeft(2, '0')}.${_birth!.month.toString().padLeft(2, '0')}.${_birth!.year}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Icon(Icons.edit_calendar_rounded, color: muted, size: 18),
              ]),
            ),
          ),
          if (_birth != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 2),
              child: Text('$_daysAlive Tage gelebt',
                  style: TextStyle(color: muted, fontSize: 14)),
            ),
            _cycleCard(
                'Körper',
                '23-Tage-Zyklus - Kraft, Ausdauer, Vitalität',
                _cycle(23),
                const Color(0xFFE53935),
                Icons.fitness_center_rounded),
            _cycleCard(
                'Seele',
                '28-Tage-Zyklus - Gefühle, Stimmung, Kreativität',
                _cycle(28),
                _kEnergie,
                Icons.favorite_rounded),
            _cycleCard('Geist', '33-Tage-Zyklus - Denken, Logik, Konzentration',
                _cycle(33), const Color(0xFF00B0FF), Icons.psychology_rounded),
          ],
        ],
      ),
    );
  }

  Widget _cycleCard(
      String title, String sub, double value, Color color, IconData icon) {
    final pct = (value * 100).round();
    final phase = value > 0.3
        ? 'Hochphase'
        : value < -0.3
            ? 'Tiefphase'
            : 'Wechselphase';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _kEnSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Text(title,
              style: TextStyle(
                  color: color, fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          Text('${pct > 0 ? '+' : ''}$pct%',
              style: TextStyle(
                  color: color, fontSize: 16, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        Text(sub,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55), fontSize: 14)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(children: [
            Container(height: 8, color: Colors.white.withValues(alpha: 0.08)),
            Align(
              alignment: Alignment(value, 0),
              child: Container(
                width: 14,
                height: 8,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 6),
        Text(phase, style: TextStyle(color: color, fontSize: 14)),
      ]),
    );
  }
}
