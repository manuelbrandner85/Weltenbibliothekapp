// Panels and on-stage cards of the stage tools (LiveStageService): the
// control room for the leader, the stage strip under the head, cards for a
// fact check, a forward to another world and thank-yous, the guided tours
// and the thank-you sheet. All texts from others are shown as plain text.
library;

import 'dart:math' as math;

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../services/claim_check.dart' show quellenlageZeile;
import '../../services/live_room.dart' show liveRoomLabel, worldNames;
import '../../services/live_stage.dart';
import '../../services/live_stage_service.dart';
import '../../services/live_tools.dart' show LivePerson;
import '../../services/live_tools_service.dart';
import '../wb/wb_remote_picture.dart';
import '../wb/wb_role_badge.dart';
import '../wb/wb_wiki_picture.dart';

const _gold = Color(0xFFEBBE3A);

TextStyle _soft([double size = 14]) => TextStyle(
      color: Colors.white.withValues(alpha: 0.78),
      fontSize: size,
      height: 1.4,
    );

const _head = TextStyle(
  color: Colors.white,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);

void _say(BuildContext context, String? msg) {
  if (msg == null) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
  );
}

String _worldName(String w) => worldNames[w] ?? w;

// ═══════════════════════════════════════════════════════════════════════════
// STAGE STRIP (under the live head)
// ═══════════════════════════════════════════════════════════════════════════

/// Mode, topic and the people on the stage. Hidden in an open round without
/// a topic, so the room looks as before.
class LiveStageStrip extends StatelessWidget {
  const LiveStageStrip({
    super.key,
    required this.stage,
    required this.world,
    this.onOpen,
  });

  final LiveStageService stage;
  final String world;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: stage,
        builder: (context, _) {
          final s = stage.stage;
          if (s.open && s.topic.isEmpty) return const SizedBox.shrink();
          final accent = WbDesign.accent(world);
          final listening = !s.open && !stage.maySpeak;
          return Semantics(
            button: onOpen != null,
            label: '${stageModeLabel(s.mode)}'
                '${s.topic.isEmpty ? '' : ', Thema ${s.topic}'}'
                '${listening ? ', du hörst zu' : ''}',
            child: InkWell(
              onTap: onOpen,
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(
                      s.mode == stageEvent
                          ? Icons.event_rounded
                          : s.mode == stageTalk
                              ? Icons.theater_comedy_rounded
                              : Icons.forum_rounded,
                      size: 18,
                      color: accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PlainText(
                        s.topic.isEmpty
                            ? stageModeLabel(s.mode)
                            : '${stageModeLabel(s.mode)}: ${s.topic}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    if (!s.open)
                      Text(
                        listening
                            ? 'Du hörst zu'
                            : '${s.guests.length}/$maxStageGuests Gäste',
                        style: TextStyle(color: accent, fontSize: 14),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// ON-STAGE CARDS: forward, fact check, thanks, tour
// ═══════════════════════════════════════════════════════════════════════════

class LiveStageCards extends StatelessWidget {
  const LiveStageCards({
    super.key,
    required this.stage,
    required this.world,
    required this.onFollow,
    this.onOpenTour,
  });

  final LiveStageService stage;
  final String world;

  /// Leave this live and open the live of [world].
  final void Function(String world) onFollow;
  final VoidCallback? onOpenTour;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: stage,
        builder: (context, _) {
          final accent = WbDesign.accent(world);
          final cards = <Widget>[];
          final fw = stage.forward;
          if (fw != null) {
            cards.add(_Card(
              accent: WbDesign.accent(fw),
              icon: Icons.travel_explore_rounded,
              title: 'Weiter in die Welt ${_worldName(fw)}',
              body:
                  '${stage.forwardByName.isEmpty ? 'Die Leitung' : stage.forwardByName} '
                  'lädt alle in ${liveRoomLabel(fw)} ein.',
              actions: [
                TextButton(
                  onPressed: stage.dismissForward,
                  child: const Text('Hier bleiben'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: WbDesign.accent(fw),
                    foregroundColor: Colors.black,
                    minimumSize: const Size(48, 44),
                  ),
                  onPressed: () => onFollow(fw),
                  child: const Text('Mitkommen'),
                ),
              ],
            ));
          }
          final f = stage.fact;
          if (f != null) {
            cards.add(_Card(
              accent: _gold,
              icon: Icons.fact_check_rounded,
              title: 'Quellenlage: ${f.claim}',
              body: [
                f.summary,
                if (f.publisher.isNotEmpty)
                  quellenlageZeile(f.publisher, f.verdict, claim: f.claim),
              ].join('\n'),
              actions: [
                if (f.url != null)
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse(f.url!),
                        mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Quelle'),
                  ),
                if (stage.isLeader)
                  TextButton(
                    onPressed: () => _say(context, stage.clearFact()),
                    child: const Text('Ausblenden'),
                  ),
              ],
            ));
          }
          final t = stage.tour;
          if (t != null) {
            final stops = tourStops(t.tour);
            final tour = tourById(t.tour);
            if (tour != null && t.index < stops.length) {
              cards.add(_TourCard(
                tour: tour,
                stop: stops[t.index],
                index: t.index,
                count: stops.length,
                accent: accent,
                onOpen: onOpenTour,
              ));
            }
          }
          for (final th in stage.recentThanks) {
            cards.add(_ThanksLine(thanks: th, accent: accent));
          }
          if (cards.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: Column(mainAxisSize: MainAxisSize.min, children: cards),
          );
        },
      );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.accent,
    required this.icon,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        decoration: BoxDecoration(
          color: const Color(0xE6101014),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.55)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.18),
              blurRadius: 18,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: PlainText(title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _head),
                ),
              ],
            ),
            const SizedBox(height: 4),
            PlainText(body,
                maxLines: 4, overflow: TextOverflow.ellipsis, style: _soft()),
            if (actions.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(spacing: 4, children: actions),
              ),
          ],
        ),
      );
}

