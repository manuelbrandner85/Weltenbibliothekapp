import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../services/daily_mantra_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/intel/intel_list_screen.dart' show IntelRow;
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../widgets/spirit_for_you.dart';
import '../calculators/moon_calendar_tool_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Energie-Werkzeuge ohne Schlüssel. Mondphasen werden auf dem Gerät
// berechnet. Erdmagnetfeld (NOAA) und Tages-Mantra (ZenQuotes) zeigen ohne
// Netz ihren eingebauten Teil.
// ─────────────────────────────────────────────────────────────────────────────

const Color _kEnergie = Color(0xFF7C4DFF);
const Color _kEnSurface = Color(0xFF141117);
const Color _kEnBg = Color(0xFF0B090C);

/// Liste mit eingebauten Zeilen und, falls [endpoint] gesetzt ist, Live-Zeilen
/// darüber. Dadurch ist die Seite auch ohne Internet nie leer.
class _EnergieListScreen extends StatefulWidget {
  const _EnergieListScreen({
    required this.title,
    required this.icon,
    required this.sourceText,
    required this.localTitle,
    required this.localRows,
    required this.forYou,
    this.forYouAfter,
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

  /// Builds the closing card from the newest live entry (null without one).
  final SpiritForYou Function(Map<String, dynamic>? newest) forYou;

  /// Number of local rows above the card. Null: it follows the newest live row.
  final int? forYouAfter;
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
  Map<String, dynamic>? _newest;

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
    var items = const <Map<String, dynamic>>[];
    var rows = const <IntelRow>[];
    try {
      final resp = await http
          .get(Uri.parse('${ApiConfig.workerUrl}$endpoint'))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final found = [
          for (final e in (data['items'] as List?) ?? const [])
            if (e is Map) Map<String, dynamic>.from(e),
        ];
        rows = found.map(mapper).toList();
        items = found;
      }
    } catch (_) {
      // Ohne Netz bleibt der eingebaute Teil stehen.
    }
    if (!mounted) return;
    setState(() {
      _live = rows;
      _newest = items.isEmpty ? null : items.first;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasLive = widget.endpoint != null;
    final after = widget.forYouAfter;
    final forYou = Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: widget.forYou(_newest),
    );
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
            else if (_live.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 2),
                child: Text(widget.offlineText,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.4)),
              ),
              if (after == null) forYou,
            ] else ...[
              _row(_live.first),
              if (after == null) forYou,
              ..._live.skip(1).map(_row),
            ],
            const SizedBox(height: 8),
          ],
          _heading(widget.localTitle),
          ...widget.localRows.take(after ?? 0).map(_row),
          if (after != null) forYou,
          ...widget.localRows.skip(after ?? 0).map(_row),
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

/// Former tool "Mondphasen". Its seven-day preview and the next main phases
/// now live in the first tab of the moon calendar; old links open it there.
class MoonPhaseScreen extends StatelessWidget {
  const MoonPhaseScreen({super.key});

  @override
  Widget build(BuildContext context) => const MoonCalendarToolScreen();
}

/// Erdmagnetfeld heute: der Kp-Index der NOAA. Die Schumann-Resonanz selbst
/// wird hier nicht gemessen.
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

  static SpiritForYou _forYou(Map<String, dynamic>? newest) {
    final kp = (newest?['kp'] as num?)?.toDouble() ?? -1.0;
    final (meaning, today) = switch (kp) {
      < 0 => (
          'Gerade liegt kein Messwert vor. Wie es dir geht, weißt du auch ohne '
              'ihn.',
          'Stell dich ans offene Fenster und atme zehnmal ruhig ein und aus.',
        ),
      < 4 => (
          'Das Erdmagnetfeld ist gerade ruhig. Von dort kommt heute nichts '
              'Besonderes.',
          'Geh zehn Minuten hinaus und achte nur auf das, was du hörst.',
        ),
      < 5 => (
          'Das Erdmagnetfeld ist etwas lebhafter als sonst. Das kommt oft vor '
              'und ist normal.',
          'Mach heute eine Pause mehr als sonst und trink dabei ein Glas '
              'Wasser.',
        ),
      < 7 => (
          'Gerade läuft ein magnetischer Sturm. Das klingt größer, als es sich '
              'anfühlt: Im Alltag merkst du davon normalerweise nichts.',
          'Schau nach Einbruch der Dunkelheit nach Norden. Weiter im Norden '
              'sind Polarlichter möglich.',
        ),
      _ => (
          'Gerade läuft ein starker magnetischer Sturm. Du musst nichts tun. '
              'Mit Glück gibt es etwas Schönes zu sehen.',
          'Such dir heute Abend einen dunklen Platz mit freiem Blick nach '
              'Norden. Vielleicht siehst du Polarlichter.',
        ),
    };
    return SpiritForYou(meaning: meaning, today: today);
  }

  @override
  Widget build(BuildContext context) {
    return _EnergieListScreen(
      title: 'Erdmagnetfeld heute (Kp-Index)',
      forYou: _forYou,
      icon: Icons.graphic_eq_rounded,
      sourceText: 'Hier siehst du den Kp-Index der US-Wetterbehörde NOAA. Er '
          'zeigt von 0 bis 9, wie stark das Magnetfeld der Erde gerade durch '
          'den Sonnenwind schwankt. Die Schumann-Resonanz, ein Schwingen der '
          'Luftschicht zwischen Erde und Himmel bei etwa 7,8 Hertz, misst '
          'diese Seite nicht, und dafür gibt es auch keine frei zugängliche '
          'Live-Messung. In der spirituellen Deutung gelten Tage mit hohen '
          'Kp-Werten als besonders feinfühlig.',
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
    final mantra = mantraOfTheDay();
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
      forYouAfter: 3,
      forYou: (_) => SpiritForYou(
        meaning: 'Dein Mantra heute ist „${mantra.translit}“. Nimm es als '
            'ruhigen Gedanken mit durch den Tag.',
        today: 'Sprich es heute neunmal langsam, laut oder in Gedanken. Das '
            'dauert etwa eine Minute.',
        tool: 'Mantras',
        toolLabel: 'Mantra üben',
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
