// Read along: the recording plays, the transcript follows it word by word,
// and a tap on a line or on the tape's level bars jumps to that moment.

import 'dart:async';

import 'package:video_player/video_player.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_hoeren.dart';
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

  /// Word of the current line being spoken, estimated; -1 for none.
  int _wort = -1;
  List<double> _pegel = const [];
  double _pegelDauer = -1;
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
    _wort = _wortBei(_aktuell, _sekunde);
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

  /// Length of the tape: from the player, or estimated from the text.
  double get _dauer {
    final p = _player;
    if (p != null &&
        p.value.isInitialized &&
        p.value.duration > Duration.zero) {
      return p.value.duration.inMilliseconds / 1000;
    }
    return tresorDauerSchaetzung(_teile);
  }

  int _wortBei(int i, double s) => i < 0
      ? -1
      : tresorWortBei(_teile[i].anzeige(original: _original), _teile[i].sekunde,
          tresorAbschnittEnde(_teile, i, _dauer), s);

  void _zeit() {
    final p = _player;
    if (p == null || !mounted) return;
    final s = p.value.position.inMilliseconds / 1000;
    final i = tresorAbschnittBei(_teile, s);
    final w = _wortBei(i, s);
    if (i != _aktuell) {
      setState(() {
        _sekunde = s;
        _aktuell = i;
        _wort = w;
      });
      if (_folgen) _zeigeZeile(i);
    } else if (w != _wort || (s - _sekunde).abs() > 0.25) {
      setState(() {
        _sekunde = s;
        _wort = w;
      });
    }
  }

  /// Jumps to [s] seconds, from the level bars.
  void _springeZu(double s) {
    final p = _player;
    final i = tresorAbschnittBei(_teile, s);
    setState(() {
      _sekunde = s;
      _aktuell = i;
      _wort = _wortBei(i, s);
      _folgen = true;
    });
    if (i >= 0) _zeigeZeile(i);
    if (p != null && p.value.isInitialized) {
      unawaited(p.seekTo(Duration(milliseconds: (s * 1000).round())));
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
      _wort = 0;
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
    setState(() {
      _original = original;
      _wort = _wortBei(_aktuell, _sekunde);
    });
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
    final abschrift = tresorAbschriftZeile(e.abschriftSprache, e.sprache);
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
                          'Tippe auf eine Zeile oder auf das Tonband, um '
                          'dorthin zu springen.'
                      : '$abschrift. '
                          'Tippe auf eine Zeile oder auf das Tonband, um '
                          'dorthin zu springen. Das hervorgehobene Wort ist '
                          'nach der Zeit geschätzt.',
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
        if (e.abschriftHinweis.trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('Hinweis zur Abschrift: ${e.abschriftHinweis.trim()}',
              style: verborgenSub.copyWith(fontStyle: FontStyle.italic)),
        ],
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
            Expanded(child: _text(text, an)),
          ]),
        ),
      ),
    );
  }

  Widget _text(String text, bool an) {
    final stil = verborgenText.copyWith(
        color: an ? Colors.white : const Color(0xFFCFCBD3),
        fontWeight: an ? FontWeight.w600 : FontWeight.w400);
    final stellen = tresorWortStellen(text);
    if (!an || _wort < 0 || _wort >= stellen.length) {
      return Text(text, style: stil);
    }
    final (von, bis) = stellen[_wort];
    return Text.rich(
        TextSpan(children: [
          TextSpan(text: text.substring(0, von)),
          TextSpan(
              text: text.substring(von, bis),
              style: const TextStyle(
                  color: Color(0xFF1A140D), backgroundColor: verborgenGold)),
          TextSpan(text: text.substring(bis)),
        ]),
        style: stil);
  }

  /// The tape's level bars; computed from the transcript, see [tresorPegel].
  Widget _band(bool bereit) {
    final dauer = _dauer;
    if (dauer != _pegelDauer) {
      _pegelDauer = dauer;
      _pegel = tresorPegel(_teile, dauer, 64);
    }
    return TresorWellenform(
      pegel: _pegel,
      anteil: dauer <= 0 ? 0 : (_sekunde / dauer).clamp(0.0, 1.0).toDouble(),
      dauer: dauer,
      onSprung:
          bereit || !widget.abspielen ? (a) => _springeZu(a * dauer) : null,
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
        if (_teile.isNotEmpty)
          Expanded(child: _band(bereit))
        else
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
        Text(
            dauer <= 0
                ? (_teile.isEmpty ? '' : tresorZeitText(_dauer))
                : tresorZeitText(dauer),
            style: verborgenSub),
      ]),
    ]);
  }
}

/// Level bars of a tape: played part in gold, the rest grey. Tap or drag
/// to jump; works as a slider for screen readers too.
class TresorWellenform extends StatelessWidget {
  const TresorWellenform(
      {super.key,
      required this.pegel,
      required this.anteil,
      required this.dauer,
      this.onSprung});
  final List<double> pegel;
  final double anteil;
  final double dauer;
  final ValueChanged<double>? onSprung;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        void setze(Offset p) =>
            onSprung?.call((p.dx / c.maxWidth).clamp(0.0, 1.0).toDouble());
        final schritt = dauer <= 0 ? 0.05 : (10 / dauer).clamp(0.01, 0.5);
        return Semantics(
          slider: true,
          label: 'Tonband',
          value: tresorZeitText(anteil * dauer),
          increasedValue:
              tresorZeitText((anteil + schritt).clamp(0.0, 1.0) * dauer),
          decreasedValue:
              tresorZeitText((anteil - schritt).clamp(0.0, 1.0) * dauer),
          onIncrease: onSprung == null
              ? null
              : () => onSprung!((anteil + schritt).clamp(0.0, 1.0).toDouble()),
          onDecrease: onSprung == null
              ? null
              : () => onSprung!((anteil - schritt).clamp(0.0, 1.0).toDouble()),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: onSprung == null ? null : (d) => setze(d.localPosition),
            onHorizontalDragUpdate:
                onSprung == null ? null : (d) => setze(d.localPosition),
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: CustomPaint(painter: _Band(pegel, anteil)),
            ),
          ),
        );
      });
}

class _Band extends CustomPainter {
  const _Band(this.pegel, this.anteil);
  final List<double> pegel;
  final double anteil;

  @override
  void paint(Canvas canvas, Size size) {
    if (pegel.isEmpty) return;
    final breite = size.width / pegel.length;
    final mitte = size.height / 2;
    final gold = Paint()..color = verborgenGold;
    final grau = Paint()..color = const Color(0x66FFFFFF);
    for (var i = 0; i < pegel.length; i++) {
      final h = (pegel[i] * (size.height - 6)).clamp(2.0, size.height);
      final x = i * breite + breite * 0.18;
      final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, mitte - h / 2, breite * 0.64, h),
          const Radius.circular(2));
      canvas.drawRRect(r, (i + 0.5) / pegel.length <= anteil ? gold : grau);
    }
    final kx = anteil * size.width;
    canvas.drawLine(
        Offset(kx, 0),
        Offset(kx, size.height),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_Band old) => old.anteil != anteil || old.pegel != pegel;
}
