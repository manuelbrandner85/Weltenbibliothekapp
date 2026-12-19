// The open book: title page, printed pages to turn, contents, search,
// bookmarks and the look of the paper.
//
// Only the current chapter and its two neighbours are set into pages. The
// place is kept as chapter + character, so it survives other letters.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/scheduler.dart' show TickerCanceled;
import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../services/buecher_service.dart';
import '../../../services/mein_wissen/lese_spur.dart';
import '../../mein_wissen/buch_begleiter.dart';
import 'blaettern.dart';
import 'buch_schrift.dart';
import 'einband.dart';
import 'leser_blaetter.dart';
import 'papier.dart';
import 'seitenumbruch.dart';

/// A page: chapter and page in it. Chapter -1 is the title page.
typedef _Ort = (int, int);

const _Ort _titel = (-1, 0);

class Leser extends StatefulWidget {
  const Leser(this.buch, {super.key, this.start, this.leisten = false});

  final Buch buch;

  /// Opens here instead of at the place read last.
  final BuchStelle? start;

  /// Shows the controls from the beginning.
  final bool leisten;

  @override
  State<Leser> createState() => _LeserState();
}

class _LeserState extends State<Leser> with SingleTickerProviderStateMixin {
  BuchInhalt? _inhalt;
  Leseschrift _schrift = Leseschrift.system;
  LeseEinstellung _look = const LeseEinstellung();
  List<BuchLesezeichen> _marken = const [];
  ui.Image? _struktur;
  String? _fehler;

  _Ort _ort = _titel;

  /// Character the reader is at. Stays put when the pages are set anew.
  int _anker = 0;

  Satzspiegel? _spiegel;
  final Map<int, KapitelSatz> _satz = {};
  final Set<int> _inArbeit = {};

  late bool _leisten = widget.leisten;
  double? _regler;

  /// Found place: chapter, start, end.
  (int, int, int)? _treffer;

  late final AnimationController _wende = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  /// The sheet in motion and the page below it.
  (_Ort, _Ort)? _bewegt;
  bool _vorwaerts = true;

  BuecherService get _svc => BuecherService.instance;
  Buch get _buch => widget.buch;

  @override
  void initState() {
    super.initState();
    _oeffnen();
  }

  @override
  void dispose() {
    _wende.dispose();
    super.dispose();
  }

  Future<void> _oeffnen() async {
    if (_fehler != null) setState(() => _fehler = null);
    final schrift = BuchSchrift.lesen();
    try {
      final inhalt = await _svc.laden(_buch.id);
      final look = await _svc.einstellung();
      final marken = await _svc.lesezeichen(_buch.id);
      final stelle = widget.start ?? (await _svc.stand(_buch.id))?.stelle;
      final gewaehlt = await schrift;
      if (!mounted) return;
      // Personal reading trace on this phone (Mein Wissen); never throws.
      unawaited(LeseSpur.merke(
          quelle: 'buch',
          id: _buch.id,
          titel: _buch.titel,
          welt: _buch.welt,
          text: '${_buch.autor} ${_buch.einordnung}'));
      setState(() {
        _inhalt = inhalt;
        _look = look;
        _marken = marken;
        _schrift = gewaehlt;
        if (stelle != null) {
          _ort = (stelle.kapitel.clamp(0, inhalt.kapitel.length - 1), 0);
          _anker = stelle.zeichen;
        }
      });
    } on BuchFehler catch (e) {
      if (mounted) setState(() => _fehler = e.meldung);
      return;
    }
    final struktur = await _svc.papier();
    if (mounted && struktur != null) setState(() => _struktur = struktur);
  }

  // ── Setting the pages ─────────────────────────────────────────────────────

  void _richteEin(Satzspiegel neu) {
    if (neu == _spiegel) return;
    _spiegel = neu;
    _satz.clear();
    _inArbeit.clear();
    _bewegt = null;
    _wende.stop();
    // The size is only known during build, the work starts after it.
    scheduleMicrotask(_setzeUmgebung);
  }

  /// Sets the chapter at hand, then its neighbours; drops all others.
  Future<void> _setzeUmgebung() async {
    final hier = _ort.$1;
    _satz.removeWhere((k, _) => (k - hier).abs() > 1);
    for (final k in [hier, hier + 1, hier - 1]) {
      if (!mounted || (_ort.$1 - k).abs() > 1) return;
      await _setze(k);
    }
  }

