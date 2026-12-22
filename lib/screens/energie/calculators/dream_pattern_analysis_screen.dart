// What the stored dreams have in common. The summary is counted on the device;
// the AI reading of the dream texts is an extra.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';

import 'package:weltenbibliothek/services/spirit_store.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../services/dream_patterns.dart';
import '../../../services/dream_symbol_matcher.dart';
import '../../../services/spirit_diary.dart';
import '../../../widgets/spirit_for_you.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../../widgets/restriction_gate.dart';

/// Remembered yes to sending dream texts to the AI.
const traumKiZustimmungKey = 'traum_ki_zustimmung_v1';

/// How many of the newest dreams go to the AI, at most.
const traumKiHoechstzahl = 20;

class DreamPatternAnalysisScreen extends StatefulWidget {
  const DreamPatternAnalysisScreen(
      {super.key, this.eingebettet = false, this.oben, this.vorschau});

  /// Shown as a tab inside the dream interpretation, without its own bar.
  final bool eingebettet;

  /// Shown above the patterns, e.g. the counts of the journal.
  final Widget? oben;

  /// For preview pictures: dreams to show instead of the stored ones.
  final List<Map<String, dynamic>>? vorschau;

  @override
  State<DreamPatternAnalysisScreen> createState() =>
      _DreamPatternAnalysisScreenState();
}

