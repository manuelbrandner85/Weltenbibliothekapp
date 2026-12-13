import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/himmel_bilder.dart';
import '../../shared/akten/akten_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Naturphaenomene - curated knowledge (N4) and the shared look per kind.
// Works fully offline: every text here is bundled with the app.
// ─────────────────────────────────────────────────────────────────────────────

const Color kNpCyan = Color(0xFF00E9BB);
const Color kNpSurface = Color(0xFF0E0A08);
const Color kNpBg = Color(0xFF090705);
const Color kNpMuted = Color(0xB3FFFFFF);

/// One kind of natural phenomenon: filter chip, map symbol and explanation.
class PhenomenonKind {
  const PhenomenonKind({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.explanation,
    this.measure = '',
  });

  /// EONET category id (e.g. `severeStorms`). Earthquakes and volcanoes also
  /// collect the USGS and Smithsonian GVP entries.
  final String id;
  final String label;
  final IconData icon;
  final Color color;

  /// 3-6 sentences: how it forms and how it is measured.
  final String explanation;

  /// Short note on the scale used, shown as a heading line.
  final String measure;
}

const PhenomenonKind kKindStorm = PhenomenonKind(
  id: 'severeStorms',
  label: 'Sturm',
  icon: Icons.cyclone_rounded,
  color: Color(0xFF7FB7D9),
  measure: 'Windgeschwindigkeit in Knoten, Saffir-Simpson-Skala',
  explanation:
      'Tropische Wirbelstürme entstehen über Meeren, deren Oberfläche wärmer '
      'als etwa 26 °C ist: Warme, feuchte Luft steigt auf, kondensiert und '
      'setzt dabei Wärme frei, die den Wirbel weiter antreibt. Die '
      'Erdrotation (Corioliskraft) versetzt die Luftmassen in Drehung, '
      'deshalb bilden sie sich nicht direkt am Äquator. Gemessen wird die '
      'anhaltende Windgeschwindigkeit, meist in Knoten (1 kn = 1,852 km/h), '
      'durch Satelliten, Bojen und Aufklärungsflüge. Die Saffir-Simpson-Skala '
      'ordnet Hurrikane in fünf Kategorien ein: Kategorie 1 beginnt bei '
      '64 kn (119 km/h), Kategorie 5 bei 137 kn (252 km/h). Je nach Region '
      'heißen sie Hurrikan, Taifun oder Zyklon.',
);

const PhenomenonKind kKindIce = PhenomenonKind(
  id: 'seaLakeIce',
  label: 'Eis',
  icon: Icons.ac_unit,
  color: Color(0xFFB9D7E3),
  measure: 'Fläche in Quadratseemeilen (NM²)',
  explanation:
      'Erfasst werden vor allem große Eisberge, die von Schelfeisen in der '
      'Antarktis oder Grönland abbrechen (Kalben), sowie Eis auf Seen und '
      'Meeren. Das Abbrechen ist ein natürlicher Teil des Eiskreislaufs, '
      'seine Häufigkeit wird aber genau beobachtet. Eisberge werden per '
      'Satellit verfolgt und vom U.S. National Ice Center benannt, etwa '
      '„A68“. Ihre Größe wird als Fläche angegeben, oft in Quadratseemeilen. '
      'Meeresströmungen und Wind treiben sie über Jahre durch den Ozean, '
      'bis sie zerfallen.',
);

const PhenomenonKind kKindVolcano = PhenomenonKind(
  id: 'volcanoes',
  label: 'Vulkan',
  icon: Icons.whatshot,
  color: Color(0xFFD98A5F),
  measure: 'Vulkanexplosivitätsindex (VEI 0-8)',
  explanation:
      'Vulkane entstehen dort, wo geschmolzenes Gestein (Magma) aus dem '
      'Erdmantel aufsteigt: an Plattengrenzen und über sogenannten Hotspots '
      'wie Hawaii. Ob ein Ausbruch ruhig fließend oder explosiv verläuft, '
      'hängt vor allem vom Gas- und Kieselsäuregehalt des Magmas ab. '
      'Überwacht werden Vulkane mit Seismometern, Gasmessungen, '
      'GPS-Bodenhebung und Wärmebildern aus dem All. Die Stärke eines '
      'Ausbruchs beschreibt der Vulkanexplosivitätsindex (VEI) von 0 bis 8; '
      'jede Stufe steht für etwa zehnmal mehr ausgeworfenes Material. Das '
      'Smithsonian Global Volcanism Program fasst die Aktivität wöchentlich '
      'zusammen.',
);