class _ThanksLine extends StatelessWidget {
  const _ThanksLine({required this.thanks, required this.accent});
  final StageThanks thanks;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final g = thanks.gesture;
    final text = '${thanks.fromName} ${g.line} ${thanks.toName}';
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child:
            Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            accent.withValues(alpha: 0.35),
            Colors.black.withValues(alpha: 0.25),
          ]),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.volunteer_activism, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: PlainText(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
        ]),
      ),
    );
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.tour,
    required this.stop,
    required this.index,
    required this.count,
    required this.accent,
    this.onOpen,
  });

  final LiveTour tour;
  final LiveTourStop stop;
  final int index;
  final int count;
  final Color accent;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onOpen != null,
        label: '${tour.title}, Station ${index + 1} von $count: ${stop.title}',
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xE6101014),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.5)),
            ),
            child: Row(children: [
              if (stop.lat != null && stop.lon != null)
                SizedBox(
                  width: 72,
                  height: 40,
                  child: WorldDotMap(stop.lat!, stop.lon!, accent),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tour.title} · ${index + 1}/$count'
                      '${stop.year != null ? ' · ${stop.year}' : ''}',
                      style: TextStyle(color: accent, fontSize: 13),
                    ),
                    Text(stop.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _head),
                    Text(stop.place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _soft(13)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white70),
            ]),
          ),
        ),
      );
}

/// Real photo of the earth at night (NASA Earth Observatory, Black Marble,
/// public domain), flat from pole to pole, with the place as a light on it.
const worldNightPhoto = 'pages:energie/lichtkreis/erde_nacht.webp';

class WorldDotMap extends StatelessWidget {
  const WorldDotMap(this.lat, this.lon, this.color, {super.key});
  final double lat;
  final double lon;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LayoutBuilder(
          builder: (_, box) => Stack(fit: StackFit.expand, children: [
            WBRemotePicture(
              worldNightPhoto,
              width: box.maxWidth,
              height: box.maxHeight,
              // The photo covers the whole earth, so it is stretched to the
              // box: a place keeps its spot at every size.
              fit: BoxFit.fill,
              fallback: const ColoredBox(color: Color(0xFF0E1A24)),
            ),
            CustomPaint(painter: WorldDotPainter(lat, lon, color)),
          ]),
        ),
      );
}

/// The light of the place and the frame; the map itself is [WorldDotMap].
class WorldDotPainter extends CustomPainter {
  WorldDotPainter(this.lat, this.lon, this.color);
  final double lat;
  final double lon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r =
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    final p = Offset(
      (lon + 180) / 360 * size.width,
      (90 - lat) / 180 * size.height,
    );
    canvas.drawCircle(
        p,
        math.max(4, size.shortestSide * 0.16),
        Paint()
          ..color = color.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawCircle(p, math.max(2, size.shortestSide * 0.06),
        Paint()..color = Colors.white);
    canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color.withValues(alpha: 0.4));
  }

  @override
  bool shouldRepaint(covariant WorldDotPainter old) =>
      old.lat != lat || old.lon != lon || old.color != color;
}

