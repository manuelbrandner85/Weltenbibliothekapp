import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../kaninchenbau/services/kb_result.dart';
import '../../../utils/osint_result_share.dart';
import '../../../widgets/restriction_gate.dart';

// ─────────────────────────────────────────────────────────────────────────────
// M-X7 — Länder-Vergleich (Bevölkerung, Fläche, Gini, Sprachen, Währung)
// Datenquellen: mledoze/countries und Weltbank (kostenlos, kein API-Key).
// ─────────────────────────────────────────────────────────────────────────────

const _kBg = Color(0xFF050606);
const _kSurface = Color(0xFF0D0D0F);
const _kAccent = Color(0xFF1970FF);
const _kText = Colors.white;
const _kMuted = Color(0xFFB0A0A0);
const _kBorder = Color(0x331970FF);

/// Findet ein Land über den deutschen oder englischen Namen oder den
/// Ländercode.
@visibleForTesting
Map<String, dynamic>? findCountry(
    List<Map<String, dynamic>> countries, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return null;
  List<String> names(Map<String, dynamic> c) {
    final name = c['name'] as Map?;
    final german = (c['translations'] as Map?)?['deu'] as Map?;
    return [
      name?['common'],
      german?['common'],
      name?['official'],
      german?['official'],
    ].map((e) => kbText(e).toLowerCase()).toList();
  }

  bool byCode(Map<String, dynamic> c) => [
        c['cca2'],
        c['cca3'],
        ...?(c['altSpellings'] as List?),
      ].any((e) => kbText(e).toLowerCase() == q);

  for (final test in <bool Function(Map<String, dynamic>)>[
    (c) => names(c).contains(q),
    byCode,
    if (q.length > 2) (c) => names(c).any((n) => n.startsWith(q)),
    if (q.length > 3) (c) => names(c).any((n) => n.contains(q)),
  ]) {
    for (final c in countries) {
      if (test(c)) return c;
    }
  }
  return null;
}

class CountryCompareTool extends StatefulWidget {
  const CountryCompareTool({super.key});

  @override
  State<CountryCompareTool> createState() => _CountryCompareToolState();
}

class _CountryCompareToolState extends State<CountryCompareTool> {
  final _aCtrl = TextEditingController();
  final _bCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _a;
  Map<String, dynamic>? _b;

  @override
  void dispose() {
    _aCtrl.dispose();
    _bCtrl.dispose();
    super.dispose();
  }

  static List<Map<String, dynamic>>? _countries;

  Future<
      List<
          Map<String,
              dynamic>>> _loadCountries() async => _countries ??= (await kbGetJson(
          Uri.parse(
              'https://raw.githubusercontent.com/mledoze/countries/master/countries.json'),
          seconds: 30) as List)
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  /// Neuester Weltbank-Wert je Land (ISO-2) mit "value" und "date", null =
  /// Weltbank nicht erreichbar.
  Future<Map<String, Map<dynamic, dynamic>>?> _worldBank(
      Set<String> codes, String indicator) async {
    try {
      final body = await kbGetJson(Uri.parse(
          'https://api.worldbank.org/v2/country/${codes.join(';')}/indicator/$indicator?format=json&mrnev=1'));
      final rows = body is List && body.length > 1 && body[1] is List
          ? body[1] as List
          : const [];
      return {
        for (final r in rows.whereType<Map>())
          if (r['value'] is num) kbText((r['country'] as Map?)?['id']): r,
      };
    } catch (e) {
      debugPrint('Weltbank $indicator: $e');
      return null;
    }
  }