const PhenomenonKind kKindDrought = PhenomenonKind(
  id: 'drought',
  label: 'Dürre',
  icon: Icons.wb_sunny_rounded,
  color: Color(0xFFD9B45F),
  measure: 'Niederschlagsdefizit, Bodenfeuchte, Dürre-Indizes',
  explanation: 'Eine Dürre ist eine über Wochen bis Jahre andauernde Phase mit '
      'deutlich weniger Niederschlag als üblich. Hohe Temperaturen und Wind '
      'verstärken sie, weil mehr Wasser verdunstet. Man unterscheidet '
      'meteorologische (zu wenig Regen), landwirtschaftliche (zu trockene '
      'Böden) und hydrologische Dürre (niedrige Flüsse und Grundwasser). '
      'Gemessen wird sie über Niederschlagsdaten, Satellitenmessungen der '
      'Bodenfeuchte und Indizes wie den standardisierten '
      'Niederschlagsindex (SPI).',
);

const PhenomenonKind kKindFlood = PhenomenonKind(
  id: 'floods',
  label: 'Flut',
  icon: Icons.water,
  color: Color(0xFF5F9FD9),
  measure: 'Pegelstand, Abfluss, überflutete Fläche',
  explanation:
      'Überschwemmungen entstehen, wenn mehr Wasser anfällt, als Boden und '
      'Gewässer aufnehmen können: durch Starkregen, Schneeschmelze, '
      'Sturmfluten an Küsten oder Dammbrüche. Versiegelte Flächen und '
      'gesättigte Böden lassen Wasser schneller abfließen. Gemessen werden '
      'Pegelstände und Abflussmengen an Messstellen; Radar-Satelliten '
      'erkennen überflutete Flächen auch durch Wolken hindurch.',
);

const PhenomenonKind kKindQuake = PhenomenonKind(
  id: 'earthquakes',
  label: 'Erdbeben',
  icon: Icons.vibration,
  color: Color(0xFFD9775F),
  measure: 'Momenten-Magnitude (Mw), Herdtiefe in km',
  explanation:
      'Erdbeben entstehen, wenn sich Spannungen zwischen Gesteinsblöcken '
      'der Erdkruste ruckartig an einer Bruchfläche lösen, meist an den '
      'Grenzen der tektonischen Platten. Die freigesetzte Energie breitet '
      'sich als Wellen aus, die Seismometer weltweit aufzeichnen. Die Stärke '
      'wird heute meist als Momenten-Magnitude (Mw) angegeben; sie ist '
      'logarithmisch: Eine Stufe mehr bedeutet etwa 32-mal mehr Energie. '
      'Wie stark ein Beben an der Oberfläche wirkt, hängt zusätzlich von der '
      'Herdtiefe und vom Untergrund ab. Beben unter etwa 2,5 werden selten '
      'gespürt; täglich ereignen sich weltweit viele Hundert messbare Beben.',
);

const PhenomenonKind kKindLandslide = PhenomenonKind(
  id: 'landslides',
  label: 'Erdrutsch',
  icon: Icons.landscape,
  color: Color(0xFFB0906A),
  measure: 'betroffene Fläche, Volumen',
  explanation: 'Bei einem Erdrutsch gleiten Boden, Geröll oder Fels einen Hang '
      'hinab, wenn die Schwerkraft die Haltekraft des Untergrunds '
      'übersteigt. Auslöser sind meist starke oder lange Regenfälle, '
      'Schneeschmelze, Erdbeben oder Eingriffe in den Hang. Erfasst werden '
      'Erdrutsche über Meldungen, Luft- und Satellitenbilder; gefährdete '
      'Hänge werden mit Bewegungs- und Feuchtesensoren überwacht.',
);

