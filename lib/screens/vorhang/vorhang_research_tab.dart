// Research tab of Vorhang: search through the whole app and free sources,
// folders with examples and experiments, conversations, games and terms.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/vorhang/begriffe.dart';
import '../../data/vorhang/mappen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb_section_header.dart';
import '../materie/tools/osint_tools_hub.dart';
import '../shared/akten/akten_screen.dart';
import 'bilder_luegen_screen.dart';
import 'gespraech_screen.dart';
import 'versuche_screen.dart';
import 'see_through_screen.dart';
import 'verhandlung_screen.dart';
import 'vorhang_lesson_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _leise = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

class VorhangResearchTab extends StatefulWidget {
  const VorhangResearchTab({super.key});

  @override
  State<VorhangResearchTab> createState() => _VorhangResearchTabState();
}

class _VorhangResearchTabState extends State<VorhangResearchTab> {
  final _frage = TextEditingController();

  @override
  void dispose() {
    _frage.dispose();
    super.dispose();
  }

  void _suche(String wort) {
    final q = wort.trim();
    if (q.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    GlobalSearchSheet.open(context, frage: q);
  }

  void _geh(Widget seite) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => seite));

  @override
  Widget build(BuildContext context) {
    final gruppen = {for (final b in vorhangBegriffe) b.gruppe};
    return RestrictionGate(
      scope: 'research_tools',
      toolLabel: 'Recherche-Tools',
      child: Material(
        type: MaterialType.transparency,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(kWBMargin, 16, kWBMargin, 100),
          children: [
            const WbSectionHeader(label: 'Recherche'),
            const SizedBox(height: 6),
            const Text(
                'Such zuerst in der ganzen App. Darunter findest du Wege zu '
                'freien Quellen.',
                style: _leise),
            const SizedBox(height: 12),
            TextField(
              controller: _frage,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              cursorColor: _gold,
              textInputAction: TextInputAction.search,
              onSubmitted: _suche,
              decoration: InputDecoration(
                hintText: 'Wonach suchst du?',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF15161A),
                suffixIcon: IconButton(
                  tooltip: 'Suchen',
                  icon: const Icon(Icons.search, color: _gold),
                  onPressed: () => _suche(_frage.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 26),
            const WbSectionHeader(label: 'Themenmappen'),
            const SizedBox(height: 6),
            Text(vorhangMappen.einleitung, style: _leise),
            for (final t in vorhangMappen.themen)
              AktenThemaZeile(WBWorld.vorhang, t),
            const SizedBox(height: 26),
            const WbSectionHeader(label: 'Selbst ausprobieren'),
            const SizedBox(height: 6),
            WBPhotoRow(
              photo: 'assets/live/scene_schuld.webp',
              icon: Icons.forum_outlined,
              label: 'Gespräche durchspielen',
              sub: 'Was antwortest du, und was passiert dann?',
              onTap: () => _geh(const GespraecheScreen()),
            ),
            WBPhotoRow(
              photo: 'assets/live/scene_falschewahl.webp',
              icon: Icons.handshake_outlined,
              label: 'Verhandeln üben',
              sub: 'Ziel, Grenze, Plan B: Runde für Runde zur Einigung',
              onTap: () => _geh(const VerhandlungenScreen()),
            ),
            WBPhotoRow(
              photo: 'assets/live/scene_gruppe.webp',
              icon: Icons.groups,
              label: 'Versuche zum Mitmachen',
              sub: 'Milgram, Asch und andere: Wie hättest du gehandelt?',
              onTap: () => _geh(const VersucheScreen()),
            ),
            WBPhotoRow(
              photo: 'assets/live/scene_zeitdruck.webp',
              icon: Icons.quiz,
              label: 'Durchschaut?',
              sub: 'Tricks aus dem Alltag erkennen',
              onTap: () => _geh(const SeeThroughScreen()),
            ),
            WBPhotoRow(
              photo: wbToolPhoto('vorhang_decoder'),
              icon: Icons.photo_library_outlined,
              label: 'Wenn Bilder lügen',
              sub: 'Zwei Fassungen eines Fotos: Wer ist verschwunden?',
              onTap: () => _geh(const BilderLuegenScreen()),
            ),
            WBPhotoRow(
              photo: wbToolPhoto('vorhang_netzwerke'),
              icon: Icons.hub_rounded,
              label: 'Macht-Netz',
              sub: 'Wer hängt mit wem zusammen? Mit Quelle je Verbindung',
              onTap: () => openMaterieTool(context, 'netz'),
            ),
            const SizedBox(height: 26),
            const WbSectionHeader(label: 'Kurz erklärt'),
            for (final g in gruppen)
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  iconColor: _gold,
                  collapsedIconColor: Colors.white54,
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  title: Text(g,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 17)),
                  children: [
                    for (final b in vorhangBegriffe)
                      if (b.gruppe == g) BegriffKarte(b, mitName: true),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            const Text(
                'Es gibt auch Bücher, die noch geschützt sind und deshalb '
                'nicht in der App stehen: „Power“ von Robert Greene, „Die '
                'Psychologie des Überzeugens“ von Robert Cialdini und „Das '
                'Harvard-Konzept“ von Roger Fisher und William Ury. Viele '
                'Büchereien verleihen sie.',
                style: _leise),
          ],
        ),
      ),
    );
  }
}

/// One term with the way to its lesson.
class BegriffKarte extends StatelessWidget {
  const BegriffKarte(this.begriff, {super.key, this.mitName = false});
  final Begriff begriff;
  final bool mitName;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mitName) ...[
              Text(begriff.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
            ],
            Text(begriff.text, style: _leise),
            TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: _gold, padding: EdgeInsets.zero),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        VorhangLessonScreen(moduleCode: begriff.lektion)),
              ),
              child: const Text('Zur Lektion mit Beispielen und Quellen'),
            ),
          ],
        ),
      );
}

/// A term on its own page, opened from the search.
class BegriffScreen extends StatelessWidget {
  const BegriffScreen(this.begriff, {super.key});
  final Begriff begriff;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: begriff.name,
        children: [BegriffKarte(begriff)],
      );
}
