// Guided session with a picture, breath and counting for every step. Used by
// Reiki, Qigong, the pressure points and the incense ritual. The clock, the
// gong and the voice are the ones of all other practices (PracticeAudio).

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/practice_audio.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_bild_kachel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../jahreslauf/jahreslauf_teile.dart';

class SitzungsSchritt {
  const SitzungsSchritt({
    required this.titel,
    required this.text,
    required this.sekunden,
    this.bild,
    this.bildText,
    this.bildSeiten = 832 / 1216,
    this.ein = 0,
    this.aus = 0,
  });

  final String titel;
  final String text;
  final int sekunden;

  /// Path below pages_extra/, and what the picture shows.
  final String? bild;
  final String? bildText;

  /// Height of the picture divided by its width.
  final double bildSeiten;

  /// Seconds to breathe in and out. 0 means: breathe as you like.
  final int ein;
  final int aus;

  bool get mitAtem => ein > 0 && aus > 0;

  /// Rounds that fit into this step.
  int get runden => mitAtem ? sekunden ~/ (ein + aus) : 0;

  /// The running round (from 1) and if it is time to breathe in.
  (int, bool) takt(int vergangen) {
    final lang = ein + aus;
    final runde = (vergangen ~/ lang + 1).clamp(1, runden < 1 ? 1 : runden);
    return (runde, vergangen % lang < ein);
  }
}

int sitzungsSekunden(List<SitzungsSchritt> schritte) =>
    schritte.fold(0, (s, e) => s + e.sekunden);

/// Picture across the whole width, calm surface without internet.
class UebungsBild extends StatelessWidget {
  const UebungsBild(
    this.datei, {
    super.key,
    required this.label,
    this.seiten = 832 / 1216,
  });
  final String datei;
  final String label;

  /// Height divided by width.
  final double seiten;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) {
          final hoehe = (c.maxWidth * seiten).clamp(120, 420).toDouble();
          // A tall photo gets narrower, so nothing of the posture is cut off.
          final breite = seiten > 1 ? hoehe / seiten : c.maxWidth;
          return Center(
            child: WBBildKachel(
              datei,
              breite: breite,
              hoehe: hoehe,
              radius: 16,
              label: label,
            ),
          );
        },
      );
}

class GefuehrteSitzungScreen extends StatefulWidget {
  const GefuehrteSitzungScreen({
    super.key,
    required this.titel,
    required this.schritte,
    required this.abschluss,
    required this.vorher,
    this.klang = WBSound.stille,
    this.onFertig,
    this.vorschau,
  });

  final String titel;
  final List<SitzungsSchritt> schritte;

  /// Opens this step paused, for previews.
  final int? vorschau;

  /// Text before the start.
  final String vorher;

  /// Shown after the last step.
  final Widget abschluss;
  final WBSound klang;

  /// Gets the seconds that were really practised, without pauses and without
  /// skipped time.
  final Future<void> Function(int sekunden)? onFertig;

  @override
  State<GefuehrteSitzungScreen> createState() => _GefuehrteSitzungScreenState();
}

class _GefuehrteSitzungScreenState extends State<GefuehrteSitzungScreen> {
  final PracticeAudio _audio = PracticeAudio();
  late WBSound _klang = widget.klang;
  Timer? _takt;
  Timer? _ersteWorte;
  PracticeClock? _uhr;
  int _nr = 0;
  int _geuebt = 0;
  bool _laut = true;
  bool _gong = true;
  bool _fertig = false;

  @override
  void initState() {
    super.initState();
    final nr = widget.vorschau;
    if (nr == null) return;
    _nr = nr;
    _uhr = PracticeClock(Duration(seconds: widget.schritte[nr].sekunden));
  }

