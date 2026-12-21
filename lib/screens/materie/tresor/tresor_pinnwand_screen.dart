// The investigator's pinboard: entries, people, pictures and notes as cards,
// red threads between them. Stored per person; a shared board is open to
// everyone who may see the Tresor and changes show up live.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_netz_screen.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

const _faden = Color(0xFFD9473F);
const _kork = Color(0xFF1E1913);

/// Pins one entry or person to a board the person picks; a new board is
/// made when there is none.
Future<void> tresorAnPinnwand(BuildContext context, String art, String ref,
    {TresorService? service}) async {
  final s = service ?? TresorService.instance;
  try {
    final ich = await s.ich();
    final alle = await s.bretter();
    final meine = [
      for (final b in alle)
        if (b.besitzer == ich || b.geteilt) b,
    ];
    if (!context.mounted) return;
    final brett = meine.isEmpty
        ? await s.brettAnlegen('Meine Ermittlung')
        : meine.length == 1
            ? meine.first
            : await showModalBottomSheet<TresorBrett>(
                context: context,
                backgroundColor: tresorFlaeche,
                builder: (c) => SafeArea(
                  child: ListView(shrinkWrap: true, children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
                      child: Text('An welche Pinnwand?', style: verborgenName),
                    ),
                    for (final b in meine)
                      ListTile(
                        leading: Icon(
                            b.geteilt
                                ? Icons.group_rounded
                                : Icons.push_pin_rounded,
                            color: verborgenGold),
                        title: Text(b.titel),
                        subtitle:
                            Text(b.geteilt ? 'Gemeinsam' : 'Nur für dich'),
                        onTap: () => Navigator.pop(c, b),
                      ),
                  ]),
                ),
              );
    if (brett == null) return;
    final da = await s.zettel(brett.id);
    final p = tresorNeuerPlatz(da);
    await s.zettelAnlegen(brett.id, art, ref: ref, x: p[0], y: p[1]);
    if (context.mounted) {
      tresorMeldung(context, 'An die Pinnwand „${brett.titel}“ geheftet.');
    }
  } on TresorFehler catch (e) {
    if (context.mounted) tresorMeldung(context, e.text);
  }
}

class TresorPinnwandListeScreen extends StatefulWidget {
  const TresorPinnwandListeScreen(
      {super.key, this.akten, this.service, this.bretter, this.ich});
  final List<TresorAkte>? akten;
  final TresorService? service;

  /// Boards and own id for preview pictures.
  final List<TresorBrett>? bretter;
  final String? ich;

  @override
  State<TresorPinnwandListeScreen> createState() => _ListeState();
}

