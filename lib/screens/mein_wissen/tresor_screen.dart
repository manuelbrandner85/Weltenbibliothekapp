// "Wissenstresor" (point 44, Persönlicher Wissenstresor): everything the
// person keeps, in one place and searchable: own passages and notes, saved
// entries of all four worlds, bookmarks in the complete books. Each entry
// can be opened and deleted; the own part can be deleted at once and
// everything can be exported as Markdown. All on this phone; with consent a
// copy moves along with the account. A passage can be put into a research
// room, which shares it with that room only.

import 'package:share_plus/share_plus.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../services/app_suche/app_suche.dart' show SuchTreffer;
import '../../services/buecher_service.dart';
import '../../services/merkliste.dart';
import '../../services/mein_wissen/forschungsraum.dart';
import '../../services/mein_wissen/mein_wissen.dart';
import '../../services/mein_wissen/tresor.dart';
import '../../services/mein_wissen/wissens_profil.dart' show kWelten;
import '../../services/mitnahme/mitnahme_dienst.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/mitnahme/mitnahme_karte.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../wissen/buecher/leser.dart';
import 'mw_teile.dart';

/// A bookmark of a book, with the book.
class TresorMarke {
  const TresorMarke(this.buch, this.marke);
  final Buch buch;
  final BuchLesezeichen marke;
}

class TresorInhalt {
  const TresorInhalt({
    this.eigene = const [],
    this.gemerkt = const [],
    this.marken = const [],
  });
  final List<TresorEintrag> eigene;
  final List<(String, SuchTreffer)> gemerkt;
  final List<TresorMarke> marken;
}

/// Case-insensitive search over title and text.
bool tresorPasst(String suche, List<String> felder) {
  final s = suche.trim().toLowerCase();
  if (s.isEmpty) return true;
  return felder.any((f) => f.toLowerCase().contains(s));
}

/// Opens the book or page a passage comes from, at the same place.
Future<void> oeffneTresorEintrag(BuildContext context, TresorEintrag e) async {
  if (e.quelle == 'buch') {
    final b = buchMitId('${e.ref['buch'] ?? ''}');
    if (b == null) return;
    final k = e.ref['kapitel'];
    final z = e.ref['zeichen'];
    await Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) =>
            Leser(b, start: k is int && z is int ? BuchStelle(k, z) : null)));
  } else if (e.quelle.isNotEmpty && e.ref['id'] != null) {
    await MeinWissen.oeffne(context, e.quelle, '${e.ref['id']}');
  }
}

class TresorScreen extends StatefulWidget {
  const TresorScreen({super.key, this.start});

  /// Shown right away (tests and pictures).
  final TresorInhalt? start;

  @override
  State<TresorScreen> createState() => _TresorScreenState();
}

class _TresorScreenState extends State<TresorScreen> {
  TresorInhalt? _t;
  final _suche = TextEditingController();
  String _s = '';

  @override
  void initState() {
    super.initState();
    _t = widget.start;
    if (_t == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
    }
    MitnahmeDienst.instance.angekommen.addListener(_laden);
  }

  @override
  void dispose() {
    MitnahmeDienst.instance.angekommen.removeListener(_laden);
    _suche.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    final eigene = await Tresor.alle();
    final gemerkt = <(String, SuchTreffer)>[
      for (final w in kWelten) ...await Merkliste.inWelt(w),
    ];
    final marken = <TresorMarke>[];
    for (final b in buchKatalog) {
      for (final m in await BuecherService.instance.lesezeichen(b.id)) {
        marken.add(TresorMarke(b, m));
      }
    }
    if (mounted) {
      setState(() =>
          _t = TresorInhalt(eigene: eigene, gemerkt: gemerkt, marken: marken));
    }
  }