// ═══════════════════════════════════════════════════════════════════════════
// GUIDED TOUR PANEL
// ═══════════════════════════════════════════════════════════════════════════

class LiveTourPanel extends StatefulWidget {
  const LiveTourPanel({super.key, required this.stage, required this.world});
  final LiveStageService stage;
  final String world;

  @override
  State<LiveTourPanel> createState() => _LiveTourPanelState();
}

class _LiveTourPanelState extends State<LiveTourPanel> {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.stage,
        builder: (context, _) {
          final stage = widget.stage;
          final t = stage.tour;
          final accent = WbDesign.accent(widget.world);
          if (t == null) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              children: [
                Text(
                  stage.isLeader
                      ? 'Wähle einen Rundgang. Alle sehen dieselbe Station, '
                          'du blätterst weiter.'
                      : 'Gerade läuft kein Rundgang. Die Leitung kann einen '
                          'starten.',
                  style: _soft(),
                ),
                const SizedBox(height: 12),
                for (final tour in liveTours)
                  Card(
                    color: Colors.white.withValues(alpha: 0.06),
                    child: ListTile(
                      leading: Icon(
                        tour.id == 'spuk'
                            ? Icons.nightlight_round
                            : tour.id == 'zeit'
                                ? Icons.timeline_rounded
                                : Icons.map_rounded,
                        color: accent,
                      ),
                      title: Text(tour.title,
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                          '${tour.hint} (${tourStops(tour.id).length} Stationen)',
                          style: _soft(13)),
                      onTap: stage.isLeader
                          ? () => _say(context, stage.showTour(tour.id, 0))
                          : null,
                    ),
                  ),
              ],
            );
          }
          final stops = tourStops(t.tour);
          final tour = tourById(t.tour)!;
          final stop = stops[t.index];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              Text('${tour.title} · Station ${t.index + 1} von ${stops.length}',
                  style: TextStyle(color: accent, fontSize: 14)),
              const SizedBox(height: 4),
              Text(stop.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
              Text('${stop.place}${stop.year != null ? ' · ${stop.year}' : ''}',
                  style: _soft()),
              const SizedBox(height: 10),
              if (stop.photo != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LayoutBuilder(
                    builder: (_, box) => WBRemotePicture(
                      stop.photo!,
                      width: box.maxWidth,
                      height: 190,
                      fit: BoxFit.cover,
                      fallback: const SizedBox(height: 190),
                    ),
                  ),
                )
              else if (stop.article != null)
                WbWikiPicture(
                  key: ValueKey(stop.article),
                  article: stop.article!,
                  height: 190,
                  linkText: 'Artikel und Bildrechte bei Wikipedia',
                ),
              if (stop.lat != null && stop.lon != null) ...[
                const SizedBox(height: 10),
                Semantics(
                  label: 'Lage auf der Weltkarte',
                  child: SizedBox(
                    height: 92,
                    child: WorldDotMap(stop.lat!, stop.lon!, accent),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.https('www.openstreetmap.org', '/', {
                      'mlat': stop.lat!.toStringAsFixed(4),
                      'mlon': stop.lon!.toStringAsFixed(4),
                      'zoom': '9',
                    }),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.place_rounded, size: 18),
                  label: const Text('Auf der Karte ansehen (OpenStreetMap)'),
                ),
              ],
              const SizedBox(height: 12),
              const Text('Was erzählt wird', style: _head),
              const SizedBox(height: 4),
              Text(stop.told, style: _soft(15)),
              if (stop.known.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Was man weiß', style: _head),
                const SizedBox(height: 4),
                Text(stop.known, style: _soft(15)),
              ],
              if (stage.isLeader) ...[
                const SizedBox(height: 16),
                Row(children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48)),
                    onPressed: t.index == 0
                        ? null
                        : () =>
                            _say(context, stage.showTour(t.tour, t.index - 1)),
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Zurück'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(48, 48)),
                    onPressed: t.index >= stops.length - 1
                        ? null
                        : () =>
                            _say(context, stage.showTour(t.tour, t.index + 1)),
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Weiter'),
                  ),
                ]),
                TextButton(
                  onPressed: () => _say(context, stage.stopTour()),
                  child: const Text('Rundgang beenden'),
                ),
              ],
            ],
          );
        },
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// THANKS SHEET
// ═══════════════════════════════════════════════════════════════════════════

