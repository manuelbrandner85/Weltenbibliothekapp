// Read along: the recording plays, the transcript follows it, and a tap on
// a line jumps to that moment.

import 'dart:async';

import 'package:video_player/video_player.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_raum.dart';

class TresorMitlesenScreen extends StatefulWidget {
  const TresorMitlesenScreen(this.akte,
      {super.key, this.abspielen = true, this.startSekunde = 0});
  final TresorAkte akte;

  /// Off in preview pictures: no player, the transcript at [startSekunde].
  final bool abspielen;
  final double startSekunde;

  @override
  State<TresorMitlesenScreen> createState() => _TresorMitlesenScreenState();
}

class _TresorMitlesenScreenState extends State<TresorMitlesenScreen> {
  VideoPlayerController? _player;
  String? _fehler;
  late double _sekunde = widget.startSekunde;
  int _aktuell = -1;
  bool _folgen = true;

  /// The text shows in German; the original only when asked for.
  bool _original = false;
  final _keys = <int, GlobalKey>{};

  List<TresorAbschnitt> get _teile => widget.akte.transkript;
  bool get _hatDeutsch => _teile.any((t) => t.deutsch.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _aktuell = tresorAbschnittBei(_teile, _sekunde);
    final url = widget.akte.medienUrl;
    if (widget.abspielen && url != null) unawaited(_starten(url));
  }