class _ListeState extends State<TresorPinnwandListeScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  List<TresorBrett>? _bretter;
  String _ich = '';
  String? _fehler;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    if (widget.bretter != null) {
      setState(() {
        _bretter = widget.bretter;
        _ich = widget.ich ?? '';
      });
      return;
    }
    try {
      final ich = await _service.ich();
      final b = await _service.bretter();
      if (mounted) {
        setState(() {
          _ich = ich;
          _bretter = b;
          _fehler = null;
        });
      }
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  Future<void> _neu() async {
    final name = TextEditingController();
    var geteilt = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setD) => AlertDialog(
          title: const Text('Neue Pinnwand'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: name,
              autofocus: true,
              maxLength: 80,
              decoration:
                  const InputDecoration(labelText: 'Name der Ermittlung'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: geteilt,
              onChanged: (v) => setD(() => geteilt = v),
              title: const Text('Gemeinsam ermitteln'),
              subtitle: const Text(
                  'Alle mit Zugang zum Tresor sehen sie und können mitarbeiten.'),
            ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Anlegen')),
          ],
        ),
      ),
    );
    final titel = name.text;
    name.dispose();
    if (ok != true) return;
    try {
      final b = await _service.brettAnlegen(titel, geteilt: geteilt);
      if (!mounted) return;
      await _oeffnen(b);
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    }
  }

  Future<void> _oeffnen(TresorBrett b) async {
    await Navigator.push<void>(
        context,
        MaterialPageRoute(
            builder: (_) => TresorPinnwandScreen(b,
                akten: widget.akten, service: widget.service, ich: _ich)));
    if (widget.bretter == null) unawaited(_laden());
  }

  @override
  Widget build(BuildContext context) {
    final b = _bretter;
    final meine = [
      for (final x in b ?? const <TresorBrett>[])
        if (x.besitzer == _ich) x
    ];
    final andere = [
      for (final x in b ?? const <TresorBrett>[])
        if (x.besitzer != _ich) x
    ];
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Pinnwand',
      grund: tresorGrund,
      onRefresh: widget.bretter == null ? _laden : null,
      children: [
        const Text(
            'Hefte Akten, Personen, Bilder und Notizen an und verbinde sie mit '
            'roten Fäden. Eine gemeinsame Pinnwand sehen alle, die den Tresor '
            'öffnen dürfen.',
            style: verborgenSub),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => unawaited(_neu()),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Neue Pinnwand'),
        ),
        if (_fehler != null) ...[
          const SizedBox(height: 16),
          Text(_fehler!, style: verborgenText),
        ] else if (b == null)
          tresorLaden
        else ...[
          const TresorTitel('Meine Pinnwände'),
          if (meine.isEmpty)
            const Text('Noch keine. Leg oben die erste an.',
                style: verborgenSub),
          for (final x in meine) _zeile(x),
          const TresorTitel('Gemeinsam ermitteln'),
          if (andere.isEmpty)
            const Text('Noch hat niemand eine Pinnwand geteilt.',
                style: verborgenSub),
          for (final x in andere) _zeile(x),
        ],
      ],
    );
  }

  Widget _zeile(TresorBrett b) => VerborgenZeile(
        titel: b.titel,
        satz: [
          if (b.besitzer != _ich)
            'von ${b.besitzerName.isEmpty ? 'jemandem' : b.besitzerName}',
          b.geteilt ? 'gemeinsam' : 'nur für dich',
          if (b.geaendert != null) 'zuletzt ${_datum(b.geaendert!)}',
        ].join(' · '),
        onTap: () => unawaited(_oeffnen(b)),
      );
}

String _datum(DateTime d) {
  final l = d.toLocal();
  String zwei(int n) => n.toString().padLeft(2, '0');
  return '${zwei(l.day)}.${zwei(l.month)}.${l.year}';
}

class TresorPinnwandScreen extends StatefulWidget {
  const TresorPinnwandScreen(this.brett,
      {super.key,
      this.akten,
      this.personen,
      this.service,
      this.ich = '',
      this.zettel,
      this.faeden});
  final TresorBrett brett;
  final List<TresorAkte>? akten;
  final List<TresorPerson>? personen;
  final TresorService? service;
  final String ich;

  /// Fixed cards and threads for preview pictures; edits stay on the screen.
  final List<TresorZettel>? zettel;
  final List<TresorFaden>? faeden;

  @override
  State<TresorPinnwandScreen> createState() => _BrettState();
}

