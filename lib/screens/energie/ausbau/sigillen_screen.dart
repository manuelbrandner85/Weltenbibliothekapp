// Sigils: from a wish to its own sign, load it, forget it and look back.
// Everything stays on this phone.

import 'dart:async';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/sigillen.dart';
import '../../../services/energie/sigillen.dart';
import '../../../services/spirit_share.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/entwurf.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_remote_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../erinnerungen_screen.dart';
import '../wuensche_rueckblick_screen.dart';
import 'sigillen_bild_screen.dart';
import 'sigillen_ritual_screen.dart';

final _knopf = FilledButton.styleFrom(
  backgroundColor: geburtAkzent,
  foregroundColor: const Color(0xFF16121C),
  minimumSize: const Size.fromHeight(50),
);
final _leise = TextButton.styleFrom(
    foregroundColor: geburtAkzent, minimumSize: const Size(48, 48));

InputDecoration _feld(String hinweis) => InputDecoration(
      hintText: hinweis,
      hintMaxLines: 3,
      hintStyle: const TextStyle(color: Colors.white54),
      counterText: '',
      filled: true,
      fillColor: const Color(0xFF15161A),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );

Future<void> _teile(BuildContext context, GlobalKey bild) async {
  final m = ScaffoldMessenger.of(context);
  try {
    await shareSpiritImage(bild, 'Meine Sigille');
  } catch (e) {
    debugPrint('Sigille teilen: $e');
    m.showSnackBar(const SnackBar(
        content: Text('Das Bild konnte nicht geteilt werden. Versuch es noch '
            'einmal.')));
  }
}

class SigillenScreen extends StatefulWidget {
  const SigillenScreen({super.key, this.jetzt});

  /// For pictures and tests.
  final DateTime? jetzt;

  @override
  State<SigillenScreen> createState() => _SigillenScreenState();
}

class _SigillenScreenState extends State<SigillenScreen> {
  List<Sigille>? _alle;
  bool _fehler = false;

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final l = await SigillenBuch.alle();
      if (mounted) {
        setState(() {
          _alle = l;
          _fehler = false;
        });
      }
    } catch (e) {
      debugPrint('Sigillen: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  Future<void> _oeffne(Widget seite) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => seite));
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final alle = _alle ?? const <Sigille>[];
    final faellig = alle.where((s) => s.faellig(_jetzt)).toList();
    final rest = alle.where((s) => !s.faellig(_jetzt)).toList();
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Sigillen',
        children: [
          LayoutBuilder(
            builder: (context, c) => ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: WBRemotePicture(
                'pages:energie/sigillen/kopf.webp',
                width: c.maxWidth,
                height: c.maxWidth * .62,
                fit: BoxFit.cover,
                fallback: SizedBox(
                  width: c.maxWidth,
                  height: c.maxWidth * .62,
                  child: const ColoredBox(color: Color(0xFF15161A)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
              'Eine Sigille ist ein Wunsch, den man nicht mehr lesen kann. Aus '
              'deinem Satz werden Buchstaben, aus den Buchstaben ein Zeichen, '
              'das nur du kennst.',
              style: geburtText),
          const SizedBox(height: 14),
          FilledButton(
            style: _knopf,
            onPressed: () => _oeffne(const SigilleNeuScreen()),
            child: const Text('Eine Sigille machen'),
          ),
          if (_fehler)
            WissenFehler('Deine Sigillen ließen sich gerade nicht öffnen.',
                onRetry: _lade),
          if (faellig.isNotEmpty) ...[
            const WissenTitel('Zeit zum Zurückschauen'),
            for (final s in faellig) _zeile(s),
          ],
          if (_alle != null) ...[
            const WissenTitel('Deine Sigillen'),
            if (alle.isEmpty)
              const Text(
                  'Noch ist hier keine. Schreib deinen ersten Wunsch auf, dann '
                  'entsteht daraus dein Zeichen.',
                  style: geburtText),
            for (final s in rest) _zeile(s),
          ],
          const WissenTitel('Woher das kommt'),
          for (var i = 0; i < sigillenGeschichte.length; i++)
            ZeitPunktZeile(
              label: sigillenGeschichte[i].wann,
              text: sigillenGeschichte[i].text,
              quelle: sigillenGeschichte[i].quelle,
              url: sigillenGeschichte[i].url,
              accent: geburtAkzent,
              last: i == sigillenGeschichte.length - 1,
            ),
          const SizedBox(height: 6),
          const Text('„$sigillenZitat“', style: geburtText),
          const SizedBox(height: 4),
          const Text(sigillenZitatDeutsch, style: geburtKlein),
          const QuelleLink('Austin Osman Spare, The Book of Pleasure, 1913',
              sigillenBuchUrl),
          const WissenTitel('Verwandt'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.link, color: geburtAkzent),
            title: const Text('Binderune', style: geburtText),
            subtitle: const Text('Runen statt Buchstaben verbinden',
                style: geburtKlein),
            trailing:
                const Icon(Icons.chevron_right_rounded, color: Colors.white54),
            onTap: () => openSpiritTool?.call(context, 'Binderune'),
          ),
          const WuenscheRueckblickLink(),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: geburtAkzent, minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ErinnerungenScreen())),
            child: const Text('An das Ende der Ruhezeit erinnern lassen'),
          ),
          const SizedBox(height: 10),
          const OffenHinweis(
              'Deine Wünsche und Zeichen bleiben auf diesem Handy. Dass eine '
              'Sigille Dinge geschehen lässt, ist nicht belegt. Sie hilft dir, '
              'einen Wunsch klar zu fassen und ihn dann loszulassen.'),
        ],
      ),
    );
  }

  Widget _zeile(Sigille s) {
    final ruht = s.ruht(_jetzt);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: WBPanel(
        world: WBWorld.energie,
        onTap: () => _oeffne(SigilleScreen(s, jetzt: widget.jetzt)),
        child: Row(children: [
          if (ruht)
            const SizedBox.square(
              dimension: 64,
              child: Icon(Icons.nights_stay, color: Colors.white54, size: 28),
            )
          else
            SigillenBild(
                striche: s.striche,
                material: s.material,
                vonHand: s.vonHand,
                groesse: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ruht ? 'Diese Sigille ruht' : 'Vom ${datumLang(s.am)}',
                    style: geburtText.copyWith(fontWeight: FontWeight.w600)),
                Text(
                    ruht
                        ? 'Sie wartet bis zum ${datumLang(s.ruhtBis!)}.'
                        : s.ergebnis?.titel ??
                            (s.ruhtBis != null
                                ? 'Was ist daraus geworden?'
                                : 'Noch nicht aufgeladen'),
                    style: geburtKlein),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white54),
        ]),
      ),
    );
  }
}