  Future<void> _setze(int k) async {
    final inhalt = _inhalt;
    final spiegel = _spiegel;
    if (inhalt == null || spiegel == null) return;
    if (k < 0 || k >= inhalt.kapitel.length) return;
    if (_satz.containsKey(k) || !_inArbeit.add(k)) return;
    final satz = await KapitelSatz.nachUndNach(
      inhalt.kapitel[k],
      spiegel,
      abbruch: () => !mounted || spiegel != _spiegel,
    );
    if (satz == null || !mounted || spiegel != _spiegel) return;
    _inArbeit.remove(k);
    setState(() {
      _satz[k] = satz;
      if (k == _ort.$1) _ort = (k, satz.seiteMit(_anker));
    });
  }

  // ── Turning ───────────────────────────────────────────────────────────────

  bool get _amEnde {
    final (k, s) = _ort;
    if (k < 0) return false;
    final satz = _satz[k];
    return k == _inhalt!.kapitel.length - 1 &&
        satz != null &&
        s == satz.seiten.length - 1;
  }

  _Ort? _danach() {
    final (k, s) = _ort;
    if (k >= 0 && s + 1 < (_satz[k]?.seiten.length ?? 0)) return (k, s + 1);
    return k + 1 < _inhalt!.kapitel.length ? (k + 1, 0) : null;
  }

  _Ort? _davor() {
    final (k, s) = _ort;
    if (k < 0) return null;
    if (s > 0) return (k, s - 1);
    if (k == 0) return _titel;
    final satz = _satz[k - 1];
    return (k - 1, satz == null ? 0 : satz.seiten.length - 1);
  }

  bool _gesetzt(_Ort o) => o.$1 < 0 || _satz.containsKey(o.$1);

  void _blaettere({required bool vor}) {
    if (_inhalt == null || _bewegt != null) return;
    final ziel = vor ? _danach() : _davor();
    if (ziel == null) return;
    if (!_gesetzt(ziel) ||
        !_gesetzt(_ort) ||
        MediaQuery.disableAnimationsOf(context)) {
      // Not set yet: land on its first or last line as soon as it is.
      _lande(ziel, ans: !vor && !_gesetzt(ziel));
      return;
    }
    _beginne(vor, ziel);
    unawaited(_vollende(durch: true));
  }

  void _beginne(bool vor, _Ort ziel) {
    setState(() {
      _vorwaerts = vor;
      _bewegt = vor ? (_ort, ziel) : (ziel, _ort);
      _wende.value = vor ? 0 : 1;
    });
  }

  /// Lets the sheet fall: over to the other side, or back if not [durch].
  Future<void> _vollende({required bool durch}) async {
    final bewegt = _bewegt;
    if (bewegt == null) return;
    final ziel = _vorwaerts ? bewegt.$2 : bewegt.$1;
    final ende = _vorwaerts == durch ? 1.0 : 0.0;
    try {
      await _wende.animateTo(ende, curve: Curves.easeInOutCubic).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || _bewegt != bewegt) return;
    if (durch) {
      _lande(ziel);
    } else {
      setState(() => _bewegt = null);
    }
  }

  void _lande(_Ort ziel, {bool ans = false}) {
    final satz = _satz[ziel.$1];
    setState(() {
      _bewegt = null;
      _ort = ziel;
      _treffer = null;
      _anker = ans ? 1 << 30 : satz?.seiten[ziel.$2].start ?? 0;
      if (!widget.leisten) _leisten = false;
    });
    _merke();
    unawaited(_setzeUmgebung());
  }

  void _springe(BuchStelle ziel, {(int, int)? treffer}) {
    final satz = _satz[ziel.kapitel];
    setState(() {
      _bewegt = null;
      _wende.stop();
      _anker = ziel.zeichen;
      _ort = (ziel.kapitel, satz?.seiteMit(ziel.zeichen) ?? 0);
      _treffer =
          treffer == null ? null : (ziel.kapitel, treffer.$1, treffer.$2);
      _leisten = widget.leisten;
    });
    _merke();
    unawaited(_setzeUmgebung());
  }

  void _merke() {
    final (k, _) = _ort;
    if (k < 0) return;
    final stelle = BuchStelle(
      k,
      _anker.clamp(0, _inhalt!.kapitel[k].zeichen),
    );
    unawaited(_svc.merkeStand(_buch.id, stelle, _anteil(_ort)));
  }

  /// Share of the book up to the end of page [o].
  double _anteil(_Ort o) {
    final (k, s) = o;
    if (k < 0) return 0;
    final satz = _satz[k];
    return _inhalt!.anteil(k, satz == null ? _anker : satz.seiten[s].ende);
  }

