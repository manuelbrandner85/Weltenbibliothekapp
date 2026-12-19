// Panels and on-stage banners for the show tools (LiveShowService):
// questions, question of the show, pinned note, quiz and welcome.
import 'package:flutter/material.dart';

import '../../config/wb_design.dart';
import '../../services/live_show_service.dart';
import '../../services/live_tools_service.dart';
import '../wb/wb_role_badge.dart';

void _say(BuildContext context, String? msg) {
  if (msg == null) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
  );
}

const _hint = TextStyle(color: Colors.white54, fontSize: 13, height: 1.35);

InputDecoration _field(String world, String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white60),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: WbDesign.accent(world)),
      ),
    );

// ═══════════════════════════════════════════════════════════════════════════
// QUESTIONS (Fragerunde)
// ═══════════════════════════════════════════════════════════════════════════

class LiveQuestionsPanel extends StatefulWidget {
  const LiveQuestionsPanel(
      {super.key, required this.show, required this.world});

  final LiveShowService show;
  final String world;

  @override
  State<LiveQuestionsPanel> createState() => _LiveQuestionsPanelState();
}

class _LiveQuestionsPanelState extends State<LiveQuestionsPanel> {
  final _ask = TextEditingController();
  final _pin = TextEditingController();
  final _welcome = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pin.text = widget.show.pin ?? '';
    if (widget.show.welcomeCustom) _welcome.text = widget.show.welcomeText;
  }

  @override
  void dispose() {
    _ask.dispose();
    _pin.dispose();
    _welcome.dispose();
    super.dispose();
  }

  void _send() {
    final msg = widget.show.ask(_ask.text);
    if (msg == null) {
      _ask.clear();
      FocusScope.of(context).unfocus();
      _say(context, 'Deine Frage ist in der Fragerunde.');
    } else {
      _say(context, msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    return ListenableBuilder(
      listenable: Listenable.merge([widget.show, LiveToolsService.instance]),
      builder: (context, _) {
        final show = widget.show;
        final lead = show.isLeader;
        final qs = show.questions;
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          children: [
            const Text(
              'Stell deine Frage. Wer das Live leitet, blendet sie für alle '
              'groß ein und beantwortet sie.',
              style: _hint,
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _ask,
                  maxLength: maxQuestionText,
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _field(widget.world, 'Deine Frage …')
                      .copyWith(counterText: ''),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Frage senden',
                style: IconButton.styleFrom(
                    backgroundColor: accent, minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _send,
              ),
            ]),
            if (show.shownQuestion != null) ...[
              const SizedBox(height: 14),
              _ShownCard(show: show, accent: accent),
            ],
            const SizedBox(height: 16),
            Text(
              qs.isEmpty
                  ? 'Noch keine Fragen.'
                  : '${qs.length} ${qs.length == 1 ? 'Frage' : 'Fragen'}',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            for (final q in qs)
              _QuestionRow(
                q: q,
                accent: accent,
                own: q.byIdentity == show.localIdentity,
                lead: lead,
                shown: show.shownKey == q.key,
                onShow: () => show.showQuestion(q),
                onRemove: () => show.removeQuestion(q),
              ),
            if (lead) ...[
              const SizedBox(height: 20),
              const Divider(color: Colors.white12),
              const SizedBox(height: 8),
              const Text('Angepinnter Hinweis',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              const Text(
                  'Steht oben im Live, bis du ihn löschst, zum Beispiel das '
                  'Thema der Sendung oder ein Link-Hinweis.',
                  style: _hint),
              const SizedBox(height: 8),
              TextField(
                controller: _pin,
                maxLength: maxPinText,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration:
                    _field(widget.world, 'Hinweis …').copyWith(counterText: ''),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  icon: const Icon(Icons.push_pin_rounded, size: 18),
                  label: const Text('Anpinnen'),
                  onPressed: () {
                    show.setPin(_pin.text);
                    _say(context, 'Hinweis ist angepinnt.');
                  },
                ),
                if (show.pin != null)
                  OutlinedButton(
                    onPressed: () {
                      _pin.clear();
                      show.setPin('');
                    },
                    child: const Text('Lösen'),
                  ),
              ]),
              const SizedBox(height: 20),
              const Text('Begrüßung für Neue',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                  'Leer lassen für den Standard: „${defaultWelcome(widget.world)}“',
                  style: _hint),
              const SizedBox(height: 8),
              TextField(
                controller: _welcome,
                maxLength: maxWelcomeText,
                minLines: 1,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: _field(widget.world, 'Eigene Begrüßung …')
                    .copyWith(counterText: ''),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  onPressed: () {
                    show.setWelcome(_welcome.text);
                    _say(context, 'Neue bekommen jetzt diese Begrüßung.');
                  },
                  child: const Text('Begrüßung speichern'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ShownCard extends StatelessWidget {
  const _ShownCard({required this.show, required this.accent});
  final LiveShowService show;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        Icon(Icons.visibility_rounded, color: accent, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text('Eingeblendet: ${show.shownQuestion}',
              style: const TextStyle(color: Colors.white, fontSize: 14)),
        ),
        if (show.isLeader)
          TextButton(
              onPressed: show.clearShown, child: const Text('Ausblenden')),
      ]),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.q,
    required this.accent,
    required this.own,
    required this.lead,
    required this.shown,
    required this.onShow,
    required this.onRemove,
  });

  final LiveQuestion q;
  final Color accent;
  final bool own;
  final bool lead;
  final bool shown;
  final VoidCallback onShow;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: shown ? 0.1 : 0.05),
        borderRadius: BorderRadius.circular(12),
        border: shown ? Border.all(color: accent) : null,
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q.text,
                  style: const TextStyle(color: Colors.white, fontSize: 15)),
              const SizedBox(height: 4),
              Row(children: [
                Flexible(
                  child: Text(own ? 'Deine Frage' : q.byName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                ),
                if (!own)
                  WbUserRoleBadge(
                    identity: q.byIdentity,
                    padding: const EdgeInsets.only(left: 6),
                  ),
              ]),
            ],
          ),
        ),
        if (lead)
          IconButton(
            tooltip: 'Für alle einblenden',
            icon: Icon(Icons.visibility_rounded, color: accent),
            onPressed: onShow,
          ),
        if (own || lead)
          IconButton(
            tooltip: own ? 'Frage zurückziehen' : 'Erledigt',
            icon: Icon(own ? Icons.delete_outline_rounded : Icons.check_rounded,
                color: Colors.white54),
            onPressed: onRemove,
          ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// QUIZ
// ═══════════════════════════════════════════════════════════════════════════

class LiveQuizPanel extends StatefulWidget {
  const LiveQuizPanel({super.key, required this.show, required this.world});

  final LiveShowService show;
  final String world;

  @override
  State<LiveQuizPanel> createState() => _LiveQuizPanelState();
}

class _LiveQuizPanelState extends State<LiveQuizPanel> {
  final _q = TextEditingController();
  final _opts = List.generate(4, (_) => TextEditingController());
  int _correct = 0;
  int _seconds = 30;

  @override
  void dispose() {
    _q.dispose();
    for (final c in _opts) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    return ListenableBuilder(
      listenable: Listenable.merge([widget.show, LiveToolsService.instance]),
      builder: (context, _) {
        final show = widget.show;
        final quiz = show.quiz;
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          children: [
            if (quiz != null)
              LiveQuizCard(show: show, accent: accent)
            else
              Text(
                show.isLeader
                    ? 'Stell eine Quizfrage. Alle haben die gewählte Zeit zum '
                        'Antworten, dann zeigst du die Lösung.'
                    : 'Gerade läuft kein Quiz. Wer das Live leitet, kann eins '
                        'starten.',
                style: _hint,
              ),
            if (show.isLeader && (quiz == null || quiz.revealed)) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _q,
                maxLength: maxQuizQuestion,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: _field(widget.world, 'Quizfrage …')
                    .copyWith(counterText: ''),
              ),
              const SizedBox(height: 4),
              const Text('Antworten (die richtige antippen):', style: _hint),
              const SizedBox(height: 6),
              for (var i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Radio<int>(
                      value: i,
                      groupValue: _correct,
                      activeColor: accent,
                      onChanged: (v) => setState(() => _correct = v ?? 0),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _opts[i],
                        maxLength: maxQuizOption,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: _field(
                                widget.world,
                                i < 2
                                    ? 'Antwort ${i + 1}'
                                    : 'Antwort ${i + 1} (frei)')
                            .copyWith(counterText: ''),
                      ),
                    ),
                  ]),
                ),
              const Text('Zeit zum Antworten:', style: _hint),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final s in quizSeconds)
                  ChoiceChip(
                    label: Text('$s Sekunden'),
                    selected: _seconds == s,
                    selectedColor: accent.withValues(alpha: 0.35),
                    onSelected: (_) => setState(() => _seconds = s),
                  ),
              ]),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    minimumSize: const Size.fromHeight(48)),
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Quiz starten'),
                onPressed: () {
                  // Answers keep their position, so the chosen right one
                  // must point at a filled field.
                  final filled = [
                    for (var i = 0; i < 4; i++)
                      if (_opts[i].text.trim().isNotEmpty) i
                  ];
                  final correct = filled.indexOf(_correct);
                  final msg = correct < 0
                      ? 'Die richtige Antwort ist leer.'
                      : show.startQuiz(
                          _q.text,
                          [for (final i in filled) _opts[i].text],
                          correct,
                          _seconds);
                  if (msg == null) {
                    _q.clear();
                    for (final c in _opts) {
                      c.clear();
                    }
                  }
                  _say(context, msg);
                },
              ),
            ],
            if (show.scores.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Quiz-Punkte in diesem Live',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              for (final e in (show.scores.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                  .take(10))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    Icon(Icons.emoji_events_rounded, color: accent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(
                            e.key == show.localIdentity
                                ? 'Du'
                                : LiveToolsService.instance.nameOf(e.key),
                            style: const TextStyle(color: Colors.white))),
                    Text('${e.value}',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ]),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// The running quiz: answer buttons, countdown, then the result.