/// Choose a thank-you for [name]. No money, no points for the receiver,
/// only a line on the stage and a small count at their circle.
Future<void> showThanksSheet(BuildContext context,
    {required LiveStageService stage,
    required String identity,
    required String name,
    required String world}) {
  final accent = WbDesign.accent(world);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: WbDesign.surface(world),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Danke an $name', style: _head),
            const SizedBox(height: 4),
            Text(
                'Eine Geste für alle sichtbar. Kostet nichts und bringt '
                'niemandem Punkte.',
                style: _soft()),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in thanksGestures)
                  ActionChip(
                    avatar: Icon(
                      switch (g.id) {
                        'licht' => Icons.wb_sunny_rounded,
                        'respekt' => Icons.emoji_events_rounded,
                        'verstanden' => Icons.lightbulb_outline_rounded,
                        _ => Icons.volunteer_activism,
                      },
                      size: 18,
                      color: accent,
                    ),
                    label: Text(g.label),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _say(context, stage.sendThanks(identity, g));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// CONTROL ROOM (leader)
// ═══════════════════════════════════════════════════════════════════════════

/// Health numbers for the technical part of the control room.
class LiveHealth {
  const LiveHealth({
    required this.ownGrade,
    required this.weakCount,
    required this.people,
    required this.audioOnly,
    required this.reconnects,
  });

  /// 'gut', 'schwach' or 'unbekannt'.
  final String ownGrade;
  final int weakCount;
  final int people;
  final bool audioOnly;
  final int reconnects;
}

class LiveControlRoom extends StatefulWidget {
  const LiveControlRoom({
    super.key,
    required this.stage,
    required this.world,
    required this.people,
    required this.health,
    this.onOpenTool,
  });

  final LiveStageService stage;
  final String world;
  final List<LivePerson> people;
  final LiveHealth health;

  /// Opens another panel ('tour', 'tafel', 'fakten', 'fragen').
  final void Function(String tool)? onOpenTool;

  @override
  State<LiveControlRoom> createState() => _LiveControlRoomState();
}

class _LiveControlRoomState extends State<LiveControlRoom> {
  late final _topic = TextEditingController(text: widget.stage.stage.topic);
  final _moment = TextEditingController();
  final _server = TextEditingController();
  final _key = TextEditingController();

  @override
  void dispose() {
    _topic.dispose();
    _moment.dispose();
    _server.dispose();
    _key.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action, [String? ok]) async {
    final msg = await action();
    if (!mounted) return;
    _say(context, msg ?? ok);
  }

  Widget _section(String title, IconData icon, List<Widget> children) =>
      Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: WbDesign.accent(widget.world)),
              const SizedBox(width: 8),
              Text(title, style: _head),
            ]),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.stage,
        builder: (context, _) {
          final stage = widget.stage;
          final s = stage.stage;
          final accent = WbDesign.accent(widget.world);
          final lead = stage.canLead;
          // Private rooms: nothing leaves the room, nothing is recorded.
          final out = lead && !LiveToolsService.instance.isPrivate;
          final busy = stage.busy;
          final me = stage.localIdentity;
          final guests = [
            for (final g in s.guests)
              widget.people.firstWhere((p) => p.identity == g,
                  orElse: () =>
                      LivePerson(identity: g, name: 'Mitglied', joinedAtMs: 0)),
          ];
          final candidates = widget.people
              .where((p) => p.identity != me && !s.guests.contains(p.identity))
              .toList()
            ..sort((a, b) {
              if (a.handUp != b.handUp) return a.handUp ? -1 : 1;
              return a.name.compareTo(b.name);
            });
          final egress = stage.egressReady;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            children: [
              if (!lead)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                      'Den Regieraum bedient, wer das Live leitet. Du siehst '
                      'hier, wie das Live eingestellt ist.',
                      style: _soft()),
                ),
              _section('Art des Lives', Icons.theater_comedy_rounded, [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final m in stageModes)
                    ChoiceChip(
                      label: Text(stageModeLabel(m)),
                      selected: s.mode == m,
                      selectedColor: accent.withValues(alpha: 0.35),
                      onSelected: !lead || busy || s.mode == m
                          ? null
                          : (_) => _run(() => stage.setMode(m)),
                    ),
                ]),
                const SizedBox(height: 4),
                Text(stageModeHint(s.mode), style: _soft(13)),
              ]),
              _section('Thema', Icons.notes_rounded, [
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _topic,
                      enabled: lead,
                      maxLength: maxStageTopic,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                          labelText: 'Worum geht es heute?'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(48, 48)),
                    onPressed: !lead || busy
                        ? null
                        : () => _run(() => stage.setTopic(_topic.text),
                            'Das Thema steht jetzt oben im Live.'),
                    child: const Text('Setzen'),
                  ),
                ]),
              ]),
              if (!s.open)
                _section('Bühne (${s.guests.length}/$maxStageGuests Gäste)',
                    Icons.groups, [
                  if (guests.isEmpty)
                    Text('Noch niemand auf der Bühne.', style: _soft()),
                  for (final g in guests)
                    _PersonLine(
                      name: g.name,
                      identity: g.identity,
                      hand: false,
                      action: 'Zurück ins Publikum',
                      icon: Icons.person_remove_rounded,
                      onTap: !lead || busy
                          ? null
                          : () => _run(() => stage.removeGuest(g.identity)),
                    ),
                  if (candidates.isNotEmpty && s.guests.length < maxStageGuests)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('Auf die Bühne holen', style: _soft(13)),
                    ),
                  if (s.guests.length < maxStageGuests)
                    for (final p in candidates.take(12))
                      _PersonLine(
                        name: p.name,
                        identity: p.identity,
                        hand: p.handUp,
                        action: 'Auf die Bühne',
                        icon: Icons.person_add_rounded,
                        onTap: !lead || busy
                            ? null
                            : () => _run(() => stage.addGuest(p.identity)),
                      ),
                ]),
              _section('Gemeinsam ansehen', Icons.explore, [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ActionChip(
                    avatar: const Icon(Icons.map_rounded, size: 18),
                    label: const Text('Rundgang'),
                    onPressed: () => widget.onOpenTool?.call('tour'),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.draw, size: 18),
                    label: Text(stage.boardOpen ? 'Tafel ist offen' : 'Tafel'),
                    onPressed: () {
                      if (lead && !stage.boardOpen) {
                        _say(context, stage.setBoard(true));
                      }
                      widget.onOpenTool?.call('tafel');
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.fact_check_rounded, size: 18),
                    label: const Text('Quellenlage einblenden'),
                    onPressed: () => widget.onOpenTool?.call('fakten'),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.forum_rounded, size: 18),
                    label: const Text('Fragerunde'),
                    onPressed: () => widget.onOpenTool?.call('fragen'),
                  ),
                ]),
              ]),
              if (out)
                _section('Alle mitnehmen', Icons.travel_explore_rounded, [
                  Text(
                      'Schickt allen eine Einladung in das Live einer '
                      'anderen Welt.',
                      style: _soft(13)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final w in liveWorlds)
                      if (w != widget.world)
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: WbDesign.accent(w),
                            minimumSize: const Size(48, 44),
                          ),
                          onPressed: () => _say(context, stage.forwardTo(w)),
                          child: Text(_worldName(w)),
                        ),
                  ]),
                  if (stage.forward != null)
                    TextButton(
                      onPressed: () => _say(context, stage.clearForward()),
                      child: const Text('Einladung zurücknehmen'),
                    ),
                ]),
              if (out)
                _section('Moment merken', Icons.bookmark_add, [
                  Text(
                      'Gemerkte Momente erscheinen in der Aufzeichnung als '
                      'Sprungmarken.',
                      style: _soft(13)),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _moment,
                        maxLength: maxMomentLabel,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                            labelText: 'Was passiert gerade?'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.black,
                          minimumSize: const Size(48, 48)),
                      onPressed: busy
                          ? null
                          : () async {
                              final msg = await stage.markMoment(_moment.text);
                              if (!mounted) return;
                              if (msg == null) _moment.clear();
                              _say(context, msg ?? 'Moment gemerkt.');
                            },
                      child: const Text('Merken'),
                    ),
                  ]),
                  for (final m in stage.moments.reversed.take(5))
                    Text('• $m', style: _soft(13)),
                ]),
              if (out)
                _section('Aufnahme und Mitsenden', Icons.live_tv_rounded, [
                  if (egress == null)
                    Text('Wird geprüft …', style: _soft(13))
                  else if (!egress)
                    Text(
                        'Aufnehmen und Mitsenden sind auf unserem Live-Server '
                        'noch nicht eingerichtet. Sobald das passiert ist, '
                        'erscheinen die Knöpfe hier.',
                        style: _soft(13))
                  else ...[
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: stage.recording
                              ? const Color(0xFFFF1744)
                              : Colors.white.withValues(alpha: 0.12),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(48, 48)),
                      onPressed: busy
                          ? null
                          : () => _run(
                              stage.recording
                                  ? stage.stopRecording
                                  : stage.startRecording,
                              stage.recording
                                  ? 'Aufnahme beendet. Sie erscheint bald unter Aufzeichnungen.'
                                  : 'Aufnahme läuft.'),
                      icon: Icon(stage.recording
                          ? Icons.stop_circle_rounded
                          : Icons.fiber_manual_record_rounded),
                      label: Text(stage.recording
                          ? 'Aufnahme stoppen'
                          : 'Aufnahme starten'),
                    ),
                    const SizedBox(height: 10),
                    Text('Zu TikTok LIVE mitsenden', style: _soft()),
                    Text(
                        'In TikTok unter LIVE die Server-Adresse und deinen '
                        'Stream-Schlüssel kopieren. Der Schlüssel bleibt '
                        'nicht in der App gespeichert.',
                        style: _soft(13)),
                    if (!stage.streaming) ...[
                      TextField(
                        controller: _server,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                            labelText: 'Server-Adresse (rtmp://...)'),
                      ),
                      TextField(
                        controller: _key,
                        obscureText: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                            labelText: 'Stream-Schlüssel'),
                      ),
                      const SizedBox(height: 8),
                    ],
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size(48, 48)),
                      onPressed: busy
                          ? null
                          : () async {
                              final msg = stage.streaming
                                  ? await stage.stopStream()
                                  : await stage.startStream(
                                      _server.text, _key.text);
                              if (!mounted) return;
                              if (msg == null) _key.clear();
                              _say(
                                  context,
                                  msg ??
                                      (stage.streaming
                                          ? 'Das Live geht jetzt auch zu TikTok.'
                                          : 'Mitsenden beendet.'));
                            },
                      icon: const Icon(Icons.live_tv_rounded),
                      label: Text(stage.streaming
                          ? 'Mitsenden beenden'
                          : 'Mitsenden starten'),
                    ),
                  ],
                ]),
              _section(
                  'Selbst bei TikTok live gehen', Icons.open_in_new_rounded, [
                Text(
                    'Öffnet die TikTok-App (oder die Webseite). Dort startest '
                    'du dein eigenes LIVE.',
                    style: _soft(13)),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: const Size(48, 48)),
                  onPressed: () => openTikTokLive(context),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('In TikTok live gehen'),
                ),
              ]),
              _section('Technik', Icons.graphic_eq_rounded, [
                _HealthRow('Deine Verbindung', widget.health.ownGrade,
                    warn: widget.health.ownGrade != 'gut'),
                _HealthRow('Im Live', '${widget.health.people} Leute'),
                _HealthRow(
                    'Schwache Verbindung',
                    widget.health.weakCount == 0
                        ? 'niemand'
                        : '${widget.health.weakCount} Leute',
                    warn: widget.health.weakCount > 0),
                _HealthRow('Bild', widget.health.audioOnly ? 'nur Ton' : 'an'),
                _HealthRow(
                    'Neu verbunden',
                    widget.health.reconnects == 0
                        ? 'nein'
                        : '${widget.health.reconnects}-mal',
                    warn: widget.health.reconnects > 0),
              ]),
            ],
          );
        },
      );
}

