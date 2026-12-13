import 'package:weltenbibliothek/utils/wb_error_text.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../data/ursprung/originalakten.dart';
import '../../../widgets/ursprung/original_seiten.dart';
import '../../../utils/wb_network_image.dart';
import '../../../widgets/wb_empty_text.dart';

/// 👁️ RV Trainer — Controlled Remote Viewing nach Ingo Swann
///
/// Stufen:
///   1. Ideogramm + Gestalt-Wörter
///   2. Sensorische Eindrücke (Farben, Texturen, Temperatur)
///   3. Sketch-Canvas (vereinfacht: Notizfeld + Reveal)
///   Reveal: zeigt echtes Target-Bild + Score (Match-Heuristik).
class RvTrainerScreen extends StatefulWidget {
  const RvTrainerScreen({super.key});

  @override
  State<RvTrainerScreen> createState() => _RvTrainerScreenState();
}

class _RvTrainerScreenState extends State<RvTrainerScreen> {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _target; // {id, target_number}
  Map<String, dynamic>? _revealed; // full target after reveal
  int _stage = 0; // 0=intro, 1=stage1, 2=stage2, 3=stage3, 4=reveal
  final _gestaltCtrl = TextEditingController();
  final _sensoryCtrl = TextEditingController();
  final _sketchCtrl = TextEditingController();
  int _score = 0;
  DateTime? _startedAt;

  @override
  void initState() {
    super.initState();
    _loadTarget();
  }