class _DreamPatternAnalysisScreenState
    extends State<DreamPatternAnalysisScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF1B171F);
  static const _accent = Color(0xFF9E38FF);
  static const _accentLight = Color(0xFF7986CB);

  DreamPatterns _patterns = DreamPatterns(const []);
  bool _loading = true;
  String? _analysis;
  bool _analyzing = false;
  String? _error;

  /// Text that is already in the diary.
  String? _saved;

  /// Counts requests; a cancelled one is ignored when it comes back.
  int _anfrage = 0;
  bool _zugestimmt = false;

  List<Map<String, dynamic>> get _entries => _patterns.rows;

  String _name(String key) => DreamSymbolMatcher.instance.nameOf(key);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _zugestimmt = prefs.getBool(traumKiZustimmungKey) ?? false;
      final data =
          widget.vorschau ?? await SpiritStore.of('dream_journal_v2').rows();
      if (!mounted) return;
      final list = data.take(60).toList();
      setState(() {
        _patterns = DreamPatterns(list);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Deine Träume konnten nicht geladen werden. ${wbErrorText(e)}';
      });
    }
  }

  Future<void> _save() async {
    final text = [
      ..._patterns.sentences(_name),
      if (_analysis != null) '\n$_analysis',
    ].join('\n');
    if (text == _saved) return;
    try {
      await SpiritDiary.saveNote(tool: 'Traum-Muster', result: text, note: '');
      if (!mounted) return;
      setState(() => _saved = text);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Steht jetzt in deinem Tagebuch.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Versuch es noch '
              'einmal.')));
    }
  }

  static const _offline =
      'Die ausführliche Deutung ist gerade nicht erreichbar. Deine Auswertung '
      'oben bleibt. Versuch es später noch einmal.';

  /// Asks before any dream text leaves the phone. The yes can be
  /// remembered and taken back.
  Future<bool> _frageZustimmung() async {
    if (_zugestimmt) return true;
    final n = _entries.length > traumKiHoechstzahl
        ? traumKiHoechstzahl
        : _entries.length;
    var merken = true;
    final ja = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) => AlertDialog(
          backgroundColor: _surface,
          title: const Text('Deine Traumtexte gehen an die KI',
              style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Für die ausführliche Deutung werden deine $n neuesten '
                  'Träume zur Auswertung an die KI gesendet: Datum, Titel, '
                  'Text (je bis zu 400 Zeichen), Stimmung und Symbole. Sie '
                  'gehen an den Server der Weltenbibliothek und von dort an '
                  'ein KI-Sprachmodell.',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Die Auswertung oben (Symbole, Stimmungen) wird nur auf '
                  'deinem Handy gezählt und braucht das nicht.',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: merken,
                  onChanged: (v) => setInner(() => merken = v ?? false),
                  title: const Text('Nicht jedes Mal fragen',
                      style: TextStyle(color: Colors.white, fontSize: 15)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Einverstanden, senden'),
            ),
          ],
        ),
      ),
    );
    if (ja != true) return false;
    if (merken) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(traumKiZustimmungKey, true);
        if (mounted) setState(() => _zugestimmt = true);
      } catch (_) {
        // Not remembered: next time it asks again, which is fine.
      }
    }
    return true;
  }

  Future<void> _zustimmungZuruecknehmen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(traumKiZustimmungKey);
      if (!mounted) return;
      setState(() => _zugestimmt = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Ab jetzt fragt die App vor jedem Senden wieder.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das hat nicht geklappt. Versuch es noch einmal.')));
    }
  }

  void _abbrechen() {
    _anfrage++;
    setState(() => _analyzing = false);
  }

  Future<void> _runAIAnalysis() async {
    if (_entries.isEmpty) return;
    if (!await _frageZustimmung() || !mounted) return;
    final anfrage = ++_anfrage;
    setState(() {
      _analyzing = true;
      _analysis = null;
      _error = null;
    });

    // Zusammenfassung MIT echten Traumtexten (User wollte konkrete statt
    // generische Deutung). Letzte 20 Traum-Beschreibungen werden gekuerzt
    // mitgeschickt — die KI hat dann Substanz statt nur Zaehl-Statistik.
    final summary = StringBuffer()
      ..writeln('Anzahl Träume gesamt: ${_entries.length}')
      ..writeln('Davon Klarträume: ${_patterns.lucid}')
      ..writeln(
          'Häufigste Symbole: ${_patterns.symbols.entries.take(15).map((e) => '${_name(e.key)} (${e.value}x)').join(', ')}')
      ..writeln(
          'Stimmungen: ${_patterns.moods.entries.map((e) => '${e.key} (${e.value}x)').join(', ')}')
      ..writeln('')
      ..writeln(
          '=== Letzte Traum-Einträge (chronologisch, neueste zuerst) ===');

    final maxEntries = _entries.length > traumKiHoechstzahl
        ? traumKiHoechstzahl
        : _entries.length;
    for (var i = 0; i < maxEntries; i++) {
      final e = _entries[i];
      final date = (e['dream_date'] ?? e['created_at'] ?? '')
          .toString()
          .split('T')
          .first;
      final title = (e['title'] ?? '').toString().trim();
      var desc = (e['description'] ?? '').toString().trim();
      if (desc.length > 400) desc = '${desc.substring(0, 400)}...';
      final mood = (e['mood'] ?? '').toString();
      final lucid = e['lucid'] == true ? ' [Klartraum]' : '';
      final recur = e['recurring'] == true ? ' [wiederkehrend]' : '';
      final tags = (e['symbol_tags'] as List?)?.cast<String>() ?? const [];
      summary
        ..writeln('')
        ..writeln(
            '[$date]${title.isNotEmpty ? " $title" : ""} (Stimmung: $mood)$lucid$recur')
        ..writeln(desc)
        ..writeln(tags.isEmpty ? '' : 'Tags: ${tags.map(_name).join(", ")}');
    }

    final message = 'Analysiere diese konkreten Träume eines Users und erkenne '
        'individuelle Muster, wiederkehrende Motive, emotionale Themen und '
        'persönliche Botschaften des Unbewussten. Gehe auf die EINZELNEN '
        'Traum-Inhalte ein (zitiere kurz), nicht nur auf die Statistik.\n\n'
        'Struktur deiner Antwort:\n'
        '1) Dominante persönliche Themen (mit Bezug auf konkrete Träume)\n'
        '2) Symbol-Cluster und ihre individuelle Bedeutung für diesen User\n'
        '3) Was das Unbewusste vermutlich verarbeitet\n'
        '4) Konkrete Empfehlung für die nächste Woche\n\n'
        '${summary.toString()}';

    try {
      final supa = Supabase.instance.client;
      final token = supa.auth.currentSession?.accessToken ?? '';
      final userId = supa.auth.currentUser?.id ?? '';
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/mentor/chat'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'personality': 'heiler',
              'message': message,
              'conversationHistory': [],
              'fresh': true,
              'world': 'energie',
              'userId': userId,
              'systemPrompt': 'Du bist ein erfahrener Traum-Deuter im Stil von C.G. Jung. '
                  'Du bekommst KONKRETE Traum-Inhalte eines einzelnen Users mit '
                  'Datum, Beschreibung, Stimmung und Symbol-Tags. Lies sie '
                  'sorgfältig und deute persönlich - nicht allgemein. '
                  'Zitiere kurz aus den Träumen wenn passend (in Anführungszeichen). '
                  'Erkenne wiederkehrende Archetypen, Schatten-Aspekte, Wandlungs-Motive '
                  'die SICH AUS DIESEN konkreten Träumen ergeben. Vermeide generische '
                  'Floskeln wie "Wasser symbolisiert Emotionen" - werde spezifisch '
                  'für diesen User. Du-Form, warm, ohne Disclaimer.',
              'mentorDisplayName': 'Traum-Deuter',
              'mentorAvatarEmoji': '💭',
            }),
          )
          .timeout(const Duration(seconds: 60));
      if (!mounted || anfrage != _anfrage) return;
      final data = res.statusCode == 200
          ? jsonDecode(res.body) as Map<String, dynamic>
          : const <String, dynamic>{};
      final reply =
          '${data['response'] ?? data['message'] ?? data['reply'] ?? ''}'
              .trim();
      setState(() {
        if (reply.isEmpty) {
          _error = _offline;
        } else {
          _analysis = reply;
        }
      });
    } catch (_) {
      if (mounted && anfrage == _anfrage) setState(() => _error = _offline);
    } finally {
      if (mounted && anfrage == _anfrage) setState(() => _analyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: !widget.eingebettet,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final body = _loading
        ? const WBLoading(world: WBWorld.energie)
        : _entries.isEmpty
            ? _buildEmpty()
            : _buildContent();
    if (widget.eingebettet) return body;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent,
        title: const Text('Traum-Muster'),
      ),
      body: body,
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          const Text('💭', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          WBEmptyText(_error ?? 'Noch keine Träume aufgeschrieben',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Schreib in der Traumdeutung ein paar Träume auf. Hier siehst du dann, was öfter vorkommt.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
          if (!widget.eingebettet)
            if (openSpiritTool case final open?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFBB85FF),
                      minimumSize: const Size(0, 44)),
                  onPressed: () => open(context, 'Traumdeutung'),
                  child: const Text('Zur Traumdeutung'),
                ),
              ),
        ]),
      ),
    );
  }

  Widget _buildContent() {
    final symbol = _patterns.mainSymbol;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        if (widget.oben case final oben?) ...[oben, const SizedBox(height: 16)],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
                colors: [_accent, _accent.withValues(alpha: 0.4)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Deine letzten Träume',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              for (final s in _patterns.sentences(_name))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(s,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 16, height: 1.4)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SpiritForYou(
          meaning: symbol == null
              ? 'Ein Muster zeigt sich meist erst nach einigen Träumen. Jeder '
                  'neue Eintrag macht das Bild klarer.'
              : '„${_name(symbol)}“ kommt in deinen Träumen immer wieder. Das '
                  'Thema dahinter beschäftigt dich wahrscheinlich gerade.',
          today: dreamStep(_patterns.mainMood),
          question:
              symbol == null ? null : dreamQuestion(symbol, _name(symbol)),
          source: 'Traum-Muster',
          tool: 'Traumdeutung',
          toolLabel: 'Traum aufschreiben',
        ),
        const SizedBox(height: 18),
        const Text('Deine Symbole',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final s in _patterns.symbols.entries.take(20))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _accent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _accentLight.withValues(alpha: 0.4)),
              ),
              child: Text('${_name(s.key)} · ${s.value}',
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
        ]),
        const SizedBox(height: 24),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFBB85FF)),
            onPressed: _save,
            icon: const Icon(Icons.bookmark),
            label: const Text('Ins Tagebuch speichern'),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _accentLight.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2, right: 10),
                child: Icon(Icons.info_outline, color: _accentLight, size: 20),
              ),
              Expanded(
                child: Text(
                  'Hinweis: Für die ausführliche Deutung werden deine '
                  'Traumtexte (die neuesten $traumKiHoechstzahl) zur Auswertung '
                  'an die KI gesendet. ${_zugestimmt ? 'Du hast zugestimmt.' : 'Vorher fragt dich die App.'}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.5),
                ),
              ),
            ],
          ),
        ),
        if (_zugestimmt)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFBB85FF),
                  minimumSize: const Size(0, 44)),
              onPressed: _zustimmungZuruecknehmen,
              child: const Text('Zustimmung zurücknehmen'),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _analyzing ? null : _runAIAnalysis,
            icon: _analyzing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.auto_awesome),
            label: Text(
                _analyzing ? 'Einen Moment…' : 'Ausführlich deuten lassen',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, letterSpacing: 0)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentLight,
              foregroundColor: _bg,
              shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        if (_analyzing)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFBB85FF),
                  minimumSize: const Size(0, 44)),
              onPressed: _abbrechen,
              child: const Text('Abbrechen'),
            ),
          ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.4)),
        ],
        if (_analysis != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: _surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _accentLight.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.auto_awesome, color: _accentLight),
                  const SizedBox(width: 8),
                  const Text('Ausführliche Deutung (KI)',
                      style: TextStyle(
                          color: _accentLight,
                          fontSize: 14,
                          letterSpacing: 0,
                          fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 10),
                SelectableText(_analysis!,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.6)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
