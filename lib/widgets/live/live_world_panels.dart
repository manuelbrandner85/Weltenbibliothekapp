// Panels of the live room that belong to one world, plus the subtitles of
// the talk: fact check (Materie), breathing together (Energie) and the
// subtitle list (all worlds). They are built only when opened.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../screens/materie/claim_check_screen.dart' show ClaimCheckView;
import '../../services/claim_check.dart';
import '../../services/live_room.dart' show liveRoomLabel;
import '../../services/live_stage_service.dart';
import '../../services/live_transcript.dart';
import '../../services/soundscape_service.dart' show kHeilfrequenzen;
import '../../services/world_today.dart' show two;

const _gold = Color(0xFFEBBE3A);

TextStyle _soft([double size = 14]) => TextStyle(
      color: Colors.white.withValues(alpha: 0.78),
      fontSize: size,
      height: 1.4,
    );

// ═══════════════════════════════════════════════════════════════════════════
// FACT CHECK (Materie)
// ═══════════════════════════════════════════════════════════════════════════

/// Type what was just said, see what published fact checks say about it.
/// Short line for the stage: how many published checks contradict,
/// support or leave open the claim, and the first contradicting one.
StageFact? stageFactFrom(ClaimCheck c) {
  if (c.empty) return null;
  final parts = <String>[
    if (c.contra.isNotEmpty)
      '${c.contra.length} ${c.contra.length == 1 ? 'Prüfung widerspricht' : 'Prüfungen widersprechen'}',
    if (c.pro.isNotEmpty)
      '${c.pro.length} ${c.pro.length == 1 ? 'stützt' : 'stützen'} die Aussage',
    if (c.open.isNotEmpty) '${c.open.length} ohne klares Ergebnis',
  ];
  final top = c.contra.isNotEmpty
      ? c.contra.first
      : (c.pro.isNotEmpty ? c.pro.first : c.open.first);
  return StageFact(
    claim: c.claim,
    summary: parts.join(', '),
    publisher: top.publisher,
    verdict: top.verdict,
    url: top.url,
  );
}

class LiveFactPanel extends StatefulWidget {
  const LiveFactPanel({super.key, this.stage});

  /// When given and this phone leads, the result can be shown to everybody.
  final LiveStageService? stage;

  @override
  State<LiveFactPanel> createState() => _LiveFactPanelState();
}

class _LiveFactPanelState extends State<LiveFactPanel> {
  final _claim = TextEditingController();
  String? _asked;
  bool _sharing = false;

  Future<void> _share(String claim) async {
    final stage = widget.stage;
    if (stage == null || _sharing) return;
    setState(() => _sharing = true);
    String msg;
    try {
      final f = stageFactFrom(await checkClaim(claim));
      msg = f == null
          ? 'Dazu gibt es keine veröffentlichten Faktenchecks zum Einblenden.'
          : (stage.showFact(f) ?? 'Für alle eingeblendet.');
    } catch (_) {
      msg = 'Die Faktenchecks ließen sich gerade nicht laden.';
    }
    if (!mounted) return;
    setState(() => _sharing = false);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _claim.dispose();
    super.dispose();
  }

  void _ask() {
    final text = _claim.text.trim();
    if (text.length < 4) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Bitte schreib die Aussage in ein paar Worten.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _asked = text);
  }

  @override
  Widget build(BuildContext context) {
    final asked = _asked;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      children: [
        Text(
          'Schreib eine Aussage aus dem Gespräch. Wir suchen veröffentlichte '
          'Faktenchecks dazu, mit Quelle und Link.',
          style: _soft(),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _claim,
          maxLength: 200,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _ask(),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Aussage'),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              minimumSize: const Size(48, 48),
            ),
            onPressed: _ask,
            icon: const Icon(Icons.fact_check_rounded, size: 18),
            label: const Text('Faktencheck suchen'),
          ),
        ),
        if (asked != null && (widget.stage?.isLeader ?? false))
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size(48, 48),
              ),
              onPressed: _sharing ? null : () => _share(asked),
              icon: const Icon(Icons.campaign, size: 18),
              label: Text(_sharing ? 'Wird geladen …' : 'Allen einblenden'),
            ),
          ),
        if (asked != null) ClaimCheckView(asked, key: ValueKey(asked)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// BREATHING TOGETHER (Energie)
// ═══════════════════════════════════════════════════════════════════════════

/// Seconds of breathing in, holding and breathing out.
const breathIn = 4;
const breathHold = 2;
const breathOut = 6;
const breathCycle = breathIn + breathHold + breathOut;

/// Phase name and how far the circle is open (0..1) at [ms] since 1970.
/// Taken from the clock, so all phones in the room breathe together.
(String, double) breathAt(int ms) {
  final t = (ms % (breathCycle * 1000)) / 1000.0;
  if (t < breathIn) return ('Einatmen', t / breathIn);
  if (t < breathIn + breathHold) return ('Halten', 1.0);
  return ('Ausatmen', 1.0 - (t - breathIn - breathHold) / breathOut);
}

class LiveBreathPanel extends StatefulWidget {
  const LiveBreathPanel({
    super.key,
    required this.world,
    required this.heilOn,
    required this.heilHz,
    required this.onSelectHz,
    required this.onStopHz,
  });

  final String world;
  final bool heilOn;
  final int heilHz;
  final Future<void> Function(int hz) onSelectHz;
  final Future<void> Function() onStopHz;

  @override
  State<LiveBreathPanel> createState() => _LiveBreathPanelState();
}

class _LiveBreathPanelState extends State<LiveBreathPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tick = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      children: [
        Text(
          'Alle im Raum sehen denselben Takt: $breathIn Sekunden ein, '
          '$breathHold halten, $breathOut aus.',
          style: _soft(),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: AnimatedBuilder(
            animation: _tick,
            builder: (context, _) {
              final (phase, open) = breathAt(
                DateTime.now().millisecondsSinceEpoch,
              );
              final size = 70 + 90 * open;
              return Semantics(
                liveRegion: true,
                label: phase,
                excludeSemantics: true,
                child: Center(
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.18),
                      border: Border.all(color: accent, width: 2),
                    ),
                    child: Text(
                      phase,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.heilOn
                    ? 'Heil-Frequenz: ${widget.heilHz} Hz'
                    : 'Heil-Frequenz dazu',
                style: _soft(13).copyWith(color: _gold),
              ),
            ),
            if (widget.heilOn)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: widget.onStopHz,
                child: const Text('Aus'),
              ),
          ],
        ),
        Text(
          'Nur du hörst sie, sie geht nicht ins Gespräch.',
          style: _soft(13),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in kHeilfrequenzen)
              ChoiceChip(
                label: Text(f.label),
                tooltip: f.description,
                selected: widget.heilOn && widget.heilHz == f.hz,
                selectedColor: accent.withValues(alpha: 0.35),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => widget.onSelectHz(f.hz),
              ),
          ],
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SUBTITLES OF THE TALK
// ═══════════════════════════════════════════════════════════════════════════