class _BrettState extends State<TresorPinnwandScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  bool get _vorschau => widget.zettel != null;

  late bool _geteilt = widget.brett.geteilt;
  List<TresorZettel> _zettel = const [];
  List<TresorFaden> _faeden = const [];
  Map<String, TresorAkte> _akten = const {};
  Map<String, TresorPerson> _personen = const {};

  /// Places while a card is dragged, before they are saved.
  final _ziehen = <String, Offset>{};

  /// Pictures from other places, loaded only after a tap.
  final _fremdGeladen = <String>{};
  StreamSubscription<List<TresorZettel>>? _zAbo;
  StreamSubscription<List<TresorFaden>>? _fAbo;
  bool _fadenModus = false;
  String? _fadenStart;
  String? _fehler;
  int _neueNummer = 0;

  bool get _besitzer => widget.brett.besitzer == widget.ich;

  @override
  void initState() {
    super.initState();
    if (_vorschau) {
      _zettel = widget.zettel!;
      _faeden = widget.faeden ?? const [];
    } else {
      _zAbo = _service.zettelStrom(widget.brett.id).listen(
          (z) => setState(() => _zettel = z),
          onError: (Object _) => _netzFehler());
      _fAbo = _service.faedenStrom(widget.brett.id).listen(
          (f) => setState(() => _faeden = f),
          onError: (Object _) => _netzFehler());
    }
    unawaited(_verzeichnis());
  }

  void _netzFehler() {
    if (mounted) {
      setState(() => _fehler =
          'Die Pinnwand ist gerade nicht erreichbar. Bitte prüfe dein Internet.');
    }
  }

  Future<void> _verzeichnis() async {
    try {
      final akten = widget.akten ?? await _service.eintraege();
      final personen = widget.personen ?? await _service.personen();
      if (!mounted) return;
      setState(() {
        _akten = {for (final a in akten) a.id: a};
        _personen = tresorPersonenVerzeichnis(personen, akten);
      });
    } on TresorFehler {
      // Cards still show; titles of missing entries say so.
    }
  }

  @override
  void dispose() {
    unawaited(_zAbo?.cancel());
    unawaited(_fAbo?.cancel());
    super.dispose();
  }

  Future<void> _tun(Future<void> Function() f) async {
    try {
      await f();
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    }
  }

  // ── Changing the board ──────────────────────────────────────────────────

  Future<void> _anheften(String art,
      {String ref = '', String text = ''}) async {
    final p = tresorNeuerPlatz(_zettel);
    if (_vorschau) {
      setState(() => _zettel = [
            ..._zettel,
            TresorZettel(
                id: 'neu${_neueNummer++}',
                art: art,
                ref: ref,
                text: text,
                x: p[0],
                y: p[1]),
          ]);
      return;
    }
    await _tun(() => _service.zettelAnlegen(widget.brett.id, art,
        ref: ref, text: text, x: p[0], y: p[1]));
  }

  void _fremdLaden(String id) => setState(() => _fremdGeladen.add(id));

  void _verschiebe(TresorZettel z, Offset d) {
    final alt = _ziehen[z.id] ?? Offset(z.x, z.y);
    setState(() => _ziehen[z.id] =
        Offset(tresorAufBrett(alt.dx + d.dx), tresorAufBrett(alt.dy + d.dy)));
  }

  void _abgelegt(TresorZettel z) {
    final p = _ziehen[z.id];
    if (p == null) return;
    setState(() {
      _zettel = [
        for (final x in _zettel) x.id == z.id ? x.verschoben(p.dx, p.dy) : x,
      ];
      _ziehen.remove(z.id);
    });
    if (!_vorschau)
      unawaited(_tun(() => _service.zettelVerschieben(z.id, p.dx, p.dy)));
  }

  void _zettelTipp(TresorZettel z) {
    if (!_fadenModus) {
      unawaited(_zettelMenue(z));
      return;
    }
    final start = _fadenStart;
    if (start == null) {
      setState(() => _fadenStart = z.id);
      return;
    }
    setState(() => _fadenStart = null);
    if (!tresorFadenErlaubt(_faeden, start, z.id)) {
      tresorMeldung(context, 'Diese beiden Karten sind schon verbunden.');
      return;
    }
    if (_vorschau) {
      setState(() => _faeden = [
            ..._faeden,
            TresorFaden('f${_neueNummer++}', start, z.id)
          ]);
    } else {
      unawaited(
          _tun(() => _service.fadenAnlegen(widget.brett.id, start, z.id)));
    }
  }

  Future<void> _zettelMenue(TresorZettel z) async {
    final titel = tresorZettelTitel(z, _akten, _personen);
    final akte = z.art == 'akte' ? _akten[z.ref] : null;
    final person = z.art == 'person' ? _personen[z.ref] : null;
    final was = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: tresorFlaeche,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(titel, style: verborgenName),
          ),
          if (akte != null)
            ListTile(
              leading: const Icon(Icons.description_rounded),
              title: const Text('Akte öffnen'),
              onTap: () => Navigator.pop(c, 'akte'),
            ),
          if (person != null)
            ListTile(
              leading: const Icon(Icons.hub_rounded),
              title: const Text('Im Personennetz zeigen'),
              onTap: () => Navigator.pop(c, 'netz'),
            ),
          ListTile(
            leading: const Icon(Icons.edit_rounded),
            title: Text(z.art == 'notiz' ? 'Notiz ändern' : 'Bemerkung ändern'),
            onTap: () => Navigator.pop(c, 'text'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('Von der Pinnwand nehmen'),
            onTap: () => Navigator.pop(c, 'weg'),
          ),
        ]),
      ),
    );
    if (!mounted || was == null) return;
    switch (was) {
      case 'akte':
        verborgenGeh(context, TresorAkteScreen(akte!, service: widget.service));
      case 'netz':
        verborgenGeh(context,
            TresorNetzScreen(start: person!.id, service: widget.service));
      case 'text':
        final t =
            await _textFragen(z.art == 'notiz' ? 'Notiz' : 'Bemerkung', z.text);
        if (t == null) return;
        if (_vorschau) {
          setState(() => _zettel = [
                for (final x in _zettel)
                  x.id == z.id
                      ? TresorZettel(
                          id: x.id,
                          art: x.art,
                          ref: x.ref,
                          text: t,
                          x: x.x,
                          y: x.y)
                      : x,
              ]);
        } else {
          await _tun(() => _service.zettelText(z.id, t));
        }
      case 'weg':
        if (_vorschau) {
          setState(() {
            _zettel = [
              for (final x in _zettel)
                if (x.id != z.id) x
            ];
            _faeden = [
              for (final f in _faeden)
                if (f.von != z.id && f.zu != z.id) f,
            ];
          });
        } else {
          await _tun(() => _service.zettelLoeschen(z.id));
        }
    }
  }

  Future<String?> _textFragen(String titel, String alt,
      {String? hinweis}) async {
    final feld = TextEditingController(text: alt);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titel),
        content: TextField(
          controller: feld,
          autofocus: true,
          maxLength: 1000,
          maxLines: 4,
          minLines: 1,
          decoration: InputDecoration(hintText: hinweis),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Abbrechen')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Speichern')),
        ],
      ),
    );
    final t = feld.text.trim();
    feld.dispose();
    return ok == true ? t : null;
  }

  Future<void> _hinzufuegen() async {
    final was = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: tresorFlaeche,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text('Was willst du anheften?', style: verborgenName),
          ),
          for (final e in const [
            ['akte', 'Eine Akte'],
            ['person', 'Eine Person'],
            ['notiz', 'Eine Notiz'],
            ['bild', 'Ein Bild aus dem Netz'],
          ])
            ListTile(
              leading: Icon(switch (e[0]) {
                'akte' => Icons.description_rounded,
                'person' => Icons.person_rounded,
                'bild' => Icons.image_outlined,
                _ => Icons.sticky_note_2_rounded,
              }),
              title: Text(e[1]),
              onTap: () => Navigator.pop(c, e[0]),
            ),
        ]),
      ),
    );
    if (!mounted || was == null) return;
    switch (was) {
      case 'akte':
        final id = await _waehlen([
          for (final a in _akten.values) [a.id, a.titel, a.kopfzeile],
        ], 'Akte suchen');
        if (id != null) await _anheften('akte', ref: id);
      case 'person':
        final pid = await _waehlen([
          for (final p in _personen.values)
            [p.id, p.name, p.rolle.isEmpty ? '' : p.rolle],
        ], 'Person suchen');
        if (pid != null) await _anheften('person', ref: pid);
      case 'notiz':
        final t = await _textFragen('Neue Notiz', '',
            hinweis: 'Was ist dir aufgefallen?');
        if (t != null && t.isNotEmpty) await _anheften('notiz', text: t);
      case 'bild':
        final url = await _textFragen('Bild aus dem Netz', '',
            hinweis: 'Adresse, beginnt mit https://');
        if (url == null || url.isEmpty) return;
        if (!tresorBildErlaubt(url)) {
          if (mounted) {
            tresorMeldung(
                context,
                'Bilder gehen nur von Wikimedia, archive.org oder der '
                'Weltenbibliothek, immer mit https://.');
          }
          return;
        }
        await _anheften('bild', ref: url);
    }
  }

  /// Picks one from a list with a search field; each row is id, title, line.
  Future<String?> _waehlen(List<List<String>> reihen, String titel) {
    reihen.sort((a, b) => a[1].toLowerCase().compareTo(b[1].toLowerCase()));
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: tresorFlaeche,
      builder: (c) => _Auswahl(reihen, titel),
    );
  }

  Future<void> _teilen(bool an) async {
    setState(() => _geteilt = an);
    if (_vorschau) return;
    try {
      await _service.brettTeilen(widget.brett.id, an);
      if (mounted) {
        tresorMeldung(
            context,
            an
                ? 'Alle mit Zugang zum Tresor können jetzt mitermitteln.'
                : 'Die Pinnwand ist wieder nur für dich.');
      }
    } on TresorFehler catch (e) {
      if (mounted) {
        setState(() => _geteilt = !an);
        tresorMeldung(context, e.text);
      }
    }
  }

  Future<void> _loeschen() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Pinnwand löschen?'),
        content: Text(
            '„${widget.brett.titel}“ mit allen Karten und Fäden wird gelöscht. '
            'Das lässt sich nicht rückgängig machen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ok != true || _vorschau) return;
    try {
      await _service.brettLoeschen(widget.brett.id);
      if (mounted) Navigator.pop(context);
    } on TresorFehler catch (e) {
      if (mounted) tresorMeldung(context, e.text);
    }
  }

  Future<void> _faedenZeigen() async {
    final namen = {
      for (final z in _zettel) z.id: tresorZettelTitel(z, _akten, _personen),
    };
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: tresorFlaeche,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text('Karten und Fäden', style: verborgenName),
          ),
          for (final z in _zettel)
            ListTile(
              title: Text(namen[z.id] ?? ''),
              subtitle: Text(tresorZettelArten[z.art] ?? z.art),
              onTap: () {
                Navigator.pop(c);
                unawaited(_zettelMenue(z));
              },
            ),
          if (_faeden.isNotEmpty) const Divider(),
          for (final f in _faeden)
            ListTile(
              leading: const Icon(Icons.link_rounded, color: _faden),
              title: Text('${namen[f.von] ?? '?'} – ${namen[f.zu] ?? '?'}'),
              trailing: IconButton(
                tooltip: 'Faden lösen',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () {
                  Navigator.pop(c);
                  if (_vorschau) {
                    setState(() => _faeden = [
                          for (final x in _faeden)
                            if (x.id != f.id) x
                        ]);
                  } else {
                    unawaited(_tun(() => _service.fadenLoeschen(f.id)));
                  }
                },
              ),
            ),
        ]),
      ),
    );
  }

  // ── Drawing ─────────────────────────────────────────────────────────────

  Offset _platz(TresorZettel z) => _ziehen[z.id] ?? Offset(z.x, z.y);

  @override
  Widget build(BuildContext context) {
    final orte = {for (final z in _zettel) z.id: _platz(z)};
    return WBScaffold(
      world: WBWorld.materie,
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        title: widget.brett.titel,
        actions: [
          IconButton(
            tooltip: 'Alle Karten und Fäden als Liste',
            onPressed: () => unawaited(_faedenZeigen()),
            icon: const Icon(Icons.layers_rounded),
          ),
          if (_besitzer) ...[
            IconButton(
              tooltip:
                  _geteilt ? 'Nicht mehr gemeinsam' : 'Gemeinsam ermitteln',
              onPressed: () => unawaited(_teilen(!_geteilt)),
              icon: Icon(_geteilt ? Icons.group_rounded : Icons.lock_rounded,
                  color: _geteilt ? verborgenGold : null),
            ),
            IconButton(
              tooltip: 'Pinnwand löschen',
              onPressed: () => unawaited(_loeschen()),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFE7C15A),
        foregroundColor: const Color(0xFF1C1405),
        onPressed: () => unawaited(_hinzufuegen()),
        icon: const Icon(Icons.push_pin_rounded),
        label: const Text('Anheften'),
      ),
      body: TresorWand(
          child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Row(children: [
              FilterChip(
                selected: _fadenModus,
                onSelected: (v) => setState(() {
                  _fadenModus = v;
                  _fadenStart = null;
                }),
                avatar: const Icon(Icons.link_rounded, size: 18, color: _faden),
                label: const Text('Faden ziehen'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    _fehler ??
                        (_fadenModus
                            ? _fadenStart == null
                                ? 'Tippe auf die erste Karte.'
                                : 'Jetzt auf die zweite Karte.'
                            : _geteilt
                                ? 'Gemeinsam · ${_zettel.length} Karten'
                                : '${_zettel.length} Karten · ziehen zum Verschieben'),
                    style: verborgenSub,
                    maxLines: 2),
              ),
            ]),
          ),
          Expanded(
            child: ClipRect(
              child: InteractiveViewer(
                constrained: false,
                minScale: 0.35,
                maxScale: 2.2,
                boundaryMargin: const EdgeInsets.all(120),
                child: SizedBox(
                  width: tresorBrettGroesse,
                  height: tresorBrettGroesse,
                  child: Stack(children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _FadenMaler(_faeden, orte)),
                    ),
                    for (final z in _zettel)
                      Positioned(
                        left: orte[z.id]!.dx,
                        top: orte[z.id]!.dy,
                        child: GestureDetector(
                          onTap: () => _zettelTipp(z),
                          onPanUpdate: _fadenModus
                              ? null
                              : (d) => _verschiebe(z, d.delta),
                          onPanEnd: _fadenModus ? null : (_) => _abgelegt(z),
                          child: _karte(z),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      )),
    );
  }

  Widget _karte(TresorZettel z) {
    final titel = tresorZettelTitel(z, _akten, _personen);
    final gewaehlt = _fadenStart == z.id;
    final akte = z.art == 'akte' ? _akten[z.ref] : null;
    final farbe = switch (z.art) {
      'notiz' => const Color(0xFFF3E3A3),
      'person' => const Color(0xFFE9E2D6),
      _ => const Color(0xFFF7F3EA),
    };
    final unter = switch (z.art) {
      'akte' => akte?.kopfzeile ?? '',
      'person' => _personen[z.ref]?.rolle ?? '',
      _ => z.art == 'notiz' ? '' : z.text,
    };
    return Semantics(
      button: true,
      label: '${tresorZettelArten[z.art]}: $titel',
      child: Container(
        width: tresorZettelBreite,
        constraints: const BoxConstraints(minHeight: tresorZettelHoehe),
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
        decoration: BoxDecoration(
          color: farbe,
          borderRadius: BorderRadius.circular(3),
          border: gewaehlt ? Border.all(color: _faden, width: 3) : null,
          boxShadow: const [
            BoxShadow(
                color: Color(0x88000000), blurRadius: 8, offset: Offset(2, 4)),
          ],
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (z.art == 'bild') _bild(z),
            if (z.art != 'notiz')
              Text(
                tresorZettelArten[z.art]!.toUpperCase(),
                style: const TextStyle(
                    color: Color(0xFF8A2B24),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1),
              ),
            Text(titel,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Color(0xFF1B1712),
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w600)),
            if (unter.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(unter,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: Color(0xFF5B5246), fontSize: 11)),
            ],
          ]),
          const Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: Center(
                child: Icon(Icons.push_pin_rounded, size: 18, color: _faden)),
          ),
        ]),
      ),
    );
  }
}