/// Wish, letters, sign, material: one after the other on one page.
class SigilleNeuScreen extends StatefulWidget {
  const SigilleNeuScreen(
      {super.key, this.wunsch = '', this.material = SigillenMaterial.tinte});

  /// Already written, for pictures and tests.
  final String wunsch;
  final SigillenMaterial material;

  @override
  State<SigilleNeuScreen> createState() => _SigilleNeuScreenState();
}

class _SigilleNeuScreenState extends State<SigilleNeuScreen> {
  late final _wunsch = EntwurfController('sigille_wunsch', text: widget.wunsch);
  final _bild = GlobalKey();
  bool _ohneVokale = true;
  SigillenArt _art = SigillenArt.stab;
  late SigillenMaterial _material = widget.material;
  int _saat = 1;
  bool _speichert = false;

  /// Drawn by hand, otherwise null.
  List<Strich>? _hand;
  List<Strich> _zeichen = const [];
  String _gezeichnet = '';

  @override
  void initState() {
    super.initState();
    _rechne();
    _wunsch.addListener(_getippt);
    unawaited(_wunsch.laden());
  }

  @override
  void dispose() {
    _wunsch.dispose();
    super.dispose();
  }

  void _getippt() {
    // The cursor moving is no change.
    if (_wunsch.text == _gezeichnet || !mounted) return;
    setState(_rechne);
  }

  void _rechne() {
    _gezeichnet = _wunsch.text;
    _zeichen = _hand ?? sigillenZeichen(_rest, _art, _saat);
  }

  List<String> get _rest => sigillenRest(_wunsch.text, ohneVokale: _ohneVokale);

  Future<void> _zeichne() async {
    final h = await Navigator.push<List<Strich>>(
        context,
        MaterialPageRoute<List<Strich>>(
            builder: (_) => SigilleZeichnenScreen(buchstaben: _rest)));
    if (h == null || h.isEmpty || !mounted) return;
    setState(() {
      _hand = h;
      _rechne();
    });
  }