/// Opens TikTok LIVE in the TikTok app when it is installed, else the page.
Future<void> openTikTokLive(BuildContext context) async {
  final ok = await launchUrl(Uri.parse('https://www.tiktok.com/live'),
      mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    _say(context, 'TikTok ließ sich nicht öffnen.');
  }
}

class _PersonLine extends StatelessWidget {
  const _PersonLine({
    required this.name,
    this.identity = '',
    required this.hand,
    required this.action,
    required this.icon,
    this.onTap,
  });

  final String name;

  /// Signed LiveKit identity, for the role badge.
  final String identity;
  final bool hand;
  final String action;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          if (hand)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: Icon(Icons.front_hand_rounded,
                  size: 18, color: Color(0xFFFFB300)),
            ),
          Expanded(
            child: Row(children: [
              Flexible(
                child: PlainText(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
              WbUserRoleBadge(
                identity: identity,
                padding: const EdgeInsets.only(left: 6),
              ),
            ]),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            onPressed: onTap,
            icon: Icon(icon, size: 18),
            label: Text(action),
          ),
        ]),
      );
}

class _HealthRow extends StatelessWidget {
  const _HealthRow(this.label, this.value, {this.warn = false});
  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label, style: _soft())),
          Text(value,
              style: TextStyle(
                  color: warn ? const Color(0xFFFFB300) : Colors.white,
                  fontSize: 14)),
        ]),
      );
}
