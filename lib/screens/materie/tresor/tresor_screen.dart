// The Tresor: deep files of all four worlds. Everybody may stand in front of
// the door; only the root admin and the people he unlocks get in. The database
// checks that; this page only shows what it gets.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_look.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../data/tresor/tresor_raum.dart';
import '../../../data/tresor/tresor_stuecke.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/unified_world_map_screen.dart';
import 'tresor_analyse_screen.dart';
import 'tresor_epstein_screen.dart';
import 'tresor_ermitteln_screen.dart';
import 'tresor_ermittler_bausteine.dart';
import 'tresor_bausteine.dart';
import 'tresor_chat_screen.dart';
import 'tresor_faelle_screen.dart';
import 'tresor_folgen_screen.dart';
import 'tresor_fragen_screen.dart';
import 'tresor_geld_screen.dart';
import 'tresor_heft_screen.dart';
import 'tresor_mappe.dart';
import 'tresor_mitlesen_screen.dart';
import 'tresor_netz_screen.dart';
import 'tresor_panorama_screen.dart';
import 'tresor_pinnwand_screen.dart';
import 'tresor_raum.dart';
import 'tresor_stuecke_screen.dart';
import 'tresor_suche_screen.dart';
import 'tresor_tuer.dart';
import 'tresor_vergleich_screen.dart';
import 'tresor_zeitleiste_screen.dart';
import 'tresor_zeugen_screen.dart';
import 'tresor_zugang.dart';

export 'tresor_bausteine.dart' show tresorBelegFarbe;

const _rot = tresorRot;

class TresorScreen extends StatefulWidget {
  const TresorScreen(
      {super.key, this.eintraege, this.service, this.stand, this.heute});

  /// Fixed entries for preview pictures; skips the database.
  final List<TresorAkte>? eintraege;
  final TresorService? service;

  /// What was read, and the day, for preview pictures.
  final TresorFortschritt? stand;
  final DateTime? heute;

  /// In preview pictures the bells stay off the network.
  bool get vorschau => eintraege != null;

  @override
  State<TresorScreen> createState() => _TresorScreenState();
}

