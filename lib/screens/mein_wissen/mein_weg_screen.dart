// "Mein Weg" (point 38, Persönlicher Bewusstseinsweg): where the person
// stands in each of the four worlds, the next steps, the themes that come up
// most, and the private reading trace with a delete button for every entry.
// Built from what the app already records: finished lessons, books in
// progress, saved entries and the reading trace. All on this phone.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/lese_spur.dart';
import '../../services/mein_wissen/mein_wissen.dart';
import '../../services/mein_wissen/wissens_profil.dart';
import '../../services/wissen_service.dart' show Lernkarten, WissenOrt;
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../wissen/lernkarten_screen.dart';
import '../wissen/wissen_ort.dart';
import 'mw_teile.dart';

class MeinWegDaten {
  const MeinWegDaten(this.profil, this.schritte, this.spur, this.pausiert);
  final WissensProfil profil;
  final List<NaechsterSchritt> schritte;
  final List<SpurEintrag> spur;
  final bool pausiert;
}

class MeinWegScreen extends StatefulWidget {
  const MeinWegScreen({super.key, this.daten});

  /// Shown right away instead of loading (tests and pictures).
  final MeinWegDaten? daten;

  @override
  State<MeinWegScreen> createState() => _MeinWegScreenState();
}

class _MeinWegScreenState extends State<MeinWegScreen> {
  MeinWegDaten? _d;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _d = widget.daten;
    if (_d == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  Future<void> _laden() async {
    try {
      final profil = await MeinWissen.profil();
      final karten = (await Lernkarten.faellige()).length;
      final schritte =
          await MeinWissen.naechsteSchritte(profil, faelligeKarten: karten);
      final d = MeinWegDaten(
          profil, schritte, await LeseSpur.alle(), await LeseSpur.pausiert());
      if (mounted) setState(() => _d = d);
    } catch (_) {
      if (mounted) {
        setState(() => _fehler =
            'Dein Weg ließ sich gerade nicht berechnen. Zieh nach unten, um es noch einmal zu versuchen.');
      }
    }
  }

  Future<void> _schritt(NaechsterSchritt s) async {
    if (s.art == 'karten') {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const LernkartenScreen()));
    } else if (s.quelle.isNotEmpty) {
      await MeinWissen.oeffne(context, s.quelle, s.id);
    }
    if (mounted) await _laden();
  }

  Future<void> _spurOeffnen(SpurEintrag e) async {
    if (e.quelle == 'ort' && e.ort != null) {
      await oeffneWissenOrt(context, WissenOrt.fromJson(e.ort),
          titel: e.titel, welt: e.welt);
    } else {
      await MeinWissen.oeffne(context, e.quelle, e.id);
    }
  }

  Future<void> _spurLoeschen(SpurEintrag e) async {
    await LeseSpur.entferne(e);
    await _laden();
  }

  Future<void> _allesLoeschen() async {
    final ok = await mwFrageLoeschen(
        context,
        'Deine ganze Lesespur und deine Rückmeldungen zu Vorschlägen löschen? '
        'Fertige Lektionen, Bücher und Gemerktes bleiben, sie haben eigene Knöpfe.');
    if (!ok) return;
    await MeinWissen.allesPersoenlicheLoeschen();
    await _laden();
    if (mounted) mwMeldung(context, 'Gelöscht.');
  }

  Future<void> _pause(bool an) async {
    await LeseSpur.setzePausiert(an);
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Mein Weg',
      onRefresh: _laden,
      children: [
        const Text(
          'Dein Weg durch die vier Welten. Er wächst mit jeder Lektion, jedem '
          'Buch und allem, was du liest oder merkst.',
          style: mwGrau,
        ),
        if (_fehler != null)
          MwHinweis(_fehler!, icon: Icons.error_outline_rounded),
        if (d == null && _fehler == null)
          const Padding(
              padding: EdgeInsets.only(top: 24),
              child: LinearProgressIndicator())
        else if (d != null) ...[
          const SizedBox(height: 16),
          _WeltKompass(profil: d.profil),
          if (d.schritte.isNotEmpty) ...[
            const MwTitel('Deine nächsten Schritte'),
            for (final s in d.schritte)
              MwKarte(
                onTap: () => _schritt(s),
                rand: s.welt.isEmpty
                    ? null
                    : weltFarbe(s.welt).withValues(alpha: 0.35),
                child: Row(
                  children: [
                    Icon(
                      switch (s.art) {
                        'weiterlesen' => Icons.menu_book_rounded,
                        'lektion' => Icons.play_arrow_rounded,
                        'karten' => Icons.quiz_outlined,
                        _ => Icons.explore,
                      },
                      color: s.welt.isEmpty ? mwGold : weltFarbe(s.welt),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PlainText(s.titel,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(s.text, style: mwGrau),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.white38),
                  ],
                ),
              ),
          ],
          if (d.profil.themen.isNotEmpty) ...[
            const MwTitel('Was bei dir oft vorkommt',
                unter: 'Aus deinen Lektionen, Büchern und Merkern gezählt.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in d.profil.themen.take(14))
                  Chip(
                    label: Text(t.anzeige),
                    backgroundColor: mwKarte,
                    side: const BorderSide(color: mwLinie),
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
              ],
            ),
          ],
          const MwTitel('Deine Lesespur',
              unter: 'Nur auf diesem Handy. Du kannst jeden Eintrag löschen.'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: !d.pausiert,
            onChanged: (v) => _pause(!v),
            title: const Text('Lesespur aufzeichnen',
                style: TextStyle(color: Colors.white, fontSize: 16)),
            subtitle: Text(
                d.pausiert
                    ? 'Pausiert: Neues wird nicht gemerkt.'
                    : 'Merkt sich, was du öffnest, damit Vorschläge passen.',
                style: mwGrau),
          ),
          if (d.spur.isEmpty)
            const MwHinweis('Noch leer. Lies etwas, dann erscheint es hier.')
          else ...[
            for (final e in d.spur.take(40))
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _spurOeffnen(e),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PlainText(e.titel,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: mwText),
                              const SizedBox(height: 2),
                              Row(children: [
                                MwWelt(e.welt),
                                const SizedBox(width: 8),
                                Text(mwDatum(e.zeit),
                                    style: const TextStyle(
                                        color: Colors.white54, fontSize: 13)),
                              ]),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Aus der Lesespur löschen',
                      onPressed: () => _spurLoeschen(e),
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white54, size: 20),
                    ),
                  ],
                ),
              ),
            if (d.spur.length > 40)
              Text('… und ${d.spur.length - 40} ältere Einträge.',
                  style: mwGrau),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: MwKnopf('Lesespur und Rückmeldungen löschen',
                icon: Icons.delete_sweep_rounded, onPressed: _allesLoeschen),
          ),
        ],
      ],
    );
  }
}

/// Four worlds with their stage and a bar to the next stage.
class _WeltKompass extends StatelessWidget {
  const _WeltKompass({required this.profil});
  final WissensProfil profil;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final breite = (box.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final w in kWelten)
            SizedBox(
              width: breite,
              child:
                  _WeltFeld(stand: profil.welten[w] ?? WeltStand(w, 0, null)),
            ),
        ],
      );
    });
  }
}

class _WeltFeld extends StatelessWidget {
  const _WeltFeld({required this.stand});
  final WeltStand stand;

  @override
  Widget build(BuildContext context) {
    final c = weltFarbe(stand.welt);
    final rest = bisNaechsteStufe(stand.anzahl);
    return Semantics(
      label: '${weltTitel(stand.welt)}: ${stand.stufe}',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: mwKarte,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(weltTitel(stand.welt),
                style: TextStyle(
                    color: c, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(stand.stufe,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: stand.fortschritt,
                minHeight: 6,
                backgroundColor: Colors.white12,
                color: c,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              rest <= 0
                  ? '${stand.anzahl} Schritte gegangen'
                  : '${stand.anzahl} ${stand.anzahl == 1 ? 'Schritt' : 'Schritte'}, noch $rest bis zur nächsten Stufe',
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
