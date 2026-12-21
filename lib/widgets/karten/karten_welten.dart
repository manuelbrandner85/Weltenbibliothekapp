// The places of all four worlds in one form, with the categories, colours
// and icons of each world. Materie and Energie keep their own data classes;
// here they are read into KartenOrt so that all maps share one map.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/energie_kraftorte.dart';
import '../../data/karten_modell.dart';
import '../../data/karten_orte_mehr.dart';
import '../../data/materie_locations.dart';
import '../../data/materie_ufo_orte.dart';
import '../../data/ursprung_research_sites.dart';
import '../../data/vorhang_power_centers.dart';
import '../../models/location_category.dart';
import '../../models/materie_location_detail.dart';
import '../../screens/energie/energie_karte_tab_pro.dart';
import '../../screens/ursprung/ursprung_map_tab.dart';
import '../../screens/vorhang/vorhang_map_tab.dart';
import 'karten_tab.dart';

KartenOrt materieAlsOrt(MaterieLocationDetail m) => KartenOrt(
      name: m.name,
      badge: '',
      founded: m.description,
      description: m.detailedInfo,
      category: m.category.name,
      land: '',
      lat: m.position.latitude,
      lng: m.position.longitude,
      leute: m.leute,
      verbindungen: m.verbindungen,
      quellen: m.sources,
      videos: m.videoUrls,
      akten: m.akten,
      auch: m.auch,
      imageUrl: m.imageUrls.isEmpty ? null : m.imageUrls.first,
      jahr: m.date?.year,
      zeitleiste: m.zeitleiste,
      stichworte: m.keywords,
      bilder: m.imageUrls.skip(1).toList(),
    );

KartenOrt energieAlsOrt(EnergieLocationDetail e) => KartenOrt(
      name: e.name,
      badge: '',
      founded: e.description,
      description: e.detailedInfo,
      category: e.category.name,
      land: '',
      lat: e.position.latitude,
      lng: e.position.longitude,
      leute: e.leute,
      verbindungen: e.verbindungen,
      quellen: e.sources,
      videos: e.videoUrls,
      akten: e.akten,
      alteNamen: e.alteNamen,
      auch: e.auch,
      imageUrl: e.imageUrls.isEmpty ? null : e.imageUrls.first,
      jahr: e.jahr,
      zeitleiste: e.zeitleiste,
      stichworte: e.keywords,
      bilder: e.imageUrls.skip(1).toList(),
    );

final List<KartenOrt> materieOrte = [
  for (final m in allMaterieLocations) materieAlsOrt(m),
  ...materieUfoOrte,
  ...mehrOrte('materie'),
];

final List<KartenOrt> energieOrte = [
  for (final e in allEnergieLocations) energieAlsOrt(e),
  ...mehrOrte('energie'),
];

final List<KartenOrt> vorhangOrte = [
  ...allVorhangCenters,
  ...mehrOrte('vorhang'),
];

final List<KartenOrt> ursprungOrte = [
  ...allUrsprungSites,
  ...mehrOrte('ursprung'),
];

/// Built-in places of a world.
List<KartenOrt> kartenOrteDerWelt(String welt) => switch (welt) {
      'materie' => materieOrte,
      'energie' => energieOrte,
      'vorhang' => vorhangOrte,
      _ => ursprungOrte,
    };

/// Filters of a world map.
List<KartenKategorie> kartenKategorienDerWelt(String welt) => switch (welt) {
      'materie' => materieKategorien,
      'energie' => energieKategorien,
      'vorhang' => vorhangKategorien,
      _ => ursprungKategorien,
    };

KartenKategorie kartenKategorie(String welt, String id) {
  final alle = kartenKategorienDerWelt(welt);
  return alle.firstWhere((k) => k.id == id, orElse: () => alle.first);
}

String materieKategorieName(LocationCategory c) => switch (c) {
      LocationCategory.geopolitics => 'Geopolitik',
      LocationCategory.alternativeMedia => 'Freie Medien',
      LocationCategory.research => 'Forschung',
      LocationCategory.transparency => 'Transparenz',
      LocationCategory.assassinations => 'Attentate',
      LocationCategory.wars => 'Kriege',
      LocationCategory.finance => 'Finanzen',
      LocationCategory.secretSocieties => 'Geheimbünde',
      LocationCategory.ufo => 'UFO',
      LocationCategory.deepState => 'Staat im Staat',
      LocationCategory.surveillance => 'Überwachung',
      LocationCategory.biotech => 'Biotech',
      LocationCategory.ancientCivilizations => 'Antike',
      LocationCategory.religion => 'Religion',
      LocationCategory.archaeology => 'Archäologie',
      LocationCategory.technology => 'Technologie',
      LocationCategory.medicine => 'Medizin',
      LocationCategory.art => 'Kunst',
      LocationCategory.science => 'Wissenschaft',
      LocationCategory.exploration => 'Entdeckung',
      LocationCategory.revolution => 'Revolution',
      LocationCategory.disasters => 'Katastrophe',
      LocationCategory.falseFlags => 'Falsche Flagge',
      LocationCategory.propaganda => 'Propaganda',
      LocationCategory.censorship => 'Zensur',
      LocationCategory.epstein => 'Fall Epstein',
    };

