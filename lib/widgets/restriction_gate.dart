// Lock in front of an area the admin closed for this person, and the lock
// over the whole app when the account is closed (see RestrictionGuard).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../providers/livekit_call_provider.dart';
import '../services/account_service.dart';
import '../services/restriction_guard.dart';
import '../services/unified_profile_service.dart';

const _gold = Color(0xFFE0B85C);
const _page = Color(0xFF0B0A09);

/// Names of the areas as the person reads them.
const Map<String, String> restrictionNames = {
  'all': 'Dein Konto',
  'chat': 'Chat',
  'livestream': 'Livestream',
  'direct_messages': 'Private Räume und Anrufe',
  'create_articles': 'Beiträge schreiben',
  'create_pins': 'Orte eintragen',
  'comment': 'Kommentieren',
  'earn_xp': 'Punkte sammeln',
  'spirit_tools': 'Spirit-Werkzeuge',
  'research_tools': 'Recherche-Werkzeuge',
};

String restrictionUntilText(DateTime? until) {
  if (until == null) return 'Ohne Enddatum, bis ein Admin sie aufhebt.';
  final t = until.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return 'Bis ${two(t.day)}.${two(t.month)}.${t.year}, '
      '${two(t.hour)}:${two(t.minute)} Uhr.';
}

class RestrictionGate extends StatelessWidget {
  const RestrictionGate({
    super.key,
    required this.scope,
    this.toolLabel,
    this.page = false,
    required this.child,
  });

  /// Area as in user_restrictions, for example 'spirit_tools'.
  final String scope;
  final String? toolLabel;

  /// True around a whole page: the lock then brings its own back button.
  final bool page;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: RestrictionGuard.instance,
        builder: (context, _) {
          final info = RestrictionGuard.instance.infoFor(scope);
          if (info == null) return child;
          final view = RestrictionLockView(
            title: '${toolLabel ?? restrictionNames[scope] ?? 'Dieser Bereich'}'
                ' gesperrt',
            info: info,
          );
          if (!page) return view;
          return Scaffold(
            backgroundColor: _page,
            appBar:
                AppBar(backgroundColor: _page, foregroundColor: Colors.white),
            body: view,
          );
        },
      );
}

/// What is closed, why, until when, and the way to object.
class RestrictionLockView extends StatefulWidget {
  const RestrictionLockView(
      {super.key, required this.title, required this.info});

  final String title;
  final RestrictionInfo info;

  @override
  State<RestrictionLockView> createState() => _RestrictionLockViewState();
}

class _RestrictionLockViewState extends State<RestrictionLockView> {
  final _text = TextEditingController();
  bool _open = false;
  bool _busy = false;
  String? _answer;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _text.text.trim();
    final p = UnifiedProfileService.instance;
    if (message.isEmpty) {
      setState(() => _answer = 'Bitte schreib kurz, worum es geht.');
      return;
    }
    setState(() => _busy = true);
    final ok = await AccountService.instance.submitAppeal(
      userId: p.userId ?? p.username ?? '',
      username: p.username,
      scope: widget.info.scope,
      message: message,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _open = !ok;
      _answer = ok
          ? 'Dein Einspruch ist angekommen. Ein Admin sieht ihn sich an.'
          : 'Das hat nicht geklappt. Bitte versuche es gleich noch einmal.';
    });
  }

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
    final reason = widget.info.reason.trim();
    return ColoredBox(
      color: _page,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_rounded, color: _gold, size: 44),
                const SizedBox(height: 18),
                Text(
                  widget.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                if (reason.isNotEmpty) ...[
                  Text('Grund: $reason', style: body),
                  const SizedBox(height: 6),
                ],
                Text(restrictionUntilText(widget.info.until), style: body),
                const SizedBox(height: 24),
                if (_answer != null) ...[
                  Text(_answer!,
                      style: body.copyWith(color: const Color(0xFFF2DDA6))),
                  const SizedBox(height: 16),
                ],
                if (_open) ...[
                  TextField(
                    controller: _text,
                    maxLines: 4,
                    maxLength: 1000,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Warum soll die Sperre aufgehoben werden?',
                      hintStyle: TextStyle(color: Colors.white60),
                      filled: true,
                      fillColor: Color(0xFF191613),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _busy ? null : _send,
                    style: FilledButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(0, 48)),
                    child: Text(_busy ? 'Wird gesendet' : 'Einspruch senden'),
                  ),
                ] else
                  Wrap(spacing: 12, runSpacing: 10, children: [
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _open = true;
                        _answer = null;
                      }),
                      style: _outline,
                      child: const Text('Einspruch schreiben'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          unawaited(RestrictionGuard.instance.refresh()),
                      style: _outline,
                      child: const Text('Neu prüfen'),
                    ),
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static final _outline = OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    side: const BorderSide(color: Colors.white38),
    minimumSize: const Size(0, 48),
  );
}

/// Around the whole app: reads the state, ends a running livestream or call
/// when its area is closed and covers everything while the account is closed.
class AccountBlockHost extends ConsumerStatefulWidget {
  const AccountBlockHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AccountBlockHost> createState() => _AccountBlockHostState();
}

class _AccountBlockHostState extends ConsumerState<AccountBlockHost>
    with WidgetsBindingObserver {
  final _guard = RestrictionGuard.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _guard.addListener(_leaveClosedRoom);
    unawaited(_guard.start());
  }

  @override
  void dispose() {
    _guard
      ..removeListener(_leaveClosedRoom)
      ..pause();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _guard.resume();
    } else if (state == AppLifecycleState.paused) {
      _guard.pause();
    }
  }

  void _leaveClosedRoom() {
    if (_guard.scopes.isEmpty) return;
    final live = ref.read(livekitCallServiceProvider);
    if (live.isConnected && _guard.isRestricted(liveArea(live.roomName))) {
      unawaited(live.leaveRoom());
    }
  }

  @override
  Widget build(BuildContext context) => AccountBlockCover(child: widget.child);
}

/// The cover alone, without reading anything.
class AccountBlockCover extends StatelessWidget {
  const AccountBlockCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: RestrictionGuard.instance,
        builder: (context, _) {
          final info = RestrictionGuard.instance.infoFor('all');
          return Stack(fit: StackFit.expand, children: [
            ExcludeSemantics(
              excluding: info != null,
              child: IgnorePointer(ignoring: info != null, child: child),
            ),
            if (info != null)
              Positioned.fill(
                // Own navigator: the text field needs an overlay here.
                child: HeroControllerScope.none(
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        backgroundColor: _page,
                        body: SafeArea(
                          child: ListenableBuilder(
                            listenable: RestrictionGuard.instance,
                            builder: (_, __) => RestrictionLockView(
                              title: 'Dein Konto ist gesperrt',
                              info: RestrictionGuard.instance.infoFor('all') ??
                                  info,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ]);
        },
      );
}
