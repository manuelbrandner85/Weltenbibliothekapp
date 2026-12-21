// Lenormand cards: day card, three cards, nine cards and the big table with
// houses, distance and direction. Spreads are kept on this phone.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/lenormand.dart';
import '../../../services/energie/lenormand_legung.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/entwurf.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'lenormand_karten_screen.dart';

final _knopf = FilledButton.styleFrom(
  backgroundColor: geburtAkzent,
  foregroundColor: const Color(0xFF16121C),
  minimumSize: const Size.fromHeight(50),
);

class LenormandScreen extends StatefulWidget {
  const LenormandScreen({super.key, this.legung, this.jetzt});

  /// Shows this spread at once, for the journal, pictures and tests.
  final LenormandLegung? legung;

  /// For pictures and tests.
  final DateTime? jetzt;

  @override
  State<LenormandScreen> createState() => _LenormandScreenState();
}

class _LenormandScreenState extends State<LenormandScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mischen;
  late final AnimationController _wenden;
  final _frage = EntwurfController('lenormand_frage');
  final _oben = GlobalKey();

  LenormandArt _art = LenormandArt.tag;
  int _person = 29;
  LenormandLegung? _legung;
  bool _mischt = false;

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    // Not lazy: leaving the page without a draw would create them in dispose.
    _mischen = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400));
    _wenden = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600));
    unawaited(_frage.laden());
    final l = widget.legung;
    if (l != null) {
      _legung = l;
      _art = l.art;
      _person = l.person;
      _wenden.value = 1;
    }
  }

  @override
  void dispose() {
    _mischen.dispose();
    _wenden.dispose();
    _frage.dispose();
    super.dispose();
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _legen() async {
    if (_mischt) return;
    FocusScope.of(context).unfocus();
    final ruhig = MediaQuery.disableAnimationsOf(context);
    if (_art == LenormandArt.tag) {
      final schon = await LenormandTagebuch.heute(_jetzt);
      if (!mounted) return;
      if (schon != null) {
        _wenden.value = 1;
        setState(() => _legung = schon);
        _sag('Deine Karte für heute liegt schon. Morgen gibt es eine neue.');
        return;
      }
    }
    setState(() {
      _mischt = true;
      _legung = null;
    });
    _nachOben();
    unawaited(HapticFeedback.lightImpact());
    if (!ruhig) {
      try {
        await _mischen.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    final l = LenormandLegung.neu(_art,
        person: _person, frage: _frage.text, jetzt: widget.jetzt);
    bool ok;
    try {
      ok = await LenormandTagebuch.sichere(l);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    _frage.clear();
    setState(() {
      _legung = l;
      _mischt = false;
    });
    if (!ok)
      _sag('Die Legung ließ sich nicht aufheben, du siehst sie nur jetzt.');
    unawaited(HapticFeedback.mediumImpact());
    if (ruhig) {
      _wenden.value = 1;
    } else {
      unawaited(_wenden.forward(from: 0));
    }
  }

  void _nachOben() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _oben.currentContext;
        if (c != null && c.mounted) unawaited(Scrollable.ensureVisible(c));
      });

  void _neu() {
    _wenden.value = 0;
    setState(() => _legung = null);
    _nachOben();
  }

  Future<void> _notiz() async {
    final l = _legung!;
    final text = await showDialog<String>(
        context: context, builder: (_) => _NotizDialog(l.notiz));
    if (text == null || !mounted) return;
    final neu = l.mitNotiz(text);
    if (await LenormandTagebuch.sichere(neu) && mounted) {
      setState(() => _legung = neu);
      _sag('Dein Gedanke steht jetzt bei dieser Legung.');
    }
  }

  void _oeffne(Widget seite) => Navigator.push<void>(
      context, MaterialPageRoute<void>(builder: (_) => seite));

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Lenormand-Karten',
          children: [
            SizedBox(key: _oben),
            if (_mischt)
              _mischbild()
            else if (_legung case final l?)
              ..._ergebnis(l)
            else
              ..._wahl(),
          ],
        ),
      );

  // ── Choosing ────────────────────────────────────────────────────────────

  List<Widget> _wahl() => [
        LayoutBuilder(
          builder: (context, c) => ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: WBRemotePicture(
              'pages:energie/lenormand/kopf.webp',
              width: c.maxWidth,
              height: c.maxWidth * 0.62,
              fit: BoxFit.cover,
              fallback: Container(
                width: c.maxWidth,
                height: c.maxWidth * 0.62,
                color: const Color(0xFF15161A),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final n in const [31, 16, 32])
                    Padding(
                      padding: const EdgeInsets.all(5),
                      child: LenormandBild(n, breite: c.maxWidth * 0.24),
                    ),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
            'Reiter, Klee, Schiff, Haus: 36 klare Bilder, die man seit rund '
            '200 Jahren zusammen liest. Denk an deine Frage und leg die Karten.',
            style: geburtText),
        const WissenTitel('Wie möchtest du legen?'),
        for (final a in LenormandArt.values)
          _option(a.titel, a.kurz, _art == a, () => setState(() => _art = a)),
        if (_art == LenormandArt.tafel) ...[
          const WissenTitel('Welche Karte steht für dich?'),
          Row(
            children: [
              for (final n in const [29, 28])
                Expanded(
                  child: Semantics(
                    inMutuallyExclusiveGroup: true,
                    checked: _person == n,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _person = n),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              width: 2,
                              color:
                                  _person == n ? geburtAkzent : Colors.white24),
                        ),
                        child: Column(children: [
                          LenormandBild(n, breite: 84),
                          const SizedBox(height: 6),
                          Text(lenormandKarte(n).name, style: geburtText),
                        ]),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        const WissenTitel('Deine Frage, wenn du magst'),
        TextField(
          controller: _frage,
          maxLength: 200,
          minLines: 1,
          maxLines: 3,
          style: geburtText,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Zum Beispiel: Was hilft mir bei der neuen Arbeit?',
            hintMaxLines: 2,
            hintStyle: const TextStyle(color: Colors.white54),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFF15161A),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: _knopf,
          onPressed: _legen,
          child: const Text('Karten mischen und legen'),
        ),
        const WissenTitel('Mehr zu den Karten'),
        _weiter(Icons.grid_view_rounded, 'Alle 36 Karten und ihre Paare',
            () => _oeffne(const LenormandKartenScreen())),
        _weiter(Icons.history, 'Deine Legungen',
            () => _oeffne(const LenormandLegungenScreen())),
        _weiter(Icons.menu_book_rounded, 'Woher die Karten kommen',
            () => _oeffne(const LenormandGeschichteScreen())),
        const SizedBox(height: 14),
        const OffenHinweis(
            'Deine Fragen und Legungen bleiben auf diesem Handy.'),
      ];

  Widget _option(String titel, String kurz, bool an, VoidCallback tun) =>
      Semantics(
        inMutuallyExclusiveGroup: true,
        checked: an,
        child: InkWell(
          onTap: tun,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(
                  an
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: an ? geburtAkzent : Colors.white54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel,
                        style:
                            geburtText.copyWith(fontWeight: FontWeight.w600)),
                    Text(kurz, style: geburtKlein),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _weiter(IconData icon, String text, VoidCallback tun) => ListTile(
        contentPadding: EdgeInsets.zero,
        minVerticalPadding: 12,
        leading: Icon(icon, color: geburtAkzent),
        title: Text(text, style: geburtText),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
        onTap: tun,
      );

  // ── Shuffling ───────────────────────────────────────────────────────────

  Widget _mischbild() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(children: [
          AnimatedBuilder(
            animation: _mischen,
            builder: (_, __) {
              final t = _mischen.value;
              return SizedBox(
                width: 280,
                height: 260,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (var i = 0; i < 9; i++)
                      Transform.translate(
                        offset: Offset(
                            math.sin((t * 4 + i * 0.5) * math.pi) *
                                58 *
                                (1 - t),
                            -i * 1.4 +
                                math.cos((t * 3 + i * 0.4) * math.pi) *
                                    12 *
                                    (1 - t)),
                        child: Transform.rotate(
                          angle: math.sin((t * 6 + i * 0.7) * math.pi) *
                              0.34 *
                              (1 - t),
                          child: const _Ruecken(breite: 130),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const Text('Die Karten werden gemischt.', style: geburtText),
          const Text('Denk an deine Frage.', style: geburtKlein),
        ]),
      );

  // ── Reading ─────────────────────────────────────────────────────────────

  List<Widget> _ergebnis(LenormandLegung l) => [
        Text(l.art.titel,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        Text(
            [
              '${datumLang(l.am)}, ${uhrzeit(l.am)} Uhr',
              if (l.frage.isNotEmpty) 'Deine Frage: ${l.frage}',
            ].join('\n'),
            style: geburtKlein),
        const SizedBox(height: 14),
        switch (l.art) {
          LenormandArt.tag => Center(child: _dreh(l, 0, 230)),
          LenormandArt.drei => _reihe(l),
          LenormandArt.neun => _neun(l),
          LenormandArt.tafel => _Tafel(l, _dreh),
        },
        const SizedBox(height: 16),
        ZeichenKarte(
          titel: 'Zusammen gelesen',
          wert: switch (l.art) {
            LenormandArt.tag => lenormandKarte(l.karten[0]).name,
            LenormandArt.drei => 'Von gestern bis morgen',
            LenormandArt.neun => lenormandKarte(l.karten[4]).name,
            LenormandArt.tafel => 'Deine große Tafel',
          },
          children: [Text(l.deutung, style: geburtText)],
        ),
        if (l.art == LenormandArt.drei) ...[
          LenormandPaarKarte(l.karten[0], l.karten[1]),
          LenormandPaarKarte(l.karten[1], l.karten[2]),
        ],
        if (l.art == LenormandArt.neun) ...[
          const WissenTitel('Rund um dein Thema'),
          for (final i in const [3, 1, 5, 7])
            LenormandPaarKarte(l.karten[4], l.karten[i]),
        ],
        if (l.notiz.isNotEmpty) ...[
          const WissenTitel('Dein Gedanke dazu'),
          Text(l.notiz, style: geburtText),
          const SizedBox(height: 10),
        ],
        SpiritForYou(
          meaning: _heisst(l),
          today: lenormandKarte(_wichtig(l)).heute,
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: _knopf,
          onPressed: _neu,
          child: const Text('Noch einmal legen'),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          style: TextButton.styleFrom(
              foregroundColor: geburtAkzent, minimumSize: const Size(48, 48)),
          onPressed: _notiz,
          icon: const Icon(Icons.edit, size: 20),
          label: Text(l.notiz.isEmpty
              ? 'Einen Gedanken dazu schreiben'
              : 'Deinen Gedanken ändern'),
        ),
        const SizedBox(height: 8),
        const QuelleLink(lenormandBildnachweis, lenormandBildquelle),
      ];

  /// The card the advice comes from.
  int _wichtig(LenormandLegung l) => switch (l.art) {
        LenormandArt.tag => l.karten[0],
        LenormandArt.drei => l.karten[2],
        LenormandArt.neun => l.karten[4],
        // The house in which the own card lies.
        LenormandArt.tafel => l.karten.indexOf(l.person) + 1,
      };

  String _heisst(LenormandLegung l) {
    final k = lenormandKarte(_wichtig(l));
    final stark = switch (k.ton) {
      1 => 'Die Tradition sieht darin etwas Freundliches.',
      -1 => 'Die Tradition sieht darin etwas Schweres. Nimm es als Hinweis, '
          'nicht als Urteil.',
      _ => 'Was daraus wird, liegt an dir.',
    };
    return 'Achte gerade besonders auf dieses Thema: ${k.haus}. $stark';
  }

  /// Card number [i] of the spread, turning over one after the other.
  Widget _dreh(LenormandLegung l, int i, double breite) {
    final n = l.karten.length;
    // Every card needs half of the time, the last one ends with the clock.
    final start = n == 1 ? 0.0 : 0.5 * i / (n - 1);
    return AnimatedBuilder(
      animation: _wenden,
      builder: (_, __) {
        final v = Curves.easeInOut
            .transform(((_wenden.value - start) / 0.5).clamp(0.0, 1.0));
        final offen = v > 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY((offen ? v - 1 : v) * math.pi),
          child: offen
              ? LenormandBild(l.karten[i], breite: breite)
              : _Ruecken(breite: breite),
        );
      },
    );
  }

  Widget _karte(LenormandLegung l, int i, double breite) => InkWell(
        onTap: () => _oeffne(LenormandKarteScreen(l.karten[i])),
        child: _dreh(l, i, breite),
      );

  Widget _reihe(LenormandLegung l) => LayoutBuilder(
        builder: (context, c) {
          final b = math.min((c.maxWidth - 24) / 3, 170.0);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 3; i++)
                SizedBox(
                  width: b,
                  child: Column(children: [
                    _karte(l, i, b),
                    const SizedBox(height: 6),
                    Text(const ['Was war', 'Was ist', 'Was kommt'][i],
                        textAlign: TextAlign.center, style: geburtKlein),
                  ]),
                ),
            ],
          );
        },
      );

  Widget _neun(LenormandLegung l) => LayoutBuilder(
        builder: (context, c) {
          final b = math.min((c.maxWidth - 20) / 3, 150.0);
          return Center(
            child: SizedBox(
              width: b * 3 + 20,
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < 9; i++) _karte(l, i, b),
                ],
              ),
            ),
          );
        },
      );
}

/// Back of a card: old marbled paper.
class _Ruecken extends StatelessWidget {
  const _Ruecken({required this.breite});
  final double breite;

  @override
  Widget build(BuildContext context) {
    final hoehe = breite * lenormandSeiten;
    return Container(
      width: breite,
      height: hoehe,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(breite * 0.045),
        color: const Color(0xFFE3DAC2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: EdgeInsets.all(breite * 0.05),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(breite * 0.02),
        child: WBRemotePicture(
          'pages:energie/lenormand/ruecken.webp',
          width: breite * 0.9,
          height: hoehe - breite * 0.1,
          fit: BoxFit.cover,
          fallback: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B2A4D), Color(0xFF241A30)],
              ),
            ),
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

/// All 36 cards; tapping one tells its house, distance and direction.
class _Tafel extends StatefulWidget {
  const _Tafel(this.legung, this.karte);
  final LenormandLegung legung;
  final Widget Function(LenormandLegung l, int i, double breite) karte;

  @override
  State<_Tafel> createState() => _TafelState();
}

class _TafelState extends State<_Tafel> {
  static const _breite = 60.0;
  static const _luecke = 6.0;
  final _lauf = ScrollController();
  late final int _person = widget.legung.karten.indexOf(widget.legung.person);
  late int _gewaehlt = _person;

  @override
  void initState() {
    super.initState();
    // The own card comes into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_lauf.hasClients) return;
      final p = _lauf.position;
      final x = TafelPlatz.von(_person).spalte * (_breite + _luecke) +
          _breite / 2 -
          p.viewportDimension / 2;
      _lauf.jumpTo(x.clamp(0.0, p.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const hoehe = _breite * lenormandSeiten;
    final l = widget.legung;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Wisch zur Seite und tippe auf eine Karte.',
          style: geburtKlein),
      const SizedBox(height: 8),
      Scrollbar(
        controller: _lauf,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _lauf,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: 14),
          child: SizedBox(
            width: 8 * (_breite + _luecke),
            height: 5 * (hoehe + _luecke),
            child: Stack(children: [
              for (var i = 0; i < 36; i++)
                Positioned(
                  left: TafelPlatz.von(i).spalte * (_breite + _luecke),
                  top: TafelPlatz.von(i).reihe * (hoehe + _luecke),
                  child: Semantics(
                    button: true,
                    selected: i == _gewaehlt,
                    child: GestureDetector(
                      onTap: () {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() => _gewaehlt = i);
                      },
                      child: DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            width: 3,
                            color: i == _gewaehlt
                                ? geburtAkzent
                                : i == _person
                                    ? Colors.white
                                    : Colors.transparent,
                          ),
                        ),
                        child: widget.karte(l, i, _breite),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 10),
      _erklaerung(l.karten[_gewaehlt]),
    ]);
  }

  Widget _erklaerung(int nr) {
    final k = lenormandKarte(nr);
    final haus = lenormandKarte(_gewaehlt + 1);
    final lage = TafelLage.von(_person, _gewaehlt);
    return WBPanel(
      world: WBWorld.energie,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LenormandBild(nr, breite: 84),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              Text(k.kern, style: geburtKlein.copyWith(color: geburtAkzent)),
              const SizedBox(height: 8),
              Text(
                  lage.schritte == 0
                      ? lage.naehe.text
                      : '${lage.naehe.text} Sie liegt ${lage.richtung}. '
                          '${lage.richtungHeisst}',
                  style: geburtText),
              const SizedBox(height: 8),
              Text(
                  'Sie liegt im Haus „${haus.name}“. Hier geht es um: '
                  '${haus.haus}.',
                  style: geburtText),
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: geburtAkzent,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48)),
                onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => LenormandKarteScreen(nr))),
                child: const Text('Mehr zu dieser Karte'),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _NotizDialog extends StatefulWidget {
  const _NotizDialog(this.text);
  final String text;

  @override
  State<_NotizDialog> createState() => _NotizDialogState();
}

class _NotizDialogState extends State<_NotizDialog> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Dein Gedanke dazu'),
        content: TextField(
          controller: _text,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          maxLength: 1000,
          style: geburtText,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, _text.text.trim()),
              child: const Text('Speichern')),
        ],
      );
}

