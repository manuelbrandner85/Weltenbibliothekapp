import 'package:latlong2/latlong.dart';
import '../models/materie_location_detail.dart';
import 'karten_modell.dart';
import '../models/location_category.dart';

/// Materie Location Data
///
/// Places of the Materie map. Wikipedia links were read in December 2026.

final List<MaterieLocationDetail> allMaterieLocations = [
  // ANTIKE ZIVILISATIONEN (10.000 Jahre Geschichte!)

  MaterieLocationDetail(
    name: 'Göbekli Tepe - Ältester Tempel',
    description:
        'Älteste bekannte megalithische Tempelanlage der Welt (ca. 9600 v.Chr.)',
    detailedInfo: '''Was Forschung und Behörden sagen
Göbekli Tepe in der heutigen Türkei ist die älteste bekannte Tempelanlage der Menschheit. Erbaut um 9600 v.Chr., noch vor der Erfindung der Landwirtschaft. Monumentale T-förmige Steinpfeiler mit Tierreliefs. Der Fund zeigte, dass Menschen schon vor der Landwirtschaft gemeinsam große Bauten errichteten.

Was andere vermuten
Manche vermuten eine hoch entwickelte, vergessene Kultur der Vorzeit. Astronomische Ausrichtungen der Pfeiler. Mögliche Verbindung zu Atlantis-Legenden. Frage: Wer baute solche Monumentalbauten vor der Sesshaftwerdung?

Worauf sich das stützt
Klaus Schmidt Ausgrabungen (1995-2014); Radiokarbondatierung auf rund 9600 v.Chr.; T-Pfeiler bis 5,5m hoch, 10 Tonnen schwer; komplexe Tierreliefs (Füchse, Schlangen, Skorpione); neuere Grabungen fanden auch Wohnhäuser, Mahlsteine und Zisternen; rund 20 Steinkreise zeichnen sich im Boden ab.''',
    position: const LatLng(37.2233, 38.9225),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Göbekli Tepe',
      'Steinzeit',
      'Megalithen',
      'Türkei',
      'Neolithikum',
      'Tempel'
    ],
    date: DateTime(-9600, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/G%C3%B6bekli_Tepe%2C_Urfa.jpg/960px-G%C3%B6bekli_Tepe%2C_Urfa.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/G%C3%B6bekli_Tepe_Pillar.JPG/960px-G%C3%B6bekli_Tepe_Pillar.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/G%C3%B6beklitepe_Building_C_5372_%28cropped%29.jpg/960px-G%C3%B6beklitepe_Building_C_5372_%28cropped%29.jpg',
    ],
    videoUrls: [
      'z2k5A7W0gAQ',
    ],
    sources: [
      'Klaus Schmidt: "Sie bauten die ersten Tempel" (Verlag C.H.Beck, 2006) - 282 Seiten',
      'Radiokarbondatierung Universität Heidelberg (1995-2000)',
      'German Archaeological Institute Excavation Reports (1995-2014)',
      'National Geographic: "The Birth of Religion" (2011)',
      'Andrew Curry: "Göbekli Tepe: The World\'s First Temple?" Smithsonian Magazine (2008)',
      'UNESCO World Heritage Nomination (2018) - 150 Seiten',
      'Wikipedia: Göbekli Tepe | https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe',
    ],
    auch: [
      'energie|Göbekli Tepe',
      'ursprung|Göbekli Tepe',
    ],
  ),

  MaterieLocationDetail(
    name: 'Stonehenge Megalithen',
    description:
        'Prähistorisches Monument mit astronomischer Bedeutung (ca. 3000-2000 v.Chr.)',
    detailedInfo: '''Was Forschung und Behörden sagen
Stonehenge wurde zwischen 3000-2000 v.Chr. in mehreren Phasen erbaut. Monumentale Steinkreise mit Sarsen-Steinen (bis 25 Tonnen) und Blausteinen (aus Wales, 240km entfernt). Astronomische Ausrichtung zur Sommersonnenwende. UNESCO Weltkulturerbe.

Was andere vermuten
Mögliche Ley-Line-Kreuzung. Energiezentrum der Antike. Heilstätte und astronomisches Observatorium. Fragezeichen über Transport der Blausteine. Stonehenge als Teil eines größeren megalithischen Netzwerks in Großbritannien.

Worauf sich das stützt
Radiokarbondatierung 3000-2000 v.Chr.; Sarsen-Steine 25 Tonnen; Blausteine aus Preseli Hills (Wales); Sonnenwend-Alignment präzise; 56 Aubrey-Löcher (Gruben im Kreideboden); Woodhenge und Durrington Walls in der Nähe.''',
    position: const LatLng(51.1789, -1.8262),
    category: LocationCategory.ancientCivilizations,
    keywords: ['Stonehenge', 'England', 'Megalithen', 'Druiden', 'Astronomie'],
    date: DateTime(-3000, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/Stonehenge2007_07_30.jpg/960px-Stonehenge2007_07_30.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f4/Stonehenge_1877.JPG/960px-Stonehenge_1877.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Stonehenge_from_the_air_-_Philip_Henry_Sharpe_%28Royal_Engineers%29_-_1906.jpg/960px-Stonehenge_from_the_air_-_Philip_Henry_Sharpe_%28Royal_Engineers%29_-_1906.jpg',
    ],
    videoUrls: [
      'V0rXi0hMDyU',
      'ul3VenDTTg8',
    ],
    sources: [
      'English Heritage: "Stonehenge - Complete History and Archaeology" (2020) - 384 Seiten',
      'Gerald Hawkins: "Stonehenge Decoded" (1965) - Astronomische Analyse',
      'John North: "Stonehenge: Neolithic Man and the Cosmos" Oxford University Press (1996) - 624 Seiten',
      'Mike Parker Pearson: "Stonehenge" Simon & Schuster (2012) - 448 Seiten',
      'Royal College of Art Acoustic Study (2012) - Klangeigenschaften',
      'Radiokarbondatierung English Heritage (1995-2008)',
      'Wikipedia: Stonehenge | https://de.wikipedia.org/wiki/Stonehenge',
    ],
    auch: [
      'energie|Stonehenge',
      'ursprung|Stonehenge',
    ],
  ),

  MaterieLocationDetail(
    name: 'Große Pyramide von Gizeh',
    description: 'Einziges erhaltenes Weltwunder der Antike (ca. 2560 v.Chr.)',
    detailedInfo: '''Was Forschung und Behörden sagen
Die Cheops-Pyramide wurde um 2560 v.Chr. als Grabmal für Pharao Cheops erbaut. Höhe ursprünglich 146,6m. Ca. 2,3 Millionen Steinblöcke (durchschnittlich 2,5 Tonnen). Bauzeit laut Herodot: 20 Jahre. Präzise astronomische Ausrichtung. UNESCO Weltkulturerbe.

Was andere vermuten
Technologie-Rätsel: Wie wurden Millionen Tonnen Steine ohne moderne Werkzeuge bewegt? Innere Hohlräume noch unentdeckt? Mögliche Energiemaschine (Pyramiden-Energie-Theorien). Präzision deutet auf fortgeschrittenes Wissen hin. Alternative Datierung?

Worauf sich das stützt
Radiokarbondatierung ~2550 v.Chr.; 2,3 Millionen Steinblöcke; Präzision: Abweichung <1%; Königskammer aus Granit (800km Transport); vier Luftschächte; Pyramidion (Spitze) fehlt; Teil der Pyramiden von Gizeh (Cheops, Chephren, Mykerinos).''',
    position: const LatLng(29.9792, 31.1342),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Gizeh',
      'Pyramiden',
      'Ägypten',
      'Cheops',
      'Pharao',
      'Weltwunder'
    ],
    date: DateTime(-2560, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Great_Pyramid_of_Giza_-_Pyramid_of_Khufu.jpg/960px-Great_Pyramid_of_Giza_-_Pyramid_of_Khufu.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/47/%22Pyramids_of_Ghizeh.%22_1893.jpg/960px-%22Pyramids_of_Ghizeh.%22_1893.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/All_Gizah_Pyramids.jpg/960px-All_Gizah_Pyramids.jpg',
    ],
    videoUrls: [
      'VIaCNZ_ksS8',
      'kxqRiEYARRU',
    ],
    sources: [
      'Mark Lehner: "The Complete Pyramids" Thames & Hudson (1997) - 256 Seiten',
      'I.E.S. Edwards: "The Pyramids of Egypt" Penguin (1993) - 304 Seiten',
      'Radiokarbondatierung David H. Koch (1984, 1995, 1999)',
      'Zahi Hawass: "The Pyramids" White Star (2007) - 400 Seiten',
      'Napoleon Bonaparte Expedition (1798) - Erste wissenschaftliche Vermessung',
      'Egyptian Antiquities Organization Excavation Reports (1880-2020)',
      'Wikipedia: Cheops-Pyramide | https://de.wikipedia.org/wiki/Cheops-Pyramide',
    ],
    auch: [
      'energie|Pyramiden von Gizeh',
      'ursprung|Gizeh und seine offenen Fragen',
    ],
  ),

  MaterieLocationDetail(
    name: 'Untergang von Atlantis',
    description:
        'Legendäre versunkene Zivilisation nach Platon (ca. 9600 v.Chr.)',
    detailedInfo: '''Was Platon schreibt
Platon beschrieb Atlantis in "Timaios" und "Kritias" (ca. 360 v.Chr.). Fortgeschrittene Inselzivilisation westlich der "Säulen des Herakles" (Gibraltar). Untergang durch Katastrophe "in einem Tag und einer Nacht". Moderne Wissenschaft: Möglicherweise Allegorie oder Erinnerung an Thera-Eruption (Santorin).

Was andere vermuten
Echte versunkene Hochzivilisation. Mögliche Standorte: Azoren, Antarktis, Karibik. Atlantis als Ursprung späterer Kulturen (Ägypten, Sumerer). Fortgeschrittene Technologie verloren. Verbindung zu anderen Sintflut-Erzählungen weltweit.

Worauf sich das stützt
Platon Dialoge "Timaios" & "Kritias" (360 v.Chr.); Archäologen fanden bisher keine Spur der Insel; Thera-Eruption ~1600 v.Chr. (Santorin); Sintflut-Erzählungen in vielen Kulturen; Bimini Road (Bahamas), nach Ansicht von Geologen natürlicher Strandfels; Richat-Struktur (Mauretanien) als Kandidat.''',
    position: const LatLng(36.4, -25.5),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Atlantis',
      'Platon',
      'Versunkene Zivilisation',
      'Azoren',
      'Santorin'
    ],
    date: DateTime(-9600, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Atlantis_Kircher_Mundus_subterraneus_1678.jpg/960px-Atlantis_Kircher_Mundus_subterraneus_1678.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Plato_Timaeus.jpg/960px-Plato_Timaeus.jpg',
    ],
    videoUrls: [
      'pyWWWnUCJxA',
    ],
    sources: [
      'Platon: "Timaios und Kritias" (ca. 360 v.Chr.) - Original-Quelle',
      'Ignatius Donnelly: "Atlantis: The Antediluvian World" (1882) - 490 Seiten',
      'Charles Pellegrino: "Unearthing Atlantis" (1991) - Santorin-Theorie',
      'Robert Sarmast: "Discovery of Atlantis" (2006) - Zypern-Theorie',
      'Geologische Studien Azoren Plateau (1960-2010)',
      'Graham Hancock: "Underworld" (2002) - Versunkene Zivilisationen',
      'Wikipedia: Atlantis | https://de.wikipedia.org/wiki/Atlantis',
    ],
    akten: [
      'versunkene_welten_atlantis',
    ],
  ),

  MaterieLocationDetail(
    name: 'Sumerische Zivilisation - Uruk',
    description:
        'Erste Hochkultur der Menschheit in Mesopotamien (ca. 4000 v.Chr.)',
    detailedInfo: '''Was Forschung und Behörden sagen
Sumer in Mesopotamien (heute Irak) gilt als erste Hochkultur. Entstehung um 4000 v.Chr. Erfindung der Keilschrift (~3200 v.Chr.). Stadt Uruk war das erste urbane Zentrum (50.000 Einwohner). Entwicklung von Recht, Verwaltung, Astronomie, Mathematik.

Was andere vermuten
Sumerer behaupteten, Wissen von "Göttern" (Anunnaki) erhalten zu haben. Plötzliches Auftauchen fortgeschrittener Zivilisation ohne Vorstufen. Astronomische Kenntnisse (Planeten, Präzession) erstaunlich präzise. Verbindung zu Alien-Theorien (Zecharia Sitchin).

Worauf sich das stützt
Keilschrift-Tafeln 3200 v.Chr.; Uruk größte Stadt der Welt (~3000 v.Chr.); Gilgamesch-Epos; Ur Königsgräber (2600 v.Chr.); Ziggurat von Ur; Sumerische Königsliste; mathematisches Sexagesimalsystem (Basis 60); astronomische Tafeln mit Planetenbahnen.''',
    position: const LatLng(31.3242, 45.6364),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Sumer',
      'Mesopotamien',
      'Keilschrift',
      'Uruk',
      'Anunnaki',
      'Gilgamesch'
    ],
    date: DateTime(-4000, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/13/Part_of_front_of_Inanna_temple_of_Kara_Indasch_from_Uruk_Vorderasiatisches_Museum_Berlin.jpg/960px-Part_of_front_of_Inanna_temple_of_Kara_Indasch_from_Uruk_Vorderasiatisches_Museum_Berlin.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/Uruk_Archaeological_site_at_Warka.jpg/960px-Uruk_Archaeological_site_at_Warka.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/67/Warka_vase_%28background_retouched%29.jpg/960px-Warka_vase_%28background_retouched%29.jpg',
    ],
    videoUrls: [
      'vsUY_xSzHtM',
    ],
    sources: [
      'Samuel Noah Kramer: "The Sumerians" University of Chicago Press (1963) - 355 Seiten',
      'Zecharia Sitchin: "The 12th Planet" (1976) - Alternative Interpretation',
      'British Museum: "Cuneiform Tablets Collection" (3200-500 v.Chr.)',
      'Oxford University: "Uruk Excavations" (1912-2019)',
      'Sumerische Königsliste (Weld-Blundell Prism)',
      'Jean Bottéro: "Mesopotamia: Writing, Reasoning, and the Gods" (1992)',
      'Wikipedia: Uruk | https://de.wikipedia.org/wiki/Uruk',
    ],
    akten: [
      'verborgene_religion_anunnaki',
    ],
  ),

  // RELIGIONEN & SPIRITUALITÄT

  MaterieLocationDetail(
    name: 'Exodus aus Ägypten',
    description:
        'Biblischer Auszug der Israeliten unter Moses (ca. 1300 v.Chr.)',
    detailedInfo: '''Was die Bibel erzählt
Der Exodus beschreibt die Befreiung der Israeliten aus ägyptischer Sklaverei durch Moses. 10 Plagen zwingen Pharao zur Freilassung. Teilung des Roten Meeres. 40 Jahre Wüstenwanderung. Empfang der 10 Gebote am Berg Sinai. Zentrales Ereignis des Judentums.

Was Historiker sagen
Archäologen haben bisher keine Spuren einer solchen Wanderung gefunden. Es gibt keine ägyptischen Aufzeichnungen über Massenflucht. Mögliche historische Basis: Hyksos-Vertreibung (~1550 v.Chr.) oder kleinere Emigrationswellen. Theologische vs. historische Interpretation.

Worauf sich das stützt
Torah/Altes Testament (Exodus-Buch); keine ägyptischen Quellen; archäologische Lücke in Sinai; Papyrus Ipuwer (schildert Not und Chaos, manche lesen darin die Plagen); Merneptah-Stele (~1208 v.Chr., "Israel"-Erwähnung); moderne Datierung basiert auf biblischen Chronologien.''',
    position: const LatLng(30.0444, 31.2357),
    category: LocationCategory.religion,
    keywords: ['Exodus', 'Moses', 'Ägypten', 'Bibel', 'Sinai', 'Zehn Gebote'],
    date: DateTime(-1300, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/David_Roberts-IsraelitesLeavingEgypt_1828.jpg/960px-David_Roberts-IsraelitesLeavingEgypt_1828.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/09/Merneptah_Steli_%28cropped%29.jpg/960px-Merneptah_Steli_%28cropped%29.jpg',
    ],
    videoUrls: [
      'r8gpsQr9bRM',
    ],
    sources: [
      'Torah/Altes Testament: Buch Exodus (ca. 600-400 v.Chr.)',
      'Israel Finkelstein: "The Bible Unearthed" (2001) - Archäologische Analyse',
      'Merneptah-Stele (1208 v.Chr.) - Ägyptisches Museum Kairo',
      'James K. Hoffmeier: "Israel in Egypt" Oxford University Press (1999) - 245 Seiten',
      'Papyrus Ipuwer (Leiden Museum)',
      'William G. Dever: "What Did the Biblical Writers Know?" (2001)',
      'Wikipedia: Auszug aus Ägypten | https://de.wikipedia.org/wiki/Auszug_aus_%C3%84gypten',
    ],
  ),

  MaterieLocationDetail(
    name: 'Geburt Buddha - Lumbini',
    videoUrls: [
      'FXrvnMa0qNg',
    ],
    description:
        'Geburt von Siddhartha Gautama, Begründer des Buddhismus (ca. 563 v.Chr.)',
    detailedInfo: '''Was Forschung und Behörden sagen
Siddhartha Gautama wurde als Prinz in Lumbini (Nepal) geboren. Verließ mit 29 Jahren den Palast, suchte Erleuchtung. Erlangung der Erleuchtung unter Bodhi-Baum in Bodh Gaya (ca. 528 v.Chr.). Gründung des Buddhismus. 45 Jahre Lehrtätigkeit. Tod mit 80 Jahren.

Bedeutung für Buddhisten
Buddhas Lehren: Vier Edle Wahrheiten, Achtfacher Pfad. Konzepte: Karma, Wiedergeburt, Nirvana. Verbreitung in ganz Asien. Heute über 500 Millionen Buddhisten weltweit. Verschiedene Schulen (Theravada, Mahayana, Vajrayana).

Worauf sich das stützt
Ashoka-Säule in Lumbini (249 v.Chr., UNESCO Weltkulturerbe); Pali-Kanon (buddhistische Schriften, 1. Jh. v.Chr.); archäologische Funde in Lumbini; Bodh Gaya Tempel; chinesische Pilgerberichte (Faxian, Xuanzang); wissenschaftliche Datierung ~563-483 v.Chr.''',
    position: const LatLng(27.5, 83.25),
    category: LocationCategory.religion,
    keywords: ['Buddha', 'Buddhismus', 'Lumbini', 'Erleuchtung', 'Nepal'],
    date: DateTime(-563, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/BRP_Lumbini_Mayadevi_temple.jpg/960px-BRP_Lumbini_Mayadevi_temple.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/BRP_Lumbini_Ashoka_pillar.jpg/960px-BRP_Lumbini_Ashoka_pillar.jpg',
    ],
    sources: [
      'Pali-Kanon: Tipitaka (ca. 1. Jh. v.Chr.) - Buddhistische Hauptschriften',
      'Ashoka-Säule Lumbini Inschrift (249 v.Chr.)',
      'Richard Gombrich: "Theravada Buddhism" Routledge (2006) - 240 Seiten',
      'UNESCO World Heritage Site Documentation Lumbini (1997)',
      'Karen Armstrong: "Buddha" Penguin (2001) - 205 Seiten',
      'Archäologische Ausgrabungen Lumbini (1896-2013)',
      'Wikipedia: Lumbini | https://de.wikipedia.org/wiki/Lumbini',
    ],
  ),

  MaterieLocationDetail(
    name: 'Kreuzigung Jesu Christi',
    description:
        'Kreuzigung und Auferstehung von Jesus Christus (ca. 33 n.Chr.)',
    detailedInfo: '''Was das Neue Testament erzählt
Jesus von Nazareth wurde unter Pontius Pilatus in Jerusalem gekreuzigt (ca. 30-33 n.Chr.). Auferstehung nach drei Tagen. Gründung des Christentums. Apostel verbreiten Lehre. Heute größte Weltreligion (2,4 Milliarden Christen).

Was Historiker sagen
Auch Tacitus und Josephus, beide keine Christen, erwähnen Jesus. Die Kreuzigung war eine übliche römische Hinrichtungsart. Datierung: unter Pilatus (26-36 n.Chr.), wahrscheinlich 30 oder 33 n.Chr. Die Auferstehung ist eine Frage des Glaubens.

Worauf sich das stützt
Evangelien (Matthäus, Markus, Lukas, Johannes, ca. 70-100 n.Chr.); Tacitus "Annalen" (116 n.Chr.); Josephus "Antiquitates" (93 n.Chr.); Paulusbriefe (ab 50 n.Chr.); Grabtuch von Turin (1988 per Radiokarbon ins Mittelalter datiert); ein Fersenknochen mit Nagel aus einem Grab bei Jerusalem (gefunden 1968).''',
    position: const LatLng(31.7683, 35.2137),
    category: LocationCategory.religion,
    keywords: [
      'Jesus',
      'Christentum',
      'Kreuzigung',
      'Jerusalem',
      'Auferstehung'
    ],
    date: DateTime(33, 4, 3),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Church_of_the_Holy_Sepulchre_by_Gerd_Eichmann_%28cropped%29.jpg/960px-Church_of_the_Holy_Sepulchre_by_Gerd_Eichmann_%28cropped%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1c/Church_of_the_Holy_Sepulchre_by_F%C3%A9lix_Bonfils.jpg/960px-Church_of_the_Holy_Sepulchre_by_F%C3%A9lix_Bonfils.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d3/Golgotha_%28Church_of_the_Holy_Sepulchre%29.jpg/960px-Golgotha_%28Church_of_the_Holy_Sepulchre%29.jpg',
    ],
    videoUrls: [
      'WNzdq1FmP2M',
      'oUzail_XJsc',
    ],
    sources: [
      'Neues Testament: Vier Evangelien (ca. 70-100 n.Chr.)',
      'Tacitus: "Annalen" XV.44 (116 n.Chr.) - Christenverfolgung unter Nero',
      'Flavius Josephus: "Antiquitates Judaicae" XVIII.3.3 (93 n.Chr.)',
      'Paulusbriefe (ab 50 n.Chr.) - Früheste christliche Schriften',
      'Archäologische Funde Jerusalem: Pilatus-Stein (1961)',
      'Bart D. Ehrman: "Did Jesus Exist?" HarperOne (2012) - 405 Seiten',
      'Wikipedia: Kreuzigung Jesu | https://de.wikipedia.org/wiki/Jesus_von_Nazaret#Kreuzigung',
    ],
  ),

  MaterieLocationDetail(
    name: 'Offenbarung Mohammed - Mekka',
    description:
        'Erste Offenbarung des Korans an den Propheten Mohammed (610 n.Chr.)',
    detailedInfo: '''Was der Islam überliefert
Mohammed erhielt 610 n.Chr. in der Höhle Hira bei Mekka die erste Offenbarung durch Erzengel Gabriel. Beginn der Verkündung des Islam. Hidschra (Auswanderung nach Medina) 622 n.Chr. markiert Beginn islamischer Zeitrechnung. Tod 632 n.Chr. Heute 1,9 Milliarden Muslime weltweit.

Was Historiker sagen
Mohammed gilt der Forschung als historische Person. Frühe islamische Quellen: Koran (ab 610 n.Chr.), Hadith-Sammlungen (ab 9. Jh.). Rasche Expansion des Islam nach Mohammeds Tod. Eroberung Arabiens, Persiens, Nordafrikas innerhalb weniger Jahrzehnte.

Worauf sich das stützt
Koran (Sammlung unter Kalif Uthman, 650 n.Chr.); Hadith-Sammlungen (Bukhari, Muslim, 9. Jh.); Höhle Hira in Mekka; frühe Moscheen (Medina, Jerusalem); byzantinische/persische Chroniken; archäologische Funde in Arabien.''',
    position: const LatLng(21.4225, 39.8262),
    category: LocationCategory.religion,
    keywords: ['Mohammed', 'Islam', 'Koran', 'Mekka', 'Offenbarung', 'Prophet'],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/Makkah-1910.jpg/960px-Makkah-1910.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Kaaba_mirror_edit_jj.jpg/960px-Kaaba_mirror_edit_jj.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Jabal_Nur.JPG/960px-Jabal_Nur.JPG',
    ],
    videoUrls: [
      'b9FPG071aG8',
      '8iCXOd4TzQU',
    ],
    sources: [
      'Koran (Sammlung unter Kalif Uthman, 650 n.Chr.)',
      'Ibn Ishaq: "Sirat Rasul Allah" (750 n.Chr.) - Erste Mohammed-Biografie',
      'Sahih al-Bukhari: Hadith-Sammlung (9. Jahrhundert) - 7.563 Hadithe',
      'Fred M. Donner: "Muhammad and the Believers" Harvard (2012) - 304 Seiten',
      'Patricia Crone: "Meccan Trade and the Rise of Islam" (1987)',
      'UNESCO World Heritage: Historische Stätten in Mekka & Medina',
      'Wikipedia: Mohammed | https://de.wikipedia.org/wiki/Mohammed',
    ],
  ),

  MaterieLocationDetail(
    name: 'Ermordung Julius Caesar',
    description:
        'Attentat auf Julius Caesar im römischen Senat (15. März 44 v.Chr.)',
    detailedInfo: '''Was Forschung und Behörden sagen
Julius Caesar wurde am 15. März 44 v.Chr. (Iden des März) im Theater des Pompeius von einer Gruppe Senatoren ermordet. Angeführt von Marcus Brutus und Cassius Longinus. 23 Messerstiche. Das berühmte "Auch du, Brutus?" stammt aus Shakespeares Drama. Sueton schreibt, Caesar sei stumm gestorben, nach anderen habe er auf Griechisch gesagt: "Auch du, mein Kind?" Beginn der Bürgerkriege, die zur Gründung des Römischen Kaiserreichs führten.

Die Männer des Komplotts
Ca. 60 Senatoren beteiligt. Motiv: Angst vor Diktatur und Königswerdung Caesars. Politische Intrigen zwischen Optimaten und Popularen. Brutus als idealistischer Tyrannenmörder vs. politischer Opportunist. Folgen: Machtvakuum, Aufstieg Octavians (Augustus).

Worauf sich das stützt
Sueton "De Vita Caesarum" (121 n.Chr.); Plutarch "Bioi Paralleloi" (ca. 100 n.Chr.); Appian "Historia Romana" (2. Jh. n.Chr.); Cassius Dio "Historia Romana" (3. Jh. n.Chr.); archäologische Funde in Rom; Münzen mit Caesar-Porträt.''',
    position: const LatLng(41.8955, 12.4823),
    category: LocationCategory.assassinations,
    keywords: ['Caesar', 'Rom', 'Senat', 'Brutus', 'Iden des März', 'Attentat'],
    date: DateTime(-44, 3, 15),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/eb/Vincenzo_Camuccini_-_La_morte_di_Cesare.jpg/960px-Vincenzo_Camuccini_-_La_morte_di_Cesare.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/The_Largo_di_Torre_Argentina_is_a_historic_square_in_Rome.jpg/960px-The_Largo_di_Torre_Argentina_is_a_historic_square_in_Rome.jpg',
    ],
    videoUrls: [
      'fZik_lylqYI',
    ],
    sources: [
      'Sueton: "De Vita Caesarum" (121 n.Chr.) - Caesars Biografie',
      'Plutarch: "Bioi Paralleloi" (ca. 100 n.Chr.) - Caesar & Brutus',
      'Appian: "Historia Romana, Bürgerkriege" (2. Jahrhundert)',
      'Cassius Dio: "Historia Romana" Buch 44 (3. Jahrhundert)',
      'Adrian Goldsworthy: "Caesar: Life of a Colossus" Yale (2006) - 608 Seiten',
      'Archäologische Ausgrabungen Forum Romanum (1788-2024)',
      'Wikipedia: Gaius Iulius Caesar | https://de.wikipedia.org/wiki/Gaius_Iulius_Caesar',
    ],
  ),

  // REVOLUTIONEN & NEUZEIT

  MaterieLocationDetail(
    name: 'Französische Revolution',
    description:
        'Sturm auf die Bastille - Beginn der Französischen Revolution (14. Juli 1789)',
    detailedInfo: '''Was Forschung und Behörden sagen
Am 14. Juli 1789 stürmten Pariser Bürger die Bastille-Festung, Symbol königlicher Willkür. Auslöser: Wirtschaftskrise, Hungersnöte, politische Repression. Forderungen: Freiheit, Gleichheit, Brüderlichkeit. Abschaffung der Monarchie (1792). Hinrichtung Ludwig XVI. (1793). Terrorherrschaft unter Robespierre. Aufstieg Napoleons.

Was sich änderte
Grundlegende Umwälzung der Gesellschaftsordnung. Ende des Absolutismus in Europa. Erklärung der Menschen- und Bürgerrechte (1789). Enteignung der Kirche. Erste moderne Republik. Vorbild für spätere Revolutionen weltweit.

Worauf sich das stützt
Sturm auf Bastille 14. Juli 1789 (heute Nationalfeiertag); "Déclaration des Droits de l'Homme" (1789); Hinrichtung Ludwig XVI. 21. Januar 1793; Zeitgenössische Berichte (Mirabeau, Danton, Robespierre); Archivdokumente Assemblée Nationale; zeitgenössische Gemälde & Stiche.''',
    position: const LatLng(48.8566, 2.3522),
    category: LocationCategory.revolution,
    keywords: ['Revolution', 'Frankreich', 'Bastille', 'Aufklärung', '1789'],
    date: DateTime(1789, 7, 14),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Anonymous_-_Prise_de_la_Bastille.jpg/960px-Anonymous_-_Prise_de_la_Bastille.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Siege_of_the_Bastille_%28Claude_Cholat%29.jpg/960px-Siege_of_the_Bastille_%28Claude_Cholat%29.jpg',
    ],
    videoUrls: [
      'WCiYpgmSwLw',
      'TzwQVtzxGto',
    ],
    sources: [
      'Simon Schama: "Citizens" Vintage (1989) - 948 Seiten',
      'Déclaration des Droits de l\'Homme et du Citoyen (26. August 1789)',
      'Archives Nationales Paris: Revolutionsdokumente (1789-1799)',
      'François Furet: "Interpreting the French Revolution" Cambridge (1981)',
      'Zeitgenössische Quellen: Mirabeau, Danton, Robespierre Reden',
      'Eric Hobsbawm: "The Age of Revolution" (1962) - 416 Seiten',
      'Wikipedia: Französische Revolution | https://de.wikipedia.org/wiki/Franz%C3%B6sische_Revolution',
    ],
  ),

  MaterieLocationDetail(
    name: 'Amerikanische Unabhängigkeit',
    description: 'Unabhängigkeitserklärung der USA (4. Juli 1776)',
    detailedInfo: '''Was Forschung und Behörden sagen
Am 4. Juli 1776 verabschiedete der Kontinentalkongress in Philadelphia die Unabhängigkeitserklärung. Hauptautor: Thomas Jefferson. 13 britische Kolonien erklären Trennung von Großbritannien. "Life, Liberty and the pursuit of Happiness". Amerikanischer Unabhängigkeitskrieg (1775-1783). Sieg bei Yorktown 1781. USA als erste moderne Demokratie.

Was sich änderte
Erste erfolgreiche Kolonialrevolution. Ideen der Aufklärung (Locke, Montesquieu) in Praxis umgesetzt. Gewaltenteilung, Checks & Balances. Bill of Rights (1791). Vorbild für spätere Demokratien. Widerspruch: Sklaverei existiert weiter bis 1865.

Worauf sich das stützt
Unabhängigkeitserklärung 4. Juli 1776 (Originalurkunde in Washington D.C.); US-Verfassung (1787); Federalist Papers (Hamilton, Madison, Jay); Schlacht von Yorktown (1781); Pariser Frieden (1783); George Washington als erster Präsident (1789).''',
    position: const LatLng(39.9496, -75.1503),
    category: LocationCategory.revolution,
    keywords: ['USA', 'Unabhängigkeit', 'Philadelphia', 'Declaration', '1776'],
    date: DateTime(1776, 7, 4),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f9/Declaration_of_Independence_%281819%29%2C_by_John_Trumbull.jpg/960px-Declaration_of_Independence_%281819%29%2C_by_John_Trumbull.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/United_States_Declaration_of_Independence.jpg/960px-United_States_Declaration_of_Independence.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9f/Exterior_of_the_Independence_Hall%2C_Aug_2019.jpg/960px-Exterior_of_the_Independence_Hall%2C_Aug_2019.jpg',
    ],
    videoUrls: [
      'v2ImIhhiL8U',
      'Wzk0F_iKiSA',
    ],
    sources: [
      'Declaration of Independence (4. Juli 1776) - Originalurkunde',
      'US Constitution (1787) - National Archives Washington',
      'Federalist Papers (1787-1788) - Hamilton, Madison, Jay',
      'David McCullough: "1776" Simon & Schuster (2005) - 386 Seiten',
      'Gordon S. Wood: "The American Revolution" Modern Library (2002) - 208 Seiten',
      'Treaty of Paris (1783) - Offizielle Anerkennung der Unabhängigkeit',
      'Wikipedia: Unabhängigkeitserklärung der Vereinigten Staaten | https://de.wikipedia.org/wiki/Unabh%C3%A4ngigkeitserkl%C3%A4rung_der_Vereinigten_Staaten',
    ],
  ),

  MaterieLocationDetail(
    name: 'Erster Weltkrieg Beginn',
    description:
        'Beginn des Ersten Weltkriegs nach Attentat auf Franz Ferdinand (1914)',
    detailedInfo: '''Was Forschung und Behörden sagen
Am 28. Juni 1914 wurde Erzherzog Franz Ferdinand in Sarajevo von Gavrilo Princip erschossen. Österreich-Ungarn stellt Ultimatum an Serbien. Ablehnung führt zu Kriegserklärung (28. Juli 1914). Bündnissysteme führen zu Kettenreaktion. Erster Weltkrieg: 17 Millionen Tote. Der Waffenstillstand kam am 11. November 1918, der Versailler Vertrag im Juni 1919.

Wie es dazu kam
Imperialismus, Nationalismus, Bündnissysteme, Rüstungswettlauf. "Juli-Krise" 1914. Deutschland unterstützt Österreich ("Blankoscheck"). Russland mobilisiert für Serbien. Deutschland erklärt Frankreich & Russland Krieg. Britisches Eingreifen nach Belgien-Invasion.

Worauf sich das stützt
Attentat Sarajevo 28. Juni 1914; Österreichisches Ultimatum 23. Juli; Kriegserklärungen Juli-August 1914; Schlieffen-Plan (deutsche Kriegsstrategie); Bündnisverträge (Dreibund, Entente); Versailler Vertrag 1919; Kriegsarchive aller beteiligten Nationen.''',
    position: const LatLng(44.8176, 20.4564),
    category: LocationCategory.wars,
    keywords: [
      'WW1',
      'Sarajevo',
      'Gavrilo Princip',
      'Attentat',
      '1914',
      'Weltkrieg'
    ],
    date: DateTime(1914, 7, 28),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ea/DC-1914-27-d-Sarajevo-cropped.jpg/960px-DC-1914-27-d-Sarajevo-cropped.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4c/Franz_ferdinand.jpg/960px-Franz_ferdinand.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Gavrilo_Princip%2C_outside_court.jpg/960px-Gavrilo_Princip%2C_outside_court.jpg',
    ],
    videoUrls: [
      'uCGJr448RgI',
      'iyOjUHKVDhk',
    ],
    sources: [
      'Fritz Fischer: "Griff nach der Weltmacht" (1961) - Deutsche Kriegsziele',
      'Christopher Clark: "The Sleepwalkers" Harper (2013) - 736 Seiten',
      'Kriegsarchive: Österreichisch-Ungarische Akten (1914)',
      'Luigi Albertini: "The Origins of the War of 1914" Oxford (1952-57)',
      'Versailler Vertrag (28. Juni 1919) - League of Nations Archive',
      'Margaret MacMillan: "The War That Ended Peace" Random House (2013)',
      'Wikipedia: Erster Weltkrieg | https://de.wikipedia.org/wiki/Erster_Weltkrieg',
    ],
    akten: [
      'massenlenkung_cpi',
    ],
  ),

  MaterieLocationDetail(
    name: 'Hiroshima Atombombe',
    verbindungen: [
      KartenVerbindung(
        'Los Alamos - Manhattan-Projekt',
        'Die Bombe „Little Boy“, die Hiroshima zerstörte, wurde in Los Alamos gebaut.',
        '1945',
        'Wikipedia: Los Alamos National Laboratory | https://de.wikipedia.org/wiki/Los_Alamos_National_Laboratory',
      ),
    ],
    description: 'Erster Atombombenabwurf auf Hiroshima (6. August 1945)',
    detailedInfo: '''Was Forschung und Behörden sagen
Am 6. August 1945 warf die USA die Atombombe "Little Boy" über Hiroshima ab. 70.000-80.000 Tote sofort. Bis Ende 1945: 140.000 Tote. Zweite Bombe auf Nagasaki am 9. August (70.000 Tote). Japan kapituliert am 15. August 1945. Ende des Zweiten Weltkriegs.

Worüber gestritten wird
War Atombombe militärisch notwendig? Alternative: Japanische Kapitulation stand bevor. Sowjetische Kriegserklärung (8. August) als Faktor. Demonstration der Macht gegenüber Sowjetunion? Ethische Debatte über zivile Opfer.

Worauf sich das stützt
Abwurf 6. August 1945, 8:15 Uhr; Enola Gay (B-29 Bomber); Manhattan Project (1942-1945); Trinity-Test (16. Juli 1945); japanische Kapitulationsurkunde (2. September 1945); Hiroshima Peace Memorial (UNESCO); Überlebenden-Berichte (Hibakusha); Strahlenmessungen.''',
    position: const LatLng(34.3853, 132.4553),
    category: LocationCategory.wars,
    keywords: ['Hiroshima', 'Atombombe', 'Japan', 'Manhattan Project', 'WW2'],
    date: DateTime(1945, 8, 6),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2f/Atomic_cloud_over_Hiroshima_-_NARA_542192_-_Edit.jpg/960px-Atomic_cloud_over_Hiroshima_-_NARA_542192_-_Edit.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/Genbaku_Dome04-r.JPG/960px-Genbaku_Dome04-r.JPG',
    ],
    videoUrls: [
      'gicS_2VdBXY',
      'UDwXx9MJWJA',
    ],
    sources: [
      'Manhattan Project Technical History (US Department of Energy, 1945)',
      'Richard Rhodes: "The Making of the Atomic Bomb" Simon & Schuster (1986) - 928 Seiten',
      'Hiroshima Peace Memorial Museum Archives',
      'Japanese Surrender Document (2. September 1945)',
      'Gar Alperovitz: "The Decision to Use the Atomic Bomb" (1995) - 847 Seiten',
      'Hibakusha Testimonies - Survivor Accounts (1945-2024)',
      'Wikipedia: Atombombenabwürfe auf Hiroshima und Nagasaki | https://de.wikipedia.org/wiki/Atombombenabw%C3%BCrfe_auf_Hiroshima_und_Nagasaki',
    ],
  ),

  MaterieLocationDetail(
    name: 'Gutenberg Druckerpresse - Mainz',
    description:
        'Johannes Gutenberg erfindet den Buchdruck mit beweglichen Lettern (ca. 1440) - Revolution der Informationsverbreitung',
    detailedInfo:
        '''Um 1440 revolutionierte Johannes Gutenberg in Mainz die Welt mit der Erfindung des Buchdrucks mit beweglichen Metall-Lettern. Diese Innovation ermöglichte die Massenproduktion von Büchern und leitete das Zeitalter der Informationsverbreitung ein.

Was Forschung und Behörden sagen
Gutenberg entwickelte eine Druckpresse mit austauschbaren Metall-Lettern, die wiederverwendet werden konnten. Die erste große Anwendung war die Gutenberg-Bibel (1452-1455), von der 180 Exemplare gedruckt wurden. Die Erfindung verbreitete sich schnell in ganz Europa: Bis 1500 existierten ca. 250 Druckereien in Europa, die über 20 Millionen Bücher produzierten. Der Buchdruck ermöglichte die Verbreitung von Wissen, wissenschaftlichen Erkenntnissen und religiösen Texten und war maßgeblich für die Renaissance und Reformation verantwortlich.

Was andere vermuten
Gutenbergs Erfindung basierte möglicherweise auf ostasiatischen Techniken - China hatte bereits im 11. Jahrhundert bewegliche Lettern aus Ton. Die wahre Revolution war die Kombination mehrerer Technologien: Metallguss, Ölbasierende Druckerschwärze, und die Weinpresse-Mechanik. Gutenberg war hoch verschuldet und verlor 1455 seine Werkstatt an seinen Gläubiger Johann Fust, der die Gutenberg-Bibel vollendete und vermarktete. Die katholische Kirche erkannte zunächst nicht die Gefahr: Der Buchdruck ermöglichte die Verbreitung von Martin Luthers 95 Thesen (1517) und führte zur Reformation. Die Kirche verlor ihr Informationsmonopol. Verbotene Bücher (Index Librorum Prohibitorum) wurden trotz Zensur massenhaft gedruckt und verbreitet. Damit verloren die Mächtigen die Kontrolle darüber, was gelesen wurde.

Worauf sich das stützt
• Das Gutenberg-Museum in Mainz zeigt Exemplare der Gutenberg-Bibel und eine nachgebaute Presse
• Nur 49 Gutenberg-Bibeln überlebt (von 180 gedruckten)
• Erste gedruckte Bücher (Inkunabeln) bis 1500: über 20 Millionen Exemplare
• Luthers 95 Thesen: In 2 Wochen in ganz Deutschland verbreitet (1517)
• Index Librorum Prohibitorum (1559): Liste verbotener Bücher der Kirche
• Gutenberg starb 1468 in Mainz, der Erzbischof hatte ihn zuletzt mit Kleidung, Korn und Wein versorgt''',
    position: LatLng(50.0012, 8.2737), // Mainz, Deutschland
    category: LocationCategory.technology,
    keywords: [
      'Gutenberg',
      'Buchdruck',
      'Mainz',
      'Renaissance',
      'Information',
      'Reformation'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/Gutenberg_Bible%2C_Lenox_Copy%2C_New_York_Public_Library%2C_2009._Pic_01.jpg/960px-Gutenberg_Bible%2C_Lenox_Copy%2C_New_York_Public_Library%2C_2009._Pic_01.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f8/Printer_in_1568-ce.png/960px-Printer_in_1568-ce.png',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5b/Mainz_Gutenbergdenkmal_2016_%28cropped%29.jpg/960px-Mainz_Gutenbergdenkmal_2016_%28cropped%29.jpg',
    ],
    videoUrls: [
      'v04-wcKE3Pk',
      'uiuR8bi8-R8',
    ],
    sources: [
      'Gutenberg-Museum Mainz - Original B-42 Bibel Exemplar',
      'New York Public Library - Lenox Copy der Gutenberg-Bibel',
      'Martin Davies: "The Gutenberg Bible" (1996) - British Library Studies',
      'Albert Kapr: "Johannes Gutenberg: Persönlichkeit und Leistung" (1987) - 458 Seiten',
      'Elizabeth Eisenstein: "The Printing Press as an Agent of Change" (1980) - Cambridge University Press',
      'UNESCO Memory of the World Register: Gutenberg Bible (2001)',
      'Wikipedia: Johannes Gutenberg | https://de.wikipedia.org/wiki/Johannes_Gutenberg',
    ],
  ),

  MaterieLocationDetail(
    name: 'Newtons Gravitationsgesetz - Cambridge',
    description:
        'Isaac Newton veröffentlicht "Philosophiae Naturalis Principia Mathematica" (1687) - Grundlagen der klassischen Mechanik',
    detailedInfo:
        '''1687 veröffentlichte Isaac Newton sein Hauptwerk "Philosophiae Naturalis Principia Mathematica", in dem er die drei Newtonschen Axiome und das universelle Gravitationsgesetz formulierte. Dieses Werk legte die Grundlagen der klassischen Mechanik und Physik für die nächsten 200 Jahre.

Was Forschung und Behörden sagen
Newton formulierte drei grundlegende Bewegungsgesetze und das universelle Gravitationsgesetz: F = G × (m1 × m2) / r². Diese Gesetze erklärten die Bewegung von Planeten, den freien Fall, Gezeiten und Kometen-Bahnen. Newton bewies, dass die gleichen Gesetze sowohl auf der Erde als auch im Weltraum gelten. Die "Principia" gilt als eines der wichtigsten wissenschaftlichen Werke aller Zeiten. Newton war auch ein brillanter Mathematiker und entwickelte die Infinitesimalrechnung (parallel zu Leibniz).

Was andere vermuten
Die berühmte "Apfel-Geschichte" ist höchstwahrscheinlich eine Legende, die Newton selbst im Alter erzählte. Newton war ein obskurer Alchemist und verbrachte mehr Zeit mit alchemistischen Experimenten als mit Physik - über 1 Million Worte in alchemistischen Manuskripten. Er glaubte an verborgene Kräfte und suchte nach dem "Stein der Weisen". Newton hatte einen erbitterten Prioritätsstreit mit Leibniz über die Erfindung der Infinitesimalrechnung (1684-1716). Newton nutzte seine Position als Präsident der Royal Society, um Leibniz zu diskreditieren. Newton war auch ein tief religiöser Mann und verfasste theologische Schriften, die die Dreifaltigkeit ablehnten - häretische Ansichten für die damalige Zeit. Seine "Principia" wurde auf Druck seines Freundes Edmond Halley veröffentlicht, der auch die Kosten übernahm. Ohne Halley wäre das Werk möglicherweise nie erschienen.

Worauf sich das stützt
• Original "Principia Mathematica" (1687) - Cambridge University Library
• Newtons Alchemie-Manuskripte - über 1 Million Worte (Cambridge Digital Library)
• Leibniz-Newton Prioritätsstreit Dokumente (1684-1716)
• Newtons theologische Schriften über Anti-Trinitarismus (unveröffentlicht bis 20. Jh.)
• Edmond Halley finanzierte und überredete Newton zur Veröffentlichung
• Newton als Warden der Royal Mint: Verfolgte Falschmünzer gnadenlos''',
    position: LatLng(52.2053, 0.1218), // Cambridge, England - Trinity College
    category: LocationCategory.science,
    keywords: [
      'Newton',
      'Gravitation',
      'Physik',
      'Cambridge',
      'Principia',
      'Mathematik'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Portrait_of_Sir_Isaac_Newton%2C_1689.jpg/960px-Portrait_of_Sir_Isaac_Newton%2C_1689.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3e/Newton%27s_Principia_title_page.png/960px-Newton%27s_Principia_title_page.png',
    ],
    videoUrls: [
      'QOGP98uGheU',
    ],
    sources: [
      'Cambridge University Library - Original "Principia Mathematica" (1687)',
      'Cambridge Digital Library - Newtons Alchemie-Manuskripte (1.000.000+ Wörter)',
      'Richard S. Westfall: "Never at Rest: A Biography of Isaac Newton" (1980) - 908 Seiten',
      'Betty Jo Teeter Dobbs: "The Janus Faces of Genius: The Role of Alchemy in Newton\'s Thought" (1991)',
      'Rob Iliffe: "Priest of Nature: The Religious Worlds of Isaac Newton" (2017)',
      'Royal Society Archives - Leibniz-Newton Prioritätsstreit Dokumente (1684-1716)',
      'Wikipedia: Isaac Newton | https://de.wikipedia.org/wiki/Isaac_Newton',
    ],
  ),

  MaterieLocationDetail(
    name: 'Darwins Evolutionstheorie - London',
    description:
        'Charles Darwin veröffentlicht "On the Origin of Species" (1859) - Theorie der natürlichen Selektion revolutioniert Biologie',
    detailedInfo:
        '''Am 24. November 1859 veröffentlichte Charles Darwin sein bahnbrechendes Werk "On the Origin of Species", in dem er die Theorie der Evolution durch natürliche Selektion darlegte. Dieses Buch revolutionierte unser Verständnis des Lebens und löste heftige Debatten aus.

Was Forschung und Behörden sagen
Darwin beobachtete während seiner 5-jährigen Reise auf der HMS Beagle (1831-1836) verschiedene Tier- und Pflanzenarten, insbesondere auf den Galapagos-Inseln. Er entwickelte die Theorie, dass alle Arten durch natürliche Selektion entstanden sind: Individuen mit vorteilhaften Eigenschaften überleben und pflanzen sich fort. Über lange Zeiträume führt dies zur Entstehung neuer Arten. Darwins Theorie wurde durch fossile Funde, vergleichende Anatomie und später durch die Genetik gestützt. Sie bildet die Grundlage der modernen Biologie.

Was andere vermuten
Darwin zögerte 20 Jahre mit der Veröffentlichung seiner Theorie aus Angst vor religiösem Backlash und gesellschaftlicher Ächtung. Seine Frau Emma war tiefgläubig und besorgt über die Auswirkungen seiner Ideen auf ihr Seelenheil. 1858 erhielt Darwin einen Brief von Alfred Russel Wallace, der unabhängig zur gleichen Theorie gelangt war - dies zwang Darwin zur schnellen Veröffentlichung. Einige Historiker argumentieren, dass Darwin Wallace' Priorität "stahl". Darwin selbst wandte seine Theorie auf den Menschen an, woraus später der "Sozialdarwinismus" entstand - eine Ideologie, die später zur Rechtfertigung von Rassismus und Eugenik missbraucht wurde. Die Kirche sah in Darwins Theorie einen Angriff auf die biblische Schöpfungsgeschichte. Die berühmte Debatte zwischen Thomas Huxley ("Darwins Bulldogge") und Bischof Samuel Wilberforce (1860) polarisierte die Gesellschaft. Darwin litt sein Leben lang unter mysteriösen Krankheiten - möglicherweise psychosomatisch bedingt durch den Stress seiner Arbeit.

Worauf sich das stützt
• HMS Beagle Tagebücher (1831-1836) - Darwins handschriftliche Notizen
• Galapagos-Finken Sammlung - Natural History Museum London
• Brief von Alfred Russel Wallace an Darwin (1858) - Auslöser der Publikation
• Erste Ausgabe "On the Origin of Species" (1859) - 1.250 Exemplare, am ersten Tag ausverkauft
• Darwin-Wallace Gemeinsame Präsentation bei der Linnean Society (1. Juli 1858)
• Huxley-Wilberforce Debatte über Evolution (30. Juni 1860) - Oxford University''',
    position: LatLng(
        51.5074, -0.1278), // London, England - Down House (Darwins Wohnort)
    category: LocationCategory.science,
    keywords: [
      'Darwin',
      'Evolution',
      'Biologie',
      'Galapagos',
      'Natürliche Selektion',
      'HMS Beagle'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cd/Origin_of_Species_title_page.jpg/960px-Origin_of_Species_title_page.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/33/Charles_Darwin_by_Julia_Margaret_Cameron%2C_c._1868.jpg/960px-Charles_Darwin_by_Julia_Margaret_Cameron%2C_c._1868.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Down_House.jpg/960px-Down_House.jpg',
    ],
    videoUrls: [
      'Vw5g_IniZVg',
    ],
    sources: [
      'Natural History Museum London - Darwins Galapagos-Finken Sammlung',
      'Cambridge University Library - Darwins HMS Beagle Tagebücher (1831-1836)',
      'Alfred Russel Wallace Brief an Darwin (Juni 1858) - British Library',
      'Janet Browne: "Charles Darwin: The Power of Place" (2002) - 591 Seiten',
      'Adrian Desmond & James Moore: "Darwin" (1991) - 808 Seiten',
      'Linnean Society Archives - Darwin-Wallace Joint Paper (1. Juli 1858)',
      'Wikipedia: Charles Darwin | https://de.wikipedia.org/wiki/Charles_Darwin',
    ],
  ),

  MaterieLocationDetail(
    name: 'Einsteins Relativitätstheorie - Bern',
    description:
        'Albert Einstein veröffentlicht die Spezielle Relativitätstheorie (1905) - E=mc² revolutioniert Physik',
    detailedInfo:
        '''1905 war Einsteins "Annus Mirabilis" (Wunderjahr): Der 26-jährige Patentamtsangestellte veröffentlichte vier bahnbrechende Arbeiten, darunter die Spezielle Relativitätstheorie mit der berühmten Formel E=mc². Diese Theorie revolutionierte unser Verständnis von Raum, Zeit, Masse und Energie.

Was Forschung und Behörden sagen
Einstein postulierte zwei Prinzipien: 1) Die Lichtgeschwindigkeit ist konstant für alle Beobachter, und 2) Die Naturgesetze sind für alle Beobachter in Inertialsystemen gleich. Daraus folgte, dass Zeit und Raum relativ sind - bewegte Uhren gehen langsamer (Zeitdilatation) und bewegte Objekte schrumpfen (Längenkontraktion). Die Masse-Energie-Äquivalenz E=mc² zeigte, dass Masse und Energie austauschbar sind. 1915 erweiterte Einstein dies zur Allgemeinen Relativitätstheorie, die Gravitation als Krümmung der Raumzeit beschreibt. Beide Theorien haben viele Messungen bestanden (z.B. Sonnenfinsternis 1919, GPS-Satelliten, Gravitationswellen 2015).

Was andere vermuten
Einstein war 1905 ein unbekannter Patentamtsbeamter in Bern - seine Theorien wurden zunächst ignoriert oder belächelt. Einige Historiker argumentieren, dass Einsteins erste Frau Mileva Marić, eine Physikerin, maßgeblich zu seinen frühen Arbeiten beitrug - ihr Name erschien jedoch nicht auf den Publikationen. Einstein erhielt 1921 den Nobelpreis für den photoelektrischen Effekt (1905), nicht für die Relativitätstheorie, über die damals noch heftig gestritten wurde. In den 1920er-30er Jahren organisierten deutsche Nationalisten eine "Anti-Relativitäts-Kampagne", die Einsteins Theorien als "jüdische Physik" verunglimpften. Einstein floh 1933 vor den Nazis in die USA. Er unterzeichnete 1939 einen Brief an Präsident Roosevelt, der das Manhattan-Projekt zur Entwicklung der Atombombe auslöste - eine Entscheidung, die er später bereute. Einstein wurde vom FBI überwacht wegen seiner pazifistischen und sozialistischen Ansichten (1.400 Seiten FBI-Akte). Seine Formel E=mc² ermöglichte die Atombombe - eine tragische Ironie für einen Pazifisten.

Worauf sich das stützt
• Einsteins 1905 "Annus Mirabilis" Publikationen - 4 revolutionäre Arbeiten in einem Jahr
• Sonnenfinsternis-Expedition 1919 (Arthur Eddington): Sternenlicht wird an der Sonne so abgelenkt, wie Einstein es berechnet hatte
• Mileva Marić Briefe an Einstein (1897-1903) - Hinweise auf Zusammenarbeit
• Nobelpreis 1921 für Photoelektrischen Effekt - NICHT für Relativitätstheorie
• FBI-Akte über Einstein (1.400 Seiten) - Überwachung wegen politischer Ansichten
• LIGO Gravitationswellen-Detektion (2015), hundert Jahre nach Einsteins Vorhersage''',
    position: LatLng(46.9480, 7.4474), // Bern, Schweiz - Einsteins Wohnort 1905
    category: LocationCategory.science,
    keywords: [
      'Einstein',
      'Relativität',
      'Physik',
      'E=mc²',
      'Bern',
      'Quantenphysik'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a0/Einstein_patentoffice.jpg/960px-Einstein_patentoffice.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/Einsteinhausberne.jpg/960px-Einsteinhausberne.jpg',
    ],
    videoUrls: [
      'SGVdpgjcF0I',
      'WWBj_xXNUys',
    ],
    sources: [
      'Einstein Archive Online - Digitale Sammlung von Einsteins Manuskripten und Briefen',
      'Annalen der Physik (1905) - Einsteins vier "Annus Mirabilis" Publikationen',
      'FBI Einstein Akte (1.400 Seiten) - Freigegeben unter Freedom of Information Act',
      'Walter Isaacson: "Einstein: His Life and Universe" (2007) - 675 Seiten',
      'Abraham Pais: "Subtle is the Lord: The Science and the Life of Albert Einstein" (1982)',
      'Arthur Eddington Sonnenfinsternis-Expedition Fotos (29. Mai 1919) - Royal Society',
      'Wikipedia: Albert Einstein | https://de.wikipedia.org/wiki/Albert_Einstein',
    ],
  ),

  MaterieLocationDetail(
    name: 'DNA Doppelhelix entdeckt - Cambridge',
    description:
        'Watson & Crick entdecken die DNA-Struktur (1953) - Grundlage der modernen Genetik und Biotechnologie',
    detailedInfo:
        '''Am 25. April 1953 veröffentlichten James Watson und Francis Crick in der Zeitschrift "Nature" einen einseitigen Artikel, der die Doppelhelix-Struktur der DNA beschrieb. Diese Entdeckung revolutionierte die Biologie und legte den Grundstein für Genetik, Biotechnologie und Medizin.

Was Forschung und Behörden sagen
Watson und Crick nutzten Röntgenkristallographie-Daten und bauten ein physisches Modell der DNA-Struktur: Eine Doppelhelix mit Zucker-Phosphat-Rückgrat und komplementären Basenpaaren (Adenin-Thymin, Guanin-Cytosin) im Inneren. Die Struktur erklärte, wie genetische Information gespeichert, kopiert und weitergegeben wird. Watson, Crick und Maurice Wilkins erhielten 1962 den Nobelpreis für Physiologie oder Medizin. Die Entdeckung führte zur modernen Molekularbiologie, Gentechnik und dem Human Genome Project (2003).

Was andere vermuten
Die wahre Heldin der DNA-Entdeckung war Rosalind Franklin, eine brillante Chemikerin, deren Röntgenbeugungsbild "Photo 51" die entscheidende Evidenz für die Doppelhelix lieferte. Watson und Crick sahen dieses Bild ohne Franklins Wissen oder Erlaubnis - ihr Kollege Maurice Wilkins zeigte es ihnen heimlich. Franklin starb 1958 im Alter von 37 Jahren an Eierstockkrebs (möglicherweise durch Röntgenstrahlung verursacht) und erhielt nie die verdiente Anerkennung. Als der Nobelpreis 1962 vergeben wurde, war sie schon tot, und Verstorbene werden dafür nicht vorgeschlagen. Ihr Anteil wurde damals kaum erwähnt. Watson beschrieb Franklin in seinem Buch "The Double Helix" (1968) herabwürdigend als "Rosy", worüber sich viele empörten. Linus Pauling, der Konkurrent, hatte ein fehlerhaftes DNA-Modell (Triple Helix) vorgeschlagen - Watson & Crick hatten Glück und Zugang zu besseren Daten.

Worauf sich das stützt
• Rosalind Franklins "Photo 51" (1952) - Schlüsselbild der DNA-Struktur (King's College London)
• Watson & Crick Nature Artikel (25. April 1953) - Nur 1 Seite, aber weltverändernd
• Maurice Wilkins zeigte Watson heimlich Franklins Daten (ohne ihre Erlaubnis)
• Rosalind Franklin starb 1958 (37 Jahre alt) - Kein Nobelpreis für sie
• Nobelpreis 1962 für Watson, Crick, Wilkins - Franklin wurde übergangen
• Watson "The Double Helix" (1968), in dem er Franklin "Rosy" nennt''',
    position:
        LatLng(52.2053, 0.1218), // Cambridge, England - Cavendish Laboratory
    category: LocationCategory.science,
    keywords: ['DNA', 'Watson', 'Crick', 'Franklin', 'Genetik', 'Doppelhelix'],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/DNA_Model_Crick-Watson.jpg/960px-DNA_Model_Crick-Watson.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/66/The_Eagle%2C_Bene%27t_Street_-_geograph.org.uk_-_797013.jpg/960px-The_Eagle%2C_Bene%27t_Street_-_geograph.org.uk_-_797013.jpg',
    ],
    videoUrls: [
      'ngvrE-aDKG8',
      'lbdmRusBilU',
    ],
    sources: [
      'King\'s College London Archives - Rosalind Franklins "Photo 51" Original (1952)',
      'Nature Artikel "Molecular Structure of Nucleic Acids" (25. April 1953) - 1 Seite',
      'Brenda Maddox: "Rosalind Franklin: The Dark Lady of DNA" (2002) - 380 Seiten',
      'James Watson: "The Double Helix" (1968), sein eigener Bericht',
      'Nobel Prize Archive - Watson, Crick, Wilkins (1962) - Franklin wurde übergangen',
      'Lynne Osman Elkin: "Rosalind Franklin and the Double Helix" (2003) - Physics Today',
      'Wikipedia: Rosalind Franklin | https://de.wikipedia.org/wiki/Rosalind_Franklin',
    ],
  ),

  MaterieLocationDetail(
    name: 'Tunguska Explosion - Sibirien',
    videoUrls: [
      'HCeJfK2LCuc',
    ],
    description:
        'Mysteriöse Explosion über Sibirien (30. Juni 1908) - 2.000 km² Wald zerstört, keine Krater',
    detailedInfo:
        '''Am 30. Juni 1908 um 7:17 Uhr explodierte ein Objekt über dem dünn besiedelten Gebiet der Steinigen Tunguska in Sibirien. Die Explosion hatte die Kraft von 10-15 Megatonnen TNT (1.000x stärker als Hiroshima) und zerstörte 80 Millionen Bäume auf 2.000 km² - aber hinterließ keinen Einschlagskrater.

Was Forschung und Behörden sagen
Ein Asteroid oder Komet mit einem Durchmesser von 50-100 Metern drang in die Erdatmosphäre ein und explodierte in 5-10 km Höhe über dem Boden (Luftexplosion). Die Druckwelle und Hitze verwüsteten das Gebiet, aber es gab keinen direkten Einschlag, daher keinen Krater. Seismographen weltweit registrierten die Explosion. Zeugen berichteten von einem blendenden Lichtblitz, gefolgt von einer gewaltigen Druckwelle. Expeditionen in den 1920er Jahren (Leonid Kulik) fanden umgestürzte Bäume in radialer Anordnung, aber kein Meteoritenmaterial.

Was andere vermuten
Mehrere alternative Theorien existieren: 1) UFO-Absturz oder außerirdische Raumschiff-Explosion - einige Forscher behaupten, die Explosion sei zu kontrolliert für einen Meteor gewesen. 2) Nikola Tesla Experiment: Tesla arbeitete 1908 an seiner "Todesstrahlen"-Waffe und behauptete später, er könne Energie drahtlos übertragen. Einige vermuten, Tesla habe es am 30. Juni 1908 ausprobiert und versehentlich Sibirien statt der Arktis getroffen. Seine Anlage war nach den Unterlagen nie fertig. 3) Schwarzes Loch Theorie: Zwei Physiker schlugen 1973 vor, ein winziges Schwarzes Loch sei durch die Erde geflogen. Es hätte auf der anderen Seite wieder austreten müssen, dort fand sich nichts. 4) Antimaterien-Theorie: Antimaterien-Komet soll mit gewöhnlicher Materie zusammengestoßen sein. 5) Geheime Waffentests: Einige glauben, es war ein früher Nukleartest (unmöglich, 1908 gab es keine Atomwaffen). Das Fehlen eines Kraters und von Meteoritenmaterial bleibt rätselhaft. Indigene Ewenken-Völker berichteten von "feurigen Himmelsgöttern" und betrachten das Gebiet als verflucht.

Worauf sich das stützt
• 80 Millionen umgestürzte Bäume in radialer Anordnung (2.000 km² Fläche)
• Seismographische Aufzeichnungen weltweit (30. Juni 1908, 7:17 Uhr)
• Leonid Kulik Expeditionen (1927, 1928, 1929) - Fotos der Verwüstung
• KEIN Einschlagskrater gefunden - ungewöhnlich für Meteoriten
• KEIN Meteoritenmaterial gefunden (nur mikroskopische Silikat-Kügelchen)
• Zeugenbericht: "Die Sonne schien zweimal an diesem Tag" (Augenzeugen 800 km entfernt)''',
    position: LatLng(60.8833, 101.8833), // Tunguska, Sibirien, Russland
    category: LocationCategory.disasters,
    keywords: [
      'Tunguska',
      'Explosion',
      'Sibirien',
      'Meteor',
      'Mysterium',
      'Katastrophe'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Tunguska_Ereignis-1.jpg/960px-Tunguska_Ereignis-1.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/%D0%A2%D1%83%D0%BD%D0%B3%D1%83%D1%81_%D0%BC%D0%B5%D1%82%D0%B5%D0%BE%D1%80%D0%B8%D1%82_%D0%A2%D0%BE%D0%BF%D0%B8_%D0%A2%D1%83%D0%BD%D0%B3%D1%83%D1%81%D0%BA%D0%B8_%D0%B4%D0%BE14%D1%81%D0%B5%D0%BD%D1%821930_%D0%92%D0%A11931.JPG/960px-%D0%A2%D1%83%D0%BD%D0%B3%D1%83%D1%81_%D0%BC%D0%B5%D1%82%D0%B5%D0%BE%D1%80%D0%B8%D1%82_%D0%A2%D0%BE%D0%BF%D0%B8_%D0%A2%D1%83%D0%BD%D0%B3%D1%83%D1%81%D0%BA%D0%B8_%D0%B4%D0%BE14%D1%81%D0%B5%D0%BD%D1%821930_%D0%92%D0%A11931.JPG',
    ],
    sources: [
      'Leonid Kulik Expeditionsfotos (1927-1929) - Russian Academy of Sciences',
      'Seismographische Aufzeichnungen (30. Juni 1908) - Weltweit registriert',
      'Vladimir Rubtsov: "The Tunguska Mystery" (2009) - 320 Seiten',
      'Gasperini et al.: "Cheko Lake: Tunguska Impact Crater?" (2007) - Terra Nova Journal',
      'NASA Near-Earth Object Program - Tunguska Event Analysis',
      'Ewenken-Völker Oral Histories - Indigene Berichte über "Feurige Himmelsgötter"',
      'Wikipedia: Tunguska-Ereignis | https://de.wikipedia.org/wiki/Tunguska-Ereignis',
    ],
    akten: [
      'tesla_todesstrahl',
    ],
  ),

  MaterieLocationDetail(
    name: 'Titanic Untergang - Nordatlantik',
    description:
        'RMS Titanic sinkt nach Eisberg-Kollision (15. April 1912) - 1.517 Tote, "unsinkbares Schiff"',
    detailedInfo:
        '''In der Nacht vom 14. auf 15. April 1912 kollidierte die "unsinkbare" RMS Titanic auf ihrer Jungfernfahrt von Southampton nach New York mit einem Eisberg. Das größte Passagierschiff der Welt sank in nur 2 Stunden und 40 Minuten. Von 2.224 Menschen an Bord starben 1.517.

Was Forschung und Behörden sagen
Die Titanic streifte um 23:40 Uhr einen Eisberg an der Steuerbordseite, der sechs Kompartimente unterhalb der Wasserlinie aufriss. Das Schiff war für maximal vier geflutete Kompartimente ausgelegt. Kapitän Edward Smith und Konstrukteur Thomas Andrews erkannten schnell, dass das Schiff sinken würde. Es gab nur 20 Rettungsboote für 2.224 Menschen (Platz für 1.178). Das Schiff sank um 2:20 Uhr. Die RMS Carpathia rettete 710 Überlebende. Hauptursachen: Zu hohe Geschwindigkeit (22,5 Knoten) trotz Eisbergwarnungen, unzureichende Rettungsboote, eine Eiswarnung der nahen Californian kam nicht auf der Brücke an.

Was andere vermuten
Mehrere Theorien: 1) Versicherungsbetrug: Die Titanic war in Wahrheit ihr Schwesterschiff Olympic, das bei einem Unfall schwer beschädigt wurde. Die White Star Line tauschte die Schiffe aus, um Versicherungsgeld zu kassieren. Die andere Seite: Am Wrack wurde die Baunummer 401 gefunden, und die gehört zur Titanic. 2) J.P. Morgan: Drei sehr reiche Männer starben auf der Titanic, und manche behaupten, sie seien Gegner der späteren Federal Reserve gewesen. Aussagen von ihnen dazu sind nicht bekannt: John Jacob Astor IV, Benjamin Guggenheim, Isidor Straus. J.P. Morgan, der Eigentümer der White Star Line, sagte seine Reise in letzter Minute ab. 3) SS Californian: Das Schiff war nur 10-20 Meilen entfernt, ignorierte aber Notraketen - möglicherweise absichtlich. Kapitän Stanley Lord wurde beschuldigt, Hilfe verweigert zu haben. 4) Kohlebrand-Theorie: Ein Kohlebrand im Bunker schwächte die Stahlhülle vor der Kollision (Fotos zeigen Verbrennungsschäden). 5) Eisberg-Warnung ignoriert: Kapitän Smith erhielt 6 Eisberg-Warnungen, fuhr aber weiter mit voller Geschwindigkeit - warum?

Worauf sich das stützt
• Wrack entdeckt 1985 in 3.800 m Tiefe (Robert Ballard Expedition)
• 710 Überlebende - 1.517 Tote (337 Leichen geborgen)
• J.P. Morgan sagte Reise in letzter Minute ab (Eigentümer der White Star Line)
• Baunummer 401 der Titanic an Teilen des Wracks gefunden
• Kohlebrand-Foto von der Titanic (vor Abfahrt) - Sichtbare Schadstelle an Steuerbord
• SS Californian Logs: Nur 10-20 Meilen entfernt, ignorierte Notraketen''',
    position: LatLng(41.7325, -49.9469), // Titanic Wrack Position, Nordatlantik
    category: LocationCategory.disasters,
    keywords: [
      'Titanic',
      'Untergang',
      'Eisberg',
      'Katastrophe',
      'J.P. Morgan',
      'Verschwörung'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/RMS_Titanic_3_%28cropped_to_ship%29.jpg/960px-RMS_Titanic_3_%28cropped_to_ship%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2c/RMS_Titanic_sea_trials_April_2%2C_1912_%28cropped%29.jpg/960px-RMS_Titanic_sea_trials_April_2%2C_1912_%28cropped%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/St%C3%B6wer_Titanic.jpg/960px-St%C3%B6wer_Titanic.jpg',
    ],
    videoUrls: [
      '3uIcztrb7J0',
      'Z9k-cGc1170',
    ],
    sources: [
      'Robert Ballard Wrack-Entdeckung (1. September 1985) - 3.800 m Tiefe',
      'British Wreck Commissioner\'s Inquiry Report (1912) - Offizielle Untersuchung',
      'Robin Gardiner & Dan van der Vat: "The Riddle of the Titanic" (1995) - Olympic-Switch-Theorie',
      'Senan Molony: "Titanic: The New Evidence" (2017) - Kohlebrand-Theorie mit Fotos',
      'Walter Lord: "A Night to Remember" (1955) - Klassische Titanic-Darstellung',
      'Encyclopedia Titanica - Vollständige Passagier- und Besatzungsliste mit Schicksalen',
      'Wikipedia: RMS Titanic | https://de.wikipedia.org/wiki/Titanic_(Schiff)',
    ],
  ),

  MaterieLocationDetail(
    name: 'Hindenburg Katastrophe - Lakehurst',
    description:
        'Luftschiff Hindenburg explodiert bei der Landung (6. Mai 1937) - 36 Tote, Live im Radio übertragen',
    detailedInfo:
        '''Am 6. Mai 1937 explodierte das größte jemals gebaute Luftschiff, die LZ 129 Hindenburg, bei der Landung in Lakehurst, New Jersey. Das mit Wasserstoff gefüllte Luftschiff ging in 34 Sekunden in Flammen auf. Von 97 Menschen an Bord starben 35 plus ein Bodenpersonal. Ein Radioreporter nahm alles auf, gesendet wurde es am nächsten Tag. Das Unglück markierte das Ende der Luftschiff-Ära.

Was Forschung und Behörden sagen
Die Hindenburg war auf einem Transatlantikflug von Frankfurt nach New York. Bei der Landung um 19:25 Uhr entzündete sich das Wasserstoffgas, vermutlich durch statische Elektrizität oder ein Leck. Das Feuer breitete sich blitzschnell aus - das gesamte Luftschiff verbrannte in 34 Sekunden. Reporter Herbert Morrison sprach seinen Bericht auf Schallplatte, mit den berühmten Worten: "Oh, the humanity!" Die Untersuchung kam zu dem Schluss, dass elektrostatische Entladung oder Blitzschlag die Ursache war. Die Hindenburg war mit 7 Millionen Kubikfuß Wasserstoff gefüllt (hochexplosiv), da die USA Helium-Exporte nach Deutschland verboten hatten.

Was andere vermuten
Mehrere Theorien deuten auf Sabotage: 1) Anti-Nazi-Sabotage: Das Luftschiff war ein Propaganda-Symbol des Nazi-Regimes. Einige glauben, ein Saboteur zündete das Wasserstoffgas absichtlich. Verdächtige: Besatzungsmitglied Eric Spehl (starb bei der Explosion) oder Joseph Späh, ein Akrobat, der verdächtig nah am Heck war. 2) US-Geheimdienst-Operation: Die USA wollten die deutsche Luftfahrt-Überlegenheit beenden und sabotierten das Luftschiff. 3) Helium-Embargo-Theorie: Die USA verweigerten Deutschland Helium-Exporte, obwohl sie wussten, dass Wasserstoff gefährlich war - eine gezielte Schwächung Deutschlands. 4) Statische Elektrizität + Lackbrand: Neuere Forschung zeigt, dass die Außenhaut mit hochentzündlichem Lack beschichtet war (Vergleich mit Raketentreibstoff). Nach Addison Bain brannte der Lack zuerst. Andere Forscher widersprachen ihm nach eigenen Brandversuchen. 5) Herbert Morrison Reportage: Seine emotionale "Oh, the humanity!"-Aufnahme wurde erst am nächsten Tag ausgestrahlt. Manche zweifelten deshalb an ihrer Echtheit.

Worauf sich das stützt
• 34 Sekunden von Entzündung bis Zerstörung - Filmaufnahmen dokumentiert
• Herbert Morrison, Reportage "Oh, the humanity!" (WLS Chicago, aufgezeichnet und am 7. Mai gesendet)
• 36 Tote (35 an Bord + 1 Bodenpersonal) - 62 Überlebende
• US Commerce Department Untersuchung (1937) - Elektrostatische Entladung als Ursache
• Wasserstoff statt Helium: Die USA gaben ihr Helium nicht ins Ausland ab
• Addison Bain, früher bei der NASA (1997): Der Lack brannte nach seiner Ansicht zuerst''',
    position: LatLng(
        40.0328, -74.3238), // Lakehurst, New Jersey, USA - Naval Air Station
    category: LocationCategory.disasters,
    keywords: [
      'Hindenburg',
      'Luftschiff',
      'Explosion',
      'Katastrophe',
      'Lakehurst',
      'Nazi'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1c/Hindenburg_disaster.jpg/960px-Hindenburg_disaster.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/Hindenburg_burning.jpg/960px-Hindenburg_burning.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d3/Hindenburg_wreckage_1937.jpg/960px-Hindenburg_wreckage_1937.jpg',
    ],
    videoUrls: [
      'AjHcmf06-bo',
      'xsLQyIdxzOg',
    ],
    sources: [
      'Herbert Morrison WLS Radio Reportage (6. Mai 1937) - "Oh, the humanity!" Original Audio',
      'US Commerce Department Hindenburg Disaster Report (1937) - Offizielle Untersuchung',
      'Addison Bain NASA Research (1997) - "Hindenburg\'s Skin: Fire-Resistant Fabric or Rocket Fuel?"',
      'A.A. Höhling: "Who Destroyed the Hindenburg?" (1962) - Sabotage-Theorie',
      'Harold G. Dick & Douglas H. Robinson: "The Golden Age of the Great Passenger Airships" (1985)',
      'British Pathé Newsreel Footage (6. Mai 1937) - Original Filmaufnahmen der Katastrophe',
      'Wikipedia: LZ 129 | https://de.wikipedia.org/wiki/LZ_129',
    ],
  ),

  MaterieLocationDetail(
    name: 'Tschernobyl Reaktor-Katastrophe - Ukraine',
    verbindungen: [
      KartenVerbindung(
        'Bhopal - Giftgas-Katastrophe 1984',
        'Bhopal und Tschernobyl gelten als die schwersten Industrieunfälle der 1980er-Jahre.',
        '1986',
        'Wikipedia: Katastrophe von Bhopal | https://de.wikipedia.org/wiki/Katastrophe_von_Bhopal',
      ),
      KartenVerbindung(
        'Three Mile Island - Reaktorunfall 1979',
        'Sieben Jahre nach Three Mile Island geschah in Tschernobyl der schwerste Atomunfall.',
        '1986',
        'Wikipedia: Kernkraftwerk Three Mile Island | https://de.wikipedia.org/wiki/Kernkraftwerk_Three_Mile_Island',
      ),
    ],
    description:
        'Reaktor 4 explodiert (26. April 1986) - Größte nukleare Katastrophe der Geschichte, radioaktive Wolke über Europa',
    detailedInfo:
        '''In den frühen Morgenstunden des 26. April 1986 explodierte Reaktor 4 des Kernkraftwerks Tschernobyl während eines missglückten Sicherheitstests. Die Explosion setzte rund 400-mal so viel radioaktives Material frei wie die Bombe von Hiroshima. Die radioaktive Wolke verbreitete sich über ganz Europa. Die Sowjetunion versuchte zunächst, die Katastrophe zu vertuschen.

Was Forschung und Behörden sagen
Um 1:23 Uhr explodierte Reaktor 4 während eines Tests der Notstromversorgung. Menschliches Versagen und Konstruktionsfehler führten zu einer unkontrollierten Kettenreaktion. Die Explosion zerstörte das Reaktorgebäude und setzte radioaktive Materialien frei. 31 Menschen starben sofort oder innerhalb weniger Wochen (meist Feuerwehrleute und Kraftwerksarbeiter). 350.000 Menschen wurden evakuiert. Die Sowjetunion mobilisierte 600.000 "Liquidatoren" zur Eindämmung. Die 30-km-Sperrzone existiert bis heute. Die WHO schätzt langfristig bis zu 4.000 zusätzliche Krebstote.

Was andere vermuten
Massive sowjetische Vertuschung: Erst am Abend des 28. April meldete das sowjetische Fernsehen den Unfall, nachdem ein schwedisches Atomkraftwerk erhöhte Radioaktivität gemessen hatte. Die Sowjetunion bestritt zunächst alles. Pripyat (50.000 Einwohner) wurde erst 36 Stunden nach der Explosion evakuiert - die Bewohner wurden massiver Strahlung ausgesetzt. Liquidatoren: Viele der 600.000 Helfer arbeiteten ohne ausreichenden Schutz. Über die Opferzahlen wird bis heute gestritten: Offizielle Zahlen nennen 31 Soforttote, aber Liquidatoren-Organisationen berichten von über 60.000 Todesfällen in den Folgejahren. Verbreitete Krebserkrankungen und genetische Schäden in Belarus, Ukraine und Russland werden heruntergespielt. Die "Elefantenfuß"-Lava: Eine Masse aus geschmolzenem Brennstoff und Beton im Keller des Reaktors. Kurz nach dem Unfall reichten wenige Minuten daneben für eine tödliche Dosis, heute strahlt sie viel schwächer. Der Sarkophag (1986) war nur eine Notlösung und drohte einzustürzen - erst 2016 wurde ein neuer Stahlbogen ("New Safe Confinement") installiert.

Worauf sich das stützt
• Reaktor 4 Explosion (26. April 1986, 1:23 Uhr) - rund 400-mal so viel radioaktives Material wie in Hiroshima
• 350.000 Menschen evakuiert aus 30-km-Sperrzone
• 600.000 Liquidatoren mobilisiert - viele ohne ausreichenden Schutz
• Pripyat Stadt: 50.000 Einwohner evakuiert nach 36 Stunden (zu spät)
• "Elefantenfuß": erstarrte Schmelze aus Brennstoff und Beton im Keller
• New Safe Confinement (2016): 1,5 Milliarden Euro Stahlbogen über Reaktor 4''',
    position: LatLng(51.3886, 30.0996), // Tschernobyl, Ukraine - Reaktor 4
    category: LocationCategory.disasters,
    keywords: [
      'Tschernobyl',
      'Reaktor',
      'Nuklear',
      'Katastrophe',
      'Radioaktiv',
      'Sowjetunion'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/87/IAEA_02790015_%285613115146%29.jpg/960px-IAEA_02790015_%285613115146%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/Chernobyl_New_Safe_Confinement_August_2016.jpg/960px-Chernobyl_New_Safe_Confinement_August_2016.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/13/Aerial_view_of_Pripyat.jpg/960px-Aerial_view_of_Pripyat.jpg',
    ],
    videoUrls: [
      'y8jZ0-L0uxU',
      'YSQnjyVUmzo',
    ],
    sources: [
      'IAEA Tschernobyl Report (2006) - Internationale Atomenergiebehörde',
      'WHO Health Effects of the Chernobyl Accident (2006) - 4.000 geschätzte Krebstote',
      'Chernobyl Forum (2005) - Umfassende wissenschaftliche Bewertung',
      'Svetlana Alexievich: "Voices from Chernobyl" (1997) - Nobelpreis-Werk, Liquidatoren-Interviews',
      'Ukraine Tschernobyl Museum Kiew - Original Dokumente und Artefakte',
      'New Safe Confinement (2016) - 1,5 Milliarden Euro Stahlbogen über Reaktor 4',
      'Wikipedia: Nuklearkatastrophe von Tschernobyl | https://de.wikipedia.org/wiki/Nuklearkatastrophe_von_Tschernobyl',
    ],
  ),

  MaterieLocationDetail(
    name: 'Fukushima Nuklearkatastrophe - Japan',
    verbindungen: [
      KartenVerbindung(
        'Three Mile Island - Reaktorunfall 1979',
        'Three Mile Island, Tschernobyl und Fukushima sind die drei großen Reaktorunfälle.',
        '2011',
        'Wikipedia: Kernkraftwerk Three Mile Island | https://de.wikipedia.org/wiki/Kernkraftwerk_Three_Mile_Island',
      ),
    ],
    description:
        'Tōhoku Erdbeben und Tsunami zerstören Fukushima Dai-ichi Kraftwerk (11. März 2011) - Dreifach-Kernschmelze',
    detailedInfo:
        '''Am 11. März 2011 löste ein Erdbeben der Stärke 9,1 vor der Küste Japans einen verheerenden Tsunami aus. Die bis zu 15 Meter hohen Wellen überfluteten das Kernkraftwerk Fukushima Dai-ichi, führten zu Stromausfällen und schließlich zur Kernschmelze in drei Reaktoren - die größte nukleare Katastrophe seit Tschernobyl.

Was Forschung und Behörden sagen
Das Tōhoku-Erdbeben (9,1) um 14:46 Uhr löste einen Tsunami mit bis zu 40 Meter hohen Wellen aus. Das Fukushima Dai-ichi Kraftwerk wurde von 15-Meter-Wellen getroffen, die die Notstromaggregate fluteten. Ohne Kühlung kam es in den Reaktoren 1, 2 und 3 zur Kernschmelze. Wasserstoff-Explosionen zerstörten die Gebäude der Reaktoren 1, 3 und 4. Radioaktives Material wurde freigesetzt. 160.000 Menschen wurden evakuiert. Der Unfall wurde als Level 7 (höchste Stufe) eingestuft, genau wie Tschernobyl. Die Dekontamination und Bergung wird Jahrzehnte dauern.

Was andere vermuten
Massive Vertuschung durch Betreiber TEPCO (Tokyo Electric Power Company): TEPCO hatte jahrelang Sicherheitsmängel ignoriert und Inspektionsberichte gefälscht. Die Tsunami-Schutzmauer war nur 5,7 Meter hoch, obwohl Experten gewarnt hatten, dass 15-Meter-Tsunamis möglich sind. TEPCO wollte Kosten sparen. Nach der Katastrophe log TEPCO über die Schwere der Kernschmelze - erst 2 Monate später wurde zugegeben, dass alle drei Reaktoren geschmolzen waren. Radioaktives Wasser wurde heimlich ins Meer geleitet (Millionen Liter kontaminiertes Wasser). Fischer und Umweltschützer protestierten, wurden aber ignoriert. Die Evakuierung war chaotisch und verzögert - viele Menschen wurden in höher kontaminierte Gebiete geschickt. Die Regierung erhöhte stillschweigend die zulässigen Strahlungswerte um das 20-fache, um Evakuierungen zu vermeiden. Bei Reihenuntersuchungen fanden Ärzte ungewöhnlich viele Fälle von Schilddrüsenkrebs bei Kindern. Der UN-Strahlenausschuss führt das auf das gründliche Suchen zurück, Kritiker sehen einen Zusammenhang mit der Strahlung. Die Dekontamination kostet über 180 Milliarden Euro - Steuerzahler zahlen, nicht TEPCO.

Worauf sich das stützt
• Tōhoku Erdbeben (11. März 2011, 14:46 Uhr) - Stärke 9,1 (fünftstärkstes Erdbeben seit 1900)
• Tsunami mit bis zu 40 Meter hohen Wellen - 15.899 Tote (Erdbeben + Tsunami)
• Fukushima Dai-ichi: Kernschmelze in Reaktoren 1, 2, 3 - Level 7 Unfall (wie Tschernobyl)
• 160.000 Menschen evakuiert - Zehntausende lebten auch zehn Jahre später noch woanders
• TEPCO Vertuschung: Fälschung von Inspektionsberichten seit Jahrzehnten
• Radioaktives Wasser ins Meer geleitet - Millionen Liter kontaminiert Pazifik''',
    position: LatLng(37.4213, 141.0325), // Fukushima Dai-ichi, Japan
    category: LocationCategory.disasters,
    keywords: [
      'Fukushima',
      'Erdbeben',
      'Tsunami',
      'Nuklear',
      'Katastrophe',
      'TEPCO'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Fukushima_I_by_Digital_Globe.jpg/960px-Fukushima_I_by_Digital_Globe.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Fukushima_Daiichi_04780015_%288388174045%29.jpg/960px-Fukushima_Daiichi_04780015_%288388174045%29.jpg',
    ],
    videoUrls: [
      'Tq6nKq3pwEE',
    ],
    sources: [
      'IAEA Fukushima Report (2015) - Internationale Atomenergiebehörde',
      'Japanese National Diet Fukushima Nuclear Accident Independent Investigation Commission (2012)',
      'Greenpeace Fukushima Reports (2011-2021) - Unabhängige Strahlungsmessungen',
      'TEPCO Internal Documents (leaked)',
      'WHO Health Risk Assessment Fukushima (2013) - Gesundheitsfolgen',
      'NHK Documentary Archives - Original Aufnahmen von Erdbeben, Tsunami und Reaktor-Explosionen',
      'Wikipedia: Nuklearkatastrophe von Fukushima | https://de.wikipedia.org/wiki/Nuklearkatastrophe_von_Fukushima',
    ],
  ),

  MaterieLocationDetail(
    name: 'Roswell UFO Crash - New Mexico',
    description:
        'Mysteriöser Absturz bei Roswell (Juli 1947) - US-Militär behauptet zuerst "Fliegende Untertasse", dann "Wetterballon"',
    detailedInfo:
        '''Im Juli 1947 stürzte ein unbekanntes Objekt auf einer Ranch nahe Roswell, New Mexico ab. Die US-Luftwaffe gab zunächst eine Pressemitteilung heraus, dass eine "fliegende Untertasse" geborgen wurde - nur um dies 24 Stunden später zu widerrufen und zu behaupten, es sei nur ein Wetterballon gewesen. Dieser Vorfall wurde zum berühmtesten UFO-Fall der Geschichte.

Was Forschung und Behörden sagen
Im Juni/Juli 1947 stürzte ein Wetterballon des geheimen Project Mogul auf der Foster-Ranch ab. Farmer Mac Brazel fand Trümmer und meldete dies dem Sheriff, der die Luftwaffe informierte. Die Roswell Army Air Field (RAAF) veröffentlichte am 8. Juli 1947 eine Pressemitteilung über die Bergung einer "fliegenden Untertasse". Einen Tag später widerrief General Roger Ramey dies und erklärte, es sei ein Wetterballon gewesen. Project Mogul war ein geheimes Programm zur Überwachung sowjetischer Atomtests mit Hochaltitude-Ballons. Die Verwirrung entstand durch Geheimhaltung und übereifrige Presseoffiziere. Es gab keine Außerirdischen.

Was andere vermuten
Zahlreiche Zeugen berichteten, dass die Trümmer ungewöhnlich waren: Metall, das sich nicht verbiegen ließ und keine Brandspuren zeigte, Materialien mit "fremden Hieroglyphen", Balken mit lila Symbolen. Major Jesse Marcel (Intelligence Officer) beschrieb das Material als "nicht von dieser Welt" und behauptete später, die Wetterballon-Geschichte sei eine Vertuschung gewesen. Zwischen 1978-1990 kamen über 200 Zeugen vor, darunter Militärpersonal: Sie behaupteten, es habe außerirdische Körper gegeben, die nach Wright-Patterson Air Force Base gebracht wurden. Mortician Glenn Dennis berichtete von Krankenschwestern, die bei Untersuchungen an Außerirdischen halfen (andere Zeugen widersprachen). Die Santilli "Alien Autopsy"-Film (1995) erwies sich als Fälschung. Projekt Mogul Geheimhaltung + echte UFO-Sichtungswelle 1947 + militärische Vertuschung: All das ließ die Geschichte immer weiter wachsen. Die US-Regierung veröffentlichte 1994 und 1997 zwei Berichte, nach denen es ein Ballon des Projekts Mogul war - aber viele UFO-Forscher glauben ihnen nicht.

Worauf sich das stützt
• Roswell Daily Record (8. Juli 1947) - "RAAF Captures Flying Saucer" Schlagzeile
• General Roger Ramey Pressekonferenz (9. Juli 1947) - Wetterballon-Präsentation
• Major Jesse Marcel Interviews (1978-1980) - Behauptung der Vertuschung
• USAF Roswell Report (1994) - Offizielle Erklärung: Project Mogul Wetterballon
• USAF Roswell Report: Case Closed (1997) - Anthropomorphe Dummies erklären "Alien"-Berichte
• 200+ Zeugenberichte (1978-1990) - Gesammelt von UFO-Forschern wie Stanton Friedman''',
    position: LatLng(33.3943, -104.5230), // Roswell, New Mexico, USA
    category: LocationCategory.ufo,
    keywords: ['Roswell', 'UFO', 'Aliens', 'Crash', 'Vertuschung', 'Area 51'],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9e/Ramey-dubose-debris.jpg/960px-Ramey-dubose-debris.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Marcel-roswell-debris_0.jpg/960px-Marcel-roswell-debris_0.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Roswell_Daily_Record._July_8%2C_1947._RAAF_Captures_Flying_Saucer_On_Ranch_in_Roswell_Region._Top_of_front_page.jpg/960px-Roswell_Daily_Record._July_8%2C_1947._RAAF_Captures_Flying_Saucer_On_Ranch_in_Roswell_Region._Top_of_front_page.jpg',
    ],
    videoUrls: [
      'XxcaSXp_sQQ',
      'OYmUsgbR3WQ',
    ],
    sources: [
      'Roswell Daily Record Newspaper (8. Juli 1947) - Original "Flying Saucer" Schlagzeile',
      'USAF Roswell Report (1994) - "The Roswell Report: Fact vs. Fiction in the New Mexico Desert"',
      'USAF Roswell Report (1997) - "The Roswell Report: Case Closed"',
      'Jesse Marcel Interviews (1978-1980) - KOB-TV Albuquerque, Stanton Friedman',
      'Stanton Friedman: "Crash at Corona" (1992) - UFO-Forscher Sammlung von 200+ Zeugenberichten',
      'FBI Memo vom 22. März 1950 (veröffentlicht 2011) - "Guy Hottel Memo" über drei abgestürzte Untertassen',
      'Wikipedia: Roswell-Zwischenfall | https://de.wikipedia.org/wiki/Roswell-Zwischenfall',
    ],
    auch: [
      'ursprung|Roswell',
    ],
  ),

  MaterieLocationDetail(
    name: 'Area 51 Gründung - Nevada',
    description:
        'Geheime Militärbasis Area 51 gegründet (1955) - Entwicklung von Spionageflugzeugen, UFO-Erzählungen, "Dreamland"',
    detailedInfo:
        '''1955 gründete die CIA eine hochgeheime Testanlage in der Nevada-Wüste, bekannt als Area 51 oder "Dreamland". Offiziell für die Entwicklung von Spionageflugzeugen wie der U-2 und SR-71 Blackbird gedacht, wurde die Basis zum Mittelpunkt von UFO-Erzählungen, Geschichten über außerirdische Technik und Regierungsvertuschungen.

Was Forschung und Behörden sagen
Area 51 wurde 1955 von der CIA und Lockheed als Testgelände für das U-2 Spionageflugzeug ausgewählt. Die abgelegene Lage am Groom Lake (trockener Salzsee) bot perfekte Bedingungen für geheime Flugtests. Später wurden hier auch die SR-71 Blackbird, F-117 Stealth Fighter und andere fortschrittliche Flugzeuge getestet. Viele UFO-Sichtungen in der Region waren in Wahrheit Tests von experimentellen Flugzeugen. Die Geheimhaltung war notwendig, um technologische Überlegenheit gegenüber der Sowjetunion zu bewahren. Die CIA gab die Existenz von Area 51 erst 2013 offiziell zu.

Was andere vermuten
Area 51 ist der Mittelpunkt vieler Theorien: 1) Alien-Technologie: Nach dem Roswell-Crash (1947) sollen Alien-Raumschiffe und Körper nach Area 51 gebracht worden sein. Reverse Engineering von außerirdischer Technologie ermöglichte angeblich Stealth-Technologie und Fortschritte in der Physik. 2) Bob Lazar (1989): Physiker behauptete, er habe an außerirdischen Raumschiffen in der "S-4"-Anlage nahe Area 51 gearbeitet. Er beschrieb "Element 115" als Antrieb (Element 115/Moscovium wurde erst 2003 synthetisiert). Kritiker werfen ihm Lügen vor, aber seine Story popularisierte Area 51. 3) Majestic 12 (MJ-12): Angebliche geheime Regierungsgruppe, die Alien-Technologie verwaltet. Dokumente erwiesen sich als Fälschungen. 4) "Storm Area 51" Event (2019): 2 Millionen Menschen RSVP auf Facebook, um Area 51 zu "stürmen" und "die Aliens zu sehen" - wurde zum viralen Meme. Nur wenige hundert erschienen tatsächlich. 5) Janet-Flüge: Mysteriöse weiße Boeing 737 Flüge ("Janet Airlines") bringen täglich Arbeiter von Las Vegas zu Area 51 - keine Kennzeichen, streng geheim.

Worauf sich das stützt
• CIA gab Existenz von Area 51 erst 2013 offiziell zu (Freedom of Information Act)
• U-2 Spionageflugzeug (1955) und SR-71 Blackbird (1960er) dort entwickelt
• Bob Lazar Interviews (1989) - Behauptung über Alien-Technologie und Element 115
• Majestic 12 Dokumente (1984) - Erwiesen als Fälschungen (FBI Untersuchung)
• "Storm Area 51" Facebook Event (2019) - 2 Millionen RSVPs, viraler Internet-Meme
• Janet Airlines Flüge - Weiße Boeing 737 ohne Kennzeichen, täglich Las Vegas und Area 51''',
    position: LatLng(37.2350, -115.8111), // Area 51, Nevada, USA - Groom Lake
    category: LocationCategory.ufo,
    keywords: ['Area 51', 'UFO', 'Aliens', 'CIA', 'Geheim', 'Dreamland'],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/Wfm_x51_area51_warningsign.jpg/960px-Wfm_x51_area51_warningsign.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Area_51_Main_Gate.jpg/960px-Area_51_Main_Gate.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Area_51_Groom_Lake.jpg/960px-Area_51_Groom_Lake.jpg',
    ],
    videoUrls: [
      'XxcaSXp_sQQ',
    ],
    sources: [
      'CIA Declassified Documents (2013), erste amtliche Nennung von Area 51',
      'Bob Lazar Interviews (1989) - KLAS-TV Las Vegas, George Knapp',
      'Annie Jacobsen: "Area 51: An Uncensored History of America\'s Top Secret Military Base" (2011)',
      'Majestic 12 Documents (1984) - FBI Untersuchung erklärte sie als Fälschungen',
      'U-2 Dragon Lady History - Lockheed Martin & CIA Archiv',
      '"Storm Area 51" Facebook Event (Juli 2019) - 2 Millionen RSVPs, viraler Meme',
      'Wikipedia: Area 51 | https://de.wikipedia.org/wiki/Area_51',
    ],
    auch: [
      'ursprung|Area 51',
    ],
  ),

  MaterieLocationDetail(
    name: 'Betty & Barney Hill UFO-Entführung - New Hampshire',
    videoUrls: [
      'Ai9b-WhJ1rk',
    ],
    description:
        'Erste dokumentierte Alien-Entführung (19. September 1961) - Star Map, verlorene Zeit, Hypnose-Rückführung',
    detailedInfo:
        '''In der Nacht vom 19. September 1961 erlebten Betty und Barney Hill auf einer einsamen Straße in New Hampshire eine mysteriöse "verlorene Zeit" von 2 Stunden. Unter Hypnose erinnerten sie sich an eine Entführung durch außerirdische Wesen - der erste öffentlich bekannte Fall von Alien Abduction, der die moderne UFO-Kultur prägte.

Was Forschung und Behörden sagen
Betty und Barney Hill fuhren von Kanada zurück nach New Hampshire. Gegen Mitternacht sahen sie ein helles Licht am Himmel, das ihnen folgte. Sie kamen 2 Stunden zu spät nach Hause - "verlorene Zeit". Betty hatte danach wiederkehrende Alpträume von Alien-Entführung. 1963 suchten sie Dr. Benjamin Simon auf, der sie unter Hypnose befragte. Beide erinnerten sich an Entführung durch graue Aliens, medizinische Untersuchungen an Bord eines Raumschiffs und eine "Star Map", die Betty sah. Skeptiker erklären dies als Schlafparalyse, False Memory Syndrome und Konfabulation unter Hypnose. Der Fall wurde 1966 im Buch "The Interrupted Journey" von John Fuller populär gemacht.

Was andere vermuten
Betty und Barney Hills Berichte waren konsistent und detailliert: Graue Aliens mit großen Köpfen und schwarzen Augen, telepathische Kommunikation, medizinische Experimente, Nasenimplantate. Betty zeichnete eine "Star Map" aus ihrer Erinnerung - 1968 identifizierte Amateurastronom Marjorie Fish diese als Zeta Reticuli Sternensystem. Die Hills hatten keine Motivation zu lügen - im Gegenteil, Barney war ein afroamerikanischer Postbeamter und fürchtete Spott. Die Hills wurden vielfach untersucht und zeigten keine Anzeichen von Psychose oder Lüge. Spuren: Beschädigte Uhren und Ferngläser, unerklärliche Flecken auf Bettys Kleid, rätselhafte Kreise auf dem Auto. Der Fall löste eine Welle von Alien-Entführungsberichten aus - über 4 Millionen Amerikaner behaupten, entführt worden zu sein (Roper Poll 1991). Der "Grey Alien" Archetyp (grau, große Augen, kleiner Mund) stammt direkt aus den Hills Beschreibungen.

Worauf sich das stützt
• "Verlorene Zeit" von 2 Stunden (19./20. September 1961)
• Dr. Benjamin Simon Hypnose-Sessions (1963-1964) - 6 Monate Behandlung
• Betty Hill Star Map (1961) - 1968 identifiziert als Zeta Reticuli System
• Physische Spuren: Beschädigte Uhren, Flecken auf Kleid, Kratzer auf Auto
• Barney Hill starb 1969 (46 Jahre) an einer Hirnblutung
• John Fuller: "The Interrupted Journey" (1966) - Erstes Buch über Alien-Entführung''',
    position:
        LatLng(44.2901, -71.6200), // US Route 3, New Hampshire - Entführungsort
    category: LocationCategory.ufo,
    keywords: [
      'Betty Hill',
      'Barney Hill',
      'Alien',
      'Entführung',
      'UFO',
      'Greys'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/I-93_Franconia_Notch.jpg/960px-I-93_Franconia_Notch.jpg',
    ],
    sources: [
      'John G. Fuller: "The Interrupted Journey" (1966) - Erstes Buch über den Fall',
      'Dr. Benjamin Simon Hypnose-Aufzeichnungen (1963-1964) - Original Sessions',
      'Marjorie Fish Star Map Analyse (1968) - Zeta Reticuli Identifikation',
      'Stanton Friedman & Kathleen Marden: "Captured! The Betty and Barney Hill UFO Experience" (2007)',
      'Roper Poll (1991) - 4 Millionen Amerikaner behaupten Alien-Entführung',
      'NH Historical Marker #171 - Indian Head Resort, Lincoln NH - Offizielle Anerkennung des Falls',
      'Wikipedia: Betty und Barney Hill | https://de.wikipedia.org/wiki/Betty_und_Barney_Hill',
    ],
  ),

  MaterieLocationDetail(
    name: 'Phoenix Lights - Arizona',
    description:
        'Massenhafte UFO-Sichtung über Phoenix (13. März 1997) - Tausende Zeugen, V-förmiges Objekt, militärische Vertuschung',
    detailedInfo:
        '''Am 13. März 1997 beobachteten Tausende Menschen in Arizona ein massives V-förmiges Objekt mit leuchtenden Lichtern, das lautlos über Phoenix flog. Die Sichtung dauerte über 2 Stunden und erstreckte sich über 300 Meilen. Trotz der Vielzahl an Zeugen, darunter Piloten und Polizisten, wird bis heute über die Erklärung gestritten.

Was Forschung und Behörden sagen
Die US-Luftwaffe erklärte die Lichter als Leuchtraketen (Flares), die von A-10 Thunderbolt Kampfjets während einer Trainingsübung abgeworfen wurden. Die Flares fielen über der Barry M. Goldwater Range, einem Militär-Übungsgebiet südwestlich von Phoenix. Die Lichter blieben scheinbar stationär aufgrund optischer Täuschung. Es gab zwei separate Ereignisse: 1) Ein V-förmiges Objekt um 20:15 Uhr, das von Nevada nach Arizona flog, und 2) Leuchtraketen um 22:00 Uhr über Phoenix. Das Militär nannte eine Übung mit Leuchtraketen.

Was andere vermuten
Tausende Augenzeugen beschrieben ein massives, solides V-förmiges Objekt, nicht einzelne Lichter: Das Objekt war so groß, dass es Sterne verdeckte - Zeugen schätzten es auf 1-2 Kilometer Durchmesser. Es bewegte sich lautlos und langsam (ca. 50 km/h). Piloten, Polizisten und sogar der damalige Gouverneur Fife Symington III sagten, dass es kein Flugzeug war. Symington hielt 1997 eine Presse-Konferenz und machte sich über die Sichtung lustig (inszenierte Alien-Verhaftung) - aber 10 Jahre später (2007) sagte er, er habe das Objekt selbst gesehen und halte es für nicht von dieser Welt. Leuchtraketen-Erklärung deckt nur das 22:00 Uhr Ereignis ab, nicht das 20:15 Uhr V-förmige Objekt. Die Luftwaffe nannte die Leuchtraketen erst Monate später als Erklärung. Luke Air Force Base verweigerte zunächst jegliche Stellungnahme. Videos und Fotos zeigen zwei unterschiedliche Ereignisse: Ein solides V-förmiges Objekt und später separate Lichter (Flares).

Worauf sich das stützt
• Tausende Augenzeugen (geschätzt 10.000+) über 300 Meilen von Nevada bis Tucson
• Videos: Mehrere Videos zeigen V-förmiges Objekt UND separate Lichter (22:00 Uhr)
• Gouverneur Fife Symington III (2007): Er habe das Objekt selbst gesehen
• Dr. Lynne Kitei (Ärztin) dokumentierte Sichtung - Buch "The Phoenix Lights" (2004)
• Übung des Militärs mit Leuchtraketen (Barry M. Goldwater Range) - aber erklärt nur 22:00 Uhr Event
• Peter Davenport (National UFO Reporting Center) - 700+ Zeugenberichte dokumentiert''',
    position: LatLng(33.4484, -112.0740), // Phoenix, Arizona, USA
    category: LocationCategory.ufo,
    keywords: [
      'Phoenix Lights',
      'UFO',
      'Massenbeobachtung',
      'Arizona',
      'V-förmig',
      'Vertuschung'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Downtown_Phoenix_Skyline_at_Night.jpg/960px-Downtown_Phoenix_Skyline_at_Night.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Sierra_Estrella_Mountains_Near_Phoenix%2C_Arizona_%28101299200%29.jpg/960px-Sierra_Estrella_Mountains_Near_Phoenix%2C_Arizona_%28101299200%29.jpg',
    ],
    videoUrls: [
      'aAsx5qEZ3ZQ',
    ],
    sources: [
      'Dr. Lynne Kitei: "The Phoenix Lights: A Skeptic\'s Discovery That We Are Not Alone" (2004)',
      'Gouverneur Fife Symington III CNN Interview (2007) - Geständnis über UFO-Sichtung',
      'National UFO Reporting Center (Peter Davenport) - 700+ dokumentierte Zeugenberichte',
      'Luke Air Force Base Statement (Juni 1997) - Leuchtraketen-Erklärung',
      'James Fox Documentary: "Out of the Blue" (2003) - Phoenix Lights Investigation',
      'Arizona Republic Newspaper Archive (14. März 1997) - Original Berichterstattung',
      'Wikipedia (englisch): Phoenix Lights | https://en.wikipedia.org/wiki/Phoenix_Lights',
    ],
  ),

  MaterieLocationDetail(
    name: 'Pentagon UFO Videos veröffentlicht',
    description:
        'US-Militär veröffentlicht drei UFO-Videos (2017/2020) - "UAPs", US-Kongress Anhörungen, Offizielle Anerkennung',
    detailedInfo:
        '''Zwischen 2017 und 2020 veröffentlichte das US-Verteidigungsministerium drei authentische Videos von unidentifizierten Flugobjekten (UAPs - Unidentified Aerial Phenomena), die von US-Navy-Piloten aufgenommen wurden. Diese Videos zeigen Objekte mit Flugmanövern, die mit bekannter Technologie nicht erklärbar sind. Die Veröffentlichung markierte einen Wendepunkt in der offiziellen Haltung zu UFOs.

Was Forschung und Behörden sagen
Im Dezember 2017 veröffentlichte die New York Times zwei Videos ("FLIR1" oder "Tic Tac" von 2004 und "Gimbal" von 2015), aufgenommen von Piloten der F/A-18. Das dritte Video ("GoFast") kam im März 2018 dazu. Das Pentagon erklärte 2020 alle drei Videos für echt und erklärte, sie zeigen "unidentifizierte Luft-Phänomene" (UAPs). 2020 richtete das Pentagon die UAP Task Force ein, um solche Sichtungen zu untersuchen. Im Juni 2021 veröffentlichte der Director of National Intelligence einen Bericht über 144 UAP-Sichtungen zwischen 2004-2021 - nur 1 konnte erklärt werden (Luftballon). Die übrigen 143 bleiben ungeklärt. In 18 Fällen berichteten die Beobachter von ungewöhnlichen Flugbewegungen.

Was andere vermuten
US-Navy-Piloten beschrieben unglaubliche Flugmanöver: Objekte, die von 24.000 Meter Höhe auf Meereshöhe in Sekunden abstiegen, ohne Bremsung oder Schockwellen. Objekte mit Geschwindigkeiten über Mach 5 ohne sichtbaren Antrieb oder Hitze-Signatur. Das "Tic Tac"-Objekt (2004) umkreiste die USS Nimitz Flugzeugträger-Gruppe und reagierte intelligent auf Piloten - als ob es ihre Absichten voraussehen konnte. Commander David Fravor (pensionierter Navy-Pilot) beschrieb das Objekt als "nicht von dieser Welt". Einige Forscher glauben, die UAPs sind außerirdische Sonden oder Raumschiffe. Alternative Theorie: Geheime US-Technologie oder chinesische/russische Hyperschall-Drohnen. Aber warum würde das Pentagon dann öffentlich zugeben, dass sie die Technologie nicht verstehen? Die Offenlegung könnte Teil einer schrittweisen "Soft Disclosure"-Strategie sein, um die Öffentlichkeit auf außerirdische Kontakte vorzubereiten. US-Kongress hielt 2022 und 2023 öffentliche Anhörungen über UAPs - das erste Mal seit 50 Jahren. Whistleblower David Grusch behauptete 2023, die US-Regierung besitze abgestürzte UFOs und "nicht-menschliche Biologika" (Alien-Körper).

Worauf sich das stützt
• 3 authentische Pentagon UFO-Videos (2017-2020): "FLIR1 (Tic Tac)", "Gimbal", "GoFast"
• 144 UAP-Sichtungen (2004-2021) - Nur 1 erklärt (Luftballon), 143 ungeklärt
• Commander David Fravor (USS Nimitz 2004) - "Tic Tac" Objekt Zeugenbericht
• Pentagon UAP Task Force (2020) - Offizielle Untersuchungsgruppe
• US Director of National Intelligence UAP Report (Juni 2021) - Offizielle Anerkennung
• US-Kongress UAP-Anhörungen (2022, 2023) - Erste öffentliche Anhörungen seit 50 Jahren''',
    position: LatLng(38.8719, -77.0563), // Pentagon, Arlington, Virginia, USA
    category: LocationCategory.ufo,
    keywords: ['Pentagon', 'UFO', 'UAP', 'Navy', 'Tic Tac', 'Offenlegung'],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/The_Pentagon_January_2008.jpg/960px-The_Pentagon_January_2008.jpg',
    ],
    videoUrls: [
      'MbSsuCIlEHY',
      'aUWBKT4lWck',
    ],
    sources: [
      'Pentagon UAP Videos (2017-2020) - "FLIR1", "Gimbal", "GoFast" - Offizielle Veröffentlichung',
      'New York Times (16. Dezember 2017) - "Glowing Auras and \'Black Money\': The Pentagon\'s Mysterious U.F.O. Program"',
      'US Director of National Intelligence UAP Report (25. Juni 2021) - 144 UAP-Sichtungen dokumentiert',
      'Commander David Fravor Interviews (2017-2020) - USS Nimitz Tic Tac UFO Zeugenbericht',
      'US-Kongress UAP-Anhörung (17. Mai 2022) - Erste öffentliche Anhörung seit 1970',
      'David Grusch Whistleblower Testimony (Juni 2023) - Behauptung über abgestürzte UFOs und Alien-Biologika',
      'Wikipedia (englisch): Pentagon UFO videos | https://en.wikipedia.org/wiki/Pentagon_UFO_videos',
    ],
    auch: [
      'ursprung|AATIP, das UFO-Programm des Pentagons',
    ],
  ),

  MaterieLocationDetail(
    name: 'D-Day Landung - Normandie',
    description:
        'Operation Overlord - Alliierte Invasion in der Normandie (6. Juni 1944) - Wendepunkt WWII',
    detailedInfo:
        '''Am 6. Juni 1944, bekannt als D-Day, landeten 156.000 alliierte Soldaten an fünf Stränden der Normandie (Codenames: Utah, Omaha, Gold, Juno, Sword). Die größte Seeinvasion der Geschichte markierte den Anfang vom Ende des Nazi-Regimes in Europa.

Was Forschung und Behörden sagen
Operation Overlord wurde von General Dwight D. Eisenhower geleitet. 5.000 Schiffe und 11.000 Flugzeuge unterstützten die Invasion. Die schwersten Kämpfe fanden am Omaha Beach statt - 2.000+ US-Soldaten starben dort. Die Alliierten täuschten die Nazis mit Operation Fortitude - eine Scheinarmee unter General Patton ließ Hitler glauben, die Invasion käme bei Calais. Bis August 1944 waren 2 Millionen alliierte Soldaten in Frankreich. Paris wurde am 25. August 1944 befreit.

Was andere vermuten
Worüber gestritten wird: 1) Stalin drängte seit 1942 auf eine Zweite Front - die Verzögerung bis 1944 ließ die Sowjetunion Millionen Verluste erleiden. War es Absicht, die UdSSR zu schwächen? 2) Omaha Beach Desaster: Viele Historiker werfen US-Kommandanten Inkompetenz vor - Soldaten wurden ohne ausreichende Vorbereitung ins Feuer geschickt. 3) Friendly Fire: Alliierte Bomber töteten Hunderte eigene Soldaten durch Fehlbombardements. 4) Gefangene erschossen: Beide Seiten erschossen Kriegsgefangene - Waffen-SS Truppen massakrierten kanadische POWs bei Ardenne Abbey. 5) Operation Fortitude war so erfolgreich, dass Hitler selbst nach D-Day noch Truppen bei Calais stationierte - ein strategisches Meisterwerk der Täuschung.

Worauf sich das stützt
• 156.000 Soldaten landeten am D-Day (73.000 US, 83.000 Briten/Kanadier)
• 4.414 alliierte Tote am D-Day (davon 2.501 US-Soldaten)
• 5.000 Schiffe + 11.000 Flugzeuge unterstützten die Invasion
• Operation Fortitude täuschte Hitler erfolgreich über Invasionsort
• Eisenhower bereitete "In case of failure"-Brief vor (falls Invasion scheiterte)
• Rommel war am D-Day in Deutschland (Geburtstag seiner Frau) - fataler Fehler''',
    position: LatLng(49.3508, -0.8818), // Omaha Beach, Normandie, Frankreich
    category: LocationCategory.wars,
    keywords: [
      'D-Day',
      'Normandie',
      'WWII',
      'Eisenhower',
      'Omaha Beach',
      'Operation Overlord'
    ],
    date: DateTime(1944, 6, 6),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a5/Into_the_Jaws_of_Death_23-0455M_edit.jpg/960px-Into_the_Jaws_of_Death_23-0455M_edit.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Normandy_Invasion%2C_June_1944_-_80-G-231250.jpg/960px-Normandy_Invasion%2C_June_1944_-_80-G-231250.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/Approaching_Omaha.jpg/960px-Approaching_Omaha.jpg',
    ],
    videoUrls: [
      'DQtpWcWc21A',
      '-iD1FdD2ePA',
    ],
    sources: [
      'National D-Day Memorial Foundation Archives',
      'Dwight D. Eisenhower: "In case of failure" Brief (5. Juni 1944) - nie verschickt',
      'Stephen E. Ambrose: "D-Day June 6, 1944: The Climactic Battle of World War II" (1994)',
      'Cornelius Ryan: "The Longest Day" (1959) - Klassisches D-Day Werk',
      'US Army Center of Military History: "Omaha Beachhead" (1945)',
      'Operation Fortitude Declassified Documents (1970er) - MI5/MI6 Archives',
      'Wikipedia: Operation Overlord | https://de.wikipedia.org/wiki/Operation_Overlord',
    ],
  ),

  MaterieLocationDetail(
    name: 'Kalter Krieg Beginn - Berlin',
    verbindungen: [
      KartenVerbindung(
        'Kubakrise - Raketenstellungen bei San Cristóbal',
        'Die Krisen um Berlin und Kuba waren die gefährlichsten des Kalten Krieges.',
        '1962',
        'Wikipedia: Kubakrise | https://de.wikipedia.org/wiki/Kubakrise',
      ),
    ],
    description:
        'Eiserner Vorhang fällt (1947) - USA vs UdSSR, Nukleares Wettrüsten, Spionage-Ära beginnt',
    detailedInfo:
        '''1947 begann offiziell der Kalte Krieg - ein ideologischer, politischer und militärischer Konflikt zwischen den USA (Kapitalismus) und der UdSSR (Kommunismus), der bis 1991 andauerte. Der Begriff "Eiserner Vorhang" wurde von Winston Churchill geprägt.

Was Forschung und Behörden sagen
Nach WWII spaltete sich Europa: Westeuropa (US-unterstützt) vs. Osteuropa (Sowjet-kontrolliert). Die Truman-Doktrin (1947) versprach Unterstützung gegen kommunistische Expansion. Der Marshall-Plan (1948) finanzierte den Wiederaufbau Westeuropas. Berlin wurde zum Symbol des Kalten Krieges - eine geteilte Stadt in einem geteilten Land. NATO (1949) und Warschauer Pakt (1955) bildeten militärische Blöcke. Das nukleare Wettrüsten begann: USA testete Atombombe 1945, UdSSR 1949. Der Kalte Krieg führte zu Stellvertreterkriegen (Korea, Vietnam, Afghanistan).

Was andere vermuten
1) Operation Gladio: NATO organisierte geheime "Stay-Behind"-Armeen in Europa, die bereit waren, bei sowjetischer Invasion Guerilla-Krieg zu führen. Einige wurden in Terror-Anschläge verwickelt (Italien Bombenanschläge 1960-80er). 2) MKUltra (1953-1973): CIA-Programm zur Gedankenkontrolle - Experimente mit LSD, Folter, Hypnose an unwissenden Zivilisten. 3) Operation Mockingbird: CIA infiltrierte westliche Medien und kontrollierte Nachrichten. 4) Nuklearer Beinahe-Krieg: Mehrmals stand die Welt am Rand eines Atomkriegs (Kuba-Krise 1962, Able Archer 1983, Stanislaw Petrow 1983). 5) Beide Seiten führten unethische Experimente: USA (Plutonium-Injektionen), UdSSR (Biowaffen-Tests). 6) Der Kalte Krieg kostete Millionen Leben in Stellvertreterkriegen - aber verhinderte möglicherweise WWIII.

Worauf sich das stützt
• Churchill "Iron Curtain" Speech (5. März 1946) - Fulton, Missouri
• Truman Doktrin (12. März 1947) - Eindämmung des Kommunismus
• Marshall Plan (1948-1952) - 13 Milliarden Dollar für Westeuropa
• Operation Gladio Declassified (1990) - NATO Stay-Behind-Armeen
• MKUltra Declassified (1977) - CIA Gedankenkontroll-Experimente
• Stanislaw Petrow erkannte am 26. September 1983 einen Raketenalarm als Fehlalarm''',
    position: LatLng(
        52.5200, 13.4050), // Berlin, Deutschland - Symbol des Kalten Krieges
    category: LocationCategory.deepState,
    keywords: [
      'Kalter Krieg',
      'USA',
      'UdSSR',
      'NATO',
      'Berlin',
      'MKUltra',
      'Gladio'
    ],
    date: DateTime(1947, 3, 12),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/C-54_landing_at_Tempelhof.jpg/960px-C-54_landing_at_Tempelhof.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/C-54_dropping_candy_during_Berlin_Airlift_c1949.jpg/960px-C-54_dropping_candy_during_Berlin_Airlift_c1949.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Berlin_-_Checkpoint_Charlie_1963.jpg/960px-Berlin_-_Checkpoint_Charlie_1963.jpg',
    ],
    videoUrls: [
      'K13VIztQN9c',
      'Z1xiVk6wAps',
    ],
    sources: [
      'Winston Churchill: "Iron Curtain Speech" (5. März 1946) - Westminster College, Fulton',
      'Truman Doctrine Speech (12. März 1947) - US Congress Address',
      'Operation Gladio Declassified Documents (1990) - Italian Senate Investigation',
      'John Marks: "The Search for the Manchurian Candidate: CIA and Mind Control" (1979) - MKUltra',
      'Tim Weiner: "Legacy of Ashes: The History of the CIA" (2007)',
      'Stanislaw Petrov Interview (2010) - Mann, der Atomkrieg verhinderte',
      'Wikipedia: Kalter Krieg | https://de.wikipedia.org/wiki/Kalter_Krieg',
    ],
    akten: [
      'massenlenkung_mkultra',
    ],
  ),

  MaterieLocationDetail(
    name: 'Berliner Mauerfall',
    verbindungen: [
      KartenVerbindung(
        'Reichstagsbrand - Berlin 1933',
        'Das Reichstagsgebäude stand direkt an der Mauer, nach 1990 zog der Bundestag ein.',
        '1999',
        'Wikipedia: Reichstagsbrand | https://de.wikipedia.org/wiki/Reichstagsbrand',
      ),
      KartenVerbindung(
        'Platz des Himmlischen Friedens - 1989',
        'Im selben Jahr endeten in Europa die Diktaturen des Ostblocks friedlich, in China nicht.',
        '1989',
        'Wikipedia: Tian’anmen-Massaker | https://de.wikipedia.org/wiki/Tian%E2%80%99anmen-Massaker',
      ),
    ],
    description:
        'Fall der Berliner Mauer (9. November 1989) - Ende des Kalten Krieges, Deutsche Wiedervereinigung',
    detailedInfo:
        '''Am 9. November 1989 fiel die Berliner Mauer nach 28 Jahren Teilung. Eine missverständliche Pressekonferenz führte dazu, dass Tausende Ost-Berliner die Grenzübergänge stürmten. Das Ereignis markierte das Ende des Kalten Krieges und führte zur Wiedervereinigung Deutschlands 1990.

Was Forschung und Behörden sagen
Die Berliner Mauer wurde 1961 errichtet, um die Flucht von DDR-Bürgern in den Westen zu stoppen. 1989 schwächte sich die Sowjetunion unter Gorbatschow (Glasnost & Perestroika). Massenproteste in der DDR ("Wir sind das Volk!") führten zu politischem Druck. Am 9. November 1989 um 18:53 Uhr verkündete SED-Funktionär Günter Schabowski versehentlich, dass Reisebeschränkungen "sofort, unverzüglich" aufgehoben seien - eigentlich sollte es erst am nächsten Tag in Kraft treten. Tausende stürmten die Grenzübergänge. Grenzschützer gaben nach und öffneten die Tore. Menschen feierten auf der Mauer. Deutschland wurde am 3. Oktober 1990 wiedervereinigt.

Was andere vermuten
1) Schabowskis "Fehler" war möglicherweise kein Zufall - einige vermuten, er tat es absichtlich, um eine friedliche Revolution zu ermöglichen. 2) Manche sehen den Westen am Werk: Reagan und Thatcher setzten die UdSSR wirtschaftlich und mit dem Wettrüsten unter Druck. 3) 140+ Menschen starben beim Fluchtversuch über die Mauer (1961-1989) - die DDR verschwieg viele dieser Todesfälle. 4) Stasi-Akten: Rund 111 Kilometer Akten zeigen, wie dicht die Überwachung war. 5) Die Wiedervereinigung kostete über 2 Billionen Euro - viele Ost-Deutsche fühlen sich bis heute benachteiligt ("Ostalgie"). 6) Steuerung: Manche behaupten, der Mauerfall sei gesteuert worden. Einen Nachweis dafür hat niemand vorgelegt.

Worauf sich das stützt
• Günter Schabowski Pressekonferenz (9. November 1989, 18:53 Uhr) - Live im Fernsehen
• 140+ dokumentierte Todesfälle an der Berliner Mauer (1961-1989)
• Rund 111 Kilometer Stasi-Akten, heute im Bundesarchiv
• "Wir sind das Volk!"-Demonstrationen (Leipzig, Oktober 1989) - 70.000+ Menschen
• Wiedervereinigung am 3. Oktober 1990 - Deutschland wieder vereint
• Kosten der Wiedervereinigung: über 2 Billionen Euro (1990-2020)''',
    position: LatLng(52.5163, 13.3777), // Brandenburger Tor, Berlin
    category: LocationCategory.geopolitics,
    keywords: [
      'Berlin',
      'Mauerfall',
      'DDR',
      'Wiedervereinigung',
      'Kalter Krieg',
      'Stasi'
    ],
    date: DateTime(1989, 11, 9),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1c/West_and_East_Germans_at_the_Brandenburg_Gate_in_1989.jpg/960px-West_and_East_Germans_at_the_Brandenburg_Gate_in_1989.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/62/Berlin_1989%2C_Fall_der_Mauer%2C_Chute_du_mur_18.jpg/960px-Berlin_1989%2C_Fall_der_Mauer%2C_Chute_du_mur_18.jpg',
    ],
    videoUrls: [
      'RQgSE1ymHgw',
    ],
    sources: [
      'Günter Schabowski Pressekonferenz Video (9. November 1989) - ARD/ZDF Archive',
      'Stasi Records Archive - 6 Millionen Akten (Bundesbeauftragte für Stasi-Unterlagen)',
      'Frederick Taylor: "The Berlin Wall: A World Divided, 1961-1989" (2006)',
      'Mary Elise Sarotte: "The Collapse: The Accidental Opening of the Berlin Wall" (2014)',
      'Berliner Mauer Memorial Site Documentation - 140+ dokumentierte Todesfälle',
      'Wiedervereinigungsvertrag (3. Oktober 1990) - Bundesgesetzblatt',
      'Wikipedia: Berliner Mauer | https://de.wikipedia.org/wiki/Berliner_Mauer',
    ],
    akten: [
      'deutschland_stasi',
      'deutschland_zwei_plus_vier',
      'deutschland_treuhand',
    ],
  ),

  MaterieLocationDetail(
    name: 'Sputnik 1 Start - Weltraumrennen',
    description:
        'Erster künstlicher Satellit (4. Oktober 1957) - Sowjetischer Triumph, USA "Sputnik-Schock", Raumfahrtzeitalter beginnt',
    detailedInfo:
        '''Am 4. Oktober 1957 startete die Sowjetunion Sputnik 1, den ersten künstlichen Satelliten der Menschheit. Der 58 cm große Kugel-Satellit sendete 21 Tage lang Piep-Signale und löste in den USA den "Sputnik-Schock" aus - eine Kombination aus Angst und Demütigung.

Was Forschung und Behörden sagen
Sputnik 1 wog 83,6 kg und umkreiste die Erde in 96 Minuten. Der Start markierte den Beginn des Weltraumrennens zwischen USA und UdSSR. Die USA reagierten mit der Gründung der NASA (1958) und dem Apollo-Programm. Der Sputnik-Schock führte zu massiven Investitionen in Wissenschaft und Bildung (National Defense Education Act 1958). Die UdSSR war der USA technologisch voraus: Sputnik 2 (1957) trug Hündin Laika ins All, Juri Gagarin (1961) war der erste Mensch im All.

Was andere vermuten
1) Nazi-Technologie: Beide Supermächte nutzten deutsche V-2 Raketentechnologie und deutsche Wissenschaftler (Operation Paperclip USA, Operation Osoaviakhim UdSSR). Wernher von Braun (ehemaliger Nazi-SS-Offizier) entwickelte US-Raketen. 2) Sputnik war ein psychologischer Schock: USA glaubten, technologisch überlegen zu sein - Sputnik zerstörte diese Illusion. 3) Militärische Implikationen: Wenn die UdSSR einen Satelliten starten kann, kann sie auch nukleare Interkontinentalraketen (ICBMs) abfeuern. 4) US-Geheimprojekte: USA arbeiteten ebenfalls an Satelliten (Project Vanguard), aber Sputnik kam zuerst. 5) Hündin Laika (Sputnik 2) starb qualvoll im All - die Sowjets versteckten dies jahrzehntelang. 6) Das Weltraumrennen kostete Milliarden und war primär ein Propaganda-Krieg.

Worauf sich das stützt
• Sputnik 1 Launch (4. Oktober 1957, 19:28 UTC) - Baikonur Kosmodrom
• 83,6 kg Gewicht, 58 cm Durchmesser, 96 Minuten Umlaufbahn
• "Beep-Beep"-Signal weltweit empfangbar (20,005 MHz & 40,002 MHz)
• Operation Paperclip (USA) & Operation Osoaviakhim (UdSSR) - Rekrutierung deutscher Wissenschaftler
• NASA Gründung (29. Juli 1958) - Direkte Reaktion auf Sputnik
• Laika (Hündin) starb nach 5-7 Stunden in Sputnik 2 (3. November 1957) - Hitzekollaps''',
    position: LatLng(45.9644, 63.3050), // Baikonur Kosmodrom, Kasachstan
    category: LocationCategory.technology,
    keywords: [
      'Sputnik',
      'Weltraumrennen',
      'UdSSR',
      'NASA',
      'Kalter Krieg',
      'Raumfahrt'
    ],
    date: DateTime(1957, 10, 4),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/%D0%9F%D0%B5%D1%80%D0%B2%D1%8B%D0%B9_%D0%B2_%D0%BC%D0%B8%D1%80%D0%B5_%D0%B8%D1%81%D0%BA%D1%83%D1%81%D1%81%D1%82%D0%B2%D0%B5%D0%BD%D0%BD%D1%8B%D0%B9_%D1%81%D0%BF%D1%83%D1%82%D0%BD%D0%B8%D0%BA_%D0%97%D0%B5%D0%BC%D0%BB%D0%B8.jpg/960px-%D0%9F%D0%B5%D1%80%D0%B2%D1%8B%D0%B9_%D0%B2_%D0%BC%D0%B8%D1%80%D0%B5_%D0%B8%D1%81%D0%BA%D1%83%D1%81%D1%81%D1%82%D0%B2%D0%B5%D0%BD%D0%BD%D1%8B%D0%B9_%D1%81%D0%BF%D1%83%D1%82%D0%BD%D0%B8%D0%BA_%D0%97%D0%B5%D0%BC%D0%BB%D0%B8.jpg',
    ],
    videoUrls: [
      'zAQVcHSisUI',
    ],
    sources: [
      'Sputnik 1 Launch Report (4. Oktober 1957) - Soviet Space Program Archives',
      'NASA Historical Data Book Vol. 1 (1958-1968) - Sputnik Response',
      'Operation Paperclip Declassified Documents (1990er) - US Army Intelligence',
      'Asif Siddiqi: "Sputnik and the Soviet Space Challenge" (2000)',
      'Laika Death Report (2002) - Russian Academy of Sciences (admitted 45 years later)',
      'National Defense Education Act (1958) - US Response to Sputnik Crisis',
      'Wikipedia: Sputnik 1 | https://de.wikipedia.org/wiki/Sputnik_1',
    ],
  ),

  MaterieLocationDetail(
    name: 'Apollo 11 Mondlandung',
    description:
        'Erste bemannte Mondlandung (20. Juli 1969) - Neil Armstrong "Ein kleiner Schritt" - Triumph oder Hollywood?',
    detailedInfo:
        '''Am 20. Juli 1969 landete Apollo 11 auf dem Mond. Neil Armstrong betrat als erster Mensch die Mondoberfläche mit den Worten: "That's one small step for man, one giant leap for mankind." 600 Millionen Menschen sahen live zu - manche glauben bis heute, die Landung sei in Hollywood gefälscht worden.

Was Forschung und Behörden sagen
Apollo 11 startete am 16. Juli 1969 mit Neil Armstrong, Buzz Aldrin und Michael Collins. Die Mondlandefähre "Eagle" landete am 20. Juli 1969 um 20:17 UTC im Mare Tranquillitatis (Meer der Ruhe). Armstrong stieg um 02:56 UTC (21. Juli) aus - sein berühmter Satz wurde live übertragen. Die Astronauten sammelten 21,5 kg Mondgestein, pflanzten die US-Flagge und führten Experimente durch. Insgesamt gab es 6 erfolgreiche Mondlandungen (Apollo 11, 12, 14, 15, 16, 17) mit 12 Menschen auf dem Mond (alle US-Astronauten). Das ganze Apollo-Programm kostete rund 25 Milliarden Dollar, das wären heute weit über 150 Milliarden.

Was andere vermuten
Die Mondlandung wird bis heute angezweifelt: 1) Fehlende Sterne: Fotos zeigen keinen Sternenhimmel - Erklärung: Kamera-Belichtung war auf hellen Vordergrund eingestellt. 2) Wehende Flagge: US-Flagge scheint im Wind zu wehen (aber es gibt keinen Wind auf dem Mond) - Erklärung: Horizontale Stange hielt Flagge ausgestreckt, Bewegung durch Berührung. 3) Kein Krater unter der Landefähre. Erklärung: Die Düse verteilt Schub, Mondoberfläche ist hart. 4) Van-Allen-Gürtel: Tödliche Strahlung sollte Astronauten getötet haben - Erklärung: Schneller Durchflug minimierte Belastung. 5) Stanley Kubrick Theorie: Der Regisseur von "2001: Odyssee im Weltraum" (1968) soll NASA-Studios gefilmt haben, dafür gibt es keinen Hinweis. 6) Die UdSSR hat die Landung nie bestritten, obwohl sie den größten Grund gehabt hätte, einen Schwindel aufzudecken. 7) Reflexionen in Visieren: Analysiert, um Hinweise auf Studioaufnahmen zu finden. Die meisten Wissenschaftler sind sich einig: Die Landung war echt.

Worauf sich das stützt
• 600 Millionen TV-Zuschauer live (20./21. Juli 1969)
• 382 kg Mondgestein von 6 Missionen (Apollo 11-17) - weltweit analysiert
• Retroreflektoren auf dem Mond - Laser-Entfernungsmessung funktioniert heute noch
• Lunar Reconnaissance Orbiter (2009) fotografierte Apollo-Landestellen - Fußspuren sichtbar
• 400.000 NASA-Mitarbeiter arbeiteten am Apollo-Programm - keine Whistleblower
• MythBusters Episode (2008) prüfte die bekannten Einwände im Versuch nach''',
    position: LatLng(0.6734,
        23.4731), // Mare Tranquillitatis, Mond (Koordinaten relativ zur Erde)
    category: LocationCategory.technology,
    keywords: [
      'Mondlandung',
      'Apollo 11',
      'Neil Armstrong',
      'NASA',
      'Verschwörung',
      'Weltraum'
    ],
    date: DateTime(1969, 7, 20),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/A_Man_on_the_Moon%2C_AS11-40-5903_%28cropped%29.jpg/960px-A_Man_on_the_Moon%2C_AS11-40-5903_%28cropped%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Apollo_11_Launch_-_GPN-2000-000630.jpg/960px-Apollo_11_Launch_-_GPN-2000-000630.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Buzz_salutes_the_U.S._Flag.jpg/960px-Buzz_salutes_the_U.S._Flag.jpg',
    ],
    videoUrls: [
      'yixanGOSNFw',
      'ux1f-vacv3o',
    ],
    sources: [
      'NASA Apollo 11 Mission Report (1969) - Official Documentation',
      'Apollo Lunar Surface Journal - Vollständige Transkripte & Fotos',
      'Lunar Reconnaissance Orbiter Photos (2009) - Apollo-Landestellen fotografiert',
      'Bill Kaysing: "We Never Went to the Moon" (1974), das erste Buch dazu',
      'MythBusters Episode 104 (2008) - "NASA Moon Landing Hoax"',
      'Ralph René: "NASA Mooned America!" (1992)',
      'Wikipedia: Apollo 11 | https://de.wikipedia.org/wiki/Apollo_11',
    ],
  ),

  MaterieLocationDetail(
    name: 'COVID-19 Pandemie - Wuhan',
    description:
        'Globale Coronavirus-Pandemie beginnt (Dezember 2019) - Millionen Tote, Lockdowns, Impfung, Labor-Ursprung?',
    detailedInfo:
        '''Im Dezember 2019 traten in Wuhan, China, erste Fälle einer mysteriösen Lungenkrankheit auf. Das neuartige Coronavirus SARS-CoV-2 verbreitete sich weltweit und wurde zur größten Pandemie seit der Spanischen Grippe (1918). COVID-19 tötete über 7 Millionen Menschen (offiziell) und veränderte die Welt für immer.

Was Forschung und Behörden sagen
COVID-19 wurde erstmals am 31. Dezember 2019 von China an die WHO gemeldet. Ursprung: Huanan Seafood Market in Wuhan - möglicherweise Übertragung von Tier (Fledermaus/Schuppentier) auf Mensch. Die WHO erklärte am 11. März 2020 eine Pandemie. Lockdowns, Maskenpflicht und Impfkampagnen wurden weltweit eingeführt. Impfstoffe (Pfizer/BioNTech, Moderna, AstraZeneca) wurden in Rekordzeit entwickelt. Über 13 Milliarden Impfdosen verabreicht (bis 2024). Die Pandemie endete offiziell am 5. Mai 2023 (WHO).

Was andere vermuten
Mehrere Theorien: 1) Wuhan Labor-Ursprung: Das Wuhan Institute of Virology liegt nur 13 km vom Huanan Market entfernt. Das Labor forschte an Coronavirus-Modifikationen ("Gain-of-Function"). Ein Laborunfall könnte das Virus freigesetzt haben. 2) Fördergeld der US-Gesundheitsbehörde NIH floss über die Organisation EcoHealth Alliance auch nach Wuhan. Ob die Versuche dort als "Gain-of-Function" gelten, darüber stritten Anthony Fauci und Senatoren öffentlich. 3) China vertuschte den Ausbruch: Frühe Warnung von Dr. Li Wenliang (starb an COVID-19) wurde unterdrückt. Kritiker warfen der WHO vor, China zu wenig gedrängt zu haben. 4) Event 201 (Oktober 2019): Bill Gates & Johns Hopkins simulierten eine Coronavirus-Pandemie nur 2 Monate vor COVID-19 - Zufall? 5) Seltene Nebenwirkungen der Impfstoffe wie Herzmuskelentzündungen und Thrombosen wurden nach Ansicht vieler Betroffener zu spät offen angesprochen. 6) Lockdown-Kritik: Manche Studien fanden nur eine kleine Wirkung der Lockdowns, andere eine deutliche. Die Schäden für Wirtschaft, Kinder und Einsame waren groß. 7) Great Reset: Manche glauben, COVID-19 sei genutzt worden, um Kontrolle über Bevölkerung zu erlangen (Impfpässe, Überwachung).

Worauf sich das stützt
• 7+ Millionen offizielle COVID-19 Todesfälle weltweit (WHO) - tatsächliche Zahl vermutlich 15-20 Millionen
• Wuhan Institute of Virology 13 km vom Huanan Market entfernt - Gain-of-Function-Forschung
• Über 3.000 Seiten E-Mails von Anthony Fauci, 2021 freigegeben
• Event 201 Simulation (18. Oktober 2019) - Bill Gates, Johns Hopkins, WEF
• Dr. Li Wenliang starb an COVID-19 (7. Februar 2020) - nach Versuchen, Warnung auszusprechen
• US Energy Department Report (2023): "Lab-Ursprung wahrscheinlich" (niedrige Konfidenz)''',
    position: LatLng(30.5728, 114.3055), // Wuhan, China
    category: LocationCategory.biotech,
    keywords: [
      'COVID-19',
      'Pandemie',
      'Wuhan',
      'Labor',
      'Impfung',
      'Lockdown',
      'WHO'
    ],
    date: DateTime(2019, 12, 31),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Huanan_Seafood_Wholesale_Market.png/960px-Huanan_Seafood_Wholesale_Market.png',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c9/Policemen_wearing_masks_patrolling_Wuhan_Tianhe_Airport_during_Wuhan_coronavirus_outbreak.jpg/960px-Policemen_wearing_masks_patrolling_Wuhan_Tianhe_Airport_during_Wuhan_coronavirus_outbreak.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Novel_Coronavirus_SARS-CoV-2.jpg/960px-Novel_Coronavirus_SARS-CoV-2.jpg',
    ],
    videoUrls: [
      'c9LdhHJcfjg',
      'UmjXevlRg6g',
    ],
    sources: [
      'WHO COVID-19 Timeline (2019-2023) - Official Chronology',
      'Wuhan Institute of Virology Research Papers (2015-2019) - Gain-of-Function Studies',
      'Anthony Fauci E-Mails (June 2021 FOIA Release) - 3.200+ Seiten',
      'Event 201 Pandemic Exercise (18. Oktober 2019) - Johns Hopkins & Bill Gates Foundation',
      'US Energy Department Report (Februar 2023) - "Lab Origin Most Likely"',
      'Lancet Commission Report (2022) - "Lab Origin cannot be ruled out"',
      'Wikipedia: COVID-19-Pandemie | https://de.wikipedia.org/wiki/COVID-19-Pandemie',
    ],
    akten: [
      'akten_schrank_rki',
    ],
  ),

  MaterieLocationDetail(
    name: 'Malaysia Airlines MH370 verschwindet',
    description:
        'Boeing 777 verschwindet spurlos (8. März 2014) - 239 Menschen an Bord, größtes Luftfahrt-Mysterium',
    detailedInfo:
        '''Am 8. März 2014 verschwand Malaysia Airlines Flug MH370 mit 239 Menschen an Bord auf dem Weg von Kuala Lumpur nach Peking. Das Flugzeug änderte seinen Kurs, schaltete Transponder ab und flog 7+ Stunden in die falsche Richtung. Trotz der größten Such-Operation der Luftfahrtgeschichte (160 Millionen Dollar) wurde das Wrack nie gefunden - nur 33 Trümmerteile an Stränden.

Was Forschung und Behörden sagen
MH370 startete um 00:41 Uhr. Um 01:21 Uhr schaltete sich der Transponder ab. Das Flugzeug änderte seinen Kurs und flog zurück über Malaysia, dann Richtung Süden über den Indischen Ozean. Um 08:19 Uhr brach der Kontakt ab - vermutlich Treibstoffmangel. Der Abschlussbericht von 2018 nennt keine Ursache. Er schließt nicht aus, dass jemand die Maschine absichtlich umlenkte. Suchgebiet: 120.000 km² im südlichen Indischen Ozean. 2018 wurde die Suche eingestellt, 2025 und 2026 suchte die Firma Ocean Infinity noch einmal, wieder ohne Erfolg.

Was andere vermuten
Dutzende Theorien: 1) Der Kapitän: Auf seinem Flugsimulator zu Hause fand sich eine gelöschte Route in den südlichen Indischen Ozean. Der Bericht sieht darin keinen Nachweis gegen ihn. 2) Entführung & Diego Garcia: US-Militärbasis Diego Garcia liegt auf der Flugroute - wurde das Flugzeug dorthin umgeleitet? Passagier-Handys klingelten noch Stunden später. 3) Cyber-Hijacking: Fernsteuerung des Flugzeugs durch Hacker. 4) Lithium-Batterie-Feuer: 200 kg Lithium-Batterien an Bord - Feuer könnte Systeme zerstört haben. 5) Chinesische Geheimnisse: 20 chinesische Mitarbeiter von Freescale Semiconductor an Bord - besaßen sie militärische Technologie? 6) Versicherungsbetrug: Malaysia Airlines war in finanziellen Schwierigkeiten. 7) Abschuss: Eine Militärübung soll schiefgegangen sein. 8) Bermuda-Dreieck des Indischen Ozeans: Paranormale Theorien.

Worauf sich das stützt
• 239 Menschen an Bord (227 Passagiere + 12 Crew) - alle vermutlich tot
• Transponder schaltete um 01:21 Uhr ab (absichtlich?)
• Letzter Radarkontakt: 02:22 Uhr (malaysisches Militärradar)
• Inmarsat Satellitendaten: Flugzeug flog 7+ Stunden nach Transponder-Abschaltung
• 33 Trümmerteile gefunden (2015-2017) an Stränden (La Réunion, Mauritius, Südafrika)
• Kapitän Zaharie Flugsimulator-Daten: Route zum südlichen Indischen Ozean simuliert''',
    position:
        LatLng(-38.0, 88.0), // Geschätzter Absturzort südlicher Indischer Ozean
    category: LocationCategory.disasters,
    keywords: [
      'MH370',
      'Malaysia Airlines',
      'Verschwinden',
      'Mysterium',
      'Flugzeug',
      'Diego Garcia'
    ],
    date: DateTime(2014, 3, 8),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/9M-MRO_Boeing_777_Malaysia_Airlines_October_2013.jpg/960px-9M-MRO_Boeing_777_Malaysia_Airlines_October_2013.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/Messages_of_Hope_and_Pray_for_MH370.jpg/960px-Messages_of_Hope_and_Pray_for_MH370.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/Ocean_Shield_deploys_the_Bluefin_21_underwater_vehicle.jpg/960px-Ocean_Shield_deploys_the_Bluefin_21_underwater_vehicle.jpg',
    ],
    videoUrls: [
      'txcxmw1OjkE',
    ],
    sources: [
      'Malaysian ICAO Annex 13 Safety Investigation Report (2018) - 822 Seiten',
      'Inmarsat Satellite Data Analysis (2014), Hinweis auf die südliche Route',
      'Kapitän Zaharie Flugsimulator-Daten (FBI wiederhergestellt, 2016)',
      'Australian Transport Safety Bureau (ATSB) Final Report (2017)',
      'Jeff Wise: "The Plane That Wasn\'t There" (2015) - Alternative Theorien',
      '33 Trümmerteile (2015-2017) - Gefunden an Stränden Indischer Ozean',
      'Wikipedia: Malaysia-Airlines-Flug 370 | https://de.wikipedia.org/wiki/Malaysia-Airlines-Flug_370',
    ],
  ),

  MaterieLocationDetail(
    name: 'Edward Snowden NSA-Leaks',
    videoUrls: [
      'Yi7LcBC1rd0',
    ],
    description:
        'Whistleblower enthüllt globale Massenüberwachung (Juni 2013) - PRISM, XKeyscore, NSA spioniert Welt aus',
    detailedInfo:
        '''Im Juni 2013 enthüllte Edward Snowden, ein ehemaliger CIA- und NSA-Mitarbeiter, eines der größten Überwachungs-Programme der Geschichte. Die NSA spionierte Millionen Menschen weltweit aus - Telefonate, E-Mails, Internet-Aktivitäten. Snowden floh nach Hongkong, dann Russland, wo er bis heute lebt.

Was Forschung und Behörden sagen
Snowden kopierte nach US-Angaben bis zu 1,7 Millionen geheime Dokumente und gab einen Teil an Journalisten. Veröffentlicht wurden sie über (Glenn Greenwald, Laura Poitras, The Guardian, Washington Post). Die Leaks enthüllten Programme wie PRISM (Überwachung von Google, Facebook, Microsoft, Apple), XKeyscore (globale Internetüberwachung), Tempora (britisches GCHQ-Programm). Die US-Regierung klagte Snowden wegen Spionage an (Espionage Act 1917). Snowden wird als Verräter betrachtet, der nationale Sicherheit gefährdete.

Was andere vermuten
Snowden sieht sich als Whistleblower, nicht Verräter: 1) Massenüberwachung ist verfassungswidrig: 4. Amendment (Schutz vor unrechtmäßiger Durchsuchung) wird verletzt. 2) NSA spionierte ALLE aus: Nicht nur Terroristen, sondern Millionen unschuldiger Bürger, ausländische Regierungen (Merkel-Handy), UN, EU. 3) Tech-Firmen kooperierten: Google, Facebook, Microsoft gaben NSA Zugang zu Nutzerdaten. 4) "Five Eyes"-Allianz: USA, UK, Kanada, Australien, Neuseeland tauschen Daten aus, umgehen nationale Gesetze. 5) Snowden opferte seine Karriere und Leben: Er verdiente 200.000 Dollar/Jahr, verlor alles. 6) Russland als Zuflucht: Snowden wollte nach Ecuador/Lateinamerika, aber USA stornierte seinen Pass - er steckte am Moskauer Flughafen fest. 7) Obama versprach Transparenz, baute aber Überwachungsstaat aus.

Worauf sich das stützt
• Bis zu 1,7 Millionen kopierte Dokumente nach US-Angaben (Juni 2013)
• PRISM-Programm enthüllt: Überwachung von 9 Tech-Firmen (Google, Facebook, Apple, etc.)
• XKeyscore: NSA kann fast alles sehen, was ein Nutzer im Internet tut
• Angela Merkel Handy abgehört (2013) - diplomatische Krise
• Snowden lebt in Moskau seit 2013 - seit 2022 ist er russischer Staatsbürger
• Pulitzer-Preis für Public Service (2014) - The Guardian & Washington Post für Snowden-Berichterstattung''',
    position:
        LatLng(22.3193, 114.1694), // Hongkong - Snowdens erste Fluchtstation
    category: LocationCategory.surveillance,
    keywords: [
      'Snowden',
      'NSA',
      'Überwachung',
      'PRISM',
      'Whistleblower',
      'Spionage'
    ],
    date: DateTime(2013, 6, 6),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3f/Edward_Snowden_2013-10-9_%281%29_%28cropped%29.jpg/960px-Edward_Snowden_2013-10-9_%281%29_%28cropped%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/61/Is_Snowden_a_Hero%3F_SnowdenHK_%E9%A6%99%E6%B8%AF%E8%81%B2%E6%8F%B4%E6%96%AF%E8%AB%BE%E7%99%BB%E9%81%8A%E8%A1%8C_Hong_Kong_Rally_to_Support_Snowden_SML.20130615.7D.42298.jpg/960px-Is_Snowden_a_Hero%3F_SnowdenHK_%E9%A6%99%E6%B8%AF%E8%81%B2%E6%8F%B4%E6%96%AF%E8%AB%BE%E7%99%BB%E9%81%8A%E8%A1%8C_Hong_Kong_Rally_to_Support_Snowden_SML.20130615.7D.42298.jpg',
    ],
    sources: [
      'The Guardian: "NSA Files Decoded" (2013) - Vollständige Snowden-Leaks Dokumentation',
      'Glenn Greenwald: "No Place to Hide" (2014) - 259 Seiten über Snowden-Enthüllungen',
      'Laura Poitras Documentary: "Citizenfour" (2014) - Oscar-Gewinner',
      'PRISM Presentation Slides (June 2013) - NSA Top Secret Documents',
      'Edward Snowden: "Permanent Record" (2019) - Autobiographie',
      'US Espionage Act Charges (June 2013) - Department of Justice',
      'Wikipedia: Edward Snowden | https://de.wikipedia.org/wiki/Edward_Snowden',
    ],
    akten: [
      'deutschland_nsa_ausschuss',
    ],
  ),

  MaterieLocationDetail(
    name: 'Jeffrey Epstein Tod - New York',
    description:
        'Milliardär stirbt in Gefängnis (10. August 2019) - Selbstmord oder Mord? Mächtiges Netzwerk, Missbrauch, Vertuschung',
    detailedInfo:
        '''Am 10. August 2019 wurde Jeffrey Epstein, ein verurteilter Sexualstraftäter und Finanzier mit vielen mächtigen Bekannten, tot in seiner Gefängniszelle gefunden. Offizielle Todesursache: Selbstmord durch Erhängen. Aber zahlreiche Ungereimtheiten führten zu einem der bekanntesten Zweifel unserer Zeit: "Epstein didn't kill himself."

Was Forschung und Behörden sagen
Epstein wurde am 6. Juli 2019 wegen Sexhandels mit Minderjährigen verhaftet. Er sass in Metropolitan Correctional Center (MCC) in Manhattan. Am 10. August 2019 um 06:30 Uhr wurde er tot aufgefunden. Todesursache: Selbstmord durch Erhängen (laut Gerichtsmediziner). Laut Anklage missbrauchte er über Jahre Dutzende minderjährige Mädchen. Epstein kannte viele bekannte Menschen aus Politik, Wirtschaft und Adel. Eine Bekanntschaft allein sagt nichts darüber, wer von den Taten wusste.

Was andere vermuten
"Epstein hat sich nicht umgebracht"
Ungereimtheiten und Verdachtsmomente: 1) Kameras fielen aus: Zwei Kameras in der Nähe der Zelle zeichneten nicht auf. 2) Wachen schliefen: Zwei Wachleute sollten Epstein alle 30 Minuten kontrollieren - sie schliefen zeitweise, surften im Internet und fälschten die Einträge. 3) Verletzungen untypisch für Erhängen: Dr. Michael Baden (forensischer Pathologe) sagte, die Brüche an Zungenbein und Kehlkopf passten eher zu Erwürgen als zu Erhängen. Die Gerichtsmedizin blieb bei Suizid. 4) Vorheriger "Suizidversuch": Am 23. Juli 2019 wurde Epstein bewusstlos gefunden - war es ein Angriff? 5) Zellengenosse entfernt: Epstein war allein, obwohl ein zweiter Häftling in der Zelle sein sollte. 6) Mächtiges Netzwerk: Viele vermuten, er habe zu viel über andere gewusst. Sein Tod verhinderte einen Prozess. 7) Ghislaine Maxwell (Epsteins Komplizin) wurde 2020 verhaftet und 2021 schuldig gesprochen. 8) Epsteins Testamentsvollstreckung: Zwei Tage vor seinem Tod unterschrieb er ein Testament über rund 577 Millionen Dollar.

Worauf sich das stützt
• Jeffrey Epstein tot am 10. August 2019, 06:30 Uhr (MCC Manhattan)
• Offizielle Todesursache: Selbstmord durch Erhängen (Gerichtsmediziner Dr. Sampson)
• Dr. Michael Baden (unabhängiger Pathologe): "Verletzungen deuten auf Strangulation"
• Zwei Kameras in der Nähe der Zelle zeichneten nicht auf
• Zwei Wachleute gaben zu, Einträge gefälscht zu haben
• Der Bericht der Aufsicht des Justizministeriums (2023) nennt schwere Fehler im Gefängnis, aber keinen Hinweis auf Mord
• Ghislaine Maxwell verurteilt zu 20 Jahren Haft (2022)''',
    position: LatLng(
        40.7143, -74.0000), // Metropolitan Correctional Center, Manhattan
    category: LocationCategory.epstein,
    keywords: [
      'Epstein',
      'Selbstmord',
      'Verschwörung',
      'Missbrauch',
      'Mord',
      'Eliten'
    ],
    date: DateTime(2019, 8, 10),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/MCC_New_York_jeh.JPG/960px-MCC_New_York_jeh.JPG',
    ],
    videoUrls: [
      'RYQ2D2OqTL0',
      'EdFyL3oePQk',
    ],
    sources: [
      'New York City Medical Examiner Report (August 2019) - Selbstmord durch Erhängen',
      'Dr. Michael Baden Autopsy Review (Oktober 2019) - "Strangulation-Verletzungen"',
      'DOJ Inspector General Report (June 2020) - MCC Security Failures',
      'Ghislaine Maxwell Trial Transcripts (2021) - US District Court Southern District NY',
      'James Patterson: "Filthy Rich" (2016) - Buch über Epsteins Netzwerk',
      'Virginia Giuffre Lawsuit Documents (2015-2019) - Vorwürfe gegen Prinz Andrew & andere',
      'Wikipedia: Jeffrey Epstein | https://de.wikipedia.org/wiki/Jeffrey_Epstein',
    ],
  ),

  MaterieLocationDetail(
    name: 'WikiLeaks Gründung - Julian Assange',
    description:
        'Whistleblower-Plattform gegründet (2006) - Veröffentlicht geheime Dokumente, US-Kriegsverbrechen, Clinton-E-Mails',
    detailedInfo:
        '''2006 gründete Julian Assange WikiLeaks, eine Plattform zur Veröffentlichung geheimer Dokumente. WikiLeaks veröffentlichte Aufnahmen und Akten der US-Armee (Collateral Murder Video 2010), Afghanistan & Irak War Logs, diplomatische Kabelbotschaften und DNC-E-Mails (2016). Assange saß von 2019 bis Juni 2024 im britischen Hochsicherheitsgefängnis Belmarsh. Nach einer Einigung mit der US-Justiz kam er frei und lebt wieder in Australien.

Was WikiLeaks ist
WikiLeaks ist eine gemeinnützige Organisation, die geheime Informationen von anonymen Quellen veröffentlicht. Ziel: Transparenz und Rechenschaftspflicht von Regierungen und Konzernen. Wichtigste Veröffentlichungen: 1) Collateral Murder Video (2010): US-Hubschrauber tötet 12 Zivilisten in Bagdad, darunter Reuters-Journalisten. 2) Afghanistan War Logs (2010): 91.000 Dokumente aus dem Krieg. 3) Cablegate (2010): 251.287 diplomatische Depeschen aus US-Botschaften. 4) DNC E-Mails (2016): Sie zeigten, dass Mitarbeiter der Parteispitze gegen Bernie Sanders eingestellt waren.

Streit und Verfolgung
Die USA klagten Assange wegen Spionage an (18 Anklagepunkte, bis zu 175 Jahre Gefängnis): 1) Chelsea Manning (Whistleblower) gab WikiLeaks die Kriegsdokumente - sie wurde zu 35 Jahren verurteilt (2013), Obama verkürzte die Strafe 2017. 2) Ecuadorianische Botschaft London: Assange suchte 2012 Asyl, lebte 7 Jahre in der Botschaft. 3) Sexuelle Vorwürfe Schweden: Zwei Frauen beschuldigten Assange 2010 - Verfahren wurde 2019 eingestellt. Kritiker sagen, Vorwürfe waren politisch motiviert. 4) Belmarsh: Assange saß dort gut fünf Jahre und wehrte sich gegen die Auslieferung. Im Juni 2024 bekannte er sich in einem Punkt schuldig und kam frei. 5) Pressefreiheit vs. Spionage: Ist Assange ein Journalist oder Spion? UN-Sonderberichterstatter Nils Melzer: Assange zeige Anzeichen psychischer Folter. 6) DNC-Leaks & Russland: US-Geheimdienste behaupten, Russland gab WikiLeaks die E-Mails - WikiLeaks bestreitet. 7) Trump & WikiLeaks: Trump lobte WikiLeaks 2016 ("I love WikiLeaks!"), später: "I know nothing about WikiLeaks."

Worauf sich das stützt
• WikiLeaks gegründet 2006 - über 10 Millionen Dokumente veröffentlicht
• Collateral Murder Video (5. April 2010) - 12 Tote, darunter 2 Reuters-Journalisten
• Chelsea Manning verurteilt zu 35 Jahren (2013), Strafe 2017 verkürzt (Obama)
• Julian Assange in Ecuador-Botschaft (2012-2019) - 7 Jahre Asyl
• Julian Assange in Belmarsh (April 2019 bis Juni 2024), danach frei
• 18 US-Anklagepunkte wegen Spionage - bis zu 175 Jahre Gefängnis''',
    position: LatLng(51.4934,
        -0.0098), // Belmarsh Gefängnis, London - Assanges aktueller Aufenthaltsort
    category: LocationCategory.transparency,
    keywords: [
      'WikiLeaks',
      'Assange',
      'Whistleblower',
      'Transparenz',
      'Kriegsverbrechen',
      'DNC'
    ],
    date: DateTime(2006, 10, 4),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ce/Julian_Assange_20091117_Copenhagen_2.jpg/960px-Julian_Assange_20091117_Copenhagen_2.jpg',
    ],
    videoUrls: [
      'mmnByPNzGic',
      'wdoR0tm4QN0',
    ],
    sources: [
      'WikiLeaks Archive (2006-2024) - Über 10 Millionen veröffentlichte Dokumente',
      'Collateral Murder Video (5. April 2010) - Original WikiLeaks Veröffentlichung',
      'Chelsea Manning Court-Martial Transcripts (2013) - US Army',
      'Nils Melzer UN Report (2019) - "Assange victim of psychological torture"',
      'US Indictment of Julian Assange (2019) - 18 Counts under Espionage Act',
      'DNC E-Mails (July 2016) - WikiLeaks Veröffentlichung während US-Wahlkampf',
      'Wikipedia: WikiLeaks | https://de.wikipedia.org/wiki/WikiLeaks',
    ],
  ),

  MaterieLocationDetail(
    name: 'QAnon: Wie die Bewegung entstand',
    verbindungen: [
      KartenVerbindung(
        'Sturm auf das Kapitol - Washington 2021',
        'Viele Teilnehmer trugen Zeichen von QAnon, der Mann mit den Hörnern war ein bekannter Anhänger.',
        '2021',
        'Wikipedia: Sturm auf das Kapitol in Washington 2021 | https://de.wikipedia.org/wiki/Sturm_auf_das_Kapitol_in_Washington_2021',
      ),
    ],
    description:
        '4chan-Post startet Massenbewegung (Oktober 2017) - "Deep State", "Sturm", Trump-Kult, Capitol-Sturm',
    detailedInfo:
        '''Im Oktober 2017 tauchte auf dem Imageboard 4chan ein anonymer Nutzer namens "Q" auf, der behauptete, hochrangiger Regierungsmitarbeiter ("Q Clearance") zu sein. Q verbreitete kryptische Botschaften ("Q Drops"), die ein weltweites Komplott von Eliten, Pädophilen und Satanisten beschrieben. QAnon wurde zu einer der größten Bewegungen dieser Art.

Was QAnon behauptet
Die Kernbehauptungen von QAnon: 1) "Deep State": Eine geheime Kabale von Eliten (Politiker, Hollywood, Medien) kontrolliert die Welt. 2) Pädophilen-Netzwerk: Eliten betreiben einen globalen Kinderhandel-Ring und trinken Kinderblut (Adrenochrom). 3) Trump als Retter: Donald Trump kämpft im Geheimen gegen die Kabale. 4) "Der Sturm kommt": Massenverhaftungen bekannter Politiker stehen angeblich bevor. 5) "Trust the Plan": Q hat alles unter Kontrolle, Geduld ist erforderlich. 6) "WWG1WGA" (Where We Go One, We Go All) - QAnon-Slogan.

Was daraus wurde
Keine der großen Ankündigungen ist eingetreten: 1) Keine Massenverhaftungen: Q versprach seit 2017 Verhaftungen - nie passiert. 2) Q-Identität ungeklärt: Zwei Textanalysen von 2022 deuten auf Paul Furber und Ron Watkins. Beide bestreiten das. 3) Capitol-Sturm (6. Januar 2021): QAnon-Anhänger stürmten US-Kapitol. 4) Gewalt & Radikalisierung: FBI stuft QAnon als inländische Terror-Gefahr ein. 5) Pizzagate (2016): Vorläufer von QAnon - Mann stürmte Pizza-Restaurant mit Waffe, suchte angebliche Kinder im Keller (es gab keinen Keller). 6) Fehlgeschlagene Prophezeiungen: Q sagte voraus, Trump würde 2021 im Amt bleiben - falsch. 7) Social Media Verbot: Twitter, Facebook, YouTube verbannten QAnon-Konten (2020-2021). 8) Experten: QAnon ist moderne ARG (Alternate Reality Game) oder LARP (Live Action Role Play), die außer Kontrolle geriet.

Worauf sich das stützt
• Erste "Q Drops" (28. Oktober 2017) - 4chan /pol/ Board
• Über 5.000 Q-Posts (2017-2020) - Letzte Posts Dezember 2020
• Capitol-Sturm (6. Januar 2021) - QAnon-Anhänger beteiligt, 5 Tote
• FBI Memo (Mai 2019): QAnon als "inländische Terror-Gefahr" eingestuft
• Suche nach "Q": Podcast "Reply All" und Serie "Q: Into the Storm" (HBO 2021)
• Social Media Purge (2020-2021): Twitter löschte 70.000+ QAnon-Konten''',
    position: LatLng(
        38.8899, -77.0091), // US-Kapitol, Washington D.C. - Capitol-Sturm
    category: LocationCategory.propaganda,
    keywords: [
      'QAnon',
      'Verschwörung',
      'Trump',
      'Deep State',
      '4chan',
      'Capitol-Sturm'
    ],
    date: DateTime(2017, 10, 28),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0a/Virginia_2nd_Amendment_Rally_%282020_Jan%29_-_49416341132.jpg/960px-Virginia_2nd_Amendment_Rally_%282020_Jan%29_-_49416341132.jpg',
    ],
    videoUrls: [
      'CJqjGK4-OBI',
      'hcKWSqDbxUM',
    ],
    sources: [
      'First Q Drop Archive (28. Oktober 2017) - 4chan /pol/ Board',
      'FBI Domestic Terrorism Threat Assessment (Mai 2019) - QAnon as threat',
      'HBO Documentary: "Q: Into the Storm" (2021) - 6-teilige Serie, Ron Watkins Verdacht',
      'Reply All Podcast: "Country of Liars" (2021) - QAnon Investigation',
      'Capitol Riot Investigation (2021-2023) - Over 1.000 Arrests, many QAnon believers',
      'Mike Rothschild: "The Storm Is Upon Us: How QAnon Became a Movement" (2021)',
      'Wikipedia: QAnon | https://de.wikipedia.org/wiki/QAnon',
    ],
  ),

  MaterieLocationDetail(
    name: 'Panama Papers Leak',
    description:
        '11,5 Millionen Dokumente geleakt (April 2016) - Offshore-Steueroasen, Korruption, Politiker, Oligarchen entlarvt',
    detailedInfo:
        '''Im April 2016 veröffentlichte das International Consortium of Investigative Journalists (ICIJ) die Panama Papers - 11,5 Millionen geleakte Dokumente der panamaischen Anwaltskanzlei Mossack Fonseca. Die Dokumente enthüllten, wie Politiker, Oligarchen, Sportler und Kriminelle Offshore-Firmen nutzten, um Steuern zu hinterziehen und Geld zu waschen.

Was in den Papieren steht
Die Dokumente zeigten Offshore-Verbindungen von: 1) 140+ Politiker aus 50 Ländern, darunter 12 aktuelle oder ehemalige Staats- und Regierungschefs. 2) Wladimir Putin: Er selbst steht nicht in den Papieren. Bei Firmen aus dem Umfeld seiner Freunde, darunter der Cellist Sergej Roldugin, ging es um rund 2 Milliarden Dollar. 3) Nawaz Sharif (Premierminister Pakistan): Besaß Londoner Luxusimmobilien über Offshore-Firmen - wurde abgesetzt. 4) FIFA-Korruption: Verbindungen zu Fußball-Funktionären. 5) Nordkorea, Syrien, Simbabwe: Diktatoren umgingen Sanktionen. 6) Lionel Messi: Fußballstar nutzte Offshore-Firmen (in einem anderen Steuerfall wurde er 2016 verurteilt). 7) Über 214.000 Offshore-Firmen in 21 Steueroasen (British Virgin Islands, Panama, Bahamas, etc.).

Was danach geschah
1) Daphne Caruana Galizia: Investigative Journalistin in Malta wurde 2017 mit Autobombe ermordet - sie recherchierte Panama Papers-Verbindungen maltesischer Politiker. 2) Mossack Fonseca schloss 2018 (nach 40 Jahren). 3) Wenige Verhaftungen: Trotz massiver Enthüllungen wurden kaum hochrangige Personen verurteilt. 4) Whistleblower "John Doe": Anonymer Leak-Quelle gab 2,6 Terabyte Daten an Süddeutsche Zeitung - Identität bis heute unbekannt. 5) Pandora Papers (2021): Noch größerer Leak - 11,9 Millionen Dokumente, über 35 aktuelle/ehemalige Staatschefs. 6) Paradise Papers (2017): Weiterer Leak - Apple, Nike, Facebook in Steueroasen.

Worauf sich das stützt
• 11,5 Millionen Dokumente (2,6 Terabyte Daten) geleakt
• 214.488 Offshore-Firmen in 21 Steueroasen
• Rund 140 Politiker und Amtsträger aus 50 Ländern tauchen auf
• Rund 2 Milliarden Dollar liefen über Firmen aus dem Umfeld von Putins Freunden
• Nawaz Sharif abgesetzt (Juli 2017) nach Panama Papers Enthüllungen
• Daphne Caruana Galizia ermordet (16. Oktober 2017) - Autobombe in Malta''',
    position: LatLng(
        8.9824, -79.5199), // Panama City, Panama - Mossack Fonseca Hauptsitz
    category: LocationCategory.finance,
    keywords: [
      'Panama Papers',
      'Offshore',
      'Steueroase',
      'Korruption',
      'Putin',
      'Mossack Fonseca'
    ],
    date: DateTime(2016, 4, 3),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/be/Mossack_Fonseca_HQ.JPG/960px-Mossack_Fonseca_HQ.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/Althingi_protest_iceland_04.04.2016.png/960px-Althingi_protest_iceland_04.04.2016.png',
    ],
    videoUrls: [
      'qd6ByMgazpk',
      'vD9xwgf-5xw',
    ],
    sources: [
      'ICIJ Panama Papers Database (2016) - 11,5 Millionen Dokumente durchsuchbar',
      'Süddeutsche Zeitung: "Panama Papers" Series (April 2016) - Original Veröffentlichung',
      'Daphne Caruana Galizia Murder Investigation (2017-2021) - Malta',
      'Nawaz Sharif Disqualification Case (2017) - Pakistan Supreme Court',
      'Frederik Obermaier & Bastian Obermayer: "Panama Papers" (2016) - Buch der Journalisten',
      'Pandora Papers (2021) - Nachfolger mit 11,9 Millionen Dokumenten',
      'Wikipedia: Panama Papers | https://de.wikipedia.org/wiki/Panama_Papers',
    ],
  ),

  MaterieLocationDetail(
    name: 'Cambridge Analytica Skandal',
    description:
        'Facebook-Datenmissbrauch enthüllt (März 2018) - 87 Millionen Profile, Trump-Wahlkampf, Brexit, Manipulation',
    detailedInfo:
        '''Im März 2018 enthüllten Whistleblower Christopher Wylie und The Guardian/New York Times, wie Cambridge Analytica 87 Millionen Facebook-Profile ohne Zustimmung erntete und diese Daten für politische Kampagnen nutzte - darunter Donald Trumps Präsidentschaftswahlkampf 2016.

Wie die Firma vorging
1) Facebook-Quiz "This Is Your Digital Life" (2014): Dr. Aleksandr Kogan entwickelte Quiz-App, die Daten von Nutzern UND deren Freunden sammelte. 2) 270.000 Nutzer installierten die App - aber 87 Millionen Profile wurden erfasst (Freundes-Daten). 3) Psychometrische Profile: Cambridge Analytica nutzte Big-5-Persönlichkeitsmodell, um Wähler zu profilieren. 4) Mikro-Targeting: Personalisierte politische Werbung basierend auf psychologischen Profilen. 5) Trump-Kampagne 2016: Cambridge Analytica arbeitete für Trump - gezielte Facebook-Ads. 6) Brexit-Kampagne: Es gab Gespräche mit "Leave.EU". Die britische Datenschutzbehörde fand 2020 keine Hinweise, dass die Firma dort wirklich mitarbeitete.

Was danach geschah
1) Christopher Wylie Whistleblower: Ehemaliger Cambridge Analytica Mitarbeiter enthüllte alles. 2) Facebook wusste seit 2015: Facebook erfuhr von Datenmissbrauch, tat aber nichts bis 2018. 3) Mark Zuckerberg Anhörung (April 2018): US-Kongress & EU-Parlament befragten Zuckerberg. 4) Cambridge Analytica schloss (Mai 2018) - aber Nachfolgefirma Emerdata entstand. 5) GDPR (Mai 2018): Die Datenschutz-Grundverordnung der EU galt ab diesem Monat. Beschlossen war sie schon 2016. 6) Facebook-Strafe: 5 Milliarden Dollar Strafe (FTC, 2019) - größte Datenschutz-Strafe der Geschichte. 7) Manipulation-Vorwürfe: Demokratie wurde durch Daten-Missbrauch untergraben. 8) "The Great Hack" Netflix-Doku (2019) dokumentierte Skandal.

Worauf sich das stützt
• 87 Millionen Facebook-Profile ohne Zustimmung geerntet
• Christopher Wylie Whistleblower-Aussage (März 2018) - The Guardian/Observer
• Trump-Kampagne 2016: Cambridge Analytica arbeitete für \$6 Millionen
• Brexit: Gespräche mit "Leave.EU", nach Angaben der Datenschutzbehörde ohne Auftrag
• Facebook Strafe: 5 Milliarden Dollar (FTC, Juli 2019)
• Cambridge Analytica schloss Mai 2018 - Nachfolgefirma Emerdata gegründet''',
    position:
        LatLng(37.4848, -122.1476), // Facebook HQ, Menlo Park, Kalifornien
    category: LocationCategory.propaganda,
    keywords: [
      'Cambridge Analytica',
      'Facebook',
      'Datenmissbrauch',
      'Trump',
      'Brexit',
      'Manipulation'
    ],
    date: DateTime(2018, 3, 17),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Cambridge_Analytica_protest_Parliament_Square6.jpg/960px-Cambridge_Analytica_protest_Parliament_Square6.jpg',
    ],
    videoUrls: [
      'jXBZxeMlzQw',
      'Iv3s0hTd1Ew',
    ],
    sources: [
      'Christopher Wylie Whistleblower Interview (18. März 2018) - The Guardian/Observer',
      'New York Times & Guardian Joint Investigation (März 2018)',
      'Mark Zuckerberg Congressional Testimony (10.-11. April 2018) - US Senate & House',
      'FTC vs. Facebook Settlement (Juli 2019) - 5 Milliarden Dollar Strafe',
      'UK Information Commissioner Office Report (2018) - Cambridge Analytica Investigation',
      'Netflix: "The Great Hack" (2019) - Dokumentation über Cambridge Analytica Skandal',
      'Wikipedia: Cambridge Analytica | https://de.wikipedia.org/wiki/Cambridge_Analytica',
    ],
    akten: [
      'massenlenkung_daten',
    ],
  ),

  MaterieLocationDetail(
    name: 'Great Reset - World Economic Forum',
    description:
        'WEF startet "Great Reset" Initiative (Juni 2020) - Klaus Schwab, COVID-Reaktion, "Nichts besitzen und glücklich sein"',
    detailedInfo:
        '''Im Juni 2020 startete Klaus Schwab (Gründer des World Economic Forum) die "Great Reset"-Initiative als Reaktion auf COVID-19. Die Idee: Die Pandemie als Gelegenheit nutzen, um Wirtschaft, Gesellschaft und Umwelt neu zu gestalten. Kritiker sehen darin eine geheime Absprache zur Kontrolle der Weltbevölkerung.

Was das Forum vorschlug
Die drei Säulen: 1) Wirtschaftsreform: Stakeholder-Kapitalismus statt Shareholder-Kapitalismus - Unternehmen sollen gesellschaftliche Verantwortung übernehmen. 2) Nachhaltigkeit & Klimaschutz: Grüne Transformation, erneuerbare Energien, CO2-Reduktion. 3) Digitale Revolution: KI, Robotik, Biotechnologie, Internet der Dinge (IoT). Ziel: "Build Back Better" (besser wieder aufbauen) nach COVID-19. WEF arbeitet mit Regierungen, Unternehmen und NGOs zusammen, um globale Probleme zu lösen.

Was Kritiker sagen
Der Great Reset löste heftigen Streit aus: 1) "You'll own nothing and be happy": WEF-Video (2016) zeigte Zukunftsvision - kein Privateigentum, alles gemietet/geteilt. Kritiker: Sozialistische Enteignung. 2) Klaus Schwab & Young Global Leaders: WEF bildet junge Führungskräfte aus (zum Beispiel Emmanuel Macron und Jacinda Ardern) - Vorwurf der Infiltration von Regierungen. 3) COVID als Vorwand: Pandemie wird genutzt, um autoritäre Maßnahmen (Lockdowns, Impfpässe, Überwachung) einzuführen. 4) Agenda 2030 (UN): Nachhaltige Entwicklungsziele - Kritiker sehen Zwangs-Globalisierung. 5) Bargeldabschaffung: Digitale Währungen (CBDCs) ermöglichen totale Kontrolle. 6) Transhumanismus: WEF fördert Verschmelzung von Mensch und Maschine (Implantate, Chips). 7) Insekten als Essen: Das Forum veröffentlichte Artikel dafür. Kritiker sagen, die einfachen Leute sollten schlechter essen. 8) Justin Trudeau: "COVID is an opportunity for a reset" (September 2020).

Worauf sich das stützt
• WEF Great Reset Launch (3. Juni 2020) - Klaus Schwab & Prinz Charles
• "You'll own nothing" Video (2016/2020) - WEF Facebook Post (später gelöscht)
• Klaus Schwab: "COVID-19: The Great Reset" (2020) - Buch
• WEF Young Global Leaders: Macron, Ardern und Zuckerberg gehörten dazu
• Justin Trudeau Speech (September 2020): "COVID as opportunity for reset"
• Agenda 2030 (UN, 2015) - 17 Sustainable Development Goals''',
    position: LatLng(46.2044, 6.1432), // Geneva, Schweiz - WEF Hauptsitz
    category: LocationCategory.deepState,
    keywords: [
      'Great Reset',
      'WEF',
      'Klaus Schwab',
      'COVID',
      'Agenda 2030',
      'Kontrolle'
    ],
    date: DateTime(2020, 6, 3),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/Flickr_-_World_Economic_Forum_-_Congress_Centre_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg/960px-Flickr_-_World_Economic_Forum_-_Congress_Centre_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/City_of_Davos.jpg/960px-City_of_Davos.jpg',
    ],
    videoUrls: [
      'oGZ5bgojtkE',
      'OL_wC8h8W4M',
    ],
    sources: [
      'Klaus Schwab & Thierry Malleret: "COVID-19: The Great Reset" (2020)',
      'WEF Great Reset Initiative Website (2020) - Official Launch',
      'Justin Trudeau UN Speech (September 2020) - "Opportunity for reset"',
      'WEF "8 Predictions for 2030" Video (2016) - "You\'ll own nothing and be happy"',
      'WEF Young Global Leaders Alumni List - Over 1.400 graduates since 1992',
      'Marc Morano: "The Great Reset: Global Elites and the Permanent Lockdown" (2022)',
      'Wikipedia: The Great Reset | https://de.wikipedia.org/wiki/The_Great_Reset',
    ],
  ),

  MaterieLocationDetail(
    name: 'Watergate-Skandal - Washington D.C.',
    description:
        'Politischer Skandal führt zu Nixons Rücktritt (1972-1974) - Einbruch, Vertuschung, Deep Throat, Präsident tritt zurück',
    detailedInfo:
        '''Der Watergate-Skandal begann am 17. Juni 1972 mit einem Einbruch ins Democratic National Committee Hauptquartier im Watergate-Komplex. Die Aufdeckung der Vertuschung durch Präsident Richard Nixon führte zum ersten und einzigen Rücktritt eines US-Präsidenten in der Geschichte (9. August 1974).

Was Forschung und Behörden sagen
Fünf Männer wurden beim Einbruch ins DNC-Büro verhaftet - sie wollten Abhörgeräte installieren und Dokumente fotografieren. FBI-Ermittlungen führten zu White House Mitarbeitern. Washington Post Journalisten Bob Woodward und Carl Bernstein deckten die Vertuschung auf. Ihre Quelle "Deep Throat" (später als FBI-Vizedirektor Mark Felt enthüllt) lieferte Insider-Informationen. Nixon behauptete Unschuld, aber Tonbandaufnahmen zeigten seine Beteiligung an der Vertuschung ("Smoking Gun Tape", 23. Juni 1972). Der Supreme Court zwang Nixon, die Bänder herauszugeben. Das Repräsentantenhaus leitete ein Impeachment-Verfahren ein. Am 8. August 1974 kündigte Nixon seinen Rücktritt an (wirksam 9. August). Vizepräsident Gerald Ford wurde Präsident und begnadigte Nixon einen Monat später.

Was andere vermuten
1) CIA-Beteiligung: Der Planer E. Howard Hunt und der Einbrecher James McCord waren früher bei der CIA - war es eine CIA-Operation gegen Nixon? 2) Militärisch-industrieller Komplex: Nixon plante Truppenabzug aus Vietnam und Entspannung mit China/UdSSR - bedrohte er zu viele mächtige Interessen? 3) "Deep Throat" Motivation: Mark Felt fühlte sich übergangen (nicht zum FBI-Direktor ernannt) - Rache als Motiv? 4) 18,5 Minuten Lücke: Eine Tonbandaufnahme hatte eine mysteriöse 18,5-Minuten-Lücke - was wurde gelöscht? 5) Absprache zur Begnadigung: Manche glauben, Nixon trat nur zurück, weil Ford ihm Begnadigung garantierte. 6) Hush Money: Nixon zahlte über \$400.000 "Schweigegeld" an die Einbrecher. 7) Saturday Night Massacre (20. Oktober 1973): Nixon feuerte Watergate-Sonderermittler Archibald Cox - massiver Skandal.

Worauf sich das stützt
• 17. Juni 1972: Einbruch ins Watergate-Komplex (5 Verhaftete)
• "Smoking Gun Tape" (23. Juni 1972) - Nixon ordnet Vertuschung an
• Deep Throat = Mark Felt (FBI-Vizedirektor) - Identität enthüllt 2005
• 18,5 Minuten Lücke in Tonbändern - nie erklärt
• Nixon Rücktritt (9. August 1974) - Erster und einziger US-Präsidenten-Rücktritt
• Ford begnadigt Nixon (8. September 1974)''',
    position: LatLng(38.8977, -77.0365), // Watergate Complex, Washington D.C.
    category: LocationCategory.geopolitics,
    keywords: [
      'Watergate',
      'Nixon',
      'Skandal',
      'Deep Throat',
      'Rücktritt',
      'Vertuschung'
    ],
    date: DateTime(1972, 6, 17),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1f/Watergate_complex.jpg/960px-Watergate_complex.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/WatergateFromAir.JPG/960px-WatergateFromAir.JPG',
    ],
    videoUrls: [
      'd5FmPWZK3vY',
    ],
    sources: [
      'Bob Woodward & Carl Bernstein: "All the President\'s Men" (1974) - Watergate Investigation',
      'White House Tapes Transcripts (1972-1974) - National Archives',
      'Mark Felt: "The FBI Pyramid" (1979) - Deep Throat before revelation',
      'Mark Felt & John O\'Connor: "A G-Man\'s Life" (2006) - Deep Throat revealed',
      'Nixon Resignation Speech (8. August 1974) - National Archives Video',
      'Stanley Kutler: "The Wars of Watergate" (1990) - Comprehensive History',
      'Wikipedia: Watergate-Affäre | https://de.wikipedia.org/wiki/Watergate-Aff%C3%A4re',
    ],
  ),

  MaterieLocationDetail(
    name: 'Oklahoma City Bombing',
    description:
        'Schwerster Terroranschlag in USA vor 9/11 (19. April 1995) - 168 Tote, Timothy McVeigh, Regierungsgebäude zerstört',
    detailedInfo:
        '''Am 19. April 1995 um 09:02 Uhr explodierte eine riesige LKW-Bombe vor dem Alfred P. Murrah Federal Building in Oklahoma City. Die Explosion tötete 168 Menschen (darunter 19 Kinder in einer Kindertagesstätte) und verletzte über 680. Es war der schwerste Terroranschlag auf US-Boden vor 9/11.

Was Forschung und Behörden sagen
Timothy McVeigh (US-Army-Veteran) und Terry Nichols bauten eine 2.300 kg Ammoniumnitrat-Bombe. Motiv: Rache für das Waco-Massaker (19. April 1993) und Ruby Ridge (1992) - beides FBI-Operationen gegen Regierungskritiker. McVeigh war ein Anti-Regierungs-Extremist, beeinflusst von "The Turner Diaries" (rassistischer Roman über Regierungssturz). Er parkte den Ryder-LKW mit der Bombe vor dem Gebäude und floh. 90 Minuten später wurde er wegen Fahrens ohne Nummernschild angehalten - Waffe gefunden, verhaftet. FBI identifizierte ihn als Bomber. McVeigh wurde 2001 durch Giftspritze hingerichtet. Nichols erhielt lebenslange Haft.

Was andere vermuten
Zahlreiche Ungereimtheiten führen zu Theorien: 1) Mehrere Bomben: Lokale Nachrichtensender berichteten von 2-3 nicht explodierten Bomben im Gebäude - später widerrufen. 2) John Doe #2: Augenzeugen sahen einen zweiten Mann mit McVeigh - FBI behauptet, er existiert nicht. 3) Seismographische Daten: Ein Messgerät zeichnete zwei Wellen im Abstand von rund 10 Sekunden auf. Fachleute des Geologischen Dienstes erklären das mit verschieden schnellen Wellen derselben Explosion. 4) ATF/FBI nicht im Gebäude: Manche behaupten, die Beamten der Waffenbehörde ATF seien gewarnt gewesen. Einige von ihnen wurden beim Anschlag aber verletzt. 5) Gebäude-Sprengungen: Experten sagen, eine LKW-Bombe allein könnte nicht die Zerstörung verursacht haben - wurden Sprengsätze im Gebäude platziert? 6) McVeigh als Patsy: Ähnlich wie Oswald bei JFK - war McVeigh Sündenbock für ein größeres Komplott? 7) Elohim City: Verbindungen zu weißer supremacistischer Gruppe - FBI ignorierte Hinweise. 8) General Benton K. Partin (Luftwaffen-Experte): "Impossible for truck bomb alone to cause this damage."

Worauf sich das stützt
• 19. April 1995, 09:02 Uhr - Explosion (genau 2 Jahre nach Waco-Ende)
• 168 Tote (19 Kinder in Kindertagesstätte), 680+ Verletzte
• Timothy McVeigh hingerichtet (11. Juni 2001) - Giftspritze
• Terry Nichols: lebenslange Haft ohne Bewährung
• 2.300 kg Ammoniumnitrat-Bombe in Ryder-LKW
• John Doe #2 nie gefunden - FBI behauptet, er existiert nicht
• Seismographische Daten: zwei Wellen im Abstand von rund 10 Sekunden''',
    position:
        LatLng(35.4730, -97.5171), // Oklahoma City, Oklahoma - Bombing Site
    category: LocationCategory.falseFlags,
    keywords: [
      'Oklahoma City',
      'Bombing',
      'McVeigh',
      'Terror',
      'Waco',
      'Verschwörung'
    ],
    date: DateTime(1995, 4, 19),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cb/Oklahomacitybombing-DF-ST-98-01356.jpg/960px-Oklahomacitybombing-DF-ST-98-01356.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Oklahoma_City_National_Memorial_at_dusk.jpg/960px-Oklahoma_City_National_Memorial_at_dusk.jpg',
    ],
    videoUrls: [
      'WCmcFg4ikvQ',
    ],
    sources: [
      'FBI Oklahoma City Bombing Case File (1995-2001) - Official Investigation',
      'Timothy McVeigh Trial Transcripts (1997) - Denver Federal Court',
      'General Benton K. Partin Report (1995) - "Bomb Damage Analysis" (contradicts official story)',
      'Oklahoma Geological Survey Seismograph Data (19. April 1995) - Two explosions recorded',
      'Stephen Jones: "Others Unknown: Timothy McVeigh and the Oklahoma City Bombing" (1998)',
      'Andrew Gumbel & Roger Charles: "Oklahoma City: What the Investigation Missed" (2012)',
      'Wikipedia: Bombenanschlag auf das Murrah Federal Building in Oklahoma City | https://de.wikipedia.org/wiki/Bombenanschlag_auf_das_Murrah_Federal_Building_in_Oklahoma_City',
    ],
  ),

  MaterieLocationDetail(
    name: 'Julian Assange Verhaftung - London',
    description:
        'WikiLeaks-Gründer aus Ecuador-Botschaft geholt (11. April 2019) - 7 Jahre Asyl beendet, Belmarsh-Gefängnis, Auslieferungskampf',
    detailedInfo:
        '''Am 11. April 2019 wurde Julian Assange nach 7 Jahren Asyl aus der ecuadorianischen Botschaft in London getragen. Die britische Polizei verhaftete ihn wegen verletzter Kautionsauflagen und auf Ersuchen der USA, wo ihm bis zu 175 Jahre Haft drohten. Er saß gut fünf Jahre in Belmarsh. Im Juni 2024 bekannte er sich in einem Punkt schuldig und kam frei.

Was Forschung und Behörden sagen
Assange suchte 2012 Asyl in der Ecuador-Botschaft, um Auslieferung nach Schweden (Sexualvorwürfe) zu vermeiden. Er fürchtete, von Schweden an die USA ausgeliefert zu werden. WikiLeaks veröffentlichte 2010 über 700.000 klassifizierte US-Dokumente (Afghanistan & Irak War Logs, Cablegate). 2019 entzog Ecuador unter Präsident Lenín Moreno Assange das Asyl - angeblich wegen "wiederholter Verstöße gegen Asylbedingungen". Britische Polizei verhaftete Assange wegen Verstoßes gegen Kautionsauflagen (2012). Die USA stellten 18 Anklagepunkte unter dem Espionage Act - maximale Strafe 175 Jahre. Vorwürfe: Absprache zum Hacken von Computern, Veröffentlichung geheimer Informationen. Das Auslieferungsverfahren lief von 2020 bis zur Einigung im Juni 2024.

Was andere vermuten
Assange-Unterstützer sehen ihn als politischen Gefangenen: 1) UN-Sonderberichterstatter Nils Melzer (2019): "Assange zeigt alle Symptome psychologischer Folter." 2) Ecuador: Das Land bekam im März 2019 einen Kredit des Währungsfonds über 4,2 Milliarden Dollar. Unterstützer sehen einen Zusammenhang, Ecuador bestritt das. 3) Sexualvorwürfe Schweden: Verfahren wurde 2019 eingestellt - Vorwürfe waren möglicherweise politisch motiviert, um Assange zu diskreditieren. 4) Pressefreiheit: Assange ist Journalist/Publisher - seine Verfolgung bedroht Pressefreiheit weltweit. 5) Chelsea Manning war seit 2017 frei. Unterstützer fragten, warum Assange härter behandelt wurde. 6) Stella Moris: Assanges Partnerin (Anwältin) - sie hatten zwei Kinder während seines Botschaftsasyls. 7) CIA: Yahoo News (2021) berichtete, in der CIA sei 2017 über eine Entführung und sogar über eine Tötung gesprochen worden. Das Blatt berief sich auf frühere Beamte. 8) Auslieferungskampf: Britische Gerichte widersprüchlich - 2021 blockiert, 2022 genehmigt, 2024 durch die Einigung erledigt.

Worauf sich das stützt
• 11. April 2019 - Assange aus Ecuador-Botschaft geholt (nach 2.487 Tagen)
• 18 US-Anklagepunkte unter Espionage Act - bis zu 175 Jahre Haft
• Hochsicherheitsgefängnis Belmarsh (April 2019 bis Juni 2024)
• Nils Melzer UN-Report (2019) - "Psychological torture"
• Bericht von Yahoo News über Pläne in der CIA (September 2021)
• Ecuador erhielt \$4,2 Milliarden IWF-Kredit (März 2019), einen Monat vor der Verhaftung
• Stella Moris & 2 Kinder - geboren während Botschaftsasyl (2017, 2019)''',
    position: LatLng(51.4934,
        -0.0098), // Belmarsh Gefängnis, London - Assanges aktueller Aufenthaltsort
    category: LocationCategory.transparency,
    keywords: [
      'Assange',
      'WikiLeaks',
      'Verhaftung',
      'Pressefreiheit',
      'Belmarsh',
      'Auslieferung'
    ],
    date: DateTime(2019, 4, 11),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Embassy_of_Ecuador%2C_London_%282016%29_09.JPG/960px-Embassy_of_Ecuador%2C_London_%282016%29_09.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Julian_Assange_in_Ecuadorian_Embassy.jpg/960px-Julian_Assange_in_Ecuadorian_Embassy.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3e/HMP_Belmarsh%2C_from_carpark.jpg/960px-HMP_Belmarsh%2C_from_carpark.jpg',
    ],
    videoUrls: [
      'v9BRRCR7iKU',
      'IOAnfChTVV4',
    ],
    sources: [
      'UK Metropolitan Police Arrest Statement (11. April 2019)',
      'US DOJ Indictment (2019) - 18 Counts under Espionage Act',
      'Nils Melzer UN Report (31. Mai 2019) - "Psychological Torture and Medical Neglect"',
      'Yahoo News: "Kidnapping, assassination and a London shoot-out" (26. September 2021)',
      'Ecuador-IWF Deal (\$4,2 Milliarden, März 2019) - International Monetary Fund',
      'Stella Moris Interviews (2020-2024) - Campaign for Assange\'s Freedom',
      'Wikipedia: Julian Assange | https://de.wikipedia.org/wiki/Julian_Assange',
    ],
  ),

  // BESTEHENDE EVENTS (JFK, 9/11, etc.)

  MaterieLocationDetail(
    name: 'JFK Attentat - Dallas',
    verbindungen: [
      KartenVerbindung(
        'Kubakrise - Raketenstellungen bei San Cristóbal',
        'Ein Jahr nach der Kubakrise wurde Kennedy in Dallas erschossen.',
        '1963',
        'Wikipedia: Kubakrise | https://de.wikipedia.org/wiki/Kubakrise',
      ),
    ],
    description:
        'Ermordung von Präsident John F. Kennedy am 22. November 1963 in Dallas, Texas',
    detailedInfo:
        '''Am 22. November 1963 wurde der 35. Präsident der USA, John F. Kennedy, in seinem offenen Wagen erschossen, während er durch die Dealey Plaza in Dallas fuhr. Dieses Ereignis erschütterte die Welt und beschäftigt die Menschen bis heute.

Was Forschung und Behörden sagen
Lee Harvey Oswald handelte als Einzeltäter. Er feuerte drei Schüsse aus dem 6. Stock des Texas School Book Depository ab. Zwei Schüsse trafen Kennedy, einer davon tödlich. Die Warren Commission kam nach monatelanger Untersuchung zu diesem Schluss. Motiv: Oswalds kommunistische Überzeugungen und psychische Instabilität. Jack Ruby erschoss Oswald zwei Tage später aus emotionaler Erregung.

Was andere vermuten
Zahlreiche Ungereimtheiten führten zu alternativen Theorien: Multiple Schützen waren beteiligt - die "Grassy Knoll"-Theorie besagt, dass mindestens ein Schütze von vorne schoss. CIA, FBI, Mafia oder der militärisch-industrielle Komplex könnten das Attentat orchestriert haben. Kennedy soll den Rückzug aus Vietnam geplant und der CIA misstraut haben. Darin sehen viele ein Motiv für mächtige Gruppen. Oswald selbst behauptete: "I'm just a patsy" (Ich bin nur ein Sündenbock). Zahlreiche Zeugen berichteten von Schüssen aus anderen Richtungen. Jack Ruby hatte Mafia-Verbindungen und tötete Oswald möglicherweise, um ihn zum Schweigen zu bringen.

Worauf sich das stützt
• Zapruder-Film zeigt Kennedys Kopf nach HINTEN bewegt (Einschuss von vorne?)
• 51 Zeugen am Grassy Knoll hörten Schüsse von dort
• "Magic Bullet"-Theorie: Ein Geschoss soll 7 Wunden verursacht haben - Kritiker halten das für unmöglich
• Kennedys Gehirn fehlt seit 1966 im Nationalarchiv
• Manche sehen ein Motiv der CIA: der Streit nach Bay of Pigs-Fiasko, Kuba-Krise, geplanter Vietnam-Rückzug
• Oft heißt es, ungewöhnlich viele Zeugen seien gestorben. Der Ausschuss von 1979 fand dafür keinen Anhalt
• 1979 stellte das House Select Committee on Assassinations (HSCA) fest: wahrscheinlich eine geheime Absprache
• 2017 bis 2023 wurden Tausende Akten freigegeben, im März 2025 folgten weitere rund 80.000 Seiten''',
    position: const LatLng(32.7767, -96.7970),
    category: LocationCategory.assassinations,
    keywords: [
      'JFK',
      'Kennedy',
      'Oswald',
      'CIA',
      'Grassy Knoll',
      'Warren Commission',
      'Zapruder Film',
      'Einzeltäter',
      'Verschwörung'
    ],
    date: DateTime(1963, 11, 22),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/Dealey_Plaza_2003.jpg/960px-Dealey_Plaza_2003.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Kennedys_arrive_at_Dallas_11-22-63.JPG/960px-Kennedys_arrive_at_Dallas_11-22-63.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cc/Lyndon_B._Johnson_taking_the_oath_of_office%2C_November_1963.jpg/960px-Lyndon_B._Johnson_taking_the_oath_of_office%2C_November_1963.jpg',
    ],
    videoUrls: [
      'K1_baZWd7Zs',
    ],
    sources: [
      'Warren Commission Report (1964) - Offizielle US-Regierungs-Untersuchung, 888 Seiten',
      'HSCA Report (1979) - House Select Committee on Assassinations: wahrscheinlich eine geheime Absprache',
      'Zapruder Film (Frame 313) - Einzige vollständige 8mm-Filmaufnahme des tödlichen Schusses',
      'Jim Garrison Investigation (1967-1969) - New Orleans District Attorney Untersuchung',
      'CIA Declassified Documents (JFK Records Act 1992) - 5 Millionen Seiten freigegeben',
      'National Archives JFK Assassination Records Collection - Offizielle Dokumentensammlung',
      'Wikipedia: Attentat auf John F. Kennedy | https://de.wikipedia.org/wiki/Attentat_auf_John_F._Kennedy',
    ],
  ),

  // Kriege
  MaterieLocationDetail(
    name: 'Ukraine-Konflikt - Kiew',
    description: 'Vom Maidan 2014 bis zum russischen Einmarsch 2022',
    detailedInfo:
        'Im Winter 2013/2014 demonstrierten Hunderttausende auf dem Maidan in Kiew. Präsident Wiktor Janukowytsch hatte ein Abkommen mit der Europäischen Union nicht unterschrieben. Nach Schüssen auf Demonstranten floh er im Februar 2014, und das Parlament setzte ihn ab. Kurz darauf besetzte Russland die Halbinsel Krim. Im Osten der Ukraine begann ein Krieg zwischen der Armee und Kämpfern, die Russland unterstützte. Die Minsker Abkommen von 2014 und 2015 sollten ihn beenden. Ruhig wurde es nie.\n\nAm 24. Februar 2022 griff Russland das ganze Land an. Den Versuch, Kiew einzunehmen, gab die russische Armee nach wenigen Wochen auf. Seitdem wird vor allem im Osten und Süden gekämpft.\n\nMoskau begründet den Krieg auch mit der Erweiterung der NATO. Auf dem Gipfel in Bukarest 2008 hatte das Bündnis der Ukraine einen späteren Beitritt in Aussicht gestellt, aber keinen Termin genannt. Kritiker im Westen halten das für einen schweren Fehler. Kiew und die meisten Staaten der Vereinten Nationen sehen darin keinen Grund für einen Angriff. Russland hatte 1994 im Budapester Memorandum zugesagt, die Grenzen der Ukraine zu achten.\n\nBeide Seiten führen auch einen Krieg der Bilder. Schau bei jeder Meldung nach, von wem sie stammt und ob eine zweite, unabhängige Quelle sie bestätigt.',
    position: const LatLng(50.4501, 30.5234),
    category: LocationCategory.wars,
    keywords: [
      'Ukraine',
      'Russland',
      'NATO',
      'Maidan',
      'Krim',
      'Minsk',
    ],
    date: DateTime(2022, 2, 24),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Euromaidan_2013_Mstyslav_Chernov-14.jpg/960px-Euromaidan_2013_Mstyslav_Chernov-14.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d2/Russian_bombardment_of_Kyiv_TV_Tower.jpg/960px-Russian_bombardment_of_Kyiv_TV_Tower.jpg',
    ],
    videoUrls: [
      'CWhoALa6bTU',
      'i1EU1wIQEtk',
    ],
    sources: [
      'Wikipedia: Russisch-Ukrainischer Krieg | https://de.wikipedia.org/wiki/Russisch-Ukrainischer_Krieg',
      'Wikipedia: Euromaidan | https://de.wikipedia.org/wiki/Euromaidan',
      'Wikipedia: Minsk II | https://de.wikipedia.org/wiki/Minsk_II',
      'Wikipedia: NATO-Gipfel in Bukarest 2008 | https://de.wikipedia.org/wiki/NATO-Gipfel_in_Bukarest_2008',
      'Wikipedia: Russischer Überfall auf die Ukraine seit 2022 | https://de.wikipedia.org/wiki/Russischer_%C3%9Cberfall_auf_die_Ukraine_seit_2022',
    ],
  ),

  // Weitere Attentate
  MaterieLocationDetail(
    name: 'MLK Attentat - Memphis',
    videoUrls: [
      'EmIFG75KmGw',
    ],
    description: 'Der Mord an Martin Luther King am 4. April 1968',
    detailedInfo:
        'Martin Luther King war nach Memphis gekommen, um streikende Müllarbeiter zu unterstützen. Am Abend des 4. April 1968 stand er auf dem Balkon des Lorraine Motels, als ihn ein Schuss traf. Er wurde 39 Jahre alt. In vielen Städten brachen Unruhen aus.\n\nJames Earl Ray wurde zwei Monate später in London gefasst. Er gestand, zog das Geständnis aber nach wenigen Tagen zurück. Bis zu seinem Tod 1998 verlangte er einen richtigen Prozess, den er nie bekam.\n\nDas FBI hatte King jahrelang abgehört. Im geheimen Programm COINTELPRO schickte man ihm anonyme Briefe, die ihn zermürben sollten. Deshalb fragen viele, ob staatliche Stellen auch mit dem Mord zu tun hatten.\n\nEin Ausschuss des US-Parlaments kam 1979 zu dem Schluss, dass Ray geschossen hat, dass es aber wahrscheinlich Mitwisser gab. 1999 sprach eine Jury in Memphis in einem Zivilprozess der Familie King von einem Komplott, an dem auch Behörden beteiligt gewesen seien. Das Justizministerium prüfte die Aussagen und hielt sie im Jahr 2000 für nicht glaubwürdig. Kings Familie ist bis heute überzeugt, dass Ray nicht der Mörder war.\n\nDas Motel ist heute ein Museum der Bürgerrechtsbewegung.',
    position: const LatLng(35.1345, -90.0568),
    category: LocationCategory.assassinations,
    keywords: [
      'MLK',
      'Martin Luther King',
      'FBI',
      'COINTELPRO',
      '1968',
    ],
    date: DateTime(1968, 4, 4),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Lorraine_Motel%2C_Memphis%2C_TN%2C_US.jpg/960px-Lorraine_Motel%2C_Memphis%2C_TN%2C_US.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/National_Civil_Rights_Museum_2022a.jpg/960px-National_Civil_Rights_Museum_2022a.jpg',
    ],
    sources: [
      'Wikipedia: Martin Luther King | https://de.wikipedia.org/wiki/Martin_Luther_King',
      'Wikipedia (englisch): Assassination of Martin Luther King Jr. | https://en.wikipedia.org/wiki/Assassination_of_Martin_Luther_King_Jr.',
      'Wikipedia (englisch): United States House Select Committee on Assassinations | https://en.wikipedia.org/wiki/United_States_House_Select_Committee_on_Assassinations',
      'Wikipedia (englisch): Loyd Jowers | https://en.wikipedia.org/wiki/Loyd_Jowers',
    ],
  ),

  MaterieLocationDetail(
    name: '9/11 - World Trade Center',
    verbindungen: [
      KartenVerbindung(
        'Lockerbie - Anschlag auf Pan Am 103',
        'Vor dem 11. September 2001 war Lockerbie der schwerste Terroranschlag auf Amerikaner.',
        '2001',
        'Wikipedia: Lockerbie-Anschlag | https://de.wikipedia.org/wiki/Lockerbie-Anschlag',
      ),
    ],
    description:
        'Terroranschläge vom 11. September 2001 auf das World Trade Center, New York',
    detailedInfo:
        '''Am Morgen des 11. September 2001 rasten zwei entführte Passagierflugzeuge in die Twin Towers des World Trade Centers in New York. Beide Türme stürzten innerhalb weniger Stunden ein. Ein drittes Flugzeug traf das Pentagon, ein viertes stürzte in Pennsylvania ab. Fast 3.000 Menschen starben. Dieser Tag veränderte die Welt für immer und führte zum "Krieg gegen den Terror".

Was Forschung und Behörden sagen
19 Al-Qaida-Terroristen unter Führung von Osama Bin Laden entführten vier Passagierflugzeuge. American Airlines Flug 11 und United Airlines Flug 175 flogen in die Twin Towers (WTC 1 & 2). American Airlines Flug 77 traf das Pentagon. United Airlines Flug 93 stürzte in Pennsylvania ab, nachdem Passagiere die Entführer angriffen. Die Twin Towers stürzten aufgrund der massiven Schäden durch die Einschläge und der extremen Hitze der brennenden Treibstoffs ein, was die Stahlträger schwächte. WTC 7 (47-stöckiges Gebäude) stürzte später am Abend aufgrund von unkontrolliertem Feuer und strukturellen Schäden ein. Motiv: Hass auf die USA wegen ihrer Nahost-Politik, Unterstützung Israels und Militärpräsenz in Saudi-Arabien.

Was andere vermuten
Die "Inside Job"-Theorie besagt, dass die US-Regierung oder Elemente im "Deep State" die Anschläge orchestrierten oder bewusst zuließen. Mögliche Ziele: Rechtfertigung für Kriege in Afghanistan und Irak (Öl, Ressourcen), Einführung des Patriot Acts (Überwachungsstaat), geopolitische Macht. "Controlled Demolition"-Theorie: Die Türme wurden durch Sprengstoff zerstört, nicht nur durch Flugzeugeinschläge - die Art des Einsturzes (Freifall, Staub-Wolken, symmetrisches Kollabieren) ähnelt kontrollierter Sprengung. WTC 7: Wurde nicht von einem Flugzeug getroffen, stürzte aber dennoch symmetrisch im freien Fall ein - nach Ansicht der Kritiker ginge das nur mit Sprengstoff. Pentagon: Einige behaupten, kein Flugzeug traf das Pentagon, sondern eine Rakete oder Drohne - zu wenig Wrackteile sichtbar. Insider Trading: Abnormale Aktiengeschäfte (Put-Optionen auf Airlines) kurz vor 9/11 deuten auf Vorwissen hin.

Worauf sich das stützt
• WTC 7 stürzte 7 Stunden nach den Twin Towers im freien Fall ein (2,25 Sekunden) - die Prüfbehörde NIST bestätigte den freien Fall und erklärt ihn mit einer tragenden Stütze, die durch das Feuer versagte
• Helfer berichteten von geschmolzenem Metall in den Trümmern. Kerosin schmilzt keinen Stahl, macht ihn bei 600 Grad aber nur noch halb so fest
• Niels Harrit und Kollegen meinten, im Staub Teilchen von Nanothermit gefunden zu haben (2009). Andere Forscher halten die Teilchen für Reste von Rostschutzfarbe
• 2.300+ Architekten und Ingenieure (Architects & Engineers for 9/11 Truth) fordern neue Untersuchung - sie halten die amtliche Erklärung für unzureichend
• BBC berichtete über WTC 7-Einsturz 20 Minuten bevor es einstürzte. Die Feuerwehr hatte den Einsturz schon seit dem Nachmittag erwartet und den Bereich geräumt
• Pentagon: Freigegeben wurden 2006 Bilder zweier Kameras, auf denen das Flugzeug kaum zu erkennen ist. Gefunden wurden Trümmer, die Flugschreiber und Überreste der Insassen
• Operation Northwoods (1962): Freigegebene Akten zeigen, dass die US-Generäle vorgetäuschte Angriffe vorschlugen, um Krieg gegen Kuba zu rechtfertigen. Präsident Kennedy lehnte ab
• Hunderte Zeugen (Feuerwehrleute, Polizisten) berichteten von Explosionen in den Türmen BEVOR sie einstürzten
• NORAD Stand-Down: US-Luftabwehr konnte in eineinhalb Stunden keine der vier Maschinen abfangen. Die Kommission nennt zu späte und falsche Meldungen als Grund''',
    position: const LatLng(40.7128, -74.0060),
    category: LocationCategory.assassinations,
    keywords: [
      '9/11',
      'WTC',
      'Twin Towers',
      'Al-Qaida',
      'Inside Job',
      'WTC 7',
      'Pentagon',
      'Controlled Demolition',
      'Thermit',
      'False Flag'
    ],
    date: DateTime(2001, 9, 11),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/World_Trade_Center%2C_New_York_City_-_aerial_view_%28March_2001%29.jpg/960px-World_Trade_Center%2C_New_York_City_-_aerial_view_%28March_2001%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/WTC_smoking_on_9-11.jpeg/960px-WTC_smoking_on_9-11.jpeg',
    ],
    videoUrls: [
      'qMTd_xpHChQ',
    ],
    sources: [
      '9/11 Commission Report (2004) - Offizielle Untersuchung',
      'NIST Investigation Report - World Trade Center Collapse',
      'FBI 9/11 Investigation Files',
      'Architects & Engineers for 9/11 Truth - Technical Analysis',
      'Declassified Documents (2016-2021)',
      'Wikipedia: Terroranschläge am 11. September 2001 | https://de.wikipedia.org/wiki/Terroranschl%C3%A4ge_am_11._September_2001',
    ],
  ),

  // Kriege
  MaterieLocationDetail(
    name: 'Syrien-Konflikt - Damaskus',
    description: 'Vom Aufstand 2011 bis zum Sturz von Baschar al-Assad 2024',
    detailedInfo:
        'Im Frühjahr 2011 gingen in Syrien Menschen friedlich gegen die Regierung auf die Straße. Präsident Baschar al-Assad ließ auf sie schießen. Daraus wurde ein Bürgerkrieg, in den sich immer mehr Staaten einmischten. Russland und der Iran halfen Assad. Die USA, die Türkei und Golfstaaten unterstützten verschiedene Gruppen seiner Gegner. Der sogenannte Islamische Staat nutzte das Chaos und besetzte zeitweise große Teile des Landes.\n\nAm 21. August 2013 starben in Ghuta bei Damaskus viele Menschen durch das Nervengas Sarin. Fachleute der Vereinten Nationen wiesen den Einsatz vor Ort nach. Wer den Befehl gab, durften sie nicht untersuchen. Westliche Regierungen machten Assad verantwortlich, er selbst beschuldigte die Rebellen.\n\nSchätzungen sprechen von bis zu einer halben Million Toten. Mehr als die Hälfte der Bevölkerung musste ihr Zuhause verlassen.\n\nEnde November 2024 begann eine Offensive unter Führung der Gruppe HTS. Anfang Dezember fiel Damaskus, und Assad floh nach Russland. Seitdem führt Ahmed al-Scharaa das Land. Er kämpfte früher selbst für al-Qaida. Auch danach kam es zu Gewalt, unter anderem gegen Minderheiten.',
    position: const LatLng(33.5138, 36.2765),
    category: LocationCategory.wars,
    keywords: [
      'Syrien',
      'Assad',
      'Giftgas',
      'Islamischer Staat',
      'HTS',
    ],
    date: DateTime(2011, 3, 15),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Ancient_City_of_Damascus-107601_%28retouched%29.jpg/960px-Ancient_City_of_Damascus-107601_%28retouched%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/02/Damas_de_la_terrasse_Baudin.jpg/960px-Damas_de_la_terrasse_Baudin.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Damascus%2C_Syria%2C_The_Umayyad_Mosque%2C_The_Courtyard%2C_Islamic_Art.jpg/960px-Damascus%2C_Syria%2C_The_Umayyad_Mosque%2C_The_Courtyard%2C_Islamic_Art.jpg',
    ],
    videoUrls: [
      'ujGSxTlRnOc',
      '5aIHE7gYHT8',
    ],
    sources: [
      'Wikipedia: Bürgerkrieg in Syrien seit 2011 | https://de.wikipedia.org/wiki/Syrischer_B%C3%BCrgerkrieg',
      'Wikipedia: Giftgasangriffe von Ghuta | https://de.wikipedia.org/wiki/Giftgasangriffe_von_Ghuta',
      'Wikipedia: Sturz des Assad-Regimes | https://de.wikipedia.org/wiki/Sturz_des_Assad-Regimes',
    ],
  ),

  MaterieLocationDetail(
    name: 'Vietnam-Krieg - Saigon',
    verbindungen: [
      KartenVerbindung(
        'Golf von Tonkin - Zwischenfall 1964',
        'Die Tonkin-Resolution machte den großen Einsatz der USA in Vietnam möglich.',
        '1964',
        'Wikipedia: Tonkin-Zwischenfall | https://de.wikipedia.org/wiki/Tonkin-Zwischenfall',
      ),
    ],
    description: 'Ein Krieg, der mit einem Angriff begann, den es so nicht gab',
    detailedInfo:
        'Am 4. August 1964 meldete die US-Marine einen zweiten Angriff nordvietnamesischer Boote im Golf von Tonkin. Der Kongress gab Präsident Lyndon B. Johnson daraufhin freie Hand für den Krieg. Heute weiß man, dass dieser zweite Angriff nie stattgefunden hat. Das steht inzwischen auch in einer freigegebenen Studie des Geheimdienstes NSA.\n\n1965 begannen die Bombardierung Nordvietnams und der Einsatz großer Bodentruppen. Das Mittel Agent Orange entlaubte ganze Wälder. Es enthielt giftiges Dioxin, unter dem viele Vietnamesen und auch US-Soldaten noch Jahrzehnte später litten. 1968 ermordeten US-Soldaten im Dorf My Lai mehrere Hundert Menschen, die sich nicht wehrten.\n\n1971 veröffentlichte die New York Times die Pentagon-Papiere. Daniel Ellsberg hatte die geheime Studie kopiert. Sie zeigte, dass mehrere Regierungen die Öffentlichkeit über den Krieg getäuscht hatten.\n\nAm 30. April 1975 fiel Saigon. Schätzungen sprechen von 1,3 bis über drei Millionen vietnamesischen Opfern. Auf der Gegenseite starben 58.220 US-Soldaten. Die Stadt heißt heute Ho-Chi-Minh-Stadt.',
    position: const LatLng(10.8231, 106.6297),
    category: LocationCategory.wars,
    keywords: [
      'Vietnam',
      'Tonkin',
      'Agent Orange',
      'Pentagon-Papiere',
      'Saigon',
    ],
    date: DateTime(1955, 11, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Helicopter_evacuation_of_Saigon_atop_22_Gia_Long_Street.webp/960px-Helicopter_evacuation_of_Saigon_atop_22_Gia_Long_Street.webp',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/CH-53_landing_at_Defense_Attach%C3%A9_Office_compound%2C_Operation_Frequent_Wind.jpg/960px-CH-53_landing_at_Defense_Attach%C3%A9_Office_compound%2C_Operation_Frequent_Wind.jpg',
    ],
    videoUrls: [
      'dFreXzXXXdo',
      'CrXi_5F3-Ig',
    ],
    sources: [
      'Wikipedia: Vietnamkrieg | https://de.wikipedia.org/wiki/Vietnamkrieg',
      'Wikipedia: Pentagon-Papiere | https://de.wikipedia.org/wiki/Pentagon-Papiere',
      'Wikipedia: Tonkin-Zwischenfall | https://de.wikipedia.org/wiki/Tonkin-Zwischenfall',
      'Wikipedia: Massaker von Mỹ Lai | https://de.wikipedia.org/wiki/Massaker_von_M%E1%BB%B9_Lai',
    ],
  ),

  // Finanz-Zentren
  MaterieLocationDetail(
    name: 'Wall Street - New York',
    description: 'Die Straße, die zum Namen für die Finanzwelt wurde',
    detailedInfo:
        '1653 ließen die Niederländer quer über Manhattan einen Wall bauen, der sie vor einem englischen Angriff schützen sollte. Später verlief dort die Straße, die nach ihm heißt. Ab 1711 stand hier der erste Sklavenmarkt der Stadt. Heute liegt in der rund 800 Meter langen Straße die größte Wertpapierbörse der Welt.\n\nAm 16. September 1920 explodierte mittags vor der Bank J. P. Morgan ein Pferdewagen voller Sprengstoff. 38 Menschen starben. Der Fall wurde nie aufgeklärt. An der Fassade sieht man noch die Einschläge.\n\n2008 brach die Bank Lehman Brothers zusammen. Viele Banken hatten Kredite für Häuser weiterverkauft, die niemand zurückzahlen konnte. Die Krise zog die ganze Welt mit. Andere Institute rettete der Staat mit Steuergeld, weil sie als zu groß zum Scheitern galten. Daraus entstand 2011 die Bewegung Occupy Wall Street.\n\nKritiker bemängeln, dass Menschen oft zwischen Banken, Aufsicht und Regierung wechseln. So kontrollieren frühere Kollegen einander. Wer welche Anteile an großen Firmen hält, kannst du auf der Karte der Machtzentren nachlesen.',
    position: const LatLng(40.7069, -74.0113),
    category: LocationCategory.finance,
    keywords: [
      'Wall Street',
      'Börse',
      'Finanzkrise',
      'Lehman',
      '2008',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/Crowd_outside_nyse.jpg/960px-Crowd_outside_nyse.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e5/NYSE_facade.jpg/960px-NYSE_facade.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Wall_Street_%2855314253740%29.jpg/960px-Wall_Street_%2855314253740%29.jpg',
    ],
    videoUrls: [
      'IWn4zybcklk',
      'o-n4xAHa-qU',
    ],
    sources: [
      'Wikipedia: Wall Street | https://de.wikipedia.org/wiki/Wall_Street',
      'Wikipedia (englisch): Wall Street bombing | https://en.wikipedia.org/wiki/Wall_Street_bombing',
      'Wikipedia: Lehman Brothers | https://de.wikipedia.org/wiki/Lehman_Brothers',
    ],
    auch: [
      'vorhang|Goldman Sachs',
    ],
  ),

  MaterieLocationDetail(
    name: 'City of London - Finanzdistrikt',
    description: 'Ein Stadtteil mit alten Rechten und viel Geld',
    detailedInfo:
        'Die City ist nur etwa eine Quadratmeile groß und der älteste Teil Londons. Sie ist kein eigener Staat. Es gelten die britischen Gesetze, und der König ist auch hier Staatsoberhaupt. Trotzdem ist sie besonders. Verwaltet wird sie von der City of London Corporation, die älter ist als das britische Parlament. Sie hat einen eigenen Lord Mayor und eine eigene Polizei.\n\nBei den Wahlen zur Verwaltung stimmen nicht nur die Bewohner ab. Auch Firmen dürfen Wähler benennen. Das gibt es sonst nirgends im Land.\n\nSeit 1571 hat die City einen eigenen Beamten für den Kontakt zum Parlament, den Remembrancer. Er beobachtet, welche Gesetze die City betreffen. Kritiker sehen darin eine Lobby mit Vorrechten. Die City entgegnet, er bekomme Entwürfe nicht früher zu sehen als andere.\n\nViele Steueroasen, zum Beispiel die Kaimaninseln oder die Britischen Jungferninseln, sind britische Überseegebiete. Kritiker sprechen von einem Netz, dessen Mitte die City ist. Die Bank of England liegt ebenfalls hier. Sie gehört seit 1946 dem Staat.',
    position: const LatLng(51.5155, -0.0922),
    category: LocationCategory.finance,
    keywords: [
      'City of London',
      'Lord Mayor',
      'Remembrancer',
      'Steueroase',
      'Bank of England',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Bank_junction_-_2020-09-20_%282%29.jpg/960px-Bank_junction_-_2020-09-20_%282%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Banco_de_Inglaterra%2C_Londres%2C_Inglaterra%2C_2014-08-11%2C_DD_141.JPG/960px-Banco_de_Inglaterra%2C_Londres%2C_Inglaterra%2C_2014-08-11%2C_DD_141.JPG',
    ],
    videoUrls: [
      'c1JYxbWOZXc',
    ],
    sources: [
      'Wikipedia: City of London | https://de.wikipedia.org/wiki/City_of_London',
      'Wikipedia (englisch): City of London Corporation | https://en.wikipedia.org/wiki/City_of_London_Corporation',
      'Wikipedia (englisch): City Remembrancer | https://en.wikipedia.org/wiki/City_Remembrancer',
      'Wikipedia: Bank of England | https://de.wikipedia.org/wiki/Bank_of_England',
    ],
    auch: [
      'vorhang|Bank of England',
      'vorhang|City of London',
    ],
  ),

  // Geheimgesellschaften
  MaterieLocationDetail(
    name: 'Bohemian Grove - Kalifornien',
    description:
        'Geheimes Elite-Retreat im Redwood-Wald - "Cremation of Care" Ritual',
    detailedInfo:
        '''Bohemian Grove ist ein 1.100 Hektar großes abgeschirmtes Waldgebiet in Monte Rio, Kalifornien, das dem exklusiven Bohemian Club gehört. Jeden Juli versammeln sich hier seit 1899 die mächtigsten Männer der Welt für ein zweiwöchiges "Summer Camp" - Politiker, Industrielle, Banker, Künstler.

Was Forschung und Behörden sagen
Bohemian Grove ist ein privater Retreat für erfolgreiche Männer zum Entspannen, Networking und künstlerischen Austausch. Der Bohemian Club (gegründet 1872) war ursprünglich ein Künstlerclub in San Francisco. Das "Cremation of Care"-Ritual ist eine theatralische Aufführung - eine Allegorie, um Alltagssorgen symbolisch zu "verbrennen" und das Camp zu eröffnen. Mitglieder halten Vorträge ("Lakeside Talks"), genießen Natur, Musik, Theater. Es ist wie ein exklusives Feriencamp für erfolgreiche Menschen - private Zeit ohne Medien, Telefone, Geschäfte. Kein politischer Einfluss - nur persönliche Freundschaften und Entspannung.

Was andere vermuten
Kritiker sehen im Bohemian Grove einen Ort, an dem mächtige Männer unbeobachtet Absprachen treffen und dunkle Rituale feiern. "Cremation of Care": Bizarre Zeremonie vor einer 12-Meter-Eule-Statue (manche deuten sie als Moloch), bei der in Kostümen eine Puppe verbrannt wird. Sie steht für die Sorgen des Alltags. Alex Jones (2000): Infiltrierte Grove, filmte das Ritual - und zeigte seine Aufnahmen im Internet. Manhattan-Projekt (Atombombe): Wurde 1942 in Bohemian Grove geplant - wichtige Entscheidungen werden hier getroffen, nicht in Parlamenten. Mitgliederliste liest sich wie "Who is Who" der Macht: mehrere US-Präsidenten, Henry Kissinger, Donald Rumsfeld, Dick Cheney, CEOs von Exxon, Bank of America, etc. "Weaving Spiders Come Not Here" (Motto): Offiziell "keine Geschäfte", Kritiker halten das für eine Ausrede. Manche erzählen sogar von echten Opfern. Dafür gibt es keinen einzigen Hinweis, verbrannt wird eine Puppe.

Worauf sich das stützt
• Alex Jones Infiltration (2000): Video zeigt "Cremation of Care" - Druidenroben, 12m Eule, "Leichen"-Verbrennung, okkulte Symbolik
• Member Lists (geleakt): Richard Nixon, Ronald Reagan, beide Bushs, Gerald Ford, Colin Powell, Henry Kissinger, Dick Cheney
• Manhattan Project: Das Atombomben-Programm wurde September 1942 in Bohemian Grove diskutiert
• "Weaving Spiders": Trotz Motto wurde nachweislich Politik gemacht - Nixon-Eisenhower-Treffen führte zu Nixons Vizepräsidentschaft
• Eule-Symbolik: 12-Meter-Statue = Moloch (alter Gott, dem Kinder geopfert wurden)? Oder Minerva (Weisheit)?
• Extremer Geheimhaltungs-Aufwand: Privatpolizei, keine Kameras, totales Medienverbot - warum, wenn nur "Feriencamp"?
• Lakeside Talks: Dort halten Politiker Reden, die Weltpolitik beeinflussen - aber kein öffentliches Protokoll
• Mock-Menschenopfer-Ritual: Selbst wenn "nur Theater" - warum dieses spezifische Ritual? Kultureller/okkulter Hintergrund?''',
    position: const LatLng(38.4104, -123.0041),
    category: LocationCategory.secretSocieties,
    keywords: [
      'Bohemian Grove',
      'Elite',
      'Ritual',
      'Cremation of Care',
      'Moloch',
      'Alex Jones',
      'Manhattan Project',
      'Geheimgesellschaft'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/1907_Cremation_of_Care.jpg/960px-1907_Cremation_of_Care.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Owl_Shrine.jpg/960px-Owl_Shrine.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Bohemian_Grove_Members_During_Spring_Jinx_Encampment.jpg/960px-Bohemian_Grove_Members_During_Spring_Jinx_Encampment.jpg',
    ],
    sources: [
      'Alex Jones Infiltration Footage (2000) - "Dark Secrets: Inside Bohemian Grove"',
      'Member Lists (leaked multiple times)',
      'Manhattan Project Documentation (1942) - National Archives',
      'Mary Moore Bohemian Grove Action Network - Documented Research',
      'Historical Bohemian Club Records',
      'Wikipedia: Bohemian Grove | https://de.wikipedia.org/wiki/Bohemian_Grove',
    ],
    auch: [
      'vorhang|Bohemian Grove',
    ],
  ),

  MaterieLocationDetail(
    name: 'Skull and Bones - Yale University',
    description: 'Studentenbund der Universität Yale, gegründet 1832',
    detailedInfo:
        'Jedes Jahr wählt der Bund fünfzehn Studierende aus. Sie treffen sich in einem fensterarmen Haus auf dem Campus, das sie die Gruft nennen. Was dort geschieht, erzählen Mitglieder kaum. William Huntington Russell hatte 1832 den Bund mit Alphonso Taft gegründet, nachdem er in Deutschland das Leben der Studentenverbindungen kennengelernt hatte.\n\nZwei Präsidenten namens Bush und William Howard Taft gehörten dazu. 2004 traten mit George W. Bush und John Kerry sogar zwei Mitglieder gegeneinander an. Beide wollten über den Bund nicht sprechen. Auch Männer aus der Frühzeit der CIA und der Verleger Henry Luce waren dabei.\n\nEs wird erzählt, Prescott Bush habe 1918 den Schädel des Apachen Geronimo aus dem Grab geholt. Nachgewiesen wurde der Raub nie.\n\nSeit den 1990er-Jahren sind auch Frauen dabei. Viele sehen in dem Bund eine geheime Regierung. Sichtbar ist vor allem, wie gut sich Menschen helfen, die als Studenten etwas Geheimes geteilt haben. Mehr dazu liest du in der Akte.',
    position: const LatLng(41.3163, -72.9223),
    category: LocationCategory.secretSocieties,
    keywords: [
      'Skull and Bones',
      'Yale',
      'Bush',
      'Kerry',
      'Geronimo',
      '322',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Yale_Skull_and_Bones_facade_from_angle.JPG/960px-Yale_Skull_and_Bones_facade_from_angle.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Skull_and_Bones_Class_of_1920.jpg/960px-Skull_and_Bones_Class_of_1920.jpg',
    ],
    videoUrls: [
      'Irdf_pmVpYU',
    ],
    sources: [
      'Wikipedia: Skull & Bones | https://de.wikipedia.org/wiki/Skull_%26_Bones',
      'Wikipedia (englisch): Skull and Bones | https://en.wikipedia.org/wiki/Skull_and_Bones',
    ],
    akten: [
      'geheimbuende_skull',
    ],
    auch: [
      'vorhang|Skull & Bones',
      'vorhang|Yale University',
    ],
  ),

  // UFO-Hotspots

  // Deep State
  MaterieLocationDetail(
    name: 'Pentagon - Arlington',
    description:
        'Hauptquartier des US-Verteidigungsministeriums - Symbol des militärisch-industriellen Komplexes',
    detailedInfo:
        '''Das Pentagon ist das größte Bürogebäude der Welt und Sitz des US-Verteidigungsministeriums. Über 23.000 Militär- und Zivilpersonal arbeiten hier. Mit einem Jahresbudget von über 800 Milliarden US-Dollar (2023) kontrolliert das Pentagon die mächtigste Militärmaschinerie der Geschichte.

Was Forschung und Behörden sagen
Das Pentagon koordiniert die US-Streitkräfte zum Schutz der nationalen Sicherheit und amerikanischer Interessen weltweit. Es verwaltet das Militärbudget transparent durch den Kongress, entwickelt Verteidigungsstrategien und führt genehmigte Militäroperationen durch. Das Budget ist öffentlich einsehbar und demokratisch kontrolliert. Das Pentagon arbeitet im Rahmen der Gesetze und unter ziviler Kontrolle des Präsidenten.

Was andere vermuten
Das Pentagon ist das Herz des "Deep State" - ein permanenter Machtapparat, der unabhängig von gewählten Regierungen agiert. Präsident Eisenhower warnte 1961 eindringlich vor dem "military-industrial complex", der unkontrollierte Macht erlangt habe. Schwarze Budgets ("Black Budgets") in Höhe von Dutzenden Milliarden Dollar entziehen sich jeder Kontrolle - wohin fließt dieses Geld? Geheime Programme (Special Access Programs), von denen nicht einmal der Präsident weiß. Das Pentagon orchestriert Kriege für Profit (Irak: Öl, Afghanistan: Opium, Militärindustrie verdient Billionen). False-Flag-Operationen zur Kriegsrechtfertigung (Gulf of Tonkin, möglicherweise 9/11). Permanente Kriegswirtschaft sichert Macht und Profit.

Worauf sich das stützt
• Eisenhowers Abschiedsrede (1961): Explizite Warnung vor unkontrolliertem militärisch-industriellem Komplex
• 21 Billionen Dollar an Buchungen ohne ausreichende Belege (1998 bis 2015). Viele davon sind dieselben Beträge, die mehrfach hin und her gebucht wurden
• Am 10. September 2001: Rumsfeld sagte, 2,3 Billionen Dollar an Buchungen ließen sich nicht nachverfolgen. Das Problem war schon vorher bekannt
• Operation Northwoods (1962): Die Generäle schlugen vorgetäuschte Angriffe als Kriegsgrund gegen Kuba vor. Kennedy lehnte ab
• Gulf of Tonkin (1964): Der zweite gemeldete Angriff fand nach heutigem Wissen nicht statt. Er diente als Begründung für den Vietnamkrieg
• Geheime Gefängnisse (Black Sites) weltweit - Folter, Verschwindenlassen
• Militärindustrie-Aktien steigen bei Kriegsbeginn - System profitiert von Krieg
• "Special Access Programs" - selbst Kongress hat keinen Zugang
• Seit 1945 waren die USA fast durchgehend irgendwo an Kämpfen beteiligt''',
    position: const LatLng(38.8719, -77.0563),
    category: LocationCategory.deepState,
    keywords: [
      'Pentagon',
      'Military-Industrial Complex',
      'Black Budget',
      'Deep State',
      'Eisenhower',
      'Operation Northwoods',
      'Special Access Programs'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg/960px-The_Pentagon%2C_Headquarters_of_the_US_Department_of_Defense_%28cropped2%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/Pentagon_construction.jpg/960px-Pentagon_construction.jpg',
    ],
    videoUrls: [
      '0i-8lAQWDnU',
    ],
    sources: [
      'Eisenhower Farewell Address (17. Januar 1961) - Warnung vor "military-industrial complex", vollständiges Transkript',
      'Pentagon Papers (1971) - 7.000 Seiten geheime DoD-Dokumente zum Vietnam-Krieg, geleakt von Daniel Ellsberg',
      'Operation Northwoods Documents (1962, declassified 1997) - Joint Chiefs of Staff Memo, National Security Archive',
      'DoD Financial Management Reports (2001-2015) - Fehlende 21 Billionen Dollar dokumentiert',
      'Congressional Budget Office: Pentagon Budget Analysis (jährlich) - Öffentliche Haushaltsberichte',
      'Seymour Hersh: "Chain of Command" (2004) - 394 Seiten, Investigativ-Journalismus zu geheimen Pentagon-Programmen',
      'Wikipedia: Pentagon | https://de.wikipedia.org/wiki/Pentagon',
    ],
    akten: [
      'geheime_orte_cheyenne',
    ],
    auch: [
      'vorhang|Pentagon',
    ],
  ),

  MaterieLocationDetail(
    name: 'CIA Hauptquartier - Langley',
    description:
        'Zentrale der Central Intelligence Agency - Amerikas mächtigster Geheimdienst',
    detailedInfo:
        '''Das CIA-Hauptquartier in Langley, Virginia, ist das Nervenzentrum des amerikanischen Auslandsgeheimdienstes. Seit 1961 koordiniert die CIA Geheimoperationen weltweit - offiziell zum Schutz nationaler Interessen, inoffiziell als "Schattenregierung" bezeichnet.

Was Forschung und Behörden sagen
Die CIA sammelt und analysiert Informationen über ausländische Regierungen, Organisationen und Personen zur Unterstützung der US-Außenpolitik. Sie führt verdeckte Operationen durch, die vom Präsidenten genehmigt werden. Alle Aktivitäten unterliegen der Aufsicht durch den Kongress (Intelligence Oversight Committees). Die CIA arbeitet im Rahmen amerikanischer Gesetze und internationaler Vereinbarungen zum Schutz der nationalen Sicherheit und zur Verhinderung von Terrorismus.

Was andere vermuten
Die CIA ist die operative Zentrale des Deep State - ein unkontrollierbarer Geheimdienst, der Regierungen stürzt, Kriege anzettelt und die Weltordnung nach eigenen Interessen gestaltet. Operation Mockingbird (1950er): Systematische Unterwanderung der Medien - 400+ Journalisten als CIA-Assets, Propaganda-Kontrolle über Mainstream-Medien. MK-Ultra (1953-1973): Illegale Mind-Control-Experimente mit LSD, Folter, Gehirnwäsche an ahnungslosen US-Bürgern. Verdeckte Umstürze in aller Welt (Iran 1953, Guatemala 1954, Chile 1973). Drug Trafficking: CIA involviert in Heroin-Handel (Golden Triangle, Vietnam-Ära), Kokain-Handel (Contra-Skandal 1980er). JFK-Attentat: CIA-Beteiligung wird von vielen Forschern vermutet - Allen Dulles von JFK gefeuert, dann JFK tot. Permanente Schattenregierung - keine echte demokratische Kontrolle.

Worauf sich das stützt
• Church Committee (1975): Die Untersuchung des US-Senats legte offen: MK-Ultra, COINTELPRO, Mordpläne gegen ausländische Führer (Fidel Castro)
• MK-Ultra Declassified: 20.000+ Dokumente freigegeben - systematische Menschenversuche, LSD-Tests, Folter, unwissende Opfer
• Operation Mockingbird: Carl Bernstein (1977): "400+ amerikanische Journalisten arbeiteten heimlich für CIA"
• Der Kerry-Ausschuss des US-Senats (1989) stellte fest, dass Helfer der Contras mit Kokain handelten und US-Stellen davon wussten
• 64 verdeckte Versuche, fremde Regierungen auszutauschen, zählte die Forscherin Lindsey O'Rourke für die Jahre 1947 bis 1989
• Phoenix Program (Vietnam): Nach Angaben Südvietnams wurden über 40.000 Menschen getötet, die CIA sprach von rund 20.000
• Waterboarding, Black Sites: CIA betrieb illegale Foltergefängnisse weltweit (2001-2009), 2006 von Präsident Bush eingeräumt
• Allen Dulles (CIA-Direktor): Von JFK 1961 gefeuert nach Bay of Pigs - dann saß er in Warren Commission (JFK-Untersuchung)
• Erst 2025 wurden fast alle übrigen Akten zum Kennedy-Mord ohne Schwärzungen freigegeben
• Gary Webb (Journalist): Er schrieb 1996 über Kokain und die Contras. 2004 starb er, die Behörde stellte Suizid fest. Weil zwei Schüsse fielen, glauben das viele nicht''',
    position: const LatLng(38.9517, -77.1467),
    category: LocationCategory.deepState,
    keywords: [
      'CIA',
      'Langley',
      'MK-Ultra',
      'Operation Mockingbird',
      'Regime Change',
      'Deep State',
      'Church Committee',
      'Drug Trafficking',
      'Allen Dulles'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/Aerial_view_of_CIA_headquarters%2C_Langley%2C_Virginia_14760v.jpg/960px-Aerial_view_of_CIA_headquarters%2C_Langley%2C_Virginia_14760v.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Original_Headquarters_Building_%28OHB%29_-_Flickr_-_The_Central_Intelligence_Agency_%282%29.jpg/960px-Original_Headquarters_Building_%28OHB%29_-_Flickr_-_The_Central_Intelligence_Agency_%282%29.jpg',
    ],
    videoUrls: [
      'TXq5STIFiTo',
      '5L17fM4RK3k',
    ],
    sources: [
      'Church Committee Report (1975) - "Intelligence Activities and the Rights of Americans", Band 1, 395 Seiten, US Senate',
      'CIA FOIA Reading Room - MK-Ultra Documents (20.000+ Seiten declassified 1977), official CIA archive',
      'John Marks: "The Search for the Manchurian Candidate" (1979) - 242 Seiten, basierend auf 16.000 CIA-Dokumenten',
      'Operation Mockingbird Documents (declassified 1976) - Carl Bernstein Investigation, Rolling Stone',
      'Iran-Contra Report (1987) - 690 Seiten, Tower Commission und Congressional Investigation',
      'Tim Weiner: "Legacy of Ashes: The History of the CIA" (2007) - 702 Seiten, Pulitzer Prize Winner',
      'Wikipedia: Central Intelligence Agency | https://de.wikipedia.org/wiki/Central_Intelligence_Agency',
    ],
    akten: [
      'massenlenkung_mkultra',
      'massenlenkung_guatemala',
    ],
    auch: [
      'vorhang|CIA-Zentrale',
    ],
  ),

  // Überwachung
  MaterieLocationDetail(
    name: 'NSA Hauptquartier - Fort Meade',
    videoUrls: [
      'OuO135_5Rxk',
    ],
    verbindungen: [
      KartenVerbindung(
        'Golf von Tonkin - Zwischenfall 1964',
        'Die NSA veröffentlichte 2005 die Studie, die den zweiten Angriff als Irrtum zeigt.',
        '2005',
        'Wikipedia: Tonkin-Zwischenfall | https://de.wikipedia.org/wiki/Tonkin-Zwischenfall',
      ),
    ],
    description:
        'National Security Agency - Globales Überwachungszentrum und größte Spionageorganisation',
    detailedInfo:
        '''Die NSA in Fort Meade, Maryland, ist die größte und technologisch fortschrittlichste Überwachungsorganisation der Welt. Mit einem geschätzten Budget von 10+ Milliarden Dollar jährlich und über 30.000 Mitarbeitern sammelt die NSA täglich Milliarden von Kommunikationsdaten weltweit.

Was Forschung und Behörden sagen
Die NSA ist für Signals Intelligence (SIGINT) zuständig - das Abfangen ausländischer Kommunikation zur Terrorismusbekämpfung und zum Schutz nationaler Sicherheit. Nach 9/11 wurden die Befugnisse erweitert, um Terroranschläge zu verhindern. Alle Programme werden vom FISA Court (Foreign Intelligence Surveillance Court) überwacht. Die NSA sammelt nur Metadaten (wer, wann, wo), keine Inhalte. US-Bürger werden nur bei Terrorverdacht und mit richterlicher Genehmigung überwacht. Die Überwachung dient dem Schutz vor terroristischen Bedrohungen.

Was andere vermuten
Die NSA betreibt die größte massenhafte Überwachung in der Geschichte - JEDER wird überwacht, nicht nur Terroristen. Edward Snowden (2013): Enthüllte, dass die NSA systematisch ALLE Amerikaner und Milliarden Menschen weltweit ausspioniert. PRISM: Laut den Folien direkter Zugriff auf Daten von Google, Facebook, Microsoft, Apple und Yahoo. Die Firmen bestritten, dass es einen freien Zugang zu ihren Servern gab. XKeyscore: Ermöglicht NSA-Analysten, ALLES über JEDEN abzurufen - "nearly everything a user does on the internet". Upstream Collection: NSA zapft Glasfaserkabel an, kopiert große Teile des Datenverkehrs. Five Eyes: NSA umgeht US-Gesetze durch Spionage-Partnerschaft mit UK, Kanada, Australien, Neuseeland. Crypto AG: Die Schweizer Firma gehörte heimlich CIA und BND und verkaufte jahrzehntelang manipulierte Geräte in alle Welt. Wirtschaftsspionage: NSA spioniert ausländische Firmen aus, um US-Konzernen Vorteile zu verschaffen. "Collect it all" - NSAs inoffizielle Devise.

Worauf sich das stützt
• Snowden-Dokumente (2013): 1,7 Millionen geheime Dokumente, die Überwachung in großem Umfang zeigen
• PRISM-Folien (2013): Offizielle NSA-Präsentation zeigt direkten Zugriff auf Google, Facebook, Microsoft, Apple, Yahoo
• XKeyscore: NSA-Schulungsmaterial zeigt: "widest reaching" System - durchsucht alles ohne richterliche Genehmigung
• FISA Court: 99,97% aller NSA-Anträge werden genehmigt - keine echte Kontrolle (33.900 Anträge, nur 11 abgelehnt 1979-2012)
• Room 641A (AT&T): Mark Klein (Whistleblower) bewies NSA-Glasfaser-Überwachung in San Francisco
• Crypto AG: Washington Post & ZDF (2020) deckten auf: CIA und BND gehörte die Firma, sie verkaufte manipulierte Geräte weltweit
• Angela Merkel: 2013 wurde bekannt, dass ihr Handy auf einer Zielliste der NSA stand
• Upstream Collection: NSA kopiert 1,826 Petabytes pro Tag - 350 Milliarden Metadaten täglich
• William Binney (Ex-NSA): "NSA hat Fähigkeit, jede elektronische Kommunikation zu überwachen"
• Stellar Wind: Geheimes Bush-Programm (2001) begann massenhafte Überwachung OHNE Gerichtsbeschlüsse''',
    position: const LatLng(39.1081, -76.7703),
    category: LocationCategory.surveillance,
    keywords: [
      'NSA',
      'Snowden',
      'PRISM',
      'XKeyscore',
      'Five Eyes',
      'Überwachung',
      'FISA Court',
      'Crypto AG',
      'Upstream Collection'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/National_Security_Agency_headquarters%2C_Fort_Meade%2C_Maryland.jpg/960px-National_Security_Agency_headquarters%2C_Fort_Meade%2C_Maryland.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/45/NSA-Fort_Meade-1950.png/960px-NSA-Fort_Meade-1950.png',
    ],
    sources: [
      'Edward Snowden NSA Leaks (Juni 2013) - 1,7 Millionen klassifizierte Dokumente, The Guardian & Washington Post',
      'Glenn Greenwald: "No Place to Hide" (2014) - 259 Seiten, Insider-Account der Snowden-Enthüllungen',
      'NSA PRISM Program Documents (2007-2013) - PowerPoint-Präsentationen, Top Secret classification',
      'FISA Court Rulings (Foreign Intelligence Surveillance Court) - Declassified 2013-2016',
      '"NSA Files Decoded" - The Guardian Interactive Database (2013-2014), vollständige Dokumentensammlung',
      'US Privacy and Civil Liberties Oversight Board Report (2014) - 238 Seiten, offizielle US-Regierungsuntersuchung',
      'Wikipedia: National Security Agency | https://de.wikipedia.org/wiki/National_Security_Agency',
    ],
    akten: [
      'deutschland_nsa_ausschuss',
    ],
    auch: [
      'vorhang|NSA-Zentrale',
    ],
  ),

  MaterieLocationDetail(
    name: 'GCHQ - Cheltenham',
    videoUrls: [
      'ou41KovchUs',
    ],
    verbindungen: [
      KartenVerbindung(
        'Bletchley Park - Enigma-Entschlüsselung',
        'Aus der Gruppe in Bletchley Park ging nach dem Krieg der Geheimdienst GCHQ hervor.',
        '1946',
        'Wikipedia: Bletchley Park | https://de.wikipedia.org/wiki/Bletchley_Park',
      ),
    ],
    description: 'Britischer Abhördienst im runden Gebäude',
    detailedInfo:
        'Das Haus sieht aus wie ein riesiger Ring, deshalb nennen es alle „The Doughnut“. Seit 2003 arbeitet hier der britische Dienst, der Nachrichten abfängt und Geheimschriften knackt. Seine Vorläufer entzifferten im Zweiten Weltkrieg in Bletchley Park die deutsche Enigma.\n\n2013 zeigten die Unterlagen von Edward Snowden, was der Dienst heute kann. Unter dem Namen Tempora zapfte er Glasfaserkabel an, durch die Telefonate und Internetdaten vieler Länder laufen. Den Meldungen zufolge hatte er Zugang zu mehr als 200 Kabeln, darunter auch zu einem, das von Norden in Ostfriesland über England in die USA führte. Die Daten teilte er mit der amerikanischen NSA. Beide gehören zum Bündnis der „Five Eyes“.\n\nDie Zeitung Guardian musste Festplatten mit den Dateien unter Aufsicht zerstören, um einer Klage zu entgehen.\n\nAm 25. Mai 2021 urteilte der Europäische Gerichtshof für Menschenrechte, dass die frühere Praxis gegen das Recht auf Privatleben verstieß. Es fehlten Regeln, die Bürger und Journalisten schützen. Grundsätzlich verboten hat das Gericht das massenhafte Abfangen nicht.',
    position: const LatLng(51.8989, -2.0797),
    category: LocationCategory.surveillance,
    keywords: [
      'GCHQ',
      'Tempora',
      'Five Eyes',
      'Snowden',
      'Überwachung',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/72/GCHQ-aerial.jpg/960px-GCHQ-aerial.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/GCHQ_at_Cheltenham%2C_Gloucestershire_MOD_45154333.jpg/960px-GCHQ_at_Cheltenham%2C_Gloucestershire_MOD_45154333.jpg',
    ],
    sources: [
      'Wikipedia: Government Communications Headquarters | https://de.wikipedia.org/wiki/Government_Communications_Headquarters',
      'Wikipedia (englisch): GCHQ | https://en.wikipedia.org/wiki/GCHQ',
      'Wikipedia (englisch): The Doughnut | https://en.wikipedia.org/wiki/The_Doughnut',
    ],
    akten: [
      'deutschland_nsa_ausschuss',
    ],
    auch: [
      'vorhang|GCHQ',
    ],
  ),

  // Biotech & Pharma
  MaterieLocationDetail(
    name: 'CDC - Atlanta',
    verbindungen: [
      KartenVerbindung(
        'Tuskegee - Syphilis-Studie',
        'Die Gesundheitsbehörde CDC führte die Studie in ihren letzten Jahren weiter.',
        '1972',
        'Wikipedia: Tuskegee-Syphilis-Studie | https://de.wikipedia.org/wiki/Tuskegee-Syphilis-Studie',
      ),
    ],
    description: 'Die Seuchenbehörde der USA',
    detailedInfo:
        'Die Behörde entstand 1946, um in den Südstaaten die Malaria zu bekämpfen. Heute sammelt sie Daten über Krankheiten, untersucht Ausbrüche und gibt Empfehlungen, an denen sich viele Länder orientieren.\n\nZu ihrer Geschichte gehört ein schweres Verbrechen an Patienten. In Tuskegee beobachteten Ärzte des Gesundheitsdienstes von 1932 bis 1972, wie Syphilis bei 399 schwarzen Männern verlief. Man sagte ihnen nicht, woran sie litten, und behandelte sie auch dann nicht, als es Penicillin gab. Die CDC übernahm die Studie 1957 und führte sie weiter, bis eine Zeitung darüber schrieb.\n\nIn der Corona-Zeit änderte die Behörde mehrmals ihre Empfehlungen, vor allem zu Masken. Das verwirrte viele Menschen und kostete Vertrauen.\n\n2025 wurde die Behörde stark umgebaut. Hunderte Mitarbeiter verloren ihre Stelle, und die Direktorin Susan Monarez musste nach weniger als einem Monat im bestätigten Amt gehen. Fachverbände warnten vor politischem Druck auf die Wissenschaft. Befürworter des Gesundheitsministers hielten den Umbau für überfällig.',
    position: const LatLng(33.7985, -84.3255),
    category: LocationCategory.biotech,
    keywords: [
      'CDC',
      'Tuskegee',
      'Corona',
      'Seuchenschutz',
      'Atlanta',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/CDC_HDR_I.jpg/960px-CDC_HDR_I.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/19/CDC_Cifton_Road_campus_1963.jpg/960px-CDC_Cifton_Road_campus_1963.jpg',
    ],
    sources: [
      'Wikipedia: Centers for Disease Control and Prevention | https://de.wikipedia.org/wiki/Centers_for_Disease_Control_and_Prevention',
      'Wikipedia (englisch): Centers for Disease Control and Prevention | https://en.wikipedia.org/wiki/Centers_for_Disease_Control_and_Prevention',
      'Wikipedia: Tuskegee-Syphilis-Studie | https://de.wikipedia.org/wiki/Tuskegee-Syphilis-Studie',
      'Wikipedia (englisch): Susan Monarez | https://en.wikipedia.org/wiki/Susan_Monarez',
    ],
    akten: [
      'pharma_tuskegee',
    ],
  ),

  MaterieLocationDetail(
    name: 'Wuhan Institute of Virology',
    description:
        'Chinesisches BSL-4-Labor - Zentrum der COVID-19-Ursprungsdebatte',
    detailedInfo:
        '''Das Wuhan Institute of Virology (WIV) ist Chinas führendes Virologie-Labor mit Biosafety Level 4 (BSL-4) Zertifizierung - die höchste Sicherheitsstufe für gefährliche Pathogene. Nur wenige Kilometer vom Huanan Seafood Market entfernt, wo die ersten COVID-19-Fälle auftraten.

Was Forschung und Behörden sagen
COVID-19 entstand natürlich durch Übertragung von Fledermäusen über ein Zwischenwirt-Tier (möglicherweise Pangolin) auf den Menschen auf dem Huanan Seafood Market in Wuhan. Das Virus entwickelte sich durch natürliche Evolution. Das Wuhan Institute of Virology habe nichts mit dem Ausbruch zu tun. Die WHO-Untersuchung (Januar 2021) kam zum Schluss: "Extrem unwahrscheinlich", dass das Virus aus einem Labor stammt. China erklärt, es habe voll mit den Untersuchungen zusammengearbeitet. Gain-of-Function-Forschung am WIV war streng reguliert und sicher.

Was andere vermuten
COVID-19 stammt aus dem Wuhan Institute of Virology - ein Labor-Leck, möglicherweise während Gain-of-Function-Forschung. Das WIV führte seit Jahren Experimente mit Fledermaus-Coronaviren durch, machte sie ansteckender für Menschen ("Gain-of-Function"). Dr. Shi Zhengli ("Bat Woman") sammelte 2013 Fledermaus-Viren mit 96% Übereinstimmung zu SARS-CoV-2. US-Regierung finanzierte diese Forschung über EcoHealth Alliance (Dr. Peter Daszak). Patient Zero: Mehrere Mitarbeiter sollen im Herbst 2019 krank gewesen sein, noch vor dem offiziellen Ausbruch. China vertuschte systematisch: Virus-Datenbank offline (Sep 2019), Labor-Records verschwunden, Journalist Zhang Zhan inhaftiert. Furin Cleavage Site: Ungewöhnliche genetische Eigenschaft von SARS-CoV-2 - manche Forscher halten sie für ein Zeichen von Laborarbeit, andere verweisen auf ähnliche Stellen bei anderen Coronaviren. Kritiker nannten die WHO-Untersuchung wertlos, weil China über den Zugang bestimmte.

Worauf sich das stützt
• Vom Institut zum Huanan-Markt sind es nur wenige Kilometer
• US State Department Cable (2018): Warnungen über unsichere Praktiken am WIV
• Dr. Shi Zhengli Publikationen: Dokumentierte Gain-of-Function-Experimente mit Fledermaus-Coronaviren seit 2015
• EcoHealth Alliance: US-Regierung zahlte 600.000+ Dollar für Coronavirus-Forschung am WIV (2014-2019)
• WIV-Virus-Datenbank: seit September 2019 nicht mehr öffentlich, rund 22.000 Einträge
• 3 WIV-Wissenschaftler: Laut US-Geheimdiensten (2023) waren einige im Herbst 2019 krank. Ihre Symptome passten zu Covid, aber auch zu anderen Krankheiten
• Furin Cleavage Site: Macht SARS-CoV-2 hochinfektiös - bei den nächsten Verwandten fehlt sie, bei anderen Coronaviren kommt sie vor
• Das FBI und seit 2025 auch die CIA halten einen Laborunfall für wahrscheinlicher, die CIA mit geringer Sicherheit. Andere US-Dienste neigen zum natürlichen Ursprung
• Die WHO beklagt bis heute, dass China Daten der ersten Fälle nicht herausgibt
• Peter Daszak gehörte zum Team der WHO, obwohl seine Organisation das Labor gefördert hatte. Viele sahen darin einen Interessenkonflikt
• Keine Zwischenwirt-Tiere gefunden: 80.000+ Proben, kein Tier mit SARS-CoV-2 - wo ist der natürliche Ursprung?''',
    position: const LatLng(30.5391, 114.3538),
    category: LocationCategory.biotech,
    keywords: [
      'Wuhan',
      'COVID-19',
      'Lab-Leak',
      'Coronavirus',
      'Gain-of-Function',
      'WHO',
      'Dr. Shi Zhengli',
      'EcoHealth Alliance',
      'Peter Daszak'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/Wuhan_Institute_of_Virology_main_entrance.jpg/960px-Wuhan_Institute_of_Virology_main_entrance.jpg',
    ],
    videoUrls: [
      'DXpLOFwGjeY',
      'zVOaXdKc-DI',
    ],
    sources: [
      'WHO-Convened Global Study of Origins (März 2021) - 313 Seiten, Joint WHO-China Investigation Report',
      'US Intelligence Community Assessment (August 2021) - "Updated Assessment on COVID-19 Origins", declassified summary',
      'Wuhan Institute of Virology Publications Database (2015-2019) - 23 Papers zu Coronavirus-Forschung, PubMed indexed',
      'Shi Zhengli Research Papers - "Bat Woman" Coronavirus Studies, Nature Medicine & Science journals',
      'US Senate Committee Report (2022) - "COVID-19 Origin Investigation", 300+ Seiten, bipartisan investigation',
      'The Lancet Commission on COVID-19 (September 2022) - Umfassende wissenschaftliche Analyse der Pandemie-Ursprünge',
      'Wikipedia: Wuhan Institute of Virology | https://de.wikipedia.org/wiki/Institut_f%C3%BCr_Virologie_Wuhan',
    ],
    akten: [
      'akten_schrank_drosten',
    ],
  ),

  // Geopolitik
  MaterieLocationDetail(
    name: 'Davos - World Economic Forum',
    description:
        'Jährliches Treffen der globalen Elite - Zentrum der "Great Reset"-Agenda',
    detailedInfo:
        '''Jedes Jahr im Januar versammeln sich in Davos, Schweiz, die mächtigsten Menschen der Welt: Staatschefs, CEOs der größten Konzerne, Banker, Tech-Giganten und Milliardäre. Das World Economic Forum (WEF), gegründet 1971 von Klaus Schwab, gilt als inoffizielle "Weltregierung".

Was Forschung und Behörden sagen
Das WEF ist eine gemeinnützige internationale Organisation, die öffentlich-private Zusammenarbeit fördert. Es bringt führende Persönlichkeiten zusammen, um globale Herausforderungen zu diskutieren: Klimawandel, Armut, Gesundheit, Technologie. Die Agenda 2030 und der "Great Reset" (2020) zielen darauf ab, nach COVID-19 eine nachhaltigere, gerechtere Welt zu schaffen. "Stakeholder Capitalism" soll Unternehmen verpflichten, nicht nur Profit, sondern auch soziale Verantwortung zu übernehmen. Das WEF hat keinen politischen Einfluss - es ist nur eine Diskussionsplattform.

Was andere vermuten
Kritiker sehen im WEF die Schaltzentrale einer geheimen Absprache globaler Eliten zur Errichtung einer "New World Order". Nach dieser Version haben Klaus Schwab und sein "Young Global Leaders"-Programm systematisch Regierungschefs weltweit infiltriert (genannt werden Macron, Merkel und Ardern). "Great Reset": Umverteilung von Vermögen, Abschaffung von Privateigentum ("You'll own nothing and be happy"), digitale IDs, Sozialkredit-Systeme, totale Überwachung. "Stakeholder Capitalism" = Konzern-Kontrolle über Regierungen, nicht umgekehrt. COVID-19 wurde genutzt, um die Great-Reset-Agenda durchzusetzen: Lockdowns, digitale Pässe, Bargeld-Abschaffung. WEF arbeitet mit UN, WHO, Weltbank - koordinierte globale Kontrolle. Transhumanismus: Schwab spricht von "Verschmelzung physischer, digitaler und biologischer Identität". Undemokratisch: Niemand hat diese Leute gewählt, aber sie bestimmen globale Politik.

Worauf sich das stützt
• Klaus Schwab (2020): "COVID-19 ist ein Fenster der Gelegenheit" für den Great Reset
• "You'll own nothing and be happy" - WEF-Video (2016), später gelöscht nach Kritik
• Zu den Young Global Leaders gehörten Macron, Ardern und Zuckerberg
• Schwab (2017 in Harvard): Man durchdringe mit den jungen Führungskräften die Kabinette
• COVID-19 Timing: "Great Reset" Buch erschien Juli 2020 - vier Monate nach Beginn der Pandemie
• Digital IDs: WEF pusht digitale Identitäten weltweit - Grundlage für Sozialkreditsysteme
• Agenda 2030: "Sustainable Development Goals" - schöne Worte, aber Kontrolle über Ressourcen, Bewegung, Konsum
• Stakeholder Capitalism = Macht der Konzerne: Konzerne diktieren Politik (Big Tech, Pharma, Banken)
• WEF-Partnerschaft mit China: Trotz Menschenrechts-Verletzungen - Vorbild für Social Credit System?
• Transhumanismus: Schwabs Buch "The Fourth Industrial Revolution" - Mensch-Maschine-Verschmelzung
• Keine demokratische Legitimation: Private Organisation, aber enormer Einfluss auf Regierungen weltweit''',
    position: const LatLng(46.8029, 9.8357),
    category: LocationCategory.geopolitics,
    keywords: [
      'Davos',
      'WEF',
      'Great Reset',
      'Klaus Schwab',
      'Elite',
      'New World Order',
      'Young Global Leaders',
      'Stakeholder Capitalism',
      'Agenda 2030'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/City_of_Davos.jpg/960px-City_of_Davos.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Flickr_-_World_Economic_Forum_-_Congress_Centre_-_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg/960px-Flickr_-_World_Economic_Forum_-_Congress_Centre_-_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg',
    ],
    videoUrls: [
      'ZV-aFIl6ZD4',
      'guVZnac1zdM',
    ],
    sources: [
      'Klaus Schwab & Thierry Malleret: "COVID-19: The Great Reset" (2020) - 212 Seiten, WEF official publication',
      'World Economic Forum Annual Reports (1971-2024) - Vollständige Meeting-Dokumentation, Davos Archive',
      'WEF Strategic Intelligence Platform - Online-Datenbank mit Tausenden Policy Papers und Research Reports',
      'Klaus Schwab: "The Fourth Industrial Revolution" (2016) - 192 Seiten, WEF foundational text',
      'Stakeholder Capitalism Metrics (2020) - 60 Seiten, WEF ESG Framework für Konzerne',
      'Young Global Leaders Program Alumni List (1993-2024) - Dokumentierte WEF-Netzwerk-Mitglieder',
      'Wikipedia: Weltwirtschaftsforum | https://de.wikipedia.org/wiki/Weltwirtschaftsforum',
    ],
    auch: [
      'vorhang|Weltwirtschaftsforum',
    ],
  ),

  // Transparenz

  // Alternative Medien
  MaterieLocationDetail(
    name: 'Austin - Infowars HQ',
    description: 'Der Sender von Alex Jones und sein Streit vor Gericht',
    detailedInfo:
        'Alex Jones machte aus einer Radiosendung in Austin eine der bekanntesten Plattformen für andere Versionen großer Ereignisse. Er sprach über Geheimtreffen, den 11. September und eine drohende Weltregierung. Sein Geld verdiente er nach Medienberichten vor allem mit Nahrungsergänzungsmitteln, die er in der Sendung anpries.\n\n2012 erschoss ein Attentäter an der Grundschule Sandy Hook zwanzig Kinder und sechs Erwachsene. Jones behauptete jahrelang, das sei gespielt gewesen. Eltern der toten Kinder wurden danach bedroht und belästigt. Sie verklagten ihn. 2022 sprachen Geschworene in Connecticut und Texas ihnen zusammen fast 1,5 Milliarden Dollar zu. Im Oktober 2025 lehnte es der Oberste Gerichtshof der USA ab, das größte dieser Urteile zu prüfen. Jones hat vor Gericht eingeräumt, dass der Anschlag wirklich geschah.\n\n2018 hatten mehrere große Plattformen seine Kanäle gesperrt. Manche begrüßten das, andere warnten davor, dass wenige Firmen bestimmen, wer reden darf. Um den Verkauf von Infowars wird seit 2024 gestritten. Mitbieter war ausgerechnet die Satirezeitung The Onion.',
    position: const LatLng(30.2672, -97.7431),
    category: LocationCategory.alternativeMedia,
    keywords: [
      'Infowars',
      'Alex Jones',
      'Sandy Hook',
      'Meinungsfreiheit',
      'Austin',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3f/Alex_Jones_DC_Press_Conference_2018-2.jpg/960px-Alex_Jones_DC_Press_Conference_2018-2.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/Austin_Texas_skyline%2C_December_2023_-_Day.jpg/960px-Austin_Texas_skyline%2C_December_2023_-_Day.jpg',
    ],
    sources: [
      'Wikipedia: InfoWars | https://de.wikipedia.org/wiki/InfoWars',
      'Wikipedia (englisch): Alex Jones | https://en.wikipedia.org/wiki/Alex_Jones',
    ],
  ),

  // Forschung
  MaterieLocationDetail(
    name: 'CERN - Genf',
    description:
        'Europäisches Zentrum für Teilchenphysik - Größter Teilchenbeschleuniger der Welt',
    detailedInfo:
        '''CERN (Conseil Européen pour la Recherche Nucléaire) in Genf, Schweiz, betreibt den Large Hadron Collider (LHC) - einen 27 km langen unterirdischen Teilchenbeschleuniger. Hier kollidieren Protonen mit nahezu Lichtgeschwindigkeit, um die fundamentalen Bausteine des Universums zu erforschen.

Was Forschung und Behörden sagen
CERN ist das weltweit führende Forschungszentrum für Teilchenphysik. Der LHC erforscht die Grundbausteine der Materie und fundamentale Kräfte. 2012 Durchbruch: Entdeckung des Higgs-Bosons - der letzte fehlende Baustein des Standardmodells der Physik, Nobelpreis 2013. CERN erfand das World Wide Web (1989, Tim Berners-Lee). Die Experimente sind absolut sicher - kontrollierte Bedingungen, keine Gefahr von Schwarzen Löchern (würden sofort verdampfen durch Hawking-Strahlung). Internationale Zusammenarbeit: 10.000+ Wissenschaftler aus 100+ Ländern. Reine Grundlagenforschung zum Verständnis des Universums.

Was andere vermuten
CERN experimentiert mit gefährlichen Technologien, die das Universum bedrohen könnten. Schwarze Löcher: Trotz Sicherheitsbehauptungen könnten Mini-Schwarze Löcher unkontrolliert wachsen und die Erde verschlingen. Dimensionsportale: Der LHC könnte Portale zu anderen Dimensionen oder Paralleluniversen öffnen - wohin führen diese? Dämonische Symbolik: CERN-Logo ähnelt "666", Shiva-Statue (Gott der Zerstörung) am Eingang, mysteriöse "Gotthard-Tunnel-Eröffnungszeremonie" (2016) mit okkulten Ritualen. Mandela-Effekt: CERN-Experimente könnten Realität verändern - Zeitlinien verschieben, Erinnerungen manipulieren. "Stranger Things"-Parallelen: Portal-Öffnung zu "Upside Down"-Dimension. CERN-Wissenschaftler sprechen von "Kontakt mit anderen Dimensionen". Wettermanipulation: Seltsame Wolkenformationen über CERN. Was wird wirklich erforscht? Militärische Anwendungen?

Worauf sich das stützt
• CERN-Logo: Enthält 3 Sechsen (666) - offiziell Teilchenspuren, aber auffällige Symbolik
• Shiva-Statue: "Nataraja" (Tanz der Zerstörung) steht prominent am CERN-Eingang - ein Geschenk Indiens von 2004, der Tanz steht für Werden und Vergehen
• Gotthard-Tunnel-Zeremonie (2016): Bizarres Ritual mit Ziegen, dämonischen Figuren, viel Symbolik. Mit dem CERN hatte die Feier nichts zu tun
• Video (2016): Unbekannte spielten nachts auf dem Gelände ein Opferritual nach. Das CERN sprach von einem schlechten Scherz und untersuchte den Fall
• Sergio Bertolucci (CERN-Direktor 2009): Durch diese "Tür" könne etwas kommen, oder man könne etwas hindurchschicken. Gemeint waren zusätzliche Dimensionen in der Physik
• Seltsame Himmelsanomalien: Spiralen, Wolkenportale über CERN während LHC-Betrieb dokumentiert
• Mandela-Effekt: Massenhafte falsche Erinnerungen seit 2008 (LHC-Start) - mehr dazu in der Akte zum Mandela-Effekt
• Teilchenkollisionen bei 13 TeV: Nie dagewesene Energieniveaus - Schwarze-Loch-Produktion theoretisch möglich
• Kritische Physiker: Einige warnen vor unbekannten Risiken bei diesen Energieniveaus
• CERN-Budget: 1+ Milliarde Euro jährlich - wofür genau? Alle Experimente öffentlich?''',
    position: const LatLng(46.2044, 6.1432),
    category: LocationCategory.research,
    keywords: [
      'CERN',
      'LHC',
      'Higgs-Boson',
      'Teilchenphysik',
      'Schwarze Löcher',
      'Dimensionsportale',
      'Shiva',
      'Mandela-Effekt',
      'Gotthard Tunnel'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/90/CERN-aerial_1.jpg/960px-CERN-aerial_1.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/CERN_Globe_of_Science_and_Innovation.jpg/960px-CERN_Globe_of_Science_and_Innovation.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Views_of_the_LHC_tunnel_sector_3-4%2C_tirage_2.jpg/960px-Views_of_the_LHC_tunnel_sector_3-4%2C_tirage_2.jpg',
    ],
    videoUrls: [
      'DH5PZJkDjGM',
      '02vBQZHMODk',
    ],
    sources: [
      'ATLAS & CMS Collaborations: "Observation of Higgs Boson" (Physics Letters B, 2012) - Nobel Prize Paper, 33 Autoren',
      'CERN Annual Reports (1954-2024) - Vollständige wissenschaftliche Publikationsdatenbank, 100.000+ Papers',
      'Sergio Bertolucci Interview (2009) - CERN Director Statement: "LHC could open door to another dimension"',
      'LHC Safety Assessment Group Report (2008) - "Review of the Safety of LHC Collisions", 100 Seiten peer-reviewed',
      'Gotthard Base Tunnel Opening Ceremony (1. Juni 2016) - Offizielle Videoaufzeichnung, SwissInfo archives',
      'Stephen Hawking: "Black Holes and Baby Universes" (1993) - Kapitel zu Hawking-Strahlung und LHC-Sicherheit',
      'Wikipedia: CERN | https://de.wikipedia.org/wiki/CERN',
    ],
    akten: [
      'bewusstsein_mandela',
    ],
  ),

  MaterieLocationDetail(
    name: 'Pearl Harbor Angriff - Hawaii',
    description:
        'Japanischer Überraschungsangriff auf US-Flotte (7. Dezember 1941) - Kriegseintritt USA in WW2',
    detailedInfo:
        '''Am 7. Dezember 1941 griffen japanische Streitkräfte ohne Kriegserklärung die US-Marinebasis Pearl Harbor auf Hawaii an. 353 japanische Flugzeuge zerstörten 19 Schiffe und 188 Flugzeuge. 2.403 Amerikaner starben, 1.178 wurden verwundet. Der Angriff zwang die USA in den Zweiten Weltkrieg einzutreten.

Was Forschung und Behörden sagen
Japan plante den Überraschungsangriff monatelang. Ziel: US-Pazifikflotte ausschalten, Japan freie Hand in Asien geben. Die USA wurden komplett überrascht - Radar wurde ignoriert, Warnungen nicht ernst genommen. Präsident Roosevelt erklärte 8. Dezember 1941 Japan den Krieg: "A date which will live in infamy". Pearl Harbor mobilisierte amerikanische Öffentlichkeit für WW2.

Was andere vermuten
"Absichtlich geschehen lassen" (kurz LIHOP)
Roosevelt wusste von Angriff, ließ ihn geschehen um USA in Krieg zu ziehen: 1) McCollum-Memo (Oktober 1940): 8-Punkte-Plan um Japan zum Angriff zu provozieren. 2) Codes: Die USA lasen die Funksprüche der japanischen Diplomaten mit. Der Code der Marine, in dem es um den Angriff ging, war noch nicht geknackt. 3) Flugzeugträger aus Hafen verlegt: Alle modernen Träger waren "zufällig" nicht in Pearl Harbor - nur alte Schlachtschiffe. 4) Admiral Kimmel & General Short wurden NICHT rechtzeitig gewarnt - Sündenböcke? 5) Radarwarnung ignoriert: Um 7:02 Uhr detektierte Radar japanische Flugzeuge - Offizier sagte "don't worry about it". 6) Roosevelt provozierte Japan: Öl-Embargo, Vermögensbeschlagnahme, China-Unterstützung. 7) Industrielle wollten Krieg: Rüstungsindustrie profitierte massiv. War Pearl Harbor Opfer um öffentliche Kriegsunterstützung zu erzwingen?

Worauf sich das stützt
• 2.403 Tote, 1.178 Verwundete - 19 Schiffe zerstört/beschädigt
• McCollum-Memo (7. Oktober 1940): Declassified Navy Dokument - 8 Schritte um Japan zu provozieren
• "Magic": Die USA lasen Funksprüche der japanischen Diplomaten mit
• Flugzeugträger USS Enterprise, USS Lexington, USS Saratoga - ALLE aus Hafen verlegt vor Angriff
• Admiral Kimmel und General Short verloren ihr Kommando. Der US-Senat empfahl 1999, sie zu rehabilitieren
• Robert Stinnett: "Day of Deceit" (2000) - LIHOP-Theorie mit Dokumenten''',
    position: LatLng(21.3652, -157.9530), // Pearl Harbor, Hawaii
    category: LocationCategory.wars,
    keywords: [
      'Pearl Harbor',
      'Japan',
      'WW2',
      'Roosevelt',
      'Überraschungsangriff',
      'LIHOP'
    ],
    date: DateTime(1941, 12, 7),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c7/Attack_on_Pearl_Harbor_Japanese_planes_view.jpg/960px-Attack_on_Pearl_Harbor_Japanese_planes_view.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/USS_Arizona_burning_Pearl_Harbor.jpg/960px-USS_Arizona_burning_Pearl_Harbor.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c3/USS_Arizona_Memorial_%28aerial_view%29.jpg/960px-USS_Arizona_Memorial_%28aerial_view%29.jpg',
    ],
    videoUrls: [
      'YXa6owVk8LA',
      'yIONw5X3c4o',
    ],
    sources: [
      'US Congress Pearl Harbor Investigation Report (1946) - 40 Bände, 15.000 Seiten',
      'McCollum Memo (7. Oktober 1940) - Declassified Navy Dokument, National Archives',
      'Robert Stinnett: "Day of Deceit: The Truth About FDR and Pearl Harbor" (2000) - 408 Seiten',
      'MAGIC Intercepte - Declassified NSA Documents (1970s)',
      'Admiral Kimmel & General Short Court-Martial Transcripts (1942)',
      'Gordon Prange: "At Dawn We Slept" (1981) - 873 Seiten, Standardwerk',
      'Wikipedia: Angriff auf Pearl Harbor | https://de.wikipedia.org/wiki/Angriff_auf_Pearl_Harbor',
    ],
  ),

  MaterieLocationDetail(
    name: 'Bilderberg-Treffen - Verschiedene Orte',
    description:
        'Geheime Elite-Konferenz seit 1954 - Globalisten planen Weltherrschaft?',
    detailedInfo:
        '''Die Bilderberg-Konferenz ist ein jährliches privates Treffen von ca. 120-150 Spitzenpolitikern, Industriellen, Bankern und Medienmagnaten. Gegründet 1954. Was dort gesprochen wird, bleibt vertraulich. Themen und Teilnehmer stehen heute vorab im Netz.

Was Forschung und Behörden sagen
Bilderberg-Treffen fördern Dialog zwischen Europa und Nordamerika. Informelle Diskussionen über Politik, Wirtschaft, Sicherheit. Keine Beschlüsse, nur Gedankenaustausch. Teilnehmer: Staats- und Regierungschefs, CEOs, Nobelpreisträger. Chatham House Rule: Vertrauliche Diskussionen für offenen Dialog. Ziel: Transatlantische Verständigung.

Was andere vermuten
Weltregierung und neue Weltordnung
Schattenregierung: Die echten Machthaber treffen sich bei Bilderberg - nicht bei UN oder G7. Neue Weltordnung: Bilderberg plant Weltregierung, Abschaffung von Nationalstaaten, globale Kontrolle. Teilnehmer-Korrelation: Viele Politiker werden NACH Bilderberg-Teilnahme zu Kanzlern/Präsidenten - Auswahl der Kandidaten? Tony Blair, Bill Clinton, Angela Merkel: Alle bei Bilderberg vor Amtsantritt. Elite-Zirkel: Überschneidung mit Council on Foreign Relations, Trilaterale Kommission, Skull & Bones. 2008 Finanzkrise: Bei Bilderberg 2006 diskutiert - geplanter Crash? EU-Integration: Bilderberg förderte seit 1950er EU-Superstaat. Brexit: Bilderberg wollte Remain - scheiterte. Migration: Bilderberg diskutierte Migrationsströme VOR 2015. Medien-Kontrolle: Chefredakteure & Verleger nehmen teil - berichten sie noch frei darüber?

Worauf sich das stützt
• Erstes Treffen: Hotel de Bilderberg, Niederlande (29.-31. Mai 1954) - 50 Teilnehmer
• Teilnehmerlisten: Seit 2010 teilweise veröffentlicht (Druck von Aktivisten)
• Henry Kissinger: Regelmäßiger Teilnehmer seit 1957 - Steering Committee
• Angela Merkel: Teilnahme 2005 - wurde Kanzlerin im selben Jahr
• Tony Blair: Teilnahme 1993 - wurde Premier 1997
• Chatham House Rule: "Participants are free to use information, but cannot identify source"
• Große Medien berichteten jahrzehntelang kaum über die Treffen''',
    position: LatLng(52.0893,
        5.1127), // Hotel de Bilderberg, Oosterbeek, Niederlande (erstes Treffen)
    category: LocationCategory.secretSocieties,
    keywords: [
      'Bilderberg',
      'Elite',
      'Geheimtreffen',
      'NWO',
      'Illuminati',
      'Globalisten',
      'Kissinger'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Bilderberg_-_Oosterbeek.jpg/960px-Bilderberg_-_Oosterbeek.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Bernhard_of_Lippe-Biesterfeld_1976.jpg/960px-Bernhard_of_Lippe-Biesterfeld_1976.jpg',
    ],
    videoUrls: [
      'MVE9MZjzTvA',
    ],
    sources: [
      'Bilderberg Participant Lists (2010-2024) - Offizielle Website (teilweise)',
      'Daniel Estulin: "The True Story of the Bilderberg Group" (2009) - 350 Seiten',
      'Jim Tucker: "Bilderberg Diary" (2012) - Investigativer Journalist, 50 Jahre Recherche',
      'Chatham House Rule: Official Bilderberg Conference Website',
      'Steering Committee Members: Henry Kissinger (seit 1957), David Rockefeller (1954-2017)',
      'Pre-Bilderberg Politicians: Tony Blair (1993), Bill Clinton (1991), Angela Merkel (2005)',
      'Wikipedia: Bilderberg-Konferenz | https://de.wikipedia.org/wiki/Bilderberg-Konferenz',
    ],
    akten: [
      'akten_schrank_bilderberg',
      'akten_schrank_kissinger',
    ],
    auch: [
      'vorhang|Bilderberg-Konferenz',
    ],
  ),

  MaterieLocationDetail(
    name: 'Bermuda-Dreieck - Atlantik',
    description:
        'Mysteriöses Gebiet - 75+ Flugzeuge/Schiffe verschwunden, Zeitanomalien?',
    detailedInfo:
        '''Das Bermuda-Dreieck zwischen Florida, Puerto Rico und Bermuda ist berüchtigt für unerklärliche Verschwinden von Schiffen und Flugzeugen. In Büchern ist von Dutzenden Flugzeugen und über hundert Schiffen die Rede.

Was Forschung und Behörden sagen
Statistische Normalität. Viel Schiffs/Luftverkehr = mehr Unfälle. Extreme Wetterbedingungen, Golfstrom, Methangas-Blasen, menschliches Versagen. Keine höhere Unfallrate als anderswo.

Was andere vermuten
Alien-Basis unter Wasser, Zeitportale, Atlantis-Technologie, Elektromagnetische Anomalien, Dimensionsportale, US-Militär-Geheimexperimente, Versunkene Alien-Raumschiffe. Flight 19 (1945): 5 US Navy-Bomber + Rettungsflugzeug verschwanden spurlos . Der oft zitierte Satz, selbst der Ozean sehe seltsam aus, steht nicht im Bericht der Marine. Kompass-Anomalien, Zeitsprünge, Elektronik-Ausfälle. Bruce Gernon (1970): Flog durch "Zeitwirbel"-Wolke und kam nach eigener Erzählung 30 Minuten zu früh an.

Worauf sich das stützt
Der Versicherer Lloyd's of London sah dort kein höheres Risiko als anderswo, der Bericht der Marine zu Flight 19 hat über 400 Seiten, USS Cyclops (1918) - 306 Besatzung verschwunden, spurlos, keine Wrackteile gefunden, Bruce Gernon Zeitmessung-Anomalie.''',
    position: const LatLng(25.0, -71.0),
    category: LocationCategory.disasters,
    keywords: [
      'Bermuda-Dreieck',
      'Verschwinden',
      'UFO',
      'Zeitanomalien',
      'Flight 19',
      'Atlantis'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f6/Grumman_TBF-1_Avengers_of_VGS-29_in_flight_over_Norfolk%2C_Virginia_%28USA%29%2C_on_1_September_1942_%2880-G-427475%29.jpg/960px-Grumman_TBF-1_Avengers_of_VGS-29_in_flight_over_Norfolk%2C_Virginia_%28USA%29%2C_on_1_September_1942_%2880-G-427475%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/Deering2.jpg/960px-Deering2.jpg',
    ],
    videoUrls: [
      '9dCyq4S6Buc',
      'UpVc2NQ8VdA',
    ],
    sources: [
      'US Navy Flight 19 Investigation Report (1945)',
      'Lloyd\'s of London Shipping Records (1800-2024)',
      'Bruce Gernon: "The Fog" (2017) - Firsthand Account',
      'National Geographic: "Bermuda Triangle Explained?" (2018)',
      'Wikipedia: Bermudadreieck | https://de.wikipedia.org/wiki/Bermudadreieck',
    ],
  ),

  MaterieLocationDetail(
    name: 'Dyatlov-Pass-Vorfall - Ural',
    videoUrls: [
      'HlOns9ww0NY',
    ],
    description:
        '9 erfahrene Bergsteiger mysteriös gestorben 1959 - Radioaktivität, UFO, Lawine?',
    detailedInfo:
        '''Am 2. Februar 1959 starben 9 erfahrene Ski-Wanderer am Dyatlov-Pass im Ural-Gebirge unter mysteriösen Umständen. Zelt von innen aufgeschlitzt, Wanderer ohne Schuhe in den Schnee geflohen, schwere innere Verletzungen ohne äußere Spuren, Radioaktivität an Kleidung. Was geschah?

Was Forschung und Behörden sagen
Lawinen-Theorie. Katabatische Winde verursachten Lawine, Wanderer flohen panisch, erfroren. Innere Verletzungen durch Schneemassen. 2020 russische Staatsanwaltschaft schloss Fall erneut mit Lawinen-Erklärung.

Was andere vermuten
Yeti-Angriff, UFO-Begegnung, Sowjetische Militär-Experimente (Raketen-Test), Infraschall-Waffe, Paranormale Kräfte, KGB-Geheimoperation. Augenzeugen sahen "orange Kugeln" am Himmel. Radioaktive Kleidung = Strahlenwaffe? Einigen fehlten Zunge oder Augen. Gerichtsmediziner erklären das mit Verwesung und Tieren, denn die Leichen lagen Monate im Schmelzwasser. Zelt von INNEN aufgeschlitzt = panische Flucht vor etwas. Fotos zeigen "unbekannte Lichtquellen". Mansi-Ureinwohner meiden den "Berg der Toten".

Worauf sich das stützt
9 Tote (Igor Dyatlov + Team), Zelt von innen aufgeschlitzt, Wanderer barfuß im -30°C Schnee, Ludmila Dubinina: Zunge + Augen fehlten, Radioaktive Spuren an Kleidung gemessen, Schwere innere Verletzungen (Rippen, Schädel) ohne äußere Wunden, Augenzeugen: Orange Kugeln am Himmel, Fotos: Ungeklärte Lichtquellen, Geigerzähler-Messungen positiv.''',
    position: const LatLng(61.7500, 59.4667),
    category: LocationCategory.disasters,
    keywords: [
      'Dyatlov',
      'Mystery',
      'Ural',
      'UFO',
      'Radioaktivität',
      'Lawine',
      'KGB'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/Dyatlov_Pass_incident_02.jpg/960px-Dyatlov_Pass_incident_02.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/52/%D0%9F%D0%B0%D0%BC%D1%8F%D1%82%D0%BD%D0%B8%D0%BA_%D0%B4%D1%8F%D1%82%D0%BB%D0%BE%D0%B2%D1%86%D0%B0%D0%BC_%D0%BD%D0%B0_%D0%9C%D0%B8%D1%85%D0%B0%D0%B9%D0%BB%D0%BE%D0%B2%D1%81%D0%BA%D0%BE%D0%BC_%D0%BA%D0%BB%D0%B0%D0%B4%D0%B1%D0%B8%D1%89%D0%B5.jpg/960px-%D0%9F%D0%B0%D0%BC%D1%8F%D1%82%D0%BD%D0%B8%D0%BA_%D0%B4%D1%8F%D1%82%D0%BB%D0%BE%D0%B2%D1%86%D0%B0%D0%BC_%D0%BD%D0%B0_%D0%9C%D0%B8%D1%85%D0%B0%D0%B9%D0%BB%D0%BE%D0%B2%D1%81%D0%BA%D0%BE%D0%BC_%D0%BA%D0%BB%D0%B0%D0%B4%D0%B1%D0%B8%D1%89%D0%B5.jpg',
    ],
    sources: [
      'Soviet Prosecutor\'s Office Investigation Files (1959)',
      'Russian State Archives - Dyatlov Pass Documents',
      '2020 Russian Prosecutor General Re-investigation Report',
      'Yury Yudin (Sole Survivor) Interviews (1959-2013)',
      'Wikipedia: Unglück am Djatlow-Pass | https://de.wikipedia.org/wiki/Ungl%C3%BCck_am_Djatlow-Pass',
    ],
  ),

  MaterieLocationDetail(
    name: 'Philadelphia-Experiment - Naval Yard',
    videoUrls: [
      'QVoZDqq6u48',
    ],
    description:
        'USS Eldridge Teleportations-Experiment 1943 - Schiff verschwand, Besatzung fusionierte mit Stahl?',
    detailedInfo:
        '''Am 28. Oktober 1943 soll die US Navy im Philadelphia Naval Shipyard ein Experiment zur Tarnkappen-Technologie durchgeführt haben. Das Kriegsschiff USS Eldridge wurde angeblich unsichtbar und teleportierte 200 Meilen nach Norfolk, Virginia. Besatzungsmitglieder wurden in Schiffswände eingeschmolzen, fielen in Wahnsinn.

Was Forschung und Behörden sagen
Die Geschichte ist erfunden. Die USS Eldridge war 1943 NICHT in Philadelphia, sondern auf Atlantik-Mission. Navy dementiert Experiment. Verwechslung mit Degaussing (magnetische Tarnkappen gegen Minen). Akten über ein solches Experiment gibt es nicht.

Was andere vermuten
Geheimes Tesla/Einstein-Projekt zur Raum-Zeit-Manipulation. Unified Field Theory-Experiment. Philadelphia Experiment öffnete Dimensionsportal. Montauk-Projekt Fortsetzung. Besatzung teilweise unsichtbar, teilweise in Stahl fusioniert, teilweise wahnsinnig. Carlos Allende, der sich als Augenzeuge ausgab, behauptete alles gesehen zu haben. Al Bielek (angeblicher Teilnehmer) beschrieb Zeitreisen. Experiment basierte auf Einstein's Unified Field Theory.

Worauf sich das stützt
Carlos Allende Briefe an Morris K. Jessup (1955), Office of Naval Research Untersuchung (1955), das Logbuch der USS Eldridge zeigt das Schiff an anderen Orten, Al Bielek Zeugnis (1980er), Montauk Projekt Verbindungen, keine Akte der Navy erwähnt ein solches Experiment, frühere Besatzungsmitglieder erklärten 1999 bei einem Treffen, ihr Schiff habe nie in Philadelphia gelegen.''',
    position: const LatLng(39.8940, -75.1622),
    category: LocationCategory.research,
    keywords: [
      'Philadelphia Experiment',
      'USS Eldridge',
      'Teleportation',
      'Tesla',
      'Einstein',
      'Navy',
      'Dimensionsportal'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/33/USS_Eldridge_%28DE-173%29_underway%2C_circa_in_1944.jpg/960px-USS_Eldridge_%28DE-173%29_underway%2C_circa_in_1944.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/Aerial_view_of_the_Philadelphia_Naval_Shipyard_Reserve_Basin_on_19_May_1955_%2880-G-668655%29.jpg/960px-Aerial_view_of_the_Philadelphia_Naval_Shipyard_Reserve_Basin_on_19_May_1955_%2880-G-668655%29.jpg',
    ],
    sources: [
      'Office of Naval Research Statement (1996)',
      'Carlos Allende Letters to Morris K. Jessup (1955-1956)',
      'USS Eldridge Naval Records (1943-1946)',
      'Al Bielek Testimonies (1980s-1990s)',
      'Wikipedia: Philadelphia-Experiment | https://de.wikipedia.org/wiki/Philadelphia-Experiment',
    ],
  ),

  MaterieLocationDetail(
    name: 'Nazca-Linien - Peru',
    description:
        'Gigantische Geoglyphen in der Wüste - nur aus der Luft sichtbar, Alien-Landebahnen?',
    detailedInfo:
        '''In der Nazca-Wüste in Peru befinden sich über 1.500 gigantische Linien, Figuren und geometrische Formen, die man am besten aus der Luft und von den Hügeln ringsum sieht. Erstellt zwischen 500 v. Chr. und 500 n. Chr. von der Nazca-Kultur. Wozu?

Was Forschung und Behörden sagen
Religiöse/zeremonielle Pfade für Wasser-Rituale. Nazca-Kultur (500 v.Chr.-500 n.Chr.) schuf Linien durch Entfernen dunkler Steine. Astronomiealignment für Sonnenwenden. Maria Reiche (deutsche Mathematikerin) erforschte Linien 50 Jahre lang.

Was andere vermuten
Alien-Landebahnen, Botschaften für Außerirdische, Antike Flugmaschinen (Vimanas), Erich von Däniken: "Erinnerungen an die Götter", Inca-Vorfahren hatten Luftfahrt-Technologie. Linien perfekt gerade über 20+ km - ohne Luftbild-Technologie unmöglich? Figuren (Spinne, Affe, Kolibri) nur aus Luft erkennbar - für wen? Runway-ähnliche Landebahnen für Raumschiffe?

Worauf sich das stützt
1.500+ Geoglyphen über 450 km², Linien bis zu 30 km lang, Figuren bis 370m groß, viele Figuren sind auch von den Hügeln aus zu sehen, Versuche zeigten, dass Pflöcke und Schnüre für gerade Linien reichen, UNESCO Weltkulturerbe (1994).''',
    position: const LatLng(-14.7390, -75.1300),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Nazca-Linien',
      'Peru',
      'Geoglyphen',
      'Aliens',
      'Erich von Däniken',
      'Antike Flugmaschinen'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f7/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_49.JPG/960px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_49.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_46.JPG/960px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_46.JPG',
    ],
    videoUrls: [
      'hj2vwwIQ-4E',
      'p8LnkEf_Fq8',
    ],
    sources: [
      'Maria Reiche: "Mystery on the Desert" (1949-1998)',
      'Erich von Däniken: "Chariots of the Gods?" (1968)',
      'UNESCO World Heritage Site Documentation (1994)',
      'Johny Isla (Peruvian Archaeologist) Research (2000-2024)',
      'Wikipedia: Nazca-Linien | https://de.wikipedia.org/wiki/Nazca-Linien',
    ],
    auch: [
      'energie|Nazca-Linien',
      'ursprung|Nazca-Linien',
    ],
  ),

  MaterieLocationDetail(
    name: 'Puma Punku - Bolivien',
    description:
        'Präzisions-Steinbearbeitung 14.000 Jahre alt? - Unmöglich ohne moderne Maschinen',
    detailedInfo:
        '''Puma Punku ist eine Ruinenstätte in Bolivien mit Steinblöcken, die mit unglaublicher Präzision bearbeitet wurden - perfekte rechte Winkel, glatte Oberflächen, ineinandergreifende Teile wie Lego. Offiziell 536-600 n.Chr., Arthur Posnansky hielt den Ort dagegen für rund 17.000 Jahre alt.

Was Forschung und Behörden sagen
Tiwanaku-Kultur (536-1000 n.Chr.) baute Puma Punku als Tempel. Steinbearbeitung mit Bronzewerkzeugen und Sand-Schleifen. Die größte Platte aus Sandstein wiegt rund 130 Tonnen. Die Blöcke wurden mit Seilen und Rollen transportiert. Erdbeben zerstörte Struktur.

Was andere vermuten
Antike Hochtechnologie, Laserschneider, Alien-Werkzeuge, verlorene Zivilisation der Eiszeit, Andesit soll sich mit Bronze nicht schneiden lassen (Archäologen gehen von Hammersteinen und Schleifsand aus), Perfekte 90°-Winkel auf Millimeter genau, Ineinandergreifende Teile wie moderne CNC-Fräsmaschinen, Arthur Posnansky (1904): Datierung nach dem Stand der Sonne.

Worauf sich das stützt
eine Sandsteinplatte von rund 130 Tonnen, die bekannten H-Blöcke aus Andesit sind viel kleiner und sehr gleichmäßig, Perfekte 90°-Winkel auf Millimeter genau, Glatte Oberflächen wie poliert, Ineinandergreifende "Lego"-Strukturen, 3.800m Höhe (Transport extrem schwierig), Keine Schriftzeichen oder Bauanleitungen gefunden, Holzkohle und andere Reste aus den untersten Schichten datieren in die Zeit um 536 bis 600 n. Chr.''',
    position: const LatLng(-16.5586, -68.6772),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Puma Punku',
      'Bolivien',
      'Tiwanaku',
      'Antike Hochtechnologie',
      'Präzisions-Steinbearbeitung',
      'Aliens'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c9/Puma_Punku14.JPG/960px-Puma_Punku14.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Puma_Punku10.JPG/960px-Puma_Punku10.JPG',
    ],
    sources: [
      'Arthur Posnansky: "Tihuanacu: The Cradle of American Man" (1945)',
      'Brien Foerster Research (2010-2024)',
      'Archaeological Survey of Tiwanaku (1903-2020)',
      'Wikipedia: Pumapunku | https://de.wikipedia.org/wiki/Pumapunku',
    ],
    auch: [
      'ursprung|Puma Punku',
    ],
  ),

  MaterieLocationDetail(
    name: 'Osterinsel Moai - Rapa Nui',
    description:
        '887 gigantische Steinstatuen - Wer baute sie? Wie wurden 80-Tonnen-Statuen transportiert?',
    detailedInfo:
        '''Auf der abgelegenen Osterinsel (Rapa Nui) im Pazifik stehen fast 900 Moai (aufgestellt bis rund 10 Meter hoch und über 80 Tonnen schwer). Erstellt 1250-1500 n.Chr. von einer isolierten Bevölkerung ohne Metallwerkzeuge, Räder oder Zugtiere. Wie?

Was Forschung und Behörden sagen
Rapa Nui-Kultur (Polynesier) schuf Moai als Ahnenstatuen. Gemeißelt aus Rano Raraku-Vulkan-Tuff. Transport mit Seilen und "Gehen"-Technik (Wiegen). Thor Heyerdahl Experimente zeigten Machbarkeit. Lange hieß es, die Menschen hätten sich durch Abholzung selbst zugrunde gerichtet. Genstudien von 2024 fanden keinen solchen Zusammenbruch vor der Ankunft der Europäer.

Was andere vermuten
Außerirdische Hilfe, Verlorene Hochtechnologie (Levitations-Technologie), Statuen "gingen selbst" laut Legenden (Anti-Gravitation?), Verbindung zu Lemuria/Mu, Statuen schauen zum Himmel - Signale für Aliens?, Easter Island = Top eines versunkenen Kontinents?, Rapa Nui-Legenden: "Götter ließen Statuen gehen".

Worauf sich das stützt
887 Moai-Statuen, Durchschnittlich 13 Tonnen, der schwerste aufgestellte über 80 Tonnen (Paro), der größte blieb mit rund 21 Metern unfertig im Steinbruch (El Gigante), 397 Statuen noch im Steinbruch Rano Raraku, Keine Metallwerkzeuge, keine Räder, keine Zugtiere, 10 km Transport zum Küste, "Pukao" (rote Stein-Hüte) bis 10 Tonnen separat aufgesetzt, Rapa Nui Legenden: "Statuen gingen mit Mana (magischer Kraft)".''',
    position: const LatLng(-27.1127, -109.3497),
    category: LocationCategory.ancientCivilizations,
    keywords: [
      'Osterinsel',
      'Moai',
      'Rapa Nui',
      'Statuen-Transport',
      'Levitation',
      'Aliens',
      'Lemuria'
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/AhuTongariki.JPG/960px-AhuTongariki.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Ahu-Akivi-1.JPG/960px-Ahu-Akivi-1.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8e/Cantera_de_moais.jpg/960px-Cantera_de_moais.jpg',
    ],
    videoUrls: [
      'BzkkFM97K-s',
    ],
    sources: [
      'Thor Heyerdahl: "Aku-Aku: The Secret of Easter Island" (1958)',
      'Carl Lipo & Terry Hunt: "The Statues that Walked" (2011)',
      'Katherine Routledge: "The Mystery of Easter Island" (1919)',
      'Wikipedia: Moai | https://de.wikipedia.org/wiki/Moai',
    ],
    auch: [
      'ursprung|Osterinsel',
    ],
  ),

  MaterieLocationDetail(
    name: 'Little St. James - Epstein Island',
    description:
        'Jeffrey Epsteins private Insel (Virgin Islands) - "Pädophilen-Insel", Missbrauch, prominente Gäste',
    detailedInfo:
        '''Little St. James war Jeffrey Epsteins Privatinsel in den US-Jungferninseln. Epstein kaufte die Insel 1998 für 7,95 Millionen Dollar. Auf der 28 Hektar großen Insel befanden sich luxuriöse Anwesen und ein auffälliges Gebäude mit goldener Kuppel, das viele "Tempel" nennen.

Was bekannt ist
- Gekauft 1998 für 7,95 Millionen Dollar
- Luxuriöse Villa, Pool, Hubschrauberlandeplatz
- Mysteriöser "Tempel" mit goldener Kuppel (angeblich Fitness-Studio)
- Wissenschaftler und Bekannte von Epstein waren dort zu Gast. Ein Besuch allein sagt nichts darüber, wer von den Taten wusste
- Epstein nutzte die Insel für "Entspannung" und "wissenschaftliche Konferenzen"

Vorwürfe und Verfahren
- Virginia Giuffre gab an, sie sei als Jugendliche auf die Insel gebracht und dort missbraucht worden
- Mehrere Überlebende berichten von sexuellem Missbrauch Minderjähriger
- Einige Frauen berichteten von Kameras in Epsteins Häusern
- "Lolita Express" (Epsteins Privatjet) brachte Gäste zur Insel
- Ghislaine Maxwell wurde 2021 schuldig gesprochen, Mädchen für Epstein angeworben zu haben
- Die Jungferninseln verklagten den Nachlass und bekamen 2022 über 105 Millionen Dollar

Worauf sich das stützt
- Durchsuchung durch das FBI am 12. August 2019
- Flugprotokolle des "Lolita Express"
- Aussagen von Virginia Giuffre und anderen Überlebenden
- Fotos und Videos vom Tempel-Gebäude
- 2023 wurden die beiden Inseln für 60 Millionen Dollar an den Unternehmer Stephen Deckoff verkauft''',
    position:
        const LatLng(18.3000, -64.8256), // Little St. James, Virgin Islands
    category: LocationCategory.epstein,
    keywords: [
      'Little St. James',
      'Epstein Island',
      'Pädophilen-Insel',
      'Missbrauch',
      'Virgin Islands'
    ],
    date: DateTime(1998, 1, 1), // Kauf der Insel
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/63/Little_St_James_Island_%289165947585%29.jpg/960px-Little_St_James_Island_%289165947585%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3f/Little_St_James_Island_%289123420726%29.jpg/960px-Little_St_James_Island_%289123420726%29.jpg',
    ],
    videoUrls: [
      'pVB_v4jV3CI',
    ],
    sources: [
      'Virginia Giuffre Deposition (2016) - Aussagen über Little St. James',
      'FBI Raid Little St. James (August 2019)',
      'Flight Logs Lolita Express (1997-2005)',
      'Wikipedia: Little Saint James | https://de.wikipedia.org/wiki/Little_Saint_James',
    ],
  ),

  MaterieLocationDetail(
    name: 'Ghislaine Maxwell Verhaftung - New Hampshire',
    description:
        'Epsteins Komplizin verhaftet (2. Juli 2020) - Rekrutierung Minderjähriger, 20 Jahre Haft',
    detailedInfo:
        '''Ghislaine Maxwell, Tochter des britischen Medienmoguls Robert Maxwell, war Jeffrey Epsteins engste Vertraute und Komplizin. Sie rekrutierte und "pflegte" junge Mädchen für Epsteins sexuelle Übergriffe. Nach Epsteins Tod 2019 tauchte sie unter, wurde aber 2020 vom FBI in New Hampshire verhaftet.

Was Forschung und Behörden sagen
- Verhaftet 2. Juli 2020 in Bradford, New Hampshire
- Angeklagt wegen Sexhandel mit Minderjährigen (1994-2004)
- Schuldspruch am 29. Dezember 2021, Strafe am 28. Juni 2022: 20 Jahre Haft
- Maxwell rekrutierte Mädchen für Epstein, teilweise selbst beteiligt
- Der Oberste Gerichtshof der USA lehnte ihre Beschwerde im Oktober 2025 ab

Was andere vermuten
- Über Verbindungen ihres Vaters Robert Maxwell zu Geheimdiensten wird seit seinem Tod 1991 viel vermutet
- Viele fragen, warum sonst niemand angeklagt wurde

Worauf sich das stützt
- FBI-Verhaftung 2. Juli 2020
- Aussagen von Virginia Giuffre und anderen Überlebenden
- Urteil: 20 Jahre Haft (28. Juni 2022)''',
    position: const LatLng(43.2681, -71.9133), // Bradford, New Hampshire
    category: LocationCategory.epstein,
    keywords: [
      'Ghislaine Maxwell',
      'Epstein',
      'Verhaftung',
      'Sexhandel',
      'New Hampshire'
    ],
    date: DateTime(2020, 7, 2),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/Ghislaine_Maxwell_%28cropped%29.jpg/960px-Ghislaine_Maxwell_%28cropped%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2e/BradfordNH_TownHall.jpg/960px-BradfordNH_TownHall.jpg',
    ],
    videoUrls: [
      'TyVw3kpNuZg',
      'UM3bkgl7kPg',
    ],
    sources: [
      'Ghislaine Maxwell Trial Transcripts (2021)',
      'FBI Arrest Warrant (July 2020)',
      'Sentencing Document (December 2021) - 20 Jahre Haft',
      'Wikipedia: Ghislaine Maxwell | https://de.wikipedia.org/wiki/Ghislaine_Maxwell',
    ],
  ),

  MaterieLocationDetail(
    name: 'Zorro Ranch - Epsteins New Mexico Anwesen',
    videoUrls: [
      'hbejJJLpxgU',
    ],
    description: 'Epsteins große Ranch in New Mexico, verkauft 2023',
    detailedInfo:
        '''Zorro Ranch war Jeffrey Epsteins riesiges Anwesen in New Mexico. Rund 3.000 Hektar gehörten ihm, weiteres Land pachtete er vom Bundesstaat. Die Ranch wurde selten erwähnt, aber Überlebende berichten, dass auch dort Missbrauch stattfand. Laut New York Times erzählte Epstein Bekannten, er wolle dort mit vielen Frauen Kinder zeugen. Dass es dazu kam, ist nicht bekannt.

Was bekannt ist
- Gekauft 1993 von der Familie des früheren Gouverneurs Bruce King
- Luxuriöse Villa, Gästehaus, Flugzeughangar
- Epstein plante angeblich "wissenschaftliche Experimente"
- Wenige Informationen, da Ranch sehr abgelegen

Was erzählt wird
- Epstein interessierte sich für Genetik und spendete an das MIT und an Harvard
- 2023 wurde die Ranch verkauft. Viele fragen, ob sie vorher gründlich genug durchsucht wurde

Worauf sich das stützt
- Kaufvertrag 1993
- Aussagen von Überlebenden über Besuche auf der Ranch
- MIT Media Lab Donations (Jeffrey Epstein Foundation)''',
    position: const LatLng(35.5500, -105.3000), // Stanley, New Mexico
    category: LocationCategory.epstein,
    keywords: ['Zorro Ranch', 'Epstein', 'New Mexico', 'Baby-Ranch', 'DNA'],
    date: DateTime(1993, 1, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/GX-706_page1_-_Zorro_Ranch%2C_NM_-_Aerial_view_of_a_large_mansion_in_the_middle_of_the_desert.jpg/960px-GX-706_page1_-_Zorro_Ranch%2C_NM_-_Aerial_view_of_a_large_mansion_in_the_middle_of_the_desert.jpg',
    ],
    sources: [
      'Property Records Stanley, New Mexico (1993)',
      'Vanity Fair: "The Jeffrey Epstein Scandal" (2003)',
      'Wikipedia (englisch): Zorro Ranch | https://en.wikipedia.org/wiki/Zorro_Ranch',
    ],
  ),

  // Added December 2026

  MaterieLocationDetail(
    name: 'Bank für Internationalen Zahlungsausgleich - Basel',
    description: 'Die Bank der Zentralbanken im Turm am Bahnhof',
    detailedInfo:
        'In einem runden Turm neben dem Basler Bahnhof treffen sich regelmäßig die Chefs der großen Notenbanken. Der Bau ist knapp siebzig Meter hoch und wurde 1977 fertig. Was sie besprechen, erfährt man nur in groben Zügen. Das Grundstück genießt besondere Rechte: Schweizer Behörden dürfen es nicht ohne Erlaubnis betreten.\n\nGegründet wurde die Bank 1930, um die deutschen Zahlungen nach dem Ersten Weltkrieg abzuwickeln. Heute gehören ihr 63 Zentralbanken an. Sie verwaltet Währungsreserven, und bei ihr arbeitet der Ausschuss, der die Regeln für Banken in aller Welt entwirft.\n\nWer dort wirkt und mit wem sie verbunden ist, steht auf der Karte der Machtzentren.',
    position: const LatLng(47.5485, 7.5916),
    category: LocationCategory.finance,
    keywords: [
      'BIZ',
      'Zentralbanken',
      'Basel',
      'Geld',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Basel_-_Bank_f%C3%BCr_internationalen_Zahlungsausgleich2.jpg/960px-Basel_-_Bank_f%C3%BCr_internationalen_Zahlungsausgleich2.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/BIZ-Turm_in_Basel_%282023%29.jpg/960px-BIZ-Turm_in_Basel_%282023%29.jpg',
    ],
    sources: [
      'Wikipedia: Bank für Internationalen Zahlungsausgleich | https://de.wikipedia.org/wiki/Bank_f%C3%BCr_Internationalen_Zahlungsausgleich',
      'Wikipedia: BIZ-Turm | https://de.wikipedia.org/wiki/BIZ-Turm',
      'Bank für Internationalen Zahlungsausgleich, eigene Seite | https://www.bis.org/about/index.htm',
      'Bank für Internationalen Zahlungsausgleich, die Jahre 1939 bis 1948 | https://www.bis.org/about/history_2ww2.htm',
    ],
    auch: [
      'vorhang|Bank für Internationalen Zahlungsausgleich',
    ],
  ),

  MaterieLocationDetail(
    name: 'Federal Reserve - Washington',
    description: 'Die Notenbank der USA und das Treffen auf Jekyll Island',
    detailedInfo:
        'Im November 1910 fuhren mehrere Bankiers und ein Senator heimlich auf die Insel Jekyll Island vor Georgia. Zehn Tage lang entwarfen sie dort eine neue Ordnung für das Geld der USA. Bis in die 1930er-Jahre blieb das Treffen geheim. 1913 gründete der Kongress die Federal Reserve. Ihr Aufbau unterschied sich in wichtigen Punkten vom Entwurf der Bankiers.\n\nZwölf regionale Banken gehören dazu. Ihre Anteile liegen bei privaten Banken, doch den Vorstand in Washington ernennt der Präsident mit Zustimmung des Senats. Deshalb ist sie weder ganz staatlich noch ganz privat.\n\nAuf der Karte der Machtzentren findest du, wer sie leitet und woher die Kritik kommt.',
    position: const LatLng(38.8928, -77.0459),
    category: LocationCategory.finance,
    keywords: [
      'Federal Reserve',
      'Jekyll Island',
      'Notenbank',
      'Dollar',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/Eccles_Building_%2826088200676%29.jpg/960px-Eccles_Building_%2826088200676%29.jpg',
    ],
    sources: [
      'Wikipedia: Federal Reserve System | https://de.wikipedia.org/wiki/Federal_Reserve_System',
    ],
    auch: [
      'vorhang|Federal Reserve System',
    ],
  ),

  MaterieLocationDetail(
    name: 'Europäische Zentralbank - Frankfurt',
    description: 'Hier wird über die Zinsen für den Euro entschieden',
    detailedInfo:
        'Zwei schräge Türme stehen am Main, verbunden mit der alten Großmarkthalle. Ab Oktober 1941 sammelten die Nationalsozialisten in deren Keller jüdische Frauen, Männer und Kinder und verschleppten sie von dort in den Tod. Daran erinnert eine Gedenkstätte.\n\nAls die Bank den Neubau am 18. März 2015 eröffnete, protestierten Tausende gegen die Sparpolitik in Europa, und es kam zu schweren Ausschreitungen. Seit 2014 überwacht sie auch die großen Banken im Euroraum. Ihre Leitung wird nicht direkt gewählt und ist vom Vertrag her unabhängig. Die einen nennen das Schutz vor Politikern, die Geld drucken wollen. Die anderen vermissen Mitsprache.\n\nWer sie führt, liest du auf der Karte der Machtzentren.',
    position: const LatLng(50.1094, 8.7026),
    category: LocationCategory.finance,
    keywords: [
      'EZB',
      'Euro',
      'Frankfurt',
      'Zinsen',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Frankfurt_am_Main%2C_Seat_of_the_European_Central_Bank_%28Skytower_%28ECB%29%29.jpg/960px-Frankfurt_am_Main%2C_Seat_of_the_European_Central_Bank_%28Skytower_%28ECB%29%29.jpg',
    ],
    videoUrls: [
      'MPjPwk1DKm4',
      '93ArQu7Ql4k',
    ],
    sources: [
      'Wikipedia: Europäische Zentralbank | https://de.wikipedia.org/wiki/Europ%C3%A4ische_Zentralbank',
      'Wikipedia: Großmarkthalle (Frankfurt am Main) | https://de.wikipedia.org/wiki/Gro%C3%9Fmarkthalle_(Frankfurt_am_Main)',
    ],
    auch: [
      'vorhang|Europäische Zentralbank',
    ],
  ),

  MaterieLocationDetail(
    name: 'Vertrag von Versailles - Spiegelsaal 1919',
    description: 'Der Frieden, der viele Menschen nicht beruhigte',
    detailedInfo:
        'Am 28. Juni 1919 unterschrieben deutsche Vertreter im Spiegelsaal den Friedensvertrag. Der Ort war mit Bedacht gewählt: 1871 war genau hier das Deutsche Kaiserreich ausgerufen worden. Verhandeln durften die Deutschen nicht. Die Sieger drohten, sonst weiterzukämpfen.\n\nArtikel 231 machte Deutschland und seine Verbündeten für alle Schäden des Krieges verantwortlich. Er sollte vor allem die Zahlungen begründen, wurde aber als Schuldspruch verstanden. Elsass-Lothringen ging an Frankreich, große Teile Posens und Westpreußens an Polen. Das Heer durfte nur noch 100.000 Mann haben.\n\n1921 setzten die Sieger die Summe auf 132 Milliarden Goldmark fest. Der größere Teil davon war nur auf dem Papier gefordert. Der britische Ökonom John Maynard Keynes hatte schon 1919 gewarnt, so hohe Lasten würden Europa ruinieren. Die letzten Zinsen auf Anleihen aus dieser Zeit zahlte die Bundesrepublik am 3. Oktober 2010.\n\nAdolf Hitler nutzte die Wut über den Vertrag für seinen Aufstieg. Historiker streiten, ob der Frieden zu hart war oder ob er nur nie richtig erklärt und durchgesetzt wurde. Zwangsläufig führte er nicht in den nächsten Krieg.',
    position: const LatLng(48.8049, 2.1204),
    category: LocationCategory.geopolitics,
    keywords: [
      'Versailles',
      'Artikel 231',
      'Reparationen',
      'Völkerbund',
      '1919',
    ],
    date: DateTime(1919, 6, 28),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1d/Orpen%2C_William_%28Sir%29_%28RA%29_-_The_Signing_of_Peace_in_the_Hall_of_Mirrors%2C_Versailles%2C_28th_June_1919_-_Google_Art_Project.jpg/960px-Orpen%2C_William_%28Sir%29_%28RA%29_-_The_Signing_of_Peace_in_the_Hall_of_Mirrors%2C_Versailles%2C_28th_June_1919_-_Google_Art_Project.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/01/Treaty_of_Versailles_Signing%2C_Hall_of_Mirrors.jpg/960px-Treaty_of_Versailles_Signing%2C_Hall_of_Mirrors.jpg',
    ],
    videoUrls: [
      'wxUVrkbu0_o',
    ],
    sources: [
      'Wikipedia: Friedensvertrag von Versailles | https://de.wikipedia.org/wiki/Friedensvertrag_von_Versailles',
      'Wikipedia: Pariser Friedenskonferenz 1919 | https://de.wikipedia.org/wiki/Pariser_Friedenskonferenz_1919',
      'Wikipedia: Deutsche Reparationen nach dem Ersten Weltkrieg | https://de.wikipedia.org/wiki/Deutsche_Reparationen_nach_dem_Ersten_Weltkrieg',
    ],
  ),

  MaterieLocationDetail(
    name: 'Wiener Kongress - Hofburg 1815',
    description: 'Europa wird am Verhandlungstisch und auf Bällen neu geordnet',
    detailedInfo:
        'Napoleon war geschlagen, und in Wien traf sich ab dem 18. September 1814 halb Europa. Rund 200 Staaten, Städte und Körperschaften schickten Vertreter. Abends gab es Bälle und Konzerte. „Der Kongress tanzt, aber er kommt nicht vorwärts“, spottete der Fürst von Ligne.\n\nDie Entscheidungen fielen in kleinen Runden. Österreich, Preußen, Russland und Großbritannien bestimmten den Kurs. Talleyrand erreichte, dass auch das besiegte Frankreich wieder mitreden durfte. Am 9. Juni 1815 war die Schlussakte fertig, neun Tage vor der Schlacht bei Waterloo.\n\nAus den vielen deutschen Ländern wurde der Deutsche Bund. Polen blieb geteilt. Die Schweiz bekam ihre dauernde Neutralität bestätigt, und die Mächte verurteilten den Sklavenhandel. Wünsche nach Freiheit und Verfassung wurden dagegen enttäuscht.\n\nMetternich wollte Ruhe um jeden Preis und ließ Zeitungen überwachen. Einen großen Krieg zwischen allen Mächten gab es für fast hundert Jahre nicht mehr. Manche behaupten im Netz, die Kongressakte sei bis heute das gültige Recht Europas. Das stimmt nur für einzelne Punkte wie die Neutralität der Schweiz. Der Deutsche Bund löste sich 1866 auf.',
    position: const LatLng(48.2082, 16.3650),
    category: LocationCategory.geopolitics,
    keywords: [
      'Wiener Kongress',
      'Metternich',
      'Talleyrand',
      'Deutscher Bund',
      '1815',
    ],
    date: DateTime(1815, 6, 9),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/Afgevaardigden_op_het_Congres_van_Wenen%2C_1814-1815_Der_Wiener_Congress_1815._Sitzung_der_Bevollm%C3%A4chtigten_der_acht_an_dem_Tractate_von_Paris_betheiligten_M%C3%A4chte_%28titel_op_object%29%2C_RP-P-OB-87.274_%28cropped%29.jpg/960px-thumbnail.jpg',
    ],
    videoUrls: [
      '3BlqCoutRrI',
    ],
    sources: [
      'Wikipedia: Wiener Kongress | https://de.wikipedia.org/wiki/Wiener_Kongress',
      'Wikipedia: Deutscher Bund | https://de.wikipedia.org/wiki/Deutscher_Bund',
    ],
  ),

  MaterieLocationDetail(
    name: 'Nord-Stream-Sprengung - Ostsee bei Bornholm',
    description:
        'Vier Explosionen, ein Prozess in Hamburg und viele offene Fragen',
    detailedInfo:
        'In der Nacht zum 26. September 2022 zeichneten Erdbebenstationen eine Explosion in der Ostsee auf, am Abend folgten weitere. Danach sprudelte tagelang Gas an die Oberfläche, auf einer Fläche von bis zu einem Kilometer. Beide Stränge von Nord Stream 1 und einer von Nord Stream 2 waren zerstört. Rund eine halbe Million Tonnen Methan entwich.\n\nZuerst verdächtigten sich alle gegenseitig. Manche sahen Russland am Werk. Der Journalist Seymour Hersh schrieb im Februar 2023, US-Taucher hätten die Ladungen gelegt. Er berief sich auf eine einzige Quelle, die er nicht nannte. Das Weiße Haus wies das zurück. Dänemark und Schweden stellten ihre Ermittlungen 2024 ein.\n\nDie deutsche Bundesanwaltschaft verfolgt eine andere Spur. Eine Gruppe von Ukrainern soll die Sprengsätze von der Segeljacht Andromeda aus angebracht haben. Ein Verdächtiger wurde im August 2025 in Italien festgenommen und nach Deutschland gebracht. Ein polnisches Gericht ließ einen anderen frei. Im Juni 2026 wurde in Hamburg Anklage erhoben, seit Oktober 2026 läuft der Prozess.\n\nBis zu einem Urteil gilt der Angeklagte als unschuldig. Offen ist auch, wer den Auftrag gab und welche Dienste vorher davon wussten.',
    position: const LatLng(55.5370, 15.6980),
    category: LocationCategory.geopolitics,
    keywords: [
      'Nord Stream',
      'Ostsee',
      'Andromeda',
      'Hersh',
      'Erdgas',
      '2022',
    ],
    date: DateTime(2022, 9, 26),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/Gas_leak_detected_by_Copernicus_Sentinel-2_ESA24505496.gif/960px-Gas_leak_detected_by_Copernicus_Sentinel-2_ESA24505496.gif',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/Lubmin_Nord_Stream_Offshore-Rohr.jpg/960px-Lubmin_Nord_Stream_Offshore-Rohr.jpg',
    ],
    videoUrls: [
      'EEWR6QwKlu8',
      'q8J-KdzC6Ks',
    ],
    sources: [
      'Wikipedia: Anschlag auf die Nord-Stream-Pipelines | https://de.wikipedia.org/wiki/Anschlag_auf_die_Nord-Stream-Pipelines',
      'Wikipedia (englisch): Nord Stream pipelines sabotage | https://en.wikipedia.org/wiki/Nord_Stream_pipelines_sabotage',
    ],
  ),

  MaterieLocationDetail(
    name: 'Putsch in Chile - La Moneda 1973',
    description:
        'Das Militär stürzt den gewählten Präsidenten Salvador Allende',
    detailedInfo:
        'Am Morgen des 11. September 1973 warfen Flugzeuge der eigenen Luftwaffe Bomben auf den Präsidentenpalast. Salvador Allende sprach noch einmal im Radio zu seinem Volk. Als Soldaten eindrangen, nahm er sich das Leben. General Augusto Pinochet regierte das Land danach bis 1990.\n\nAllende war 1970 gewählt worden. Er verstaatlichte den Kupferbergbau und verteilte Land. Das Land war tief gespalten, die Preise stiegen, und Streiks legten alles lahm.\n\nDie Rolle der USA ist durch ihre eigenen Akten bekannt. Präsident Nixon gab der CIA schon 1970 zehn Millionen Dollar, um Allende als Präsidenten zu verhindern. Das Projekt hieß FUBELT. Später floss Geld an Gegner der Regierung und an Streikende. Dass US-Soldaten am Putschtag selbst mitwirkten, zeigen die Akten nicht.\n\nUnter der Militärregierung wurden rund 3000 Menschen ermordet oder verschleppt und Zehntausende gefoltert. Viele Familien suchen noch heute nach ihren Angehörigen. Zur gleichen Zeit bauten junge Ökonomen, die in Chicago studiert hatten, die Wirtschaft radikal um. Die einen loben das spätere Wachstum, die anderen erinnern an die Armut und daran, dass niemand widersprechen durfte.',
    position: const LatLng(-33.4429, -70.6540),
    category: LocationCategory.geopolitics,
    keywords: [
      'Chile',
      'Allende',
      'Pinochet',
      'CIA',
      '1973',
    ],
    date: DateTime(1973, 9, 11),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/88/La_Moneda_en_llamas_11-09-1973.jpg/960px-La_Moneda_en_llamas_11-09-1973.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b5/Golpe_de_Estado_1973.jpg/960px-Golpe_de_Estado_1973.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/10/Palacio_de_la_Moneda_I.jpg/960px-Palacio_de_la_Moneda_I.jpg',
    ],
    videoUrls: [
      '7IwFMOXVXrE',
      '4XSuqGsbaKI',
    ],
    sources: [
      'Wikipedia: Putsch in Chile 1973 | https://de.wikipedia.org/wiki/Putsch_in_Chile_1973',
      'Wikipedia (englisch): Project FUBELT | https://en.wikipedia.org/wiki/Project_FUBELT',
      'Wikipedia (englisch): Valech Report | https://en.wikipedia.org/wiki/Valech_Report',
      'Wikipedia (englisch): Military dictatorship of Chile | https://en.wikipedia.org/wiki/Military_dictatorship_of_Chile',
    ],
  ),

  MaterieLocationDetail(
    name: 'Contergan - Stolberg und der Prozess in Alsdorf',
    description:
        'Ein Schlafmittel, Tausende geschädigte Kinder und kein Urteil',
    detailedInfo:
        'Ab Oktober 1957 verkaufte die Firma Grünenthal aus Stolberg bei Aachen ein Schlafmittel ohne Rezept. Es galt als besonders harmlos und half auch gegen die Übelkeit in der Schwangerschaft. Dann kamen in vielen Ländern Kinder mit stark verkürzten Armen und Beinen zur Welt.\n\n1961 erkannten der Hamburger Kinderarzt Widukind Lenz und der australische Arzt William McBride unabhängig voneinander den Zusammenhang. Am 27. November 1961 nahm die Firma das Mittel vom Markt. Weltweit waren etwa 5000 bis 10.000 Kinder betroffen. Viele starben früh.\n\nDer Prozess begann 1968. Kein Saal in Aachen war groß genug, deshalb tagte das Gericht im Casino der Zeche Anna in Alsdorf. 1970 stellte es das Verfahren gegen Auflagen ein, ohne dass jemand verurteilt wurde. Die Familien erhielten 100 Millionen Mark und verzichteten dafür auf weitere Klagen.\n\nIn den USA verweigerte die Prüferin Frances Kelsey die Zulassung, weil ihr Nachweise fehlten. Das ersparte dort vielen Familien dieses Leid. In Deutschland entstand danach ein strengeres Arzneimittelgesetz. Wie es den Betroffenen geht und was in den Unterlagen steht, liest du in der Akte.',
    position: const LatLng(50.7710, 6.2270),
    category: LocationCategory.medicine,
    keywords: [
      'Contergan',
      'Grünenthal',
      'Thalidomid',
      'Alsdorf',
      'Widukind Lenz',
    ],
    date: DateTime(1961, 11, 27),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c8/Kevadon_%28thalidomide%29%2C_1960.jpg/960px-Kevadon_%28thalidomide%29%2C_1960.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Gr%C3%BCnenthal_1.jpg/960px-Gr%C3%BCnenthal_1.jpg',
    ],
    videoUrls: [
      'sJ23h46ra94',
      '3FAaxVY2ROc',
    ],
    sources: [
      'Wikipedia: Contergan-Skandal | https://de.wikipedia.org/wiki/Contergan-Skandal',
      'Wikipedia (englisch): Frances Oldham Kelsey | https://en.wikipedia.org/wiki/Frances_Oldham_Kelsey',
    ],
    akten: [
      'pharma_contergan',
    ],
  ),

  MaterieLocationDetail(
    name: 'Stasi-Zentrale - Berlin-Lichtenberg',
    description: 'Von hier aus überwachte ein Staat sein eigenes Volk',
    detailedInfo:
        'In Haus 1 an der Normannenstraße steht noch der Schreibtisch von Erich Mielke. Er leitete das Ministerium für Staatssicherheit von 1957 bis 1989. Zuletzt hatte es rund 91.000 feste Mitarbeiter und etwa 189.000 heimliche Zuträger. Kein anderer Geheimdienst der Zeit hatte so viele Leute für so wenige Einwohner.\n\nDie Stasi öffnete Briefe, verwanzte Wohnungen und las in Ehen und Freundschaften mit. Wer als Gegner galt, den sollte die „Zersetzung“ treffen. Dabei streute man falsche Geschichten und zerstörte Berufe und Beziehungen, bis der Mensch an sich selbst zweifelte.\n\nIm Herbst 1989 begann die Stasi, Akten zu schreddern. Bürger besetzten erst die Dienststellen in Erfurt und anderen Städten. Am 15. Januar 1990 drangen Tausende in die Zentrale in Berlin ein. So blieben über 110 Kilometer Akten erhalten. Wer überwacht wurde, darf seine Unterlagen bis heute lesen.\n\nIn Haus 1 ist jetzt ein Museum. Frag dich beim Rundgang ruhig, was dieselben Leute mit den Daten eines Handys hätten anfangen können. Mehr über die Akten selbst liest du in der verlinkten Akte.',
    position: const LatLng(52.5147, 13.4878),
    category: LocationCategory.surveillance,
    keywords: [
      'Stasi',
      'Mielke',
      'Zersetzung',
      'DDR',
      'Überwachung',
    ],
    date: DateTime(1990, 1, 15),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Ehemalige-Stasi-Zentrale-Frankfurter-Allee-Ruschestr-Berlin-Lichtenberg.jpg/960px-Ehemalige-Stasi-Zentrale-Frankfurter-Allee-Ruschestr-Berlin-Lichtenberg.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Ehemalige_Zentrale_der_Stasi_%28Former_secret_police_headquarters%29_-_geo-en.hlipp.de_-_13808.jpg/500px-Ehemalige_Zentrale_der_Stasi_%28Former_secret_police_headquarters%29_-_geo-en.hlipp.de_-_13808.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Bundesarchiv_Bild_183-1990-0116-014%2C_Berlin%2C_Stasi-Zentrale_gest%C3%BCrmt.jpg/500px-Bundesarchiv_Bild_183-1990-0116-014%2C_Berlin%2C_Stasi-Zentrale_gest%C3%BCrmt.jpg',
    ],
    videoUrls: [
      '5A0uch3i-lU',
      'TvqLStG72Fg',
    ],
    sources: [
      'Wikipedia: Ministerium für Staatssicherheit | https://de.wikipedia.org/wiki/Ministerium_f%C3%BCr_Staatssicherheit',
      'Wikipedia: Stasimuseum | https://de.wikipedia.org/wiki/Stasimuseum',
    ],
    akten: [
      'deutschland_stasi',
    ],
  ),

  MaterieLocationDetail(
    name: 'Abhörstation Bad Aibling',
    description:
        'Weiße Kugeln in Oberbayern, erst für die NSA, heute für den BND',
    detailedInfo:
        'Die weißen Kugeln bei Mietraching sehen aus wie riesige Golfbälle. Unter ihnen drehen sich Antennen, die Satelliten abhören. Nach dem Krieg zog die US-Armee auf den alten Flugplatz, ab 1971 führte dort die NSA die Aufsicht. Zeitweise arbeiteten hier 1800 Menschen. Die Station gehörte zum Netz Echelon, mit dem die USA und ihre Partner weltweit Gespräche mitlasen. Ein Ausschuss des Europäischen Parlaments kritisierte das 2001 auch wegen möglicher Wirtschaftsspionage.\n\nAm 30. September 2004 schlossen die Amerikaner den Standort offiziell. Der Bundesnachrichtendienst übernahm die Antennen und arbeitete dort weiter mit der NSA zusammen. Nach den Enthüllungen von Edward Snowden fragte ein Untersuchungsausschuss des Bundestags nach.\n\nDabei kam heraus, dass die NSA dem BND Suchbegriffe schickte, insgesamt rund 800.000. Das waren zum Beispiel Telefonnummern und E-Mail-Adressen. Ein Teil richtete sich gegen europäische Behörden und Firmen. Der BND vertrat außerdem die Ansicht, Daten von Satelliten würden im Weltraum erhoben und fielen deshalb nicht unter das Grundgesetz. Darüber haben damals viele den Kopf geschüttelt.\n\nDas Gelände ist gesperrt, von der Straße aus sind die Kugeln gut zu sehen.',
    position: const LatLng(47.8796, 11.9843),
    category: LocationCategory.surveillance,
    keywords: [
      'Bad Aibling',
      'NSA',
      'BND',
      'Echelon',
      'Selektoren',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Radomes_of_Bad_Aibling_Station_1.jpg/960px-Radomes_of_Bad_Aibling_Station_1.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Bad_aibling_station_3.jpg/960px-Bad_aibling_station_3.jpg',
    ],
    sources: [
      'Wikipedia: Bad Aibling Station | https://de.wikipedia.org/wiki/Bad_Aibling_Station',
      'Wikipedia (englisch): Bad Aibling Station | https://en.wikipedia.org/wiki/Bad_Aibling_Station',
      'Wikipedia: NSA-Untersuchungsausschuss | https://de.wikipedia.org/wiki/1._Untersuchungsausschuss_der_18._Wahlperiode_des_Deutschen_Bundestages',
    ],
    akten: [
      'deutschland_nsa_ausschuss',
    ],
    auch: [
      'vorhang|BND',
    ],
  ),

  MaterieLocationDetail(
    name: 'Karlsruhe - Stadt im Strahlenkranz',
    description: '32 Straßen und Wege laufen auf einen Turm zu',
    detailedInfo:
        'Von oben sieht Karlsruhe aus wie ein Fächer oder eine halbe Sonne. Vom Schlossturm gehen 32 Straßen und Wege in alle Richtungen ab. Neun davon bilden nach Süden die alte Stadt, die übrigen führen in Park und Wald. Markgraf Karl Wilhelm von Baden-Durlach legte am 17. Juni 1715 den Grundstein.\n\nDie Legende erzählt, er sei bei der Jagd im Hardtwald eingeschlafen. Im Traum sah er ein Schloss, das wie die Sonne in der Mitte lag, und die Straßen waren ihre Strahlen. Der Name bedeutet Karls Ruhe.\n\nAuf dem Marktplatz steht eine Pyramide aus Sandstein. Darunter liegt der Gründer begraben. Deshalb sehen manche Autoren in der Stadt einen verborgenen Plan mit ägyptischen Zeichen und Symbolen der Freimaurer. Schriftliche Hinweise der Erbauer gibt es dafür nicht. Die Pyramide entstand erst über hundert Jahre nach der Gründung, als ägyptische Formen in ganz Europa beliebt waren. Strahlenförmige Anlagen um ein Schloss waren damals ein Zeichen der Macht, das man auch aus Versailles kennt.\n\nHeute arbeiten hier der Bundesgerichtshof und das Bundesverfassungsgericht. So laufen in Karlsruhe noch immer viele Linien zusammen.',
    position: const LatLng(49.0136, 8.4044),
    category: LocationCategory.art,
    keywords: [
      'Karlsruhe',
      'Fächerstadt',
      'Pyramide',
      'Sonne',
      'Symbole',
    ],
    date: DateTime(1715, 6, 17),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Aerial_image_of_the_Karlsruhe_Schlossgarten_%28view_from_the_south%29.jpg/960px-Aerial_image_of_the_Karlsruhe_Schlossgarten_%28view_from_the_south%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/be/Karlsruhe_asv2022-10_img07_Schloss_Karlsruhe.jpg/960px-Karlsruhe_asv2022-10_img07_Schloss_Karlsruhe.jpg',
    ],
    videoUrls: [
      'SLZO1Mo8Pds',
    ],
    sources: [
      'Wikipedia: Karlsruhe | https://de.wikipedia.org/wiki/Karlsruhe',
      'Wikipedia: Schloss Karlsruhe | https://de.wikipedia.org/wiki/Schloss_Karlsruhe',
      'Wikipedia: Karlsruher Pyramide | https://de.wikipedia.org/wiki/Karlsruher_Pyramide',
      'Telegram-Kanal Weltenbibliothek, Bilder zum Stadtplan | https://t.me/weltenbibliothekbilder/73',
    ],
  ),

  MaterieLocationDetail(
    name: 'Wardenclyffe - Teslas Turm auf Long Island',
    description:
        'Ein Turm, der Nachrichten und vielleicht Strom ohne Draht senden sollte',
    detailedInfo:
        '1901 begann Nikola Tesla auf Long Island mit dem Bau eines mächtigen Sendeturms. Er wollte Nachrichten über den Atlantik schicken und träumte davon, später auch Strom ohne Draht zu übertragen. Der Bankier J. P. Morgan gab Geld, weigerte sich dann aber, mehr zu zahlen. 1906 ruhte die Arbeit, 1917 wurde der Turm abgerissen, um Schulden zu begleichen.\n\nDas Backsteingebäude von Stanford White steht noch. 2013 kauften es Freunde Teslas mit Spenden aus aller Welt und planen dort ein Museum.\n\nWarum der Turm wirklich fiel und was im Patent steht, erzählt die Akte.',
    position: const LatLng(40.9476, -72.8982),
    category: LocationCategory.technology,
    keywords: [
      'Tesla',
      'Wardenclyffe',
      'J. P. Morgan',
      'Strom',
      'Funk',
    ],
    date: DateTime(1901, 7, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3a/Wardenclyffe_Tower_-_1904.jpg/500px-Wardenclyffe_Tower_-_1904.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7b/Tesla_Broadcast_Tower_1904.jpeg/500px-Tesla_Broadcast_Tower_1904.jpeg',
    ],
    videoUrls: [
      'Bwb7Qp72Bjo',
    ],
    sources: [
      'Wikipedia (englisch): Wardenclyffe Tower | https://en.wikipedia.org/wiki/Wardenclyffe_Tower',
    ],
    akten: [
      'tesla_wardenclyffe',
    ],
  ),

  MaterieLocationDetail(
    name: 'Teslas Labor - Colorado Springs',
    description: 'Künstliche Blitze und rätselhafte Signale',
    detailedInfo:
        '1899 baute Nikola Tesla am Rand von Colorado Springs ein Labor aus Holz mit einer Spule von fünfzehn Metern Durchmesser. Damit erzeugte er Blitze, die über vierzig Meter lang gewesen sein sollen. Einmal legte er dabei den Generator des Kraftwerks lahm, und es wurde dunkel.\n\nIn einer Nacht empfing er regelmäßige Signale: eins, zwei, drei. Er hielt es für möglich, dass sie von einem anderen Planeten kamen. Die Zeitungen machten daraus eine Botschaft vom Mars. Was er gehört hat, weiß niemand sicher. Schon 1900 ging er zurück nach New York, 1904 wurde das Labor abgerissen.\n\nVor Ort erinnert nur noch wenig daran. Wohin seine Ideen führten, liest du in den Akten.',
    position: const LatLng(38.8310, -104.7950),
    category: LocationCategory.technology,
    keywords: [
      'Tesla',
      'Blitze',
      'Signale',
      'Mars',
      'Energie',
    ],
    date: DateTime(1899, 5, 1),
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e9/Nikola_Tesla%2C_with_his_equipment_EDIT.jpg/960px-Nikola_Tesla%2C_with_his_equipment_EDIT.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Tesla_Colorado_Springs_laboratory_exterior.jpg/960px-Tesla_Colorado_Springs_laboratory_exterior.jpg',
    ],
    sources: [
      'Wikipedia (englisch): Tesla Experimental Station | https://en.wikipedia.org/wiki/Tesla_Experimental_Station',
    ],
    akten: [
      'tesla_wardenclyffe',
      'tesla_nachlass',
    ],
  ),

  MaterieLocationDetail(
    name: 'HAARP - Gakona in Alaska',
    videoUrls: [
      'IgQzAjd_JHU',
    ],
    description: '180 Antennen, die zum Himmel senden',
    detailedInfo:
        'In der Wildnis Alaskas stehen 180 Antennenmasten in einem dichten Raster. Die Anlage schickt Kurzwellen mit 3,6 Megawatt in die Ionosphäre, die weit über dem Wetter liegt. Dort erwärmt sie für kurze Zeit ein kleines Gebiet. Bezahlt haben das zuerst Luftwaffe und Marine, auch um die Verbindung zu U-Booten zu erforschen. Seit August 2015 gehört die Anlage der Universität von Alaska.\n\nViele sind überzeugt, dass HAARP Unwetter und Erdbeben auslöst. Das Wetter entsteht aber in der untersten Luftschicht, und die nimmt diese Wellen kaum auf.\n\nDass Staaten trotzdem versucht haben, Wetter als Waffe zu nutzen, ist eine andere Geschichte. Sie steht in der Akte.',
    position: const LatLng(62.3900, -145.1500),
    category: LocationCategory.technology,
    keywords: [
      'HAARP',
      'Ionosphäre',
      'Alaska',
      'Wetter',
      'Antennen',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e0/HAARP_Antenna_Grid_with_Electrical_Transformers.jpg/960px-HAARP_Antenna_Grid_with_Electrical_Transformers.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/HAARP20l.jpg/960px-HAARP20l.jpg',
    ],
    sources: [
      'Wikipedia: High Frequency Active Auroral Research Program | https://de.wikipedia.org/wiki/High_Frequency_Active_Auroral_Research_Program',
      'Universität von Alaska, Fragen und Antworten zu HAARP | https://haarp.gi.alaska.edu/faq',
    ],
    akten: [
      'geheime_orte_wetterwaffe',
    ],
  ),
  MaterieLocationDetail(
    name: 'Bletchley Park - Enigma-Entschlüsselung',
    description:
        'Hier wurde im Zweiten Weltkrieg der Code der deutschen Enigma geknackt (1939-1945)',
    detailedInfo:
        'Was geschah\nIn einem Landhaus nördlich von London arbeiteten im Zweiten Weltkrieg bis zu 10.000 Menschen, die meisten davon Frauen, an der Entschlüsselung deutscher Funksprüche. Alan Turing baute mit anderen die Maschine „Bombe“, die die täglichen Schlüssel der Enigma fand. Mit Colossus entstand hier einer der ersten elektronischen Rechner.\n\nWas man heute weiß\nAlles blieb bis in die 1970er-Jahre geheim, die Beteiligten durften nicht einmal ihren Familien davon erzählen. Historiker schätzen, dass die Arbeit den Krieg um Monate verkürzt hat. Turing wurde 1952 wegen seiner Homosexualität verurteilt und starb 1954. 2013 wurde er begnadigt.',
    position: const LatLng(51.9969, -0.7419),
    category: LocationCategory.technology,
    keywords: const [
      'Enigma',
      'Alan Turing',
      'Codeknacker',
      'Zweiter Weltkrieg',
      'Computer',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/43/Bletchley_Park_Mansion.jpg/960px-Bletchley_Park_Mansion.jpg'
    ],
    videoUrls: const ['5j09jnWQZqw'],
    sources: const [
      'Wikipedia: Bletchley Park | https://de.wikipedia.org/wiki/Bletchley_Park',
      'Bletchley Park, eigene Seite | https://bletchleypark.org.uk/',
    ],
    date: DateTime(1939),
    leute: const [
      'Alan Turing (Mathematiker)',
      'Joan Clarke (Kryptologin)',
      'Tommy Flowers (baute Colossus)',
    ],
    verbindungen: [
      KartenVerbindung(
        'GCHQ - Cheltenham',
        'Aus der Gruppe in Bletchley Park ging nach dem Krieg der Geheimdienst GCHQ hervor.',
        '1946',
        'Wikipedia: Bletchley Park | https://de.wikipedia.org/wiki/Bletchley_Park',
      ),
    ],
    zeitleiste: [
      '1939: Beginn der Arbeit',
      '1940: Erste „Bombe“ läuft',
      '1944: Colossus',
      '1974: Geheimnis wird gelüftet',
      '2013: Begnadigung Turings',
    ],
  ),
  MaterieLocationDetail(
    name: 'Los Alamos - Manhattan-Projekt',
    description:
        'Geheimes Labor, in dem die ersten Atombomben gebaut wurden (ab 1943)',
    detailedInfo:
        'Was geschah\nAuf einer abgelegenen Hochebene in New Mexico ließ die US-Armee 1943 eine geheime Stadt bauen. Unter Robert Oppenheimer entwickelten hier Physiker aus vielen Ländern die Atombombe, aus Angst, Deutschland könnte schneller sein. Am 16. Juli 1945 explodierte beim Trinity-Test die erste Bombe.\n\nWas man heute weiß\nDrei Wochen später fielen die Bomben auf Hiroshima und Nagasaki. Mit Klaus Fuchs arbeitete ein Spion der Sowjetunion im Labor, er gab die Baupläne weiter. Das Labor forscht bis heute an Atomwaffen. Viele Beteiligte setzten sich später gegen das Wettrüsten ein.',
    position: const LatLng(35.8758, -106.3228),
    category: LocationCategory.science,
    keywords: const [
      'Atombombe',
      'Oppenheimer',
      'Manhattan-Projekt',
      'Kernforschung',
      'New Mexico',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/0/0b/Los_Alamos_Tech_Area_annotated.jpg'
    ],
    videoUrls: const ['A9eyn6_sFm4'],
    sources: const [
      'Wikipedia: Los Alamos National Laboratory | https://de.wikipedia.org/wiki/Los_Alamos_National_Laboratory',
      'Los Alamos National Laboratory, Geschichte | https://www.lanl.gov/about/history-innovation',
    ],
    date: DateTime(1943),
    leute: const [
      'J. Robert Oppenheimer (wissenschaftlicher Leiter)',
      'Leslie Groves (General)',
      'Klaus Fuchs (Spion)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Hiroshima Atombombe',
        'Die Bombe „Little Boy“, die Hiroshima zerstörte, wurde in Los Alamos gebaut.',
        '1945',
        'Wikipedia: Los Alamos National Laboratory | https://de.wikipedia.org/wiki/Los_Alamos_National_Laboratory',
      ),
    ],
    zeitleiste: [
      '1943: Gründung',
      '1945: Trinity-Test',
      '1950: Klaus Fuchs gesteht',
    ],
  ),
  MaterieLocationDetail(
    name: 'Villa der Wannsee-Konferenz - Berlin',
    description:
        'Hier planten Spitzenbeamte am 20. Januar 1942 den Mord an den Juden Europas',
    detailedInfo:
        'Was geschah\nAm 20. Januar 1942 lud Reinhard Heydrich 15 hohe Beamte aus Ministerien, Partei und SS in diese Villa am Wannsee. In knapp zwei Stunden besprachen sie, wie die Ermordung von elf Millionen Juden in Europa organisiert werden sollte. Adolf Eichmann schrieb das Protokoll.\n\nWas man heute weiß\nEine einzige Abschrift des Protokolls überstand den Krieg. Ein amerikanischer Ermittler fand sie 1947 in Akten des Auswärtigen Amtes. Sie ist eines der wichtigsten Dokumente über den Holocaust. Seit 1992 ist die Villa eine Gedenkstätte mit freiem Eintritt.',
    position: const LatLng(52.4329, 13.1655),
    category: LocationCategory.wars,
    keywords: const [
      'Holocaust',
      'Heydrich',
      'Eichmann',
      'Nationalsozialismus',
      'Protokoll',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7f/Haus_der_Wannsee-Konferenz_02-2014.jpg/960px-Haus_der_Wannsee-Konferenz_02-2014.jpg'
    ],
    videoUrls: const ['YEF9Mccrsrg'],
    sources: const [
      'Wikipedia: Wannseekonferenz | https://de.wikipedia.org/wiki/Wannseekonferenz',
      'Gedenkstätte Haus der Wannsee-Konferenz | https://www.ghwk.de/',
    ],
    date: DateTime(1942),
    leute: const [
      'Reinhard Heydrich (lud ein)',
      'Adolf Eichmann (schrieb das Protokoll)',
      'Robert Kempner (fand das Protokoll)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Justizpalast Nürnberg - Prozesse 1945',
        'Das Protokoll der Konferenz wurde in den Nürnberger Folgeprozessen als Beweis verwendet.',
        '1947',
        'Wikipedia: Wannseekonferenz | https://de.wikipedia.org/wiki/Wannseekonferenz',
      ),
    ],
    zeitleiste: [
      '1942: Konferenz',
      '1947: Protokoll gefunden',
      '1992: Gedenkstätte eröffnet',
    ],
  ),
  MaterieLocationDetail(
    name: 'Justizpalast Nürnberg - Prozesse 1945',
    description:
        'Im Saal 600 standen ab 1945 die Hauptkriegsverbrecher vor Gericht',
    detailedInfo:
        'Was geschah\nVom 20. November 1945 bis zum 1. Oktober 1946 verhandelten Richter aus den USA, Großbritannien, Frankreich und der Sowjetunion gegen 24 Männer der NS-Führung. Erstmals wurden Führer eines Staates für Angriffskrieg und Verbrechen gegen die Menschlichkeit verurteilt. Zwölf erhielten die Todesstrafe.\n\nWas man heute weiß\nDie Prozesse schufen Grundsätze, auf denen heute der Internationale Strafgerichtshof in Den Haag steht. Kritiker sprachen damals von Siegerjustiz, weil Taten der Alliierten nicht verhandelt wurden. Der Saal 600 ist heute ein Museum und war bis 2020 noch ein Gerichtssaal.',
    position: const LatLng(49.4547, 11.0464),
    category: LocationCategory.wars,
    keywords: const [
      'Nürnberger Prozesse',
      'Kriegsverbrechen',
      'Völkerrecht',
      'Göring',
      'Saal 600',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Nuremberg_Aerial_Justizpalast.JPG/960px-Nuremberg_Aerial_Justizpalast.JPG'
    ],
    videoUrls: const ['mu3sZtjPmfE'],
    sources: const [
      'Wikipedia: Justizpalast (Nürnberg) | https://de.wikipedia.org/wiki/Justizpalast_(N%C3%BCrnberg)',
      'Memorium Nürnberger Prozesse | https://museen.nuernberg.de/memorium-nuernberger-prozesse',
    ],
    date: DateTime(1945),
    leute: const [
      'Robert H. Jackson (Hauptankläger der USA)',
      'Hermann Göring (Angeklagter)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Villa der Wannsee-Konferenz - Berlin',
        'Das Protokoll von Wannsee wurde 1947 im Wilhelmstraßen-Prozess in Nürnberg vorgelegt.',
        '1947',
        'Wikipedia: Justizpalast (Nürnberg) | https://de.wikipedia.org/wiki/Justizpalast_(N%C3%BCrnberg)',
      ),
    ],
    zeitleiste: [
      '1945: Prozessbeginn',
      '1946: Urteile',
      '1946 bis 1949: Zwölf Folgeprozesse',
      '2002: Internationaler Strafgerichtshof',
    ],
  ),
  MaterieLocationDetail(
    name: 'Sender Gleiwitz - Überfall 1939',
    description:
        'Ein von der SS vorgetäuschter Angriff diente als Vorwand für den Zweiten Weltkrieg',
    detailedInfo:
        'Was geschah\nAm Abend des 31. August 1939 überfielen SS-Männer in polnischer Kleidung den deutschen Radiosender in Gleiwitz und sendeten einen kurzen Aufruf auf Polnisch. Sie ließen einen ermordeten Häftling als angeblichen Angreifer zurück. Am nächsten Morgen behauptete Hitler, Polen habe Deutschland angegriffen.\n\nWas man heute weiß\nDer Überfall ist eines der bekanntesten Beispiele für eine Aktion unter falscher Flagge. Der Leiter, Alfred Naujocks, beschrieb sie nach dem Krieg vor Gericht. Der Holzturm des Senders steht noch, er ist der höchste Holzturm Europas.',
    position: const LatLng(50.3133, 18.6888),
    category: LocationCategory.falseFlags,
    keywords: const [
      'Falsche Flagge',
      'Zweiter Weltkrieg',
      'SS',
      'Polen',
      'Propaganda',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/Radiostacja-gliwicka-2012.jpg/960px-Radiostacja-gliwicka-2012.jpg'
    ],
    videoUrls: const ['51Ccoe8FEf8'],
    sources: const [
      'Wikipedia: Sender Gleiwitz | https://de.wikipedia.org/wiki/Sender_Gleiwitz',
      'Wikipedia: Überfall auf den Sender Gleiwitz | https://de.wikipedia.org/wiki/%C3%9Cberfall_auf_den_Sender_Gleiwitz',
    ],
    date: DateTime(1939),
    leute: const [
      'Alfred Naujocks (leitete den Überfall)',
      'Franciszek Honiok (ermordet, als Angreifer ausgegeben)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Reichstagsbrand - Berlin 1933',
        'Beide Ereignisse nutzte die NS-Führung als Vorwand, das eine für Notverordnungen, das andere für den Krieg.',
        '1939',
        'Wikipedia: Sender Gleiwitz | https://de.wikipedia.org/wiki/Sender_Gleiwitz',
      ),
    ],
    zeitleiste: [
      '31. August 1939: Überfall',
      '1. September 1939: Angriff auf Polen',
      '1945: Naujocks sagt in Nürnberg aus',
    ],
  ),
  MaterieLocationDetail(
    name: 'Reichstagsbrand - Berlin 1933',
    description:
        'Der Brand des Parlaments diente den Nationalsozialisten zur Abschaffung der Grundrechte',
    detailedInfo:
        'Was geschah\nAm Abend des 27. Februar 1933 brannte der Plenarsaal des Reichstags. Die Polizei fand den Niederländer Marinus van der Lubbe im Gebäude. Schon am nächsten Tag setzte die Regierung Hitler mit der Reichstagsbrandverordnung die Grundrechte außer Kraft. Tausende Kommunisten und Sozialdemokraten wurden verhaftet.\n\nWas man heute weiß\nOb van der Lubbe allein handelte oder die SA beteiligt war, streiten Historiker bis heute. Die These vom Einzeltäter vertrat vor allem Fritz Tobias. Andere Forscher halten den Brand für zu groß für einen Einzelnen. Sicher ist, dass die Nazis ihn sofort für ihre Diktatur nutzten. Van der Lubbe wurde 2007 nachträglich freigesprochen.',
    position: const LatLng(52.5186, 13.3761),
    category: LocationCategory.revolution,
    keywords: const [
      'Reichstag',
      'Notverordnung',
      'Marinus van der Lubbe',
      'Nationalsozialismus',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/20/Reichstagsbrand.jpg/960px-Reichstagsbrand.jpg'
    ],
    videoUrls: const ['Segmz0KJPqc'],
    sources: const [
      'Wikipedia: Reichstagsbrand | https://de.wikipedia.org/wiki/Reichstagsbrand',
      'Deutsches Historisches Museum: Der Reichstagsbrand | https://www.dhm.de/lemo/kapitel/ns-regime/etablierung-der-ns-herrschaft/reichstagsbrand',
    ],
    date: DateTime(1933),
    leute: const [
      'Marinus van der Lubbe (verurteilt, 1934 hingerichtet)',
      'Fritz Tobias (Historiker)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Sender Gleiwitz - Überfall 1939',
        'Beide Ereignisse dienten der NS-Führung als Vorwand.',
        '1939',
        'Wikipedia: Reichstagsbrand | https://de.wikipedia.org/wiki/Reichstagsbrand',
      ),
      KartenVerbindung(
        'Berliner Mauerfall',
        'Das Reichstagsgebäude stand direkt an der Mauer, nach 1990 zog der Bundestag ein.',
        '1999',
        'Wikipedia: Reichstagsbrand | https://de.wikipedia.org/wiki/Reichstagsbrand',
      ),
    ],
    zeitleiste: [
      '1933: Brand und Verordnung',
      '1934: Hinrichtung van der Lubbes',
      '2007: Urteil aufgehoben',
    ],
  ),
  MaterieLocationDetail(
    name: 'Golf von Tonkin - Zwischenfall 1964',
    description:
        'Ein zweiter Angriff, den es so nicht gab, führte die USA in den Vietnamkrieg',
    detailedInfo:
        'Was geschah\nAm 2. August 1964 lieferte sich der Zerstörer USS Maddox ein Gefecht mit nordvietnamesischen Booten. Am 4. August meldete die Besatzung einen zweiten Angriff. Präsident Johnson ließ Ziele bombardieren, der Kongress gab ihm mit der Tonkin-Resolution fast freie Hand für den Krieg.\n\nWas man heute weiß\nEine Studie der NSA, freigegeben 2005, zeigt, dass es den zweiten Angriff nicht gab. Funksprüche wurden falsch gedeutet und weitergegeben. Schon damals zweifelte der Kapitän an den Meldungen. Der Fall gilt als Beispiel, wie ein Krieg auf falschen Angaben begann.',
    position: const LatLng(19.7833, 106.5183),
    category: LocationCategory.falseFlags,
    keywords: const [
      'Vietnamkrieg',
      'USS Maddox',
      'Tonkin-Resolution',
      'NSA',
      'Kriegsgrund',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/b/b4/USS_Maddox_%28DD-731%29_is_refueled_in_the_South_China_Sea_in_1964.jpg'
    ],
    sources: const [
      'Wikipedia: Tonkin-Zwischenfall | https://de.wikipedia.org/wiki/Tonkin-Zwischenfall',
      'NSA: Skunks, Bogies, Silent Hounds and the Flying Fish (2005) | https://www.nsa.gov/portals/75/documents/news-features/declassified-documents/gulf-of-tonkin/articles/release-1/rel1_skunks_bogies.pdf',
    ],
    date: DateTime(1964),
    leute: const [
      'Lyndon B. Johnson (Präsident)',
      'John J. Herrick (Kommandant)',
      'Robert McNamara (Verteidigungsminister)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Vietnam-Krieg - Saigon',
        'Die Tonkin-Resolution machte den großen Einsatz der USA in Vietnam möglich.',
        '1964',
        'Wikipedia: Tonkin-Zwischenfall | https://de.wikipedia.org/wiki/Tonkin-Zwischenfall',
      ),
      KartenVerbindung(
        'NSA Hauptquartier - Fort Meade',
        'Die NSA veröffentlichte 2005 die Studie, die den zweiten Angriff als Irrtum zeigt.',
        '2005',
        'Wikipedia: Tonkin-Zwischenfall | https://de.wikipedia.org/wiki/Tonkin-Zwischenfall',
      ),
    ],
    zeitleiste: [
      '2. August 1964: Erstes Gefecht',
      '4. August 1964: Angeblicher zweiter Angriff',
      '7. August 1964: Tonkin-Resolution',
      '2005: NSA-Studie freigegeben',
    ],
  ),
  MaterieLocationDetail(
    name: 'Platz des Himmlischen Friedens - 1989',
    description:
        'Die Armee schlug am 4. Juni 1989 die Demokratiebewegung in Peking nieder',
    detailedInfo:
        'Was geschah\nIm Frühjahr 1989 versammelten sich Hunderttausende Studenten und Arbeiter auf dem Platz in Peking. Sie forderten Meinungsfreiheit und ein Ende der Korruption. In der Nacht zum 4. Juni rückte die Armee mit Panzern ein und schoss auf Menschen in den Straßen rund um den Platz.\n\nWas man heute weiß\nWie viele starben, ist bis heute nicht bekannt, Schätzungen reichen von mehreren Hundert bis zu Tausenden. Das Bild eines Mannes, der sich allein vor eine Kolonne Panzer stellt, ging um die Welt. In China ist das Thema zensiert, viele junge Menschen kennen das Bild nicht.',
    position: const LatLng(39.9033, 116.3917),
    category: LocationCategory.revolution,
    keywords: const [
      'Tian’anmen',
      'Studenten',
      'Panzermann',
      'Zensur',
      'China',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/e/e7/Ud%C3%A1losti_na_n%C3%A1m%C4%9Bst%C3%AD_Tian_an_men%2C_%C4%8C%C3%ADna_1989%2C_foto_Ji%C5%99%C3%AD_Tondl.jpg'
    ],
    videoUrls: const ['2Gpod1FBwcU'],
    sources: const [
      'Wikipedia: Tian’anmen-Massaker | https://de.wikipedia.org/wiki/Tian%E2%80%99anmen-Massaker',
      'Amnesty International: Tiananmen | https://www.amnesty.org/en/latest/news/2019/06/china-tiananmen-crackdown-30-years/',
    ],
    date: DateTime(1989),
    leute: const [
      'Zhao Ziyang (Parteichef, besuchte die Studenten und wurde abgesetzt)',
      'Li Peng (Ministerpräsident)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Berliner Mauerfall',
        'Im selben Jahr endeten in Europa die Diktaturen des Ostblocks friedlich, in China nicht.',
        '1989',
        'Wikipedia: Tian’anmen-Massaker | https://de.wikipedia.org/wiki/Tian%E2%80%99anmen-Massaker',
      ),
    ],
    zeitleiste: [
      'April 1989: Beginn der Proteste',
      '20. Mai 1989: Kriegsrecht',
      '4. Juni 1989: Niederschlagung',
    ],
  ),
  MaterieLocationDetail(
    name: 'Bhopal - Giftgas-Katastrophe 1984',
    description:
        'Aus einer Fabrik strömte giftiges Gas und tötete Tausende Menschen (1984)',
    detailedInfo:
        'Was geschah\nIn der Nacht zum 3. Dezember 1984 traten aus einem Tank der Pestizidfabrik von Union Carbide rund 40 Tonnen Methylisocyanat aus. Die Wolke zog über die schlafende Stadt. Tausende Menschen starben in wenigen Tagen, Hunderttausende wurden verletzt.\n\nWas man heute weiß\nSicherheitsanlagen waren abgeschaltet oder kaputt, um Kosten zu sparen. Union Carbide zahlte 1989 rund 470 Millionen Dollar, nach Ansicht der Opfer viel zu wenig. Der Chef der Firma, Warren Anderson, kam nie vor ein indisches Gericht. Der Boden um die Fabrik ist bis heute vergiftet.',
    position: const LatLng(23.2808, 77.4106),
    category: LocationCategory.disasters,
    keywords: const [
      'Union Carbide',
      'Methylisocyanat',
      'Industrieunfall',
      'Indien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Bhopal-Union_Carbide_1.jpg/960px-Bhopal-Union_Carbide_1.jpg'
    ],
    videoUrls: const ['d2oq9lgBp_A'],
    sources: const [
      'Wikipedia: Katastrophe von Bhopal | https://de.wikipedia.org/wiki/Katastrophe_von_Bhopal',
      'Amnesty International: Clouds of Injustice (2004) | https://www.amnesty.org/en/documents/asa20/015/2004/en/',
    ],
    date: DateTime(1984),
    leute: const [
      'Warren Anderson (Chef von Union Carbide)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Tschernobyl Reaktor-Katastrophe - Ukraine',
        'Bhopal und Tschernobyl gelten als die schwersten Industrieunfälle der 1980er-Jahre.',
        '1986',
        'Wikipedia: Katastrophe von Bhopal | https://de.wikipedia.org/wiki/Katastrophe_von_Bhopal',
      ),
    ],
    zeitleiste: [
      '1984: Gasaustritt',
      '1989: Vergleich mit Union Carbide',
      '2010: Urteil gegen indische Manager',
    ],
  ),
  MaterieLocationDetail(
    name: 'Three Mile Island - Reaktorunfall 1979',
    description:
        'Teilweise Kernschmelze in Pennsylvania, der schwerste Atomunfall der USA (1979)',
    detailedInfo:
        'Was geschah\nAm 28. März 1979 fiel in Block 2 die Kühlung aus, ein Ventil blieb offen, und die Mannschaft deutete die Anzeigen falsch. Etwa die Hälfte des Reaktorkerns schmolz. Radioaktives Gas wurde abgelassen, Schwangere und Kinder im Umkreis sollten die Gegend verlassen.\n\nWas man heute weiß\nDie Untersuchungen fanden keine messbare Zunahme von Krebs in der Umgebung, einige Bewohner bezweifeln das. Der Unfall stoppte in den USA für Jahrzehnte den Bau neuer Reaktoren. Zwölf Tage vorher war der Film „Das China-Syndrom“ über einen solchen Unfall ins Kino gekommen.',
    position: const LatLng(40.1547, -76.725),
    category: LocationCategory.disasters,
    keywords: const [
      'Kernschmelze',
      'Atomkraft',
      'Pennsylvania',
      'Reaktor',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/7/7e/Three_Mile_Island_%28color%29-2.jpg'
    ],
    videoUrls: const ['i6I1XVwlvXc'],
    sources: const [
      'Wikipedia: Kernkraftwerk Three Mile Island | https://de.wikipedia.org/wiki/Kernkraftwerk_Three_Mile_Island',
      'U.S. NRC: Backgrounder on the Three Mile Island Accident | https://www.nrc.gov/reading-rm/doc-collections/fact-sheets/3mile-isle.html',
    ],
    date: DateTime(1979),
    leute: const [
      'Jimmy Carter (Präsident, besuchte das Kraftwerk)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Tschernobyl Reaktor-Katastrophe - Ukraine',
        'Sieben Jahre nach Three Mile Island geschah in Tschernobyl der schwerste Atomunfall.',
        '1986',
        'Wikipedia: Kernkraftwerk Three Mile Island | https://de.wikipedia.org/wiki/Kernkraftwerk_Three_Mile_Island',
      ),
      KartenVerbindung(
        'Fukushima Nuklearkatastrophe - Japan',
        'Three Mile Island, Tschernobyl und Fukushima sind die drei großen Reaktorunfälle.',
        '2011',
        'Wikipedia: Kernkraftwerk Three Mile Island | https://de.wikipedia.org/wiki/Kernkraftwerk_Three_Mile_Island',
      ),
    ],
    zeitleiste: [
      '1979: Unfall',
      '1993: Aufräumen abgeschlossen',
      '2019: Block 1 abgeschaltet',
    ],
  ),
  MaterieLocationDetail(
    name: 'Sturm auf das Kapitol - Washington 2021',
    description:
        'Anhänger Donald Trumps stürmten am 6. Januar 2021 das Parlament der USA',
    detailedInfo:
        'Was geschah\nAm 6. Januar 2021 sollte der Kongress den Wahlsieg von Joe Biden bestätigen. Nach einer Rede Donald Trumps zogen Tausende zum Kapitol, viele drangen ein. Abgeordnete flohen, fünf Menschen starben im Umfeld, über 140 Polizisten wurden verletzt.\n\nWas man heute weiß\nTrump hatte behauptet, die Wahl sei gestohlen. Über 60 Gerichte fanden dafür keine Belege. Mehr als 1.500 Menschen wurden angeklagt. Ein Ausschuss des Kongresses untersuchte den Tag ausführlich. Nach seiner Rückkehr ins Amt 2025 begnadigte Trump fast alle Verurteilten.',
    position: const LatLng(38.8897, -77.0092),
    category: LocationCategory.geopolitics,
    keywords: const [
      'Kapitol',
      'Donald Trump',
      'Wahl 2020',
      '6. Januar',
      'Demokratie',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d3/2021_storming_of_the_United_States_Capitol_09.jpg/960px-2021_storming_of_the_United_States_Capitol_09.jpg'
    ],
    videoUrls: const ['MXLEhAx3GQY'],
    sources: const [
      'Wikipedia: Sturm auf das Kapitol in Washington 2021 | https://de.wikipedia.org/wiki/Sturm_auf_das_Kapitol_in_Washington_2021',
      'Bericht des Untersuchungsausschusses (2022) | https://www.govinfo.gov/app/details/GPO-J6-REPORT',
    ],
    date: DateTime(2021),
    leute: const [
      'Donald Trump (Präsident bis Januar 2021)',
      'Mike Pence (Vizepräsident)',
    ],
    verbindungen: [
      KartenVerbindung(
        'QAnon: Wie die Bewegung entstand',
        'Viele Teilnehmer trugen Zeichen von QAnon, der Mann mit den Hörnern war ein bekannter Anhänger.',
        '2021',
        'Wikipedia: Sturm auf das Kapitol in Washington 2021 | https://de.wikipedia.org/wiki/Sturm_auf_das_Kapitol_in_Washington_2021',
      ),
    ],
    zeitleiste: [
      '3. November 2020: Wahl',
      '6. Januar 2021: Sturm auf das Kapitol',
      'Dezember 2022: Bericht des Ausschusses',
      'Januar 2025: Begnadigungen',
    ],
  ),
  MaterieLocationDetail(
    name: 'Lockerbie - Anschlag auf Pan Am 103',
    videoUrls: [
      'SC0Vc4sUnMU',
    ],
    description:
        'Eine Bombe zerstörte am 21. Dezember 1988 ein Flugzeug über Schottland',
    detailedInfo:
        'Was geschah\nAm 21. Dezember 1988 explodierte eine Bombe im Gepäckraum des Pan-Am-Flugs 103 von London nach New York. Alle 259 Menschen an Bord und elf Bewohner von Lockerbie starben, als Teile des Flugzeugs auf die Stadt fielen.\n\nWas man heute weiß\n2001 wurde der libysche Agent Abdelbaset al-Megrahi verurteilt. Libyen übernahm 2003 die Verantwortung und zahlte Entschädigung. Angehörige zweifeln bis heute, ob al-Megrahi wirklich der Täter war, eine Prüfkommission ließ 2020 eine neue Berufung zu, die scheiterte. Seit 2022 steht ein weiterer Libyer in den USA vor Gericht.',
    position: const LatLng(55.1156, -3.3586),
    category: LocationCategory.disasters,
    keywords: const [
      'Pan Am 103',
      'Libyen',
      'Terror',
      'Gaddafi',
      'Flugzeug',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/Pan_American_World_Airways_-_Pan_Am_Boeing_747-121_N739PA_%22Clipper_Maid_of_the_Seas%22_%2825017912834%29.jpg/960px-Pan_American_World_Airways_-_Pan_Am_Boeing_747-121_N739PA_%22Clipper_Maid_of_the_Seas%22_%2825017912834%29.jpg'
    ],
    sources: const [
      'Wikipedia: Lockerbie-Anschlag | https://de.wikipedia.org/wiki/Lockerbie-Anschlag',
      'FBI: Pan Am 103 Bombing | https://www.fbi.gov/history/cases-and-criminals/pan-am-103-bombing',
    ],
    date: DateTime(1988),
    leute: const [
      'Abdelbaset al-Megrahi (verurteilt)',
      'Jim Swire (Vater eines Opfers)',
    ],
    verbindungen: [
      KartenVerbindung(
        '9/11 - World Trade Center',
        'Vor dem 11. September 2001 war Lockerbie der schwerste Terroranschlag auf Amerikaner.',
        '2001',
        'Wikipedia: Lockerbie-Anschlag | https://de.wikipedia.org/wiki/Lockerbie-Anschlag',
      ),
    ],
    zeitleiste: [
      '1988: Anschlag',
      '2001: Urteil',
      '2003: Libyen übernimmt Verantwortung',
      '2022: Anklage in den USA',
    ],
  ),
  MaterieLocationDetail(
    name: 'Tuskegee - Syphilis-Studie',
    description:
        'Kranken schwarzen Männern wurde 40 Jahre lang eine Behandlung verweigert (1932-1972)',
    detailedInfo:
        'Was geschah\nVon 1932 bis 1972 beobachtete der Gesundheitsdienst der USA in Alabama 399 schwarze Männer mit Syphilis, ohne sie zu behandeln. Man sagte ihnen, sie hätten „schlechtes Blut“. Selbst als ab 1947 Penicillin als Heilmittel bereitstand, bekamen sie es nicht.\n\nWas man heute weiß\nEin Mitarbeiter, Peter Buxtun, machte die Studie 1972 öffentlich. Viele der Männer waren gestorben, Frauen und Kinder angesteckt. Präsident Clinton entschuldigte sich 1997. Der Fall führte zu strengen Regeln für Versuche an Menschen und erklärt bis heute das Misstrauen vieler schwarzer Amerikaner gegenüber der Medizin.',
    position: const LatLng(32.4303, -85.7078),
    category: LocationCategory.medicine,
    keywords: const [
      'Menschenversuche',
      'Syphilis',
      'Rassismus',
      'Ethik',
      'Medizin',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/e/ef/Tuskegee_study.jpg'
    ],
    videoUrls: const ['TfqSi1FoK-U'],
    sources: const [
      'Wikipedia: Tuskegee-Syphilis-Studie | https://de.wikipedia.org/wiki/Tuskegee-Syphilis-Studie',
      'CDC: The U.S. Public Health Service Untreated Syphilis Study at Tuskegee | https://www.cdc.gov/tuskegee/about/index.html',
    ],
    date: DateTime(1932),
    leute: const [
      'Peter Buxtun (deckte die Studie auf)',
      'Bill Clinton (entschuldigte sich 1997)',
    ],
    verbindungen: [
      KartenVerbindung(
        'CDC - Atlanta',
        'Die Gesundheitsbehörde CDC führte die Studie in ihren letzten Jahren weiter.',
        '1972',
        'Wikipedia: Tuskegee-Syphilis-Studie | https://de.wikipedia.org/wiki/Tuskegee-Syphilis-Studie',
      ),
    ],
    zeitleiste: [
      '1932: Beginn',
      '1947: Penicillin verfügbar',
      '1972: Aufgedeckt',
      '1997: Entschuldigung des Präsidenten',
    ],
  ),
  MaterieLocationDetail(
    name: 'Kubakrise - Raketenstellungen bei San Cristóbal',
    description:
        'Sowjetische Atomraketen auf Kuba brachten die Welt an den Rand eines Atomkriegs (1962)',
    detailedInfo:
        'Was geschah\nAm 14. Oktober 1962 fotografierte ein Aufklärungsflugzeug der USA bei San Cristóbal Stellungen für sowjetische Atomraketen. Präsident Kennedy ließ Kuba mit Schiffen absperren. Dreizehn Tage lang drohte ein Atomkrieg.\n\nWas man heute weiß\nErst Jahrzehnte später wurde bekannt, wie knapp es war: Am 27. Oktober wollte die Besatzung eines sowjetischen U-Boots einen Atomtorpedo abfeuern. Der Offizier Wassili Archipow stimmte dagegen. Die Krise endete mit dem Abzug der Raketen und, geheim, dem Abzug amerikanischer Raketen aus der Türkei.',
    position: const LatLng(23.1166, -82.3885),
    category: LocationCategory.geopolitics,
    keywords: const [
      'Kubakrise',
      'Kennedy',
      'Chruschtschow',
      'Atomraketen',
      'Kalter Krieg',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/Cuban_missiles.jpg/960px-Cuban_missiles.jpg'
    ],
    videoUrls: const ['oTxSomaC-j8'],
    sources: const [
      'Wikipedia: Kubakrise | https://de.wikipedia.org/wiki/Kubakrise',
      'JFK Library: The Cuban Missile Crisis | https://www.jfklibrary.org/learn/about-jfk/jfk-in-history/cuban-missile-crisis',
    ],
    date: DateTime(1962),
    leute: const [
      'John F. Kennedy (Präsident)',
      'Nikita Chruschtschow (Staatschef)',
      'Wassili Archipow (verhinderte den Abschuss)',
    ],
    verbindungen: [
      KartenVerbindung(
        'Kalter Krieg Beginn - Berlin',
        'Die Krisen um Berlin und Kuba waren die gefährlichsten des Kalten Krieges.',
        '1962',
        'Wikipedia: Kubakrise | https://de.wikipedia.org/wiki/Kubakrise',
      ),
      KartenVerbindung(
        'JFK Attentat - Dallas',
        'Ein Jahr nach der Kubakrise wurde Kennedy in Dallas erschossen.',
        '1963',
        'Wikipedia: Kubakrise | https://de.wikipedia.org/wiki/Kubakrise',
      ),
    ],
    zeitleiste: [
      '14. Oktober 1962: Luftbilder',
      '22. Oktober 1962: Seeblockade',
      '27. Oktober 1962: Gefahr im U-Boot',
      '28. Oktober 1962: Einigung',
    ],
  ),
];