  @override
  void dispose() {
    _takt?.cancel();
    _ersteWorte?.cancel();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _brauchtNetz(Future<bool> klang) async {
    if (!await klang && mounted) {
      WBToast.error(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  void _start() {
    _geuebt = 0;
    _audio.begin();
    unawaited(_audio.loop(_klang));
    _gehe(0);
  }

  void _gehe(int nr) {
    _ersteWorte?.cancel();
    final alt = _uhr;
    if (alt != null) _geuebt += alt.elapsed();
    if (nr >= widget.schritte.length) {
      _takt?.cancel();
      unawaited(_audio.finish());
      setState(() {
        _uhr = null;
        _fertig = true;
      });
      final melde = widget.onFertig;
      if (melde != null) unawaited(melde(_geuebt));
      return;
    }
    final laeuft = alt?.running ?? true;
    final uhr = PracticeClock(Duration(seconds: widget.schritte[nr].sekunden));
    if (laeuft) uhr.start();
    setState(() {
      _fertig = false;
      _nr = nr;
      _uhr = uhr;
    });
    if (!laeuft) return;
    _ticke();
    _audio.silenceVoice();
    if (_gong || nr == 0) {
      unawaited(_brauchtNetz(_audio.strike()));
      // The gong first, then the voice.
      _ersteWorte = Timer(const Duration(seconds: 3), _sprich);
    } else {
      unawaited(_sprich());
    }
  }

  void _ticke() {
    _takt?.cancel();
    _takt = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_uhr!.secondsLeft() == 0) {
        _gehe(_nr + 1);
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _sprich() async {
    if (!_laut) return;
    final s = widget.schritte[_nr];
    final ok = await _audio.speak('${s.titel}. ${s.text}');
    if (ok || !mounted) return;
    setState(() => _laut = false);
    WBToast.info(context, 'Auf diesem Gerät gibt es keine Vorlesestimme.');
  }

  void _pause() {
    _takt?.cancel();
    _ersteWorte?.cancel();
    _audio.hush();
    setState(() => _uhr!.pause());
  }

  void _weiter() {
    _audio.begin();
    unawaited(_audio.loop(_klang));
    // Moved on during the pause: this step was not announced yet.
    final neu = _uhr!.elapsed() == 0;
    setState(() => _uhr!.start());
    _ticke();
    if (neu) unawaited(_sprich());
  }

  void _waehle(WBSound klang) {
    setState(() => _klang = klang);
    if (_uhr?.running ?? false) unawaited(_brauchtNetz(_audio.loop(klang)));
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: widget.titel,
        children: [
          if (_uhr != null) ..._uebung() else ..._ruhe(),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Anleitung vorlesen', style: jlText),
            value: _laut,
            onChanged: (an) {
              setState(() => _laut = an);
              if (!an) {
                _audio.silenceVoice();
              } else if (_uhr?.running ?? false) {
                unawaited(_sprich());
              }
            },
          ),
          if (widget.schritte.length > 1)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Gong bei jedem Wechsel', style: jlText),
              value: _gong,
              onChanged: (an) => setState(() => _gong = an),
            ),
          const SizedBox(height: 8),
          WBSoundPicker(
            world: WBWorld.energie,
            selected: _klang,
            onSelected: _waehle,
          ),
        ],
      );

  List<Widget> _ruhe() {
    final schritte = widget.schritte;
    final minuten = (sitzungsSekunden(schritte) / 60).ceil();
    return [
      if (!_fertig && schritte.first.bild != null) ...[
        UebungsBild(schritte.first.bild!,
            seiten: schritte.first.bildSeiten,
            label: schritte.first.bildText ?? schritte.first.titel),
        const SizedBox(height: 16),
      ],
      Text(
        _fertig
            ? 'Geschafft. Lass es kurz nachwirken.'
            : minuten == 1
                ? '1 Minute'
                : '$minuten Minuten',
        style: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      if (_fertig) widget.abschluss else Text(widget.vorher, style: jlText),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: jlGold,
              foregroundColor: Colors.black,
              minimumSize: const Size(0, 48)),
          onPressed: _start,
          child: Text(_fertig ? 'Noch einmal' : 'Starten'),
        ),
      ),
    ];
  }

  List<Widget> _uebung() {
    final schritte = widget.schritte;
    final s = schritte[_nr];
    final uhr = _uhr!;
    final laeuft = uhr.running;
    final gesamt = sitzungsSekunden(schritte);
    final davor = sitzungsSekunden(schritte.sublist(0, _nr));
    final (runde, ein) =
        s.mitAtem ? s.takt(uhr.elapsed()) : (0, false);
    return [
      if (s.bild != null) ...[
        UebungsBild(s.bild!,
            seiten: s.bildSeiten, label: s.bildText ?? s.titel),
        const SizedBox(height: 16),
      ],
      Text(s.titel,
          style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text(s.text, style: jlText),
      if (s.mitAtem) ...[
        const SizedBox(height: 12),
        Text(
          laeuft ? (ein ? 'Einatmen' : 'Ausatmen') : 'Pause',
          style: const TextStyle(
              color: jlGold, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Text('Runde $runde von ${s.runden}', style: jlSub),
      ],
      const SizedBox(height: 16),
      LinearProgressIndicator(
        value: gesamt == 0 ? 0 : (davor + uhr.elapsed()) / gesamt,
        color: jlGold,
        backgroundColor: Colors.white12,
      ),
      const SizedBox(height: 8),
      Text(
        schritte.length == 1
            ? 'Noch ${clockText(uhr.secondsLeft())}'
            : 'Schritt ${_nr + 1} von ${schritte.length}, '
                'noch ${clockText(uhr.secondsLeft())}',
        style: jlSub,
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48)),
              onPressed: laeuft ? _pause : _weiter,
              child: Text(laeuft ? 'Pause' : 'Fortsetzen'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: jlGold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(0, 48)),
              onPressed: () => _gehe(_nr + 1),
              child:
                  Text(_nr == schritte.length - 1 ? 'Abschließen' : 'Weiter'),
            ),
          ),
        ],
      ),
      if (_nr > 0)
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: Colors.white70, minimumSize: const Size(0, 48)),
          onPressed: () => _gehe(_nr - 1),
          child: const Text('Einen Schritt zurück'),
        ),
    ];
  }
}

