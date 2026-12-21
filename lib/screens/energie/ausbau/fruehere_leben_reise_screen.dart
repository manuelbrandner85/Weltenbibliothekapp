// Plays a guided journey: speaks each step, waits in silence, offers the
// choices and brings the listener back gently at any time.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/einschlafreisen_stimme.dart';
import '../../../services/energie/fruehere_leben_reise.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

enum _Stand { vorher, laeuft, pause, nachher }

/// Pops with the choices made on the way once the journey is over and
/// somebody wants to write down what they saw.
class ReiseScreen extends StatefulWidget {
  const ReiseScreen({
    super.key,
    required this.reise,
    required this.aufschreiben,
    this.stimme,
    this.start,
  });

  final Reise reise;

  /// Text of the button after the journey.
  final String aufschreiben;

  /// Only for tests and pictures.
  final RuheStimme? stimme;

  /// Step to show at once, without sound. Only for tests and pictures.
  final String? start;

  @override
  State<ReiseScreen> createState() => _ReiseScreenState();
}

class _ReiseScreenState extends State<ReiseScreen> {
  late final RuheStimme _stimme = widget.stimme ?? RuheStimme();
  late ReiseLauf _lauf = ReiseLauf(widget.reise, ab: widget.start);
  late WBSound _klang = widget.reise.klang;
  late _Stand _stand = widget.start == null ? _Stand.vorher : _Stand.pause;
  bool _ohneStimme = false;
  Timer? _warte;

  /// Counts up whenever what is being read is no longer wanted.
  int _runde = 0;

  @override
  void dispose() {
    _runde++;
    _warte?.cancel();
    _stimme.dispose();
    super.dispose();
  }

  Future<void> _spieleKlang() async {
    final ok = await _stimme.klang(_klang, laut: 0.35);
    if (!ok && mounted) {
      sagKurz(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  void _los() {
    setState(() => _stand = _Stand.laeuft);
    _stimme.wach();
    unawaited(_spieleKlang());
    unawaited(_laufe());
  }

  void _still() {
    _runde++;
    _warte?.cancel();
    _stimme.ruhe();
  }

  void _halt() {
    _still();
    setState(() => _stand = _Stand.pause);
  }

  /// Changes the step and reads the new one. With [los] also out of a pause.
  void _springe(VoidCallback tun, {bool los = false}) {
    _runde++;
    _warte?.cancel();
    _stimme.schweig();
    setState(tun);
    if (_lauf.fertig) {
      _beendet();
    } else if (_stand == _Stand.laeuft) {
      unawaited(_laufe());
    } else if (los) {
      _los();
    }
  }

  Future<void> _stille(int sekunden) {
    final c = Completer<void>();
    _warte?.cancel();
    _warte = Timer(Duration(seconds: sekunden), c.complete);
    return c.future;
  }

  Future<void> _laufe() async {
    final runde = ++_runde;
    while (mounted && runde == _runde) {
      final s = _lauf.jetzt;
      final ende = await _stimme.lies(s.text);
      if (!mounted || runde != _runde) return;
      if (ende == LeseEnde.keineStimme) {
        if (!_ohneStimme) setState(() => _ohneStimme = true);
        await _stille(leseSekunden(s.text));
        if (!mounted || runde != _runde) return;
      }
      if (_lauf.wartet) return;
      await _stille(s.pause);
      if (!mounted || runde != _runde) return;
      setState(_lauf.weiter);
      if (_lauf.fertig) {
        _beendet();
        return;
      }
    }
  }

  void _beendet() {
    _still();
    unawaited(_stimme.gong());
    setState(() => _stand = _Stand.nachher);
  }

  Future<void> _fragEnde() async {
    final lief = _stand == _Stand.laeuft;
    if (lief) _halt();
    final wahl = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reise verlassen?'),
        content: const Text('Du kannst dich in etwa zwei Minuten sanft '
            'zurückführen lassen oder gleich aufhören.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, 'ende'),
              child: const Text('Gleich aufhören')),
          if (!_lauf.aufRueckweg)
            TextButton(
                onPressed: () => Navigator.pop(c, 'sanft'),
                child: const Text('Sanft zurück')),
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Weiter reisen')),
        ],
      ),
    );
    if (!mounted) return;
    if (wahl == 'ende') {
      setState(() => _stand = _Stand.nachher);
      return;
    }
    if (wahl == 'sanft') _lauf.sanftZurueck();
    if (wahl == 'sanft' || lief) _los();
  }