extension on _BrettState {
  /// A picture from a trusted place loads at once; any other address only
  /// after a tap, so a shared board cannot reveal who opened it.
  Widget _bild(TresorZettel z) {
    final leer = Container(
      height: 70,
      width: double.infinity,
      color: const Color(0x22000000),
      child: const Center(
          child: Icon(Icons.image_outlined, color: Colors.black45)),
    );
    if (!tresorBildErlaubt(z.ref) && !_fremdGeladen.contains(z.id)) {
      return Semantics(
        button: true,
        label: 'Bild von fremder Seite laden',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => _fremdLaden(z.id),
          child: Container(
            height: 70,
            width: double.infinity,
            padding: const EdgeInsets.all(6),
            color: const Color(0x22000000),
            child: const Center(
              child: Text('Bild von fremder Seite – antippen zum Laden',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF5B5246), fontSize: 11)),
            ),
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Image.network(
        z.ref,
        height: 70,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => leer,
      ),
    );
  }
}

class _FadenMaler extends CustomPainter {
  _FadenMaler(this.faeden, this.orte);
  final List<TresorFaden> faeden;
  final Map<String, Offset> orte;

  @override
  void paint(Canvas canvas, Size size) {
    // Cork: dark wood with a faint dot grid.
    canvas.drawRect(Offset.zero & size, Paint()..color = _kork);
    final punkt = Paint()..color = const Color(0x14FFFFFF);
    for (var x = 20.0; x < size.width; x += 40) {
      for (var y = 20.0; y < size.height; y += 40) {
        canvas.drawCircle(Offset(x, y), 1.2, punkt);
      }
    }
    final schatten = Paint()
      ..color = const Color(0x66000000)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;
    final faden = Paint()
      ..color = _faden
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    for (final f in faeden) {
      final a = orte[f.von];
      final b = orte[f.zu];
      if (a == null || b == null) continue;
      // From pin to pin, sagging a little like real thread.
      final p = a + const Offset(tresorZettelBreite / 2, 4);
      final q = b + const Offset(tresorZettelBreite / 2, 4);
      final mitte = Offset((p.dx + q.dx) / 2, (p.dy + q.dy) / 2 + 26);
      final pfad = Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(mitte.dx, mitte.dy, q.dx, q.dy);
      canvas.drawPath(pfad.shift(const Offset(1.5, 2.5)), schatten);
      canvas.drawPath(pfad, faden);
    }
  }

  @override
  bool shouldRepaint(_FadenMaler old) => true;
}

class _Auswahl extends StatefulWidget {
  const _Auswahl(this.reihen, this.titel);
  final List<List<String>> reihen;
  final String titel;

  @override
  State<_Auswahl> createState() => _AuswahlState();
}

class _AuswahlState extends State<_Auswahl> {
  String _suche = '';

  @override
  Widget build(BuildContext context) {
    final s = _suche.toLowerCase();
    final gezeigt = [
      for (final r in widget.reihen)
        if (s.isEmpty ||
            r[1].toLowerCase().contains(s) ||
            r[2].toLowerCase().contains(s))
          r,
    ];
    return SafeArea(
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: true,
                onChanged: (t) => setState(() => _suche = t),
                decoration: InputDecoration(
                  labelText: widget.titel,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: ListView(children: [
                for (final r in gezeigt)
                  ListTile(
                    title: Text(r[1]),
                    subtitle: r[2].isEmpty ? null : Text(r[2], maxLines: 1),
                    onTap: () => Navigator.pop(context, r[0]),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
