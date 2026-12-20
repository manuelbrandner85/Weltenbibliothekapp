import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/osint_history_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../kaninchenbau/services/kb_result.dart';
import '../kaninchenbau/widgets/kb_result_list.dart';
import '../../../utils/osint_result_share.dart';
import '../../../widgets/restriction_gate.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

// ─────────────────────────────────────────────────────────────────────────────
// R-X2 — GDELT Medien-Tonalität
// Weltweite Nachrichten-Ereignisse zu einem Thema, plus durchschnittliche
// Tonalität (positiv/negativ). Quelle: GDELT 2.0 Doc API, kostenlos ohne Key.
// ─────────────────────────────────────────────────────────────────────────────

const _kBg = Color(0xFF050606);
const _kSurface = Color(0xFF0D0D0F);
const _kAccent = Color(0xFF1970FF);
const _kText = Colors.white;
const _kMuted = Color(0xFFB0A0A0);
const _kBorder = Color(0x33FF7043);

class GdeltToneScreen extends StatefulWidget {
  const GdeltToneScreen({super.key, this.query});

  /// Searched at once when the tool opens.
  final String? query;

  @override
  State<GdeltToneScreen> createState() => _GdeltToneScreenState();
}

class _GdeltToneScreenState extends State<GdeltToneScreen> {
  final _queryCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  double? _avgTone;
  String? _toneNote;
  int _run = 0;
  List<Map<String, dynamic>> _articles = [];

