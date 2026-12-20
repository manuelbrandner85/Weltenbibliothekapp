// Sources and further reading below an article, and the pages they open.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/akten/akten_modell.dart';
import '../../data/buecher/buch_katalog.dart';
import '../../data/wissen/artikel_beilage.dart';
import '../../services/unified_knowledge_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../energie/astral_journal_screen.dart';
import '../energie/calculators/akasha_chronicle_screen.dart';
import '../energie/calculators/audio_body_scan_screen.dart';
import '../energie/calculators/aura_quiz_screen.dart';
import '../energie/calculators/dream_interpretation_tool_screen.dart';
import '../energie/calculators/hermetic_calculator_screen.dart';
import '../energie/calculators/kabbalah_calculator_screen.dart';
import '../energie/calculators/mantra_guide_screen.dart';
import '../energie/calculators/moon_calendar_tool_screen.dart';
import '../energie/calculators/natal_chart_tool_screen.dart';
import '../energie/calculators/sacred_geometry_constructor_screen.dart';
import '../energie/calculators/shamanic_journey_tool_screen.dart';
import '../energie/calculators/synastry_chart_screen.dart';
import '../energie/chakra_hub_screen.dart';
import '../energie/frequency_generator_screen.dart';
import '../energie/meditation_timer_screen.dart';
import '../energie/planetary_transit_screen.dart';
import '../shared/akten/akten_screen.dart';
import '../shared/knowledge_reader_mode.dart';
import '../shared/secret_library_screen.dart';
import '../ursprung/alte_texte_screen.dart';
import '../ursprung/tools/gateway_room_screen.dart';
import '../ursprung/tools/rv_trainer_screen.dart';
import '../ursprung/ursprung_timeline_screen.dart';
import '../ursprung/wortlinie_screen.dart';
import '../vorhang/botschaften/cia_papier_screen.dart';
import '../vorhang/unseen/unseen_screen.dart';
import 'buecher/buchseite.dart';

AktenThema? akteMitId(String id) {
  for (final bereich in alleAktenBereiche) {
    for (final thema in bereich.themen) {
      if (thema.id == id) return thema;
    }
  }
  return null;
}

WBWorld _weltDerAkte(AktenThema thema) {
  bool in_(List<AktenBereich> list) =>
      list.any((bereich) => bereich.themen.contains(thema));
  if (in_(aktenMaterie)) return WBWorld.materie;
  if (in_(aktenEnergie)) return WBWorld.energie;
  if (in_(aktenUrsprung)) return WBWorld.ursprung;
  return WBWorld.vorhang;
}

final Map<String, WidgetBuilder> artikelSeiten = {
  'akasha': (_) => const AkashaChronicleScreen(),
  'alte_texte': (_) => const AlteTexteScreen(),
  'astraltagebuch': (_) => const AstralJournalScreen(),
  'aura': (_) => const AuraQuizScreen(),
  'bodyscan': (_) => const AudioBodyScanScreen(),
  'chakren': (_) => const ChakraHubScreen(),
  'cia_papier': (_) => const CiaPapierScreen(),
  'edda': (_) => BuchAnsicht(buchMitId('edda_simrock')!),
  'fernwahrnehmung': (_) => const RvTrainerScreen(),
  'geheime_bibliothek': (_) => const SecretLibraryScreen(),
  'gateway': (_) => const GatewayRoomScreen(),
  'geometrie': (_) => const SacredGeometryConstructorScreen(),
  'hermetik': (_) => const HermeticCalculatorScreen(),
  'horoskop': (_) => const NatalChartToolScreen(),
  'kabbala': (_) => const KabbalahCalculatorScreen(),
  'mantras': (_) => const MantraGuideScreen(),
  'meditation': (_) => const MeditationTimerScreen(),
  'mondkalender': (_) => const MoonCalendarToolScreen(),
  'partnerhoroskop': (_) => const SynastryChartScreen(),
  'schamanenreise': (_) => const ShamanicJourneyToolScreen(),
  'toene': (_) => const FrequencyGeneratorScreen(),
  'transite': (_) => const PlanetaryTransitScreen(),
  'traumtagebuch': (_) => const DreamInterpretationToolScreen(),
  'uebernatuerliches': (_) => const UnseenScreen(),
  'wortlinie': (_) => const WortlinieScreen(),
  'zeitleiste': (_) => const UrsprungTimelineScreen(),
};

Future<void> oeffneArtikelVerweis(BuildContext context, String ziel) async {
  final cut = ziel.indexOf(':');
  final art = ziel.substring(0, cut);
  final id = ziel.substring(cut + 1);
  Widget? page;
  switch (art) {
    case 'akte':
      final thema = akteMitId(id);
      if (thema != null) {
        page = AktenThemaScreen(world: _weltDerAkte(thema), thema: thema);
      }
    case 'seite':
      page = artikelSeiten[id]?.call(context);
    case 'artikel':
      final entry = await UnifiedKnowledgeService().getEntry(id);
      if (entry != null) {
        page = KnowledgeReaderMode(entry: entry, world: entry.world);
      }
  }
  if (!context.mounted) return;
  if (page == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Diese Stelle ließ sich gerade nicht öffnen.')));
    return;
  }
  final target = page;
  await Navigator.of(context)
      .push<void>(MaterialPageRoute(builder: (_) => target));
}

/// Remaining pictures, places to read on and the sources of one article.
class ArtikelAnhang extends StatelessWidget {
  const ArtikelAnhang({super.key, required this.beilage, required this.world});
  final ArtikelBeilage beilage;
  final WBWorld world;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final b in beilage.bilder.skip(1)) AktenBildKarte(world, b),
          if (beilage.weiter.isNotEmpty) ...[
            const WissenTitel('Hier geht es in der App weiter'),
            for (final v in beilage.weiter)
              InkWell(
                onTap: () => oeffneArtikelVerweis(context, v.ziel),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(children: [
                    Expanded(
                      child: Text(v.titel,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16, height: 1.4)),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.white38),
                  ]),
                ),
              ),
          ],
          if (beilage.quellen.isNotEmpty) ...[
            const WissenTitel('Selbst nachlesen'),
            for (final q in beilage.quellen) QuelleLink(q.name, q.url),
          ],
        ],
      );
}
