// Everything a live can do, in one calm sheet: quick reactions, four large
// buttons, what was used last and four groups that open on tap. The list of
// actions comes from the live screen, this file only arranges it.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';

/// The groups of the sheet, in the order they are shown.
enum LiveActionGroup {
  together('Gemeinsam machen', Icons.forum_rounded),
  show('Zeigen und einladen', Icons.image),
  view('Bild und Untertitel', Icons.videocam_rounded),
  sound('Ton und Klang', Icons.graphic_eq_rounded),
  lead('Leiten', Icons.tune_rounded);

  const LiveActionGroup(this.label, this.icon);
  final String label;
  final IconData icon;
}

class LiveAction {
  const LiveAction({
    required this.id,
    required this.group,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.short = '',
    this.active = false,
    this.quick = false,
  });

  final String id;
  final LiveActionGroup group;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Name on a large button.
  final String short;

  /// Is running now.
  final bool active;

  /// One of the large buttons at the top.
  final bool quick;
}

// ── What was used last ──────────────────────────────────────────────────────

const _recentKey = 'wb_live_zuletzt';
const _recentMax = 3;

/// [id] first, without doubles, never more than three.
List<String> recentWith(List<String> before, String id) =>
    [id, ...before.where((e) => e != id)].take(_recentMax).toList();

Future<List<String>> loadRecentLiveActions() async {
  try {
    return (await SharedPreferences.getInstance()).getStringList(_recentKey) ??
        const [];
  } catch (_) {
    return const [];
  }
}

Future<void> rememberLiveAction(String id) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey,
        recentWith(prefs.getStringList(_recentKey) ?? const [], id));
  } catch (_) {/* only a comfort */}
}

// ── The one hint above the buttons ──────────────────────────────────────────

enum LiveHintKind { handUp, poll, alone, raiseHand }

class LiveHint {
  const LiveHint(this.kind, this.text, this.button);
  final LiveHintKind kind;
  final String text;
  final String button;

  /// A new poll may show again after an older one was put away.
  String get key => '${kind.name}:$text';
}

/// What helps most right now, or null. Only one hint at a time.
LiveHint? liveHint({
  required int people,
  required bool handRaised,
  required bool micOn,
  required bool leads,
  required bool mayInvite,
  String openPoll = '',
  Set<String> putAway = const {},
}) {
  final all = [
    if (handRaised)
      const LiveHint(
          LiveHintKind.handUp, 'Deine Hand ist oben', 'Herunternehmen'),
    if (openPoll.isNotEmpty)
      LiveHint(LiveHintKind.poll, 'Umfrage: $openPoll', 'Abstimmen'),
    if (people == 1 && mayInvite)
      const LiveHint(
          LiveHintKind.alone, 'Du bist noch allein im Live', 'Einladen'),
    if (people >= 3 && !micOn && !leads && !handRaised)
      const LiveHint(
          LiveHintKind.raiseHand, 'Möchtest du etwas sagen?', 'Hand heben'),
  ];
  for (final h in all) {
    if (!putAway.contains(h.key)) return h;
  }
  return null;
}

class LiveHintBar extends StatelessWidget {
  const LiveHintBar({
    super.key,
    required this.hint,
    required this.world,
    required this.onTap,
    required this.onPutAway,
  });

  final LiveHint hint;
  final String world;
  final VoidCallback onTap;
  final VoidCallback onPutAway;

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: PlainText(
                    hint.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.25),
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: onTap,
                child: Text(hint.button,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: 'Hinweis schließen',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: Colors.white60),
                onPressed: onPutAway,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── The sheet ───────────────────────────────────────────────────────────────

class LiveMoreSheet extends StatefulWidget {
  const LiveMoreSheet({
    super.key,
    required this.world,
    required this.actions,
    required this.reactions,
    required this.onReaction,
    this.recent = const [],
  });

  final String world;
  final List<LiveAction> actions;
  final List<String> reactions;
  final ValueChanged<String> onReaction;

  /// Ids of the actions used last, newest first.
  final List<String> recent;

  @override
  State<LiveMoreSheet> createState() => _LiveMoreSheetState();
}

class _LiveMoreSheetState extends State<LiveMoreSheet> {
  /// The open group, null shows the first page.
  LiveActionGroup? _group;

