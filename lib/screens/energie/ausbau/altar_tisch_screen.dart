// Arranging one altar: drag things over the table, light candles.

import 'dart:async';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/altar.dart';
import '../../../services/energie/altar.dart';
import '../../../services/spirit_share.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import 'altar_szene_screen.dart';

class AltarTischScreen extends StatefulWidget {
  const AltarTischScreen(this.altar, {super.key, this.jetzt, this.gewaehlt});

  final Altar altar;

  /// Fixed moment and chosen thing for pictures and tests.
  final DateTime? jetzt;
  final String? gewaehlt;

  @override
  State<AltarTischScreen> createState() => _AltarTischScreenState();
}

class _AltarTischScreenState extends State<AltarTischScreen> {
  late Altar _altar = widget.altar;
  late String? _gewaehlt = widget.gewaehlt;
  final _rahmen = GlobalKey();

  /// Finger to foot of the thing while dragging.
  Offset? _griff;
  Timer? _uhr;

  static final _knopf = FilledButton.styleFrom(
    backgroundColor: geburtAkzent,
    foregroundColor: const Color(0xFF16121C),
    minimumSize: const Size(48, 48),
  );
  static final _leise = TextButton.styleFrom(
      foregroundColor: geburtAkzent, minimumSize: const Size(48, 48));

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  AltarDing? get _ding {
    for (final d in _altar.dinge) {
      if (d.id == _gewaehlt) return d;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    if (widget.jetzt == null) {
      // The remaining time below the picture.
      _uhr = Timer.periodic(const Duration(seconds: 20), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _sag(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _sichere() async {
    var ok = false;
    try {
      ok = await AltarBuch.sichere(_altar);
    } catch (e) {
      debugPrint('Altar: $e');
    }
    if (!ok && mounted) _sag('Die letzte Änderung ließ sich nicht speichern.');
  }

  void _setze(Altar neu) {
    setState(() => _altar = neu);
    unawaited(_sichere());
  }

  // ── Dragging ────────────────────────────────────────────────────────────

  void _fasse(Offset p, double breite) {
    final d = AltarSzene.treffer(_altar, breite, p);
    if (d == null) return;
    final fuss = AltarSzene.flaeche(_altar, breite).bild(d.u, d.v);
    setState(() {
      _gewaehlt = d.id;
      _griff = fuss - p;
    });
  }

  void _ziehe(Offset p, double breite) {
    final d = _ding, g = _griff;
    if (d == null || g == null) return;
    final f = AltarSzene.flaeche(_altar, breite);
    // Above the back edge the table would run to the horizon.
    final ziel = p + g;
    final ort = f.tisch(Offset(ziel.dx, math.max(ziel.dy, f.bild(.5, 0).dy)));
    setState(() => _altar = _altar.ersetze(d.nach(ort.dx, ort.dy)));
  }

  void _lass() {
    if (_griff == null) return;
    _griff = null;
    unawaited(_sichere());
  }

  // ── Adding ──────────────────────────────────────────────────────────────

  Future<T?> _blatt<T>(String titel, Widget Function(BuildContext) inhalt) =>
      showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF16121C),
        builder: (c) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, 12 + MediaQuery.viewInsetsOf(c).bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(titel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  inhalt(c),
                ],
              ),
            ),
          ),
        ),
      );

  Future<void> _hinzu() async {
    if (_altar.dinge.length >= Altar.hoechstens) {
      _sag('Der Tisch ist voll. Nimm zuerst etwas weg.');
      return;
    }
    final art = await _blatt<AltarArt>(
        'Was möchtest du hinstellen?',
        (c) => Wrap(spacing: 8, runSpacing: 4, children: [
              for (final a in AltarArt.values)
                ActionChip(
                    label: Text(a.titel), onPressed: () => Navigator.pop(c, a)),
            ]));
    if (art == null || !mounted) return;
    final id = '${DateTime.now().microsecondsSinceEpoch}';
    var foto = '';
    if (art == AltarArt.foto) {
      foto = await _fotoDatei(id);
      if (foto.isEmpty || !mounted) return;
    }
    // Not exactly on top of the last one.
    final n = _altar.dinge.length;
    final neu = AltarDing(
        id: id,
        art: art,
        u: .5 + .28 * math.sin(n * 2.1),
        v: art.liegt ? .5 : .5 + .22 * math.cos(n * 1.7),
        foto: foto);
    _gewaehlt = id;
    _setze(_altar.mit(dinge: [..._altar.dinge, neu.nach(neu.u, neu.v)]));
  }

  Future<String> _fotoDatei(String id) async {
    if (kIsWeb) {
      _sag('Fotos gehen nur in der App auf dem Handy, nicht im Browser.');
      return '';
    }
    try {
      final p = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1000, imageQuality: 88);
      if (p == null) return '';
      final dir = await getApplicationDocumentsDirectory();
      final ziel = '${dir.path}/altar_$id.jpg';
      await File(p.path).copy(ziel);
      return ziel;
    } catch (e) {
      debugPrint('Altar: $e');
      if (mounted) _sag('Das Foto ging nicht auf. ${wbErrorText(e)}');
      return '';
    }
  }

  Future<void> _weg(AltarDing d) async {
    _gewaehlt = null;
    _setze(_altar.mit(dinge: [
      for (final x in _altar.dinge)
        if (x.id != d.id) x,
    ]));
    if (d.foto.isEmpty || kIsWeb) return;
    try {
      await File(d.foto).delete();
    } catch (_) {
      // Already gone.
    }
  }

  // ── Candles ─────────────────────────────────────────────────────────────

  Future<void> _anzuenden(AltarDing d) async {
    final text = TextEditingController();
    var minuten = 60;
    final ja = await _blatt<bool>(
      'Kerze anzünden',
      (c) => StatefulBuilder(
        builder: (c, setzen) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
                'Wofür soll sie brennen? Du kannst das auch leer '
                'lassen.',
                style: geburtText),
            const SizedBox(height: 10),
            TextField(
              controller: text,
              maxLength: 120,
              style: geburtText,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Zum Beispiel: für Oma',
                hintStyle: const TextStyle(color: Colors.white54),
                counterText: '',
                filled: true,
                fillColor: const Color(0xFF0E0D11),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Wie lange?', style: geburtText),
            Wrap(spacing: 8, children: [
              for (final e in altarBrenndauer.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: minuten == e.key,
                  onSelected: (_) => setzen(() => minuten = e.key),
                ),
            ]),
            const SizedBox(height: 6),
            const Text(
                'Sie brennt in echter Zeit herunter, auch wenn die App zu ist.',
                style: geburtKlein),
            const SizedBox(height: 14),
            FilledButton(
              style: _knopf,
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Anzünden'),
            ),
          ],
        ),
      ),
    );
    final anliegen = text.text.trim();
    // The sheet still shows the field while it slides away.
    unawaited(
        Future<void>.delayed(const Duration(milliseconds: 600), text.dispose));
    if (ja != true || !mounted) return;
    final jetzt = _jetzt;
    _setze(_altar
        .ersetze(d.mitLicht(AltarLicht(jetzt, minuten, anliegen)))
        .mit(anliegen: [
      if (anliegen.isNotEmpty) AltarAnliegen(jetzt, anliegen, minuten),
      ..._altar.anliegen.take(99),
    ]));
  }

  Future<void> _teile() async {
    if (_gewaehlt != null) {
      setState(() => _gewaehlt = null);
      await WidgetsBinding.instance.endOfFrame;
    }
    try {
      await shareSpiritImage(_rahmen, _altar.name);
    } catch (e) {
      debugPrint('Altar: $e');
      if (mounted) _sag('Teilen ging nicht. ${wbErrorText(e)}');
    }
  }

  Future<void> _raum() async {
    final id = await _blatt<String>(
        'Welcher Raum?',
        (c) => Column(children: [
              for (final r in altarRaeume)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(r.name, style: geburtText),
                  trailing: r.id == _altar.raum
                      ? const Icon(Icons.check_circle, color: geburtAkzent)
                      : null,
                  onTap: () => Navigator.pop(c, r.id),
                ),
            ]));
    if (id != null && mounted) _setze(_altar.mit(raum: id));
  }

  // ── Page ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBScaffold(
          world: WBWorld.energie,
          appBar: WBGlassAppBar(
              world: WBWorld.energie,
              title: _altar.name,
              actions: [
                IconButton(
                  tooltip: 'Bild teilen',
                  onPressed: _teile,
                  icon: const Icon(Icons.ios_share),
                ),
              ]),
          body: SafeArea(
            child: LayoutBuilder(builder: (context, c) {
              // The picture leaves room for the things below it.
              final breite =
                  math.min(c.maxWidth, c.maxHeight * .7 / altarSeiten);
              return Column(children: [
                RepaintBoundary(key: _rahmen, child: _szene(breite)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _ding == null ? _tisch() : _einzeln(_ding!),
                      ),
                    ),
                  ),
                ),
              ]);
            }),
          ),
        ),
      );

  Widget _szene(double breite) {
    final g = AltarSzene.groesse(breite);
    final f = AltarSzene.flaeche(_altar, breite);
    return SizedBox(
      width: g.width,
      height: g.height,
      child: Stack(children: [
        GestureDetector(
          onTapUp: (d) => setState(() => _gewaehlt =
              AltarSzene.treffer(_altar, breite, d.localPosition)?.id),
          onPanStart: (d) => _fasse(d.localPosition, breite),
          onPanUpdate: (d) => _ziehe(d.localPosition, breite),
          onPanEnd: (_) => _lass(),
          onPanCancel: _lass,
          child: AltarSzene(_altar,
              breite: breite, jetzt: widget.jetzt, gewaehlt: _gewaehlt),
        ),
        // For screen readers every thing is a button of its own.
        for (final d in _altar.folge)
          Positioned.fromRect(
            rect: AltarPlatz.von(d, f).rahmen,
            child: IgnorePointer(
              child: Semantics(
                button: true,
                selected: d.id == _gewaehlt,
                label: d.art.titel,
                onTap: () => setState(() => _gewaehlt = d.id),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ]),
    );
  }

  List<Widget> _tisch() {
    final jetzt = _jetzt;
    final n = _altar.brennen(jetzt);
    return [
      Text(AltarStimmung.jetzt(jetzt).worte, style: geburtKlein),
      const SizedBox(height: 4),
      Text(
          _altar.dinge.isEmpty
              ? 'Der Tisch ist noch leer. Stell etwas darauf.'
              : n == 0
                  ? 'Tippe etwas an oder zieh es über den Tisch. Bei einer '
                      'Kerze kannst du sie anzünden.'
                  : n == 1
                      ? 'Eine Kerze brennt.'
                      : '$n Kerzen brennen.',
          style: geburtText),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 4, children: [
        FilledButton.icon(
          style: _knopf,
          onPressed: _hinzu,
          icon: const Icon(Icons.add),
          label: const Text('Etwas hinstellen'),
        ),
        TextButton(
            style: _leise,
            onPressed: _raum,
            child: const Text('Raum wechseln')),
      ]),
    ];
  }

  List<Widget> _einzeln(AltarDing d) {
    final jetzt = _jetzt;
    final l = d.licht;
    final brennt = l?.brennt(jetzt) ?? false;
    final aus = l?.aus(jetzt) ?? false;
    return [
      Row(children: [
        Expanded(
          child: Text(d.art.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700)),
        ),
        if (!d.art.liegt && d.art != AltarArt.foto)
          IconButton(
            tooltip: 'Spiegeln',
            onPressed: () => _setze(_altar.ersetze(d.gedreht())),
            icon: const Icon(Icons.swap_horiz, color: Colors.white70),
          ),
        IconButton(
          tooltip: 'Wegnehmen',
          onPressed: () => _weg(d),
          icon: const Icon(Icons.delete_outline_rounded, color: Colors.white70),
        ),
        IconButton(
          tooltip: 'Fertig',
          onPressed: () => setState(() => _gewaehlt = null),
          icon: const Icon(Icons.check, color: geburtAkzent),
        ),
      ]),
      if (l != null) ...[
        if (l.anliegen.isNotEmpty) Text(l.anliegen, style: geburtText),
        Text(
            aus
                ? 'Diese Kerze ist heruntergebrannt.'
                : brennt
                    ? 'Sie brennt, ${altarRest(l.rest(jetzt))}.'
                    : 'Ausgeblasen, ${altarRest(l.rest(jetzt))} übrig.',
            style: geburtKlein),
        const SizedBox(height: 8),
      ],
      if (d.art.brennt)
        if (l == null)
          FilledButton.icon(
            style: _knopf,
            onPressed: () => _anzuenden(d),
            icon: const Icon(Icons.local_fire_department),
            label: const Text('Anzünden'),
          )
        else if (aus)
          FilledButton(
            style: _knopf,
            onPressed: () => _setze(_altar.ersetze(d.mitLicht(null))),
            child: const Text('Neue Kerze aufstellen'),
          )
        else
          FilledButton(
            style: _knopf,
            onPressed: () => _setze(_altar.ersetze(
                d.mitLicht(brennt ? l.ausblasen(jetzt) : l.wieder(jetzt)))),
            child: Text(brennt ? 'Ausblasen' : 'Wieder anzünden'),
          ),
      if (d.art.liegt)
        Wrap(spacing: 8, children: [
          for (final s in altarStoffe.keys)
            ChoiceChip(
              label: Text(s),
              selected: d.stoff == s,
              onSelected: (_) => _setze(_altar.ersetze(d.mitStoff(s))),
            ),
        ]),
      Row(children: [
        const Text('Größe', style: geburtKlein),
        Expanded(
          child: Slider(
            value: d.groesse,
            min: .6,
            max: 1.35,
            activeColor: geburtAkzent,
            semanticFormatterCallback: (v) => '${(v * 100).round()} Prozent',
            onChanged: (v) =>
                setState(() => _altar = _altar.ersetze(d.gross(v))),
            onChangeEnd: (_) => unawaited(_sichere()),
          ),
        ),
      ]),
      const Text('Zieh es mit dem Finger an seinen Platz.', style: geburtKlein),
    ];
  }
}