class LiveQuizCard extends StatelessWidget {
  const LiveQuizCard({super.key, required this.show, required this.accent});
  final LiveShowService show;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final q = show.quiz!;
    final left = show.secondsLeft();
    final mine = show.myQuizAnswer();
    final counts = q.counts;
    final total = q.answers.length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.emoji_events_rounded, color: accent, size: 20),
            const SizedBox(width: 8),
            const Expanded(
                child: Text('Live-Quiz',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
            Text(
              q.revealed
                  ? 'Lösung'
                  : left > 0
                      ? 'noch $left s'
                      : 'Zeit um',
              style: TextStyle(color: accent, fontWeight: FontWeight.bold),
            ),
          ]),
          const SizedBox(height: 10),
          Text(q.question,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, height: 1.35)),
          const SizedBox(height: 10),
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _QuizOption(
                text: q.options[i],
                accent: accent,
                chosen: mine == i,
                right: q.revealed && q.correct == i,
                wrong: q.revealed && mine == i && q.correct != i,
                share: (q.revealed && total > 0) ? counts[i] / total : null,
                onTap: (!q.revealed && left > 0 && mine == null)
                    ? () => show.answerQuiz(i)
                    : null,
              ),
            ),
          Text(
            q.revealed
                ? (mine == null
                    ? '$total haben geantwortet.'
                    : mine == q.correct
                        ? 'Richtig! Ein Punkt für dich.'
                        : 'Leider daneben.')
                : mine != null
                    ? 'Deine Antwort ist da. Warte auf die Lösung.'
                    : '$total haben schon geantwortet.',
            style: _hint,
          ),
          if (show.isLeader) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              if (!q.revealed)
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  onPressed: show.revealQuiz,
                  child: const Text('Lösung zeigen'),
                ),
              OutlinedButton(
                  onPressed: show.clearQuiz, child: const Text('Quiz beenden')),
            ]),
          ],
        ],
      ),
    );
  }
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.text,
    required this.accent,
    required this.chosen,
    required this.right,
    required this.wrong,
    required this.share,
    required this.onTap,
  });

  final String text;
  final Color accent;
  final bool chosen;
  final bool right;
  final bool wrong;
  final double? share;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final border = right
        ? const Color(0xFF4CD08A)
        : wrong
            ? const Color(0xFFE5675F)
            : chosen
                ? accent
                : Colors.white24;
    return Material(
      color: Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: chosen || right ? 2 : 1),
          ),
          child: Row(children: [
            Expanded(
                child: Text(text,
                    style: const TextStyle(color: Colors.white, fontSize: 15))),
            if (share != null)
              Text('${(share! * 100).round()} %',
                  style: const TextStyle(color: Colors.white70)),
            if (right)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.check_circle_rounded,
                    color: Color(0xFF4CD08A), size: 20),
              ),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ON-STAGE BANNERS