  @override
  void dispose() {
    _gestaltCtrl.dispose();
    _sensoryCtrl.dispose();
    _sketchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTarget() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final res =
          await client.from('rv_targets').select('id,target_number').limit(200);
      final list = (res as List).cast<Map<String, dynamic>>();
      if (list.isEmpty) throw 'Keine RV-Targets in der Datenbank';
      list.shuffle();
      if (!mounted) return;
      setState(() {
        _target = list.first;
        _stage = 0;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = wbErrorText(e);
        _loading = false;
      });
    }
  }

  Future<void> _reveal() async {
    if (_target == null) return;
    setState(() => _loading = true);
    try {
      final client = Supabase.instance.client;
      final res = await client
          .from('rv_targets')
          .select('*')
          .eq('id', _target!['id'])
          .limit(1);
      final list = (res as List).cast<Map<String, dynamic>>();
      if (list.isEmpty) throw 'Target nicht gefunden';
      final t = list.first;

      // Simple match heuristic: count keyword overlap.
      final all = <String>{};
      for (final k
          in (t['gestalt_keywords'] as List? ?? const []).cast<String>()) {
        all.add(k.toLowerCase());
      }
      for (final k
          in (t['sensory_keywords'] as List? ?? const []).cast<String>()) {
        all.add(k.toLowerCase());
      }
      final response =
          ('${_gestaltCtrl.text} ${_sensoryCtrl.text} ${_sketchCtrl.text}')
              .toLowerCase();
      int hits = 0;
      for (final k in all) {
        if (k.length >= 3 && response.contains(k)) hits++;
      }
      final pct =
          all.isEmpty ? 0 : ((hits / all.length) * 100).clamp(0, 100).round();

      if (!mounted) return;
      setState(() {
        _revealed = t;
        _score = pct;
        _stage = 4;
        _loading = false;
      });

      try {
        final user = client.auth.currentUser;
        if (user != null && _target != null) {
          final secs = _startedAt == null
              ? null
              : DateTime.now().difference(_startedAt!).inSeconds;
          await client.from('rv_sessions').insert({
            'user_id': user.id,
            'target_id': _target!['id'],
            'stage1_response': {'gestalt': _gestaltCtrl.text.trim()},
            'stage2_response': {'sensory': _sensoryCtrl.text.trim()},
            'stage3_sketch_url': null, // text description only
            'score_percent': pct,
            'session_mode': 'training',
            'duration_seconds': secs,
          });
        }
      } catch (_) {/* non-fatal */}
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = wbErrorText(e);
        _loading = false;
      });
    }
  }

  void _next() {
    if (_stage == 0) {
      _startedAt = DateTime.now();
      setState(() => _stage = 1);
    } else if (_stage < 3) {
      setState(() => _stage++);
    } else {
      _reveal();
    }
  }

  /// Loads the user's past RV sessions and shows aggregate stats + history.
  Future<void> _showStats() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte zuerst anmelden')),
      );
      return;
    }

    List<Map<String, dynamic>> sessions = [];
    String? loadError;
    try {
      final res = await client
          .from('rv_sessions')
          .select('score_percent,created_at,duration_seconds')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(50);
      sessions = (res as List).cast<Map<String, dynamic>>();
    } catch (e) {
      loadError = e.toString();
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _bgDeep,
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _buildStatsSheet(sessions, loadError),
    );
  }

  Widget _buildStatsSheet(
      List<Map<String, dynamic>> sessions, String? loadError) {
    final scores = sessions
        .map((s) => (s['score_percent'] as num?)?.toInt() ?? 0)
        .toList();
    final count = scores.length;
    final avg =
        count == 0 ? 0 : (scores.reduce((a, b) => a + b) / count).round();
    final best = count == 0 ? 0 : scores.reduce((a, b) => a > b ? a : b);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: ListView(
          controller: scrollCtrl,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.ursprung,
                  color: _cyan.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Dein Verlauf',
              style: TextStyle(
                color: _cyan,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 16),
            if (loadError != null)
              Text(
                'Verlauf konnte nicht geladen werden.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              )
            else if (count == 0)
              WBEmptyText(
                'Noch keine Übung. Schließ einen Durchgang ab, '
                'um deine Trefferquote zu verfolgen.',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), height: 1.5),
              )
            else ...[
              Row(
                children: [
                  _statTile('$count', 'Übungen'),
                  const SizedBox(width: 10),
                  _statTile('$avg%', 'Ø Trefferquote'),
                  const SizedBox(width: 10),
                  _statTile('$best%', 'Bester Wert'),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Letzte Versuche',
                style: TextStyle(
                  color: _cyan.withValues(alpha: 0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 10),
              for (final s in sessions) _historyRow(s),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statTile(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cyan.withValues(alpha: 0.25)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_cyan.withValues(alpha: 0.1), _bgDeep],
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyRow(Map<String, dynamic> s) {
    final score = (s['score_percent'] as num?)?.toInt() ?? 0;
    final createdRaw = s['created_at'] as String?;
    final created = createdRaw != null ? DateTime.tryParse(createdRaw) : null;
    final dateStr = created != null
        ? '${created.day.toString().padLeft(2, '0')}.'
            '${created.month.toString().padLeft(2, '0')}.${created.year}'
        : '—';
    // Color the score: green high, amber mid, red low.
    final Color scoreColor = score >= 60
        ? const Color(0xFF66BB6A)
        : score >= 30
            ? const Color(0xFFFFB74D)
            : const Color(0xFFEF5350);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.remove_red_eye,
              size: 16, color: _cyan.withValues(alpha: 0.6)),
          const SizedBox(width: 10),
          Text(
            dateStr,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75), fontSize: 14),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              color: scoreColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$score%',
              style: TextStyle(
                color: scoreColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.ursprung),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: const Text(
          'Fernwahrnehmung üben',
          style: TextStyle(color: _cyan, letterSpacing: 0, fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: 'Dein Verlauf',
            icon: const Icon(Icons.insights_rounded, color: _cyan),
            onPressed: _showStats,
          ),
          if (_stage == 4)
            IconButton(
              tooltip: 'Aktualisieren',
              icon: const Icon(Icons.refresh, color: _cyan),
              onPressed: () {
                _gestaltCtrl.clear();
                _sensoryCtrl.clear();
                _sketchCtrl.clear();
                _revealed = null;
                _loadTarget();
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _loading
              ? const WBLoading(world: WBWorld.ursprung)
              : _error != null
                  ? WBErrorState(
                      world: WBWorld.ursprung,
                      message: _error!,
                      onRetry: _loadTarget,
                    )
                  : _buildStage(),
        ),
      ),
    );
  }

  Widget _buildStage() {
    if (_stage == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _cyan.withValues(alpha: 0.30)),
              gradient: LinearGradient(
                colors: [
                  _cyan.withValues(alpha: 0.10),
                  _bgDeep,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verstecktes Bild Nummer',
                  style: TextStyle(
                    color: _cyan.withValues(alpha: 0.7),
                    letterSpacing: 0,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _target?['target_number']?.toString() ?? '????',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w200,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hinter der Nummer steckt ein Bild, das du noch nicht siehst. '
                  'Schreib auf, was dir als Erstes einfällt.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.remove_red_eye,
                  size: 64,
                  color: _cyan.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 16),
                Text(
                  'Drei Schritte nach Ingo Swann.\nDann siehst du das Bild.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _next,
            style: ElevatedButton.styleFrom(
              backgroundColor: _cyan,
              foregroundColor: _bgDeep,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: WBSlabShape(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Starten',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0),
            ),
          ),
        ],
      );
    }

    if (_stage == 4) {
      final imageUrl = _revealed?['target_image_url'] as String?;
      final name = _revealed?['target_name'] as String? ?? '';
      final cat = _revealed?['target_category'] as String? ?? '';
      final desc = _revealed?['target_description'] as String? ?? '';
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: WBBoxDecoration(
                world: WBWorld.ursprung,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _cyan.withValues(alpha: 0.40)),
                gradient: LinearGradient(
                  colors: [
                    _cyan.withValues(alpha: 0.18),
                    _bgDeep,
                  ],
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Treffer',
                    style: TextStyle(
                      color: _cyan.withValues(alpha: 0.7),
                      letterSpacing: 0,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_score%',
                    style: const TextStyle(
                      color: _cyan,
                      fontSize: 64,
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'So entsteht die Zahl: Zu jedem Bild gehört eine Liste '
                    'mit Stichwörtern. Gezählt wird, wie viele davon in '
                    'deinem Text vorkommen. Wer viel schreibt, trifft leichter '
                    'ein Wort, und ein treffendes anderes Wort zählt nicht. '
                    'Schau deshalb selbst, was passt.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (imageUrl != null && imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image(
                  image: wbNetworkImage(imageUrl),
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: Colors.white.withValues(alpha: 0.05),
                    child: const Icon(
                      Icons.broken_image,
                      color: Colors.white24,
                      size: 48,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              cat,
              style: TextStyle(
                color: _cyan,
                fontSize: 14,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              desc,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            _summary('Schritt 1: Form', _gestaltCtrl.text),
            _summary('Schritt 2: Sinne', _sensoryCtrl.text),
            _summary('Schritt 3: Einzelheiten', _sketchCtrl.text),
            const SizedBox(height: 16),
            const OriginalSeiten(
              titel: 'So sahen die echten Versuche aus',
              text: 'Für die CIA und die US-Armee zeichneten Versuchspersonen '
                  'in den 1970er Jahren Orte, die sie nicht kannten. Hier '
                  'sind zwei Skizzen aus den freigegebenen Akten und das, was '
                  'die Prüfer dazu schrieben. Vergleich sie mit deinem '
                  'eigenen Versuch.',
              bilder: fernwahrnehmungSkizzen,
            ),
          ],
        ),
      );
    }

    final stageInfo = {
      1: const _StageInfo(
        'Schritt 1: Form',
        'Was kommt zuerst? Form, Größe, Material. Kurze Wörter reichen.',
        'z.B. „groß, hart, vertikal, hell"',
      ),
      2: const _StageInfo(
        'Schritt 2: Sinne',
        'Farben, Oberfläche, warm oder kalt, Geräusche, Gerüche.',
        'z.B. „warm, beige, sandig, leise, trocken"',
      ),
      3: const _StageInfo(
        'Schritt 3: Einzelheiten',
        'Beschreib, was du genauer siehst.',
        'z.B. „dreieckige Form, drei in einer Reihe, Wüstenboden"',
      ),
    }[_stage]!;

    final ctrl = _stage == 1
        ? _gestaltCtrl
        : _stage == 2
            ? _sensoryCtrl
            : _sketchCtrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          stageInfo.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          stageInfo.description,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: TextField(
            controller: ctrl,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            style: const TextStyle(color: Colors.white, height: 1.5),
            decoration: InputDecoration(
              hintText: stageInfo.hint,
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.30),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.04),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _cyan.withValues(alpha: 0.20)),
              ),
              enabledBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _cyan.withValues(alpha: 0.20)),
              ),
              focusedBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _cyan.withValues(alpha: 0.6)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _next,
          style: ElevatedButton.styleFrom(
            backgroundColor: _cyan,
            foregroundColor: _bgDeep,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: WBSlabShape(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            _stage < 3 ? 'Weiter' : 'Bild zeigen',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _summary(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _cyan.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: _cyan.withValues(alpha: 0.7),
                fontSize: 12,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageInfo {
  final String title;
  final String description;
  final String hint;
  const _StageInfo(this.title, this.description, this.hint);
}