  @override
  Widget build(BuildContext context) {
    final unterwegs = _stand == _Stand.laeuft || _stand == _Stand.pause;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: PopScope<Object?>(
        canPop: !unterwegs,
        onPopInvokedWithResult: (weg, _) {
          if (!weg) unawaited(_fragEnde());
        },
        child: WBSubPage(
          world: WBWorld.energie,
          title: widget.reise.titel,
          children: [
            KopfFoto(widget.reise.bild, widget.reise.bildText,
                verhaeltnis: unterwegs ? 2 : 1.6),
            const SizedBox(height: 16),
            ...switch (_stand) {
              _Stand.vorher => _vorher(),
              _Stand.nachher => _nachher(),
              _Stand.laeuft || _Stand.pause => _unterwegs(),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _vorher() => [
        Text(widget.reise.kurz, style: geburtText),
        const SizedBox(height: 10),
        Text(
            'Etwa ${widget.reise.minuten} Minuten. An manchen Stellen wählst '
            'du selbst, wohin es geht. Dort wartet die Reise auf dich.',
            style: geburtKlein),
        const WissenTitel('Mach es dir bequem'),
        const Text(
            'Leg dich hin oder setz dich so, dass dein Kopf gestützt ist. '
            'Schalte Anrufe stumm. Alles, was du siehst oder nicht siehst, '
            'ist in Ordnung. Du kannst jederzeit zurück: „Sanft zurück“ steht '
            'die ganze Zeit auf dem Bildschirm.',
            style: geburtText),
        const SizedBox(height: 10),
        const Text(
            'Bitte nicht beim Autofahren hören. Wenn du gerade in einer '
            'seelischen Krise bist oder schon Psychosen hattest, mach so eine '
            'Reise nur mit fachlicher Begleitung.',
            style: geburtKlein),
        const SizedBox(height: 16),
        WBSoundPicker(
          world: WBWorld.energie,
          selected: _klang,
          onSelected: (k) => setState(() => _klang = k),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          style: teilKnopf,
          onPressed: _los,
          icon: const Icon(Icons.play_arrow_rounded, size: 22),
          label: const Text('Reise beginnen'),
        ),
        const SizedBox(height: 10),
        const Text(
            'Gesprochen von einer KI-Stimme. Der Text steht immer dabei.',
            style: geburtKlein),
      ];

  List<Widget> _unterwegs() {
    final s = _lauf.jetzt;
    final ruhig = MediaQuery.disableAnimationsOf(context);
    final laeuft = _stand == _Stand.laeuft;
    return [
      AnimatedSwitcher(
        duration: Duration(milliseconds: ruhig ? 0 : 500),
        child: Align(
          key: ValueKey(s.id),
          alignment: Alignment.centerLeft,
          child: Text(s.text,
              style: const TextStyle(
                  color: Color(0xFFF3ECE0), fontSize: 18, height: 1.6)),
        ),
      ),
      if (s.wahl.isNotEmpty) const SizedBox(height: 18),
      for (final w in s.wahl)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: teilRahmen,
              onPressed: () => _springe(() => _lauf.waehle(w), los: true),
              child: Text(w.text, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ),
      const SizedBox(height: 18),
      Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          IconButton(
            tooltip: 'Letzten Schritt noch einmal hören',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _lauf.kannZurueck
                ? () => _springe(_lauf.schrittZurueck)
                : null,
            icon: const Icon(Icons.replay_rounded),
          ),
          FilledButton.icon(
            style: teilKnopf,
            onPressed: laeuft ? _halt : _los,
            icon: Icon(laeuft ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 22),
            label: Text(laeuft ? 'Pause' : 'Weiter'),
          ),
          IconButton(
            tooltip: 'Nächster Schritt',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _lauf.wartet ? null : () => _springe(_lauf.weiter),
            icon: const Icon(Icons.skip_next),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        children: [
          if (!_lauf.aufRueckweg)
            TextButton(
              style: teilLeise,
              onPressed: () => _springe(_lauf.sanftZurueck, los: true),
              child: const Text('Sanft zurück'),
            ),
          TextButton(
            style: teilLeise,
            onPressed: () {
              _still();
              setState(() => _stand = _Stand.nachher);
            },
            child: const Text('Sofort beenden'),
          ),
        ],
      ),
      if (_ohneStimme) ...[
        const SizedBox(height: 10),
        const OffenHinweis('Auf diesem Gerät gibt es keine Vorlesestimme. Die '
            'Texte wechseln von selbst, du kannst sie mitlesen.'),
      ],
    ];
  }

  List<Widget> _nachher() => [
        const Text('Du bist wieder da', style: teilTitel),
        const SizedBox(height: 8),
        const Text(
            'Bewege Hände und Füße. Schau dich im Zimmer um und nenne leise '
            'drei Dinge, die du siehst. Trink einen Schluck Wasser und steh '
            'langsam auf.',
            style: geburtText),
        if (_lauf.gewaehlt.isNotEmpty) ...[
          const WissenTitel('Dein Weg'),
          for (final w in _lauf.gewaehlt)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(w, style: geburtText),
            ),
        ],
        const SizedBox(height: 18),
        Wrap(spacing: 12, runSpacing: 8, children: [
          FilledButton(
            style: teilKnopf,
            onPressed: () =>
                Navigator.pop(context, List<String>.of(_lauf.gewaehlt)),
            child: Text(widget.aufschreiben),
          ),
          TextButton(
            style: teilLeise,
            onPressed: () => setState(() {
              _lauf = ReiseLauf(widget.reise);
              _stand = _Stand.vorher;
            }),
            child: const Text('Noch einmal von vorn'),
          ),
        ]),
      ];
}