class LiveTranscriptPanel extends StatelessWidget {
  const LiveTranscriptPanel({
    super.key,
    required this.world,
    required this.transcript,
    required this.localIdentity,
    required this.canLead,
    this.isPrivate = false,
    this.share,
  });

  final String world;
  final LiveTranscript transcript;
  final String? localIdentity;

  /// Leader of the room: may change every line and share them.
  final bool canLead;

  /// Live of a private room: the text stays on this phone.
  final bool isPrivate;

  /// Saves the text; null uses the server.
  final Future<void> Function(String title, String body)? share;

  Future<void> _edit(BuildContext context, TranscriptLine line) async {
    final ctrl = TextEditingController(text: line.text);
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Zeile bearbeiten'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLines: 4,
          minLines: 1,
          maxLength: 500,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (text != null) transcript.edit(line, text);
  }

  Future<void> _share(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final ctrl = TextEditingController(text: liveRoomLabel(world));
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Untertitel teilen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Danach finden alle Mitglieder diese Untertitel in '
              'der Suche. Bitte vorher jede Zeile ansehen und, wenn '
              'nötig, korrigieren oder löschen.',
            ),
            const SizedBox(height: 8),
            TextField(
              controller: ctrl,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Titel'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Teilen'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (title == null) return;
    final clean = title.trim().isEmpty ? liveRoomLabel(world) : title.trim();
    try {
      final send =
          share ?? (t, b) => LiveTranscriptService.instance.share(world, t, b);
      await send(clean, transcript.asText());
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('Geteilt. Die Untertitel sind jetzt in der Suche.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text(
            'Teilen hat nicht geklappt. Bist du angemeldet? '
            'Bitte später noch einmal versuchen.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: transcript,
        builder: (context, _) {
          final lines = transcript.lines;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            children: [
              Text(
                'Die Untertitel entstehen auf den Handys der Sprechenden und '
                'bleiben auf deinem Handy. Eigene Zeilen kannst du '
                'korrigieren.',
                style: _soft(),
              ),
              const SizedBox(height: 8),
              if (canLead)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: lines.isEmpty ? null : () => _share(context),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Untertitel teilen'),
                  ),
                )
              else
                Text(
                    isPrivate
                        ? 'In privaten Räumen werden Untertitel nicht geteilt.'
                        : 'Teilen kann nur, wer den Raum leitet.',
                    style: _soft(13)),
              const SizedBox(height: 8),
              if (lines.isEmpty)
                Text(
                  'Noch keine Untertitel. Schalte sie unter "Mehr" ein, '
                  'dann erscheint hier, was gesagt wird.',
                  style: _soft(),
                ),
              for (final l in lines)
                _TranscriptRow(
                  line: l,
                  canChange: mayChangeLine(l, localIdentity, canLead),
                  onEdit: () => _edit(context, l),
                  onRemove: () => transcript.remove(l),
                ),
            ],
          );
        },
      );
}

class _TranscriptRow extends StatelessWidget {
  const _TranscriptRow({
    required this.line,
    required this.canChange,
    required this.onEdit,
    required this.onRemove,
  });

  final TranscriptLine line;
  final bool canChange;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlainText(
                    '${line.name}, ${two(line.time.hour)}:'
                    '${two(line.time.minute)}',
                    style: _soft(13).copyWith(color: _gold),
                  ),
                  PlainText(
                    line.text,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ],
              ),
            ),
            if (canChange) ...[
              IconButton(
                tooltip: 'Zeile bearbeiten',
                icon: const Icon(
                  Icons.edit_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
                onPressed: onEdit,
              ),
              IconButton(
                tooltip: 'Zeile löschen',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
                onPressed: onRemove,
              ),
            ],
          ],
        ),
      );
}