/// Small question with a few answers, one of them chosen.
class UebungsWahl<T> extends StatelessWidget {
  const UebungsWahl({
    super.key,
    required this.frage,
    required this.antworten,
    required this.gewaehlt,
    required this.onWahl,
  });

  final String frage;
  final Map<T, String> antworten;
  final T gewaehlt;
  final ValueChanged<T> onWahl;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(frage,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final e in antworten.entries)
                  ChoiceChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    showCheckmark: false,
                    selectedColor: jlGold,
                    backgroundColor: const Color(0xFF1A1B1F),
                    side: BorderSide(
                        color: e.key == gewaehlt ? jlGold : Colors.white24),
                    label: Text(e.value,
                        style: TextStyle(
                            fontSize: 15,
                            color: e.key == gewaehlt
                                ? Colors.black
                                : Colors.white)),
                    selected: e.key == gewaehlt,
                    onSelected: (_) => onWahl(e.key),
                  ),
              ],
            ),
          ],
        ),
      );
}

/// Full-width gold button of these pages.
class UebungsKnopf extends StatelessWidget {
  const UebungsKnopf(this.text, {super.key, required this.onTap, this.icon});
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: jlGold,
              foregroundColor: Colors.black,
              disabledBackgroundColor: Colors.white12,
              disabledForegroundColor: Colors.white54,
              minimumSize: const Size(0, 50)),
          onPressed: onTap,
          icon: Icon(icon ?? Icons.play_arrow_rounded, size: 22),
          label: Text(text),
        ),
      );
}

const uebungFett = TextStyle(
    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);
