// Panels of the shared live tools: people and hands, connection notice,
// research board with votes (Materie), checking a text together (Vorhang)
// and reading together (Ursprung). All texts from others are shown as plain
// text; links open only after the person taps them, in the browser.
library;

import 'dart:ui';

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../data/buecher/buch_katalog.dart';
import '../../data/lehre/lehre_katalog.dart';
import '../../services/buecher_service.dart';
import '../../services/live_tools.dart';
import '../../services/live_tools_service.dart';
import '../../services/manipulation_ai_service.dart';
import '../../services/manipulation_detector.dart';
import '../wb/wb_role_badge.dart';
import '../../screens/shared/lehre_screens.dart' show ladeVolltext;

const _gold = Color(0xFFEBBE3A);

TextStyle _soft([double size = 14]) => TextStyle(
      color: Colors.white.withValues(alpha: 0.72),
      fontSize: size,
      height: 1.4,
    );

const _strong = TextStyle(
  color: Colors.white,
  fontSize: 15,
  fontWeight: FontWeight.w600,
);

/// Frame of a floating panel, same look as the call chat.
class LivePanelFrame extends StatelessWidget {
  const LivePanelFrame({
    super.key,
    required this.world,
    required this.icon,
    required this.title,
    required this.child,
    this.onClose,
  });