  // ── Dragging ──────────────────────────────────────────────────────────────

  void _ziehe(DragUpdateDetails d) {
    final dx = d.primaryDelta ?? 0;
    if (dx == 0 || _inhalt == null) return;
    if (_bewegt == null) {
      final vor = dx < 0;
      final ziel = vor ? _danach() : _davor();
      if (ziel == null || !_gesetzt(ziel) || !_gesetzt(_ort)) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      _beginne(vor, ziel);
      _gezogen = true;
    }
    if (_gezogen) {
      _wende.value -= dx / (context.size?.width ?? 400);
    }
  }

  bool _gezogen = false;

  void _lasseLos(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (!_gezogen) {
      // Simple motion, or the page was not ready when the finger moved.
      if (v.abs() > 120) _blaettere(vor: v < 0);
      return;
    }
    _gezogen = false;
    final weit = _vorwaerts ? _wende.value > 0.35 : _wende.value < 0.65;
    final schwung = _vorwaerts ? v < -300 : v > 300;
    final zurueck = _vorwaerts ? v > 300 : v < -300;
    unawaited(_vollende(durch: schwung || (weit && !zurueck)));
  }

  void _tippe(TapUpDetails d) {
    final x = d.localPosition.dx / (context.size?.width ?? 400);
    if (x > 0.68) {
      _blaettere(vor: true);
    } else if (x < 0.28) {
      _blaettere(vor: false);
    } else {
      setState(() => _leisten = !_leisten);
    }
  }

  // ── Bookmarks, sheets ─────────────────────────────────────────────────────

  Iterable<BuchLesezeichen> _markenAuf(_Ort o) {
    final satz = _satz[o.$1];
    if (satz == null) return const [];
    final seite = satz.seiten[o.$2];
    return _marken.where(
      (m) =>
          m.stelle.kapitel == o.$1 &&
          satz.seiteMit(m.stelle.zeichen) == o.$2 &&
          m.stelle.zeichen <= seite.ende,
    );
  }

  Future<void> _schalteMarke() async {
    final (k, s) = _ort;
    final satz = _satz[k];
    if (satz == null) return;
    unawaited(HapticFeedback.selectionClick());
    final da = _markenAuf(_ort).toList();
    final List<BuchLesezeichen> neu;
    if (da.isNotEmpty) {
      neu = _marken.where((m) => !da.contains(m)).toList();
    } else {
      final text = satz.seitentext(s).replaceAll(RegExp(r'\s+'), ' ').trim();
      neu = [
        ..._marken,
        BuchLesezeichen(
          BuchStelle(k, satz.seiten[s].start),
          text.length > 90 ? '${text.substring(0, 90)} …' : text,
        ),
      ]..sort((a, b) {
          final n = a.stelle.kapitel.compareTo(b.stelle.kapitel);
          return n != 0 ? n : a.stelle.zeichen.compareTo(b.stelle.zeichen);
        });
    }
    setState(() => _marken = neu);
    await _svc.speichereLesezeichen(_buch.id, neu);
  }

  Future<T?> _blatt<T>(Widget seite) => Navigator.of(context).push<T>(
        MaterialPageRoute(builder: (_) => seite),
      );

  Lesefarben get _farben => Lesefarben.fuer(_look.papier);

  Future<void> _zeigeInhalt() async {
    final ziel = await _blatt<int>(
      InhaltSeite(
        buch: _buch,
        inhalt: _inhalt!,
        aktuell: _ort.$1,
        farben: _farben,
        struktur: _struktur,
      ),
    );
    if (ziel != null && mounted) {
      _springe(BuchStelle(ziel, 0));
    }
  }

  Future<void> _zeigeSuche() async {
    final ziel = await _blatt<Fundstelle>(
      SuchSeite(inhalt: _inhalt!, farben: _farben, struktur: _struktur),
    );
    if (ziel != null && mounted) {
      _springe(
        BuchStelle(ziel.kapitel, ziel.start),
        treffer: (ziel.start, ziel.ende),
      );
    }
  }

  Future<void> _zeigeMarken() async {
    final ziel = await _blatt<BuchStelle>(
      LesezeichenSeite(
        inhalt: _inhalt!,
        marken: _marken,
        farben: _farben,
        struktur: _struktur,
        onEntfernen: (m) {
          setState(() => _marken = _marken.where((x) => x != m).toList());
          unawaited(_svc.speichereLesezeichen(_buch.id, _marken));
        },
      ),
    );
    if (ziel != null && mounted) _springe(ziel);
  }