  @override
  void initState() {
    super.initState();
    if (widget.query != null) {
      _queryCtrl.text = widget.query!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _search();
      });
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  /// null = GDELT lehnt den Begriff als zu kurz oder zu allgemein ab.
  Future<Map<String, dynamic>?> _gdelt(String query, String mode) async {
    final uri = Uri.parse('https://api.gdeltproject.org/api/v2/doc/doc'
        '?query=${Uri.encodeQueryComponent(query)}&mode=$mode&format=json');
    final body = (await kbGetText(uri, seconds: 25)).trim();
    if (body.contains(RegExp('too (short|common|long)'))) return null;
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<void> _search() async {
    final q = _queryCtrl.text.trim();
    if (q.isEmpty) return;
    final run = ++_run;
    bool current() => mounted && run == _run;
    OsintHistoryService.instance.add('medien', q);
    setState(() {
      _loading = true;
      _error = null;
      _articles = [];
      _avgTone = null;
      _toneNote = null;
    });
    try {
      final data = await _gdelt(q, 'ArtList&maxrecords=250&sort=DateDesc');
      if (!current()) return;
      final articles = [
        for (final a in (data?['articles'] as List? ?? const []))
          if (a is Map) Map<String, dynamic>.from(a),
      ];
      setState(() {
        _loading = false;
        _articles = articles;
        if (data == null) {
          _error = 'Der Begriff ist zu kurz oder zu allgemein. Bitte genauer '
              'eingeben.';
        } else if (articles.isEmpty) {
          _error = 'Keine Treffer. Anderes Stichwort versuchen.';
        } else {
          _toneNote = 'Tonalität wird ermittelt …';
        }
      });
      if (articles.isEmpty) return;
    } catch (e) {
      debugPrint('GDELT: $e');
      if (current()) {
        setState(() {
          _loading = false;
          _error = 'Quelle gerade nicht erreichbar. Bitte in einer Minute '
              'erneut versuchen.';
        });
      }
      return;
    }

    // GDELT erlaubt eine Anfrage alle fünf Sekunden.
    await Future<void>.delayed(const Duration(seconds: 6));
    if (!current()) return;
    double? avg;
    try {
      final bins = (await _gdelt(q, 'ToneChart'))?['tonechart'] as List?;
      double sum = 0, count = 0;
      for (final b in (bins ?? const []).whereType<Map>()) {
        final bin = (b['bin'] as num?)?.toDouble();
        final c = (b['count'] as num?)?.toDouble();
        if (bin != null && c != null) {
          sum += bin * c;
          count += c;
        }
      }
      if (count > 0) avg = sum / count;
    } catch (e) {
      debugPrint('GDELT Tonalität: $e');
    }
    if (!current()) return;
    setState(() {
      _avgTone = avg;
      _toneNote = avg == null
          ? 'Die Tonalität ist gerade nicht abrufbar. Bitte später erneut '
              'analysieren.'
          : null;
    });
  }

  Map<String, dynamic>? get _shareResult {
    if (_articles.isEmpty) return null;
    return {
      'Thema': _queryCtrl.text.trim(),
      'Durchschnitts-Tonalität':
          _avgTone != null ? _avgTone!.toStringAsFixed(2) : 'n/a',
      'Bewertung': _toneLabel(_avgTone),
      'Artikel-Anzahl': _articles.length,
      'Schlagzeilen': _articles
          .take(10)
          .map((a) => '${a['title']} (${a['domain']})')
          .toList(),
    };
  }

  String _toneLabel(double? t) {
    if (t == null) return 'unbekannt';
    if (t <= -5) return 'stark negativ';
    if (t < -1) return 'negativ';
    if (t <= 1) return 'neutral';
    if (t < 5) return 'positiv';
    return 'stark positiv';
  }

  Color _toneColor(double? t) {
    if (t == null) return _kMuted;
    if (t < -1) return _kAccent;
    if (t <= 1) return const Color(0xFFFFC107);
    return const Color(0xFF4CAF50);
  }

  String _fmtDate(String? raw) {
    if (raw == null || raw.length < 8) return '';
    // GDELT seendate: 20240115T120000Z
    final y = raw.substring(0, 4);
    final m = raw.substring(4, 6);
    final d = raw.substring(6, 8);
    return '$d.$m.$y';
  }

  Future<void> _open(String? url) async {
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri != null && await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: Row(children: const [
          Icon(Icons.insights_rounded, color: _kAccent, size: 22),
          SizedBox(width: 8),
          Text('Medien-Tonalität',
              style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          OsintResultShare.actionButton(
            context,
            toolName: 'GDELT-Tonalität',
            query: _queryCtrl.text,
            result: _shareResult,
            color: _kAccent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Thema / Stichwort',
                style: TextStyle(color: _kMuted, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _queryCtrl,
              style: const TextStyle(color: _kText),
              decoration: InputDecoration(
                hintText: 'z.B. inflation, ukraine, climate',
                hintStyle: TextStyle(color: _kMuted.withValues(alpha: 0.6)),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: _kMuted, size: 18),
                filled: true,
                fillColor: const Color(0x66000000),
                border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _kBorder)),
                enabledBorder: WBInsetBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _kBorder)),
                focusedBorder: WBInsetBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _kAccent)),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _search,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.analytics_rounded, size: 18),
                label: const Text('Medien analysieren'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ])),
          const OsintSourceBanner(
            source: 'Weltweite Nachrichten und ihre Tonalität aus der GDELT-'
                'Datenbank (überwacht Medien in 100+ Sprachen in Echtzeit). '
                'Tonalität von negativ bis positiv gemittelt.',
            accent: _kAccent,
            sources: [
              OsintSource('GDELT Project', 'https://www.gdeltproject.org')
            ],
          ),
          if (_error != null)
            _card(Row(children: [
              const Icon(Icons.error_outline, color: _kAccent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(_error!,
                      style: const TextStyle(color: _kAccent, fontSize: 14))),
            ])),
          if (_avgTone != null)
            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Durchschnitts-Tonalität',
                  style: TextStyle(
                      color: _kMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0)),
              const SizedBox(height: 8),
              Row(children: [
                Text(_avgTone!.toStringAsFixed(2),
                    style: TextStyle(
                        color: _toneColor(_avgTone),
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    color: _toneColor(_avgTone).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(_toneLabel(_avgTone),
                      style: TextStyle(
                          color: _toneColor(_avgTone),
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
              const SizedBox(height: 6),
              const Text('Skala: -10 (sehr negativ) bis +10 (sehr positiv)',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
            ])),
          if (_toneNote != null)
            _card(Text(_toneNote!,
                style: const TextStyle(color: _kMuted, fontSize: 14))),
          if (_articles.isNotEmpty)
            KbResultList<Map<String, dynamic>>(
              items: _articles,
              first: 30,
              builder: _articleCard,
              empty: const SizedBox.shrink(),
            ),
        ]),
      ),
    );
  }

  Widget _card(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: child,
      );

  Widget _articleCard(Map<String, dynamic> a) => GestureDetector(
        onTap: () => _open(a['url']?.toString()),
        child: _card(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((a['title'] ?? '').toString(),
                style: const TextStyle(
                    color: _kText, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.language_rounded, color: _kMuted, size: 12),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  [
                    a['domain'],
                    a['sourcecountry'],
                    _fmtDate(a['seendate']?.toString())
                  ]
                      .where((e) => e != null && e.toString().isNotEmpty)
                      .join('  -  '),
                  style: const TextStyle(color: _kMuted, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.open_in_new, color: _kMuted, size: 12),
            ]),
          ]),
        ),
      );
}
