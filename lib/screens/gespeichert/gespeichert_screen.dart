// "Gespeichert": everything a person saved, from all four worlds, in one
// place. Filter by world and by kind, search, open, remove.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/gespeichert.dart';
import '../../services/mein_wissen/wissens_profil.dart' show kWeltNamen;
import '../../services/mitnahme/mitnahme_dienst.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/mitnahme/mitnahme_karte.dart';
import '../../widgets/wb/wb_box_decoration.dart' show WBScaffold;
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb_skeleton.dart';
import '../materie/kaninchenbau/screens/my_investigations_screen.dart';
import '../mein_wissen/mw_teile.dart';
import '../mein_wissen/tresor_screen.dart';
import '../shared/global_bookmarks_screen.dart';
import '../wissen/wissen_ort.dart' show weltAus;
import 'gespeichert_quellen.dart';

/// How an entry gets onto this page, by kind.
const _soGehtEs = {
  GespeichertArt.wissen:
      'Tippe bei einer Lehre, einer Akte oder einem Symbol auf „Merken“ oder '
          'bei einem Wissenseintrag auf das Herz.',
  GespeichertArt.buch: 'Tippe auf der Seite eines Buches auf „Merken“.',
  GespeichertArt.stelle:
      'Setze beim Lesen ein Lesezeichen oder lege eine Seite in den '
          'Wissenstresor.',
  GespeichertArt.artikel: 'Tippe bei einem Artikel auf das Herz.',
  GespeichertArt.ort: 'Tippe auf der Karte bei einem Ort auf das Lesezeichen.',
  GespeichertArt.beitrag: 'Tippe bei einem Beitrag auf das Lesezeichen.',
  GespeichertArt.fall: 'Tippe in der Recherche auf das Lesezeichen.',
  GespeichertArt.werkzeug: 'Tippe bei einem Werkzeug in Energie auf das Herz.',
  GespeichertArt.quelle: 'Tippe bei einer Quelle auf das Herz.',
};

IconData _icon(GespeichertArt a) => switch (a) {
      GespeichertArt.wissen => Icons.school_outlined,
      GespeichertArt.buch => Icons.menu_book_rounded,
      GespeichertArt.stelle => Icons.format_quote_rounded,
      GespeichertArt.artikel => Icons.article_outlined,
      GespeichertArt.ort => Icons.place_outlined,
      GespeichertArt.beitrag => Icons.forum_outlined,
      GespeichertArt.fall => Icons.folder_open_rounded,
      GespeichertArt.werkzeug => Icons.construction_rounded,
      GespeichertArt.quelle => Icons.link_rounded,
    };

class GespeichertScreen extends StatefulWidget {
  const GespeichertScreen({super.key, this.welt, this.art, this.quellen});

  /// World to start with; null = all.
  final String? welt;
  final GespeichertArt? art;

  /// Replaceable in tests and pictures.
  final List<GespeichertQuelle>? quellen;

  @override
  State<GespeichertScreen> createState() => _GespeichertScreenState();
}

class _GespeichertScreenState extends State<GespeichertScreen> {
  /// Entries shown of each kind before one kind is chosen.
  static const _vorschau = 4;

  late final _quellen = widget.quellen ?? gespeichertQuellen;
  late String? _welt = widget.welt;
  late GespeichertArt? _art = widget.art;
  final _suche = TextEditingController();
  final _teile = <String, List<GespeicherterEintrag>>{};
  final _fehlt = <String>{};

