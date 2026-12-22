// 📚 LESSON-SERIES — Generisches Widget für tagesweise Lernpfade
//
// Wird genutzt von Kabbala (22 Pfade), Runen-Orakel (24 Elder-Futhark Tage)
// und I-Ging (64 Hexagramm-Tage). Jeder Eintrag = 1 Tag mit Symbol,
// Bedeutung, Reflexionsfrage. Fortschritt persistiert via SharedPreferences.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import 'energie/gott_wissen_karte.dart';
import 'god_aura_avatar.dart';
import '../services/eigene_worte.dart';
import 'spirit_for_you.dart';
import 'wb/wb_emoji_icon.dart';

class LessonSeriesEntry {
  final String code;
  final String symbol;
  final String title;
  final String subtitle;
  final String meaning;
  final String reflection;

  /// One small thing to do on this day.
  final String? uebung;

  /// Deity of this day, adds its picture and story.
  final String? gott;

  const LessonSeriesEntry({
    required this.code,
    required this.symbol,
    required this.title,
    required this.subtitle,
    required this.meaning,
    required this.reflection,
    this.uebung,
    this.gott,
  });
}

class LessonSeriesScreen extends StatefulWidget {
  final String title;
  final String emoji;
  final Color accent;
  final String storageKey;
  final List<LessonSeriesEntry> entries;
  final String tradition;

  const LessonSeriesScreen({
    super.key,
    required this.title,
    required this.emoji,
    required this.accent,
    required this.storageKey,
    required this.entries,
    required this.tradition,
  });

  @override
  State<LessonSeriesScreen> createState() => _LessonSeriesScreenState();
}

class _LessonSeriesScreenState extends State<LessonSeriesScreen> {
  static const _bg = Color(0xFF080706);
  static const _surface = Color(0xFF100E0C);