  Future<void> _compare() async {
    final a = _aCtrl.text.trim();
    final b = _bCtrl.text.trim();
    if (a.isEmpty || b.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _a = null;
      _b = null;
    });
    try {
      final countries = await _loadCountries();
      final first = findCountry(countries, a);
      final second = findCountry(countries, b);
      if (first == null || second == null) {
        if (mounted) {
          setState(() => _error =
              'Land „${first == null ? a : b}“ nicht gefunden. Bitte die '
                  'Schreibweise prüfen.');
        }
        return;
      }
      final codes = {kbText(first['cca2']), kbText(second['cca2'])};
      final bank = await Future.wait([
        _worldBank(codes, 'SP.POP.TOTL'),
        _worldBank(codes, 'SI.POV.GINI'),
      ]);
      Map<String, dynamic> merge(Map<String, dynamic> c) {
        final people = bank[0]?[c['cca2']];
        final gini = bank[1]?[c['cca2']];
        return {
          ...c,
          if (people != null) 'population': people['value'],
          if (people != null) 'populationYear': people['date'],
          if (gini != null) 'gini': {kbText(gini['date']): gini['value']},
        };
      }

      if (!mounted) return;
      setState(() {
        _a = merge(first);
        _b = merge(second);
        if (bank.contains(null)) {
          _error = 'Die Weltbank ist gerade nicht erreichbar. Einwohnerzahl '
              'oder Gini-Index fehlen deshalb. Bitte später erneut vergleichen.';
        }
      });
    } catch (e) {
      debugPrint('Ländervergleich: $e');
      if (mounted) {
        setState(() =>
            _error = 'Quelle gerade nicht erreichbar. Bitte erneut versuchen.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Feld-Extraktoren ──────────────────────────────────────────────────────
  String _commonName(Map<String, dynamic>? c) =>
      kbTextOrNull(((c?['translations'] as Map?)?['deu'] as Map?)?['common']) ??
      kbTextOrNull((c?['name'] as Map?)?['common']) ??
      '-';

  String _flagEmoji(Map<String, dynamic>? c) => kbText(c?['flag']);

  String _population(Map<String, dynamic>? c) {
    final p = c?['population'];
    return p is num
        ? '${_grouped(p.toInt())} (${kbText(c?['populationYear'])})'
        : '-';
  }

  String _area(Map<String, dynamic>? c) {
    final a = c?['area'];
    return a is num && a > 0 ? '${_grouped(a.round())} km²' : '-';
  }

  String _density(Map<String, dynamic>? c) {
    final p = c?['population'];
    final a = c?['area'];
    if (p is num && a is num && a > 0) {
      return '${(p / a).toStringAsFixed(1)} /km²';
    }
    return '-';
  }

  String _capital(Map<String, dynamic>? c) {
    final cap = c?['capital'];
    return (cap is List && cap.isNotEmpty) ? cap.join(', ') : '-';
  }

  String _region(Map<String, dynamic>? c) {
    final r = c?['region']?.toString() ?? '';
    final s = c?['subregion']?.toString() ?? '';
    if (r.isEmpty) return '-';
    return s.isEmpty ? r : '$r / $s';
  }

  String _currencies(Map<String, dynamic>? c) {
    final cur = c?['currencies'];
    if (cur is! Map || cur.isEmpty) return '-';
    return cur.entries.map((e) {
      final name = (e.value as Map?)?['name']?.toString() ?? e.key;
      return '$name (${e.key})';
    }).join(', ');
  }

  String _languages(Map<String, dynamic>? c) {
    final lang = c?['languages'];
    if (lang is! Map || lang.isEmpty) return '-';
    return lang.values.map((v) => v.toString()).join(', ');
  }

  String _gini(Map<String, dynamic>? c) {
    final g = c?['gini'];
    if (g is! Map || g.isEmpty) return '-';
    // Neuestes verfügbares Jahr.
    final years = g.keys.map((k) => k.toString()).toList()..sort();
    final latest = years.last;
    return '${g[latest]} (${latest})';
  }

  String _grouped(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Map<String, dynamic>? get _shareResult {
    if (_a == null || _b == null) return null;
    return {
      _commonName(_a): {
        'Bevölkerung': _population(_a),
        'Fläche': _area(_a),
        'Dichte': _density(_a),
        'Hauptstadt': _capital(_a),
        'Region': _region(_a),
        'Gini': _gini(_a),
      },
      _commonName(_b): {
        'Bevölkerung': _population(_b),
        'Fläche': _area(_b),
        'Dichte': _density(_b),
        'Hauptstadt': _capital(_b),
        'Region': _region(_b),
        'Gini': _gini(_b),
      },
    };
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

  Widget _input(TextEditingController ctrl, String hint) => TextField(
        controller: ctrl,
        style: const TextStyle(color: _kText),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: _kMuted.withValues(alpha: 0.6)),
          isDense: true,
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
        onSubmitted: (_) => _compare(),
      );

  Widget _compareRow(String label, String va, String vb) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: _kMuted,
                  fontSize: 12,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Text(va,
                    style: const TextStyle(color: _kText, fontSize: 14))),
            const SizedBox(width: 12),
            Expanded(
                child: Text(vb,
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: _kText, fontSize: 14))),
          ]),
          const SizedBox(height: 6),
          Container(height: 1, color: _kBorder),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final ready = _a != null && _b != null;
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: Row(children: [
          const Icon(Icons.public_rounded, color: Color(0xFF1970FF), size: 22),
          const SizedBox(width: 8),
          const Text('Länder-Vergleich',
              style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          OsintResultShare.actionButton(
            context,
            toolName: 'Länder-Vergleich',
            query: '${_aCtrl.text} vs ${_bCtrl.text}',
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
            const Text('Zwei Länder vergleichen',
                style: TextStyle(color: _kMuted, fontSize: 14)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _input(_aCtrl, 'Deutschland')),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child:
                    Text('vs', style: TextStyle(color: _kMuted, fontSize: 14)),
              ),
              Expanded(child: _input(_bCtrl, 'Frankreich')),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _compare,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.compare_arrows_rounded, size: 18),
                label: const Text('Vergleichen'),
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
            source:
                'Stammdaten (Fläche, Hauptstadt, Sprachen, Währung) aus dem '
                'offenen Länderverzeichnis, Einwohnerzahl und Gini-Index von '
                'der Weltbank.',
            accent: _kAccent,
            sources: [
              OsintSource(
                  'Länderverzeichnis', 'https://github.com/mledoze/countries'),
              OsintSource('Weltbank', 'https://data.worldbank.org'),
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
          if (ready)
            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Row(children: [
                    Text(_flagEmoji(_a), style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(_commonName(_a),
                          style: const TextStyle(
                              color: _kText,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
                Expanded(
                  child:
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Expanded(
                      child: Text(_commonName(_b),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              color: _kText,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 6),
                    Text(_flagEmoji(_b), style: const TextStyle(fontSize: 20)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              _compareRow('Bevölkerung', _population(_a), _population(_b)),
              _compareRow('Fläche', _area(_a), _area(_b)),
              _compareRow('Dichte', _density(_a), _density(_b)),
              _compareRow('Hauptstadt', _capital(_a), _capital(_b)),
              _compareRow('Region', _region(_a), _region(_b)),
              _compareRow('Gini-Index', _gini(_a), _gini(_b)),
              _compareRow('Währung', _currencies(_a), _currencies(_b)),
              _compareRow('Sprachen', _languages(_a), _languages(_b)),
            ])),
        ]),
      ),
    );
  }
}