// ═══════════════════════════════════════════════════════════════════════════

/// Banners everyone sees above the video: welcome, newcomer, pinned note,
/// question of the show and the running quiz (tap opens the quiz panel).
class LiveShowOverlay extends StatelessWidget {
  const LiveShowOverlay({
    super.key,
    required this.show,
    required this.world,
    required this.onOpenQuiz,
  });

  final LiveShowService show;
  final String world;
  final VoidCallback onOpenQuiz;

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    return ListenableBuilder(
      listenable: show,
      builder: (context, _) {
        final quiz = show.quiz;
        final items = <Widget>[
          if (show.welcomeBanner != null)
            _Banner(
              accent: accent,
              icon: Icons.auto_awesome,
              text: show.welcomeBanner!,
              onClose: show.dismissWelcome,
            ),
          if (show.joinNotice != null)
            _Banner(
                accent: accent,
                icon: Icons.person_add_alt_1_rounded,
                text: show.joinNotice!,
                small: true),
          if (show.pin != null)
            _Banner(
                accent: accent, icon: Icons.push_pin_rounded, text: show.pin!),
          if (show.shownQuestion != null)
            _Banner(
              accent: accent,
              icon: Icons.forum_rounded,
              label: 'Frage der Sendung',
              text: (show.shownBy ?? '').isEmpty
                  ? show.shownQuestion!
                  : '${show.shownQuestion!}  ·  ${show.shownBy}',
              strong: true,
            ),
          if (quiz != null)
            _Banner(
              accent: accent,
              icon: Icons.emoji_events_rounded,
              label: quiz.revealed ? 'Quiz-Lösung' : 'Live-Quiz läuft',
              text: quiz.question,
              onTap: onOpenQuiz,
            ),
        ];
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: items),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.accent,
    required this.icon,
    required this.text,
    this.label,
    this.onTap,
    this.onClose,
    this.small = false,
    this.strong = false,
  });

  final Color accent;
  final IconData icon;
  final String text;
  final String? label;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final bool small;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: 12, vertical: small ? 6 : 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: accent.withValues(alpha: strong ? 0.9 : 0.4),
                    width: strong ? 1.5 : 1),
              ),
              child: Row(children: [
                Icon(icon, color: accent, size: small ? 16 : 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (label != null)
                        Text(label!,
                            style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      Text(text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: small ? 13 : 15,
                              height: 1.3)),
                    ],
                  ),
                ),
                if (onClose != null)
                  IconButton(
                    tooltip: 'Schließen',
                    visualDensity: VisualDensity.standard,
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white60, size: 18),
                    onPressed: onClose,
                  ),
                if (onTap != null)
                  const Icon(Icons.chevron_right, color: Colors.white54),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
