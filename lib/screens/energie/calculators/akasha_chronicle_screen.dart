// 🌌 AKASHA-CHRONIK · Cinematic Journal + AI-Reflexion + Mood-Tracking
//
// 7 Eintrag-Kategorien (Traum/Meditation/Insight/Frage/Vision/Synchro/Dankbarkeit)
// Stimmung 1-5 mit Emoji
// AI-Reflexion via /api/mentor/chat (alchemist) — spirituelle Deutung
// 30-Tage Mood-Chart
// Lokal + spirit_readings persistiert
// Streak-Counter für tägliches Schreiben

import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../core/storage/unified_storage_service.dart';
import '../../../data/spirit_practice.dart' show daysText;
import '../../../services/spirit_reading_service.dart';
import '../../../services/spirit_store.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/calendar_days.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';

class AkashaChronicleScreen extends StatefulWidget {
  const AkashaChronicleScreen({super.key});

  @override
  State<AkashaChronicleScreen> createState() => _AkashaChronicleScreenState();
}

class _AkashaChronicleScreenState extends State<AkashaChronicleScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF100D12);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF9E38FF);
  static const Color _accent = Color(0xFF9E38FF);
  static const Color _gold = Color(0xFFBB85FF);
  static const String _kvKey = 'akasha_chronicle_v1';

  List<_JournalEntry> _entries = [];
  _Category _selectedCat = _categories[0];
  int _selectedMood = 3;
  final _textCtrl = TextEditingController();
  bool _loading = true;
  String? _filterCat;

  /// Entry written just now; the closing card belongs to it.
  _JournalEntry? _latest;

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
    _textCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final out = savedEntries(prefs, _kvKey, _JournalEntry.fromJson);
    if (mounted) {
      setState(() {
        _entries = out;
        _loading = false;
      });
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _entries.take(200).map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_kvKey, list);
  }

  /// Days in a row with an entry, by calendar day. A run that ended
  /// yesterday still counts, since today is not over yet.
  int get _currentStreak => runOfDays(
        [
          for (final e in _entries)
            if (DateTime.tryParse(e.createdAt) != null)
              DateTime.parse(e.createdAt).toLocal(),
        ],
        DateTime.now(),
      );

  Future<void> _addEntry() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.mediumImpact();
    // The choice may change while the entry is being saved.
    final category = _selectedCat;
    final mood = _selectedMood;
    final entry = _JournalEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      category: category.code,
      mood: mood,
      text: text,
      reflection: null,
      createdAt: DateTime.now().toIso8601String(),
    );
    setState(() {
      _entries.insert(0, entry);
      _latest = entry;
      _textCtrl.clear();
    });
    await _persist();
    // Spirit-Readings (cloud)
    try {
      final username = UnifiedStorageService().getUsername('energie');
      final userId =
          await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
      await SpiritReadingService.instance.save(
        userId: userId,
        username: username,
        tool: 'akasha',
        summary: '${category.emoji} ${category.label} · Stimmung $mood',
        result: {
          'entry_id': entry.id,
          'category': category.code,
          'mood': mood,
          'text': text,
        },
      );
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          'Eintrag in Akasha-Chronik gespeichert · ${daysText(_currentStreak)} in Folge'),
      backgroundColor: _primary,
    ));
  }

  Future<void> _requestReflection(_JournalEntry entry) async {
    HapticFeedback.selectionClick();
    final idx = _entries.indexWhere((e) => e.id == entry.id);
    if (idx < 0) return;
    setState(() {
      _entries[idx] = _entries[idx].copyWith(reflectionLoading: true);
    });
    try {
      final prompt = StringBuffer()
        ..writeln(
            'Reflektiere folgenden Tagebuch-Eintrag aus spiritueller Sicht:')
        ..writeln(
            'Kategorie: ${_categories.firstWhere((c) => c.code == entry.category, orElse: () => _categories[0]).label}')
        ..writeln('Stimmung: ${entry.mood}/5')
        ..writeln('Text:')
        ..writeln('"${entry.text}"')
        ..writeln('')
        ..writeln('Gib eine warme, präzise Reflexion in 3-4 Sätzen. '
            'Spiegele das Wesentliche, biete eine Frage zur Vertiefung an. '
            'Du-Form, ohne esoterischen Kitsch, ohne Disclaimer.');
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
          .timeout(const Duration(seconds: 30));
      String reflection;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        reflection = ((data['reply'] ??
                data['answer'] ??
                data['response'] ??
                data['message'] ??
                '') as String)
            .trim();
      } else {
        reflection = '';
      }
      if (reflection.isEmpty) throw const FormatException('no answer');
      if (!mounted) return;
      setState(() {
        final i = _entries.indexWhere((e) => e.id == entry.id);
        if (i >= 0) {
          _entries[i] = _entries[i]
              .copyWith(reflection: reflection, reflectionLoading: false);
        }
      });
      await _persist();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        final i = _entries.indexWhere((e) => e.id == entry.id);
        if (i >= 0) {
          _entries[i] = _entries[i].copyWith(reflectionLoading: false);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Die KI antwortet gerade nicht. Dein Eintrag ist '
            'gespeichert. Versuch es später noch einmal.'),
      ));
    }
  }

  Future<void> _deleteEntry(_JournalEntry entry) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => WBAlertDialog(
            backgroundColor: const Color(0xFF1A151D),
            shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
            title: const Text('Eintrag löschen?',
                style: TextStyle(color: Colors.white)),
            content: const Text(
              'Der Eintrag verschwindet von diesem Gerät und auch die Kopie in deinem Tagebuch und Konto.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Abbrechen',
                      style: TextStyle(color: Colors.white54))),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Löschen'),
              ),
            ],
          ),
        ) ??
        false;
    if (ok && mounted) {
      setState(() {
        _entries.removeWhere((e) => e.id == entry.id);
        if (_latest?.id == entry.id) _latest = null;
      });
      await _persist();
      final copy = await _deleteCopy(entry);
      if (!copy && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Auf diesem Gerät ist der Eintrag weg. Die Kopie im '
                'Konto ließ sich gerade nicht löschen, versuch es später '
                'noch einmal.')));
      }
    }
  }

  /// Deletes the copy in the Spirit diary, the same way it was saved
  /// (SpiritStore 'spirit_readings', which also deletes it in the account
  /// at the next sync). Older copies have no entry_id and are found by
  /// their text. False if it failed.
  Future<bool> _deleteCopy(_JournalEntry entry) async {
    try {
      final store = SpiritStore.of('spirit_readings');
      for (final r in await store.rows()) {
        if (r['tool'] != 'akasha') continue;
        final res = r['result'];
        if (res is! Map) continue;
        final same = res['entry_id'] == entry.id ||
            (res['entry_id'] == null &&
                res['text'] == entry.text &&
                res['category'] == entry.category);
        if (same) await store.delete('${r['id']}');
      }
      return true;
    } catch (e) {
      debugPrint('Akasha: copy not deleted: $e');
      return false;
    }
  }

  List<_JournalEntry> get _filtered {
    if (_filterCat == null) return _entries;
    return _entries.where((e) => e.category == _filterCat).toList();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Akasha-Chronik',
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Cosmic gradient
          Container(
            decoration: const WBBoxDecoration(
              world: WBWorld.energie,
              gradient: RadialGradient(
                center: Alignment(0, -0.4),
                radius: 1.5,
                colors: [Color(0x553D1F8C), Color(0x331A0833), _bgDark],
              ),
            ),
          ),
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 50)),
          SafeArea(
            child:
                _loading ? const WBLoading(world: WBWorld.energie) : _content(),
          ),
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }

  Widget _content() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _streakMoodHeader()),
        SliverToBoxAdapter(child: _entryComposer()),
        if (_latest case final entry?)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
            sliver: SliverToBoxAdapter(child: _closingCard(entry)),
          ),
        SliverToBoxAdapter(child: _filterRow()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
          sliver: _filtered.isEmpty
              ? SliverToBoxAdapter(child: _emptyHint())
              : SliverList.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) => _entryCard(_filtered[i]),
                ),
        ),
      ],
    );
  }

  Widget _streakMoodHeader() {
    final streak = _currentStreak;
    final last30 = _moodChart30Days();
    final entriesTotal = _entries.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  _primary.withValues(alpha: 0.2),
                  _accent.withValues(alpha: 0.08)
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(children: [
              Row(children: [
                _metric(
                    '🔥 In Folge', '$streak', 'Tag${streak == 1 ? "" : "e"}'),
                _metric('📖 Einträge', '$entriesTotal', 'gesamt'),
                _metric(
                    '💗 Ø Stimmung',
                    entriesTotal == 0
                        ? '–'
                        : (last30
                                    .where((e) => e > 0)
                                    .fold<int>(0, (s, e) => s + e) /
                                math.max(1, last30.where((e) => e > 0).length))
                            .toStringAsFixed(1),
                    '/ 5'),
              ]),
              const SizedBox(height: 12),
              const Text('Stimmung · 30 Tage',
                  style: TextStyle(
                      color: _gold,
                      fontSize: 14,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              SizedBox(
                height: 38,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: last30.map((m) {
                    final h = m == 0 ? 3.0 : 5.0 + (m / 5) * 28;
                    final col = m == 0
                        ? Colors.white.withValues(alpha: 0.08)
                        : _moodColor(m);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Container(
                          height: h,
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color: col,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(2)),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _metric(String label, String value, String unit) {
    return Expanded(
      child: Column(children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value,
                  style: const TextStyle(
                      color: _gold, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(width: 3),
              Text(unit,
                  style: const TextStyle(color: Colors.white54, fontSize: 14)),
            ]),
      ]),
    );
  }

  List<int> _moodChart30Days() {
    final map = <String, int>{};
    final newest = <String, String>{};
    for (final e in _entries) {
      if (e.createdAt.length < 10) continue;
      final d = e.createdAt.substring(0, 10);
      // Use the newest entry of each day, independent of list order.
      final seen = newest[d];
      if (seen == null || e.createdAt.compareTo(seen) > 0) {
        newest[d] = e.createdAt;
        map[d] = e.mood;
      }
    }
    final result = <int>[];
    for (int i = 29; i >= 0; i--) {
      final dt = DateTime.now().subtract(Duration(days: i));
      final key = dt.toIso8601String().substring(0, 10);
      result.add(map[key] ?? 0);
    }
    return result;
  }

  Color _moodColor(int m) {
    if (m <= 1) return const Color(0xFF455A64);
    if (m == 2) return const Color(0xFF6D4A94);
    if (m == 3) return const Color(0xFF8A4FC4);
    if (m == 4) return const Color(0xFF9E38FF);
    return const Color(0xFFBB85FF);
  }

  String _moodEmoji(int m) {
    switch (m) {
      case 1:
        return '😔';
      case 2:
        return '😐';
      case 3:
        return '🙂';
      case 4:
        return '😊';
      default:
        return '✨';
    }
  }

  Widget _entryComposer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Kategorie + Mood
              Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (_, i) {
                        final c = _categories[i];
                        final sel = c.code == _selectedCat.code;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedCat = c);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: WBBoxDecoration(
                                world: WBWorld.energie,
                                gradient: sel
                                    ? LinearGradient(colors: [
                                        c.color.withValues(alpha: 0.6),
                                        c.color.withValues(alpha: 0.2)
                                      ])
                                    : null,
                                color: sel
                                    ? null
                                    : Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: sel ? c.color : Colors.transparent),
                              ),
                              child: Row(children: [
                                WBEmojiIcon(c.emoji, size: 14),
                                const SizedBox(width: 4),
                                Text(c.label,
                                    style: TextStyle(
                                        color:
                                            sel ? Colors.white : Colors.white70,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                              ]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              // Mood
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(5, (i) {
                  final m = i + 1;
                  final sel = m == _selectedMood;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selectedMood = m);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: sel
                            ? _moodColor(m).withValues(alpha: 0.3)
                            : Colors.white.withValues(alpha: 0.05),
                        border: Border.all(
                            color: sel ? _moodColor(m) : Colors.transparent,
                            width: 2),
                      ),
                      child: Center(
                        child: Text(_moodEmoji(m),
                            style: const TextStyle(fontSize: 20)),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _textCtrl,
                maxLines: 4,
                maxLength: 1500,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Was passiert in deinem inneren Universum?',
                  hintStyle:
                      TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                  counterStyle:
                      const TextStyle(color: Colors.white60, fontSize: 14),
                  border: WBInsetBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addEntry,
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('In Akasha eintragen',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 0)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedCat.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _filterRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Row(children: [
        const Text('Filter',
            style: TextStyle(
                color: Colors.white60, fontSize: 14, letterSpacing: 0)),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 28,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterPill('Alle', null),
                ..._categories
                    .map((c) => _filterPill('${c.emoji} ${c.label}', c.code)),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _filterPill(String label, String? code) {
    final sel = code == _filterCat;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => setState(() => _filterCat = code),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: sel
                ? _primary.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sel ? _primary : Colors.transparent),
          ),
          child: Text(label,
              style: TextStyle(
                  color: sel ? Colors.white : Colors.white60,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _closingCard(_JournalEntry entry) {
    final text = _closing[entry.category] ?? _closing['insight']!;
    final heavy = entry.mood <= 2;
    return SpiritForYou(
      meaning: heavy
          ? '${text[0]} Heute ist es eher schwer. Auch das darf hier stehen.'
          : text[0],
      today: heavy
          ? 'Erzähl einem Menschen, dem du vertraust, wie es dir gerade geht.'
          : text[1],
      tool: text.length > 2 ? text[2] : null,
    );
  }

  Widget _emptyHint() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(children: [
        Icon(Icons.auto_stories_rounded,
            color: const Color(0xFF9B78FF).withValues(alpha: 0.4), size: 60),
        const SizedBox(height: 14),
        const Text('Deine Chronik ist noch unbeschrieben.',
            style: TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 4),
        const Text('Schreibe deinen ersten Eintrag oben.',
            style: TextStyle(
                color: Colors.white60,
                fontSize: 14,
                fontStyle: FontStyle.italic)),
      ]),
    );
  }

  Widget _entryCard(_JournalEntry entry) {
    final cat = _categories.firstWhere((c) => c.code == entry.category,
        orElse: () => _categories[0]);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cat.color.withValues(alpha: 0.3)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: cat.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cat.color.withValues(alpha: 0.5)),
                  ),
                  child: Text('${cat.emoji} ${cat.label}',
                      style: TextStyle(
                          color: cat.color,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Text(_moodEmoji(entry.mood),
                    style: const TextStyle(fontSize: 16)),
                const Spacer(),
                Text(_fmt(entry.createdAt),
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 14)),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Mehr Optionen',
                  icon: const Icon(Icons.more_horiz_rounded,
                      color: Colors.white60, size: 18),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: () => _showEntryActions(entry),
                ),
              ]),
              const SizedBox(height: 10),
              SelectableText.rich(TextSpan(text: entry.text),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.5)),
              const SizedBox(height: 10),
              if (entry.reflection != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _primary.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.auto_awesome_rounded,
                              color: _gold, size: 12),
                          const SizedBox(width: 4),
                          Text('Gedanken der KI',
                              style: TextStyle(
                                  color: _gold.withValues(alpha: 0.9),
                                  fontSize: 14,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w700)),
                        ]),
                        const SizedBox(height: 6),
                        SelectableText(entry.reflection!,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.6,
                                fontStyle: FontStyle.italic)),
                      ]),
                ),
              ] else if (entry.reflectionLoading == true) ...[
                AnimatedBuilder(
                  animation: _glowCtrl,
                  builder: (_, __) => Row(children: [
                    Icon(Icons.auto_awesome,
                        color: const Color(0xFF9B78FF)
                            .withValues(alpha: 0.5 + 0.3 * _glowCtrl.value),
                        size: 14),
                    const SizedBox(width: 6),
                    Text('Die KI denkt nach …',
                        style: TextStyle(
                            color: Colors.white
                                .withValues(alpha: 0.5 + 0.3 * _glowCtrl.value),
                            fontSize: 14)),
                  ]),
                ),
              ] else
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _requestReflection(entry),
                    icon: const Icon(Icons.auto_awesome_rounded,
                        color: _gold, size: 14),
                    label: const Text('Gedanken der KI holen',
                        style: TextStyle(
                            color: _gold,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }

  void _showEntryActions(_JournalEntry entry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161319),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (entry.reflection == null)
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded, color: _gold),
              title: const Text('Gedanken der KI holen',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _requestReflection(entry);
              },
            ),
          ListTile(
            leading: const Icon(Icons.copy_rounded, color: Colors.white70),
            title: const Text('In Zwischenablage',
                style: TextStyle(color: Colors.white)),
            onTap: () {
              Clipboard.setData(ClipboardData(text: entry.text));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Kopiert'),
                backgroundColor: _primary,
              ));
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent),
            title: const Text('Lokal löschen',
                style: TextStyle(color: Colors.redAccent)),
            onTap: () {
              Navigator.pop(ctx);
              _deleteEntry(entry);
            },
          ),
        ]),
      ),
    );
  }

  String _fmt(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 2) return 'jetzt';
      if (diff.inHours < 1) return 'vor ${diff.inMinutes}m';
      if (diff.inHours < 24) return 'vor ${diff.inHours}h';
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}. ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }
}