  /// Reading companion (Weltenbibliothek 7.0, point 43).
  Future<void> _zeigeBegleiter() async {
    final inhalt = _inhalt;
    if (inhalt == null || inhalt.kapitel.isEmpty) return;
    final (k, s) = _ort;
    if (k < 0) {
      // Still on the title page: the first chapter.
      return _begleiterFuer(inhalt, 0, null, 0);
    }
    final satz = _satz[k];
    return _begleiterFuer(inhalt, k, satz?.seitentext(s),
        satz == null ? _anker : satz.seiten[s].start);
  }

  Future<void> _begleiterFuer(
      BuchInhalt inhalt, int k, String? seite, int zeichen) {
    final kapitel = inhalt.kapitel[k];
    final absaetze = [for (final b in kapitel.bloecke) b.text];
    return zeigeBuchBegleiter(
      context,
      buch: _buch,
      kapitelTitel: kapitel.titel,
      kapitelAbsaetze: absaetze,
      seitenText: (seite ?? kapitelFuerKi(absaetze, max: 2800))
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
      kapitel: k,
      zeichen: zeichen,
    );
  }

  Future<void> _zeigeAnsicht() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF1C1814),
        barrierColor: const Color(0x33000000),
        isScrollControlled: true,
        builder: (_) => AnsichtBlatt(
          start: _look,
          onWahl: (e) {
            setState(() => _look = e);
            unawaited(_svc.merkeEinstellung(e));
          },
        ),
      );

  // ── Building ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final farben = _farben;
    return Scaffold(
      backgroundColor: farben.papier,
      resizeToAvoidBottomInset: false,
      body: _inhalt == null
          ? _Ladeseite(
              buch: _buch,
              fehler: _fehler,
              fortschritt: _svc.fortschritt(_buch.id),
              onNochmal: _oeffnen,
            )
          : LayoutBuilder(builder: (_, box) => _offen(box.biggest, farben)),
    );
  }

  Widget _offen(Size schirm, Lesefarben farben) {
    final masse = Seitenmasse(schirm, MediaQuery.paddingOf(context));
    final groesse =
        MediaQuery.textScalerOf(context).scale(_look.groesse).clamp(14.0, 44.0);
    _richteEin(
      Satzspiegel(
        breite: masse.breite,
        hoehe: masse.hoehe,
        groesse: groesse,
        familie: _schrift.normal,
        kursiv: _schrift.kursiv,
        fett: _schrift.fett,
        farbe: farben.tinte,
        blass: farben.blass,
      ),
    );
    final leisten = _leisten || MediaQuery.accessibleNavigationOf(context);
    final bewegt = _bewegt;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          container: true,
          onIncrease: _amEnde ? null : () => _blaettere(vor: true),
          onDecrease: _ort.$1 < 0 ? null : () => _blaettere(vor: false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: _tippe,
            onHorizontalDragUpdate: _ziehe,
            onHorizontalDragEnd: _lasseLos,
            child: bewegt == null
                ? _seite(_ort, masse, farben)
                : Umblaettern(
                    fortschritt: _wende,
                    oben: _seite(bewegt.$1, masse, farben),
                    unten: _seite(bewegt.$2, masse, farben),
                    rueckseite: Color.lerp(
                      farben.papier,
                      const Color(0xFF3A2A14),
                      0.07,
                    )!,
                  ),
          ),
        ),
        if (leisten) ...[
          Positioned(top: 0, left: 0, right: 0, child: _kopfleiste()),
          Positioned(bottom: 0, left: 0, right: 0, child: _fussleiste()),
        ],
      ],
    );
  }

  Widget _seite(_Ort o, Seitenmasse masse, Lesefarben farben) {
    final inhalt = _inhalt!;
    final (k, s) = o;
    if (k < 0) {
      return Titelblatt(
        buch: _buch,
        inhalt: inhalt,
        masse: masse,
        farben: farben,
        struktur: _struktur,
        onInhalt: _zeigeInhalt,
        onStart: () => _blaettere(vor: true),
      );
    }
    final satz = _satz[k];
    final titel = inhalt.kapitel[k].titel;
    final treffer = _treffer;
    return Textseite(
      satz: satz,
      seite: satz == null ? 0 : s.clamp(0, satz.seiten.length - 1),
      masse: masse,
      farben: farben,
      struktur: _struktur,
      kolumnentitel: titel.isEmpty ? _buch.ruecken : titel,
      prozent: (_anteil(o) * 100).round(),
      lesezeichen: _markenAuf(o).isNotEmpty,
      treffer:
          treffer == null || treffer.$1 != k ? null : (treffer.$2, treffer.$3),
    );
  }

  static const _leiste = Color(0xF21C1814);

  Widget _kopfleiste() {
    final markiert = _markenAuf(_ort).isNotEmpty;
    return Material(
      color: _leiste,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Buch schließen',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Expanded(
                child: PlainText(
                  _buch.ruecken,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              if (_ort.$1 >= 0)
                IconButton(
                  tooltip: markiert
                      ? 'Lesezeichen entfernen'
                      : 'Lesezeichen auf diese Seite legen',
                  onPressed: _schalteMarke,
                  icon: Icon(
                    markiert
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_border_rounded,
                    color: markiert ? const Color(0xFFE3C477) : Colors.white,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fussleiste() {
    final inhalt = _inhalt!;
    final anteil = _regler ?? _anteil(_ort);
    final kapitel =
        _regler == null ? _ort.$1 : inhalt.stelleBei(_regler!).kapitel;
    final titel = kapitel < 0 ? 'Titelseite' : inhalt.kapitel[kapitel].titel;
    return Material(
      color: _leiste,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: PlainText(
                        titel.isEmpty ? _buch.ruecken : titel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    PlainText(
                      '${(anteil * 100).round()} %',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              SliderTheme(
                data: const SliderThemeData(
                  activeTrackColor: Color(0xFFE3C477),
                  inactiveTrackColor: Color(0xFF6B6255),
                  thumbColor: Color(0xFFE3C477),
                  overlayColor: Color(0x33E3C477),
                  trackHeight: 3,
                ),
                child: Slider(
                  value: anteil.clamp(0.0, 1.0),
                  semanticFormatterCallback: (v) =>
                      '${(v * 100).round()} Prozent des Buches',
                  onChanged: (v) => setState(() => _regler = v),
                  onChangeEnd: (v) {
                    _regler = null;
                    _springe(inhalt.stelleBei(v));
                  },
                ),
              ),
              Row(
                children: [
                  _knopf(Icons.format_list_numbered, 'Inhalt', _zeigeInhalt),
                  _knopf(Icons.search, 'Suchen', _zeigeSuche),
                  _knopf(
                    Icons.bookmarks_rounded,
                    'Lesezeichen',
                    _zeigeMarken,
                  ),
                  _knopf(Icons.text_fields, 'Ansicht', _zeigeAnsicht),
                  _knopf(
                      Icons.auto_stories_rounded, 'Begleiter', _zeigeBegleiter),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _knopf(IconData bild, String text, VoidCallback onTap) => Expanded(
        child: Semantics(
          button: true,
          label: text,
          excludeSemantics: true,
          onTap: onTap,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(bild, color: Colors.white, size: 22),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PlainText(
                      text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// While the text comes, or could not come.
class _Ladeseite extends StatelessWidget {
  const _Ladeseite({
    required this.buch,
    required this.fehler,
    required this.fortschritt,
    required this.onNochmal,
  });

  final Buch buch;
  final String? fehler;
  final ValueListenable<double> fortschritt;
  final VoidCallback onNochmal;

  @override
  Widget build(BuildContext context) {
    const stil = TextStyle(color: Colors.white, fontSize: 16, height: 1.4);
    return ColoredBox(
      color: const Color(0xFF15110D),
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Einband(buch, breite: 150),
                    const Bodenschatten(breite: 165, hoehe: 12),
                    const SizedBox(height: 22),
                    if (fehler != null) ...[
                      Text(fehler!, textAlign: TextAlign.center, style: stil),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: onNochmal,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: const Color(0xFFE3C477),
                          side: const BorderSide(color: Color(0xFFE3C477)),
                        ),
                        child: const Text('Erneut versuchen'),
                      ),
                    ] else
                      ValueListenableBuilder<double>(
                        valueListenable: fortschritt,
                        builder: (_, v, __) => Column(
                          children: [
                            Text(
                              v > 0 && v < 1
                                  ? 'Das Buch wird geladen: '
                                      '${(v * 100).round()} %'
                                  : 'Das Buch wird aufgeschlagen …',
                              textAlign: TextAlign.center,
                              style: stil,
                            ),
                            if (v > 0 && v < 1) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: 220,
                                child: LinearProgressIndicator(
                                  value: v,
                                  color: const Color(0xFFE3C477),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Zurück',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