const PhenomenonKind kKindSnow = PhenomenonKind(
  id: 'snow',
  label: 'Schnee',
  icon: Icons.cloud_rounded,
  color: Color(0xFFDCE6EC),
  measure: 'Schneehöhe, Neuschnee in cm',
  explanation:
      'Erfasst werden außergewöhnliche Schneefälle und Schneestürme. Schnee '
      'entsteht, wenn Wasserdampf in Wolken bei Temperaturen unter dem '
      'Gefrierpunkt direkt zu Eiskristallen wird, die beim Fallen nicht '
      'schmelzen. Besonders viel Schnee fällt, wenn feuchte Luft auf kalte '
      'Luftmassen oder Gebirge trifft, etwa beim Lake-Effect an großen '
      'Seen. Gemessen werden Schneehöhe und Neuschneemenge an '
      'Wetterstationen sowie die Schneebedeckung per Satellit.',
);

const PhenomenonKind kKindDust = PhenomenonKind(
  id: 'dustHaze',
  label: 'Staub',
  icon: Icons.air_rounded,
  color: Color(0xFFC9A877),
  measure: 'Aerosol-optische Dicke (AOD)',
  explanation:
      'Staub- und Dunstfahnen entstehen, wenn starker Wind feine Partikel '
      'aus Wüsten wie der Sahara aufwirbelt oder Rauch und Dunst sich über '
      'großen Regionen sammeln. Saharastaub kann Tausende Kilometer weit '
      'getragen werden und düngt dabei sogar den Amazonas-Regenwald. '
      'Satelliten messen die Trübung der Atmosphäre als aerosol-optische '
      'Dicke (AOD); am Boden erfassen Messstationen den Feinstaub.',
);

const PhenomenonKind kKindTemp = PhenomenonKind(
  id: 'tempExtremes',
  label: 'Temperatur',
  icon: Icons.local_fire_department,
  color: Color(0xFFD96F6F),
  measure: 'Abweichung vom langjährigen Mittel in °C',
  explanation:
      'Hitze- und Kältewellen sind Zeiträume mit Temperaturen deutlich über '
      'oder unter dem für Ort und Jahreszeit üblichen Bereich. Häufige '
      'Ursache sind stabile Hochdrucklagen, die Luftmassen tagelang an '
      'einem Ort halten. Gemessen wird an Wetterstationen in zwei Metern '
      'Höhe im Schatten; Satelliten liefern zusätzlich die Temperatur der '
      'Landoberfläche. Bewertet wird die Abweichung vom langjährigen '
      'Mittel.',
);

const PhenomenonKind kKindWaterColor = PhenomenonKind(
  id: 'waterColor',
  label: 'Wasserfärbung',
  icon: Icons.water_drop,
  color: Color(0xFF5FC9B0),
  measure: 'Chlorophyll-Konzentration, Satelliten-Farbmessung',
  explanation:
      'Ungewöhnliche Wasserfärbungen entstehen meist durch Algenblüten: '
      'Bei viel Licht, Wärme und Nährstoffen vermehren sich winzige Algen '
      'oder Cyanobakterien so stark, dass sich das Wasser grün, braun oder '
      'rot färbt. Auch Sedimente nach Regenfällen können Küstengewässer '
      'färben. Satelliten messen die Farbe des Wassers in mehreren '
      'Wellenlängen und leiten daraus die Chlorophyll-Konzentration ab.',
);

const PhenomenonKind kKindManmade = PhenomenonKind(
  id: 'manmade',
  label: 'Menschengemacht',
  icon: Icons.warning_amber_rounded,
  color: Color(0xFFA0A0A0),
  explanation:
      'In dieser Kategorie führt NASA EONET Ereignisse, die durch Menschen '
      'ausgelöst wurden, etwa Industrieunfälle oder Ölverschmutzungen, '
      'sofern sie aus dem All sichtbar sind. Sie werden wie Naturereignisse '
      'über Satellitenbilder beobachtet.',
);

/// Kinds with a filter chip, in display order.
const List<PhenomenonKind> kPhenomenonKinds = [
  kKindStorm,
  kKindQuake,
  kKindVolcano,
  kKindIce,
  kKindFlood,
  kKindDrought,
  kKindLandslide,
  kKindSnow,
  kKindDust,
  kKindTemp,
  kKindWaterColor,
];

