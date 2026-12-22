// "Atem und Herz": slow breathing with the pulse before and after it.

import 'dart:async';

import 'package:flutter/services.dart';

import '../../../services/energie/herzatem_uebung.dart';
import '../../../services/practice_audio.dart';
import '../../../services/spirit_praxis.dart';
import '../../../widgets/spirit/atem_wegweiser.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../ursprung/tools/breathmaster_screen.dart';
import 'herzatem_puls_screen.dart';
import 'kraftort_heute_teile_screen.dart';

enum HerzatemSchritt { start, pulsVorher, atmen, pulsNachher, ergebnis }

class HerzatemScreen extends StatefulWidget {
  const HerzatemScreen({super.key, this.vorschau, this.verlauf});

  /// Step to open with, for preview pictures.
  final HerzatemSchritt? vorschau;

  /// History for preview pictures.
  final List<HerzatemEintrag>? verlauf;

  @override
  State<HerzatemScreen> createState() => _HerzatemScreenState();
}

class _HerzatemScreenState extends State<HerzatemScreen>
    with SingleTickerProviderStateMixin {
  static const _minuten = [3, 5, 10];

  final _audio = PracticeAudio();
  late final AnimationController _takt;
  HerzatemSchritt _schritt = HerzatemSchritt.start;
  int _dauer = 5;
  double _proMinute = 6;
  bool _laengerAus = false;
  bool _stimme = false;
  bool _vibration = true;
  WBSound _klang = WBSound.stille;

  PracticeClock? _uhr;
  Timer? _tickt;
  bool? _letztesEin;

  int? _vorher;
  int? _nachher;
  PulsArt? _artVorher;
  PulsArt? _artNachher;
  HerzatemEintrag? _fertig;
  List<HerzatemEintrag> _verlauf = [];

  double get _einTeil => _laengerAus ? 0.4 : 0.5;

  @override
  void initState() {
    super.initState();
    _takt =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    final v = widget.verlauf;
    if (v != null) {
      _verlauf = v;
    } else {
      unawaited(_laden());
    }
    final vorschau = widget.vorschau;
    if (vorschau == HerzatemSchritt.atmen) {
      _uhr = PracticeClock(Duration(minutes: _dauer));
      _schritt = HerzatemSchritt.atmen;
    } else if (vorschau == HerzatemSchritt.ergebnis) {
      _fertig = _verlauf.firstOrNull;
      if (_fertig != null) _schritt = HerzatemSchritt.ergebnis;
    } else if (vorschau != null) {
      _schritt = vorschau;
    }
  }

  Future<void> _laden() async {
    final v = await HerzatemSpeicher.laden();
    if (mounted) setState(() => _verlauf = v);
  }

  @override
  void dispose() {
    _tickt?.cancel();
    _takt.dispose();
    _audio.dispose();
    super.dispose();
  }

  // --- Breathing ---

  void _atmenStarten() {
    _letztesEin = null;
    final uhr = PracticeClock(Duration(minutes: _dauer))..start();
    _audio.begin();
    unawaited(_audio.loop(_klang));
    setState(() {
      _uhr = uhr;
      _schritt = HerzatemSchritt.atmen;
    });
    unawaited(_takt.repeat());
    _tickt?.cancel();
    _tickt = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  AtemStand _stand(PracticeClock uhr) {
    final weg = uhr.total - uhr.left();
    return atemStand(
        weg < Duration.zero ? Duration.zero : weg, _proMinute, _einTeil);
  }

  void _tick() {
    final uhr = _uhr;
    if (uhr == null || !uhr.running) return;
    if (uhr.left() <= Duration.zero) {
      _atmenFertig();
      return;
    }
    final ein = _stand(uhr).ein;
    if (ein == _letztesEin) return;
    _letztesEin = ein;
    if (_vibration) {
      unawaited(
          ein ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact());
    }
    if (_stimme) unawaited(_audio.speak(ein ? 'Ein' : 'Aus'));
  }

  void _atmenPause() {
    final uhr = _uhr;
    if (uhr == null) return;
    setState(() {
      if (uhr.running) {
        uhr.pause();
        _takt.stop();
        _audio.hush();
      } else {
        uhr.start();
        _audio.begin();
        unawaited(_audio.loop(_klang));
        unawaited(_takt.repeat());
        _tickt ??=
            Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
      }
    });
  }

  void _atmenFertig() {
    _tickt?.cancel();
    _tickt = null;
    _takt.stop();
    unawaited(_audio.finish());
    if (_vibration) unawaited(HapticFeedback.heavyImpact());
    final uhr = _uhr;
    if (uhr != null) {
      // Stopped early: only the minutes really breathed count.
      _geatmet = (uhr.elapsed() / 60).round().clamp(1, _dauer);
    }
    setState(() => _schritt = HerzatemSchritt.pulsNachher);
  }

  int _geatmet = 5;

  void _abbrechen() {
    _tickt?.cancel();
    _tickt = null;
    _takt.stop();
    _audio.hush();
    _zuruecksetzen();
  }

  void _zuruecksetzen() => setState(() {
        _uhr = null;
        _vorher = null;
        _nachher = null;
        _artVorher = null;
        _artNachher = null;
        _fertig = null;
        _schritt = HerzatemSchritt.start;
      });

  Future<void> _speichern() async {
    final e = HerzatemEintrag(
      zeit: DateTime.now(),
      minuten: _geatmet,
      proMinute: _proMinute,
      vorher: _vorher,
      nachher: _nachher,
      artVorher: _artVorher,
      artNachher: _artNachher,
    );
    setState(() {
      _fertig = e;
      _schritt = HerzatemSchritt.ergebnis;
    });
    final alle = await HerzatemSpeicher.dazu(e);
    if (_geatmet > 0) {
      await SpiritPraxis.eintragen(
          werkzeug: 'Atem und Herz', minuten: _geatmet);
    }
    if (mounted) setState(() => _verlauf = alle);
  }

  Future<void> _loeschen(HerzatemEintrag e) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: ausbauFlaeche,
        title: const Text('Eintrag löschen?'),
        content: const Text('Er ist dann weg und kommt nicht zurück.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true) return;
    final alle = await HerzatemSpeicher.weg(e);
    if (mounted) setState(() => _verlauf = alle);
  }

  // --- Pages ---

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _schritt == HerzatemSchritt.start ||
            _schritt == HerzatemSchritt.ergebnis,
        onPopInvokedWithResult: (weg, _) {
          if (!weg) _abbrechen();
        },
        child: AusbauSeite(
          key: ValueKey(_schritt),
          titel: 'Atem und Herz',
          children: switch (_schritt) {
            HerzatemSchritt.start => _start(),
            HerzatemSchritt.pulsVorher => _puls(
                'Dein Puls vorher',
                'Setz dich erst zwei Minuten ruhig hin, dann passt der '
                    'Vergleich.',
                'Ohne Puls weiter',
                (wert, art) {
                  _vorher = wert;
                  _artVorher = art;
                  _atmenStarten();
                },
              ),
            HerzatemSchritt.atmen => _atmen(),
            HerzatemSchritt.pulsNachher => _puls(
                'Dein Puls nachher',
                'Miss auf dieselbe Weise und in derselben Haltung wie vorhin.',
                'Ohne Puls abschließen',
                (wert, art) {
                  _nachher = wert;
                  _artNachher = art;
                  unawaited(_speichern());
                },
              ),
            HerzatemSchritt.ergebnis => _ergebnis(),
          },
        ),
      );

  List<Widget> _start() {
    final zug = 60 / _proMinute;
    return [
      const AusbauFoto('herzatem'),
      const SizedBox(height: 14),
      const AtemWegweiser(aktuell: 'Atem und Herz'),
      const SizedBox(height: 14),
      const Text(
          'Atme ein paar Minuten langsam und sieh, was dein Herz dazu sagt. '
          'Du misst deinen Puls vorher und nachher.',
          style: geburtText),
      const WissenTitel('So lange'),
      WBTabs(
        world: WBWorld.energie,
        labels: [for (final m in _minuten) '$m Minuten'],
        selected: _minuten.indexOf(_dauer),
        onSelected: (i) => setState(() => _dauer = _minuten[i]),
      ),
      const WissenTitel('So langsam'),
      Text(
          '${sekundenText(_proMinute)} Atemzüge in der Minute: '
          '${sekundenText(zug * _einTeil)} Sekunden ein, '
          '${sekundenText(zug * (1 - _einTeil))} Sekunden aus',
          style: geburtText),
      Slider(
        value: _proMinute,
        min: 4.5,
        max: 7.5,
        divisions: 6,
        activeColor: geburtAkzent,
        label: sekundenText(_proMinute),
        semanticFormatterCallback: (v) =>
            '${sekundenText(v)} Atemzüge in der Minute',
        onChanged: (v) => setState(() => _proMinute = v),
      ),
      _schalter('Länger ausatmen als einatmen', _laengerAus,
          (v) => setState(() => _laengerAus = v)),
      _schalter('Sanft vibrieren beim Wechsel', _vibration,
          (v) => setState(() => _vibration = v)),
      _schalter('Stimme sagt „Ein“ und „Aus“', _stimme,
          (v) => setState(() => _stimme = v)),
      const SizedBox(height: 6),
      WBSoundPicker(
        world: WBWorld.energie,
        selected: _klang,
        onSelected: (s) => setState(() => _klang = s),
      ),
      const SizedBox(height: 18),
      FilledButton(
        style: ausbauKnopf,
        onPressed: () => setState(() => _schritt = HerzatemSchritt.pulsVorher),
        child: const Text('Mit Puls beginnen'),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        style: ausbauLeise,
        onPressed: _atmenStarten,
        child: const Text('Nur atmen'),
      ),
      const AusbauHinweis(
          'Das ist eine Übung und ersetzt keinen Arzt. Wird dir schwindlig, '
          'atme einfach normal weiter. Bei einer Herz- oder Lungenkrankheit '
          'frag vorher deine Ärztin.'),
      const WissenTitel('Was dahintersteckt'),
      const Text(
          'In Florenz und Pavia sprachen 23 gesunde Menschen für eine Studie '
          'das Ave Maria auf Latein und ein Yoga-Mantra. Sechsmal in der '
          'Minute gesprochen, schwangen die Rhythmen von Herz und Blutdruck '
          'stärker und im selben Takt. Rosenkranz und Mantra führen also zum '
          'selben ruhigen Atem.',
          style: geburtText),
      const QuelleLink('Bernardi und Kollegen, BMJ 2001',
          'https://pubmed.ncbi.nlm.nih.gov/11751348/'),
      const SizedBox(height: 6),
      OutlinedButton.icon(
        style: ausbauLeise,
        icon: const Icon(Icons.air, size: 20),
        label: const Text('Mehr Atemrhythmen'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const BreathmasterScreen())),
      ),
      ..._verlaufTeil(),
    ];
  }

  Widget _schalter(String text, bool wert, ValueChanged<bool> neu) =>
      MergeSemantics(
        child: InkWell(
          onTap: () => neu(!wert),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                Expanded(child: Text(text, style: geburtText)),
                const SizedBox(width: 12),
                Switch(value: wert, onChanged: neu),
              ],
            ),
          ),
        ),
      );

  List<Widget> _puls(String titel, String hinweis, String ohne,
          void Function(int? wert, PulsArt? art) fertig) =>
      [
        Text(titel,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(hinweis, style: geburtText),
        const SizedBox(height: 14),
        HerzatemPulsMesser(audio: _audio, onFertig: fertig),
        const SizedBox(height: 10),
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: geburtAkzent, minimumSize: const Size(0, 48)),
          onPressed: () => fertig(null, null),
          child: Text(ohne),
        ),
      ];

  List<Widget> _atmen() {
    final uhr = _uhr!;
    final ruhig = MediaQuery.disableAnimationsOf(context);
    return [
      AnimatedBuilder(
        animation: _takt,
        builder: (context, _) {
          final s = _stand(uhr);
          final teil = 60 / _proMinute * (s.ein ? _einTeil : 1 - _einTeil);
          final rest = (teil * (1 - s.anteil)).ceil().clamp(1, 60);
          final wort = !uhr.running
              ? 'Pause'
              : s.ein
                  ? 'Einatmen'
                  : 'Ausatmen';
          return Column(
            children: [
              const SizedBox(height: 8),
              _AtemKreis(fuelle: ruhig ? 0.6 : s.fuelle),
              const SizedBox(height: 18),
              Text(wort,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w600)),
              ExcludeSemantics(
                child: Text('$rest',
                    style: const TextStyle(color: geburtAkzent, fontSize: 20)),
              ),
              const SizedBox(height: 18),
              LinearProgressIndicator(
                value: uhr.progress(),
                color: geburtAkzent,
                backgroundColor: Colors.white12,
              ),
              const SizedBox(height: 8),
              Text('Noch ${clockText(uhr.secondsLeft())}', style: geburtKlein),
            ],
          );
        },
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        style: ausbauKnopf,
        onPressed: _atmenPause,
        icon: Icon(uhr.running ? Icons.pause : Icons.play_arrow),
        label: Text(uhr.running ? 'Pause' : 'Weiter atmen'),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        style: ausbauLeise,
        onPressed: _atmenFertig,
        child: const Text('Früher aufhören'),
      ),
      const AusbauHinweis(
          'Atme durch die Nase, leise und ohne Druck. Es muss sich leicht '
          'anfühlen.',
          icon: Icons.air),
    ];
  }

  List<Widget> _ergebnis() {
    final e = _fertig!;
    final d = e.aenderung;
    return [
      const AusbauFoto('herzatem'),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _zahl('Vorher', e.vorher)),
        const SizedBox(width: 12),
        Expanded(child: _zahl('Nachher', e.nachher)),
      ]),
      const SizedBox(height: 14),
      SpiritForYou(
        meaning: herzatemDeutung(e),
        today: d != null && d <= -3
            ? 'Merk dir das Tempo: ${sekundenText(e.proMinute)} Atemzüge in '
                'der Minute. Nimm heute vor dem Einschlafen noch einmal zehn '
                'solche Atemzüge.'
            : 'Setz dich heute Abend noch einmal hin, in derselben Haltung. '
                'Nach einer Woche zeigt dein Verlauf mehr als eine einzelne '
                'Messung.',
        question: 'Wie fühlt sich dein Atem jetzt an?',
        source: 'Atem und Herz',
      ),
      const SizedBox(height: 14),
      FilledButton(
        style: ausbauKnopf,
        onPressed: _zuruecksetzen,
        child: const Text('Noch einmal'),
      ),
      ..._verlaufTeil(),
    ];
  }

  Widget _zahl(String titel, int? wert) => WBPanel(
        world: WBWorld.energie,
        child: Semantics(
          label: wert == null
              ? '$titel nicht gemessen'
              : '$titel $wert Schläge in der Minute',
          excludeSemantics: true,
          child: Column(
            children: [
              Text(titel, style: geburtKlein),
              Text(wert == null ? 'ohne' : '$wert',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700)),
              const Text('Schläge pro Minute',
                  textAlign: TextAlign.center, style: geburtKlein),
            ],
          ),
        ),
      );

  List<Widget> _verlaufTeil() {
    final mitPuls = [
      for (final e in _verlauf)
        if (e.aenderung != null) e.aenderung!,
    ];
    final schnitt = mitPuls.isEmpty
        ? 0.0
        : mitPuls.reduce((a, b) => a + b) / mitPuls.length;
    return [
      const WissenTitel('Dein Verlauf'),
      if (_verlauf.isEmpty)
        const Text(
            'Hier steht nach deiner ersten Übung, wie dein Puls vorher und '
            'nachher war. Alles bleibt auf deinem Handy.',
            style: geburtKlein),
      if (mitPuls.length >= 3)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
              schnitt.abs() < 1
                  ? 'Im Schnitt über ${mitPuls.length} Übungen blieb dein '
                      'Puls gleich.'
                  : 'Im Schnitt über ${mitPuls.length} Übungen lag dein Puls '
                      'danach um ${sekundenText(schnitt.abs())} Schläge '
                      '${schnitt < 0 ? 'tiefer' : 'höher'}.',
              style: geburtText),
        ),
      for (final e in _verlauf.take(30)) _zeile(e),
    ];
  }

  Widget _zeile(HerzatemEintrag e) {
    final puls = e.aenderung == null
        ? 'ohne Vergleich'
        : 'Puls ${e.vorher} zu ${e.nachher}';
    final minuten = e.minuten == 1 ? '1 Minute' : '${e.minuten} Minuten';
    final art = e.artNachher;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${datumLang(e.zeit)}, ${uhrzeit(e.zeit)} Uhr',
                    style: geburtKlein),
                Text('$minuten, $puls', style: geburtText),
                if (art != null) Text('Puls ${art.text}', style: geburtKlein),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Eintrag löschen',
          icon: const Icon(Icons.delete, color: Colors.white54, size: 20),
          onPressed: () => _loeschen(e),
        ),
      ],
    );
  }
}

/// The breath as a photo in a circle that opens and closes.
class _AtemKreis extends StatelessWidget {
  const _AtemKreis({required this.fuelle});
  final double fuelle;

  @override
  Widget build(BuildContext context) {
    final f = Curves.easeInOut.transform(fuelle.clamp(0.0, 1.0));
    return ExcludeSemantics(
      child: SizedBox(
        height: 280,
        child: Center(
          child: Transform.scale(
            scale: 0.55 + 0.45 * f,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: geburtAkzent.withValues(alpha: 0.12 + 0.28 * f),
                    blurRadius: 40,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: ClipOval(
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                      Colors.black.withValues(alpha: 0.45 * (1 - f)),
                      BlendMode.srcATop),
                  child: const WBRemotePicture(
                    'pages:energie/herzatem/atem.webp',
                    width: 260,
                    height: 260,
                    fit: BoxFit.cover,
                    fallback: SizedBox(
                      width: 260,
                      height: 260,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [Color(0xFFE9D7FF), Color(0xFF5A3E86)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