  Set<String> _completed = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _completed = (prefs.getStringList(widget.storageKey) ?? const []).toSet();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggle(String code) async {
    setState(() {
      if (_completed.contains(code)) {
        _completed.remove(code);
      } else {
        _completed.add(code);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(widget.storageKey, _completed.toList());
  }

  void _openDetails(LessonSeriesEntry e, int dayIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EntryDetailSheet(
        entry: e,
        answerKey: '${widget.storageKey}_answer_${e.code}',
        dayIndex: dayIndex,
        totalDays: widget.entries.length,
        accent: widget.accent,
        isCompleted: _completed.contains(e.code),
        onToggle: () {
          _toggle(e.code);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.entries.isEmpty
        ? 0.0
        : _completed.length / widget.entries.length;
    return WBScaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: widget.accent.withValues(alpha: 0.9),
        title: Row(
          children: [
            WBEmojiIcon(widget.emoji, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(widget.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 20)),
            ),
          ],
        ),
      ),
      body: _loading
          ? const WBListLoading()
          : Column(
              children: [
                _buildHeader(progress),
                Expanded(child: _buildList()),
              ],
            ),
    );
  }

  Widget _buildHeader(double progress) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        gradient: LinearGradient(
          colors: [widget.accent.withValues(alpha: 0.35), _surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${widget.entries.length}-Tages-Lernreihe',
              style: TextStyle(
                color: widget.accent,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 6),
          Text(
            widget.tradition,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(widget.accent),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_completed.length} / ${widget.entries.length} abgeschlossen',
            style: TextStyle(
                color: widget.accent,
                fontSize: 14,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      itemCount: widget.entries.length,
      itemBuilder: (_, i) {
        final e = widget.entries[i];
        final done = _completed.contains(e.code);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: WBBoxDecoration(
            color: done ? widget.accent.withValues(alpha: 0.18) : _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: done
                  ? widget.accent.withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openDetails(e, i + 1),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: WBCoinDecoration(widget.accent),
                      child: Text('${i + 1}',
                          style: TextStyle(
                            color: WBCoinDecoration.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                    const SizedBox(width: 12),
                    WBEmojiIcon(e.symbol, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              )),
                          if (e.subtitle.isNotEmpty)
                            Text(e.subtitle,
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    fontSize: 14)),
                        ],
                      ),
                    ),
                    Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done
                          ? widget.accent
                          : Colors.white.withValues(alpha: 0.25),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EntryDetailSheet extends StatefulWidget {
  final LessonSeriesEntry entry;

  /// Where the answer to the reflection question is stored.
  final String answerKey;
  final int dayIndex;
  final int totalDays;
  final Color accent;
  final bool isCompleted;
  final VoidCallback onToggle;

  const _EntryDetailSheet({
    required this.entry,
    required this.answerKey,
    required this.dayIndex,
    required this.totalDays,
    required this.accent,
    required this.isCompleted,
    required this.onToggle,
  });

  @override
  State<_EntryDetailSheet> createState() => _EntryDetailSheetState();
}

class _EntryDetailSheetState extends State<_EntryDetailSheet> {
  final _answer = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAnswer();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _loadAnswer() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(widget.answerKey);
    if (mounted && saved != null) setState(() => _answer.text = saved);
  }

  Future<void> _saveAnswer(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(widget.answerKey, text);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final accent = widget.accent;
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, ctrl) => SingleChildScrollView(
        controller: ctrl,
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: entry.gott == null
                  ? WBEmojiIcon(entry.symbol, size: 72)
                  : ClipOval(
                      child: GodPicture(entry.gott!,
                          size: 120,
                          fallback: WBEmojiIcon(entry.symbol, size: 72)),
                    ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: WBBoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Tag ${widget.dayIndex} / ${widget.totalDays}',
                    style: TextStyle(
                      color: accent,
                      fontSize: 14,
                      letterSpacing: 0,
                      fontWeight: FontWeight.bold,
                    )),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(entry.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  )),
            ),
            if (entry.subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Center(
                child: Text(entry.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: accent.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    )),
              ),
            ],
            const SizedBox(height: 22),
            _section('Bedeutung', entry.meaning, accent),
            const SizedBox(height: 16),
            if (entry.gott != null) ...[
              GottWissenKarte(entry.gott!),
              const SizedBox(height: 16),
            ],
            if (entry.uebung != null) ...[
              _section('Übung für heute', entry.uebung!, accent),
              const SizedBox(height: 16),
            ],
            _section('Frage an dich', entry.reflection, accent),
            const SizedBox(height: 10),
            TextField(
              controller: _answer,
              onChanged: _saveAnswer,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, height: 1.5),
              decoration: InputDecoration(
                hintText: 'Deine Antwort',
                hintStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                helperText: 'Wird von selbst auf diesem Gerät gespeichert.',
                helperMaxLines: 3,
                helperStyle:
                    const TextStyle(color: Colors.white60, fontSize: 14),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.06),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Follows the own answer while it is typed.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _answer,
              builder: (context, value, _) {
                final zitat = eigenesZitat([value.text], max: 140);
                return SpiritForYou(
                  meaning: zitat == null
                      ? 'Heute geht es um „${entry.title}“. Nimm dir davon '
                          'nur einen Gedanken mit, das reicht.'
                      : 'Heute geht es um „${entry.title}“. Du hast dazu '
                          'geschrieben: „$zitat“ Das ist dein Gedanke für '
                          'heute.',
                  today: entry.uebung != null
                      ? 'Mach die Übung oben einmal, auch nur kurz. Schreib '
                          'danach einen Satz dazu, wie es war.'
                      : zitat == null
                          ? 'Achte im Alltag auf einen Moment, der dazu '
                              'passt, und schreib ihn heute Abend zu deiner '
                              'Antwort.'
                          : 'Achte heute auf einen Moment, in dem dein Satz '
                              'stimmt, und einen, in dem er nicht stimmt. '
                              'Schreib beides abends dazu.',
                );
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onToggle,
                icon: Icon(widget.isCompleted ? Icons.refresh : Icons.check),
                label: Text(widget.isCompleted
                    ? 'Wieder als offen markieren'
                    : 'Als abgeschlossen markieren'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _section(String label, String body, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                color: accent,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                height: 1.6,
              )),
        ],
      ),
    );
  }
}