/// Look-up by EONET category id; unknown ids fall back to [kKindManmade].
PhenomenonKind phenomenonKindFor(String id) {
  for (final k in kPhenomenonKinds) {
    if (k.id == id) return k;
  }
  return kKindManmade;
}

/// USGS PAGER alert levels, explained calmly.
String quakeAlertLabel(String alert) {
  switch (alert) {
    case 'green':
      return 'Warnstufe Grün: kaum Schäden erwartet';
    case 'yellow':
      return 'Warnstufe Gelb: örtlich Schäden möglich';
    case 'orange':
      return 'Warnstufe Orange: erhebliche Schäden möglich';
    case 'red':
      return 'Warnstufe Rot: schwere Schäden wahrscheinlich';
    default:
      return '';
  }
}

Color quakeAlertColor(String alert) {
  switch (alert) {
    case 'green':
      return const Color(0xFF6FBF8F);
    case 'yellow':
      return const Color(0xFFD9C35F);
    case 'orange':
      return const Color(0xFFD98F4F);
    case 'red':
      return const Color(0xFFD95F5F);
    default:
      return kNpMuted;
  }
}

/// Calm colour ramp for an earthquake magnitude.
Color quakeMagColor(double mag) {
  if (mag >= 7) return const Color(0xFFC94F4F);
  if (mag >= 6) return const Color(0xFFD9774F);
  if (mag >= 5) return const Color(0xFFD9A04F);
  if (mag >= 4) return const Color(0xFFCFC25F);
  return const Color(0xFF6FBFA0);
}

const String kQuakeExtraNote =
    'Die Warnstufe stammt aus dem USGS-System PAGER und schätzt die '
    'möglichen Folgen anhand von Stärke, Lage und Bevölkerungsdichte. Ein '
    'Tsunami-Hinweis bedeutet nur, dass das Beben im Meer lag und stark genug '
    'war, um geprüft zu werden - verbindliche Warnungen geben die regionalen '
    'Tsunami-Warnzentren heraus.';

/// Collapsible explanation card (N4) - used on detail pages and in sheets.
class PhenomenonInfoCard extends StatelessWidget {
  const PhenomenonInfoCard({
    super.key,
    required this.kind,
    this.initiallyExpanded = false,
    this.extra,
  });

  final PhenomenonKind kind;
  final bool initiallyExpanded;

  /// Optional additional paragraph (e.g. PAGER alert explanation).
  final String? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        color: kNpSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kind.color.withValues(alpha: 0.35)),
      ),
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          iconColor: kNpCyan,
          collapsedIconColor: kNpCyan,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Icon(kind.icon, color: kind.color, size: 18),
          title: Text('Was ist das? ${kind.label}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          subtitle: kind.measure.isEmpty
              ? null
              : Text(kind.measure,
                  style: TextStyle(
                      color: kNpCyan.withValues(alpha: 0.8), fontSize: 14)),
          children: [
            if (phaenomenBilder[kind.id] case final b?)
              AktenBildKarte(WBWorld.ursprung, b),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(kind.explanation,
                  style: const TextStyle(
                      color: kNpMuted, fontSize: 14, height: 1.5)),
            ),
            if (extra != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(extra!,
                    style: const TextStyle(
                        color: kNpMuted, fontSize: 14, height: 1.5)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens the explanation for [kind] as a bottom sheet (from the "i" on a
/// filter chip).
Future<void> showPhenomenonInfo(BuildContext context, PhenomenonKind kind) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: kNpSurface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(kind.icon, color: kind.color, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(kind.label,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ),
              ]),
              if (kind.measure.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text('Gemessen: ${kind.measure}',
                    style: TextStyle(
                        color: kNpCyan.withValues(alpha: 0.85), fontSize: 14)),
              ],
              const SizedBox(height: 12),
              if (phaenomenBilder[kind.id] case final b?)
                AktenBildKarte(WBWorld.ursprung, b),
              Text(kind.explanation,
                  style: const TextStyle(
                      color: kNpMuted, fontSize: 15, height: 1.55)),
              if (kind.id == kKindQuake.id) ...[
                const SizedBox(height: 12),
                const Text(kQuakeExtraNote,
                    style:
                        TextStyle(color: kNpMuted, fontSize: 14, height: 1.5)),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
