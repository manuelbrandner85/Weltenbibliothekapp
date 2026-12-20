/// 🐇 RABBIT-HOLE-PORTAL — Cinematic Entry zum Kaninchenbau.
///
/// Man sinkt in einen echten Schacht (KbShaft), dann erscheinen Virgils Frage,
/// das Suchfeld, vorgeschlagene Themen und die Werkzeuge. Beim Absenden
/// stürzt man hinab und blendet aus.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import '../services/kb_history_service.dart';
import '../../verborgen/verborgene_recherche_screen.dart';
import 'kb_design.dart';
import 'kb_shaft.dart';

class CinematicIntro extends StatefulWidget {
  final void Function(String topic) onSubmit;
  final bool showClose;
  const CinematicIntro({
    super.key,
    required this.onSubmit,
    this.showClose = true,
  });

  @override
  State<CinematicIntro> createState() => _CinematicIntroState();
}

class _CinematicIntroState extends State<CinematicIntro>
    with TickerProviderStateMixin {
  late final AnimationController _intro; // 0→1 Aufbau-Animation
  late final AnimationController _portal; // Pulsierender Suchring
  late final AnimationController _collapse; // Submit → Portal-Kollaps

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  bool _ready = false;
  bool _typewriterDone = false;
  String _typed = '';
  List<String> _history = const [];

  /// Only archives and databases, nothing from the ordinary web.
  bool _nurVerborgenes = false;
  static const String _virgilLine = 'Was möchtest du erforschen?';

  // Vorgeschlagene Themen (rotieren)
  static const List<String> _suggestions = [
    'Contergan',
    'BlackRock',
    'Atlantik-Brücke',
    'Handystrahlung',
    'Agenda 2030',
    'MK Ultra',
    'Bilderberg',
    'Bohemian Grove',
    'Operation Mockingbird',
    'Weltwirtschaftsforum',
    'JFK Akten',
    'CERN',
  ];

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _portal = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _collapse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _intro.forward().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _runTypewriter();
    });

    // G — Verlauf laden
    KbHistoryService.getHistory().then((list) {
      if (mounted) setState(() => _history = list);
    });
  }

  Future<void> _runTypewriter() async {
    for (var i = 1; i <= _virgilLine.length; i++) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 38));
      if (!mounted || _typewriterDone) return;
      setState(() => _typed = _virgilLine.substring(0, i));
    }
    if (!mounted) return;
    setState(() => _typewriterDone = true);
  }

  @override
  void dispose() {
    _intro.dispose();
    _portal.dispose();
    _collapse.dispose();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _skip() {
    if (_intro.isAnimating) {
      // Stopping the animation cancels its future, so the prompt that waits
      // for it has to be shown here.
      _intro.value = 1.0;
    }
    if (!_ready || !_typewriterDone) {
      setState(() {
        _ready = true;
        _typed = _virgilLine;
        _typewriterDone = true;
      });
    }
  }

  Future<void> _submit([String? override]) async {
    final v = (override ?? _ctrl.text).trim();
    if (v.isEmpty) return;
    HapticFeedback.heavyImpact();
    _focus.unfocus();
    if (_nurVerborgenes) {
      await Navigator.of(context).push<void>(MaterialPageRoute(
          builder: (_) => VerborgeneRechercheScreen(thema: v)));
      return;
    }
    await _collapse.forward();
    if (!mounted) return;
    widget.onSubmit(v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _skip,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: wbPageTone(WBWorld.materie),
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _portal, _collapse]),
          child: const KbShaft(),
          builder: (context, child) {
            final p = _intro.value;
            final portal = _portal.value;
            final collapse = _collapse.value;

            // Beim Kollaps: Skala explodiert, Opacity fällt
            final masterScale = 1.0 + collapse * 6.0;
            final masterOpacity = 1.0 - collapse;

            return Opacity(
              opacity: masterOpacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: masterScale,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Beim Eintritt sinkt man schnell, danach ruhig.
                    Align(
                      alignment: Alignment.topCenter,
                      child: FractionallySizedBox(
                        heightFactor: 0.42,
                        widthFactor: 1,
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (r) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black, Colors.transparent],
                            stops: [0.45, 1],
                          ).createShader(r),
                          child: ClipRect(
                            child: Opacity(
                              opacity: Curves.easeOut.transform(p),
                              child: Transform.scale(
                                scale:
                                    1 + 0.5 * Curves.easeOutCubic.transform(p),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_ready) _buildPrompt(portal),
                    if (widget.showClose && _ready && collapse < 0.05)
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 8,
                        child: IconButton(
                          tooltip: 'Schließen',
                          icon: const Icon(Icons.close,
                              color: Colors.white60, size: 26),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Bereitschafts-Prompt: Virgil-Text + Glas-Suchring + Suggestion-Chips
  Widget _buildPrompt(double portalT) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).size.height * 0.34,
        20,
        32 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Typewriter
          SizedBox(
            height: 32,
            child: Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.96),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                  children: [
                    TextSpan(text: _typed),
                    if (!_typewriterDone)
                      TextSpan(
                        text: '▍',
                        style: TextStyle(
                          color: KbDesign.neonRedSoft
                              .withValues(alpha: portalT > 0.5 ? 1.0 : 0.2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _typewriterDone ? 1.0 : 0.0,
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submit(),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Personen, Firmen, Ereignisse',
                hintStyle: const TextStyle(color: Colors.white60, fontSize: 16),
                filled: true,
                fillColor: const Color(0xE615161A),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  tooltip: 'Suchen',
                  icon: Icon(
                    Icons.arrow_forward_rounded,
                    color: context.wb.palette(WBWorld.materie).primary,
                  ),
                  onPressed: () => _submit(),
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _typewriterDone ? 1.0 : 0.0,
            child: Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                value: _nurVerborgenes,
                onChanged: (v) => setState(() => _nurVerborgenes = v),
                title: const Text('Nur Verborgenes',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: const Text(
                    'Archive und Datenbanken, die Suchmaschinen kaum zeigen',
                    style: TextStyle(color: Colors.white60, fontSize: 14)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 600),
            opacity: _typewriterDone ? 1.0 : 0.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_history.isNotEmpty) ...[
                  _topics('Zuletzt gesucht', _history),
                  const SizedBox(height: 24),
                ],
                _topics('Vorschläge', _suggestions),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topics(String title, List<String> topics) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
          Wrap(
            spacing: 18,
            children: [
              for (final t in topics)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => _submit(t),
                  child: Text(
                    t,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
            ],
          ),
        ],
      );
}