  Color get _accent => WbDesign.accent(widget.world);

  void _run(LiveAction a) {
    if (!a.quick) rememberLiveAction(a.id);
    Navigator.pop(context);
    a.onTap();
  }

  List<LiveAction> _of(LiveActionGroup g) => [
        for (final a in widget.actions)
          if (a.group == g && !a.quick) a
      ];

  /// What is running comes first, so it is easy to stop, then what was used
  /// last.
  List<LiveAction> get _handy {
    final out = [
      for (final a in widget.actions)
        if (a.active && !a.quick) a,
    ];
    for (final id in widget.recent) {
      for (final a in widget.actions) {
        if (a.id == id && !a.quick && !out.contains(a)) out.add(a);
      }
    }
    return out.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final group = _group;
    return PopScope(
      canPop: group == null,
      onPopInvokedWithResult: (done, _) {
        if (!done) setState(() => _group = null);
      },
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        decoration: WBBoxDecoration(
          color: WbDesign.surface(widget.world),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        // Ink needs a material above the coloured ground.
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            top: false,
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (group == null) ..._first() else ..._groupPage(group),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _first() {
    final quick = [
      for (final a in widget.actions)
        if (a.quick) a
    ];
    final handy = _handy;
    return [
      SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final e in widget.reactions)
              Semantics(
                button: true,
                label: 'Reaktion senden: $e',
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onReaction(e);
                  },
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: Center(
                      child: PlainText(e, style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final a in quick)
            Expanded(
              child: _QuickButton(
                  action: a, accent: _accent, onTap: () => _run(a)),
            ),
        ],
      ),
      if (handy.isNotEmpty) ...[
        _title(handy.any((a) => a.active)
            ? 'Läuft gerade und zuletzt benutzt'
            : 'Zuletzt benutzt'),
        for (final a in handy)
          _ActionRow(action: a, accent: _accent, onTap: () => _run(a)),
      ],
      _title('Alles andere'),
      for (final g in LiveActionGroup.values)
        if (_of(g).isNotEmpty)
          _GroupRow(
            group: g,
            accent: _accent,
            active: _of(g).any((a) => a.active),
            onTap: () => setState(() => _group = g),
          ),
    ];
  }

  List<Widget> _groupPage(LiveActionGroup g) => [
        Row(
          children: [
            IconButton(
              tooltip: 'Zurück',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => setState(() => _group = null),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                g.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        for (final a in _of(g))
          _ActionRow(action: a, accent: _accent, onTap: () => _run(a)),
      ];

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
        child: Text(
          text,
          style: TextStyle(color: WbDesign.textSecondary, fontSize: 14),
        ),
      );
}

class _QuickButton extends StatelessWidget {
  const _QuickButton(
      {required this.action, required this.accent, required this.onTap});

  final LiveAction action;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: action.title,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: action.active
                        ? accent.withValues(alpha: 0.24)
                        : Colors.white.withValues(alpha: 0.08),
                  ),
                  child: Icon(action.icon,
                      size: 19, color: action.active ? accent : Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  action.short.isEmpty ? action.title : action.short,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: action.active ? accent : Colors.white,
                    fontSize: 13,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(
      {required this.action, required this.accent, required this.onTap});

  final LiveAction action;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        minVerticalPadding: 8,
        leading: Icon(action.icon,
            size: 19, color: action.active ? accent : Colors.white70),
        title: Text(
          action.title,
          style: TextStyle(
            color: action.active ? accent : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          action.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: WbDesign.textSecondary, fontSize: 14),
        ),
        trailing: action.active
            ? Text('An', style: TextStyle(color: accent, fontSize: 14))
            : null,
        onTap: onTap,
      );
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({
    required this.group,
    required this.accent,
    required this.active,
    required this.onTap,
  });

  final LiveActionGroup group;
  final Color accent;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading:
            Icon(group.icon, size: 19, color: active ? accent : Colors.white70),
        title: Text(group.label,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        trailing: const Icon(Icons.chevron_right_rounded,
            size: 19, color: Colors.white38),
        onTap: onTap,
      );
}