  Future<void> _notiz({TresorEintrag? zu}) async {
    final c = TextEditingController(text: zu?.notiz ?? '');
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1C21),
        title: Text(zu == null ? 'Neue Notiz' : 'Meine Notiz zur Stelle',
            style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: c,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          maxLength: 4000,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
              hintText: 'Was du festhalten willst',
              hintStyle: TextStyle(color: Colors.white60)),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('Speichern')),
        ],
      ),
    );
    if (text == null) return;
    if (zu != null) {
      await Tresor.aendere(zu.mitNotiz(text.trim()));
    } else if (text.trim().isNotEmpty) {
      await Tresor.lege(art: 'notiz', text: '', notiz: text);
    }
    await _laden();
  }

  Future<void> _inRaum(TresorEintrag e) async {
    final r = Forschungsraeume.instance;
    if (!r.angemeldet) {
      mwMeldung(context, 'Für Forschungsräume musst du angemeldet sein.');
      return;
    }
    List<Forschungsraum> raeume;
    try {
      raeume = [
        for (final x in await r.meine())
          if (!x.eingeladen) x
      ];
    } on RaumFehler catch (f) {
      if (mounted) mwMeldung(context, f.text);
      return;
    }
    if (!mounted) return;
    if (raeume.isEmpty) {
      mwMeldung(context,
          'Du hast noch keinen Forschungsraum. Lege einen unter „Forschungsräume“ an.');
      return;
    }
    final ziel = await showModalBottomSheet<Forschungsraum>(
      context: context,
      backgroundColor: const Color(0xFF15161A),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text('In welchen Raum?',
                style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 4),
            const Text('Alle im Raum können sie dann lesen.', style: mwGrau),
            for (final x in raeume)
              ListTile(
                title:
                    Text(x.titel, style: const TextStyle(color: Colors.white)),
                subtitle: Text('${x.mitglieder} Personen', style: mwGrau),
                onTap: () => Navigator.pop(ctx, x),
              ),
          ],
        ),
      ),
    );
    if (ziel == null) return;
    try {
      final text = [
        if (e.text.isNotEmpty) e.text,
        if (e.notiz.isNotEmpty) 'Notiz: ${e.notiz}',
        if (e.titel.isNotEmpty) 'Aus: ${e.titel}',
      ].join('\n\n');
      await r.lege(ziel.id, e.art == 'stelle' ? 'quelle' : 'notiz', text);
      if (mounted) mwMeldung(context, 'Liegt jetzt im Raum „${ziel.titel}“.');
    } on RaumFehler catch (f) {
      if (mounted) mwMeldung(context, f.text);
    }
  }

  Future<void> _export() async {
    final t = _t;
    if (t == null) return;
    final md = tresorAlsMarkdown(
      eigene: t.eigene,
      gemerkt: [
        for (final (_, s) in t.gemerkt) TresorZeile(s.titel, weltTitel(s.welt)),
      ],
      lesezeichen: [
        for (final m in t.marken) TresorZeile(m.buch.titel, m.marke.text),
      ],
    );
    await Share.share(md, subject: 'Mein Wissenstresor');
  }

  Future<void> _eigeneLoeschen() async {
    final ok = await mwFrageLoeschen(
        context,
        'Alle eigenen Stellen und Notizen löschen? Das lässt sich nicht rückgängig machen. '
        'Gemerktes und Lesezeichen bleiben.');
    if (!ok) return;
    await Tresor.loeschen();
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final eigene = [
      for (final e in t?.eigene ?? const <TresorEintrag>[])
        if (tresorPasst(_s, [e.text, e.notiz, e.titel])) e,
    ];
    final gemerkt = [
      for (final g in t?.gemerkt ?? const <(String, SuchTreffer)>[])
        if (tresorPasst(_s, [g.$2.titel, g.$2.untertitel])) g,
    ];
    final marken = [
      for (final m in t?.marken ?? const <TresorMarke>[])
        if (tresorPasst(_s, [m.buch.titel, m.marke.text])) m,
    ];
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Wissenstresor',
      onRefresh: _laden,
      children: [
        const Text(
          'Alles, was du behältst, an einem Ort: markierte Stellen, Notizen, '
          'Gemerktes und Lesezeichen.',
          style: mwGrau,
        ),
        const MitnahmeKarte(),
        const SizedBox(height: 12),
        TextField(
          controller: _suche,
          onChanged: (v) => setState(() => _s = v),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, color: Colors.white54),
            labelText: 'Im Tresor suchen',
            labelStyle: TextStyle(color: Colors.white70),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            MwKnopf('Neue Notiz',
                icon: Icons.note_add_outlined, onPressed: () => _notiz()),
            MwKnopf('Als Text teilen',
                icon: Icons.ios_share_rounded, onPressed: _export),
          ],
        ),
        if (t == null)
          const Padding(
              padding: EdgeInsets.only(top: 20),
              child: LinearProgressIndicator())
        else ...[
          MwTitel('Meine Stellen und Notizen (${eigene.length})'),
          if (eigene.isEmpty)
            const MwHinweis(
                'Noch leer. In einem Buch unten auf „Begleiter“ und dann „Seite in den Wissenstresor“ tippen.')
          else
            for (final e in eigene) _eigen(e),
          MwTitel('Gemerkt (${gemerkt.length})'),
          if (gemerkt.isEmpty)
            const MwHinweis('Noch nichts gemerkt.')
          else
            for (final (q, s) in gemerkt)
              _zeile(
                welt: s.welt,
                titel: s.titel,
                unter: s.untertitel,
                oeffnen: () => MeinWissen.oeffne(context, q, s.id),
                loeschen: () async {
                  final ok = await mwFrageLoeschen(
                      context, '„${s.titel}“ nicht mehr merken?',
                      ja: 'Entfernen');
                  if (!ok) return;
                  await Merkliste.entferne(q, s);
                  await _laden();
                },
              ),
          MwTitel('Lesezeichen in Büchern (${marken.length})'),
          if (marken.isEmpty)
            const MwHinweis('Noch keine Lesezeichen.')
          else
            for (final m in marken)
              _zeile(
                welt: m.buch.welt,
                titel: m.buch.titel,
                unter: m.marke.text,
                oeffnen: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => Leser(m.buch, start: m.marke.stelle))),
                loeschen: () async {
                  final ok = await mwFrageLoeschen(
                      context, 'Dieses Lesezeichen löschen?');
                  if (!ok) return;
                  await BuecherService.instance
                      .aendereLesezeichen(m.buch.id, weg: [m.marke]);
                  await _laden();
                },
              ),
          if (t.eigene.isNotEmpty) ...[
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _eigeneLoeschen,
                icon: const Icon(Icons.delete_forever_rounded, size: 18),
                label: const Text('Eigene Stellen und Notizen löschen'),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _eigen(TresorEintrag e) => MwKarte(
        onTap: e.quelle.isEmpty ? null : () => oeffneTresorEintrag(context, e),
        rand: e.welt.isEmpty ? null : weltFarbe(e.welt).withValues(alpha: 0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                    e.art == 'notiz'
                        ? Icons.sticky_note_2_outlined
                        : Icons.format_quote_rounded,
                    color: mwGold,
                    size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: PlainText(
                      e.titel.isEmpty
                          ? 'Notiz vom ${mwDatum(e.zeit)}'
                          : e.titel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13)),
                ),
              ],
            ),
            if (e.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              PlainText(e.text,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.45,
                      fontStyle: FontStyle.italic)),
            ],
            if (e.notiz.isNotEmpty) ...[
              const SizedBox(height: 8),
              PlainText(e.notiz,
                  style:
                      const TextStyle(color: Color(0xFFE6DCC3), fontSize: 15)),
            ],
            Row(
              children: [
                Text(mwDatum(e.zeit),
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12)),
                const Spacer(),
                if (e.art == 'stelle')
                  IconButton(
                    tooltip: 'Eigene Notiz dazu',
                    onPressed: () => _notiz(zu: e),
                    icon: const Icon(Icons.edit_note_rounded,
                        color: Colors.white70),
                  ),
                IconButton(
                  tooltip: 'In einen Forschungsraum legen',
                  onPressed: () => _inRaum(e),
                  icon: const Icon(Icons.groups, color: Colors.white70),
                ),
                IconButton(
                  tooltip: 'Löschen',
                  onPressed: () async {
                    final ok = await mwFrageLoeschen(
                        context,
                        e.art == 'notiz'
                            ? 'Diese Notiz löschen? Das lässt sich nicht rückgängig machen.'
                            : 'Diese Stelle mit deiner Notiz löschen? Das lässt sich nicht rückgängig machen.');
                    if (!ok) return;
                    await Tresor.entferne(e.id);
                    await _laden();
                  },
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _zeile({
    required String welt,
    required String titel,
    required String unter,
    required VoidCallback oeffnen,
    required Future<void> Function() loeschen,
  }) =>
      Row(
        children: [
          Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                  color: weltFarbe(welt),
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: oeffnen,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(titel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: mwText),
                    if (unter.isNotEmpty)
                      PlainText(unter,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Entfernen',
            onPressed: loeschen,
            icon: const Icon(Icons.close_rounded,
                color: Colors.white54, size: 20),
          ),
        ],
      );
}
