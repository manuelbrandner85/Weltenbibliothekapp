// "Recherche", the second tab of Ursprung: your own question, the
// "Große Fragen" and topics an admin added in ursprung_topics. The questions
// are part of the app, so they are the same with and without a connection.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/ursprung/grosse_fragen.dart';
import '../../services/fragen_spur.dart';
import '../../services/ursprung_topics_service.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/wissen/lese_begleiter.dart'
    show AussageEinordnen, BrueckenKarte;
import '../shared/erklaert/erklaert_screen.dart';
import '../shared/erklaert/verweis_zeile.dart';
import '../wissen/wissen_screen.dart';
import 'grosse_fragen_screen.dart';
import 'ursprung_modules_screen.dart';

class UrsprungResearchTab extends StatefulWidget {
  const UrsprungResearchTab({super.key, this.zusatz});

  /// Topics from the server, replaced in tests.
  final Future<List<UrsprungTopic>> Function()? zusatz;

  @override
  State<UrsprungResearchTab> createState() => _UrsprungResearchTabState();
}

class _UrsprungResearchTabState extends State<UrsprungResearchTab> {
  final _frage = TextEditingController();
  final _spur = FragenSpur.instance;
  List<UrsprungTopic> _zusatz = const [];

  @override
  void initState() {
    super.initState();
    _spur.addListener(_neu);
    _spur.lade();
    _lade();
  }

  @override
  void dispose() {
    _spur.removeListener(_neu);
    _frage.dispose();
    super.dispose();
  }

  void _neu() {
    if (mounted) setState(() {});
  }

  Future<void> _lade() async {
    final alle =
        await (widget.zusatz ?? UrsprungTopicsService.instance.fetch)();
    if (!mounted) return;
    setState(() => _zusatz = [
          for (final t in alle)
            if (!t.inDerApp) t,
        ]);
  }

  void _auf(Widget seite) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => seite));

  void _eigene() {
    final t = _frage.text.trim();
    FocusScope.of(context).unfocus();
    if (t.length < 2) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Bitte schreib deine Frage in das Feld.')));
      return;
    }
    _spur.eigeneFrage(t);
    _auf(WissenScreen(welt: 'ursprung', frage: t));
  }

  String _stand(String id) {
    final n = _spur.tiefe(id);
    if (n == 0) return '';
    return n == 5 ? 'Alle fünf Ebenen gelesen' : '$n von 5 Ebenen gelesen';
  }

  @override
  Widget build(BuildContext context) {
    final anderswo = fragenAnderswo.where(verweisGibtEs).toList();
    return RestrictionGate(
      scope: 'research_tools',
      toolLabel: 'Recherche',
      child: RefreshIndicator(
        onRefresh: _lade,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(kWBMargin, 16, kWBMargin,
              110 + MediaQuery.paddingOf(context).bottom),
          children: [
            const Text('Recherche',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text(
                'Stell deine eigene Frage oder geh einer der großen Fragen '
                'nach.',
                style: erklaertText),
            const SizedBox(height: 14),
            TextField(
              controller: _frage,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _eigene(),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Deine eigene Frage',
                hintStyle: const TextStyle(color: Colors.white60),
                filled: true,
                fillColor: const Color(0xFF15161A),
                suffixIcon: IconButton(
                  tooltip: 'Frage stellen',
                  icon: const Icon(Icons.search_rounded, color: erklaertGold),
                  onPressed: _eigene,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
                'Die Antwort kommt aus der Bibliothek und nennt ihre Quellen.',
                style: erklaertSub),
            const SizedBox(height: 8),
            WegZeile(
              titel: 'Deine Spurenkarte',
              unter: _spur.punkte.isEmpty
                  ? 'Hier sammelt sich dein Weg mit deinen Notizen.'
                  : _spur.punkte.length == 1
                      ? 'Eine Stelle auf deinem Weg'
                      : '${_spur.punkte.length} Stellen auf deinem Weg',
              icon: Icons.timeline_rounded,
              onTap: () => _auf(const SpurenkarteScreen()),
            ),
            const WissenTitel('Große Fragen'),
            const Text(
                'Jede Frage hat fünf Ebenen. Nach jeder entscheidest du, wohin '
                'du weitergehst.',
                style: erklaertSub),
            for (final f in grosseFragen)
              BildZeile(
                titel: f.titel,
                unter: f.kurz,
                oben: _stand(f.id),
                bild: f.titelbild?.datei,
                onTap: () => _auf(GrosseFrageScreen(frage: f)),
              ),
            for (final t in _zusatz)
              BildZeile(
                titel: t.title,
                unter: t.summary,
                onTap: () => _auf(ZusatzThemaScreen(t)),
              ),
            if (anderswo.isNotEmpty) ...[
              const WissenTitel('Diese Fragen haben schon eine eigene Seite'),
              for (final v in anderswo) VerweisZeile(v),
            ],
            const WissenTitel('Lernen und üben'),
            WegZeile(
              titel: 'Alle Lektionen von Ursprung',
              unter: 'Lektionen mit Übungen',
              icon: Icons.school_outlined,
              onTap: () => _auf(const UrsprungModulesScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

/// A topic an admin wrote in the database.
class ZusatzThemaScreen extends StatelessWidget {
  const ZusatzThemaScreen(this.thema, {super.key});
  final UrsprungTopic thema;

  @override
  Widget build(BuildContext context) {
    final url = thema.sourceUrl ?? '';
    final text = thema.detailMarkdown
        .replaceAll(RegExp(r'^#+\s*', multiLine: true), '')
        .replaceAll('**', '');
    return WBSubPage(
      world: WBWorld.ursprung,
      title: thema.title,
      children: [
        Text(thema.summary, style: erklaertSub),
        const SizedBox(height: 14),
        Text(text, style: erklaertText),
        if (url.isNotEmpty) QuelleLink(thema.sourceLabel ?? url, url),
        const SizedBox(height: 16),
        AussageEinordnen(
            aussage: '${thema.title}. ${thema.summary}',
            quelle: thema.sourceLabel ?? url),
        MentorFrage(titel: thema.title, text: '${thema.summary}\n\n$text'),
        BrueckenKarte(
            welt: 'ursprung', text: '${thema.title}. ${thema.summary} $text'),
      ],
    );
  }
}