class _Category {
  final String code;
  final String label;
  final String emoji;
  final Color color;
  const _Category(this.code, this.label, this.emoji, this.color);
}

/// What the entry is good for, a step for today and a fitting tool.
const _closing = {
  'insight': [
    'Du hast etwas verstanden und festgehalten. So geht es nicht verloren.',
    'Such dir eine Kleinigkeit, die du wegen dieser Erkenntnis anders machst.',
  ],
  'dream': [
    'Dein Traum ist jetzt festgehalten. Träume verblassen sonst schnell.',
    'Schau dir die Bilder aus dem Traum in der Traumdeutung genauer an.',
    'Traumdeutung',
  ],
  'meditation': [
    'Du hast deine Stille in Worte gefasst. So merkst du, was dir guttut.',
    'Such dir schon jetzt eine feste Zeit für morgen aus.',
    'Meditation',
  ],
  'question': [
    'Eine gute Frage darf offen bleiben. Aufgeschrieben lässt sie dich leichter los.',
    'Lies die Frage heute Abend noch einmal und schreib den ersten Gedanken dazu auf.',
  ],
  'vision': [
    'Du hast ein Bild von dem, was möglich ist.',
    'Mach heute den kleinsten Schritt in diese Richtung, höchstens zehn Minuten.',
  ],
  'synchro': [
    'Dir ist ein Zufall aufgefallen, der dir etwas bedeutet.',
    'Frag dich, woran du gerade gedacht hast, als es passiert ist.',
  ],
  'gratitude': [
    'Du hast bemerkt, was gut ist. Das tut an grauen Tagen gut.',
    'Sag heute einem Menschen Danke, der damit zu tun hat.',
  ],
};