  Future<void> _sichere() async {
    if (_speichert) return;
    _speichert = true;
    final s = Sigille(
      id: 's${DateTime.now().microsecondsSinceEpoch}',
      am: DateTime.now(),
      wunsch: _wunsch.text.trim(),
      striche: _zeichen,
      vonHand: _hand != null,
      material: _material,
    );
    bool ok;
    try {
      ok = await SigillenBuch.sichere(s);
    } catch (e) {
      debugPrint('Sigille: $e');
      ok = false;
    }
    _speichert = false;
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Bitte versuch es '
              'noch einmal.')));
      return;
    }
    await _wunsch.fertig();
    if (!mounted) return;
    unawaited(Navigator.pushReplacement<void, void>(
        context, MaterialPageRoute<void>(builder: (_) => SigilleScreen(s))));
  }

  @override
  Widget build(BuildContext context) {
    final rest = _rest;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Eine Sigille machen',
        children: [
          const WissenTitel('1. Dein Wunsch'),
          const Text('Schreib ihn als kurzen Satz, so als wäre er schon wahr.',
              style: geburtText),
          const SizedBox(height: 10),
          TextField(
            controller: _wunsch,
            maxLength: 160,
            minLines: 1,
            maxLines: 4,
            style: geburtText,
            textCapitalization: TextCapitalization.sentences,
            decoration: _feld('Zum Beispiel: Ich finde eine Arbeit, die mir '
                'Freude macht'),
          ),
          if (rest.isEmpty && _wunsch.text.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
                'Dein Satz braucht mindestens einen Buchstaben von A bis Z.',
                style: geburtKlein),
          ],
          if (rest.isNotEmpty) ...[
            const WissenTitel('2. Was übrig bleibt'),
            const Text('Jeder Buchstabe zählt nur einmal.', style: geburtText),
            const SizedBox(height: 10),
            _buchstaben(rest),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Auch die Vokale streichen', style: geburtText),
              subtitle: const Text('Das Zeichen wird dann einfacher.',
                  style: geburtKlein),
              value: _ohneVokale,
              onChanged: (v) => setState(() {
                _ohneVokale = v;
                _rechne();
              }),
            ),
            const WissenTitel('3. Dein Zeichen'),
            LayoutBuilder(
              builder: (context, c) => Center(
                child: RepaintBoundary(
                  key: _bild,
                  child: SigillenBild(
                    striche: _zeichen,
                    material: _material,
                    vonHand: _hand != null,
                    groesse: math.min(c.maxWidth, 420),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_hand == null) ...[
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final a in SigillenArt.values)
                  ChoiceChip(
                    label: Text(a.titel),
                    selected: _art == a,
                    onSelected: (_) => setState(() {
                      _art = a;
                      _rechne();
                    }),
                  ),
              ]),
              Wrap(spacing: 8, children: [
                TextButton.icon(
                  style: _leise,
                  onPressed: () => setState(() {
                    _saat++;
                    _rechne();
                  }),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text('Andere Form'),
                ),
                TextButton.icon(
                  style: _leise,
                  onPressed: _zeichne,
                  icon: const Icon(Icons.gesture, size: 20),
                  label: const Text('Selbst zeichnen'),
                ),
              ]),
            ] else
              Wrap(spacing: 8, children: [
                TextButton.icon(
                  style: _leise,
                  onPressed: _zeichne,
                  icon: const Icon(Icons.gesture, size: 20),
                  label: const Text('Neu zeichnen'),
                ),
                TextButton.icon(
                  style: _leise,
                  onPressed: () => setState(() {
                    _hand = null;
                    _rechne();
                  }),
                  icon: const Icon(Icons.auto_awesome, size: 20),
                  label: const Text('Lieber vorschlagen lassen'),
                ),
              ]),
            const WissenTitel('4. Woraus es gemacht ist'),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final m in SigillenMaterial.values)
                ChoiceChip(
                  label: Text(m.titel),
                  selected: _material == m,
                  onSelected: (_) => setState(() => _material = m),
                ),
            ]),
            const SizedBox(height: 16),
            FilledButton(
              style: _knopf,
              onPressed: _sichere,
              child: const Text('Diese Sigille behalten'),
            ),
            TextButton.icon(
              style: _leise,
              onPressed: () => _teile(context, _bild),
              icon: const Icon(Icons.ios_share, size: 20),
              label: const Text('Als Bild teilen'),
            ),
          ],
        ],
      ),
    );
  }

  /// The sentence, what falls away is struck out.
  Widget _buchstaben(List<String> rest) {
    final schon = <String>{};
    return Semantics(
      label: 'Es bleiben: ${rest.join(', ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: 7,
        runSpacing: 4,
        children: [
          for (final c in sigillenBuchstaben(_wunsch.text))
            _buchstabe(c, rest.contains(c) && schon.add(c)),
        ],
      ),
    );
  }

  Widget _buchstabe(String c, bool bleibt) => Text(
        c,
        style: TextStyle(
          fontSize: 20,
          color: bleibt ? geburtAkzent : Colors.white38,
          fontWeight: bleibt ? FontWeight.w700 : FontWeight.w400,
          decoration: bleibt ? null : TextDecoration.lineThrough,
          decorationColor: Colors.white54,
        ),
      );
}

