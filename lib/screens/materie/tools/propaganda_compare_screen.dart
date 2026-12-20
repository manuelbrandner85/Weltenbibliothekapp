// Shows the rhetorical means of one or two texts, each with the place in the
// text. There is no score: a number would only pretend to be a measurement.

import 'dart:convert';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/restriction_gate.dart';

const _ink = Colors.white;
const _inkSoft = Color(0xFFC4BCBC);
const _accent = Color(0xFF1970FF);
const _minChars = 40;
const _maxChars = 6000;

class TextMeans {
  const TextMeans(this.name, this.quote, this.effect);
  final String name;
  final String quote;
  final String effect;
}

class TextAnalysis {
  const TextAnalysis(this.core, this.means);
  final String core;
  final List<TextMeans> means;

  static String _plain(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-zäöüß0-9]+'), ' ').trim();

  /// Keeps only means whose quote really stands in [source].
  static TextAnalysis? parse(Object? json, String source) {
    if (json is! Map) return null;
    final text = _plain(source);
    return TextAnalysis('${json['core'] ?? ''}'.trim(), [
      for (final m in json['means'] is List ? json['means'] as List : const [])
        if (m is Map &&
            _plain('${m['quote'] ?? ''}').isNotEmpty &&
            text.contains(_plain('${m['quote']}')))
          TextMeans(
              '${m['name'] ?? ''}', '${m['quote']}', '${m['effect'] ?? ''}'),
    ]);
  }
}

class PropagandaCompareScreen extends StatefulWidget {
  const PropagandaCompareScreen({super.key});

  @override
  State<PropagandaCompareScreen> createState() =>
      _PropagandaCompareScreenState();
}

class _PropagandaCompareScreenState extends State<PropagandaCompareScreen> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  bool _loading = false;
  String? _error;
  List<TextAnalysis> _results = const [];
  String _difference = '';

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final texts = [
      for (final c in [_a, _b])
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ];
    if (texts.isEmpty || texts.any((t) => t.length < _minChars)) {
      setState(() => _error =
          'Füge mindestens einen Text mit $_minChars oder mehr Zeichen ein.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _results = const [];
      _difference = '';
    });
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/kaninchenbau/compare'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'texts': texts}),
          )
          .timeout(const Duration(seconds: 45));
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
      final list = data['texts'] as List;
      final results = [
        for (var i = 0; i < texts.length; i++)
          TextAnalysis.parse(list[i], texts[i])!,
      ];
      if (!mounted) return;
      setState(() {
        _results = results;
        _difference = '${data['difference'] ?? ''}'.trim();
      });
    } catch (e) {
      debugPrint('Textvergleich: $e');
      if (mounted) {
        setState(() => _error = 'Die Auswertung ist gerade nicht erreichbar. '
            'Versuch es später noch einmal.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _card(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: const Color(0xFF0D0D0F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: child,
      );

  Widget _field(TextEditingController c, String label) => TextField(
        controller: c,
        style: const TextStyle(color: _ink, fontSize: 16, height: 1.4),
        minLines: 3,
        maxLines: 7,
        maxLength: _maxChars,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          counterText: '',
          filled: true,
          fillColor: const Color(0x66000000),
          border: WBInsetBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

  Widget _result(String title, TextAnalysis r) => _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: _ink, fontSize: 16, fontWeight: FontWeight.w600)),
            if (r.core.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(r.core,
                  style:
                      const TextStyle(color: _ink, fontSize: 16, height: 1.45)),
            ],
            if (r.means.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text('Keine auffälligen sprachlichen Mittel gefunden.',
                    style: TextStyle(color: _inkSoft, fontSize: 14)),
              ),
            for (final m in r.means)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name,
                        style: const TextStyle(
                            color: Color(0xFF1970FF),
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text('„${m.quote}“',
                        style: const TextStyle(
                            color: _ink,
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            height: 1.4)),
                    if (m.effect.isNotEmpty)
                      Text(m.effect,
                          style: const TextStyle(
                              color: _inkSoft, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
          ],
        ),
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
      appBar: WBGlassAppBar(world: WBWorld.materie, title: 'Texte vergleichen'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(Column(children: [
            _field(_a, 'Erster Text'),
            const SizedBox(height: 12),
            _field(_b, 'Zweiter Text (freiwillig)'),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _run,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 50),
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(_loading ? 'Wird gelesen …' : 'Auswerten'),
              ),
            ),
          ])),
          if (_error != null)
            _card(Text(_error!,
                style:
                    const TextStyle(color: Color(0xFFFFB4A9), fontSize: 16))),
          if (_difference.isNotEmpty && _results.length == 2)
            _card(Text(_difference,
                style:
                    const TextStyle(color: _ink, fontSize: 16, height: 1.45))),
          for (var i = 0; i < _results.length; i++)
            _result(i == 0 ? 'Erster Text' : 'Zweiter Text', _results[i]),
          const Text(
            'Die Texte werden zum Auswerten an eine KI geschickt. Sie kann sich '
            'irren. Gezeigt werden nur Stellen, die wirklich im Text stehen.',
            style: TextStyle(color: _inkSoft, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}
