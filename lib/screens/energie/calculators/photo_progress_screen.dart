// Dated photos with notes, an own goal, the date of the next photo and a
// comparison of two photos. Photos stay on the device.
import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../data/spirit_practice.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/local_file_image.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/restriction_gate.dart';

// Result-Klasse statt Named-Record (dart2js stolpert über Named Records).
class _BodyMindSoulTags {
  final String body;
  final String mind;
  final String soul;
  const _BodyMindSoulTags(this.body, this.mind, this.soul);
}

class PhotoProgressScreen extends StatefulWidget {
  const PhotoProgressScreen({super.key, this.eingebettet = false});

  /// Shown as a tab of "Fortschritt", without its own bar.
  final bool eingebettet;

  @override
  State<PhotoProgressScreen> createState() => _PhotoProgressScreenState();
}

class _PhotoProgressScreenState extends State<PhotoProgressScreen>
    with TickerProviderStateMixin {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF131016);
  static const _accent = Color(0xFF9E38FF);
  static const _gold = Color(0xFFBB85FF);
  static const _kvKey = 'photo_progress_v1';
  static const _kGoal = 'photo_progress_goal_v1';
  static const _kNext = 'photo_progress_next_v1';

  /// Saved AI comparisons: pair of photo dates → text and day.
  static const _kReflexionen = 'photo_progress_reflexionen_v1';

  String _goal = '';
  DateTime? _next;

  List<_Snap> _snaps = [];
  bool _loading = true;
  int _compareIdxA = -1;
  int _compareIdxB = -1;
  String? _compareReflection;
  bool _loadingReflection = false;

  /// Day the shown AI comparison was saved, null if it is new or none.
  DateTime? _reflectionSaved;
  Map<String, Map<String, dynamic>> _reflexionen = {};

  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat(reverse: true);
    _load();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _goal = prefs.getString(_kGoal) ?? '';
    _next = DateTime.tryParse(prefs.getString(_kNext) ?? '');
    _snaps = savedEntries(prefs, _kvKey, _Snap.fromJson);
    _snaps.sort((a, b) => b.date.compareTo(a.date));
    try {
      final raw = prefs.getString(_kReflexionen);
      if (raw != null) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _reflexionen = {
          for (final e in map.entries)
            if (e.value is Map) e.key: Map<String, dynamic>.from(e.value as Map)
        };
      }
    } catch (e) {
      debugPrint('Foto-Vergleiche nicht lesbar: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  /// Key of a pair of photos, the earlier one first.
  String _paarKey(_Snap a, _Snap b) {
    final earlier = a.date.isBefore(b.date) ? a : b;
    final later = a.date.isBefore(b.date) ? b : a;
    return '${earlier.date.toIso8601String()}|${later.date.toIso8601String()}';
  }

  /// Shows a saved AI comparison of the chosen pair, if there is one.
  void _gespeicherteReflexion() {
    _compareReflection = null;
    _reflectionSaved = null;
    if (_compareIdxA < 0 || _compareIdxB < 0) return;
    final r = _reflexionen[_paarKey(_snaps[_compareIdxA], _snaps[_compareIdxB])];
    if (r == null) return;
    _compareReflection = '${r['text'] ?? ''}';
    _reflectionSaved = DateTime.tryParse('${r['wann']}');
  }

  Future<void> _reflexionSpeichern(String key, String text) async {
    _reflexionen[key] = {'text': text, 'wann': DateTime.now().toIso8601String()};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kReflexionen, jsonEncode(_reflexionen));
      if (mounted) setState(() => _reflectionSaved = DateTime.now());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Der KI-Vergleich wird angezeigt, ließ sich aber '
              'nicht speichern. Der Speicher des Handys ist vielleicht voll.')));
    }
  }

  /// Saved comparisons whose two photos still exist, newest first.
  List<(int, int, DateTime)> get _gespeichertePaare {
    final out = <(int, int, DateTime)>[];
    for (final e in _reflexionen.entries) {
      final teile = e.key.split('|');
      if (teile.length != 2) continue;
      final a = _snaps.indexWhere((s) => s.date.toIso8601String() == teile[0]);
      final b = _snaps.indexWhere((s) => s.date.toIso8601String() == teile[1]);
      if (a < 0 || b < 0) continue;
      out.add((a, b, DateTime.tryParse('${e.value['wann']}') ?? DateTime(2000)));
    }
    out.sort((x, y) => y.$3.compareTo(x.$3));
    return out;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kvKey, jsonEncode(_snaps.map((s) => s.toJson()).toList()));
  }

  Future<void> _addPhoto() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:
            Text('Fotos gehen nur in der App auf dem Handy, nicht im Browser.'),
        backgroundColor: meldungHinweis,
      ));
      return;
    }
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.camera, maxWidth: 1200);
    if (picked == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final filename = 'progress_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = '${dir.path}/$filename';
    await File(picked.path).copy(newPath);

    if (!mounted) return;
    final tags = await _askTags();
    if (tags == null || !mounted) return;

    setState(() {
      if (_next != null) _next = _inFourWeeks();
      _snaps.insert(
          0,
          _Snap(
            path: newPath,
            date: DateTime.now(),
            bodyNote: tags.body,
            mindNote: tags.mind,
            soulNote: tags.soul,
          ));
    });
    await _save();
    await _saveGoal();
  }

  DateTime _inFourWeeks() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 28);
  }

  Future<void> _saveGoal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGoal, _goal);
    final next = _next;
    if (next != null) await prefs.setString(_kNext, dayKey(next));
  }

  Future<void> _editGoal() async {
    final text = TextEditingController(text: _goal);
    var next = _next ?? _inFourWeeks();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (_, setDialog) => WBAlertDialog(
          backgroundColor: _surface,
          title: const Text('Dein Ziel',
              style: TextStyle(color: Colors.white, fontSize: 20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field('Was soll sich ändern?', text),
                const SizedBox(height: 12),
                TextButton.icon(
                  icon: const Icon(Icons.event_rounded, color: _gold),
                  label: Text('Nächstes Foto am ${_fmtDate(next)}',
                      style: const TextStyle(color: _gold, fontSize: 16)),
                  onPressed: () async {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final day = await showDatePicker(
                      context: dialog,
                      initialDate: next.isBefore(today) ? today : next,
                      firstDate: today,
                      lastDate: DateTime(now.year + 2, now.month, now.day),
                    );
                    if (day != null && dialog.mounted) {
                      setDialog(() => next = day);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white70)),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _goal = text.text.trim();
      _next = next;
    });
    await _saveGoal();
  }

  Widget _goalPanel() {
    final next = _next;
    final String when;
    if (next == null) {
      when = 'Schreib auf, was sich ändern soll, und wähl den Tag für dein '
          'nächstes Foto.';
    } else {
      final days = daysBetween(DateTime.now(), next);
      final n = days.abs();
      when =
          'Nächstes Foto am ${_fmtDate(next)}, ${days == 0 ? 'also heute' : days > 0 ? 'in $n ${n == 1 ? 'Tag' : 'Tagen'}' : 'seit $n ${n == 1 ? 'Tag' : 'Tagen'} dran'}.';
    }
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dein Ziel',
              style: TextStyle(
                  color: Color(0xFFF3ECE0),
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
          if (_goal.isNotEmpty) ...[
            const SizedBox(height: 6),
            PlainText(_goal,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
          ],
          const SizedBox(height: 6),
          Text(when,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 16, height: 1.4)),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _editGoal,
            child: Text(next == null ? 'Ziel festlegen' : 'Ziel ändern'),
          ),
        ],
      ),
    );
  }

  Widget _listForYou() {
    final age = daysBetween(_snaps.first.date, DateTime.now());
    final next = _next;
    final due = next != null && daysBetween(DateTime.now(), next) <= 0;
    return SpiritForYou(
      meaning: _snaps.length == 1
          ? 'Dein Anfang ist festgehalten. Ab dem zweiten Foto kannst du '
              'vergleichen.'
          : 'Du hast ${_snaps.length} Fotos. Das neueste ist '
              '${age == 0 ? 'von heute' : '${daysText(age)} alt'}.',
      today: due
          ? 'Mach heute dein nächstes Foto, am besten am selben Ort und bei '
              'ähnlichem Licht.'
          : next == null
              ? 'Leg oben dein Ziel und den Tag für das nächste Foto fest.'
              : 'Tu heute zehn Minuten etwas für dein Ziel.',
      question: 'Woran wirst du merken, dass du vorankommst?',
      source: 'Vor/Nach-Foto',
    );
  }

  Future<_BodyMindSoulTags?> _askTags() async {
    final body = TextEditingController();
    final mind = TextEditingController();
    final soul = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => WBAlertDialog(
        backgroundColor: _surface,
        title: const Text('Wie geht es dir heute?',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field('💪 Körper', body),
              const SizedBox(height: 10),
              _field('🧠 Geist', mind),
              const SizedBox(height: 10),
              _field('✨ Seele', soul),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: _accent),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (result == true) {
      return _BodyMindSoulTags(body.text, mind.text, soul.text);
    }
    return null;
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: _accent, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            filled: true,
            fillColor: Colors.black.withValues(alpha: 0.4),
            border: WBInsetBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _accent.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(int idx) async {
    final s = _snaps[idx];
    if (!await fragLoeschen(context,
        titel: 'Foto löschen?',
        text: 'Das Foto wird von deinem Handy gelöscht und lässt sich '
            'nicht zurückholen.')) {
      return;
    }
    if (!mounted) return;
    try {
      final f = File(s.path);
      if (await f.exists()) await f.delete();
    } catch (e) {
      debugPrint('delete file: $e');
      // Keep the entry: it is the only way to the file that still exists.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Foto lässt sich gerade nicht löschen. '
              'Versuch es gleich noch einmal.')));
      return;
    }
    if (!mounted) return;
    setState(() {
      _snaps.removeAt(idx);
      // The positions have moved.
      _compareIdxA = -1;
      _compareIdxB = -1;
    });
    await _save();
  }

  void _toggleCompare(int idx) {
    HapticFeedback.selectionClick();
    setState(() {
      _compareReflection = null;
      _reflectionSaved = null;
      if (_compareIdxA == idx) {
        _compareIdxA = -1;
      } else if (_compareIdxB == idx) {
        _compareIdxB = -1;
      } else if (_compareIdxA < 0) {
        _compareIdxA = idx;
      } else if (_compareIdxB < 0) {
        _compareIdxB = idx;
      } else {
        _compareIdxA = idx;
        _compareIdxB = -1;
      }
      _gespeicherteReflexion();
    });
  }

  Future<void> _requestAiReflection() async {
    if (_compareIdxA < 0 || _compareIdxB < 0) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _loadingReflection = true;
      _reflectionSaved = null;
    });
    final a = _snaps[_compareIdxA];
    final b = _snaps[_compareIdxB];
    final paar = _paarKey(a, b);
    final earlier = a.date.isBefore(b.date) ? a : b;
    final later = a.date.isBefore(b.date) ? b : a;
    final days = later.date.difference(earlier.date).inDays.abs();
    try {
      final prompt = StringBuffer()
        ..writeln('Reflektiere die Transformation einer Person über $days Tage')
        ..writeln('zwischen zwei Selbstbeobachtungs-Einträgen.')
        ..writeln('')
        ..writeln('VORHER (${_fmtDate(earlier.date)}):')
        ..writeln(
            '  💪 Körper: ${earlier.bodyNote.isEmpty ? "—" : earlier.bodyNote}')
        ..writeln(
            '  🧠 Geist: ${earlier.mindNote.isEmpty ? "—" : earlier.mindNote}')
        ..writeln(
            '  ✨ Seele: ${earlier.soulNote.isEmpty ? "—" : earlier.soulNote}')
        ..writeln('')
        ..writeln('NACHHER (${_fmtDate(later.date)}):')
        ..writeln(
            '  💪 Körper: ${later.bodyNote.isEmpty ? "—" : later.bodyNote}')
        ..writeln(
            '  🧠 Geist: ${later.mindNote.isEmpty ? "—" : later.mindNote}')
        ..writeln('  ✨ Seele: ${later.soulNote.isEmpty ? "—" : later.soulNote}')
        ..writeln('')
        ..writeln(
            'Gib eine 3-Absatz-Reflexion: 1) Welche Veränderung zeigt sich? '
            '2) Was darf gewürdigt werden? 3) Was ist als nächster Schritt sichtbar? '
            'Du-Form, warm aber direkt, ohne Esoterik-Klischees.');
      final token =
          Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/mentor/chat'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'personality': 'alchemist',
              'message': prompt.toString(),
              'world': 'energie',
              'conversationHistory': [],
              'fresh': true,
            }),
          )
          .timeout(const Duration(seconds: 35));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final answer = ((data['reply'] ??
                data['answer'] ??
                data['response'] ??
                data['message'] ??
                '') as String)
            .trim();
        if (mounted) {
          setState(() {
            _compareReflection = answer.isEmpty
                ? 'Die KI hat keine Antwort geschickt. Versuch es später noch '
                    'einmal.'
                : answer;
            _loadingReflection = false;
          });
        }
        if (answer.isNotEmpty) await _reflexionSpeichern(paar, answer);
        return;
      }
      if (mounted) {
        setState(() {
          _compareReflection =
              'Die KI antwortet gerade nicht. Versuch es später noch einmal.';
          _loadingReflection = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _compareReflection = '⚠️ Das hat nicht geklappt: ${wbErrorText(e)}';
          _loadingReflection = false;
        });
      }
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: !widget.eingebettet,
        child: _openPage(context),
      );

  Widget _neuKnopf() => FloatingActionButton.extended(
        heroTag: 'foto_neu',
        backgroundColor: _accent,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Neues Foto',
            style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: _addPhoto,
      );

  Widget _openPage(BuildContext context) {
    if (widget.eingebettet) {
      return Stack(fit: StackFit.expand, children: [
        _body(),
        Positioned(right: 16, bottom: 16, child: SafeArea(child: _neuKnopf())),
      ]);
    }
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Transformations-Chronik',
      ),
      floatingActionButton: _neuKnopf(),
      body: _body(),
    );
  }

  Widget _body() {
    return Stack(fit: StackFit.expand, children: [
        Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            gradient: RadialGradient(
              center: Alignment(0, -0.3),
              radius: 1.5,
              colors: [Color(0x55BF360C), Color(0x33260C08), _bg],
            ),
          ),
        ),
        const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 30)),
        SafeArea(
          child: _loading
              ? const WBLoading(world: WBWorld.energie)
              : _snaps.isEmpty
                  ? _buildEmpty()
                  : _compareIdxA >= 0 && _compareIdxB >= 0
                      ? _buildCompare()
                      : _buildList(),
        ),
        const IgnorePointer(child: WBVignette()),
      ]);
  }

  Widget _buildEmpty() {
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _goalPanel(),
          const SizedBox(height: 32),
          const Text('Noch keine Fotos',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Tippe unten auf „Neues Foto“. Die Bilder bleiben auf deinem Gerät.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
          ),
        ]);
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      itemCount: _snaps.length + 1,
      itemBuilder: (_, n) {
        if (n == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _goalPanel(),
                const SizedBox(height: 12),
                _listForYou(),
                ..._gespeicherteVergleiche(),
              ],
            ),
          );
        }
        final i = n - 1;
        final s = _snaps[i];
        final isCompA = _compareIdxA == i;
        final isCompB = _compareIdxB == i;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (isCompA || isCompB)
                  ? _accent
                  : _accent.withValues(alpha: 0.2),
              width: (isCompA || isCompB) ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: localFileImage(
                    s.path,
                    errorWidget: Container(
                      color: Colors.grey.shade800,
                      child: const Center(
                        child: Icon(Icons.broken_image,
                            size: 64, color: Colors.white24),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('${s.date.day}.${s.date.month}.${s.date.year}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            isCompA || isCompB
                                ? Icons.compare_arrows
                                : Icons.add_box_outlined,
                            color: _accent,
                            size: 20,
                          ),
                          tooltip: 'Für Vergleich auswählen',
                          onPressed: () => _toggleCompare(i),
                        ),
                        IconButton(
                          tooltip: 'Löschen',
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.white54, size: 20),
                          onPressed: () => _delete(i),
                        ),
                      ],
                    ),
                    if (s.bodyNote.isNotEmpty)
                      PlainText(s.bodyNote,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                    if (s.mindNote.isNotEmpty)
                      PlainText(s.mindNote,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                    if (s.soulNote.isNotEmpty)
                      PlainText(s.soulNote,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _gespeicherteVergleiche() {
    final paare = _gespeichertePaare;
    if (paare.isEmpty) return const [];
    return [
      const SizedBox(height: 12),
      const Text('Deine gespeicherten KI-Vergleiche',
          style: TextStyle(
              color: _gold, fontSize: 14, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      for (final (a, b, wann) in paare.take(5))
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.compare_rounded, color: _gold),
          title: Text(
              '${_fmtDate(_snaps[a].date.isBefore(_snaps[b].date) ? _snaps[a].date : _snaps[b].date)} → '
              '${_fmtDate(_snaps[a].date.isBefore(_snaps[b].date) ? _snaps[b].date : _snaps[a].date)}',
              style: const TextStyle(color: Colors.white, fontSize: 15)),
          subtitle: Text('Gespeichert am ${_fmtDate(wann)}',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          onTap: () => setState(() {
            _compareIdxA = a;
            _compareIdxB = b;
            _gespeicherteReflexion();
          }),
        ),
    ];
  }

  Widget _buildCompare() {
    final a = _snaps[_compareIdxA];
    final b = _snaps[_compareIdxB];
    final earlier = a.date.isBefore(b.date) ? a : b;
    final later = a.date.isBefore(b.date) ? b : a;
    final daysDiff = daysBetween(earlier.date, later.date);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: LinearGradient(colors: [
                    _accent.withValues(alpha: 0.3),
                    _gold.withValues(alpha: 0.15)
                  ]),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _accent.withValues(alpha: 0.4)),
                ),
                child: Column(children: [
                  Text('Vergleich · ${daysText(daysDiff)}',
                      style: const TextStyle(
                          color: _gold,
                          fontSize: 14,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('${_fmtDate(earlier.date)} → ${_fmtDate(later.date)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 320,
            child: Row(
              children: [
                Expanded(child: _compareSide(earlier, 'VORHER')),
                const SizedBox(width: 8),
                Expanded(child: _compareSide(later, 'NACHHER')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SpiritForYou(
            meaning: daysDiff == 0
                ? 'Beide Fotos sind vom selben Tag. Mit etwas Abstand siehst du '
                    'mehr.'
                : 'Zwischen den beiden Fotos '
                    '${daysDiff == 1 ? 'liegt ein Tag' : 'liegen $daysDiff Tage'}. '
                    'Schau zuerst auf deine Haltung und deinen Blick.',
            today: 'Nenn eine Sache, auf die du seit dem ersten Foto stolz '
                'bist, und sag sie laut.',
            question: 'Was hat sich verändert, das man auf dem Foto nicht '
                'sieht?',
            source: 'Vor/Nach-Foto',
          ),
          const SizedBox(height: 14),
          if (_compareReflection == null && !_loadingReflection)
            ElevatedButton.icon(
              onPressed: _requestAiReflection,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('KI-Transformations-Reflexion',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            )
          else if (_loadingReflection)
            Column(children: [
              AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => Container(
                  width: 80,
                  height: 80,
                  decoration: WBCoinDecoration(_accent),
                  child: const Center(
                      child: Icon(Icons.auto_awesome,
                          color: WBCoinDecoration.ink, size: 36)),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Der Alchemist liest deine Reise…',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
            ])
          else if (_compareReflection != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _accent.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.auto_awesome_rounded,
                              color: _gold, size: 16),
                          const SizedBox(width: 6),
                          const Text('Alchemist · Transformation',
                              style: TextStyle(
                                  color: _gold,
                                  fontSize: 14,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w700)),
                        ]),
                        const SizedBox(height: 10),
                        SelectableText(_compareReflection!,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.6)),
                        if (_reflectionSaved != null) ...[
                          const SizedBox(height: 8),
                          Text(
                              'Gespeichert am ${_fmtDate(_reflectionSaved!)}, '
                              'nur auf diesem Handy.',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          TextButton(
                            style: TextButton.styleFrom(
                                foregroundColor: _gold,
                                minimumSize: const Size(0, 44)),
                            onPressed: _requestAiReflection,
                            child: const Text('Neu vergleichen lassen'),
                          ),
                        ],
                      ]),
                ),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _compareIdxA = -1;
              _compareIdxB = -1;
              _compareReflection = null;
              _reflectionSaved = null;
            }),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70),
            label: const Text('Zurück zur Galerie',
                style: TextStyle(color: Colors.white70)),
            style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white24)),
          ),
        ],
      ),
    );
  }

  Widget _compareSide(_Snap s, String label) {
    return Container(
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            color: _accent,
            child: Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ClipRRect(
              child: localFileImage(
                s.path,
                errorWidget: Container(
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.broken_image,
                      size: 64, color: Colors.white24),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Text('${s.date.day}.${s.date.month}.${s.date.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ── PAINTER: Photo CineOrbs (warmes Orange-Gold) ─────────────────────────────

class _Snap {
  final String path;
  final DateTime date;
  final String bodyNote;
  final String mindNote;
  final String soulNote;
  const _Snap({
    required this.path,
    required this.date,
    required this.bodyNote,
    required this.mindNote,
    required this.soulNote,
  });
  Map<String, dynamic> toJson() => {
        'path': path,
        'date': date.toIso8601String(),
        'body': bodyNote,
        'mind': mindNote,
        'soul': soulNote,
      };
  factory _Snap.fromJson(Map<String, dynamic> j) => _Snap(
        path: j['path'] as String,
        date: DateTime.parse(j['date'] as String),
        bodyNote: j['body'] as String? ?? '',
        mindNote: j['mind'] as String? ?? '',
        soulNote: j['soul'] as String? ?? '',
      );
}