class _TresorScreenState extends State<TresorScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  List<TresorAkte>? _alle;
  String? _fehler;

  /// Set while the person stands in front of the closed door.
  TresorStatus? _zu;

  /// The door still opens on top of the page.
  bool _tuer = false;
  bool _drin = false;
  String? _welt;
  String? _art;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden({bool neu = false}) async {
    final fest = widget.eintraege;
    if (fest != null) {
      setState(() => _alle = fest);
      return;
    }
    final status = await _service.status();
    if (!mounted) return;
    if (status.fehler) {
      setState(() => _fehler =
          'Gerade keine Verbindung. Zieh die Seite nach unten, um es noch '
              'einmal zu versuchen.');
      return;
    }
    if (!status.darf) {
      setState(() => _zu = status);
      return;
    }
    setState(() {
      _zu = null;
      _tuer = !_drin;
      _drin = true;
    });
    unawaited(_service.fortschrittLaden());
    try {
      final liste = await _service.eintraege(neu: neu);
      if (mounted) {
        setState(() {
          _alle = liste;
          _fehler = null;
        });
      }
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alle = _alle;
    final zu = _zu;
    if (zu != null) {
      return WBScaffold(
        world: WBWorld.materie,
        appBar: WBGlassAppBar(world: WBWorld.materie, title: 'Tresor'),
        body: TresorVerschlossen(anfrage: zu.anfrage, service: widget.service),
      );
    }
    final seite = WBSubPage(
      world: WBWorld.materie,
      title: 'Tresor',
      grund: tresorGrund,
      onRefresh: () => _laden(neu: true),
      children: [
        if (_fehler != null)
          Text(_fehler!, style: verborgenText)
        else if (alle == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          ..._inhalt(alle),
      ],
    );
    return Stack(fit: StackFit.expand, children: [
      ExcludeSemantics(excluding: _tuer, child: seite),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _tuer
            ? TresorTuer(onFertig: () => setState(() => _tuer = false))
            : const SizedBox.shrink(),
      ),
    ]);
  }

  void _oeffne(TresorAkte e) => verborgenGeh(context,
      TresorAkteScreen(e, service: widget.service, vorschau: widget.vorschau));

  List<Widget> _inhalt(List<TresorAkte> alle) {
    final inWelt = tresorFiltern(alle, welt: _welt);
    final arten = tresorArtenIn(inWelt);
    final art = arten.contains(_art) ? _art : null;
    final gezeigt = tresorFiltern(inWelt, art: art);
    final woche = tresorAkteDerWoche(alle, widget.heute ?? DateTime.now());
    return [
      const Text(
          'Freigegebene Akten, Gerichtsunterlagen, Aufnahmen und Leaks aus '
          'allen vier Welten. Zu jeder Akte: was sie zeigt, was dagegen '
          'spricht, und das Original.',
          style: verborgenText),
      const SizedBox(height: 16),
      if (woche != null) ...[
        TresorWochenKarte(woche, onTap: () => _oeffne(woche)),
        const SizedBox(height: 14),
      ],
      _mitStand((stand) => TresorRangKarte(stand)),
      const SizedBox(height: 14),
      _werkzeuge(alle),
      const TresorTitel('Die Archivräume', oben: 26),
      const SizedBox(height: 6),
      _chips<String?>(
        [null, ...tresorWelten.keys],
        (w) => w == null ? 'Alle Welten' : tresorWelten[w]!,
        _welt,
        (w) => setState(() => _welt = w),
      ),
      const SizedBox(height: 6),
      _chips<String?>(
        [null, ...arten],
        (a) => a == null ? 'Alles' : tresorArten[a]!,
        art,
        (a) => setState(() => _art = a),
      ),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: Text('${gezeigt.length} Akten', style: verborgenSub)),
        const TresorTonKnopf(),
      ]),
      if (art == null && (_welt == null || _welt == 'materie')) ...[
        const SizedBox(height: 14),
        TresorRaumKarte(
            rubrik: 'Der Fall Epstein',
            raum: 'epstein',
            satz: 'Zeitleiste, Flüge, Geld, Prozesse und das ganze Archiv',
            hoehe: 210,
            onTap: () => verborgenGeh(
                context,
                TresorEpsteinScreen(service: widget.service, akten: [
                  for (final e in alle)
                    if (e.rubrik == tresorEpsteinRubrik) e
                ]))),
      ],
      for (final g in tresorGruppen(gezeigt))
        // Its files wait in the big room above.
        if (art != null || g.rubrik != tresorEpsteinRubrik) ...[
          const SizedBox(height: 14),
          // A kind picks files out of every room, so they are listed directly.
          if (art == null)
            TresorRaumKarte(
              rubrik: g.rubrik,
              satz: [
                if (_welt == null) tresorWelten[g.welt] ?? g.welt,
                g.eintraege.length == 1
                    ? '1 Akte'
                    : '${g.eintraege.length} Akten',
              ].join(' · '),
              onTap: () => verborgenGeh(
                  context,
                  TresorRaumScreen(g,
                      service: widget.service,
                      vorschau: widget.vorschau,
                      stand: widget.stand)),
            )
          else ...[
            TresorTitel(
                _welt == null
                    ? '${tresorWelten[g.welt] ?? g.welt} · ${g.rubrik}'
                    : g.rubrik,
                oben: 4),
            _mitStand((stand) => Column(children: [
                  for (final e in g.eintraege)
                    TresorAkteZeile(e,
                        gelesen: stand.gelesen.contains(e.id),
                        onTap: () => _oeffne(e)),
                ])),
          ],
        ],
    ];
  }

  /// Rebuilds when an entry was read.
  Widget _mitStand(Widget Function(TresorFortschritt stand) bauen) {
    final fest = widget.stand;
    if (fest != null || widget.vorschau) {
      return bauen(fest ?? const TresorFortschritt());
    }
    return ValueListenableBuilder<TresorFortschritt>(
      valueListenable: _service.fortschritt,
      builder: (_, stand, __) => bauen(stand),
    );
  }

  Widget _werkzeuge(List<TresorAkte> alle) {
    final s = widget.service;
    final werkzeuge = <Widget>[
      TresorWerkzeug(Icons.psychology_rounded, 'Frag den Tresor',
          'Antworten nur aus den Akten, mit Beleg',
          onTap: () => verborgenGeh(context, TresorFragenScreen(akten: alle))),
      TresorWerkzeug(Icons.hub_rounded, 'Personennetz',
          'Wer mit wem, jede Linie mit Beleg',
          onTap: () =>
              verborgenGeh(context, TresorNetzScreen(akten: alle, service: s))),
      TresorWerkzeug(
          Icons.timeline_rounded, 'Zeitleiste', 'Durch die Jahrzehnte wischen',
          onTap: () => verborgenGeh(
              context, TresorZeitleisteScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.map_rounded, 'Karte', 'Die Orte der Akten',
          onTap: () => verborgenGeh(
              context,
              UnifiedWorldMapScreen(
                  world: 'materie', tresorAkten: alle, tresorZuerst: true))),
      TresorWerkzeug(Icons.push_pin_rounded, 'Pinnwand',
          'Akten, Personen und Fäden ordnen',
          onTap: () => verborgenGeh(
              context, TresorPinnwandListeScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.emoji_events_rounded, 'Fälle lösen',
          'Ermitteln und Punkte sammeln',
          onTap: () => verborgenGeh(
              context, TresorFaelleScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.search_rounded, 'Volltextsuche',
          'In allen Texten mit Fundstelle',
          onTap: () => verborgenGeh(
              context, TresorSucheScreen(akten: alle, service: s))),
      TresorWerkzeug(
          Icons.forum_rounded, 'Tresor-Chat', 'Mit allen, die den Tresor sehen',
          onTap: () =>
              verborgenGeh(context, TresorChatScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.notifications_active_rounded, 'Hinweise',
          'Themen folgen, Neues erfahren',
          onTap: () => verborgenGeh(
              context, TresorFolgenScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.travel_explore, 'Selbst ermitteln',
          'Spuren aufdecken, selbst urteilen',
          onTap: () => verborgenGeh(
              context, TresorErmittlungenScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.badge_outlined, 'Personen-Dossiers',
          'Rollen, Akten und belegte Worte',
          onTap: () => verborgenGeh(
              context, TresorPersonenScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.payments, 'Geldströme', 'Wer zahlte wem wie viel',
          onTap: () =>
              verborgenGeh(context, TresorGeldScreen(akten: alle, service: s))),
      TresorWerkzeug(
          Icons.visibility, 'Wer wusste was', 'Ab wann wer Bescheid wusste',
          onTap: () => verborgenGeh(
              context, TresorWissenScreen(akten: alle, service: s))),
      TresorWerkzeug(
          Icons.insights, 'Ermittler-Fortschritt', 'Dein Stand in jedem Raum',
          onTap: () => verborgenGeh(
              context, TresorFortschrittScreen(akten: alle, service: s))),
      TresorWerkzeug(Icons.menu_book_rounded, 'Mein Ermittlungsheft',
          'Deine Markierungen und Notizen',
          onTap: () =>
              verborgenGeh(context, TresorHeftScreen(akten: alle, service: s))),
    ];
    return LayoutBuilder(builder: (context, c) {
      final spalten = c.maxWidth > 560 ? 4 : 2;
      final breite = (c.maxWidth - 10 * (spalten - 1)) / spalten;
      return Wrap(spacing: 10, runSpacing: 10, children: [
        for (final (i, w) in werkzeuge.indexed)
          // An odd number: the first one takes the whole row.
          SizedBox(
              width: i == 0 && spalten == 2 && werkzeuge.length.isOdd
                  ? c.maxWidth
                  : breite,
              child: w),
      ]);
    });
  }
}

Widget _chips<T>(List<T> werte, String Function(T) name, T gewaehlt,
        ValueChanged<T> waehle) =>
    Wrap(spacing: 8, runSpacing: 4, children: [
      for (final w in werte)
        ChoiceChip(
          label: Text(name(w)),
          selected: w == gewaehlt,
          onSelected: (_) => waehle(w),
        ),
    ]);

/// One room of the archive: its photo and the files on its shelves.
class TresorRaumScreen extends StatefulWidget {
  const TresorRaumScreen(this.raum,
      {super.key, this.service, this.vorschau = false, this.stand});
  final TresorGruppe raum;
  final TresorService? service;
  final bool vorschau;
  final TresorFortschritt? stand;

  @override
  State<TresorRaumScreen> createState() => _TresorRaumScreenState();
}

class _TresorRaumScreenState extends State<TresorRaumScreen> {
  String? _art;

  Widget _liste(TresorFortschritt stand) {
    final gezeigt = tresorFiltern(widget.raum.eintraege, art: _art);
    return Column(children: [
      for (final e in gezeigt)
        TresorAkteZeile(e,
            gelesen: stand.gelesen.contains(e.id),
            onTap: () => verborgenGeh(
                context,
                TresorAkteScreen(e,
                    service: widget.service, vorschau: widget.vorschau))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.raum;
    final arten = tresorArtenIn(r.eintraege);
    final fest = widget.stand;
    final n = r.eintraege.length;
    return WBSubPage(
      world: WBWorld.materie,
      title: r.rubrik,
      grund: tresorGrund,
      children: [
        TresorRaumKarte(
          rubrik: r.rubrik,
          satz: '${tresorWelten[r.welt] ?? r.welt} · '
              '${n == 1 ? '1 Akte' : '$n Akten'}',
          hoehe: 230,
        ),
        const SizedBox(height: 14),
        TresorRaumErmittler(r,
            service: widget.service,
            vorschau: widget.vorschau,
            stand: widget.stand),
        const SizedBox(height: 14),
        TresorFolgenKnopf(tresorThemaRubrik(r.rubrik),
            service: widget.service,
            an: widget.vorschau ? false : null,
            mitText: true),
        if (arten.length > 1) ...[
          const SizedBox(height: 12),
          _chips<String?>(
            [null, ...arten],
            (a) => a == null ? 'Alles' : tresorArten[a]!,
            _art,
            (a) => setState(() => _art = a),
          ),
        ],
        const SizedBox(height: 8),
        if (fest != null || widget.vorschau)
          _liste(fest ?? const TresorFortschritt())
        else
          ValueListenableBuilder<TresorFortschritt>(
            valueListenable:
                (widget.service ?? TresorService.instance).fortschritt,
            builder: (_, stand, __) => _liste(stand),
          ),
      ],
    );
  }
}

/// How deep the person wants to read.
enum TresorStufe {
  kurz('Kurz erklärt'),
  ganz('Ganze Geschichte'),
  original('Original auf Deutsch');

  const TresorStufe(this.titel);
  final String titel;
}

class TresorAkteScreen extends StatefulWidget {
  const TresorAkteScreen(this.eintrag,
      {super.key,
      this.service,
      this.vorschau = false,
      this.stufe = TresorStufe.kurz,
      this.deckel,
      this.stuecke});
  final TresorAkte eintrag;
  final TresorService? service;

  /// In preview pictures the bell stays off the network.
  final bool vorschau;

  /// Level shown first, and a fixed moment of the opening cover, for preview
  /// pictures.
  final TresorStufe stufe;
  final double? deckel;

  /// Fixed exhibits for preview pictures; skips the database.
  final List<TresorStueck>? stuecke;

  @override
  State<TresorAkteScreen> createState() => _TresorAkteScreenState();
}

class _TresorAkteScreenState extends State<TresorAkteScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  late TresorStufe _stufe = widget.stufe;
  String? _deutsch;
  bool _uebersetzt = false;
  late List<TresorStueck> _stuecke = widget.stuecke ?? const [];
  bool _stueckeFehler = false;

  Future<void> _stueckeLaden() async {
    if (_stueckeFehler) setState(() => _stueckeFehler = false);
    try {
      final s = await _service.stuecke(widget.eintrag.id);
      if (mounted) setState(() => _stuecke = s);
    } on TresorFehler {
      if (mounted) setState(() => _stueckeFehler = true);
    }
  }

  @override
  void initState() {
    super.initState();
    if (!widget.vorschau) {
      unawaited(_stueckeLaden());
      unawaited(_service.akteGelesen(widget.eintrag.id));
    }
  }

  void _waehle(TresorStufe s) {
    setState(() => _stufe = s);
    final e = widget.eintrag;
    // The third level promises German, so the translation starts by itself.
    if (s == TresorStufe.original &&
        e.auszug.isNotEmpty &&
        e.fremdsprachig &&
        _deutsch == null &&
        !_uebersetzt &&
        !widget.vorschau) {
      unawaited(_uebersetzen());
    }
  }

  Future<void> _uebersetzen() async {
    setState(() => _uebersetzt = true);
    try {
      final t = await _service.uebersetzen(widget.eintrag);
      if (mounted) setState(() => _deutsch = t);
    } on TresorFehler catch (e) {
      if (!mounted) return;
      setState(() => _uebersetzt = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.eintrag;
    final seiteDe = tresorSeiteUebersetzt(e);
    final ort = e.ortName;
    final seite = WBSubPage(
      world: WBWorld.materie,
      title: e.rubrik,
      grund: tresorGrund,
      children: [
        Text(e.titel, style: verborgenName.copyWith(fontSize: 22, height: 1.3)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 6, children: [
          Semantics(
            button: true,
            label: 'Quellenlage zeigen',
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => unawaited(zeigeTresorAmpel(context, e)),
              child: _marke(
                  tresorBelege[e.beleg] ?? e.beleg, tresorBelegFarbe(e.beleg),
                  punkt: true),
            ),
          ),
          _marke(tresorArtEinzeln[e.art] ?? e.art, Colors.white70),
          if (e.zeit.isNotEmpty) _marke(e.zeit, Colors.white70),
        ]),
        const SizedBox(height: 10),
        if (e.herkunft.isNotEmpty)
          Text('Quelle: ${e.herkunft}', style: verborgenSub),
        if (ort != null && ort.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Ort: $ort', style: verborgenSub),
          ),
        const SizedBox(height: 16),
        if (e.einordnung.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _rot.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _rot.withValues(alpha: 0.5)),
              ),
              child: Text(e.einordnung,
                  style: verborgenText.copyWith(fontWeight: FontWeight.w600)),
            ),
          ),
        _chips<TresorStufe>(
            TresorStufe.values, (s) => s.titel, _stufe, _waehle),
        const SizedBox(height: 14),
        ...switch (_stufe) {
          TresorStufe.kurz => _kurz(e),
          TresorStufe.ganz => _ganz(e),
          TresorStufe.original => _original(e),
        },
        if (_stuecke.isNotEmpty) TresorBeweisTisch(e, _stuecke),
        if (_stueckeFehler)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(children: [
              const Expanded(
                child: Text('Die Beweisstücke laden gerade nicht.',
                    style: verborgenSub),
              ),
              TextButton(
                  onPressed: () => unawaited(_stueckeLaden()),
                  child: const Text('Noch einmal')),
            ]),
          ),
        const SizedBox(height: 18),
        Wrap(spacing: 10, runSpacing: 8, children: [
          FilledButton.icon(
            onPressed: () => oeffneQuelle(context, e.url),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label:
                Text(e.art == 'archiv' ? 'Archiv öffnen' : 'Original öffnen'),
          ),
          if (seiteDe != null)
            OutlinedButton.icon(
              onPressed: () => oeffneQuelle(context, seiteDe),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.translate_rounded, size: 18),
              label: const Text('Seite auf Deutsch öffnen'),
            ),
        ]),
        const SizedBox(height: 10),
        _werkzeuge(e),
        if (e.fremdsprachig)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
                'Das Original ist auf ${tresorSprachen[e.sprache] ?? e.sprache}.',
                style: verborgenSub),
          ),
        if (e.personen.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('Personen in dieser Akte',
              style: verborgenName.copyWith(color: verborgenGold)),
          for (final p in e.personen)
            VerborgenZeile(
              titel:
                  p.rolleHier.isEmpty ? p.name : '${p.name} · ${p.rolleHier}',
              satz: p.rolle.isEmpty ? 'Im Personennetz zeigen' : p.rolle,
              onTap: () => verborgenGeh(context,
                  TresorNetzScreen(start: p.id, service: widget.service)),
            ),
        ],
        if (e.quellen.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('Weitere Unterlagen',
              style: verborgenName.copyWith(color: verborgenGold)),
          for (final q in e.quellen)
            VerborgenZeile(
              titel: q.titel,
              satz: Uri.tryParse(q.url)?.host ?? '',
              draussen: true,
              onTap: () => oeffneQuelle(context, q.url),
            ),
        ],
      ],
    );
    return TresorMappenDeckel(
      titel: e.titel,
      akte: e,
      stand: widget.deckel ?? (widget.vorschau ? 1 : null),
      child: seite,
    );
  }

  List<Widget> _kurz(TresorAkte e) => [
        TresorPapier(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (e.hatBild) ...[
                TresorFoto(e),
                const SizedBox(height: 18),
              ],
              if (e.kurz.isNotEmpty) TresorTinte('Worum es geht', e.kurz),
              // What is not proven never stands without its other side.
              if (e.beleg != 'belegt' && e.gegen.isNotEmpty) ...[
                const SizedBox(height: 18),
                TresorTinte('Die andere Seite', e.gegen),
              ],
              const SizedBox(height: 14),
              Align(
                  alignment: Alignment.centerRight,
                  child: TresorStempel(e.beleg)),
            ],
          ),
        ),
      ];

  List<Widget> _ganz(TresorAkte e) {
    final kapitel = tresorLangeKapitel(e, _stuecke, tresorKapitel(e));
    // Without a longer text the short one is all there is.
    return kapitel.isEmpty
        ? _kurz(e)
        : [
            // Starts again at the first page once the long story is there.
            TresorBlaettern(kapitel, key: ValueKey(kapitel.length)),
          ];
  }

  List<Widget> _original(TresorAkte e) {
    if (e.auszug.isEmpty) {
      return const [
        Text(
            'Aus dieser Unterlage liegt kein Textauszug vor. Unten öffnest '
            'du das Original selbst.',
            style: verborgenText),
      ];
    }
    final deutsch = _deutsch;
    return [
      TresorPapier(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (deutsch != null) ...[
            TresorTinte('Auf Deutsch', deutsch),
            const SizedBox(height: 4),
            const Text('Maschinell übersetzt.',
                style: TextStyle(color: tresorTinteLeise, fontSize: 13)),
            const SizedBox(height: 18),
          ],
          TresorTinte('Im Original', '„${e.auszug}“'),
        ]),
      ),
      if (deutsch == null && e.fremdsprachig) ...[
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _uebersetzt ? null : () => unawaited(_uebersetzen()),
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.translate_rounded, size: 18),
          label:
              Text(_uebersetzt ? 'Wird übersetzt …' : 'Auf Deutsch übersetzen'),
        ),
      ],
    ];
  }

  Widget _marke(String text, Color farbe, {bool punkt = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: farbe.withValues(alpha: 0.6)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (punkt) ...[
            TresorAmpelPunkt(widget.eintrag.beleg, groesse: 10),
            const SizedBox(width: 6),
          ],
          Text(text,
              style: TextStyle(
                  color: farbe, fontSize: 14, fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _knopf(IconData icon, String text, VoidCallback onTap) =>
      OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
        icon: Icon(icon, size: 18),
        label: Text(text),
      );

  /// What can be done with the entry beyond reading it.
  Widget _werkzeuge(TresorAkte e) {
    final s = widget.service;
    return Wrap(spacing: 10, runSpacing: 8, children: [
      _knopf(Icons.psychology_rounded, 'Was steht hier wirklich?',
          () => verborgenGeh(context, TresorAnalyseScreen(e, service: s))),
      if (e.versionen.isNotEmpty)
        _knopf(Icons.compare_rounded, 'Schwärzungen vergleichen',
            () => verborgenGeh(context, TresorVergleichScreen(e))),
      if (e.transkript.isNotEmpty && e.medienUrl != null)
        _knopf(Icons.record_voice_over_rounded, 'Abspielen und mitlesen',
            () => verborgenGeh(context, TresorMitlesenScreen(e))),
      if (e.hatOrt)
        _knopf(
            Icons.map_rounded,
            'Auf der Karte',
            () => verborgenGeh(
                context,
                UnifiedWorldMapScreen(
                    world: e.welt,
                    lat: e.lat,
                    lon: e.lng,
                    tresorZuerst: true))),
      _knopf(Icons.push_pin_rounded, 'An die Pinnwand',
          () => unawaited(tresorAnPinnwand(context, 'akte', e.id, service: s))),
      _knopf(Icons.forum_rounded, 'Im Tresor-Chat besprechen',
          () => verborgenGeh(context, TresorChatScreen(service: s, zuAkte: e))),
      TresorErmittlerKnoepfe(e, service: s),
      TresorFolgenKnopf(tresorThemaRubrik(e.rubrik),
          service: s, an: widget.vorschau ? false : null, mitText: true),
    ]);
  }
}