/// The journal of all spreads.
class LenormandLegungenScreen extends StatefulWidget {
  const LenormandLegungenScreen({super.key});

  @override
  State<LenormandLegungenScreen> createState() =>
      _LenormandLegungenScreenState();
}

class _LenormandLegungenScreenState extends State<LenormandLegungenScreen> {
  List<LenormandLegung>? _alle;
  bool _fehler = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final l = await LenormandTagebuch.alle();
      if (mounted) {
        setState(() {
          _alle = l;
          _fehler = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _fehler = true);
    }
  }

  Future<void> _loesche(LenormandLegung l) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Legung löschen?'),
        content: const Text('Die Karten und dein Gedanke dazu sind dann weg.'),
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
    await LenormandTagebuch.loesche(l.id);
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final alle = _alle;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Deine Legungen',
        children: [
          if (_fehler)
            WissenFehler('Deine Legungen ließen sich gerade nicht öffnen.',
                onRetry: _lade)
          else if (alle == null)
            const WissenLaden('Wird geöffnet …')
          else if (alle.isEmpty)
            const Text(
                'Noch liegt hier nichts. Leg deine erste Karte, dann findest '
                'du sie hier wieder.',
                style: geburtText)
          else
            for (final l in alle)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WBPanel(
                  world: WBWorld.energie,
                  onTap: () async {
                    await Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => LenormandScreen(legung: l)));
                    await _lade();
                  },
                  child: Row(children: [
                    LenormandBild(
                        l.art == LenormandArt.neun
                            ? l.karten[4]
                            : l.art == LenormandArt.tafel
                                ? l.person
                                : l.karten.last,
                        breite: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.art.titel,
                              style: geburtText.copyWith(
                                  fontWeight: FontWeight.w600)),
                          Text(datumLang(l.am), style: geburtKlein),
                          if (l.frage.isNotEmpty)
                            Text(l.frage,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: geburtKlein),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Legung löschen',
                      onPressed: () => _loesche(l),
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Colors.white70),
                    ),
                  ]),
                ),
              ),
        ],
      ),
    );
  }
}