/// One kept sigil: load it, let it rest, look back.
class SigilleScreen extends StatefulWidget {
  const SigilleScreen(this.sigille, {super.key, this.jetzt});
  final Sigille sigille;

  /// For pictures and tests.
  final DateTime? jetzt;

  @override
  State<SigilleScreen> createState() => _SigilleScreenState();
}

class _SigilleScreenState extends State<SigilleScreen> {
  late Sigille _s = widget.sigille;
  late final _rueck = TextEditingController(text: widget.sigille.rueckblick);
  final _bild = GlobalKey();
  bool _wach = false;

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  void dispose() {
    _rueck.dispose();
    super.dispose();
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<bool> _sichere(Sigille neu) async {
    bool ok;
    try {
      ok = await SigillenBuch.sichere(neu);
    } catch (e) {
      debugPrint('Sigille: $e');
      ok = false;
    }
    if (!mounted) return ok;
    if (ok) {
      setState(() => _s = neu);
    } else {
      _sag('Das Speichern hat nicht geklappt. Bitte versuch es noch einmal.');
    }
    return ok;
  }

  Future<bool> _frage(String titel, String text, String ja) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(titel),
          content: Text(text),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Abbrechen')),
            TextButton(
                onPressed: () => Navigator.pop(c, true), child: Text(ja)),
          ],
        ),
      ) ??
      false;

  Future<void> _ladeAuf() async {
    final fertig = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
            builder: (_) => SigilleRitualScreen(sigille: _s)));
    if (fertig != true || !mounted) return;
    final tage = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF16121C),
      isScrollControlled: true,
      builder: _wannZurueck,
    );
    if (!mounted) return;
    final j = _jetzt;
    final ok = await _sichere(_s.mit(
      geladenAm: j,
      ruhtBis: tage == null ? null : DateTime(j.year, j.month, j.day + tage),
    ));
    if (ok && tage != null && mounted) {
      setState(() => _wach = false);
      _sag('Deine Sigille ruht jetzt.');
    }
  }

  Widget _wannZurueck(BuildContext c) {
    Widget wahl(int tage, String text) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule, color: geburtAkzent),
          title: Text(text, style: geburtText),
          onTap: () => Navigator.pop(c, tage),
        );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Jetzt vergiss sie',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
                'Für Spare gehört das Vergessen dazu. Die App versteckt '
                'Zeichen und Wunsch für dich. Wann möchtest du zurückschauen?',
                style: geburtText),
            wahl(7, 'In einer Woche'),
            wahl(28, 'In vier Wochen'),
            wahl(90, 'In drei Monaten'),
          ],
        ),
      ),
    );
  }

  Future<void> _loesche() async {
    if (!await _frage('Sigille löschen?',
        'Zeichen und Wunsch sind dann für immer weg.', 'Löschen')) {
      return;
    }
    await SigillenBuch.loesche(_s.id);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _wecke() async {
    final ja = await _frage(
        'Jetzt schon ansehen?',
        'Dann siehst du Zeichen und Wunsch wieder. Ruhen darf sie danach '
            'weiter.',
        'Ansehen');
    if (ja && mounted) setState(() => _wach = true);
  }

  Future<void> _merke() async {
    FocusScope.of(context).unfocus();
    final ok = await _sichere(_s.mit(rueckblick: _rueck.text.trim()));
    if (ok && mounted) _sag('Dein Rückblick ist gespeichert.');
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Deine Sigille',
          children: _s.ruht(_jetzt) && !_wach ? _ruhend() : _offen(),
        ),
      );

  List<Widget> _ruhend() => [
        const SizedBox(height: 40),
        const Icon(Icons.nights_stay, size: 48, color: Colors.white54),
        const SizedBox(height: 16),
        Text('Sie ruht bis zum ${datumLang(_s.ruhtBis!)}.',
            textAlign: TextAlign.center,
            style: geburtText.copyWith(fontSize: 19)),
        const SizedBox(height: 8),
        const Text(
            'Du musst nichts tun. Wenn du den Wunsch vergessen hast, umso '
            'besser.',
            textAlign: TextAlign.center,
            style: geburtText),
        const SizedBox(height: 20),
        Center(
          child: TextButton(
            style: _leise,
            onPressed: _wecke,
            child: const Text('Trotzdem ansehen'),
          ),
        ),
      ];

  List<Widget> _offen() {
    final faellig = _s.faellig(_jetzt);
    return [
      LayoutBuilder(
        builder: (context, c) => Center(
          child: RepaintBoundary(
            key: _bild,
            child: SigillenBild(
              striche: _s.striche,
              material: _s.material,
              vonHand: _s.vonHand,
              groesse: math.min(c.maxWidth, 420),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      ZeichenKarte(titel: 'Dein Wunsch', wert: _s.wunsch, children: [
        Text('Aufgeschrieben am ${datumLang(_s.am)}', style: geburtKlein),
        if (_s.geladenAm != null)
          Text('Aufgeladen am ${datumLang(_s.geladenAm!)}', style: geburtKlein),
      ]),
      if (faellig || _s.ergebnis != null) ...[
        const WissenTitel('Was ist daraus geworden?'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final e in SigillenErgebnis.values)
            ChoiceChip(
              label: Text(e.titel),
              selected: _s.ergebnis == e,
              onSelected: (_) =>
                  _sichere(_s.mit(ergebnis: e, rueckblick: _rueck.text.trim())),
            ),
        ]),
        const SizedBox(height: 10),
        TextField(
          controller: _rueck,
          maxLength: 600,
          minLines: 2,
          maxLines: 6,
          style: geburtText,
          textCapitalization: TextCapitalization.sentences,
          decoration: _feld('Was ist seitdem passiert? Was hast du selbst '
              'dafür getan?'),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: _leise,
            onPressed: _merke,
            child: const Text('Rückblick speichern'),
          ),
        ),
      ],
      SpiritForYou(
        meaning: switch (_s.ergebnis) {
          SigillenErgebnis.ja =>
            'Etwas, das dir wichtig war, ist da. Schau, was du selbst dafür '
                'getan hast. Das kannst du wieder.',
          SigillenErgebnis.teils =>
            'Ein Teil ist da. Vielleicht reicht er, vielleicht ist der Rest '
                'dein nächster Schritt.',
          SigillenErgebnis.nein =>
            'Es ist noch nicht so weit, oder der Wunsch hat sich geändert. '
                'Beides ist in Ordnung.',
          null => 'Du hast deinem Wunsch eine Form gegeben. Damit weißt du, '
              'was du willst, und musst nicht ständig daran denken.',
        },
        today: _s.ergebnis == null
            ? 'Tu eine kleine Sache, die deinem Wunsch hilft. Danach lass ihn '
                'los.'
            : 'Schreib einen neuen Satz auf, der heute zu dir passt.',
      ),
      const SizedBox(height: 14),
      if (_s.ergebnis == null && !faellig)
        FilledButton(
          style: _knopf,
          onPressed: _ladeAuf,
          child: Text(_s.geladenAm == null
              ? 'Aufladen und loslassen'
              : 'Noch einmal aufladen'),
        ),
      Wrap(spacing: 8, children: [
        TextButton.icon(
          style: _leise,
          onPressed: () => _teile(context, _bild),
          icon: const Icon(Icons.ios_share, size: 20),
          label: const Text('Als Bild teilen'),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
              foregroundColor: Colors.white70, minimumSize: const Size(48, 48)),
          onPressed: _loesche,
          icon: const Icon(Icons.delete_outline_rounded, size: 20),
          label: const Text('Löschen'),
        ),
      ]),
    ];
  }
}
