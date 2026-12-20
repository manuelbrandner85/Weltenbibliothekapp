import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../utils/wb_error_text.dart';
import '../kaninchenbau/services/kb_result.dart';
import '../../../utils/osint_result_share.dart';
import '../../../widgets/restriction_gate.dart';

// ─────────────────────────────────────────────────────────────────────────────
// F — KI-Content-Detektor
// ─────────────────────────────────────────────────────────────────────────────

const _kBg = Color(0xFF050606);
const _kSurface = Color(0xFF0D0D0F);
const _kAccent = Color(0xFF1970FF);
const _kText = Colors.white;
const _kMuted = Color(0xFFB0A0A0);
const _kBorder = Color(0x331970FF);

class AiDetectorTool extends StatefulWidget {
  const AiDetectorTool({super.key});

  @override
  State<AiDetectorTool> createState() => _AiDetectorToolState();
}

class _AiDetectorToolState extends State<AiDetectorTool> {
  final _textCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _detect() async {
    final text = _textCtrl.text.trim();
    if (text.length < 50) {
      setState(() {
        _error =
            'Bitte mindestens 50 Zeichen eingeben für eine zuverlässige Analyse.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final uri = Uri.parse('${ApiConfig.workerUrl}/api/tools/ai-detect');
      final resp = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 30));
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      if (data['error'] != null) {
        throw KbSourceException(const [400, 404].contains(resp.statusCode)
            ? data['error'].toString()
            : 'Quelle gerade nicht erreichbar. Bitte erneut versuchen.');
      }
      if (!mounted) return;
      setState(() {
        _result = data;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is KbSourceException ? e.message : wbErrorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Color _scoreColor(int score) {
    if (score <= 30) return const Color(0xFF4CAF50);
    if (score <= 60) return const Color(0xFFFFB300);
    return _kAccent;
  }

  String _scoreLabel(int score) {
    if (score <= 30) return 'Human-verfasst';
    if (score <= 60) return 'Unklar';
    return 'KI-generiert';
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

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final score = _result?['score'] as int? ?? 0;
    final indicators = (_result?['indicators'] as List?)?.cast<String>() ?? [];
    final verdict = _result?['verdict'] as String?;
    final scoreColor = _scoreColor(score);

    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: Row(children: [
          Icon(Icons.smart_toy_rounded,
              color: const Color(0xFF1970FF), size: 22),
          const SizedBox(width: 8),
          const Text('KI-Content-Detektor',
              style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          OsintResultShare.actionButton(
            context,
            toolName: 'KI-Content-Detektor',
            query: _textCtrl.text,
            result: _result,
            color: _kAccent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Text eingeben',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
              const Spacer(),
              Text('${_textCtrl.text.length} Zeichen',
                  style: const TextStyle(color: _kMuted, fontSize: 14)),
            ]),
            const SizedBox(height: 8),
            TextField(
              controller: _textCtrl,
              style: const TextStyle(color: _kText, fontSize: 14),
              maxLines: 8,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText:
                    'Füge hier den zu prüfenden Text ein (min. 50 Zeichen)...',
                hintStyle: TextStyle(
                    color: _kMuted.withValues(alpha: 0.6), fontSize: 14),
                filled: true,
                fillColor: const Color(0x66000000),
                alignLabelWithHint: true,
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
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _detect,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.psychology_rounded, size: 18),
                label: const Text('KI-Analyse starten'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ])),
          OsintSourceBanner(
            source: 'Wahrscheinlichkeits-Schätzung ob Text KI-generiert '
                'ist, über den Weltenbibliothek-Worker. Ergebnis ist '
                'statistisch, kein Beweis. ',
            accent: _kAccent,
          ),
          if (_error != null)
            _card(Row(children: [
              const Icon(Icons.error_outline,
                  color: Color(0xFFEB6965), size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(_error!,
                      style: const TextStyle(
                          color: Color(0xFFEB6965), fontSize: 14))),
            ])),
          if (_result != null) ...[
            if (_result!['model'] == 'heuristik-fallback')
              _card(const Row(children: [
                Icon(Icons.info_outline, color: Color(0xFFFFB300), size: 18),
                SizedBox(width: 8),
                Expanded(
                    child: Text(
                        'Die KI war gerade nicht erreichbar. Deshalb wurden nur '
                        'typische Redewendungen gezählt. Dieses Ergebnis ist '
                        'sehr ungenau, versuche es später noch einmal.',
                        style: TextStyle(
                            color: _kText, fontSize: 14, height: 1.4))),
              ])),
            // Score Gauge
            _card(Column(children: [
              const Text('KI-Wahrscheinlichkeit',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
              const SizedBox(height: 16),
              SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: _GaugePainter(score: score / 100, color: scoreColor),
                  child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('$score%',
                        style: TextStyle(
                            color: scoreColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold)),
                    Text(verdict ?? _scoreLabel(score),
                        style: TextStyle(color: scoreColor, fontSize: 14)),
                  ])),
                ),
              ),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _legendItem('0-30%', 'Mensch', const Color(0xFF4CAF50)),
                _legendItem('31-60%', 'Unklar', const Color(0xFFFFB300)),
                _legendItem('61-100%', 'KI', _kAccent),
              ]),
            ])),

            if (indicators.isNotEmpty)
              _card(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Erkannte Merkmale',
                        style: TextStyle(color: _kMuted, fontSize: 14)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: indicators
                          .map((ind) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: WBBoxDecoration(
                                  world: WBWorld.materie,
                                  color: scoreColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: scoreColor.withValues(alpha: 0.3)),
                                ),
                                child: Text(ind,
                                    style: TextStyle(
                                        color: scoreColor, fontSize: 14)),
                              ))
                          .toList(),
                    ),
                  ])),

            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Hinweis',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
              const SizedBox(height: 4),
              const Text(
                'Diese Analyse nutzt heuristische Methoden und KI-Modelle. '
                'Das Ergebnis ist ein Richtwert und kein Beweis. '
                'Kurze Texte können unzuverlässige Ergebnisse liefern.',
                style: TextStyle(color: _kMuted, fontSize: 14, height: 1.5),
              ),
            ])),
          ],
        ]),
      ),
    );
  }

  Widget _legendItem(String range, String label, Color color) =>
      Column(children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(height: 4),
        Text(range, style: const TextStyle(color: _kMuted, fontSize: 12)),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      ]);
}

class _GaugePainter extends CustomPainter {
  final double score;
  final Color color;
  _GaugePainter({required this.score, required this.color})
      : super(repaint: WBCraftParts.ready);

  @override
  void paint(Canvas canvas, Size size) {
    craftArc(canvas, size.center(Offset.zero), size.shortestSide / 2 - 10, 10,
        score, color,
        start: math.pi * 0.75, sweep: math.pi * 1.5);
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.score != score || oldDelegate.color != color;
}
