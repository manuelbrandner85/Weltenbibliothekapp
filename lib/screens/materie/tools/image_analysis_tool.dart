import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../../services/osint_history_service.dart';
import '../../../config/api_config.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../utils/wb_error_text.dart';
import '../kaninchenbau/services/kb_result.dart';
import '../../../utils/osint_result_share.dart';
import '../../../widgets/restriction_gate.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

// ─────────────────────────────────────────────────────────────────────────────
// A — Bildanalyse
// ─────────────────────────────────────────────────────────────────────────────

const _kBg = Color(0xFF050606);
const _kSurface = Color(0xFF0D0D0F);
const _kAccent = Color(0xFF1970FF);
const _kText = Colors.white;
const _kMuted = Color(0xFFB0A0A0);
const _kBorder = Color(0x331970FF);

class ImageAnalysisTool extends StatefulWidget {
  const ImageAnalysisTool({super.key, this.query});

  /// Searched at once when the tool opens.
  final String? query;

  @override
  State<ImageAnalysisTool> createState() => _ImageAnalysisToolState();
}

class _ImageAnalysisToolState extends State<ImageAnalysisTool> {
  final _urlCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    if (widget.query != null) {
      _urlCtrl.text = widget.query!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _analyse();
      });
    }
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _analyse() async {
    final raw = _urlCtrl.text.trim();
    if (raw.isEmpty) return;
    OsintHistoryService.instance.add('bild', raw);
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final uri = Uri.parse(
        '${ApiConfig.workerUrl}/api/tools/image-analysis?url=${Uri.encodeComponent(raw)}',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 20));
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

  Future<void> _openUrl(String url) async {
    final u = Uri.parse(url);
    if (await kannOeffnen(u)) {
      await launchUrl(u, mode: LaunchMode.externalApplication);
    }
  }

  Widget _card(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder, width: 1),
        ),
        child: child,
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(color: _kMuted, fontSize: 14))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(color: _kText, fontSize: 14))),
        ]),
      );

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
        titleWidget: Row(children: [
          Icon(Icons.image_search_rounded,
              color: const Color(0xFF1970FF), size: 22),
          const SizedBox(width: 8),
          const Text('Bildanalyse',
              style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          OsintResultShare.actionButton(
            context,
            toolName: 'Bildanalyse',
            query: _urlCtrl.text,
            result: _result,
            color: _kAccent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Input card
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Bild-URL eingeben',
                style: TextStyle(color: _kMuted, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _urlCtrl,
              style: const TextStyle(color: _kText),
              decoration: InputDecoration(
                hintText: 'https://example.com/bild.jpg',
                hintStyle: TextStyle(color: _kMuted.withValues(alpha: 0.6)),
                filled: true,
                fillColor: const Color(0x66000000),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                enabledBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                focusedBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: _kAccent),
                ),
              ),
              onSubmitted: (_) => _analyse(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _analyse,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.search_rounded, size: 18),
                label: const Text('Analysieren'),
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
            source: 'Dateiangaben und, wenn vorhanden, Kameradaten (EXIF) über '
                'den Weltenbibliothek-Worker. Ob ein Bild von einer KI stammt '
                'oder bearbeitet wurde, prüft dieses Werkzeug nicht. Die '
                'Bildsuche öffnet andere Webseiten. ',
            accent: _kAccent,
            sources: [
              OsintSource('TinEye', 'https://tineye.com/search'),
              OsintSource(
                  'Google Lens', 'https://www.google.com/searchbyimage'),
            ],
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
            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Datei-Informationen',
                  style: TextStyle(
                      color: const Color(0xFF1970FF),
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
              const SizedBox(height: 8),
              if (_result!['contentType'] != null)
                _row('Content-Type', _result!['contentType'].toString()),
              if (_result!['size'] != null)
                _row('Dateigröße', _result!['size'].toString()),
              if (_result!['width'] != null && _result!['height'] != null)
                _row('Abmessungen',
                    '${_result!['width']} × ${_result!['height']} px'),
              if (_result!['lastModified'] != null)
                _row('Geändert', _result!['lastModified'].toString()),
            ])),

            if (_result!['exif'] != null &&
                (_result!['exif'] as Map).isNotEmpty)
              _card(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EXIF-Metadaten',
                        style: TextStyle(
                            color: const Color(0xFF1970FF),
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(height: 8),
                    ...(_result!['exif'] as Map)
                        .entries
                        .map((e) => _row(e.key.toString(), e.value.toString())),
                  ])),

            // Suchen-Buttons
            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Suchen in',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
              const SizedBox(height: 10),
              Row(children: [
                _searchBtn('TinEye', Icons.image_search, () {
                  _openUrl(
                      'https://tineye.com/search?url=${Uri.encodeComponent(_urlCtrl.text.trim())}');
                }),
                const SizedBox(width: 8),
                _searchBtn('Google', Icons.search, () {
                  _openUrl(
                      'https://www.google.com/searchbyimage?image_url=${Uri.encodeComponent(_urlCtrl.text.trim())}');
                }),
                const SizedBox(width: 8),
                _searchBtn('Yandex', Icons.travel_explore, () {
                  _openUrl(
                      'https://yandex.com/images/search?rpt=imageview&url=${Uri.encodeComponent(_urlCtrl.text.trim())}');
                }),
              ]),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  _openUrl(
                      'https://hivemoderation.com/ai-generated-content-detection');
                },
                icon: const Icon(Icons.verified_user_rounded, size: 16),
                label: const Text('Hive Moderation AI prüfen'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _kMuted,
                  side: const BorderSide(color: _kBorder),
                ),
              ),
            ])),
          ],
        ]),
      ),
    );
  }

  Widget _searchBtn(String label, IconData icon, VoidCallback onTap) =>
      Expanded(
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 14),
          label: Text(label, style: const TextStyle(fontSize: 14)),
          style: OutlinedButton.styleFrom(
            foregroundColor: _kAccent,
            side: const BorderSide(color: _kBorder),
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      );
}