  Future<void> _starten(String url) async {
    final p = VideoPlayerController.networkUrl(Uri.parse(url));
    _player = p;
    try {
      await p.initialize();
      p.addListener(_zeit);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        setState(() => _fehler =
            'Die Aufnahme lädt gerade nicht. Bitte prüfe dein Internet.');
      }
    }
  }

  void _zeit() {
    final p = _player;
    if (p == null || !mounted) return;
    final s = p.value.position.inMilliseconds / 1000;
    final i = tresorAbschnittBei(_teile, s);
    if (i != _aktuell) {
      setState(() {
        _sekunde = s;
        _aktuell = i;
      });
      if (_folgen) _zeigeZeile(i);
    } else if ((s - _sekunde).abs() > 0.9) {
      setState(() => _sekunde = s);
    }
  }

  void _zeigeZeile(int i) {
    final c = _keys[i]?.currentContext;
    if (c == null) return;
    unawaited(Scrollable.ensureVisible(c,
        alignment: 0.3, duration: const Duration(milliseconds: 300)));
  }

  Future<void> _springe(int i) async {
    final p = _player;
    setState(() {
      _aktuell = i;
      _sekunde = _teile[i].sekunde;
      _folgen = true;
    });
    if (p != null && p.value.isInitialized) {
      await p
          .seekTo(Duration(milliseconds: (_teile[i].sekunde * 1000).round()));
      if (!p.value.isPlaying) await p.play();
    }
  }

  @override
  void dispose() {
    _player?.removeListener(_zeit);
    unawaited(_player?.dispose());
    super.dispose();
  }

  void _sprache(bool original) {
    if (original == _original) return;
    setState(() => _original = original);
    // Lines change their height, so bring the current one back into view.
    if (_folgen && _aktuell > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _zeigeZeile(_aktuell);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.akte;
    final sprache = tresorSprachen[e.sprache] ?? e.sprache;
    return WBSubPage(
      world: WBWorld.materie,
      title: _teile.isEmpty ? 'Aufnahme' : 'Abspielen und mitlesen',
      grund: tresorGrund,
      children: [
        Text(e.titel, style: verborgenName.copyWith(fontSize: 20)),
        const SizedBox(height: 4),
        Text(e.herkunft, style: verborgenSub),
        const SizedBox(height: 12),
        _spieler(),
        const SizedBox(height: 10),
        if (_teile.isEmpty && e.kurz.isNotEmpty)
          Text(e.kurz, style: verborgenText),
        if (_hatDeutsch) ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            ChoiceChip(
              label: const Text('Deutsch'),
              selected: !_original,
              onSelected: (_) => _sprache(false),
            ),
            ChoiceChip(
              label: Text('Original ($sprache)'),
              selected: _original,
              onSelected: (_) => _sprache(true),
            ),
          ]),
          const SizedBox(height: 8),
        ],
        if (_teile.isNotEmpty)
          Row(children: [
            Expanded(
              child: Text(
                  _hatDeutsch && !_original
                      ? 'Eigene deutsche Übersetzung, gesprochen wird $sprache. '
                          'Tippe auf eine Zeile, um dorthin zu springen.'
                      : 'Text der Aufnahme auf $sprache. '
                          'Tippe auf eine Zeile, um dorthin zu springen.',
                  style: verborgenSub),
            ),
            IconButton(
              tooltip: _folgen
                  ? 'Text nicht mehr mitlaufen lassen'
                  : 'Text mitlaufen lassen',
              onPressed: () => setState(() => _folgen = !_folgen),
              icon: Icon(_folgen ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: _folgen ? verborgenGold : Colors.white54),
            ),
          ]),
        const SizedBox(height: 6),
        for (var i = 0; i < _teile.length; i++) _zeile(i),
        const SizedBox(height: 16),
        if (e.quellen.isNotEmpty)
          for (final q in e.quellen)
            VerborgenZeile(
              titel: q.titel,
              satz: Uri.tryParse(q.url)?.host ?? '',
              draussen: true,
              onTap: () => oeffneQuelle(context, q.url),
            ),
      ],
    );
  }

  Widget _zeile(int i) {
    final t = _teile[i];
    final an = i == _aktuell;
    final text = t.anzeige(original: _original);
    return Semantics(
      key: _keys.putIfAbsent(i, GlobalKey.new),
      button: true,
      label: 'Bei ${tresorZeitText(t.sekunde)}: $text',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => unawaited(_springe(i)),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            color: an ? const Color(0x26EBBE3A) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border(
                left: BorderSide(
                    color: an ? verborgenGold : Colors.transparent, width: 3)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 48,
              child: Text(tresorZeitText(t.sekunde),
                  style: verborgenSub.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: an ? verborgenGold : null)),
            ),
            Expanded(
              child: Text(text,
                  style: verborgenText.copyWith(
                      color: an ? Colors.white : const Color(0xFFCFCBD3),
                      fontWeight: an ? FontWeight.w600 : FontWeight.w400)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _spieler() {
    final p = _player;
    final bereit = p != null && p.value.isInitialized;
    final dauer = bereit ? p.value.duration.inMilliseconds / 1000 : 0.0;
    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio:
              bereit && p.value.aspectRatio > 0 ? p.value.aspectRatio : 16 / 9,
          child: Container(
            color: Colors.black,
            child: bereit
                ? VideoPlayer(p)
                : Center(
                    child: _fehler != null
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(_fehler!,
                                style: verborgenText,
                                textAlign: TextAlign.center),
                          )
                        : widget.abspielen
                            ? const CircularProgressIndicator()
                            : const Icon(Icons.play_circle_outline_rounded,
                                size: 64, color: Colors.white70),
                  ),
          ),
        ),
      ),
      Row(children: [
        IconButton(
          tooltip: bereit && p.value.isPlaying ? 'Pause' : 'Abspielen',
          onPressed: !bereit
              ? null
              : () => setState(() {
                    if (p.value.isPlaying) {
                      unawaited(p.pause());
                    } else {
                      unawaited(p.play());
                    }
                  }),
          icon: Icon(bereit && p.value.isPlaying
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded),
        ),
        Text(tresorZeitText(_sekunde), style: verborgenSub),
        Expanded(
          child: Slider(
            value: dauer <= 0 ? 0 : _sekunde.clamp(0, dauer).toDouble(),
            max: dauer <= 0 ? 1 : dauer,
            onChanged: !bereit
                ? null
                : (v) {
                    setState(() => _sekunde = v);
                    unawaited(
                        p.seekTo(Duration(milliseconds: (v * 1000).round())));
                  },
          ),
        ),
        Text(dauer <= 0 ? '' : tresorZeitText(dauer), style: verborgenSub),
      ]),
    ]);
  }
}