  @override
  void initState() {
    super.initState();
    MitnahmeDienst.instance.angekommen.addListener(_laden);
    // The register behind some entries is big: let the page appear first.
    WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  @override
  void dispose() {
    MitnahmeDienst.instance.angekommen.removeListener(_laden);
    _suche.dispose();
    super.dispose();
  }

  Future<void> _laden() => Future.wait([for (final q in _quellen) _lade(q)]);

  Future<void> _lade(GespeichertQuelle q) async {
    List<GespeicherterEintrag>? liste;
    try {
      liste = await q.lade().timeout(const Duration(seconds: 20));
    } catch (_) {
      liste = null;
    }
    if (!mounted) return;
    setState(() {
      if (liste == null) {
        _fehlt.add(q.name);
        _teile[q.name] ??= const [];
      } else {
        _fehlt.remove(q.name);
        _teile[q.name] = liste;
      }
    });
  }

  bool get _fertig => _teile.length == _quellen.length;

  Future<void> _entferne(GespeicherterEintrag e) async {
    final frage = e.frage;
    if (frage != null && !await mwFrageLoeschen(context, frage)) return;
    try {
      await e.entfernen();
    } catch (_) {
      if (mounted) {
        mwMeldung(context, 'Das hat nicht geklappt. Bitte erneut versuchen.');
      }
    }
    if (mounted) await _laden();
  }

  Future<void> _oeffne(GespeicherterEintrag e) async {
    await e.oeffnen?.call(context);
    if (mounted) await _laden();
  }

  Future<void> _seite(Widget w) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => w));
    if (mounted) await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final alle = [
      for (final q in _quellen) ...?_teile[q.name],
    ];
    final s = _suche.text;
    final inWelt = gespeichertFilter(alle, welt: _welt, suche: s);
    final jeArt = {
      for (final a in GespeichertArt.values) a: gespeichertFilter(inWelt, art: a),
    };
    final zeigen = _art == null ? inWelt : jeArt[_art]!;
    final zeilen = <Widget>[
      const Text(
        'Alles, was du dir gemerkt hast, aus allen vier Welten.',
        style: mwGrau,
      ),
      const MitnahmeKarte(),
      const SizedBox(height: 8),
      _suchfeld(),
      const SizedBox(height: 12),
      _chips([
        _chip('Alle Welten', _welt == null, () => _welt = null),
        for (final w in kWeltNamen.entries)
          _chip(w.value, _welt == w.key, () => _welt = w.key),
      ]),
      const SizedBox(height: 8),
      _chips([
        _chip('Alles (${inWelt.length})', _art == null, () => _art = null),
        for (final a in GespeichertArt.values)
          if (jeArt[a]!.isNotEmpty || _art == a)
            _chip('${a.titel} (${jeArt[a]!.length})', _art == a,
                () => _art = a),
      ]),
      const SizedBox(height: 8),
      for (final q in _quellen)
        if (_fehlt.contains(q.name)) _hinweisFehlt(q),
      if (zeigen.isEmpty && !_fertig)
        const Padding(
          padding: EdgeInsets.only(top: 24),
          child: LinearProgressIndicator(),
        )
      else if (zeigen.isEmpty)
        _leer(alle.isEmpty)
      else if (_art == null && s.trim().isEmpty)
        ..._jeArt(jeArt)
      else
        ...[for (final e in zeigen) _zeile(e)],
      const SizedBox(height: 20),
      const Divider(height: 1, color: Color(0x1FFFFFFF)),
      if (_art == GespeichertArt.fall)
        WBLinkRow(
          accent: mwGold,
          link: WBTodayLink(
            icon: Icons.folder_open_rounded,
            label: 'Meine Fälle',
            sub: 'Mit Weg und Notizen ansehen',
            onTap: () => _seite(const MyInvestigationsScreen()),
          ),
        ),
      WBLinkRow(
        accent: mwGold,
        link: WBTodayLink(
          icon: Icons.sticky_note_2_outlined,
          label: 'Wissenstresor',
          sub: 'Eigene Notizen schreiben, ändern und als Text teilen',
          onTap: () => _seite(const TresorScreen()),
        ),
      ),
      WBLinkRow(
        accent: mwGold,
        link: WBTodayLink(
          icon: Icons.history_rounded,
          label: 'Zuletzt gelesen',
          sub: 'Bücher und Wissen, die du geöffnet hast',
          onTap: () => _seite(const GlobalBookmarksScreen()),
        ),
      ),
    ];
    final welt = weltAus(_welt);
    return WBScaffold(
      world: welt,
      appBar: WBGlassAppBar(world: welt, title: 'Gespeichert'),
      body: _teile.isEmpty
          ? const WBListLoading()
          : RefreshIndicator(
              onRefresh: _laden,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin,
                    32 + MediaQuery.paddingOf(context).bottom),
                itemCount: zeilen.length,
                itemBuilder: (_, i) => zeilen[i],
              ),
            ),
    );
  }

  /// Every kind with its first entries.
  List<Widget> _jeArt(
          Map<GespeichertArt, List<GespeicherterEintrag>> jeArt) =>
      [
        for (final a in GespeichertArt.values)
          if (jeArt[a]!.isNotEmpty) ...[
            MwTitel('${a.titel} (${jeArt[a]!.length})'),
            for (final e in jeArt[a]!.take(_vorschau)) _zeile(e),
            if (jeArt[a]!.length > _vorschau)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style:
                      TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => setState(() => _art = a),
                  child: Text('Alle ${jeArt[a]!.length} zeigen'),
                ),
              ),
          ],
      ];

  Widget _suchfeld() => TextField(
        controller: _suche,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
          labelText: 'In Gespeichertem suchen',
          labelStyle: const TextStyle(color: Colors.white70),
          suffixIcon: _suche.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Suche leeren',
                  icon: const Icon(Icons.close_rounded, color: Colors.white54),
                  onPressed: () => setState(_suche.clear),
                ),
        ),
      );

  Widget _chips(List<Widget> chips) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final c in chips)
            Padding(padding: const EdgeInsets.only(right: 8), child: c),
        ]),
      );

  Widget _chip(String text, bool an, VoidCallback waehle) => ChoiceChip(
        label: Text(text),
        selected: an,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: (_) => setState(waehle),
      );

  Widget _hinweisFehlt(GespeichertQuelle q) => Row(
        children: [
          Expanded(
            child: MwHinweis(
              q.netz == null
                  ? 'Ein Teil deiner gemerkten Sachen ließ sich nicht lesen.'
                  : '${q.netz} laden gerade nicht. Dafür brauchst du Internet.',
              icon: Icons.cloud_off_outlined,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => _lade(q),
            child: const Text('Erneut versuchen'),
          ),
        ],
      );

  Widget _leer(bool garNichts) {
    final art = _art;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        _suche.text.trim().isNotEmpty
            ? 'Dazu ist nichts gespeichert. Versuche ein anderes Wort.'
            : art != null
                ? 'Hier ist noch nichts. ${_soGehtEs[art]}'
                : garNichts
                    ? 'Noch nichts gespeichert. Tippe bei einem Artikel, einem '
                        'Ort oder einem Wissenseintrag auf das Herz oder das '
                        'Lesezeichen. Dann steht es hier.'
                    : 'In dieser Welt ist noch nichts gespeichert. Wähle oben '
                        '„Alle Welten“, um den Rest zu sehen.',
        style: mwText,
      ),
    );
  }

  Widget _zeile(GespeicherterEintrag e) => Row(
        children: [
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: e.oeffnen == null ? null : () => _oeffne(e),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(_icon(e.art), color: weltFarbe(e.welt), size: 22),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PlainText(e.titel,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: mwText),
                              PlainText(
                                [
                                  if (_welt == null && e.welt.isNotEmpty)
                                    weltTitel(e.welt),
                                  if (e.unter.isNotEmpty) e.unter,
                                ].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Nicht mehr speichern',
            icon: const Icon(Icons.close_rounded,
                color: Colors.white54, size: 20),
            onPressed: () => _entferne(e),
          ),
        ],
      );
}