const List<_Category> _categories = [
  _Category('insight', 'Erkenntnis', '💡', Color(0xFF9E38FF)),
  _Category('dream', 'Traum', '🌙', Color(0xFF9E38FF)),
  _Category('meditation', 'Meditation', '🧘', Color(0xFF9E38FF)),
  _Category('question', 'Frage', '❓', Color(0xFF9E38FF)),
  _Category('vision', 'Vision', '👁️', Color(0xFF9E38FF)),
  _Category('synchro', 'Synchro', '🔮', Color(0xFF9E38FF)),
  _Category('gratitude', 'Dankbarkeit', '🙏', Color(0xFF9E38FF)),
];

class _JournalEntry {
  final String id;
  final String category;
  final int mood; // 1..5
  final String text;
  final String? reflection;
  final bool? reflectionLoading;
  final String createdAt;
  const _JournalEntry({
    required this.id,
    required this.category,
    required this.mood,
    required this.text,
    required this.reflection,
    this.reflectionLoading,
    required this.createdAt,
  });
  _JournalEntry copyWith({String? reflection, bool? reflectionLoading}) =>
      _JournalEntry(
        id: id,
        category: category,
        mood: mood,
        text: text,
        reflection: reflection ?? this.reflection,
        reflectionLoading: reflectionLoading,
        createdAt: createdAt,
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'mood': mood,
        'text': text,
        'reflection': reflection,
        'createdAt': createdAt,
      };
  factory _JournalEntry.fromJson(Map<String, dynamic> j) => _JournalEntry(
        id: j['id'] as String? ?? '${DateTime.now().millisecondsSinceEpoch}',
        category: j['category'] as String? ?? 'insight',
        mood: (j['mood'] as int?) ?? 3,
        text: j['text'] as String? ?? '',
        // Older versions stored this error text as if it were an answer.
        reflection: '${j['reflection']}'.startsWith('Die KI-Antwort ist gerade')
            ? null
            : j['reflection'] as String?,
        createdAt:
            j['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      );
}
