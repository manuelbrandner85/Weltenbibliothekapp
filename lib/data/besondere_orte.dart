// Places of the "Geheime Karte" with photo and story.

import 'akten/akten_modell.dart';
import 'erklaert/erklaert_modell.dart';

class BesondererOrt {
  const BesondererOrt({
    required this.id,
    required this.name,
    required this.land,
    required this.gruppe,
    required this.lat,
    required this.lng,
    required this.text,
    required this.quellen,
    this.bild,
    this.verweise = const [],
  });

  /// The name of the first version, stored for visited places.
  final String id;
  final String name;
  final String land;
  final String gruppe;
  final double lat;
  final double lng;
  final String text;
  final List<AktenQuelle> quellen;
  final AktenBild? bild;

  /// The same place on the world map.
  final List<Verweis> verweise;
}

const besondereOrte = <BesondererOrt>[
  BesondererOrt(
    id: 'Stonehenge',
    name: 'Stonehenge',
    land: 'Südengland',
    gruppe: 'Heilig',
    lat: 51.1789,
    lng: -1.8262,
    text:
        'Vor rund 5.000 Jahren begann man hier mit einem runden Graben. '
        'Später kamen die großen Steine dazu, im Schnitt 25 Tonnen schwer. '
        'Die kleineren holte man aus Wales, mehr als 200 Kilometer entfernt. '
        'Zur Sommersonnenwende geht die Sonne in einer Linie mit dem Eingang '
        'auf.',
    quellen: [
      AktenQuelle(
          'Stonehenge',
          'https://de.wikipedia.org/wiki/Stonehenge'),
    ],
    bild: AktenBild(
      datei: 'orte/stonehenge.webp',
      breite: 500,
      hoehe: 275,
      text:
          'Stonehenge im Jahr 1877.',
      herkunft: 'Unbekannt, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Stonehenge_1877.JPG',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'geopolitik/Stonehenge Megalithen'),
    ],
  ),
  BesondererOrt(
    id: 'Externsteine',
    name: 'Externsteine',
    land: 'Teutoburger Wald',
    gruppe: 'Heilig',
    lat: 51.8689,
    lng: 8.9181,
    text:
        'Dreizehn Sandsteinfelsen ragen bis zu 40 Meter hoch aus dem Wald. '
        'In den Fels ist ein großes Bild von der Kreuzabnahme Christi '
        'gehauen. Viele vermuten hier ein Heiligtum der Germanen. '
        'Ausgrabungen haben dafür nichts gefunden, obwohl die '
        'Nationalsozialisten lange danach suchten.',
    quellen: [
      AktenQuelle(
          'Externsteine',
          'https://de.wikipedia.org/wiki/Externsteine'),
    ],
    bild: AktenBild(
      datei: 'orte/externsteine.webp',
      breite: 960,
      hoehe: 716,
      text:
          'Die Externsteine um 1900.',
      herkunft: 'Library of Congress, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Externstein%2C_I.%2C_Detmo'
          'ld%2C_Lippe%2C_Germany-LCCN2002713930.tif',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Externsteine - Deutschland'),
    ],
  ),
  BesondererOrt(
    id: 'Glastonbury Tor',
    name: 'Der Hügel von Glastonbury',
    land: 'Südwestengland',
    gruppe: 'Heilig',
    lat: 51.1442,
    lng: -2.6989,
    text:
        'Auf dem Hügel steht nur noch der Turm der Michaelskirche. Früher '
        'war das Land ringsum Sumpf, und der Hügel ragte wie eine Insel '
        'heraus. Die Sage sieht hier Avalon, die Insel, auf die man König '
        'Artus brachte.',
    quellen: [
      AktenQuelle(
          'Glastonbury Tor',
          'https://en.wikipedia.org/wiki/Glastonbury_Tor'),
    ],
    bild: AktenBild(
      datei: 'orte/glastonbury.webp',
      breite: 720,
      hoehe: 960,
      text:
          'Der Turm der Michaelskirche auf dem Hügel.',
      herkunft: 'Jim Champion, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Summit_of_glastonbury_tor.'
          'jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Glastonbury Tor - England'),
    ],
  ),
  BesondererOrt(
    id: 'Mt Kailash',
    name: 'Der Berg Kailash',
    land: 'Tibet',
    gruppe: 'Heilig',
    lat: 31.0668,
    lng: 81.3119,
    text:
        'Für Hindus wohnt hier Shiva. Auch Buddhisten, Jaina und Anhänger '
        'des Bön halten den Berg für heilig. Pilger gehen rund 50 Kilometer '
        'um ihn herum. Oben war nach allem, was man weiß, noch niemand, und '
        'das soll so bleiben.',
    quellen: [
      AktenQuelle(
          'Kailash',
          'https://de.wikipedia.org/wiki/Kailash'),
    ],
    bild: AktenBild(
      datei: 'orte/kailash.webp',
      breite: 960,
      hoehe: 640,
      text:
          'Die Nordseite des Kailash.',
      herkunft: 'Ondřej Žváček, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Kailash_north.JPG',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Mount Kailash - Tibet'),
    ],
  ),
  BesondererOrt(
    id: 'Sedona Vortex',
    name: 'Die roten Felsen von Sedona',
    land: 'Arizona',
    gruppe: 'Heilig',
    lat: 34.8697,
    lng: -111.7610,
    text:
        'An vier Stellen zwischen den roten Felsen spüren viele Besucher '
        'eine besondere Kraft. Bekannt wurden diese Plätze in den achtziger '
        'Jahren durch die New-Age-Bewegung. Nachgewiesen ist eine solche '
        'Kraft nicht. Schön ist es dort auf jeden Fall.',
    quellen: [
      AktenQuelle(
          'Sedona',
          'https://en.wikipedia.org/wiki/Sedona,_Arizona'),
    ],
    bild: AktenBild(
      datei: 'orte/sedona.webp',
      breite: 960,
      hoehe: 720,
      text:
          'Cathedral Rock bei Sedona.',
      herkunft: 'Terrydarc, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Cathedral_Rock_-_Sedona_AZ'
          '-1.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Sedona Vortexes - Arizona'),
    ],
  ),
  BesondererOrt(
    id: 'Uluru',
    name: 'Uluru',
    land: 'Australien',
    gruppe: 'Heilig',
    lat: -25.3444,
    lng: 131.0369,
    text:
        'Der rote Fels ragt 348 Meter aus der Ebene. Im Abendlicht scheint '
        'er zu glühen. Er gehört den Anangu, die hier seit Urzeiten leben. '
        'Seit Oktober 2019 darf niemand mehr hinaufsteigen, weil der Weg für '
        'sie heilig ist.',
    quellen: [
      AktenQuelle(
          'Uluru',
          'https://de.wikipedia.org/wiki/Uluru'),
    ],
    bild: AktenBild(
      datei: 'orte/uluru.webp',
      breite: 330,
      hoehe: 220,
      text:
          'Der Uluru aus der Nähe, 2019.',
      herkunft: 'Dietmar Rabich, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Petermann_Ranges_%28AU%29%'
          '2C_Uluru-Kata_Tjuta_National_Park%2C_Uluru%2C_Kuniya_Walk_--_2019_'
          '--_3651.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Uluru / Ayers Rock - Australien'),
    ],
  ),
  BesondererOrt(
    id: 'Pyramiden von Gizeh',
    name: 'Die Pyramiden von Gizeh',
    land: 'Ägypten',
    gruppe: 'Antik',
    lat: 29.9792,
    lng: 31.1342,
    text:
        'Die größte Pyramide besteht aus weit über zwei Millionen '
        'Steinblöcken. Gleich nebenan fand man die Siedlung der Arbeiter mit '
        'Bäckereien und Gräbern. 2013 tauchte am Roten Meer sogar das '
        'Tagebuch eines Mannes auf, der Kalkstein dafür verschiffte.',
    quellen: [
      AktenQuelle(
          'Cheops-Pyramide',
          'https://de.wikipedia.org/wiki/Cheops-Pyramide'),
    ],
    bild: AktenBild(
      datei: 'orte/gizeh.webp',
      breite: 960,
      hoehe: 749,
      text:
          'Die Cheopspyramide hinter dem Sphinx.',
      herkunft: 'National Galleries of Scotland, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:The_Great_Pyramid_and_the_'
          'Sphinx.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'geopolitik/Große Pyramide von Gizeh'),
    ],
  ),
  BesondererOrt(
    id: 'Machu Picchu',
    name: 'Machu Picchu',
    land: 'Peru',
    gruppe: 'Antik',
    lat: -13.1631,
    lng: -72.5450,
    text:
        'Um 1450 bauten die Inka diese Stadt auf 2.430 Metern Höhe. Viele '
        'Steine sind so genau behauen, dass sie ohne Mörtel halten. Bauern '
        'in der Gegend kannten die Ruinen immer. Der Rest der Welt erfuhr '
        '1911 durch Hiram Bingham davon.',
    quellen: [
      AktenQuelle(
          'Machu Picchu',
          'https://de.wikipedia.org/wiki/Machu_Picchu'),
    ],
    bild: AktenBild(
      datei: 'orte/machupicchu.webp',
      breite: 960,
      hoehe: 597,
      text:
          'Machu Picchu auf einer Aufnahme von Hiram Bingham, 1912.',
      herkunft: 'Hiram Bingham, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Machupicchu_hb10.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'historisch/Machu Picchu'),
    ],
  ),
  BesondererOrt(
    id: 'Petra',
    name: 'Petra',
    land: 'Jordanien',
    gruppe: 'Antik',
    lat: 30.3285,
    lng: 35.4444,
    text:
        'Die Nabatäer schlugen ganze Fassaden aus rotem Sandstein. Durch den '
        'Handel mit Weihrauch und Gewürzen wurden sie reich. In Europa war '
        'die Stadt lange vergessen, bis Johann Ludwig Burckhardt 1812 als '
        'Araber verkleidet hineinkam.',
    quellen: [
      AktenQuelle(
          'Petra',
          'https://de.wikipedia.org/wiki/Petra_(Jordanien)'),
    ],
    bild: AktenBild(
      datei: 'orte/petra.webp',
      breite: 330,
      hoehe: 551,
      text:
          'Das Schatzhaus von Petra.',
      herkunft: 'Graham Racher und MrPanyGoff, CC BY-SA 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Al_Khazneh_Petra_edit_2.jp'
          'g',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Petra - Jordanien'),
    ],
  ),
  BesondererOrt(
    id: 'Göbekli Tepe',
    name: 'Göbekli Tepe',
    land: 'Türkei',
    gruppe: 'Antik',
    lat: 37.2231,
    lng: 38.9224,
    text:
        'Vor über 11.000 Jahren stellten Menschen hier Pfeiler mit Füchsen, '
        'Schlangen und Geiern auf. Sie jagten noch und kannten weder Töpfe '
        'noch Metall. Ausgegraben ist bis heute nur ein kleiner Teil des '
        'Hügels.',
    quellen: [
      AktenQuelle(
          'Göbekli Tepe',
          'https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe'),
    ],
    bild: AktenBild(
      datei: 'orte/goebekli.webp',
      breite: 720,
      hoehe: 960,
      text:
          'Ein Pfeiler mit eingemeißeltem Tier in Göbekli Tepe.',
      herkunft: 'Zhengan, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:G%C3%B6bekli_Tepe_Pillar.J'
          'PG',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'geopolitik/Göbekli Tepe - Ältester Tempel'),
    ],
  ),
  BesondererOrt(
    id: 'Teotihuacan',
    name: 'Teotihuacán',
    land: 'Mexiko',
    gruppe: 'Antik',
    lat: 19.6925,
    lng: -98.8438,
    text:
        'Hier lebten einmal mehr als 100.000 Menschen. Wie sie sich nannten, '
        'weiß niemand. Als die Azteken kamen, war die Stadt schon lange '
        'verlassen. Sie gaben ihr den Namen, der sinngemäß bedeutet: Ort, an '
        'dem Menschen zu Göttern werden.',
    quellen: [
      AktenQuelle(
          'Teotihuacán',
          'https://de.wikipedia.org/wiki/Teotihuac%C3%A1n'),
    ],
    bild: AktenBild(
      datei: 'orte/teotihuacan.webp',
      breite: 330,
      hoehe: 193,
      text:
          'Die Sonnenpyramide von Teotihuacán.',
      herkunft: 'Daniel Case, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Pyramid_of_the_Sun%2C_Teot'
          'ihuacan%2C_from_path_to_parking_lot.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Angkor Wat',
    name: 'Angkor Wat',
    land: 'Kambodscha',
    gruppe: 'Antik',
    lat: 13.4125,
    lng: 103.8670,
    text:
        'Der Tempel entstand im 12. Jahrhundert für den Gott Vishnu und '
        'wurde später buddhistisch. Ringsum liegt ein Wassergraben, der fast '
        '200 Meter breit ist. Zur Tagundnachtgleiche geht die Sonne genau '
        'über dem mittleren Turm auf.',
    quellen: [
      AktenQuelle(
          'Angkor Wat',
          'https://de.wikipedia.org/wiki/Angkor_Wat'),
    ],
    bild: AktenBild(
      datei: 'orte/angkor.webp',
      breite: 330,
      hoehe: 166,
      text:
          'Angkor Wat spiegelt sich im Wasser.',
      herkunft: 'Satdeep Gill, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Angkor_Wat_with_its_reflec'
          'tion_%28cropped%29.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'kraftorte/Angkor Wat - Kambodscha'),
    ],
  ),
  BesondererOrt(
    id: 'Nazca-Linien',
    name: 'Die Linien von Nazca',
    land: 'Peru',
    gruppe: 'Antik',
    lat: -14.7390,
    lng: -75.1300,
    text:
        'Menschen der Nazca-Kultur räumten dunkle Steine beiseite, darunter '
        'kam heller Boden zum Vorschein. So entstanden Kolibri, Affe und '
        'kilometerlange Linien. Manche Bilder sieht man auch von den Hügeln '
        'ringsum. Vermutlich ging man die Linien bei Feiern ab, um Wasser zu '
        'erbitten.',
    quellen: [
      AktenQuelle(
          'Nazca-Linien',
          'https://de.wikipedia.org/wiki/Nazca-Linien'),
    ],
    bild: AktenBild(
      datei: 'orte/nazca.webp',
      breite: 330,
      hoehe: 200,
      text:
          'Der Kolibri von Nazca aus der Luft, 2015.',
      herkunft: 'Diego Delso, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:L%C3%ADneas_de_Nazca%2C_Na'
          'zca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_52.JPG',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'geopolitik/Nazca-Linien - Peru'),
    ],
  ),
  BesondererOrt(
    id: 'Salar de Uyuni',
    name: 'Der Salzsee von Uyuni',
    land: 'Bolivien',
    gruppe: 'Natur',
    lat: -20.1338,
    lng: -67.4891,
    text:
        'Die größte Salzfläche der Erde liegt auf über 3.600 Metern Höhe und '
        'ist mehr als 10.000 Quadratkilometer groß. Nach Regen steht eine '
        'dünne Wasserschicht darauf. Dann spiegelt sich der Himmel, und man '
        'sieht keinen Horizont mehr.',
    quellen: [
      AktenQuelle(
          'Salar de Uyuni',
          'https://de.wikipedia.org/wiki/Salar_de_Uyuni'),
    ],
    bild: AktenBild(
      datei: 'orte/uyuni.webp',
      breite: 330,
      hoehe: 220,
      text:
          'Nach Regen spiegelt sich der Himmel im Salzsee.',
      herkunft: 'Christopher Crouzet, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Reflection_on_the_Salar_de'
          '_Uyuni%2C_bolivia.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Lichi Lava-Höhlen',
    name: 'Die Lavahöhle Raufarhólshellir',
    land: 'Island',
    gruppe: 'Natur',
    lat: 63.9403,
    lng: -21.3964,
    text:
        'Vor rund 5.000 Jahren floss hier Lava. Außen wurde sie fest, innen '
        'lief sie weiter und ließ einen Tunnel zurück. Er ist etwa 1.360 '
        'Meter lang und bis zu 30 Meter breit. Durch Löcher in der Decke '
        'fällt im Winter Schnee hinein.',
    quellen: [
      AktenQuelle(
          'Raufarhólshellir',
          'https://en.wikipedia.org/wiki/Raufarh%C3%B3lshellir'),
    ],
    bild: AktenBild(
      datei: 'orte/raufarhol.webp',
      breite: 960,
      hoehe: 641,
      text:
          'Licht fällt durch ein Loch in der Decke der Lavahöhle, 2023.',
      herkunft: 'Jakub Hałun, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Raufarh%C3%B3lshellir%2C_I'
          'celand%2C_20230502_1203_4152.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Bermuda-Dreieck',
    name: 'Das Bermudadreieck',
    land: 'Atlantik',
    gruppe: 'Rätselhaft',
    lat: 25.0000,
    lng: -71.0000,
    text:
        '1945 verschwanden hier fünf Flugzeuge der US-Marine und danach das '
        'Flugboot, das sie suchte. Seit den sechziger Jahren erzählen Bücher '
        'von immer neuen Fällen. Gemessen am dichten Verkehr gehen dort aber '
        'nicht mehr Schiffe verloren als anderswo.',
    quellen: [
      AktenQuelle(
          'Bermudadreieck',
          'https://de.wikipedia.org/wiki/Bermudadreieck'),
    ],
    bild: AktenBild(
      datei: 'orte/bermuda.webp',
      breite: 932,
      hoehe: 716,
      text:
          'Flugzeuge desselben Typs wie beim Flug 19 vor Fort Lauderdale.',
      herkunft: 'US-Marine, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:TBF%27s_flying_in_formatio'
          'n._Fort_Lauderdale%2C_Fla_-_NARA_-_520767.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'geopolitik/Bermuda-Dreieck - Atlantik'),
    ],
  ),
  BesondererOrt(
    id: 'Bran Castle (Dracula)',
    name: 'Schloss Bran',
    land: 'Rumänien',
    gruppe: 'Rätselhaft',
    lat: 45.5149,
    lng: 25.3674,
    text:
        'Das Schloss gilt als Burg des Grafen Dracula. Bram Stoker war nie '
        'in Rumänien, und sein Schloss im Roman liegt anderswo. Auch Fürst '
        'Vlad, der Pfähler, hat hier wohl nie gewohnt. Besucher aus aller '
        'Welt kommen trotzdem.',
    quellen: [
      AktenQuelle(
          'Schloss Bran',
          'https://de.wikipedia.org/wiki/Schloss_Bran'),
    ],
    bild: AktenBild(
      datei: 'orte/bran.webp',
      breite: 960,
      hoehe: 720,
      text:
          'Schloss Bran in Siebenbürgen.',
      herkunft: 'Todor Bozhinov, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Bran_Castle_TB1.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Plitvicka Jezera',
    name: 'Die Plitvicer Seen',
    land: 'Kroatien',
    gruppe: 'Natur',
    lat: 44.8654,
    lng: 15.5820,
    text:
        'Sechzehn Seen liegen wie Stufen übereinander und fließen in '
        'Wasserfällen ineinander. Die Wände dazwischen wachsen noch. Moose '
        'und Algen halten den Kalk im Wasser fest, und daraus wird Stein.',
    quellen: [
      AktenQuelle(
          'Nationalpark Plitvicer Seen',
          'https://de.wikipedia.org/wiki/Nationalpark_Plitvicer_Seen'),
    ],
    bild: AktenBild(
      datei: 'orte/plitvice.webp',
      breite: 720,
      hoehe: 960,
      text:
          'Blick in die Schlucht der Plitvicer Seen.',
      herkunft: 'Sheeba Samuel, CC BY-SA 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Plitvice_Lakes_Croatia.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Loch Ness',
    name: 'Loch Ness',
    land: 'Schottland',
    gruppe: 'Rätselhaft',
    lat: 57.3229,
    lng: -4.4244,
    text:
        'Der See ist bis zu 230 Meter tief, und das Wasser ist vom Torf '
        'braun. Das berühmteste Foto des Ungeheuers von 1934 zeigt ein '
        'Spielzeug-U-Boot mit Kopf. 2018 suchten Forscher im Wasser nach '
        'Erbgut. Sie fanden keine Spur von einem Saurier, dafür sehr viel '
        'von Aalen.',
    quellen: [
      AktenQuelle(
          'Loch Ness',
          'https://de.wikipedia.org/wiki/Loch_Ness'),
      AktenQuelle(
          'Das Ungeheuer von Loch Ness',
          'https://de.wikipedia.org/wiki/Loch_Ness_Monster'),
    ],
    bild: AktenBild(
      datei: 'orte/lochness.webp',
      breite: 330,
      hoehe: 220,
      text:
          'Loch Ness mit der Burg Urquhart.',
      herkunft: 'Eusebius, CC BY 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:The_Loch_Ness_and_Urquhart'
          '_castle.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Bimini-Road',
    name: 'Die Straße von Bimini',
    land: 'Bahamas',
    gruppe: 'Rätselhaft',
    lat: 25.7651,
    lng: -79.2786,
    text:
        'In wenigen Metern Tiefe liegen große flache Steine in einer Reihe, '
        'fast einen Kilometer lang. Taucher fanden sie 1968. Manche sahen '
        'darin eine Straße von Atlantis. Geologen erklären sie als '
        'Strandgestein, das von selbst in Blöcke zerbrochen ist.',
    quellen: [
      AktenQuelle(
          'Bimini-Straße',
          'https://en.wikipedia.org/wiki/Bimini_Road'),
    ],
    bild: AktenBild(
      datei: 'orte/bimini.webp',
      breite: 960,
      hoehe: 960,
      text:
          'Bimini und die flachen Bänke daneben, aus dem All gesehen.',
      herkunft: 'NASA, gemeinfrei',
      url:
          'https://commons.wikimedia.org/wiki/File:Bimini_island.jpg',
    ),
  ),
  BesondererOrt(
    id: 'Yonaguni Monument',
    name: 'Die Stufen vor Yonaguni',
    land: 'Japan',
    gruppe: 'Rätselhaft',
    lat: 24.4338,
    lng: 123.0117,
    text:
        '1986 entdeckte ein Taucher vor der Insel einen Felsen mit Terrassen '
        'und rechten Winkeln. Der Forscher Masaaki Kimura hält ihn für von '
        'Menschen bearbeitet. Andere Geologen sagen, der Sandstein breche '
        'hier von Natur aus so gerade.',
    quellen: [
      AktenQuelle(
          'Yonaguni-Monument',
          'https://de.wikipedia.org/wiki/Yonaguni-Monument'),
    ],
    bild: AktenBild(
      datei: 'orte/yonaguni.webp',
      breite: 960,
      hoehe: 541,
      text:
          'Taucher an den Stufen vor Yonaguni.',
      herkunft: 'Vincent Lou, CC BY 2.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Yonaguni_Monument_DSC02807'
          '_%2812737575034%29.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'historisch/Yonaguni Monument'),
    ],
  ),
  BesondererOrt(
    id: 'Easter Island',
    name: 'Osterinsel',
    land: 'Pazifik',
    gruppe: 'Rätselhaft',
    lat: -27.1127,
    lng: -109.3497,
    text:
        'Auf der einsamen Insel stehen und liegen fast 900 steinerne '
        'Figuren. Die meisten blicken ins Land, zu den Dörfern. Bei einem '
        'Versuch brachten 18 Menschen mit Seilen eine Nachbildung aufrecht '
        'zum Gehen. So ähnlich erzählen es auch die Sagen der Insel.',
    quellen: [
      AktenQuelle(
          'Moai',
          'https://en.wikipedia.org/wiki/Moai'),
    ],
    bild: AktenBild(
      datei: 'orte/osterinsel.webp',
      breite: 960,
      hoehe: 638,
      text:
          'Die Statuen von Ahu Tongariki.',
      herkunft: 'Rivi, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Ahu_Tongariki_cropped.jpg',
    ),
    verweise: [
      Verweis('Auf der Weltkarte ansehen', 'ort',
          'geopolitik/Osterinsel Moai - Rapa Nui'),
    ],
  ),
  BesondererOrt(
    id: 'Carnac-Steine',
    name: 'Die Steinreihen von Carnac',
    land: 'Bretagne',
    gruppe: 'Rätselhaft',
    lat: 47.5827,
    lng: -3.0760,
    text:
        'Rund 3.000 Steine stehen hier in langen Reihen, manche seit mehr '
        'als 6.000 Jahren. Die Sage sagt, es sei ein römisches Heer, das ein '
        'Heiliger in Stein verwandelte. Wozu die Reihen dienten, weiß bis '
        'heute niemand.',
    quellen: [
      AktenQuelle(
          'Steinreihen von Carnac',
          'https://en.wikipedia.org/wiki/Carnac_stones'),
    ],
    bild: AktenBild(
      datei: 'orte/carnac.webp',
      breite: 330,
      hoehe: 219,
      text:
          'Die Steinreihen von Le Ménec.',
      herkunft: 'Myrabella, CC BY-SA 3.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Alignement_Menec_Carnac.jp'
          'g',
    ),
  ),
  BesondererOrt(
    id: 'Crooked Forest',
    name: 'Der Krumme Wald',
    land: 'Polen',
    gruppe: 'Rätselhaft',
    lat: 53.2086,
    lng: 14.4793,
    text:
        'Bei Gryfino wachsen Kiefern, die knapp über dem Boden einen Bogen '
        'machen und dann gerade in die Höhe gehen. Fast alle biegen sich '
        'nach Norden. Man vermutet, dass Förster sie in den dreißiger Jahren '
        'für gebogenes Holz so zogen. Aufgeschrieben hat es niemand.',
    quellen: [
      AktenQuelle(
          'Krummer Wald',
          'https://de.wikipedia.org/wiki/Krummer_Wald'),
    ],
    bild: AktenBild(
      datei: 'orte/krzywylas.webp',
      breite: 330,
      hoehe: 220,
      text:
          'Die gebogenen Kiefern bei Gryfino.',
      herkunft: 'Maciek r. drewniak, CC BY 4.0',
      url:
          'https://commons.wikimedia.org/wiki/File:Krzywy_las_-_002.jpg',
    ),
  ),
];