Color materieKategorieFarbe(LocationCategory c) => switch (c) {
      LocationCategory.geopolitics => const Color(0xFF4CAF50),
      LocationCategory.alternativeMedia => const Color(0xFFF44336),
      LocationCategory.research => const Color(0xFFAD22C5),
      LocationCategory.transparency => const Color(0xFFFFEB3B),
      LocationCategory.assassinations => const Color(0xFFFF5722),
      LocationCategory.wars => const Color(0xFF795548),
      LocationCategory.finance => const Color(0xFF2196F3),
      LocationCategory.secretSocieties => const Color(0xFF6E39CD),
      LocationCategory.ufo => const Color(0xFF00D3ED),
      LocationCategory.deepState => const Color(0xFF607D8B),
      LocationCategory.surveillance => const Color(0xFFFF9800),
      LocationCategory.biotech => const Color(0xFF8BC34A),
      LocationCategory.ancientCivilizations => const Color(0xFF9E9D24),
      LocationCategory.religion => const Color(0xFF5D4037),
      LocationCategory.archaeology => const Color(0xFF8D6E63),
      LocationCategory.technology => const Color(0xFF455A64),
      LocationCategory.medicine => const Color(0xFF00897B),
      LocationCategory.art => const Color(0xFFE91E63),
      LocationCategory.science => const Color(0xFF107EEB),
      LocationCategory.exploration => const Color(0xFF388E3C),
      LocationCategory.revolution => const Color(0xFFD32F2F),
      LocationCategory.disasters => const Color(0xFFFF6F00),
      LocationCategory.falseFlags => const Color(0xFF37474F),
      LocationCategory.propaganda => const Color(0xFF7316AC),
      LocationCategory.censorship => const Color(0xFF212121),
      LocationCategory.epstein => const Color(0xFFD32F2F),
    };

IconData materieKategorieIcon(LocationCategory c) => switch (c) {
      LocationCategory.geopolitics => Icons.public,
      LocationCategory.alternativeMedia => Icons.newspaper,
      LocationCategory.research => Icons.science,
      LocationCategory.transparency => Icons.lock_open,
      LocationCategory.assassinations => Icons.warning,
      LocationCategory.wars => Icons.gavel,
      LocationCategory.finance => Icons.attach_money,
      LocationCategory.secretSocieties => Icons.groups,
      LocationCategory.ufo => Icons.flight,
      LocationCategory.deepState => Icons.shield,
      LocationCategory.surveillance => Icons.visibility,
      LocationCategory.biotech => Icons.biotech,
      LocationCategory.ancientCivilizations => Icons.account_balance,
      LocationCategory.religion => Icons.church,
      LocationCategory.archaeology => Icons.museum,
      LocationCategory.technology => Icons.settings,
      LocationCategory.medicine => Icons.healing,
      LocationCategory.art => Icons.palette,
      LocationCategory.science => Icons.science_outlined,
      LocationCategory.exploration => Icons.explore,
      LocationCategory.revolution => Icons.campaign,
      LocationCategory.disasters => Icons.emergency,
      LocationCategory.falseFlags => Icons.flag,
      LocationCategory.propaganda => Icons.volume_up,
      LocationCategory.censorship => Icons.block,
      LocationCategory.epstein => Icons.warning_amber,
    };

/// Categories of the Materie map that have places, in enum order.
final List<KartenKategorie> materieKategorien = [
  for (final c in LocationCategory.values)
    if (allMaterieLocations.any((l) => l.category == c))
      KartenKategorie(c.name, materieKategorieName(c), materieKategorieIcon(c),
          materieKategorieFarbe(c)),
];

/// Categories of the Energie map that have places, in enum order.
final List<KartenKategorie> energieKategorien = [
  for (final c in EnergieCategory.values)
    if (allEnergieLocations.any((l) => l.category == c))
      KartenKategorie(c.name, c.label, c.icon, c.color),
];
