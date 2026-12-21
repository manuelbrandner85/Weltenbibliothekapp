// The Tresor: deep files of all four worlds, visible only to the root admin
// and to the people he unlocks. The database checks that; this page only
// shows what it gets.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/unified_world_map_screen.dart';
import 'tresor_analyse_screen.dart';
import 'tresor_epstein_screen.dart';
import 'tresor_bausteine.dart';
import 'tresor_chat_screen.dart';
import 'tresor_faelle_screen.dart';
import 'tresor_folgen_screen.dart';
import 'tresor_fragen_screen.dart';
import 'tresor_mitlesen_screen.dart';
import 'tresor_netz_screen.dart';
import 'tresor_pinnwand_screen.dart';
import 'tresor_suche_screen.dart';
import 'tresor_vergleich_screen.dart';
import 'tresor_zeitleiste_screen.dart';

export 'tresor_bausteine.dart' show tresorBelegFarbe;

const _rot = tresorRot;

class TresorScreen extends StatefulWidget {
  const TresorScreen({super.key, this.eintraege, this.service});

  /// Fixed entries for preview pictures; skips the database.
  final List<TresorAkte>? eintraege;
  final TresorService? service;

  /// In preview pictures the bells stay off the network.
  bool get vorschau => eintraege != null;

  @override
  State<TresorScreen> createState() => _TresorScreenState();
}

class _TresorScreenState extends State<TresorScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  List<TresorAkte>? _alle;
  String? _fehler;
  bool _zu = false;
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
    if (!status.darf) {
      setState(() => _zu = true);
      return;
    }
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
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Tresor',
      onRefresh: () => _laden(neu: true),
      children: [
        if (_zu)
          const Text(
              'Der Tresor ist verschlossen. Nur der Hauptadmin kann ihn für '
              'dich öffnen.',
              style: verborgenText)
        else if (_fehler != null)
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
  }

  List<Widget> _inhalt(List<TresorAkte> alle) {
    final inWelt = tresorFiltern(alle, welt: _welt);
    final arten = tresorArtenIn(inWelt);
    final art = arten.contains(_art) ? _art : null;
    final gezeigt = tresorFiltern(inWelt, art: art);
    return [
      const Text(
          'Freigegebene Akten, Gerichtsunterlagen, Aufnahmen und Leaks aus '
          'allen vier Welten. Zu jeder Akte: was sie zeigt, was dagegen '
          'spricht, und das Original.',
          style: verborgenText),
      const SizedBox(height: 16),
      _werkzeuge(alle),
      const SizedBox(height: 18),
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
      Text('${gezeigt.length} Akten', style: verborgenSub),
      for (final g in tresorGruppen(gezeigt)) ...[
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
            child: Text(
              _welt == null
                  ? '${tresorWelten[g.welt] ?? g.welt} · ${g.rubrik}'
                  : g.rubrik,
              style: verborgenName.copyWith(color: verborgenGold, fontSize: 18),
            ),
          ),
          TresorFolgenKnopf(tresorThemaRubrik(g.rubrik),
              service: widget.service, an: widget.vorschau ? false : null),
        ]),
        for (final e in g.eintraege)
          TresorAkteZeile(e,
              onTap: () => verborgenGeh(
                  context,
                  TresorAkteScreen(e,
                      service: widget.service, vorschau: widget.vorschau))),
      ],
    ];
  }

  Widget _werkzeuge(List<TresorAkte> alle) {
    final s = widget.service;
    final werkzeuge = <Widget>[
      TresorWerkzeug(Icons.mail_rounded, 'Der Fall Epstein',
          'Zeitleiste, Flüge, Geld, Prozesse und das ganze Archiv',
          onTap: () => verborgenGeh(context, const TresorEpsteinScreen())),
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
    ];
    return LayoutBuilder(builder: (context, c) {
      final spalten = c.maxWidth > 560 ? 4 : 2;
      final breite = (c.maxWidth - 10 * (spalten - 1)) / spalten;
      return Wrap(spacing: 10, runSpacing: 10, children: [
        for (final w in werkzeuge) SizedBox(width: breite, child: w),
      ]);
    });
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
}

class TresorAkteScreen extends StatefulWidget {
  const TresorAkteScreen(this.eintrag,
      {super.key, this.service, this.vorschau = false});
  final TresorAkte eintrag;
  final TresorService? service;

  /// In preview pictures the bell stays off the network.
  final bool vorschau;

  @override
  State<TresorAkteScreen> createState() => _TresorAkteScreenState();
}

class _TresorAkteScreenState extends State<TresorAkteScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  String? _deutsch;
  bool _uebersetzt = false;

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
    return WBSubPage(
      world: WBWorld.materie,
      title: e.rubrik,
      children: [
        Text(e.titel, style: verborgenName.copyWith(fontSize: 22, height: 1.3)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 6, children: [
          Semantics(
            button: true,
            label: 'Beleg-Ampel: Quellen zeigen',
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
        if (e.kurz.isNotEmpty) VerborgenSeite('Worum es geht', e.kurz),
        if (e.analyse.isNotEmpty)
          VerborgenSeite('Was die Akten zeigen', e.analyse),
        if (e.gegen.isNotEmpty) VerborgenSeite('Was dagegen spricht', e.gegen),
        if (e.auszug.isNotEmpty) _auszug(e),
        const SizedBox(height: 6),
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
  }

  Widget _auszug(TresorAkte e) {
    final deutsch = _deutsch;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WBPanel(
        world: WBWorld.materie,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Im Original',
                style: verborgenName.copyWith(color: verborgenGold)),
            const SizedBox(height: 8),
            Text('„${e.auszug}“',
                style: verborgenText.copyWith(fontStyle: FontStyle.italic)),
            if (deutsch != null) ...[
              const SizedBox(height: 12),
              Text('Auf Deutsch',
                  style: verborgenName.copyWith(color: verborgenGold)),
              const SizedBox(height: 6),
              Text(deutsch, style: verborgenText),
              const SizedBox(height: 4),
              const Text('Maschinell übersetzt.', style: verborgenSub),
            ] else if (e.fremdsprachig) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _uebersetzt ? null : () => unawaited(_uebersetzen()),
                style:
                    OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.translate_rounded, size: 18),
                label: Text(_uebersetzt
                    ? 'Wird übersetzt …'
                    : 'Auf Deutsch übersetzen'),
              ),
            ],
          ]),
        ),
      ),
    );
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
      TresorFolgenKnopf(tresorThemaRubrik(e.rubrik),
          service: s, an: widget.vorschau ? false : null, mitText: true),
    ]);
  }
}