  final String world;
  final IconData icon;
  final String title;
  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: WBBoxDecoration(
            color: WbDesign.surface(world).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.28)),
          ),
          child: Column(
            children: [
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                color: WbDesign.surfaceAlt(world).withValues(alpha: 0.8),
                child: Row(
                  children: [
                    Icon(icon, color: accent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (onClose != null)
                      IconButton(
                        tooltip: 'Schließen',
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: Colors.white70,
                        ),
                        onPressed: onClose,
                      ),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openLink(BuildContext context, String url) async {
  final link = safeLink(url);
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (link == null) return;
  final ok = await launchUrl(
    Uri.parse(link),
    mode: LaunchMode.externalApplication,
  ).catchError((Object _) => false);
  if (!ok) {
    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Der Link ließ sich nicht öffnen.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

void _say(BuildContext context, String? msg) {
  if (msg == null) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// CONNECTION NOTICE
// ═══════════════════════════════════════════════════════════════════════════

/// Weak connection and the automatic switch to sound only.
class LiveNetNotice extends StatelessWidget {
  const LiveNetNotice({
    super.key,
    required this.weak,
    required this.autoAudioOnly,
    required this.recovered,
    required this.onPictureBack,
    required this.onKeep,
  });

  final bool weak;
  final bool autoAudioOnly;
  final bool recovered;
  final VoidCallback onPictureBack;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    if (!weak && !autoAudioOnly) return const SizedBox.shrink();
    final title = autoAudioOnly
        ? (recovered
            ? 'Deine Verbindung ist wieder gut.'
            : 'Schwache Verbindung: nur Ton, damit du gut hörbar bleibst.')
        : 'Schwache Verbindung. Ton und Bild können stocken.';
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: WBBoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _gold.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            Icon(
              weak ? Icons.wifi_off_rounded : Icons.headset_rounded,
              color: _gold,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
            if (autoAudioOnly) ...[
              TextButton(
                onPressed: onPictureBack,
                child: const Text(
                  'Bild wieder an',
                  style: TextStyle(color: _gold),
                ),
              ),
              if (!recovered)
                TextButton(
                  onPressed: onKeep,
                  child: const Text(
                    'Ok',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// HANDS AND PEOPLE
// ═══════════════════════════════════════════════════════════════════════════

/// Small line under the top bar: who has the word, how many hands are up.
class LiveHandStrip extends StatelessWidget {
  const LiveHandStrip({super.key, required this.tools, required this.onOpen});

  final LiveToolsService tools;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tools,
      builder: (context, _) {
        final hands = tools.hands;
        final turn = tools.turn;
        if (hands.isEmpty && turn == null) return const SizedBox.shrink();
        final mine = turn != null && turn == tools.localIdentity;
        final parts = <String>[
          if (mine) 'Du bist dran',
          if (turn != null && !mine) '${tools.nameOf(turn)} ist dran',
          if (hands.isNotEmpty)
            hands.length == 1 ? '1 Handzeichen' : '${hands.length} Handzeichen',
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Material(
            color: mine
                ? _gold.withValues(alpha: 0.22)
                : Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Icon(
                      mine
                          ? Icons.record_voice_over_rounded
                          : Icons.front_hand_rounded,
                      color: _gold,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        parts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: mine ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      'Reihenfolge',
                      style: _soft(13).copyWith(color: _gold),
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

/// List of everybody: leader, raised hands in order, volume per person and,
/// for the leader, the leading actions.
class LivePeopleList extends StatelessWidget {
  const LivePeopleList({
    super.key,
    required this.tools,
    required this.world,
    required this.volumeOf,
    required this.onVolume,
    this.qualityWeak,
  });

  final LiveToolsService tools;
  final String world;
  final double Function(String identity) volumeOf;
  final void Function(String identity, double volume) onVolume;
  final bool Function(String identity)? qualityWeak;

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    return AnimatedBuilder(
      animation: tools,
      builder: (context, _) {
        final me = tools.localIdentity;
        final leader = tools.leader;
        final hands = tools.hands;
        final people = tools.people;
        final turn = tools.turn;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            Text('Handzeichen', style: _soft(13).copyWith(color: _gold)),
            const SizedBox(height: 6),
            if (hands.isEmpty)
              Text('Gerade hat niemand die Hand gehoben.', style: _soft())
            else
              for (var i = 0; i < hands.length; i++)
                _HandRow(
                  place: i + 1,
                  person: hands[i],
                  isMe: hands[i].identity == me,
                  hasTurn: hands[i].identity == turn,
                  canGive: tools.canLead,
                  onGive: () async {
                    final msg = await tools.lead(
                      LeadAction.turn,
                      hands[i].identity,
                    );
                    if (!context.mounted) return;
                    _say(context, msg ?? '${hands[i].name} ist jetzt dran.');
                  },
                ),
            if (turn != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.record_voice_over_rounded,
                    color: _gold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      turn == me
                          ? 'Du bist dran.'
                          : '${tools.nameOf(turn)} ist dran.',
                      style: _strong,
                    ),
                  ),
                  if (tools.canLead)
                    TextButton(
                      onPressed: () async {
                        final msg = await tools.lead(LeadAction.turn, '');
                        if (context.mounted) _say(context, msg);
                      },
                      child: const Text(
                        'Fertig',
                        style: TextStyle(color: _gold),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text('Im Live', style: _soft(13).copyWith(color: _gold)),
            for (final p in people)
              _PersonRow(
                person: p,
                isMe: p.identity == me,
                isLeader: p.identity == leader,
                accent: accent,
                weak: qualityWeak?.call(p.identity) ?? false,
                volume: volumeOf(p.identity),
                onVolume: (v) => onVolume(p.identity, v),
                tools: tools,
              ),
            const SizedBox(height: 10),
            Text(
              tools.isPrivate
                  ? 'Leiten dürfen der Ersteller des Raums, seine Moderatoren '
                      'und der Haupt-Admin. Lautstärke gilt nur auf deinem '
                      'Handy.'
                  : 'Geleitet wird das Live von der angemeldeten Person, die '
                      'am längsten da ist. Lautstärke gilt nur auf deinem '
                      'Handy.',
              style: _soft(13),
            ),
          ],
        );
      },
    );
  }
}

class _HandRow extends StatelessWidget {
  const _HandRow({
    required this.place,
    required this.person,
    required this.isMe,
    required this.hasTurn,
    required this.canGive,
    required this.onGive,
  });

  final int place;
  final LivePerson person;
  final bool isMe;
  final bool hasTurn;
  final bool canGive;
  final VoidCallback onGive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$place.',
              style: const TextStyle(
                color: _gold,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isMe ? '${person.name} (du)' : person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _strong,
                  ),
                ),
                WbUserRoleBadge(
                  identity: person.identity,
                  padding: const EdgeInsets.only(left: 6),
                ),
              ],
            ),
          ),
          if (canGive && !hasTurn)
            OutlinedButton(
              onPressed: onGive,
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: BorderSide(color: _gold.withValues(alpha: 0.6)),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Du bist dran'),
            ),
          if (hasTurn) Text('ist dran', style: _soft().copyWith(color: _gold)),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.isMe,
    required this.isLeader,
    required this.accent,
    required this.weak,
    required this.volume,
    required this.onVolume,
    required this.tools,
  });

  final LivePerson person;
  final bool isMe;
  final bool isLeader;
  final Color accent;
  final bool weak;
  final double volume;
  final ValueChanged<double> onVolume;
  final LiveToolsService tools;

  @override
  Widget build(BuildContext context) {
    final tags = [
      if (tools.isPrivate)
        privateLevelName(person.level)
      else if (isLeader)
        'leitet',
      if (person.handUp) 'Hand oben',
      if (weak) 'schwache Verbindung',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            isMe ? '${person.name} (du)' : person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _strong,
                          ),
                        ),
                        WbUserRoleBadge(
                          identity: person.identity,
                          padding: const EdgeInsets.only(left: 6),
                        ),
                      ],
                    ),
                    if (tags.any((t) => t.isNotEmpty))
                      Text(
                        tags.where((t) => t.isNotEmpty).join(' · '),
                        style: _soft(
                          13,
                        ).copyWith(color: isLeader ? _gold : null),
                      ),
                  ],
                ),
              ),
              if (!isMe && tools.canLead)
                PopupMenuButton<LeadAction>(
                  tooltip: 'Leitung',
                  icon: const Icon(Icons.shield_outlined, color: _gold),
                  color: const Color(0xFF15131C),
                  onSelected: (a) => _runLead(context, a),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: LeadAction.turn,
                      child: Text('Du bist dran'),
                    ),
                    PopupMenuItem(
                      value: LeadAction.mute,
                      child: Text('Stummschalten'),
                    ),
                    PopupMenuItem(
                      value: LeadAction.unmute,
                      child: Text('Stummschaltung aufheben'),
                    ),
                    PopupMenuItem(
                      value: LeadAction.kick,
                      child: Text('Aus dem Live entfernen'),
                    ),
                    PopupMenuItem(
                      value: LeadAction.report,
                      child: Text('Melden'),
                    ),
                  ],
                ),
            ],
          ),
          if (!isMe)
            Row(
              children: [
                Icon(
                  volume <= 0
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  color: Colors.white60,
                  size: 18,
                ),
                Expanded(
                  child: Slider(
                    value: volume.clamp(0.0, 2.0).toDouble(),
                    max: 2,
                    divisions: 8,
                    activeColor: accent,
                    label: '${(volume * 100).round()} %',
                    semanticFormatterCallback: (v) =>
                        'Lautstärke ${(v * 100).round()} Prozent',
                    onChanged: onVolume,
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${(volume * 100).round()} %',
                    textAlign: TextAlign.right,
                    style: _soft(13),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _runLead(BuildContext context, LeadAction a) async {
    var reason = '';
    if (a == LeadAction.kick || a == LeadAction.report) {
      final answer = await showLeadConfirm(context, person.name, a);
      if (answer == null) return;
      reason = answer;
    }
    final err = await tools.lead(a, person.identity, reason: reason);
    if (!context.mounted) return;
    _say(
      context,
      err ??
          switch (a) {
            LeadAction.turn => '${person.name} ist jetzt dran.',
            LeadAction.mute => '${person.name} ist stummgeschaltet.',
            LeadAction.unmute => '${person.name} darf wieder sprechen.',
            LeadAction.kick => '${person.name} wurde entfernt.',
            LeadAction.report => 'Danke, die Meldung ist angekommen.',
            LeadAction.pictureSmall => 'Das Bild ist klein.',
            LeadAction.pictureBig => 'Das Bild ist wieder groß.',
          },
    );
  }
}

/// Asks before removing or reporting. Returns the reason, null = cancelled.
Future<String?> showLeadConfirm(
  BuildContext context,
  String name,
  LeadAction a,
) {
  final ctrl = TextEditingController();
  final kick = a == LeadAction.kick;
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF15131C),
      title: Text(
        kick ? '$name entfernen?' : '$name melden?',
        style: const TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kick
                ? 'Die Person verlässt das Live und kann '
                    '30 Minuten lang nicht zurück.'
                : 'Das Team der Weltenbibliothek sieht sich die Meldung an.',
            style: _soft(),
          ),
          if (!kick) ...[
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              maxLength: maxReason,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Was ist passiert? (freiwillig)',
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
          child: Text(kick ? 'Entfernen' : 'Melden'),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// MATERIE: RESEARCH BOARD AND VOTES
// ═══════════════════════════════════════════════════════════════════════════

class LiveBoardPanel extends StatefulWidget {
  const LiveBoardPanel({
    super.key,
    required this.tools,
    required this.world,
    this.sources = true,
  });

  final LiveToolsService tools;
  final String world;

  /// False shows only the votes, for the "Umfrage" button of every world.
  final bool sources;

  @override
  State<LiveBoardPanel> createState() => _LiveBoardPanelState();
}

class _LiveBoardPanelState extends State<LiveBoardPanel> {
  final _title = TextEditingController();
  final _url = TextEditingController();
  bool _addingSource = false;
  bool _addingPoll = false;
  final _question = TextEditingController();
  final _options = List.generate(4, (_) => TextEditingController());

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _addSource() {
    final err = widget.tools.addSource(_title.text, _url.text);
    if (err != null) {
      _say(context, err);
      return;
    }
    _title.clear();
    _url.clear();
    setState(() => _addingSource = false);
  }

  void _addPoll() {
    final err = widget.tools.startPoll(_question.text, [
      for (final c in _options) c.text,
    ]);
    if (err != null) {
      _say(context, err);
      return;
    }
    _question.clear();
    for (final c in _options) {
      c.clear();
    }
    setState(() => _addingPoll = false);
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    final t = widget.tools;
    return AnimatedBuilder(
      animation: t,
      builder: (context, _) {
        final sources = t.sources;
        final polls = t.polls;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          children: [
            if (widget.sources) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Quellen',
                      style: _soft(13).copyWith(color: _gold),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _addingSource = !_addingSource),
                    icon: Icon(
                      _addingSource ? Icons.close_rounded : Icons.add_rounded,
                      size: 18,
                      color: _gold,
                    ),
                    label: Text(
                      _addingSource ? 'Abbrechen' : 'Quelle teilen',
                      style: const TextStyle(color: _gold),
                    ),
                  ),
                ],
              ),
              if (_addingSource) _sourceForm(accent),
              if (sources.isEmpty && !_addingSource)
                Text(
                  'Noch keine Quelle. Teile einen Link, alle sehen ihn sofort.',
                  style: _soft(),
                ),
              for (final s in sources)
                _SourceRow(
                  source: s,
                  canRemove: s.byIdentity == t.localIdentity || t.isLeader,
                  onRemove: () => t.removeSource(s),
                ),
            ],
            if (widget.sources) const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Abstimmungen',
                    style: _soft(13).copyWith(color: _gold),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _addingPoll = !_addingPoll),
                  icon: Icon(
                    _addingPoll ? Icons.close_rounded : Icons.add_rounded,
                    size: 18,
                    color: _gold,
                  ),
                  label: Text(
                    _addingPoll ? 'Abbrechen' : 'Frage stellen',
                    style: const TextStyle(color: _gold),
                  ),
                ),
              ],
            ),
            if (_addingPoll) _pollForm(),
            if (polls.isEmpty && !_addingPoll)
              Text('Noch keine Abstimmung.', style: _soft()),
            for (final p in polls) _PollCard(poll: p, tools: t, accent: accent),
          ],
        );
      },
    );
  }

  Widget _sourceForm(Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              maxLength: maxSourceTitle,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Titel'),
            ),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              style: const TextStyle(color: Colors.white),
              decoration:
                  const InputDecoration(labelText: 'Link (https://...)'),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _addSource,
              child: const Text('Mit allen teilen'),
            ),
          ],
        ),
      );

  Widget _pollForm() => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _question,
              maxLength: maxPollQuestion,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Frage'),
            ),
            for (var i = 0; i < 4; i++)
              TextField(
                controller: _options[i],
                maxLength: maxPollOption,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: i < 2
                      ? 'Antwort ${i + 1}'
                      : 'Antwort ${i + 1} (freiwillig)',
                  counterText: '',
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _addPoll,
              child: const Text('Abstimmung starten'),
            ),
          ],
        ),
      );
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.source,
    required this.canRemove,
    required this.onRemove,
  });

  final LiveSource source;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final host = Uri.tryParse(source.url)?.host ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _openLink(context, source.url),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(source.title, style: _strong),
                  Text(
                    '$host · geteilt von ${source.byName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _soft(13),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Link öffnen',
            icon: const Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: Colors.white70,
            ),
            onPressed: () => _openLink(context, source.url),
          ),
          if (canRemove)
            IconButton(
              tooltip: 'Von der Tafel nehmen',
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: Colors.white54,
              ),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _PollCard extends StatelessWidget {
  const _PollCard({
    required this.poll,
    required this.tools,
    required this.accent,
  });

  final LivePoll poll;
  final LiveToolsService tools;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final counts = poll.counts;
    final total = poll.total;
    final mine = tools.myVote(poll);
    final own = poll.byIdentity == tools.localIdentity;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(poll.question, style: _strong),
          Text(
            '${poll.closed ? 'Beendet' : 'Läuft'} · gefragt von ${poll.byName} · '
            '${total == 1 ? '1 Stimme' : '$total Stimmen'}',
            style: _soft(13),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < poll.options.length; i++)
            InkWell(
              onTap: poll.closed ? null : () => tools.vote(poll, i),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          mine == i
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: mine == i ? _gold : Colors.white54,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            poll.options[i],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          total == 0
                              ? '0 %'
                              : '${(counts[i] * 100 / total).round()} %',
                          style: _soft(13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : counts[i] / total,
                        minHeight: 5,
                        color: accent,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (own)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!poll.closed)
                  TextButton(
                    onPressed: () => tools.closePoll(poll),
                    child: const Text(
                      'Beenden',
                      style: TextStyle(color: _gold),
                    ),
                  ),
                TextButton(
                  onPressed: () => tools.removePoll(poll),
                  child: const Text(
                    'Entfernen',
                    style: TextStyle(color: Colors.white60),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// VORHANG: CHECK A TEXT TOGETHER
// ═══════════════════════════════════════════════════════════════════════════

class LiveCheckPanel extends StatefulWidget {
  const LiveCheckPanel({
    super.key,
    required this.tools,
    required this.world,
    this.ai,
  });

  final LiveToolsService tools;
  final String world;
  final ManipulationAiService? ai;

  @override
  State<LiveCheckPanel> createState() => _LiveCheckPanelState();
}

class _LiveCheckPanelState extends State<LiveCheckPanel> {
  final _text = TextEditingController();
  bool _withAi = true;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final text = clipText(_text.text, maxCheckText);
    if (text.length < 10) {
      _say(context, 'Der Text ist zu kurz.');
      return;
    }
    setState(() => _busy = true);
    var ai = const <dynamic>[];
    String? note;
    if (_withAi) {
      try {
        ai = await (widget.ai ?? ManipulationAiService()).secondLook(text);
      } on DetectorNetError catch (e) {
        note = '${e.message} Geteilt wird das Ergebnis der Wortprüfung.';
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final err = widget.tools.shareCheck(text, ai: ai);
    if (err == null) _text.clear();
    _say(context, err ?? note);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tools;
    return AnimatedBuilder(
      animation: t,
      builder: (context, _) {
        final c = t.check;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          children: [
            if (c != null) ...[
              _CheckResult(check: c),
              if (c.byIdentity == t.localIdentity || t.isLeader)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: t.clearCheck,
                    child: const Text(
                      'Ergebnis schließen',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                ),
              const Divider(color: Colors.white12, height: 24),
            ],
            Text('Text zum Prüfen', style: _soft(13).copyWith(color: _gold)),
            const SizedBox(height: 6),
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 6,
              maxLength: maxCheckText,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Werbung, Rede oder Nachricht hier einfügen',
              ),
            ),
            Row(
              children: [
                Switch(
                  value: _withAi,
                  onChanged: _busy ? null : (v) => setState(() => _withAi = v),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('KI schaut zusätzlich drauf', style: _soft()),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FilledButton(
              onPressed: _busy ? null : _share,
              child: Text(_busy ? 'Wird geprüft …' : 'Gemeinsam prüfen'),
            ),
            const SizedBox(height: 8),
            Text(
              'Jedes Handy prüft den Text selbst. Das Ergebnis ist ein '
              'Hinweis, kein Beweis.',
              style: _soft(13),
            ),
          ],
        );
      },
    );
  }
}

class _CheckResult extends StatelessWidget {
  const _CheckResult({required this.check});

  final LiveCheck check;

  @override
  Widget build(BuildContext context) {
    final r = check.result;
    final level = switch (r.level) {
      PressureLevel.none => 'Kein Druckmittel gefunden.',
      PressureLevel.some => 'Einige Druckmittel gefunden.',
      PressureLevel.much => 'Viele Druckmittel gefunden.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Geteilt von ${check.byName}', style: _soft(13)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: WBBoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text.rich(
            _marked(r),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(level, style: _strong),
        for (final f in r.findings)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${f.technique.name}${f.fromAi ? ' (KI)' : ''}'
                  ' · ${f.hits.length == 1 ? '1 Stelle' : '${f.hits.length} Stellen'}',
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(f.reason ?? f.technique.explain, style: _soft()),
                Text('Schutz: ${f.technique.protect}', style: _soft(13)),
              ],
            ),
          ),
      ],
    );
  }

  TextSpan _marked(DetectorResult r) {
    final text = r.text;
    final spans = <TextSpan>[];
    var at = 0;
    for (final m in r.marks) {
      if (m.hit.start < at || m.hit.end > text.length) continue;
      if (m.hit.start > at) {
        spans.add(TextSpan(text: text.substring(at, m.hit.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(m.hit.start, m.hit.end),
          style: TextStyle(
            backgroundColor: _gold.withValues(alpha: 0.28),
            color: Colors.white,
          ),
        ),
      );
      at = m.hit.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return TextSpan(children: spans);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// URSPRUNG: READ TOGETHER
// ═══════════════════════════════════════════════════════════════════════════

/// A text to read together: the original of a teaching or a whole book.
class LiveWork {
  const LiveWork(
    this.id,
    this.title,
    this.author,
    this.world,
    this.asset, {
    this.source,
    this.book = false,
  });

  final String id;
  final String title;
  final String author;
  final String world;

  /// Asset of a teaching, `buch:<id>` for a book of the shelf.
  final String asset;
  final String? source;
  final bool book;
}

final List<LiveWork> _works = [
  for (final l in alleLehren)
    if (l.textAsset case final asset? when asset.startsWith('assets/'))
      LiveWork(l.id, l.title, l.author, l.world, asset, source: l.source),
  for (final b in buchKatalog)
    if (!alleLehren.any((l) => l.id == b.id))
      LiveWork(
        b.id,
        b.titel,
        b.autor,
        b.welt,
        'buch:${b.id}',
        source: b.quelle,
        book: true,
      ),
];

/// Works offered in the room of one world.
List<LiveWork> liveReadingWorks(String world) =>
    _works.where((w) => w.world == world).toList();

LiveWork? _work(String id) {
  for (final w in _works) {
    if (w.id == id) return w;
  }
  return null;
}

/// Loads `{"chapters":[{"title":..,"text":..}]}` of a work.
typedef LiveTextLoader = Future<List<(String, String)>?> Function(String asset);

Future<List<(String, String)>?> _loadText(String asset) async {
  if (asset.startsWith('buch:')) {
    try {
      final b = await BuecherService.instance.laden(asset.substring(5));
      return [
        for (final k in b.kapitel)
          (k.titel, [for (final x in k.bloecke) x.text].join('\n\n')),
      ];
    } catch (e) {
      debugPrint('live reading: $e');
      return null;
    }
  }
  final ch = await ladeVolltext(asset);
  return ch == null ? null : [for (final c in ch) (c.title, c.text)];
}

class LiveReadingPanel extends StatefulWidget {
  const LiveReadingPanel({
    super.key,
    required this.tools,
    required this.world,
    this.loader = _loadText,
  });

  final LiveToolsService tools;
  final String world;
  final LiveTextLoader loader;

  @override
  State<LiveReadingPanel> createState() => _LiveReadingPanelState();
}

class _LiveReadingPanelState extends State<LiveReadingPanel> {
  final Map<String, Future<List<(String, String)>?>> _texts = {};
  String? _pickWork;

  Future<List<(String, String)>?> _text(LiveWork w) =>
      _texts.putIfAbsent(w.id, () => widget.loader(w.asset));

  @override
  Widget build(BuildContext context) {
    final t = widget.tools;
    return AnimatedBuilder(
      animation: t,
      builder: (context, _) {
        final r = t.reading;
        final work = r == null ? null : _work(r.lehreId);
        if (r != null && work != null) return _reader(t, r, work);
        return _picker(t, r != null);
      },
    );
  }

  Widget _picker(LiveToolsService t, bool unknownWork) {
    final pick = _pickWork == null ? null : _work(_pickWork!);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      children: [
        if (unknownWork)
          Text(
            'Diese App kennt den Text noch nicht. Bitte aktualisieren.',
            style: _soft(),
          ),
        if (pick == null) ...[
          Text(
            'Wähle einen Text. Alle sehen dieselbe Stelle und blättern '
            'mit, wenn du weiterliest.',
            style: _soft(),
          ),
          const SizedBox(height: 8),
          for (final l in liveReadingWorks(widget.world))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.menu_book_rounded, color: _gold),
              title: Text(l.title, style: _strong),
              subtitle: Text(
                l.book ? 'Ganzes Buch · ${l.author}' : l.author,
                style: _soft(14),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white54,
              ),
              onTap: () => setState(() => _pickWork = l.id),
            ),
        ] else
          FutureBuilder<List<(String, String)>?>(
            future: _text(pick),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final ch = snap.data;
              if (ch == null || ch.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Der Text ließ sich nicht laden. Prüfe die '
                      'Verbindung und versuch es noch einmal.',
                      style: _soft(),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _texts.remove(pick.id);
                      }),
                      child: const Text(
                        'Noch einmal',
                        style: TextStyle(color: _gold),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _pickWork = null),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: _gold,
                    ),
                    label: const Text(
                      'Andere Texte',
                      style: TextStyle(color: _gold),
                    ),
                  ),
                  Text(pick.title, style: _strong),
                  const SizedBox(height: 6),
                  for (var i = 0; i < ch.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        ch[i].$1.isEmpty ? 'Abschnitt ${i + 1}' : ch[i].$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.record_voice_over_rounded,
                        color: _gold,
                        size: 18,
                      ),
                      onTap: () {
                        if (!t.readAt(pick.id, i, 0)) {
                          _say(context, 'Gerade liest jemand anderes vor.');
                        }
                      },
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _reader(LiveToolsService t, LiveReading r, LiveWork work) {
    return FutureBuilder<List<(String, String)>?>(
      future: _text(work),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final ch = snap.data;
        if (ch == null || ch.isEmpty || r.chapter >= ch.length) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Der Text ließ sich nicht laden. Prüfe die Verbindung.',
                style: _soft(),
              ),
            ),
          );
        }
        final chapter = ch[r.chapter];
        final passages = readingPassages(chapter.$2);
        final p = r.paragraph.clamp(
          0,
          passages.isEmpty ? 0 : passages.length - 1,
        );
        final reader = t.isReader;
        final canMove = reader || t.isLeader;
        final lastChapter = r.chapter >= ch.length - 1;
        final atEnd = p >= passages.length - 1;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(work.title, style: _strong),
                        Text(
                          '${chapter.$1.isEmpty ? 'Abschnitt ${r.chapter + 1}' : chapter.$1}'
                          ' · Stelle ${p + 1} von ${passages.length}'
                          ' · ${reader ? 'du liest vor' : 'liest: ${r.byName}'}',
                          style: _soft(13),
                        ),
                      ],
                    ),
                  ),
                  if (canMove)
                    TextButton(
                      onPressed: t.stopReading,
                      child: const Text(
                        'Beenden',
                        style: TextStyle(color: Colors.white60),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Text(
                  passages.isEmpty ? '' : passages[p],
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 18,
                    height: 1.6,
                  ),
                ),
              ),
            ),
            if (work.source != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Quelle: ${work.source}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _soft(12),
                ),
              ),
            if (canMove)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: p == 0 && r.chapter == 0
                          ? null
                          : () {
                              if (p > 0) {
                                t.readAt(work.id, r.chapter, p - 1);
                              } else {
                                final prev = readingPassages(
                                  ch[r.chapter - 1].$2,
                                );
                                t.readAt(
                                  work.id,
                                  r.chapter - 1,
                                  prev.isEmpty ? 0 : prev.length - 1,
                                );
                              }
                            },
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Zurück'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: atEnd && lastChapter
                          ? null
                          : () {
                              if (!atEnd) {
                                t.readAt(work.id, r.chapter, p + 1);
                              } else {
                                t.readAt(work.id, r.chapter + 1, 0);
                              }
                            },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(atEnd ? 'Nächster Abschnitt' : 'Weiter'),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Text(
                  'Du folgst automatisch, wenn weitergelesen wird.',
                  style: _soft(13),
                ),
              ),
          ],
        );
      },
    );
  }
}
