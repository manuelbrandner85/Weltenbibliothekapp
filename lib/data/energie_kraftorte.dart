// Places of the Energie map. Each place stands here once. Entries that
// were merged keep their earlier names, so old bookmarks still work.

import 'package:latlong2/latlong.dart';

import '../screens/energie/energie_karte_tab_pro.dart';
import 'karten_modell.dart';

final List<EnergieLocationDetail> allEnergieLocations = [
  EnergieLocationDetail(
    name: 'Stonehenge',
    verbindungen: [
      KartenVerbindung(
        'Steine von Callanish',
        'Callanish und Stonehenge werden beide als Himmelsbeobachtung gedeutet, Callanish eher für den Mond.',
        '1967',
        'Wikipedia: Callanish Stones | https://en.wikipedia.org/wiki/Callanish_Stones',
      ),
    ],
    description: 'Steinkreis in England, zur Sonnenwende ausgerichtet',
    detailedInfo:
        'Zur Sommersonnenwende geht die Sonne von der Mitte des Kreises aus gesehen neben dem Fersenstein auf. Zur Wintersonnenwende versinkt sie auf der Gegenseite. Das haben die Erbauer vor rund 4500 Jahren bewusst so angelegt. Noch heute kommen Tausende Menschen zu diesen Tagen hierher.\n\nWer an Ley-Linien glaubt, sieht in Stonehenge einen ihrer wichtigsten Knoten. Die Idee stammt von Alfred Watkins. Er bemerkte 1921, dass alte Kirchen, Hügel und Steine in England oft auf geraden Linien liegen, und dachte an alte Handelswege. Erst in den 1960er-Jahren wurden daraus Linien voller Kraft. Forscher haben nachgerechnet: Auf einer Karte mit so vielen alten Orten ergeben sich solche Reihen auch durch Zufall.\n\nWie die Steine hierherkamen und wer sie aufstellte, liest du auf der Karte der Materie.',
    position: const LatLng(51.1789, -1.8262),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Sonnenwende',
      'Steinkreis',
      'Ley-Linien',
      'England',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Stonehenge_from_the_air_-_Philip_Henry_Sharpe_%28Royal_Engineers%29_-_1906.jpg/960px-Stonehenge_from_the_air_-_Philip_Henry_Sharpe_%28Royal_Engineers%29_-_1906.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/Stonehenge2007_07_30.jpg/960px-Stonehenge2007_07_30.jpg',
    ],
    videoUrls: const [
      '-R6R3L6nGWQ',
      'V0rXi0hMDyU',
    ],
    sources: const [
      'Wikipedia: Stonehenge | https://de.wikipedia.org/wiki/Stonehenge',
      'Wikipedia: Ley-Linie | https://de.wikipedia.org/wiki/Ley-Linie',
    ],
    alteNamen: const [
      'Stonehenge - England',
    ],
    auch: const [
      'materie|Stonehenge Megalithen',
      'ursprung|Stonehenge',
    ],
  ),
  EnergieLocationDetail(
    name: 'Pyramiden von Gizeh',
    description: 'Die drei großen Pyramiden als Ort der Kraft',
    detailedInfo:
        'Viele Menschen berichten, dass sie in der Königskammer der Cheops-Pyramide still werden oder weit wegträumen. Der Raum ist ganz aus Granit, fast leer, und jeder Ton hallt lange nach. Manche meditieren dort oder stimmen gemeinsam einen Ton an.\n\nIn den 1970er-Jahren kam die Idee der Pyramidenkraft auf. Kleine Pyramiden sollten Lebensmittel frisch halten und Rasierklingen schärfen. Bei Versuchen mit Vergleichsgruppen zeigte sich davon nichts. In der Esoterik gilt Gizeh außerdem als Halschakra der Erde. Diese Karte der Erd-Chakren stammt aus der neuen spirituellen Bewegung des 20. Jahrhunderts und nicht aus dem alten Ägypten.\n\nFür die Ägypter selbst war die Pyramide der Ort, an dem der König zu den Sternen aufstieg. Über den Bau und die offenen Fragen liest du auf den anderen Karten mehr.',
    position: const LatLng(29.9792, 31.1342),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Pyramide',
      'Königskammer',
      'Meditation',
      'Erd-Chakra',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/All_Gizah_Pyramids.jpg/960px-All_Gizah_Pyramids.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Great_Pyramid_of_Giza_-_Pyramid_of_Khufu.jpg/960px-Great_Pyramid_of_Giza_-_Pyramid_of_Khufu.jpg',
    ],
    videoUrls: const [
      'VIaCNZ_ksS8',
    ],
    sources: const [
      'Wikipedia: Cheops-Pyramide | https://de.wikipedia.org/wiki/Cheops-Pyramide',
      'Wikipedia (englisch): Pyramid power | https://en.wikipedia.org/wiki/Pyramid_power',
    ],
    alteNamen: const [
      'Gizeh-Pyramiden - Ägypten',
    ],
    auch: const [
      'materie|Große Pyramide von Gizeh',
      'ursprung|Gizeh und seine offenen Fragen',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kailash',
    verbindungen: [
      KartenVerbindung(
        'Arunachala',
        'Kailash und Arunachala werden beide als Wohnsitz oder Gestalt Shivas umrundet.',
        '1896',
        'Wikipedia: Arunachala | https://de.wikipedia.org/wiki/Arunachala',
      ),
      KartenVerbindung(
        'Emei Shan',
        'Emei und Kailash gehören zu den heiligen Bergen Asiens.',
        '1996',
        'Wikipedia: Emei Shan | https://de.wikipedia.org/wiki/Emei_Shan',
      ),
    ],
    description: 'Heiliger Berg für vier Religionen, noch nie bestiegen',
    detailedInfo:
        'Für Hindus wohnt auf dem Kailash der Gott Shiva. Buddhisten, Jains und Anhänger des Bön verehren den Berg ebenfalls. Pilger umrunden ihn auf einem Weg von rund 53 Kilometern, der über einen Pass von mehr als 5600 Metern führt. Manche werfen sich bei jedem Schritt der Länge nach auf den Boden.\n\nNiemand hat nachweislich auf dem Gipfel gestanden. Reinhold Messner bekam in den 1980er-Jahren eine Erlaubnis und verzichtete aus Achtung vor den Gläubigen. Seitdem wird der Berg nicht mehr freigegeben.\n\nDer russische Augenarzt Ernst Muldaschew suchte hier nach der verborgenen Stadt Shambhala. In vielen Videos heißt es, der Kailash sei eine künstliche Pyramide. Geologen sehen einen Berg aus verfestigtem Geröll, dessen waagerechte Schichten von Weitem wie Stufen wirken. In der Esoterik gilt er als Kronenchakra der Erde.',
    position: const LatLng(31.0667, 81.3125),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Shiva',
      'Pilger',
      'Tibet',
      'Kora',
      'Erd-Chakra',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Kailash_north.JPG/960px-Kailash_north.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Yaks-Kailash-Manasarovar.jpg/960px-Yaks-Kailash-Manasarovar.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/KailashKoraProsternation.jpg/960px-KailashKoraProsternation.jpg',
    ],
    sources: const [
      'Wikipedia: Kailash | https://de.wikipedia.org/wiki/Kailash',
      'Wikipedia (englisch): Ernst Muldashev | https://en.wikipedia.org/wiki/Ernst_Muldashev',
    ],
    alteNamen: const [
      'Mount Kailash - Tibet',
    ],
  ),
  EnergieLocationDetail(
    name: 'Machu Picchu',
    verbindungen: [
      KartenVerbindung(
        'Isla del Sol',
        'Isla del Sol und Machu Picchu sind beide heilige Orte der Inka.',
        '1450',
        'Wikipedia: Isla del Sol | https://de.wikipedia.org/wiki/Isla_del_Sol',
      ),
      KartenVerbindung(
        'Chavín de Huántar',
        'Chavín ist mehr als 2.000 Jahre älter als die Bauten der Inka.',
        '900 v. Chr.',
        'Wikipedia: Chavín de Huántar | https://de.wikipedia.org/wiki/Chav%C3%ADn_de_Hu%C3%A1ntar',
      ),
    ],
    description: 'Stadt der Inka zwischen Bergen und Wolken',
    detailedInfo:
        'Für die Inka waren die Berge lebendige Wesen, die Apus. Machu Picchu liegt genau zwischen ihnen, und einige Felsen wurden so behauen, dass sie die Form der Gipfel dahinter nachzeichnen. Auf dem höchsten Punkt steht der Intihuatana, übersetzt etwa „der Ort, an dem man die Sonne anbindet“. Im Sonnentempel fällt zur Wintersonnenwende Licht durch ein Fenster auf einen Stein.\n\nViele Reisende erzählen, dass sie hier oben ruhig werden und eine besondere Kraft spüren. Halte zu den alten Steinen bitte Abstand, denn jede Berührung nutzt sie ab.\n\nDie Stadt entstand um 1450 unter dem Herrscher Pachacútec. Die Mauern halten ohne Mörtel, und das Wasser läuft bis heute durch sechzehn Brunnen. Wer hier lebte, liest du auf der Karte des Ursprungs.',
    position: const LatLng(-13.1631, -72.5450),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Inka',
      'Intihuatana',
      'Sonnentempel',
      'Peru',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Machu_Picchu%2C_2023_%28012%29.jpg/960px-Machu_Picchu%2C_2023_%28012%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Machupicchu_intihuatana.JPG/960px-Machupicchu_intihuatana.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/Partial_view_of_Machu_Picchu_in_1911.jpg/960px-Partial_view_of_Machu_Picchu_in_1911.jpg',
    ],
    videoUrls: const [
      'pz0cYK7k-IM',
      'nXYyj5Katak',
    ],
    sources: const [
      'Wikipedia: Machu Picchu | https://de.wikipedia.org/wiki/Machu_Picchu',
      'Wikipedia (englisch): Intihuatana | https://en.wikipedia.org/wiki/Intihuatana',
    ],
    alteNamen: const [
      'Machu Picchu - Peru',
    ],
    auch: const [
      'ursprung|Machu Picchu',
    ],
  ),
  EnergieLocationDetail(
    name: 'Sedona',
    videoUrls: [
      'shEaw24pj_4',
    ],
    description: 'Rote Felsen und die Geschichte der Energiewirbel',
    detailedInfo:
        'Vier Orte rund um die Stadt gelten als Energiewirbel: Bell Rock, Cathedral Rock, Airport Mesa und Boynton Canyon. Viele Besucher erzählen von Kribbeln, klaren Gedanken oder plötzlichen Tränen. Als Zeichen der Kraft gelten verdrehte Wacholderbäume.\n\nDer Name ist jung. Das Medium Page Bryant sprach um 1980 als Erste von den „Vortexes“. 1987 versammelten sich Tausende Menschen am Bell Rock, um gemeinsam für den Frieden zu meditieren. Seitdem lebt die Stadt auch von dieser Geschichte.\n\nMessgeräte haben dort bisher keinen Wirbel nachgewiesen, und verdrehte Wacholder wachsen auch an anderen trockenen, windigen Hängen. Lange vor alldem lebten hier die Sinagua und später die Yavapai und Apachen. Für sie ist besonders Boynton Canyon bis heute heilig.',
    position: const LatLng(34.8697, -111.7610),
    category: EnergieCategory.vortexPoints,
    keywords: const [
      'Vortex',
      'Bell Rock',
      'Cathedral Rock',
      'Arizona',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b0/Cathedral_Rock_-_Sedona_AZ-1.jpg/960px-Cathedral_Rock_-_Sedona_AZ-1.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/Bell_rock_sedona_arizona.jpg/960px-Bell_rock_sedona_arizona.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/Sedona_Arizona-27527-6.jpg/960px-Sedona_Arizona-27527-6.jpg',
    ],
    sources: const [
      'Wikipedia (englisch): Sedona, Arizona | https://en.wikipedia.org/wiki/Sedona,_Arizona',
      'Fronteras, wie die Geschichte der Wirbel begann | https://www.fronterasdesk.org/content/1773027/qaz-how-did-sedonas-vortex-legend-begin',
      'World Religions and Spirituality, Zeittafel zu Sedona | https://wrldrels.org/?p=20078',
    ],
    alteNamen: const [
      'Sedona Vortexes - Arizona',
      'Sedona Vortexe - Arizona',
    ],
  ),
  EnergieLocationDetail(
    name: 'Uluru',
    verbindungen: [
      KartenVerbindung(
        'Roraima',
        'Roraima und Uluru gehören zu den ältesten Felsen der Erde, beide sind heilig für die Menschen ringsum.',
        '1884',
        'Wikipedia: Mount Roraima | https://en.wikipedia.org/wiki/Mount_Roraima',
      ),
      KartenVerbindung(
        'Kata Tjuta',
        'Kata Tjuta liegt 30 Kilometer vom Uluru entfernt und gehört zum selben Welterbe.',
        '1987',
        'Wikipedia: Kata Tjuṯa | https://de.wikipedia.org/wiki/Kata_Tju%E1%B9%AFa',
      ),
    ],
    description: 'Heiliger Fels der Anangu im Herzen Australiens',
    detailedInfo:
        'Der Fels ragt 348 Meter aus der Ebene und leuchtet am Abend rot. Er gehört den Anangu. In ihren Geschichten, der Tjukurpa, haben die Ahnenwesen hier gekämpft, gejagt und gelagert. Jede Rille und jede Höhle erinnert an sie. Einige Stellen dürfen nur Frauen sehen, andere nur Männer.\n\nÜber Jahrzehnte kletterten Besucher auf den Fels, obwohl die Anangu darum baten, es zu lassen. Seit dem 26. Oktober 2019 ist es verboten. Auch mitgenommene Steine schicken viele zurück, oft mit einem Brief, in dem sie von Pech erzählen.\n\nIn der Esoterik gilt der Uluru als Solarplexus der Erde. Diese Deutung kommt von außen. Wenn du den Ort verstehen willst, hilft der Weg rund um den Fels mehr, auf dem Anangu selbst erzählen.',
    position: const LatLng(-25.3444, 131.0369),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Anangu',
      'Tjukurpa',
      'Aborigines',
      'Erd-Chakra',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a8/ULURU.jpg/960px-ULURU.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c1/UluruBaseTrees.JPG/960px-UluruBaseTrees.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/33/Uluru_from_above_Iss049e010638_lrg.jpg/960px-Uluru_from_above_Iss049e010638_lrg.jpg',
    ],
    videoUrls: const [
      'VJk4b2bSOqc',
    ],
    sources: const [
      'Wikipedia: Uluṟu | https://de.wikipedia.org/wiki/Uluru',
      'Parks Australia, warum der Aufstieg geschlossen ist | https://uluru.gov.au/discover/culture/uluru-climb/',
    ],
    alteNamen: const [
      'Uluru (Ayers Rock) - Australien',
      'Uluru / Ayers Rock - Australien',
    ],
    auch: const [
      'ursprung|Traumpfade der Aborigines',
    ],
  ),
  EnergieLocationDetail(
    name: 'Bodhgaya',
    verbindungen: [
      KartenVerbindung(
        'Sarnath',
        'In Bodhgaya erwachte Buddha, in Sarnath lehrte er zum ersten Mal.',
        '528 v. Chr.',
        'Wikipedia: Sarnath | https://de.wikipedia.org/wiki/Sarnath',
      ),
      KartenVerbindung(
        'Adam’s Peak',
        'Buddhisten pilgern zu den Orten Buddhas, in Sri Lanka gilt Adam’s Peak als einer davon.',
        '1100',
        'Wikipedia: Adam’s Peak | https://de.wikipedia.org/wiki/Adam%E2%80%99s_Peak',
      ),
      KartenVerbindung(
        'Rishikesh',
        'Rishikesh und Bodhgaya sind die großen Orte für Meditation in Nordindien.',
        '1968',
        'Wikipedia: Rishikesh | https://de.wikipedia.org/wiki/Rishikesh',
      ),
    ],
    description: 'Hier fand der Buddha unter einem Baum die Erleuchtung',
    detailedInfo:
        'Siddhartha Gautama hatte lange gefastet und war dabei fast gestorben. Dann nahm er eine Schale Milchreis an, setzte sich unter einen Feigenbaum und beschloss, erst wieder aufzustehen, wenn er das Leid verstanden hatte. So erzählen es die alten Schriften. Seitdem heißt er Buddha, der Erwachte.\n\nDer Baum, der heute dort steht, gilt als Nachkomme des ersten. Neben ihm ragt der Mahabodhi-Tempel über 55 Meter hoch auf. Der früheste Schrein geht auf Kaiser Ashoka im 3. Jahrhundert vor Christus zurück.\n\nAus aller Welt kommen Mönche, Nonnen und einfache Reisende. Sie umrunden den Tempel, sitzen im Schatten und üben Stille. Fast jedes buddhistische Land hat hier ein eigenes Kloster gebaut.',
    position: const LatLng(24.6961, 84.9911),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Buddha',
      'Bodhi-Baum',
      'Meditation',
      'Indien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Mahabodhitemple.jpg/960px-Mahabodhitemple.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/Bodhi_Tree_Distant_View_-_panoramio.jpg/960px-Bodhi_Tree_Distant_View_-_panoramio.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9d/Bodh_Gaya_1899.jpg/960px-Bodh_Gaya_1899.jpg',
    ],
    sources: const [
      'Wikipedia: Bodhgaya | https://de.wikipedia.org/wiki/Bodhgaya',
      'Wikipedia (englisch): Mahabodhi Temple | https://en.wikipedia.org/wiki/Mahabodhi_Temple',
    ],
    alteNamen: const [
      'Bodh Gaya - Indien',
      'Bodhgaya - Indien',
    ],
  ),
  EnergieLocationDetail(
    name: 'Glastonbury',
    verbindungen: [
      KartenVerbindung(
        'St Michael’s Mount',
        'Die Michaelslinie läuft nach John Michell von hier über Glastonbury.',
        '1969',
        'Wikipedia: St Michael’s Mount | https://de.wikipedia.org/wiki/St_Michael%E2%80%99s_Mount',
      ),
    ],
    description: 'Der Hügel von Avalon, die Abtei und die rote Quelle',
    detailedInfo:
        'Auf dem Tor, dem grünen Hügel über der Stadt, steht nur noch ein Kirchturm. Darunter vermutet die Sage den Eingang in die Anderswelt. Viele halten den Ort für Avalon, wohin König Artus nach seiner letzten Schlacht gebracht wurde. 1191 meldeten die Mönche der Abtei, sie hätten sein Grab gefunden. Das Kloster war damals gerade abgebrannt und brauchte Geld, deshalb zweifeln viele Forscher an dem Fund.\n\nAm Fuß des Hügels fließt die Chalice Well. Ihr Wasser ist rötlich, weil es Eisen enthält. Die Legende erzählt, Josef von Arimathäa habe hier den Gral vergraben.\n\nDie Stufen am Hang sehen manche als uraltes Labyrinth, andere als Spuren von Feldern und Tieren. In der Esoterik gilt Glastonbury als Herzchakra der Erde, und mehrere Ley-Linien sollen sich hier treffen. Wer oben steht, versteht schnell, warum der Ort Menschen berührt.',
    position: const LatLng(51.1444, -2.6987),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Avalon',
      'Artus',
      'Gral',
      'Chalice Well',
      'Erd-Chakra',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Glastonbury_Abbey_church_view_from_east.jpg/960px-Glastonbury_Abbey_church_view_from_east.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/Chalice_Well_%283093313875%29.jpg/960px-Chalice_Well_%283093313875%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Glastonbury_Tor_Looking_Up%2C_General_View.jpg/960px-Glastonbury_Tor_Looking_Up%2C_General_View.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Glastonbury_Tor%2C_View_From_Main_Path.jpg/960px-Glastonbury_Tor%2C_View_From_Main_Path.jpg',
    ],
    videoUrls: const [
      '0tdUkjAkEc8',
      'd2tsuE2AhzY',
    ],
    sources: const [
      'Wikipedia: Glastonbury | https://de.wikipedia.org/wiki/Glastonbury',
      'Wikipedia: Glastonbury Tor | https://de.wikipedia.org/wiki/Glastonbury_Tor',
      'Universität Reading, neue Auswertung der Grabungen in der Abtei | https://research.reading.ac.uk/glastonburyabbeyarchaeology/',
    ],
    alteNamen: const [
      'Glastonbury - England',
      'Glastonbury Tor - Sakral-Chakra',
      'Glastonbury Tor - England',
    ],
  ),
  EnergieLocationDetail(
    name: 'Angkor Wat',
    description: 'Der größte Tempel der Khmer, gebaut als Bild des Weltalls',
    detailedInfo:
        'Die fünf Türme stehen für die Gipfel des Berges Meru, auf dem nach hinduistischer Vorstellung die Götter wohnen. Der breite Wassergraben ist das Meer, das die Welt umgibt. König Suryavarman II. ließ den Tempel in der ersten Hälfte des 12. Jahrhunderts für den Gott Vishnu bauen. Später wurde er buddhistisch, und Mönche beten dort bis heute.\n\nAnders als die meisten Tempel schaut Angkor Wat nach Westen, zur untergehenden Sonne. Zur Tagundnachtgleiche steigt die Sonne vom Eingang aus gesehen genau über dem mittleren Turm auf. An diesen Tagen warten Tausende vor Sonnenaufgang am Teich.\n\nIn den Gängen erzählen Reliefs auf mehreren Hundert Metern von Göttern, Dämonen und Schlachten. Wenn du langsam gehst, entdeckst du darin auch Szenen aus dem Alltag vor 900 Jahren.',
    position: const LatLng(13.4125, 103.8670),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Khmer',
      'Vishnu',
      'Berg Meru',
      'Kambodscha',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Angkor_Wat.jpg/960px-Angkor_Wat.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/93/Angkor1866.jpg/960px-Angkor1866.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/Angkor_Wat_with_its_reflection_%28cropped%29.jpg/960px-Angkor_Wat_with_its_reflection_%28cropped%29.jpg',
    ],
    videoUrls: const [
      'ZRmX6Wemo2Q',
    ],
    sources: const [
      'Wikipedia: Angkor Wat | https://de.wikipedia.org/wiki/Angkor_Wat',
      'UNESCO, Welterbe Angkor | https://whc.unesco.org/en/list/668/',
    ],
    alteNamen: const [
      'Angkor Wat - Kambodscha',
    ],
  ),
  EnergieLocationDetail(
    name: 'Mount Shasta',
    verbindungen: [
      KartenVerbindung(
        'Devils Tower',
        'Devils Tower und Mount Shasta sind Berge, die Ureinwohner verehren und Esoteriker als Kraftorte sehen.',
        '1977',
        'Wikipedia: Devils Tower National Monument | https://de.wikipedia.org/wiki/Devils_Tower_National_Monument',
      ),
    ],
    description: 'Vulkan der Wintu und Ziel vieler Suchender',
    detailedInfo:
        'Der schneebedeckte Vulkan ist gut 4300 Meter hoch. Für die Wintu und andere Völker der Gegend ist er der Anfang der Welt. Jedes Jahr halten die Winnemem Wintu an einer Quelle am Berg ihre Zeremonien ab und bitten Besucher, das Wasser in Ruhe zu lassen.\n\nUm den Berg ranken sich viele Geschichten. 1930 soll dem Wanderer Guy Ballard der Graf von Saint Germain erschienen sein. Daraus entstand die Ich-Bin-Bewegung. Andere erzählen von der Stadt Telos, in der Überlebende von Lemuria unter dem Berg leben. Diese Idee geht auf einen Roman aus dem Jahr 1905 zurück, in dem ein Junge von Meistern im Berg berichtet.\n\nOft schweben linsenförmige Wolken über dem Gipfel, die wie Scheiben aussehen. Sie entstehen, wenn feuchte Luft über den Berg strömt. In der Esoterik gilt der Shasta als Wurzelchakra der Erde.',
    position: const LatLng(41.4092, -122.1949),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Lemuria',
      'Telos',
      'Wintu',
      'Saint Germain',
      'Erd-Chakra',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/MtShasta_aerial.JPG/960px-MtShasta_aerial.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/Mt._Shasta_-_Mt._Shastina%2C_CA_9-13_%2822389574240%29.jpg/960px-Mt._Shasta_-_Mt._Shastina%2C_CA_9-13_%2822389574240%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/42/CastleCrags.jpg/500px-CastleCrags.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Sunrise_on_Mount_Shasta.jpg/960px-Sunrise_on_Mount_Shasta.jpg',
    ],
    sources: const [
      'Wikipedia: Mount Shasta | https://de.wikipedia.org/wiki/Mount_Shasta',
      'Wikipedia (englisch): Legends of Mount Shasta | https://en.wikipedia.org/wiki/Legends_of_Mount_Shasta',
      'Wikipedia (englisch): Guy Ballard | https://en.wikipedia.org/wiki/Guy_Ballard',
    ],
    alteNamen: const [
      'Mount Shasta - Kalifornien',
      'Shasta-Kalifornien Korridor',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kristallhöhle von Naica',
    videoUrls: [
      'TB7lGCCvPdw',
    ],
    description: 'Kristalle so lang wie ein Bus, 300 Meter unter der Erde',
    detailedInfo:
        'Zwei Bergleute durchbrachen im Jahr 2000 eine Wand und standen in einem Wald aus weißen Balken. Der größte Kristall ist über elf Meter lang und wiegt etwa zwölf Tonnen. Es sind keine Bergkristalle, sondern Selenit, eine klare Form von Gips.\n\nSie wuchsen Hunderttausende Jahre lang in heißem, stillem Wasser, das immer fast dieselbe Wärme hatte. In der Höhle herrschen bis zu 58 Grad bei feuchter Luft. Ohne gekühlten Anzug hält ein Mensch es dort nur wenige Minuten aus.\n\nSeit die Pumpen der Mine abgestellt sind, steht die Höhle wieder unter Wasser. Besuchen kann sie niemand, aber die Kristalle wachsen vielleicht weiter. In der Steinkunde steht Selenit für Klarheit und Ruhe. Das ist eine spirituelle Deutung und ersetzt keine Behandlung.',
    position: const LatLng(27.8519, -105.4969),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Selenit',
      'Kristalle',
      'Mexiko',
      'Höhle',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/29/Cristales_cueva_de_Naica.JPG/960px-Cristales_cueva_de_Naica.JPG',
    ],
    sources: const [
      'Wikipedia (englisch): Cave of the Crystals | https://en.wikipedia.org/wiki/Cave_of_the_Crystals',
      'Wikipedia: Naica | https://de.wikipedia.org/wiki/Naica',
    ],
    alteNamen: const [
      'Kristallhöhle Naica - Mexiko',
      'Naica Kristall-Höhle - Mexiko',
    ],
  ),
  EnergieLocationDetail(
    name: 'Göbekli Tepe',
    description: 'Steinpfeiler mit Tieren, über 11.000 Jahre alt',
    detailedInfo:
        'Füchse, Schlangen, Geier und Skorpione blicken von den Pfeilern. Einige der Steine tragen Arme, Hände und einen Gürtel. Sie stellen also Wesen in Menschengestalt dar, vielleicht Ahnen oder erste Götter. Ihre Gesichter haben die Erbauer weggelassen.\n\nManche sehen in den Tieren Sternbilder und in der Anlage eine Sternwarte, zum Beispiel für den Sirius. Archäologen sind vorsichtig, denn die Kreise wurden über lange Zeit immer wieder umgebaut. Ob sie ein Dach hatten, ist noch nicht geklärt.\n\nSicher ist, dass Menschen hier zusammenkamen, feierten und gemeinsam bauten, lange bevor es Städte gab. Das macht den Hügel für viele zum Ursprung aller heiligen Orte. Die Ausgrabung und die offenen Fragen findest du auf den anderen Karten.',
    position: const LatLng(37.2233, 38.9225),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Pfeiler',
      'Tiersymbole',
      'Steinzeit',
      'Türkei',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/G%C3%B6bekli_Tepe_Pillar.JPG/960px-G%C3%B6bekli_Tepe_Pillar.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/G%C3%B6bekli_Tepe%2C_Urfa.jpg/960px-G%C3%B6bekli_Tepe%2C_Urfa.jpg',
    ],
    videoUrls: const [
      'z2k5A7W0gAQ',
    ],
    sources: const [
      'Wikipedia: Göbekli Tepe | https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe',
      'Deutsches Archäologisches Institut, Fragen und Antworten zu Göbekli Tepe | https://tepetelegrams.wordpress.com/',
    ],
    alteNamen: const [
      'Göbekli Tepe - Türkei',
    ],
    auch: const [
      'materie|Göbekli Tepe - Ältester Tempel',
      'ursprung|Göbekli Tepe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Teotihuacán',
    description: 'Sonnenpyramide, Mondpyramide und die Straße der Toten',
    detailedInfo:
        'Die Azteken fanden die Stadt verlassen vor, Jahrhunderte nach ihrem Ende. Sie waren so beeindruckt, dass sie glaubten, hier seien Sonne und Mond erschaffen worden. Deshalb gaben sie ihr den Namen, der oft mit „Ort, an dem Menschen zu Göttern werden“ übersetzt wird. Wie die Erbauer sie nannten, weiß niemand.\n\nUnter dem Tempel der Gefiederten Schlange fanden Forscher einen versiegelten Gang. Darin lagen Tausende Gaben, Kugeln mit einem goldgelben Überzug und flüssiges Quecksilber. Vielleicht stellte es einen See in der Unterwelt dar.\n\nZur Tagundnachtgleiche kommen viele Menschen in Weiß, steigen zur Pyramide und heben die Hände zur Sonne. Diese Sitte ist modern. In ihrer Blüte lebten hier wohl rund 100.000 Menschen, so viele wie in kaum einer anderen Stadt der Welt.',
    position: const LatLng(19.6925, -98.8438),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Pyramide',
      'Quecksilber',
      'Azteken',
      'Mexiko',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/ZA77_Teotihuac%C3%A1n_edo_de_mex_Herberto_de_la_rosa.jpg/960px-ZA77_Teotihuac%C3%A1n_edo_de_mex_Herberto_de_la_rosa.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/2020-02-11_Teotihuacan_la_Avenida_de_los_Muertos_y_la_Pir%C3%A1mide_del_Sol.jpg/960px-2020-02-11_Teotihuacan_la_Avenida_de_los_Muertos_y_la_Pir%C3%A1mide_del_Sol.jpg',
    ],
    videoUrls: const [
      'OIfZczpZniw',
    ],
    sources: const [
      'Wikipedia: Teotihuacán | https://de.wikipedia.org/wiki/Teotihuac%C3%A1n',
      'Wikipedia (englisch): Temple of the Feathered Serpent, Teotihuacan | https://en.wikipedia.org/wiki/Temple_of_the_Feathered_Serpent,_Teotihuacan',
    ],
    alteNamen: const [
      'Teotihuacán - Mexiko',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kathedrale von Chartres',
    verbindungen: [
      KartenVerbindung(
        'Santiago de Compostela',
        'Chartres lag an einem der großen Pilgerwege nach Santiago.',
        '1194',
        'Wikipedia: Santiago de Compostela | https://de.wikipedia.org/wiki/Santiago_de_Compostela',
      ),
    ],
    description: 'Das Labyrinth im Boden und das blaue Licht',
    detailedInfo:
        'In den Boden des Mittelschiffs ist ein Labyrinth eingelegt, fast dreizehn Meter breit. Es hat keine Sackgassen. Wer ihm folgt, geht rund 260 Meter und kommt immer in der Mitte an. Es stammt aus dem frühen 13. Jahrhundert. Viele gehen es heute als stilles Gebet mit den Füßen.\n\nOft stehen Stühle darauf. Frage vorher nach, an welchen Tagen das Labyrinth frei ist.\n\nDas tiefe Blau der alten Fenster hat kein Glasmacher seither ganz getroffen. In der Krypta führt ein sehr alter Brunnen mehr als 33 Meter in die Tiefe. Manche glauben, dass hier schon vor dem Christentum gebetet wurde. Aufbewahrt wird in Chartres auch ein Schleier, der als Gewand Marias gilt.',
    position: const LatLng(48.4473, 1.4884),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Labyrinth',
      'Kathedrale',
      'Maria',
      'Frankreich',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Notre_Dame_de_Chartres.jpg/960px-Notre_Dame_de_Chartres.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Cath%C3%A9drale_Notre-Dame_-_labyrinthe.jpg/960px-Cath%C3%A9drale_Notre-Dame_-_labyrinthe.jpg',
    ],
    videoUrls: const [
      'vy_FAe3JCUI',
    ],
    sources: const [
      'Wikipedia: Kathedrale von Chartres | https://de.wikipedia.org/wiki/Kathedrale_von_Chartres',
      'Wikipedia: Labyrinth von Chartres | https://de.wikipedia.org/wiki/Labyrinth_von_Chartres',
    ],
    alteNamen: const [
      'Chartres Kathedrale - Frankreich',
    ],
  ),
  EnergieLocationDetail(
    name: 'Delphi',
    videoUrls: [
      'lV4PkHxIO6A',
    ],
    verbindungen: [
      KartenVerbindung(
        'Akropolis von Athen',
        'Athen und Delphi waren die wichtigsten Heiligtümer des alten Griechenland.',
        '447 v. Chr.',
        'Wikipedia: Akropolis (Athen) | https://de.wikipedia.org/wiki/Akropolis_(Athen)',
      ),
      KartenVerbindung(
        'Ephesos',
        'Der Tempel der Artemis in Ephesos und das Orakel von Delphi waren große Heiligtümer der griechischen Welt.',
        '550 v. Chr.',
        'Wikipedia: Ephesos | https://de.wikipedia.org/wiki/Ephesos',
      ),
    ],
    description: 'Das Orakel am Nabel der Welt',
    detailedInfo:
        'Zeus ließ zwei Adler von den Enden der Welt losfliegen, und in Delphi trafen sie sich. Ein Stein, der Omphalos, markierte den Nabel der Erde. So erzählten es die Griechen. Im Tempel des Apollon saß die Pythia auf einem Dreifuß und gab Antworten, für die Könige weite Reisen machten.\n\nAntike Autoren schrieben von Dämpfen, die sie in Trance versetzten. Um das Jahr 2000 fanden Geologen Verwerfungen unter dem Tempel und Spuren von Ethylen, einem süßlich riechenden Gas, das berauschen kann. Ein anderes Team vermutet eher Kohlendioxid und Methan, die den Sauerstoff im kleinen Raum verdrängten.\n\nAm Tempel stand „Erkenne dich selbst“. Oft waren die Sprüche doppeldeutig. Dem König Krösus sagte die Pythia, er werde ein großes Reich zerstören, wenn er in den Krieg ziehe. Es war sein eigenes.',
    position: const LatLng(38.4824, 22.5010),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Orakel',
      'Pythia',
      'Apollon',
      'Omphalos',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/Delphi_Temple_of_Apollo.jpg/960px-Delphi_Temple_of_Apollo.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d5/Delphi%2C_Greece_-_panoramio.jpg/960px-Delphi%2C_Greece_-_panoramio.jpg',
    ],
    sources: const [
      'Wikipedia: Delphi | https://de.wikipedia.org/wiki/Delphi',
      'Wikipedia: Pythia | https://de.wikipedia.org/wiki/Pythia',
    ],
    alteNamen: const [
      'Delphi - Griechenland',
    ],
  ),
  EnergieLocationDetail(
    name: 'Chichén Itzá',
    verbindungen: [
      KartenVerbindung(
        'Uxmal',
        'Uxmal und Chichén Itzá sind die großen Maya-Städte von Yucatán.',
        '700',
        'Wikipedia: Uxmal | https://de.wikipedia.org/wiki/Uxmal',
      ),
    ],
    description: 'Die Pyramide, an der eine Schlange aus Licht herabsteigt',
    detailedInfo:
        'Um die Tagundnachtgleiche fällt die Nachmittagssonne so auf die Nordtreppe, dass Dreiecke aus Licht entstehen. Sie verbinden sich mit dem steinernen Schlangenkopf am Fuß. Dann sieht es aus, als krieche Kukulkán, die gefiederte Schlange, vom Himmel herab. Zehntausende kommen dafür an diesen Tagen.\n\nDie vier Treppen haben zusammen mit der oberen Stufe 365 Stufen, so viele wie das Jahr Tage hat. Klatschst du vor der Treppe in die Hände, klingt das Echo ähnlich wie der Ruf des Quetzals. Ob die Baumeister das geplant haben, ist nicht sicher.\n\nIm Heiligen Cenote, einem tiefen runden Wasserloch, fanden Taucher Gold, Jade und die Knochen von Menschen, die dem Regengott geopfert wurden. Auf die Pyramide darf man heute nicht mehr steigen.',
    position: const LatLng(20.6843, -88.5678),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Maya',
      'Kukulkán',
      'Tagundnachtgleiche',
      'Cenote',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Chichen_Itza_3.jpg/960px-Chichen_Itza_3.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/ChichenItzaEquinox.jpg/960px-ChichenItzaEquinox.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Chichen-Itza-Ballcourt-Panorama-2010.jpg/960px-Chichen-Itza-Ballcourt-Panorama-2010.jpg',
    ],
    videoUrls: const [
      'xyCfjCLGyYI',
    ],
    sources: const [
      'Wikipedia: Chichén Itzá | https://de.wikipedia.org/wiki/Chich%C3%A9n_Itz%C3%A1',
      'Wikipedia (englisch): El Castillo, Chichen Itza | https://en.wikipedia.org/wiki/El_Castillo,_Chichen_Itza',
    ],
    alteNamen: const [
      'Chichén Itzá - Mexiko',
    ],
  ),
  EnergieLocationDetail(
    name: 'Nazca-Linien',
    description: 'Kolibri, Affe und Spinne im Wüstenboden',
    detailedInfo:
        'Die Linien wurden begangen. An ihren Enden fanden Forscher zerbrochene Gefäße und Reste von Meeresmuscheln, die mit dem Regen verbunden waren. Viele Figuren bestehen aus einem einzigen Strich, der sich nie kreuzt. Man konnte sie also ablaufen wie ein Labyrinth, vielleicht als Gebet um Wasser.\n\nMaria Reiche aus Dresden widmete den Linien ihr Leben. Sie fegte sie mit dem Besen frei, vermaß sie und vertrieb Autos aus der Ebene. Ihr verdanken wir, dass es sie noch gibt.\n\nErich von Däniken sah in den langen Streifen Landebahnen für Besucher aus dem All. Der weiche Boden würde kein Fahrzeug tragen. Als Linien der Kraft deuten sie Menschen aus der neuen spirituellen Bewegung. Die Geschichte der Entdeckung steht auf der Karte der Materie.',
    position: const LatLng(-14.7390, -75.1299),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Geoglyphen',
      'Maria Reiche',
      'Wasser',
      'Peru',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_46.JPG/960px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_46.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f7/L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_49.JPG/960px-L%C3%ADneas_de_Nazca%2C_Nazca%2C_Per%C3%BA%2C_2015-07-29%2C_DD_49.JPG',
    ],
    videoUrls: const [
      'hj2vwwIQ-4E',
    ],
    sources: const [
      'Wikipedia: Nazca-Linien | https://de.wikipedia.org/wiki/Nazca-Linien',
    ],
    alteNamen: const [
      'Nazca-Linien - Peru',
    ],
    auch: const [
      'materie|Nazca-Linien - Peru',
      'ursprung|Nazca-Linien',
    ],
  ),
  EnergieLocationDetail(
    name: 'Angkor Thom und der Bayon',
    description: 'Über 200 lächelnde Gesichter aus Stein',
    detailedInfo:
        'Am Bayon schauen aus fast jedem Turm vier große Gesichter in alle Himmelsrichtungen. Die Augen sind halb geschlossen, der Mund lächelt leicht. Manche sehen darin Avalokiteshvara, der im Buddhismus für Mitgefühl steht. Andere erkennen König Jayavarman VII., der die Stadt Ende des 12. Jahrhunderts bauen ließ. Vielleicht sind beide gemeint.\n\nDer König war Buddhist, und der Bayon war sein Staatstempel. Von einst rund fünfzig Türmen stehen noch 37. In die Stadt führen Tore, vor denen Götter und Dämonen an einer riesigen Schlange ziehen. Sie quirlen so das Meer der Milch, um den Trank der Unsterblichkeit zu gewinnen.\n\nDer Bayon liegt genau in der Mitte der quadratischen Stadt. Wenn du dort stehst, fühlst du dich von allen Seiten freundlich angesehen.',
    position: const LatLng(13.4412, 103.8590),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Bayon',
      'Jayavarman',
      'Mitgefühl',
      'Kambodscha',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/Angkor_Thom_%28II%29.jpg/960px-Angkor_Thom_%28II%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fa/Bayon%2C_Angkor_Thom%2C_Camboya%2C_2013-08-17%2C_DD_37.JPG/960px-Bayon%2C_Angkor_Thom%2C_Camboya%2C_2013-08-17%2C_DD_37.JPG',
    ],
    videoUrls: const [
      'WUrkHsp7FZo',
    ],
    sources: const [
      'Wikipedia: Angkor Thom | https://de.wikipedia.org/wiki/Angkor_Thom',
      'Wikipedia: Bayon | https://de.wikipedia.org/wiki/Bayon',
    ],
    alteNamen: const [
      'Angkor Thom - Kambodscha',
    ],
  ),
  EnergieLocationDetail(
    name: 'Visoko',
    description: 'Der Berg, den viele für eine Pyramide halten',
    detailedInfo:
        'Der Unternehmer Semir Osmanagić sah 2005 den Berg Visočica und erkannte darin eine Pyramide, größer als die in Gizeh. Seitdem graben Freiwillige aus aller Welt. Viele Besucher gehen in die Tunnel von Ravne, sitzen dort in der kühlen, feuchten Luft und berichten, dass sie leichter atmen und besser schlafen.\n\nOsmanagić spricht von einem Strahl, der aus der Spitze kommt, und von heilsamen Ionen in den Gängen. Unabhängige Messungen dazu gibt es nicht. Geologen und Archäologen erklären die ebenen Flächen mit natürlichen Schichten aus Sandstein und Konglomerat. Auf dem Gipfel stehen die Reste einer mittelalterlichen Burg, die geschützt ist.\n\nWenn du krank bist, ersetzt ein Besuch im Tunnel keine Behandlung. Die ganze Geschichte mit beiden Seiten findest du in der Akte.',
    position: const LatLng(43.9773, 18.1766),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Osmanagić',
      'Ravne',
      'Pyramide',
      'Bosnien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/60/Bosnian_Sun_Pyramid_Lookout.jpg/500px-Bosnian_Sun_Pyramid_Lookout.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/Visoko_from_the_Viso%C4%8Dica_hill.jpg/960px-Visoko_from_the_Viso%C4%8Dica_hill.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Bosnian_Pyramids_Ravne_Tunnels.JPG/960px-Bosnian_Pyramids_Ravne_Tunnels.JPG',
    ],
    videoUrls: const [
      'rJHyq93uV4w',
    ],
    sources: const [
      'Wikipedia: Bosnische Pyramiden | https://de.wikipedia.org/wiki/Bosnische_Pyramiden',
    ],
    akten: const [
      'versunkene_welten_visoko',
    ],
    alteNamen: const [
      'Bosnische Pyramiden - Visoko',
    ],
  ),
  EnergieLocationDetail(
    name: 'Untersberg',
    verbindungen: [
      KartenVerbindung(
        'Blautopf',
        'Blautopf und Untersberg sind Orte mit Höhlen und Sagen von Wesen im Inneren.',
        '1853',
        'Wikipedia: Blautopf | https://de.wikipedia.org/wiki/Blautopf',
      ),
      KartenVerbindung(
        'Insel im Bleder See',
        'Bled und Untersberg sind Orte der Alpen mit alten Sagen.',
        '1534',
        'Wikipedia: Lake Bled | https://en.wikipedia.org/wiki/Lake_Bled',
      ),
      KartenVerbindung(
        'Eisriesenwelt',
        'Eisriesenwelt und Untersberg liegen beide im Land Salzburg und haben große Eishöhlen.',
        '1879',
        'Wikipedia: Eisriesenwelt | https://de.wikipedia.org/wiki/Eisriesenwelt',
      ),
    ],
    description: 'Der Wunderberg an der Grenze zwischen Salzburg und Bayern',
    detailedInfo:
        'Im Berg schläft ein Kaiser, so die Sage, mal Karl der Große, mal Friedrich Barbarossa. Alle hundert Jahre wacht er auf und lässt nachsehen, ob die Raben noch fliegen. Solange sie kreisen, schläft er weiter. Auch von Zwergen und wilden Frauen wird erzählt, die im Innern wohnen.\n\nAndere Geschichten handeln von Menschen, die für kurze Zeit verschwanden und glaubten, nur Minuten fort gewesen zu sein. Daraus sind auch Romane über Zeitlöcher im Berg entstanden.\n\nDer Berg ist von Höhlen durchzogen. Die Riesending-Schachthöhle ist die tiefste und längste Deutschlands. Dort wurde 2014 ein Forscher in rund tausend Metern Tiefe von einem Stein getroffen. Retter aus fünf Ländern brachten ihn nach elf Tagen lebend nach oben.',
    position: const LatLng(47.7104, 13.0086),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Kaisersage',
      'Zeitloch',
      'Höhlen',
      'Salzburg',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Untersberg_salzburg_sunset.jpg/960px-Untersberg_salzburg_sunset.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a5/Untersberg_Geiereck.jpg/960px-Untersberg_Geiereck.jpg',
    ],
    videoUrls: const [
      '-OJQ85v5Blo',
    ],
    sources: const [
      'Wikipedia: Untersberg | https://de.wikipedia.org/wiki/Untersberg',
      'Wikipedia: Riesending-Schachthöhle | https://de.wikipedia.org/wiki/Riesending-Schachth%C3%B6hle',
      'Wikipedia: Johann Westhauser | https://de.wikipedia.org/wiki/Johann_Westhauser',
    ],
    alteNamen: const [
      'Untersberg - Österreich/Deutschland',
    ],
  ),
  EnergieLocationDetail(
    name: 'Externsteine',
    verbindungen: [
      KartenVerbindung(
        'Odilienberg',
        'Externsteine und Odilienberg werden in Büchern über Kraftorte in Mitteleuropa oft zusammen genannt.',
        '1929',
        'Wikipedia: Odilienberg | https://de.wikipedia.org/wiki/Odilienberg',
      ),
      KartenVerbindung(
        'Brocken',
        'Brocken und Externsteine sind die bekanntesten alten Kraftorte Norddeutschlands.',
        '1777',
        'Wikipedia: Brocken | https://de.wikipedia.org/wiki/Brocken',
      ),
    ],
    description: 'Sandsteintürme im Teutoburger Wald',
    detailedInfo:
        'Dreizehn Felsen ragen aus dem Wald, der höchste fast 48 Meter. In einem haben Menschen Kammern ausgehauen, in einem anderen eine kleine Kapelle hoch oben. Durch deren rundes Fenster scheint zur Sommersonnenwende die aufgehende Sonne. Am Felsen unten zeigt ein großes Relief, wie Jesus vom Kreuz genommen wird.\n\nViele glauben, hier sei schon vor dem Christentum gebetet worden. Grabungen fanden dafür bisher keine Spuren, die sicher in diese Zeit gehören. Die Feuerstellen in den Kammern stammen aus dem Mittelalter. In der NS-Zeit suchte Heinrich Himmler hier ein germanisches Heiligtum und ließ graben. Bestätigt hat sich das nicht.\n\nHeute treffen sich zu den Sonnenwenden Hunderte Menschen, trommeln und schauen in den Morgen. Egal, was früher war, für sie ist der Ort lebendig.',
    position: const LatLng(51.8687, 8.9162),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Sonnenwende',
      'Relief',
      'Teutoburger Wald',
      'Felsen',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Externsteine_High_Resolution_v2_2015.jpg/960px-Externsteine_High_Resolution_v2_2015.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Externsteine_1900.jpg/960px-Externsteine_1900.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Externsteine_von_Westen.jpg/960px-Externsteine_von_Westen.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/eb/Externsteine_aus_der_Luft_crop.jpg/960px-Externsteine_aus_der_Luft_crop.jpg',
    ],
    videoUrls: const [
      'xGTxOgu51vc',
    ],
    sources: const [
      'Wikipedia: Externsteine | https://de.wikipedia.org/wiki/Externsteine',
    ],
    alteNamen: const [
      'Externsteine - Deutschland',
    ],
  ),
  EnergieLocationDetail(
    name: 'Karnak',
    verbindungen: [
      KartenVerbindung(
        'Abu Simbel',
        'Ramses II. baute auch im Tempel von Karnak, die Säulenhalle trägt seine Bilder.',
        '1264 v. Chr.',
        'Wikipedia: Abu Simbel | https://de.wikipedia.org/wiki/Abu_Simbel',
      ),
    ],
    description: '134 Säulen und das Licht der Wintersonne',
    detailedInfo:
        'Über fast 2000 Jahre baute jeder Pharao hier weiter. So entstand einer der größten Tempelbezirke der Welt. In der Säulenhalle stehen 134 Säulen dicht wie Schilf. Sie stellen den Sumpf dar, aus dem die Welt nach ägyptischem Glauben entstand.\n\nDie lange Achse des Amun-Tempels ist auf den Sonnenaufgang zur Wintersonnenwende ausgerichtet. Viele Reisende kommen deshalb im Dezember früh am Morgen hierher. Früher durften nur Priester bis in das Haus des Gottes hinein.\n\nAm Heiligen See liegt ein großer Skarabäus aus Granit. Besucher gehen um ihn herum und wünschen sich etwas. Zum Bezirk gehören auch Figuren der löwenköpfigen Göttin Sachmet, die Krankheit schicken und heilen konnte.',
    position: const LatLng(25.7188, 32.6573),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Amun',
      'Säulenhalle',
      'Sachmet',
      'Ägypten',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/Karnak_temple_complex_2012.JPG/960px-Karnak_temple_complex_2012.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Karnak_Hypostyle_Hall_R05.jpg/960px-Karnak_Hypostyle_Hall_R05.jpg',
    ],
    videoUrls: const [
      'v5lL86KZ3jc',
    ],
    sources: const [
      'Wikipedia: Karnak-Tempel | https://de.wikipedia.org/wiki/Karnak-Tempel',
    ],
    alteNamen: const [
      'Karnak-Tempel - Ägypten',
    ],
  ),
  EnergieLocationDetail(
    name: 'Dendera',
    verbindungen: [
      KartenVerbindung(
        'Philae',
        'In Dendera und Philae wurden die Göttinnen Hathor und Isis besonders verehrt.',
        '380 v. Chr.',
        'Wikipedia: Philae | https://de.wikipedia.org/wiki/Philae',
      ),
    ],
    description: 'Tempel der Hathor mit Sternenhimmel und Tierkreis',
    detailedInfo:
        'Hathor war die Göttin der Liebe, der Musik und der Freude. An der Decke ihres Tempels ist der Himmel gemalt, blau wie am ersten Tag, seit man den Ruß abgewaschen hat. Einmal im Jahr trugen Priester ihr Bild aufs Dach, damit die Sonne es berührt.\n\nVon dort stammt auch der runde Tierkreis. Er zeigt Sternbilder aus Ägypten und Babylon. Ein Franzose sägte ihn 1820 aus der Decke, heute hängt er im Louvre in Paris. In Dendera siehst du eine Kopie.\n\nIn einer engen Kammer zeigt ein Relief große, längliche Blasen mit einer Schlange darin. Manche erkennen Glühlampen und vermuten, die Ägypter hätten Strom gekannt. Die Inschrift daneben spricht von dem Gott Harsomtus, der als Schlange aus einer Lotosblüte steigt.',
    position: const LatLng(26.1418, 32.6699),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Hathor',
      'Tierkreis',
      'Glühbirnen',
      'Ägypten',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/Dendera_7_977.PNG/960px-Dendera_7_977.PNG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/59/Zodiaque_de_Dend%C3%A9ra_-_Mus%C3%A9e_du_Louvre_Antiquit%C3%A9s_Egyptiennes_D_38_%3B_E_13482.jpg/960px-Zodiaque_de_Dend%C3%A9ra_-_Mus%C3%A9e_du_Louvre_Antiquit%C3%A9s_Egyptiennes_D_38_%3B_E_13482.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/Dendera_Krypta_48_%28cropped%29.jpg/960px-Dendera_Krypta_48_%28cropped%29.jpg',
    ],
    sources: const [
      'Wikipedia: Dendera | https://de.wikipedia.org/wiki/Dendera',
      'Wikipedia: Glühbirnen von Dendera | https://de.wikipedia.org/wiki/Gl%C3%BChbirnen_von_Dendera',
    ],
    alteNamen: const [
      'Dendera-Tempel - Ägypten',
    ],
  ),
  EnergieLocationDetail(
    name: 'Hagia Sophia',
    description: 'Erst Kirche, dann Moschee, dann Museum, heute wieder Moschee',
    detailedInfo:
        'Die Kuppel scheint zu schweben. Ein Kranz aus vierzig Fenstern lässt am unteren Rand so viel Licht herein, dass die Mauern darunter verschwinden. Kaiser Justinian ließ die Kirche in nur fünf Jahren bauen und weihte sie 537. Fast tausend Jahre lang war sie die größte der Christenheit.\n\n1453 wurde sie zur Moschee, 1935 zum Museum. Seit Juli 2020 beten hier wieder Muslime. Besucher aus dem Ausland gehen über einen eigenen Eingang auf die Galerie.\n\nForscher der Universität Stanford haben gemessen, wie lange ein Ton im Raum steht: über zehn Sekunden. Ein Chor klang darin, als komme der Gesang aus dem Licht selbst. An einer Säule gibt es ein Loch, in dem Besucher den Daumen drehen und sich etwas wünschen.',
    position: const LatLng(41.0086, 28.9802),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Kuppel',
      'Klang',
      'Istanbul',
      'Moschee',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/Hagia_Sophia_%28228968325%29.jpeg/960px-Hagia_Sophia_%28228968325%29.jpeg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/Centre_de_la_galerie_-_Fossati_Gaspard_-_1852.jpg/960px-Centre_de_la_galerie_-_Fossati_Gaspard_-_1852.jpg',
    ],
    videoUrls: const [
      '9OhQ4wgZ3yE',
      'ox4xj0Ky6FM',
    ],
    sources: const [
      'Wikipedia: Hagia Sophia | https://de.wikipedia.org/wiki/Hagia_Sophia',
      'Stanford, Klangprojekt Hagia Sophia | https://hagiasophia.stanford.edu/',
    ],
    alteNamen: const [
      'Hagia Sophia - Istanbul',
    ],
  ),
  EnergieLocationDetail(
    name: 'Skellig Michael',
    videoUrls: [
      'Nx8v5cMDNfo',
    ],
    verbindungen: [
      KartenVerbindung(
        'Iona',
        'Iona und Skellig Michael sind Inseln der irischen Mönche des frühen Mittelalters.',
        '600',
        'Wikipedia: Iona | https://de.wikipedia.org/wiki/Iona',
      ),
      KartenVerbindung(
        'Croagh Patrick',
        'Croagh Patrick und Skellig Michael sind Ziele irischer Pilger.',
        '441',
        'Wikipedia: Croagh Patrick | https://de.wikipedia.org/wiki/Croagh_Patrick',
      ),
    ],
    description: 'Mönchszellen auf einem Felsen im Atlantik',
    detailedInfo:
        'Zwölf Kilometer vor der Küste ragt ein Fels über 200 Meter aus dem Meer. Im frühen Mittelalter zogen Mönche hierher, um Gott in der Einsamkeit zu finden. Sie bauten kleine Hütten aus Stein, rund wie Bienenkörbe. Ohne einen Tropfen Mörtel halten sie seit mehr als tausend Jahren den Regen ab.\n\n618 Stufen führen hinauf. Die Mönche lebten von Fisch, Vogeleiern und einem kleinen Garten und fingen das Regenwasser in Becken auf. Selbst Wikinger fanden sie hier und raubten sie aus.\n\nDer Ort ist dem Erzengel Michael geweiht. Auf einer Karte liegen mehrere Michaelsorte von Irland bis Israel beinahe auf einer Linie, die manche das Schwert des Michael nennen. Dass jemand das geplant hat, ist nirgends überliefert. Boote fahren nur im Sommer und bei ruhiger See.',
    position: const LatLng(51.7706, -10.5400),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Mönche',
      'Erzengel Michael',
      'Irland',
      'Stille',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Skellig_Michael03%28js%29.jpg/960px-Skellig_Michael03%28js%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/29/Skellig_Michael_-_cemetery_and_large_oratory.jpg/960px-Skellig_Michael_-_cemetery_and_large_oratory.jpg',
    ],
    sources: const [
      'Wikipedia: Skellig Michael | https://de.wikipedia.org/wiki/Skellig_Michael',
      'Wikipedia (englisch): Saint Michael\'s line | https://en.wikipedia.org/wiki/Saint_Michael%27s_line',
    ],
    alteNamen: const [
      'Skellig Michael - Irland',
    ],
  ),
  EnergieLocationDetail(
    name: 'Fuji',
    description: 'Der heilige Berg Japans',
    detailedInfo:
        'Am Fuji wohnt die Göttin Konohanasakuya, die Blühende wie ein Kirschbaum. Rund 1300 Schreine in Japan sind ihr und dem Berg geweiht. Der wichtigste steht unten in Fujinomiya, sein innerster Teil oben am Kraterrand.\n\nSeit Jahrhunderten steigen Pilger in Weiß hinauf, um den Sonnenaufgang zu sehen. Wer das nicht konnte, ging in Edo, dem heutigen Tokio, auf kleine nachgebaute Fuji-Hügel. Ein Sprichwort sagt: Wer nie hinaufgeht, ist ein Narr, und wer zweimal hinaufgeht, ist es auch.\n\nDer Berg ist 3776 Meter hoch und ein schlafender Vulkan. Zuletzt brach er 1707 aus. Seit 2013 gehört er zum Welterbe, und zwar als Kulturerbe, weil er so viele Menschen zu Bildern und Gebeten bewegt hat.',
    position: const LatLng(35.3606, 138.7274),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Japan',
      'Pilger',
      'Shinto',
      'Vulkan',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f8/View_of_Mount_Fuji_from_%C5%8Cwakudani_20211202.jpg/960px-View_of_Mount_Fuji_from_%C5%8Cwakudani_20211202.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b3/Mount_Fuji_from_Omiya_by_Kusakabe_Kimbei_c1890.png/960px-Mount_Fuji_from_Omiya_by_Kusakabe_Kimbei_c1890.png',
    ],
    videoUrls: const [
      '9EmmzGe4apk',
      '6wBSqlOy5yw',
    ],
    sources: const [
      'Wikipedia: Fuji (Vulkan) | https://de.wikipedia.org/wiki/Fuji_(Vulkan)',
      'UNESCO, Welterbe Fuji | https://whc.unesco.org/en/list/1418/',
    ],
    alteNamen: const [
      'Mount Fuji - Japan',
    ],
  ),
  EnergieLocationDetail(
    name: 'Borobudur',
    verbindungen: [
      KartenVerbindung(
        'Shwedagon-Pagode',
        'Shwedagon und Borobudur gehören zu den größten buddhistischen Bauten Südostasiens.',
        '800',
        'Wikipedia: Shwedagon | https://de.wikipedia.org/wiki/Shwedagon',
      ),
      KartenVerbindung(
        'Prambanan',
        'Prambanan und Borobudur liegen nah beieinander und entstanden fast zur selben Zeit.',
        '850',
        'Wikipedia: Prambanan | https://de.wikipedia.org/wiki/Prambanan',
      ),
    ],
    description: 'Ein begehbares Mandala aus Stein',
    detailedInfo:
        'Von oben gesehen ist der Borobudur ein Mandala. Pilger beginnen unten im Osten und gehen Stufe um Stufe im Kreis nach oben. Dabei lesen sie auf über fünf Kilometern Reliefs das Leben des Buddha und den Weg zur Erleuchtung. Die unteren Gänge sind eng und voller Bilder. Oben wird es weit und still.\n\nDort stehen glockenförmige Stupas mit Gittern, in denen Buddhafiguren sitzen. Die größte in der Mitte ist leer. Viele deuten das als Bild für das Ziel des Weges.\n\nDer Tempel entstand vermutlich zwischen 750 und 850. Später verschwand er unter Asche und Wald. Zum Fest Vesak ziehen Mönche in der Vollmondnacht mit Kerzen hierher. Auf die oberen Ebenen darf nur eine begrenzte Zahl von Besuchern am Tag.',
    position: const LatLng(-7.6079, 110.2038),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Mandala',
      'Buddha',
      'Java',
      'Vesak',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/Pradaksina.jpg/960px-Pradaksina.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Borobudur-Nothwest-view.jpg/960px-Borobudur-Nothwest-view.jpg',
    ],
    videoUrls: const [
      'tlc8BvcEnLc',
    ],
    sources: const [
      'Wikipedia: Borobudur | https://de.wikipedia.org/wiki/Borobudur',
      'UNESCO, Welterbe Borobudur | https://whc.unesco.org/en/list/592/',
    ],
    alteNamen: const [
      'Borobudur - Java',
    ],
  ),
  EnergieLocationDetail(
    name: 'Tikal',
    description: 'Maya-Tempel über den Baumkronen',
    detailedInfo:
        'Bei Sonnenaufgang liegt der Wald im Nebel, und nur die Spitzen der Tempel ragen heraus. Dann beginnen die Brüllaffen zu rufen. Tempel IV ist mit etwa 65 Metern einer der höchsten Bauten der alten Maya.\n\nFür die Maya trug ein großer Kapokbaum, der Ceiba, den Himmel. Seine Wurzeln reichten in die Unterwelt. Der Baum steht bis heute am Eingang der Stadt und ist der Nationalbaum Guatemalas. Maya-Familien halten auf dem großen Platz noch immer Feuerzeremonien ab.\n\nVor einigen Jahren durchleuchteten Forscher den Wald mit Laserstrahlen aus dem Flugzeug. 2018 meldeten sie rund 60.000 bisher unbekannte Bauten in der Region. Das Land war also viel dichter besiedelt als gedacht. Um 900 wurde die Stadt verlassen, wahrscheinlich wegen Dürre und Kriegen.',
    position: const LatLng(17.2229, -89.6230),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Maya',
      'Ceiba',
      'Regenwald',
      'Guatemala',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Tikal_Temple1_2006_08_11.JPG/960px-Tikal_Temple1_2006_08_11.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c5/Tikal-Plaza-And-North-Acropolis.jpg/960px-Tikal-Plaza-And-North-Acropolis.jpg',
    ],
    videoUrls: const [
      'D1bLw9KWLMg',
    ],
    sources: const [
      'Wikipedia: Tikal | https://de.wikipedia.org/wiki/Tikal',
      'Wikipedia (englisch): Tikal | https://en.wikipedia.org/wiki/Tikal',
    ],
    alteNamen: const [
      'Tikal - Guatemala',
    ],
  ),
  EnergieLocationDetail(
    name: 'Newgrange',
    videoUrls: [
      'SGDJmB9u5d8',
    ],
    description: 'Einmal im Jahr kommt die Sonne bis ins Innerste',
    detailedInfo:
        'Rund um die Wintersonnenwende fällt am Morgen ein schmaler Lichtstrahl durch eine Öffnung über dem Eingang. Er wandert den 19 Meter langen Gang entlang, bis die Kammer in der Mitte golden leuchtet. Nach 17 Minuten ist es wieder dunkel. Das geschieht seit mehr als 5000 Jahren.\n\nFür die Menschen der Steinzeit war es wohl der Augenblick, in dem das Jahr neu geboren wird. In der Kammer lagen die Asche und Knochen von Verstorbenen. In der irischen Sage wohnt hier Aengus, der Gott der Liebe.\n\nAuf dem Stein vor dem Eingang und in der Kammer sind Spiralen eingeritzt. Was sie bedeuten, weiß niemand. Wer den echten Morgen in der Kammer erleben will, braucht Glück, denn die wenigen Plätze werden verlost.',
    position: const LatLng(53.6948, -6.4753),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Wintersonnenwende',
      'Spirale',
      'Irland',
      'Aengus',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0f/Irelands_history.jpg/960px-Irelands_history.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/89/2013_Solstice_Newgrange.jpg/960px-2013_Solstice_Newgrange.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Triskele_pattern_on_orthostat_C10_at_Newgrange.jpg/960px-Triskele_pattern_on_orthostat_C10_at_Newgrange.jpg',
    ],
    sources: const [
      'Wikipedia: Newgrange | https://de.wikipedia.org/wiki/Newgrange',
      'Wikipedia (englisch): Newgrange | https://en.wikipedia.org/wiki/Newgrange',
    ],
    alteNamen: const [
      'Newgrange - Irland',
    ],
    auch: const [
      'ursprung|Newgrange',
    ],
  ),
  EnergieLocationDetail(
    name: 'Avebury',
    videoUrls: [
      'ZaSwMndMWiY',
    ],
    verbindungen: [
      KartenVerbindung(
        'Rollright Stones',
        'Das Dragon Project untersuchte Rollright, später auch andere Steinkreise wie Avebury.',
        '1977',
        'Wikipedia: Rollright Stones | https://de.wikipedia.org/wiki/Rollright_Stones',
      ),
    ],
    description: 'Ein Steinkreis, so groß, dass ein Dorf darin liegt',
    detailedInfo:
        'Der Kreis misst über 400 Meter. Drinnen stehen Häuser, Schafe weiden zwischen den Steinen, und es gibt ein Gasthaus. Anders als in Stonehenge darfst du hier jeden Stein berühren. Er entstand vor etwa 4500 Jahren.\n\nIm Mittelalter vergruben die Dorfbewohner viele Steine, vielleicht aus Angst vor alten Göttern. 1938 fand der Archäologe Alexander Keiller unter einem Stein das Skelett eines Mannes mit Münzen und einer Schere. Später zerschlugen Bauern die Steine für ihre Häuser. Viele der umgestürzten Steine stehen inzwischen wieder.\n\nIn der Nähe liegen der Silbury Hill, einer der größten künstlichen Hügel Europas aus alter Zeit, und das Hügelgrab von West Kennet. Jeden Sommer erscheinen in den Feldern ringsum Kornkreise. Einige Künstler haben gezeigt, wie sie solche Muster in einer Nacht anlegen.',
    position: const LatLng(51.4286, -1.8542),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Steinkreis',
      'Silbury Hill',
      'Kornkreise',
      'England',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/29/Wiltshire-Avebury.jpg/960px-Wiltshire-Avebury.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c9/Avebury_aerial.jpg/960px-Avebury_aerial.jpg',
    ],
    sources: const [
      'Wikipedia: Avebury | https://de.wikipedia.org/wiki/Avebury',
      'Wikipedia: Silbury Hill | https://de.wikipedia.org/wiki/Silbury_Hill',
    ],
    alteNamen: const [
      'Avebury - England',
    ],
  ),
  EnergieLocationDetail(
    name: 'Mammoth Cave',
    description: 'Das längste bekannte Höhlensystem der Erde',
    detailedInfo:
        'Mehr als 675 Kilometer Gänge sind vermessen, und jedes Jahr kommen neue dazu. Keine bekannte Höhle ist länger. Schon vor über 4000 Jahren gingen Menschen mit Fackeln aus Schilf kilometerweit hinein und holten Gips und Salze von den Wänden. Wozu sie den Gips brauchten, ist offen. Vielleicht war er Farbe oder Medizin.\n\n1842 ließ der Arzt John Croghan Hütten in die Höhle bauen. Er hoffte, die gleichmäßige, reine Luft werde seine Kranken mit Tuberkulose heilen. Fünf von ihnen starben dort, und der Versuch endete nach wenigen Monaten.\n\nWer heute mitgeht, erlebt bei manchen Führungen, wie der Ranger alle Lichter löscht. Dann ist es so dunkel, wie es draußen nie wird, und so still, dass du dein Blut rauschen hörst.',
    position: const LatLng(37.1838, -86.1000),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Höhle',
      'Stille',
      'Kentucky',
      'Gips',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/Mammoth_Cave_Rotunda_%28USGS_Lwt02830%29.jpg/960px-Mammoth_Cave_Rotunda_%28USGS_Lwt02830%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Mammoth_Cave_Historic_Entrance.jpg/960px-Mammoth_Cave_Historic_Entrance.jpg',
    ],
    sources: const [
      'Wikipedia: Mammoth-Cave-Nationalpark | https://de.wikipedia.org/wiki/Mammoth-Cave-Nationalpark',
      'Nationalparkverwaltung der USA, die Kranken in der Höhle | https://www.nps.gov/articles/tuberculosis-mammoth-cave.htm',
    ],
    alteNamen: const [
      'Mammoth Cave - Kentucky',
    ],
  ),
  EnergieLocationDetail(
    name: 'Aoraki',
    verbindungen: [
      KartenVerbindung(
        'Glühwürmchenhöhle Waitomo',
        'Waitomo und Aoraki sind Orte Neuseelands, die den Māori heilig sind.',
        '1887',
        'Wikipedia: Waitomo Caves | https://de.wikipedia.org/wiki/Waitomo_Caves',
      ),
    ],
    description: 'Der Ahnenberg der Ngāi Tahu',
    detailedInfo:
        'Aoraki war der Sohn des Himmelsvaters. Mit seinen Brüdern fuhr er in einem Kanu um die Erdmutter. Das Boot lief auf ein Riff und kippte, die Brüder kletterten auf die hohe Seite und wurden im eisigen Südwind zu Stein. So entstand die Südinsel, und Aoraki ist ihr höchster Berg. Das erzählen die Ngāi Tahu, die ihn als Vorfahren ansehen.\n\nSeit 1998 trägt der Berg offiziell beide Namen. So hält es das Gesetz fest, mit dem sich der Staat mit den Ngāi Tahu aussöhnte. Der Gipfel ist ihnen heilig, denn er ist für sie der Kopf eines Ahnen.\n\nEr ist 3724 Meter hoch. 1991 brachen bei einem Bergsturz rund zehn Meter vom Gipfel ab, seitdem ist er weiter abgetragen worden. Nachts sind die Sterne hier besonders klar, weil kaum künstliches Licht stört.',
    position: const LatLng(-43.5950, 170.1418),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Māori',
      'Ngāi Tahu',
      'Ahnen',
      'Neuseeland',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/26/Icebergs_in_Hooker_Glacier_Lake_in_front_of_Aoraki_Mount_Cook.jpg/960px-Icebergs_in_Hooker_Glacier_Lake_in_front_of_Aoraki_Mount_Cook.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bf/Aoraki_Mount_Cook.JPG/960px-Aoraki_Mount_Cook.JPG',
    ],
    sources: const [
      'Wikipedia (englisch): Aoraki / Mount Cook | https://en.wikipedia.org/wiki/Aoraki_/_Mount_Cook',
    ],
    alteNamen: const [
      'Aoraki / Mount Cook - Neuseeland',
    ],
    auch: const [
      'ursprung|Māori in Aotearoa',
    ],
  ),
  EnergieLocationDetail(
    name: 'Aconcagua',
    videoUrls: [
      'OA-q0oQqLow',
    ],
    description: 'Höchster Berg Amerikas und Opferplatz der Inka',
    detailedInfo:
        'Mit 6961 Metern ist er der höchste Berg außerhalb Asiens. Für die Inka waren solche Gipfel der Sitz mächtiger Berggeister. Je näher man ihnen kam, desto größer war die Gabe.\n\n1985 fanden Bergsteiger auf 5167 Metern eine Mauer aus Steinen. Darin lag ein etwa siebenjähriger Junge, in feine Stoffe gehüllt, mit kleinen Figuren aus Gold und Muschel. Er war vor etwa 500 Jahren geopfert worden. Für seine Familie war das nach damaligem Glauben eine Ehre, uns macht es heute traurig.\n\nDas Erbgut des Jungen erzählte Forschern viel darüber, wie die ersten Menschen nach Südamerika kamen. Wer hinaufwill, braucht eine Genehmigung, viel Zeit und gute Gesundheit. Jedes Jahr sterben dort Menschen an Höhe und Kälte.',
    position: const LatLng(-32.6532, -70.0109),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Inka',
      'Berggeister',
      'Anden',
      'Argentinien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Aconcagua2016.jpg/960px-Aconcagua2016.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6f/Aconcagua_%28aerial%29.jpg/960px-Aconcagua_%28aerial%29.jpg',
    ],
    sources: const [
      'Wikipedia: Aconcagua | https://de.wikipedia.org/wiki/Aconcagua',
    ],
    alteNamen: const [
      'Cerro Aconcagua - Argentinien',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kīlauea',
    verbindungen: [
      KartenVerbindung(
        'Haleakalā',
        'Kīlauea und Haleakalā sind die großen Vulkane Hawaiis mit eigener Überlieferung.',
        '1916',
        'Wikipedia: Haleakalā | https://de.wikipedia.org/wiki/Haleakal%C4%81',
      ),
    ],
    description: 'Das Haus der Feuergöttin Pele',
    detailedInfo:
        'Im Krater Halemaʻumaʻu wohnt Pele, die Göttin des Feuers. Sie zerstört Land und schafft neues. Viele Hawaiier bringen ihr Blumen und Tänze und sprechen von ihr wie von einer Verwandten. Feine Fäden aus Glas, die der Wind bei Ausbrüchen verweht, heißen Peles Haar.\n\nViele Reisende erzählen, dass sie Pech hatten, nachdem sie einen Lavastein mitgenommen hatten. Lass die Steine liegen, schon aus Achtung vor dem Ort. Im Nationalpark ist das Mitnehmen ohnehin verboten.\n\nDer Vulkan gehört zu den aktivsten der Welt. 2018 zerstörte er 716 Wohnhäuser. Im Dezember 2024 begann ein neuer Ausbruch, bei dem in Abständen hohe Lavafontänen aus dem Gipfelkrater schossen.',
    position: const LatLng(19.4069, -155.2834),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Pele',
      'Vulkan',
      'Hawaii',
      'Feuer',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/40/Episode_4_of_Kilauea%27s_December_2024_eruption_2025-01-16.jpg/960px-Episode_4_of_Kilauea%27s_December_2024_eruption_2025-01-16.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/26/Halema%CA%BBuma%CA%BBu_crater2.jpg/960px-Halema%CA%BBuma%CA%BBu_crater2.jpg',
    ],
    videoUrls: const [
      '50v4ORyjNK0',
    ],
    sources: const [
      'Wikipedia: Kīlauea | https://de.wikipedia.org/wiki/K%C4%ABlauea',
      'Wikipedia (englisch): Kīlauea | https://en.wikipedia.org/wiki/K%C4%ABlauea',
      'Geologischer Dienst der USA, aktueller Stand am Kīlauea | https://www.usgs.gov/volcanoes/kilauea',
    ],
    alteNamen: const [
      'Mount Kilauea - Hawaii',
    ],
  ),
  EnergieLocationDetail(
    name: 'Lourdes',
    verbindungen: [
      KartenVerbindung(
        'Fátima',
        'Lourdes und Fátima sind die bekanntesten Orte von Marienerscheinungen in Europa.',
        '1930',
        'Wikipedia: Sanctuary of Fátima | https://en.wikipedia.org/wiki/Sanctuary_of_F%C3%A1tima',
      ),
    ],
    description: 'Grotte, Quelle und die Hoffnung auf Heilung',
    detailedInfo:
        'Die vierzehnjährige Bernadette Soubirous sammelte 1858 Holz, als ihr in einer Grotte eine weiß gekleidete Frau erschien. Achtzehnmal sah sie die Frau, die sich als Maria zu erkennen gab. Bei einer dieser Begegnungen grub Bernadette im Boden, und eine Quelle begann zu fließen.\n\nSeitdem kommen jedes Jahr Millionen Menschen, viele davon krank. Ein Büro mit Ärzten prüft jede gemeldete Heilung. Über 7000 wurden angezeigt, rund siebzig hat die Kirche als Wunder anerkannt. Chemisch ist das Wasser gewöhnliches Trinkwasser.\n\nViele erzählen, dass sie nicht gesund, aber getröstet nach Hause fuhren. Am Abend zieht eine lange Prozession mit Kerzen durch die Stadt. Die Reise kann Kraft geben, eine Behandlung solltest du ihretwegen nicht abbrechen.',
    position: const LatLng(43.0978, -0.0470),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Maria',
      'Bernadette',
      'Heilung',
      'Quelle',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/Grotte_Massabielle.jpg/960px-Grotte_Massabielle.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/Lourdes_basilique_vue_depuis_ch%C3%A2teau_%283%29.JPG/960px-Lourdes_basilique_vue_depuis_ch%C3%A2teau_%283%29.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/Bernadette_Soubirous.jpg/960px-Bernadette_Soubirous.jpg',
    ],
    videoUrls: const [
      'MCAayDFw6_Q',
      'EiDh4wRLcok',
    ],
    sources: const [
      'Wikipedia: Lourdes | https://de.wikipedia.org/wiki/Lourdes',
      'Wikipedia (englisch): Lourdes Medical Bureau | https://en.wikipedia.org/wiki/Lourdes_Medical_Bureau',
      'Heiligtum von Lourdes, anerkannte Heilungen | https://www.lourdes-france.org/en/miraculous-healings/',
    ],
    alteNamen: const [
      'Lourdes - Frankreich',
    ],
  ),
  EnergieLocationDetail(
    name: 'Goldener Tempel in Amritsar',
    description: 'Heiligtum der Sikhs mit vier offenen Türen',
    detailedInfo:
        'Der Tempel liegt mitten in einem See, und sein Gold spiegelt sich im Wasser. Vier Türen zeigen in alle Himmelsrichtungen. Das heißt: Jeder ist willkommen, gleich welcher Religion und Herkunft. Alle ziehen die Schuhe aus und bedecken den Kopf.\n\nDen ganzen Tag bis in die Nacht singen Musiker aus dem heiligen Buch, dem Guru Granth Sahib. Für die Sikhs ist es kein gewöhnliches Buch, sondern ihr ewiger Lehrer. Am Abend wird es feierlich zur Ruhe getragen.\n\nIn der großen Küche kochen Freiwillige jeden Tag kostenlose Mahlzeiten für Zehntausende Menschen. Reich und Arm sitzen nebeneinander auf dem Boden. Viele Besucher helfen beim Schälen oder Abwaschen und sagen später, das sei der stärkste Moment ihrer Reise gewesen.',
    position: const LatLng(31.6200, 74.8765),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Sikhs',
      'Langar',
      'Gastfreundschaft',
      'Indien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/The_Golden_Temple_of_Amrithsar_7.jpg/960px-The_Golden_Temple_of_Amrithsar_7.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bc/1860s_photo_of_the_Amritsar_Golden_Temple_with_the_British_style_Gothic_Clock_Tower.jpg/960px-1860s_photo_of_the_Amritsar_Golden_Temple_with_the_British_style_Gothic_Clock_Tower.jpg',
    ],
    videoUrls: const [
      'aEZ7XX0E1bE',
    ],
    sources: const [
      'Wikipedia: Goldener Tempel | https://de.wikipedia.org/wiki/Goldener_Tempel',
      'Wikipedia (englisch): Golden Temple | https://en.wikipedia.org/wiki/Golden_Temple',
    ],
    alteNamen: const [
      'Goldener Tempel Amritsar - Indien',
    ],
  ),
  EnergieLocationDetail(
    name: 'Berg Athos',
    verbindungen: [
      KartenVerbindung(
        'Rila-Kloster',
        'Rila und Athos sind große Orte des orthodoxen Mönchtums, Rila hatte lange Verbindungen zu Athos.',
        '1983',
        'Wikipedia: Kloster Rila | https://de.wikipedia.org/wiki/Kloster_Rila',
      ),
      KartenVerbindung(
        'Meteora',
        'Die Mönche von Meteora folgen derselben Lebensweise wie die Mönche auf dem Athos.',
        '1344',
        'Wikipedia: Meteora | https://de.wikipedia.org/wiki/Meteora',
      ),
      KartenVerbindung(
        'Katharinenkloster am Sinai',
        'Das Katharinenkloster und der Athos gehören zu den ältesten Zentren des orthodoxen Mönchtums.',
        '550',
        'Wikipedia: Katharinenkloster (Sinai) | https://de.wikipedia.org/wiki/Katharinenkloster_(Sinai)',
      ),
    ],
    description: 'Das Land der Mönche und des Herzensgebets',
    detailedInfo:
        'Auf einer Halbinsel im Norden Griechenlands leben rund 2000 Mönche in zwanzig Klöstern und vielen Einsiedeleien. Frauen dürfen die Halbinsel seit über tausend Jahren nicht betreten. Der Überlieferung nach ist sie der Garten Marias.\n\nHier blüht der Hesychasmus, die Übung der Stille. Die Mönche wiederholen im Rhythmus des Atems einen kurzen Satz: „Herr Jesus Christus, erbarme dich meiner.“ Mit den Jahren soll das Gebet vom Kopf ins Herz wandern. Manche berichten von einem inneren Licht.\n\nMänner können nach Anmeldung für wenige Tage bleiben. Sie essen und beten mit den Mönchen und stehen mitten in der Nacht auf. Die Uhr läuft in vielen Klöstern noch nach byzantinischer Zeit, der neue Tag beginnt mit dem Sonnenuntergang.',
    position: const LatLng(40.1580, 24.3260),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Mönche',
      'Herzensgebet',
      'Hesychasmus',
      'Griechenland',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/58/Simonopetra_Aug2006.jpg/960px-Simonopetra_Aug2006.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Mt._Athos_%283939757657%29.jpg/960px-Mt._Athos_%283939757657%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/Vatopedi_monastery.jpg/960px-Vatopedi_monastery.jpg',
    ],
    videoUrls: const [
      '51NKmbYySgg',
    ],
    sources: const [
      'Wikipedia: Athos | https://de.wikipedia.org/wiki/Athos',
      'Wikipedia: Hesychasmus | https://de.wikipedia.org/wiki/Hesychasmus',
    ],
    alteNamen: const [
      'Heiliger Berg Athos - Griechenland',
    ],
    auch: const [
      'ursprung|Berg Athos',
    ],
  ),
  EnergieLocationDetail(
    name: 'Quinta da Regaleira',
    description: 'Ein Brunnen, in den man hinabsteigt',
    detailedInfo:
        'Eine Wendeltreppe führt 27 Meter in die Tiefe. Unten liegt ein Kompass aus buntem Marmor, und dunkle Gänge führen weiter bis hinter einen Wasserfall. In diesem Brunnen war nie Wasser. Er ist ein Weg vom Licht ins Dunkel und wieder hinaus.\n\nDer reiche Kaufmann António Carvalho Monteiro ließ den Garten bis 1910 anlegen. Er liebte Symbole. Du findest Zeichen der Templer, der Rosenkreuzer und der Freimaurer, dazu Figuren aus der griechischen Sage und aus Dantes Dichtung. Viele vermuten deshalb, der Brunnen habe für Aufnahmen in einen Geheimbund gedient. Aufzeichnungen darüber gibt es nicht.\n\nDer Garten ist trotzdem wie eine kleine Einweihung gebaut. Nimm dir Zeit und eine Lampe mit, und geh am besten früh am Morgen.',
    position: const LatLng(38.7967, -9.3963),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Initiationsbrunnen',
      'Templer',
      'Freimaurer',
      'Portugal',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e7/Exterior_of_the_Quinta_da_Regaleira_20.jpg/960px-Exterior_of_the_Quinta_da_Regaleira_20.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fd/Po%C3%A7o_Inici%C3%A1tico%2C_Quinta_da_Regaleira_12.jpg/960px-Po%C3%A7o_Inici%C3%A1tico%2C_Quinta_da_Regaleira_12.jpg',
    ],
    videoUrls: const [
      'Ky0bxSGi0S0',
    ],
    sources: const [
      'Wikipedia: Quinta da Regaleira | https://de.wikipedia.org/wiki/Quinta_da_Regaleira',
      'Quinta da Regaleira, eigene Seite | https://www.regaleira.pt/en',
    ],
    akten: const [
      'geheimbuende_templer',
    ],
    alteNamen: const [
      'Sintra Quinta da Regaleira - Portugal',
    ],
  ),
  EnergieLocationDetail(
    name: 'Petra',
    description: 'Die rosarote Stadt hinter der engen Schlucht',
    detailedInfo:
        'Mehr als einen Kilometer gehst du durch eine Schlucht, die an manchen Stellen kaum zwei Meter breit ist. Dann öffnet sich ein Spalt, und vor dir steht das Schatzhaus, aus dem Fels gemeißelt. In Wirklichkeit war es wohl ein Königsgrab. Einen Schatz hat dort niemand gefunden.\n\nDie Nabatäer lebten vom Handel mit Weihrauch. Sie verehrten ihre Götter in schlichten Steinblöcken ohne Gesicht. Viele ihrer Bauten sind auf den Lauf der Sonne an besonderen Tagen des Jahres ausgerichtet.\n\nAuf einem Berg daneben liegt nach der Überlieferung Aaron begraben, der Bruder des Mose. Muslime, Juden und Christen steigen zu ihm hinauf.',
    position: const LatLng(30.3285, 35.4444),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Nabatäer',
      'Schatzhaus',
      'Weihrauch',
      'Jordanien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e8/Al_Deir_Petra.JPG/960px-Al_Deir_Petra.JPG',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/Al_khazneh.jpg/960px-Al_khazneh.jpg',
    ],
    videoUrls: const [
      'oCwNImZ7mE8',
      'GrW7z9fkTJk',
    ],
    sources: const [
      'Wikipedia: Petra (Jordanien) | https://de.wikipedia.org/wiki/Petra_(Jordanien)',
      'Wikipedia (englisch): Petra | https://en.wikipedia.org/wiki/Petra',
    ],
    alteNamen: const [
      'Petra - Jordanien',
    ],
  ),
  EnergieLocationDetail(
    name: 'Potala in Lhasa',
    videoUrls: [
      '3dUVQVGdE2s',
    ],
    verbindungen: [
      KartenVerbindung(
        'Tsuglagkhang in Dharamsala',
        'Der Potala war der Sitz des Dalai Lama, bis er 1959 nach Indien floh.',
        '1959',
        'Wikipedia: McLeod Ganj | https://en.wikipedia.org/wiki/McLeod_Ganj',
      ),
    ],
    description: 'Der Palast der Dalai Lamas',
    detailedInfo:
        'Der Palast wächst aus dem Roten Berg, dreizehn Stockwerke hoch. Sein Name erinnert an den Berg Potalaka, auf dem Avalokiteshvara wohnt, der Bodhisattva des Mitgefühls. Die Tibeter sehen in jedem Dalai Lama eine Verkörperung dieses Wesens.\n\nIm Weißen Palast wurde gelebt und regiert, im Roten Palast gebetet. Dort stehen die vergoldeten Grabbauten früherer Dalai Lamas. Der heutige, der vierzehnte, floh 1959 vor den chinesischen Truppen nach Indien und lebt seitdem in Dharamsala. Der Palast ist heute ein Museum.\n\nJeden Morgen gehen alte Frauen und Männer mit Gebetsmühlen im Uhrzeigersinn um den Berg. Sie murmeln „Om mani padme hum“. Für sie ist der Potala kein Museum.',
    position: const LatLng(29.6557, 91.1170),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Dalai Lama',
      'Tibet',
      'Mitgefühl',
      'Gebetsmühle',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4f/Potala.jpg/960px-Potala.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Jokhang_Temple_in_Tibet.jpg/960px-Jokhang_Temple_in_Tibet.jpg',
    ],
    sources: const [
      'Wikipedia: Potala | https://de.wikipedia.org/wiki/Potala',
    ],
    alteNamen: const [
      'Lhasa Potala - Tibet',
    ],
    auch: const [
      'ursprung|Lhasa und der Jokhang',
    ],
  ),
  EnergieLocationDetail(
    name: 'Mont-Saint-Michel',
    verbindungen: [
      KartenVerbindung(
        'St Michael’s Mount',
        'Beide Inseln sind dem Erzengel Michael geweiht, die Mönche von St Michael’s Mount gehörten zum Kloster Mont-Saint-Michel.',
        '1135',
        'Wikipedia: St Michael’s Mount | https://de.wikipedia.org/wiki/St_Michael%E2%80%99s_Mount',
      ),
    ],
    description: 'Klosterberg im Wechsel von Ebbe und Flut',
    detailedInfo:
        'Zweimal am Tag kommt das Meer zurück, bei Springflut um bis zu vierzehn Meter. Dann liegt der Berg wie eine Insel im Wasser. Der Legende nach erschien der Erzengel Michael im Jahr 708 dem Bischof Aubert dreimal im Traum und verlangte eine Kirche. Beim dritten Mal drückte er ihm einen Finger in den Schädel. In Avranches wird ein Schädel mit einem Loch gezeigt.\n\nSchon vorher hieß der Felsen Grabberg. Im Mittelalter wanderten Pilger durch das Watt hierher, und nicht alle kamen an. Heute gehst du am sichersten mit einem erfahrenen Führer.\n\nDer Ort gehört zu der Reihe von Michaelsheiligtümern, die auf der Karte beinahe eine Linie bilden. Am stillsten ist es abends, wenn die Tagesgäste fort sind und nur noch die Möwen rufen.',
    position: const LatLng(48.6360, -1.5115),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Erzengel Michael',
      'Gezeiten',
      'Pilger',
      'Normandie',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/78/Mont-Saint-Michel_vu_du_ciel.jpg/960px-Mont-Saint-Michel_vu_du_ciel.jpg',
    ],
    videoUrls: const [
      'm7KxUXn08LM',
    ],
    sources: const [
      'Wikipedia: Le Mont-Saint-Michel | https://de.wikipedia.org/wiki/Le_Mont-Saint-Michel',
      'Wikipedia (englisch): Saint Michael\'s line | https://en.wikipedia.org/wiki/Saint_Michael%27s_line',
    ],
    alteNamen: const [
      'Mont-Saint-Michel - Frankreich',
    ],
  ),
  EnergieLocationDetail(
    name: 'Sacra di San Michele',
    videoUrls: [
      'MGbSMDQstJk',
    ],
    verbindungen: [
      KartenVerbindung(
        'Monte Sant’Angelo',
        'Beide Heiligtümer gehören zur Reihe der sieben Michaelsorte auf der angenommenen Linie.',
        '2011',
        'Wikipedia: Monte Sant’Angelo | https://de.wikipedia.org/wiki/Monte_Sant%E2%80%99Angelo',
      ),
    ],
    description: 'Das Kloster auf dem Felsen über dem Susatal',
    detailedInfo:
        'Wie ein Teil des Berges steht die Abtei auf 962 Metern Höhe am Eingang der Alpen. Über die steile Treppe der Toten gelangst du zum Portal, in das Tierkreiszeichen gemeißelt sind.\n\nGegründet wurde das Kloster gegen Ende des 10. Jahrhunderts. Eine Sage erzählt, Engel hätten das Baumaterial nachts auf diesen Gipfel getragen, weil der Einsiedler Johannes die Kirche zuerst auf dem Berg gegenüber bauen wollte. Umberto Eco dachte an diesen Ort, als er „Der Name der Rose“ schrieb.\n\nDie Sacra liegt zwischen dem Mont-Saint-Michel und dem Michaelsheiligtum auf dem Gargano. Alle drei gehörten im Mittelalter zum Weg der Pilger nach Süden. Heute leben hier noch einige Rosminianer.',
    position: const LatLng(45.0975, 7.3429),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Erzengel Michael',
      'Piemont',
      'Tierkreis',
      'Kloster',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3c/Sacra_di_San_Michele07.jpg/960px-Sacra_di_San_Michele07.jpg',
    ],
    sources: const [
      'Wikipedia: Sacra di San Michele | https://de.wikipedia.org/wiki/Sacra_di_San_Michele',
      'Wikipedia (englisch): Saint Michael\'s line | https://en.wikipedia.org/wiki/Saint_Michael%27s_line',
      'Sacra di San Michele, eigene Seite | https://www.sacradisanmichele.com/en/',
    ],
    alteNamen: const [
      'Sacra di San Michele - Italien',
    ],
  ),
  EnergieLocationDetail(
    name: 'Isfahan',
    description: 'Türkise Kuppeln und ein Raum, der jeden Ton zurückgibt',
    detailedInfo:
        '„Isfahan ist die halbe Welt“, sagt ein altes persisches Sprichwort. Schah Abbas machte die Stadt um 1600 zu seiner Hauptstadt und ließ einen riesigen Platz anlegen. An seinem Rand stehen zwei Moscheen mit Kuppeln, deren Muster sich immer weiter verzweigen, je länger du hinschaust.\n\nIn der Mitte der großen Moschee liegt ein dunkler Stein. Wenn du darauf stehst und klatschst, kommt der Klang mehrfach zurück. Früher half dieses Echo, das Gebet im ganzen Bau zu hören. Die kleinere Moschee von Scheich Lotfollah hat keine Minarette. Hier betete die Familie des Schahs.\n\nDie Baumeister des Islam zeigten keine Bilder von Gott. Sie suchten ihn in Zahl, Licht und Muster. Für Sufis ist das Betrachten solcher Muster selbst ein Gebet.',
    position: const LatLng(32.6546, 51.6777),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Moschee',
      'Geometrie',
      'Klang',
      'Iran',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Lotfollah-Mosque-Isfahan_%D9%85%D8%B3%D8%AC%D8%AF_%D8%B4%DB%8C%D8%AE_%D9%84%D8%B7%D9%81_%D8%A7%D9%84%D9%84%D9%87_%D8%A7%D8%B5%D9%81%D9%87%D8%A7%D9%86_12.jpg/960px-Lotfollah-Mosque-Isfahan_%D9%85%D8%B3%D8%AC%D8%AF_%D8%B4%DB%8C%D8%AE_%D9%84%D8%B7%D9%81_%D8%A7%D9%84%D9%84%D9%87_%D8%A7%D8%B5%D9%81%D9%87%D8%A7%D9%86_12.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Interior_view_of_Naqsh-e_Jahan_Square%2C_Isfahan_city_in_Iran_D20130605c.jpg/960px-Interior_view_of_Naqsh-e_Jahan_Square%2C_Isfahan_city_in_Iran_D20130605c.jpg',
    ],
    videoUrls: const [
      'Ww32xAwpLGk',
    ],
    sources: const [
      'Wikipedia: Isfahan | https://de.wikipedia.org/wiki/Isfahan',
      'Wikipedia (englisch): Shah Mosque (Isfahan) | https://en.wikipedia.org/wiki/Shah_Mosque_(Isfahan)',
      'UNESCO, Welterbe Naqsch-e Dschahan | https://whc.unesco.org/en/list/115/',
    ],
  ),
  EnergieLocationDetail(
    name: 'Ellora',
    videoUrls: [
      'x1yyqaVbR00',
    ],
    verbindungen: [
      KartenVerbindung(
        'Sonnentempel von Konark',
        'Konark und Ellora gehören zu den großen Tempeln aus Stein in Indien.',
        '1984',
        'Wikipedia: Sonnentempel von Konark | https://de.wikipedia.org/wiki/Sonnentempel_von_Konark',
      ),
      KartenVerbindung(
        'Meenakshi-Tempel',
        'Ellora und der Meenakshi-Tempel gehören zu den bedeutendsten Shiva-Tempeln Indiens.',
        '1600',
        'Wikipedia: Minakshi-Tempel | https://de.wikipedia.org/wiki/Minakshi-Tempel',
      ),
    ],
    description: 'Ein ganzer Tempel, von oben nach unten aus dem Berg gehauen',
    detailedInfo:
        'Der Kailasa-Tempel ist nicht gebaut, sondern freigelegt. Die Steinmetze begannen oben auf dem Berg und arbeiteten sich nach unten. Türme, Elefanten, Säulen und Treppen bestehen aus einem einzigen Stück Fels. Ein Fehler ließ sich nicht mehr gutmachen.\n\nDer Tempel stellt den Berg Kailash dar, die Wohnung Shivas. Er entstand im 8. Jahrhundert unter König Krishna I. Im Netz heißt es oft, kein Mensch könne so etwas schaffen. Die Spuren der Meißel sind aber überall zu sehen, und auch unfertige Höhlen zeigen, wie gearbeitet wurde.\n\nIn derselben Felswand liegen 34 Höhlen dreier Religionen nebeneinander. Buddhisten, Hindus und Jains beteten hier über Jahrhunderte in guter Nachbarschaft.',
    position: const LatLng(20.0268, 75.1771),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Shiva',
      'Kailasa',
      'Felsentempel',
      'Indien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8a/Courtyard_and_Mahabharata_Reliefs_at_the_Kailasa_Temple%2C_Ellora_01.jpg/960px-Courtyard_and_Mahabharata_Reliefs_at_the_Kailasa_Temple%2C_Ellora_01.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9e/Ellora_Cave_16_Kailasa_Temple.jpg/960px-Ellora_Cave_16_Kailasa_Temple.jpg',
    ],
    sources: const [
      'Wikipedia: Ellora | https://de.wikipedia.org/wiki/Ellora-H%C3%B6hlen',
      'Wikipedia (englisch): Kailasa Temple, Ellora | https://en.wikipedia.org/wiki/Kailasa_Temple,_Ellora',
    ],
  ),
  EnergieLocationDetail(
    name: 'Carnac',
    description: 'Tausende Steine in langen Reihen',
    detailedInfo:
        'Über 3000 Steine stehen hier in der Bretagne, die meisten in langen Reihen, über mehrere Felder und rund vier Kilometer hinweg. Im Westen sind sie am größten, nach Osten werden sie immer kleiner. Die ältesten stehen seit mehr als 6000 Jahren und damit länger als Stonehenge.\n\nEine Sage erzählt, der heilige Cornelius sei vor römischen Soldaten geflohen. Als er nicht mehr weiterkonnte, drehte er sich um und verwandelte das ganze Heer in Stein. Frauen setzten sich früher nachts auf bestimmte Steine, wenn sie sich ein Kind wünschten.\n\nWozu die Reihen dienten, ist offen. Manche denken an Prozessionen, andere an den Lauf von Sonne und Mond oder an eine Grenze zum Land der Toten. Rutengänger suchen hier nach Wasseradern. Seit 2025 gehören die Steine zum Welterbe.',
    position: const LatLng(47.5925, -3.0836),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Menhire',
      'Megalithen',
      'Bretagne',
      'Sage',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/Carnac_Alignement_de_Menec_5.jpg/960px-Carnac_Alignement_de_Menec_5.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e3/Carnac_Alignement_de_Menec_2.jpg/960px-Carnac_Alignement_de_Menec_2.jpg',
    ],
    videoUrls: const [
      'px_-FHcwxfM',
    ],
    sources: const [
      'Wikipedia (englisch): Carnac stones | https://en.wikipedia.org/wiki/Carnac_stones',
      'UNESCO, Welterbe Megalithen von Carnac | https://whc.unesco.org/en/list/1725/',
    ],
  ),
  EnergieLocationDetail(
    name: 'Baalbek',
    verbindungen: [
      KartenVerbindung(
        'Jeita-Grotte',
        'Jeita und Baalbek sind die bekanntesten Ziele im Libanon.',
        '1969',
        'Wikipedia: Jeita-Grotte | https://de.wikipedia.org/wiki/Jeita-Grotte',
      ),
    ],
    description: 'Die größten behauenen Steine der Antike',
    detailedInfo:
        'In der Mauer unter dem Jupitertempel liegen drei Steine nebeneinander, jeder fast zwanzig Meter lang und mehrere Hundert Tonnen schwer. Im Steinbruch nebenan blieben noch größere zurück. Den größten fanden Forscher des Deutschen Archäologischen Instituts 2014. Er wiegt rund 1500 Tonnen.\n\nManche Autoren glauben, nur eine ältere, verschwundene Kultur oder Besucher aus dem All hätten solche Blöcke bewegen können. Archäologen fanden unter den Steinen Scherben und Bauspuren aus römischer Zeit. Mit Winden, Rollen und sehr vielen Menschen hätte es gelingen können. Ganz nachgestellt hat es noch niemand.\n\nDie Römer verehrten hier Jupiter, Venus und Bacchus. Davor war der Hügel schon dem Wettergott Baal heilig. Der Bacchustempel ist fast vollständig erhalten.',
    position: const LatLng(34.0069, 36.2039),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Megalithen',
      'Jupiter',
      'Libanon',
      'Trilithon',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a1/Lebanon%2C_Baalbek%2C_Temple_of_Bacchus_2.jpg/960px-Lebanon%2C_Baalbek%2C_Temple_of_Bacchus_2.jpg',
    ],
    sources: const [
      'Wikipedia: Baalbek | https://de.wikipedia.org/wiki/Baalbek',
      'Wikipedia (englisch): Baalbek Stones | https://en.wikipedia.org/wiki/Baalbek_Stones',
    ],
  ),
  EnergieLocationDetail(
    name: 'Palenque',
    description: 'Das Grab des Königs Pakal im Regenwald',
    detailedInfo:
        'Auf der Grabplatte von Pakal schwebt ein Mann vor einem reich verzierten Hintergrund. Erich von Däniken sah darin einen Astronauten in seiner Kapsel. Wer die Bildsprache der Maya kennt, liest es anders: Der König fällt in den Rachen der Unterwelt, und über ihm wächst der Weltenbaum. Er stirbt und wird wie der Maisgott neu geboren.\n\nAlberto Ruz fand das Grab 1952 tief in der Pyramide, am Ende einer zugeschütteten Treppe. Auf dem Gesicht des Königs lag eine Maske aus Jade. Ein schmaler Kanal führt vom Sarg bis hinauf in den Tempel, damit die Seele ein- und ausgehen kann.\n\nPakal kam mit zwölf Jahren auf den Thron und regierte 68 Jahre. In den Bäumen rufen Brüllaffen, und noch immer liegt der größte Teil der Stadt unter dem Wald.',
    position: const LatLng(17.4840, -92.0463),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Maya',
      'Pakal',
      'Weltenbaum',
      'Mexiko',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Palenque_temple_1.jpg/960px-Palenque_temple_1.jpg',
    ],
    videoUrls: const [
      'dQvxpOh_AUI',
    ],
    sources: const [
      'Wikipedia: Palenque | https://de.wikipedia.org/wiki/Palenque',
      'Wikipedia: K\'inich Janaab Pakal I. | https://de.wikipedia.org/wiki/K%E2%80%99inich_Janaab_Pakal_I.',
    ],
  ),
  EnergieLocationDetail(
    name: 'Persepolis',
    description: 'Die Feststadt der persischen Könige',
    detailedInfo:
        'Auf den Treppen bringen Gesandte aus vielen Völkern des Reiches ihre Gaben, darunter Tiere, Stoffe und Gefäße. Niemand ist gefesselt, manche halten sich an den Händen. So wollte der Großkönig sein Reich sehen. Dareios begann den Bau um 518 vor Christus.\n\nLange nahmen die meisten Forscher an, dass hier Nouruz gefeiert wurde, das persische Neujahr am Frühlingsanfang. Ein Löwe schlägt seine Zähne in einen Stier. Das lesen manche als Sieg des Frühlings über den Winter. Iraner feiern Nouruz bis heute, und viele kommen dafür hierher.\n\nDie Könige verehrten Ahura Mazda, den weisen Herrn des Zarathustra. Feuer war ihnen das Zeichen von Wahrheit. 330 vor Christus brannte der Palast, nachdem Alexander der Große ihn erobert hatte. Ob aus Rache oder im Rausch, darüber waren sich schon die alten Schreiber uneinig.',
    position: const LatLng(29.9355, 52.8916),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Nouruz',
      'Ahura Mazda',
      'Dareios',
      'Iran',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/The_Gate_of_All_Nations_also_known_as_the_Gate_of_Xerxes%2C_Persepolis%2C_Iran_%2847779515191%29.jpg/960px-The_Gate_of_All_Nations_also_known_as_the_Gate_of_Xerxes%2C_Persepolis%2C_Iran_%2847779515191%29.jpg',
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/Persepolis_-_Apadana_01.jpg/960px-Persepolis_-_Apadana_01.jpg',
    ],
    videoUrls: const [
      'tMeiBytrSOA',
    ],
    sources: const [
      'Wikipedia: Persepolis | https://de.wikipedia.org/wiki/Persepolis',
      'UNESCO, Welterbe Persepolis | https://whc.unesco.org/en/list/114/',
    ],
  ),
  EnergieLocationDetail(
    name: 'St Michael’s Mount',
    description: 'Gezeiteninsel in Cornwall, Anfang der Michaelslinie',
    detailedInfo:
        'Bei Ebbe läuft man über einen Damm aus Steinen zur Insel, bei Flut ist sie vom Meer umgeben. Fischer sollen hier im Jahr 495 den Erzengel Michael gesehen haben. Im 12. Jahrhundert bauten Mönche eine Kirche, heute lebt die Familie St Aubyn auf der Burg.\n\nWer an Ley-Linien glaubt, sieht hier den Anfang der Michaelslinie, die quer durch England bis Norfolk läuft. Der Schriftsteller John Michell beschrieb sie 1969. Die Linie führt über Glastonbury und Avebury, dort heißt sie in manchen Büchern auch Mary-Linie, wo sie sich mit einer zweiten Linie kreuzt.',
    position: const LatLng(50.1169, -5.478),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Michaelslinie',
      'Cornwall',
      'Gezeiteninsel',
      'Erzengel Michael',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f3/St_michaels_mount.jpg/960px-St_michaels_mount.jpg'
    ],
    sources: const [
      'Wikipedia: St Michael’s Mount | https://de.wikipedia.org/wiki/St_Michael%E2%80%99s_Mount',
      'National Trust: St Michael’s Mount | https://www.nationaltrust.org.uk/visit/cornwall/st-michaels-mount',
    ],
    jahr: 1135,
    verbindungen: [
      KartenVerbindung(
        'Mont-Saint-Michel',
        'Beide Inseln sind dem Erzengel Michael geweiht, die Mönche von St Michael’s Mount gehörten zum Kloster Mont-Saint-Michel.',
        '1135',
        'Wikipedia: St Michael’s Mount | https://de.wikipedia.org/wiki/St_Michael%E2%80%99s_Mount',
      ),
      KartenVerbindung(
        'Glastonbury',
        'Die Michaelslinie läuft nach John Michell von hier über Glastonbury.',
        '1969',
        'Wikipedia: St Michael’s Mount | https://de.wikipedia.org/wiki/St_Michael%E2%80%99s_Mount',
      ),
    ],
    zeitleiste: [
      '495: Erscheinung Michaels nach der Überlieferung',
      '1135: Kirche der Mönche',
      '1969: John Michell beschreibt die Linie',
    ],
  ),
  EnergieLocationDetail(
    name: 'Monte Sant’Angelo',
    description:
        'Michaelsgrotte auf dem Gargano, Wallfahrt seit dem 5. Jahrhundert',
    detailedInfo:
        'Auf dem Gargano in Apulien steigt man über 86 Stufen hinab in eine Höhle. Hier soll der Erzengel Michael um das Jahr 490 erschienen sein. Die Grotte ist seit dem Mittelalter eines der großen Pilgerziele Europas, auch Kreuzfahrer beteten hier vor dem Aufbruch.\n\nIn esoterischen Büchern liegt Monte Sant’Angelo auf einer Linie von sieben Michaelsheiligtümern, die von Irland bis Israel reichen soll. Ein Schwert des Engels, so heißt es, habe sie in die Erde geschnitten. Ausgemessen liegen die Orte nur ungefähr auf einer Linie.',
    position: const LatLng(41.7, 15.9667),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Michaelslinie',
      'Gargano',
      'Grotte',
      'Wallfahrt',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Monte_Sant%27Angelo_-_Comune_di_Monte_Sant%27Angelo_-_2024-09-22_20-09-30_001.jpg/960px-Monte_Sant%27Angelo_-_Comune_di_Monte_Sant%27Angelo_-_2024-09-22_20-09-30_001.jpg'
    ],
    videoUrls: const ['h0r2V2t7SH8'],
    sources: const [
      'Wikipedia: Monte Sant’Angelo | https://de.wikipedia.org/wiki/Monte_Sant%E2%80%99Angelo',
      'UNESCO: Longobards in Italy, Places of Power | https://whc.unesco.org/en/list/1318',
    ],
    jahr: 490,
    verbindungen: [
      KartenVerbindung(
        'Sacra di San Michele',
        'Beide Heiligtümer gehören zur Reihe der sieben Michaelsorte auf der angenommenen Linie.',
        '2011',
        'Wikipedia: Monte Sant’Angelo | https://de.wikipedia.org/wiki/Monte_Sant%E2%80%99Angelo',
      ),
      KartenVerbindung(
        'Kloster Panormitis auf Symi',
        'Beide Orte zählen zur Reihe der Michaelsheiligtümer, die eine Linie bilden sollen.',
        '490',
        'Wikipedia: Symi | https://en.wikipedia.org/wiki/Symi',
      ),
    ],
    zeitleiste: [
      'um 490: Erscheinung nach der Überlieferung',
      '1076: Bronzetür aus Konstantinopel',
      '2011: Welterbe der UNESCO',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kloster Panormitis auf Symi',
    description: 'Michaelskloster an einer Bucht der Insel Symi',
    detailedInfo:
        'In einer stillen Bucht der Insel Symi steht das Kloster des Erzengels Michael. Seeleute in der Ägäis verehren ihn als ihren Schutzpatron. Die Ikone in der Kirche ist mit Silber bedeckt, Pilger schicken Wünsche manchmal in Flaschen über das Meer.\n\nAuf der Karte der Michaelslinie liegt Symi zwischen Italien und dem Heiligen Land. Für die Menschen hier zählt mehr die Erzählung, dass die Ikone nach jedem Versuch, sie wegzubringen, von allein zurückkehrte.',
    position: const LatLng(36.5486, 27.8456),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Michaelslinie',
      'Symi',
      'Kloster',
      'Ägäis',
    ],
    imageUrls: const [
      'assets/images/karten/energie_kloster_panormitis_auf_symi.jpg'
    ],
    sources: const [
      'Wikipedia: Symi | https://en.wikipedia.org/wiki/Symi',
      'Gemeinde Symi | https://www.symi.gr/',
    ],
    jahr: 1700,
    verbindungen: [
      KartenVerbindung(
        'Monte Sant’Angelo',
        'Beide Orte zählen zur Reihe der Michaelsheiligtümer, die eine Linie bilden sollen.',
        '490',
        'Wikipedia: Symi | https://en.wikipedia.org/wiki/Symi',
      ),
      KartenVerbindung(
        'Stella-Maris-Kloster auf dem Karmel',
        'Symi und der Karmel bilden in Büchern über die Michaelslinie die letzten Stationen im Osten.',
        '1969',
        'Wikipedia: Stella Maris Monastery | https://en.wikipedia.org/wiki/Stella_Maris_Monastery',
      ),
    ],
    zeitleiste: [
      'um 1700: Heutige Kirche',
      '1783: Glockenturm',
    ],
  ),
  EnergieLocationDetail(
    name: 'Stella-Maris-Kloster auf dem Karmel',
    description: 'Kloster der Karmeliten über Haifa, Ende der Michaelslinie',
    detailedInfo:
        'Der Berg Karmel ist in der Bibel der Ort, an dem der Prophet Elija gegen die Priester des Baal antrat. Unter der Kirche liegt eine Grotte, in der er gelebt haben soll. Hier entstand im 12. Jahrhundert der Orden der Karmeliten.\n\nIn der Vorstellung einer Michaelslinie ist der Karmel ihr Ende im Osten. Juden, Christen, Muslime und Drusen verehren Elija gleichermaßen. Gleich daneben liegt der Garten der Bahai, die ihren Sitz in Haifa haben.',
    position: const LatLng(32.8267, 34.9703),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Karmel',
      'Elija',
      'Karmeliten',
      'Haifa',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/97599_stella_maris_monastery_PikiWiki_Israel.jpg/960px-97599_stella_maris_monastery_PikiWiki_Israel.jpg'
    ],
    sources: const [
      'Wikipedia: Stella Maris Monastery | https://en.wikipedia.org/wiki/Stella_Maris_Monastery',
      'Custodia Terrae Sanctae: Stella Maris | https://www.custodia.org/',
    ],
    jahr: 1836,
    verbindungen: [
      KartenVerbindung(
        'Kloster Panormitis auf Symi',
        'Symi und der Karmel bilden in Büchern über die Michaelslinie die letzten Stationen im Osten.',
        '1969',
        'Wikipedia: Stella Maris Monastery | https://en.wikipedia.org/wiki/Stella_Maris_Monastery',
      ),
    ],
    zeitleiste: [
      'um 1200: Gründung des Ordens',
      '1836: Heutige Kirche geweiht',
    ],
  ),
  EnergieLocationDetail(
    name: 'Rollright Stones',
    description: 'Steinkreis der Königsmänner in Oxfordshire',
    detailedInfo:
        'Die „King’s Men“ sind ein Kreis aus rund 70 verwitterten Steinen. Die Sage erzählt, eine Hexe habe einen König und sein Heer zu Stein verwandelt. Niemand könne die Steine zweimal gleich zählen.\n\nIn den 1970er-Jahren maß das Dragon Project hier Strahlung und Ultraschall, um Kräfte in Steinkreisen nachzuweisen. Paul Devereux, der das Projekt leitete, fand einige Auffälligkeiten, aber keinen klaren Beweis. Heute treffen sich hier Wünschelrutengänger und Menschen zu den Sonnenwenden.',
    position: const LatLng(51.9755, -1.5708),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Steinkreis',
      'Oxfordshire',
      'Dowsing',
      'Sage',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/3/39/Rollright_Stones_%28part%29%2C_Oxfordshire_-_geograph.org.uk_-_605694.jpg'
    ],
    sources: const [
      'Wikipedia: Rollright Stones | https://de.wikipedia.org/wiki/Rollright_Stones',
      'The Rollright Stones Trust | https://www.rollrightstones.co.uk/',
    ],
    jahr: -2500,
    verbindungen: [
      KartenVerbindung(
        'Avebury',
        'Das Dragon Project untersuchte Rollright, später auch andere Steinkreise wie Avebury.',
        '1977',
        'Wikipedia: Rollright Stones | https://de.wikipedia.org/wiki/Rollright_Stones',
      ),
    ],
    zeitleiste: [
      'um 2500 v. Chr.: Bau des Kreises',
      '1977: Beginn des Dragon Project',
    ],
  ),
  EnergieLocationDetail(
    name: 'Steine von Callanish',
    description:
        'Steinkreuz auf der Insel Lewis mit Blick auf den Mondstillstand',
    detailedInfo:
        'Auf der Insel Lewis stehen 13 Steine in einem Kreis, von dem Reihen in vier Richtungen ausgehen, so dass ein Kreuz entsteht. In der Mitte liegt ein Grab. Gebaut wurde die Anlage vor etwa 5.000 Jahren.\n\nAlle 18,6 Jahre steht der Mond so tief, dass er von Callanish aus gesehen über den Hügeln im Süden entlangzurollen scheint. Forscher wie Alexander Thom deuteten die Anlage deshalb als Mondobservatorium. Ob die Erbauer das so planten, ist nicht sicher. Viele erleben den Ort bei diesem Schauspiel als besonders kraftvoll.',
    position: const LatLng(58.1975, -6.7451),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Callanish',
      'Hebriden',
      'Mond',
      'Steinkreis',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/7/7f/Calanais_Stones_-_geograph.org.uk_-_1236575.jpg'
    ],
    videoUrls: const ['S6_ngfjqXhc'],
    sources: const [
      'Wikipedia: Callanish Stones | https://en.wikipedia.org/wiki/Callanish_Stones',
      'Historic Environment Scotland: Calanais Standing Stones | https://www.historicenvironment.scot/visit-a-place/places/calanais-standing-stones/',
    ],
    jahr: -2900,
    verbindungen: [
      KartenVerbindung(
        'Stonehenge',
        'Callanish und Stonehenge werden beide als Himmelsbeobachtung gedeutet, Callanish eher für den Mond.',
        '1967',
        'Wikipedia: Callanish Stones | https://en.wikipedia.org/wiki/Callanish_Stones',
      ),
      KartenVerbindung(
        'Castlerigg',
        'Castlerigg und Callanish gehören zu den frühesten Steinkreisen im Norden Großbritanniens.',
        '3000 v. Chr.',
        'Wikipedia: Steinkreis von Castlerigg | https://de.wikipedia.org/wiki/Steinkreis_von_Castlerigg',
      ),
    ],
    zeitleiste: [
      'um 2900 v. Chr.: Bau',
      '1857: Torf wird weggeräumt, die Steine kommen ganz zum Vorschein',
      '2025: Großer Mondstillstand',
    ],
  ),
  EnergieLocationDetail(
    name: 'Castlerigg',
    description: 'Steinkreis im Lake District, umgeben von Bergen',
    detailedInfo:
        'Castlerigg ist einer der ältesten Steinkreise Großbritanniens. Die 38 Steine stehen auf einer Anhöhe, ringsum Berge. Wer hier steht, hat das Gefühl, in einem natürlichen Kreis aus Gipfeln zu sein.\n\nDer Dichter John Keats schrieb 1818 von einem „trüben Kreis aus Druidensteinen“. Manche Forscher sehen Ausrichtungen auf Sonnenaufgänge über bestimmten Bergen. Für Wanderer ist der Kreis am frühen Morgen ein stiller Ort.',
    position: const LatLng(54.6025, -3.0969),
    category: EnergieCategory.leyLines,
    keywords: const [
      'Steinkreis',
      'Lake District',
      'Berge',
      'Sonnenaufgang',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/5/55/CastleriggStoneCircle%28SimonLedingham%29Jul2005.jpg'
    ],
    sources: const [
      'Wikipedia: Steinkreis von Castlerigg | https://de.wikipedia.org/wiki/Steinkreis_von_Castlerigg',
      'English Heritage: Castlerigg Stone Circle | https://www.english-heritage.org.uk/visit/places/castlerigg-stone-circle/',
    ],
    jahr: -3200,
    verbindungen: [
      KartenVerbindung(
        'Steine von Callanish',
        'Castlerigg und Callanish gehören zu den frühesten Steinkreisen im Norden Großbritanniens.',
        '3000 v. Chr.',
        'Wikipedia: Steinkreis von Castlerigg | https://de.wikipedia.org/wiki/Steinkreis_von_Castlerigg',
      ),
    ],
    zeitleiste: [
      'um 3200 v. Chr.: Bau',
      '1818: Besuch von John Keats',
    ],
  ),
  EnergieLocationDetail(
    name: 'Santiago de Compostela',
    description: 'Ziel des Jakobswegs mit dem Grab des Apostels',
    detailedInfo:
        'Um 830 soll ein Einsiedler hier durch ein Licht das Grab des Apostels Jakobus gefunden haben. Seitdem pilgern Menschen aus ganz Europa nach Santiago, heute über 400.000 im Jahr. In der Kathedrale schwingt bei großen Messen das Botafumeiro, ein riesiges Weihrauchfass.\n\nViele gehen den Weg nicht aus Glauben, sondern um zu sich zu kommen. Wochenlanges Gehen, einfache Herbergen und Gespräche mit Fremden verändern etwas. Der Jakobsweg ist seit 1993 Welterbe der UNESCO.',
    position: const LatLng(42.8833, -8.5333),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Jakobsweg',
      'Pilgern',
      'Kathedrale',
      'Apostel Jakobus',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/12/Collage_de_Santiago_de_Compostela.jpg/960px-Collage_de_Santiago_de_Compostela.jpg'
    ],
    videoUrls: const ['3ZGOE3P0kvQ'],
    sources: const [
      'Wikipedia: Santiago de Compostela | https://de.wikipedia.org/wiki/Santiago_de_Compostela',
      'UNESCO: Santiago de Compostela (Old Town) | https://whc.unesco.org/en/list/347',
    ],
    jahr: 830,
    verbindungen: [
      KartenVerbindung(
        'Kathedrale von Chartres',
        'Chartres lag an einem der großen Pilgerwege nach Santiago.',
        '1194',
        'Wikipedia: Santiago de Compostela | https://de.wikipedia.org/wiki/Santiago_de_Compostela',
      ),
    ],
    zeitleiste: [
      'um 830: Fund des Grabes',
      '1075: Baubeginn der Kathedrale',
      '1987: Erste europäische Kulturroute',
      '1993: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Rila-Kloster',
    description: 'Kloster im Rila-Gebirge, gegründet von einem Einsiedler',
    detailedInfo:
        'Im 10. Jahrhundert zog sich der Mönch Iwan von Rila in eine Höhle in den Bergen zurück. Um ihn sammelten sich Schüler, daraus entstand das größte Kloster Bulgariens. Die bunten Fresken im Hof zeigen Himmel und Hölle, Heilige und Bauern.\n\nIn den Jahrhunderten der osmanischen Herrschaft bewahrte das Kloster Sprache und Glauben der Bulgaren. Heute ist es Welterbe. Viele Besucher wandern zur Höhle des Iwan, wo man durch einen engen Felsspalt kriecht. Wer hindurchkommt, sei ohne Sünde, sagt man.',
    position: const LatLng(42.1333, 23.3403),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Kloster',
      'Bulgarien',
      'Einsiedler',
      'Fresken',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Rila_Monastery%2C_August_2013.jpg/960px-Rila_Monastery%2C_August_2013.jpg'
    ],
    sources: const [
      'Wikipedia: Kloster Rila | https://de.wikipedia.org/wiki/Kloster_Rila',
      'UNESCO: Rila Monastery | https://whc.unesco.org/en/list/216',
    ],
    jahr: 927,
    verbindungen: [
      KartenVerbindung(
        'Berg Athos',
        'Rila und Athos sind große Orte des orthodoxen Mönchtums, Rila hatte lange Verbindungen zu Athos.',
        '1983',
        'Wikipedia: Kloster Rila | https://de.wikipedia.org/wiki/Kloster_Rila',
      ),
    ],
    zeitleiste: [
      '927: Gründung durch Iwan von Rila',
      '1833: Großer Brand und Wiederaufbau',
      '1983: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Meteora',
    description: 'Klöster auf Felssäulen in Thessalien',
    detailedInfo:
        'Auf riesigen Säulen aus Sandstein sitzen Klöster, als schwebten sie in der Luft. Im 14. Jahrhundert suchten Mönche hier Schutz und Stille. Lange erreichte man sie nur über Strickleitern oder in Netzen, die mit Seilen hochgezogen wurden.\n\nVon einst 24 Klöstern sind sechs bewohnt. Die Felsen entstanden aus Ablagerungen eines Flussdeltas, die Wind und Wasser über Millionen Jahre formten. Meteora heißt „in der Luft schwebend“. Viele Besucher kommen zum Sonnenuntergang, wenn sich die Felsen rot färben.',
    position: const LatLng(39.7125, 21.6267),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Meteora',
      'Klöster',
      'Felsen',
      'Orthodox',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Meteora_with_view_over_Kastraki.jpg/960px-Meteora_with_view_over_Kastraki.jpg'
    ],
    videoUrls: const ['gzvmagM9-ME'],
    sources: const [
      'Wikipedia: Meteora | https://de.wikipedia.org/wiki/Meteora',
      'UNESCO: Meteora | https://whc.unesco.org/en/list/455',
    ],
    jahr: 1344,
    verbindungen: [
      KartenVerbindung(
        'Berg Athos',
        'Die Mönche von Meteora folgen derselben Lebensweise wie die Mönche auf dem Athos.',
        '1344',
        'Wikipedia: Meteora | https://de.wikipedia.org/wiki/Meteora',
      ),
    ],
    zeitleiste: [
      '1344: Gründung des Großen Meteoron',
      '1920er-Jahre: Treppen in den Fels',
      '1988: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Fátima',
    videoUrls: [
      'WnTEDg8UYUA',
    ],
    description: 'Marienwallfahrt seit den Erscheinungen von 1917',
    detailedInfo:
        'Drei Hirtenkinder sagten 1917, ihnen sei sechsmal eine leuchtende Frau erschienen. Am 13. Oktober versammelten sich rund 50.000 Menschen. Viele berichteten, die Sonne habe getanzt und sei auf die Erde zugestürzt, das „Sonnenwunder“.\n\nDie katholische Kirche erkannte die Erscheinungen 1930 an. Fachleute erklären das Sonnenwunder mit Wirkungen auf das Auge beim Blick in die Sonne, Zeugen blieben bei ihrer Schilderung. Heute kommen jedes Jahr Millionen Pilger, viele rutschen auf Knien über den Platz.',
    position: const LatLng(39.6321, -8.6718),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Fátima',
      'Marienerscheinung',
      'Sonnenwunder',
      'Wallfahrt',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f9/Sanctuary_of_Fatima.jpg/960px-Sanctuary_of_Fatima.jpg'
    ],
    sources: const [
      'Wikipedia: Sanctuary of Fátima | https://en.wikipedia.org/wiki/Sanctuary_of_F%C3%A1tima',
      'Heiligtum Fátima | https://www.fatima.pt/de',
    ],
    jahr: 1917,
    verbindungen: [
      KartenVerbindung(
        'Lourdes',
        'Lourdes und Fátima sind die bekanntesten Orte von Marienerscheinungen in Europa.',
        '1930',
        'Wikipedia: Sanctuary of Fátima | https://en.wikipedia.org/wiki/Sanctuary_of_F%C3%A1tima',
      ),
      KartenVerbindung(
        'Jasna Góra in Tschenstochau',
        'Beide Orte gehören zu den großen Marienwallfahrten Europas.',
        '1917',
        'Wikipedia: Jasna Góra | https://de.wikipedia.org/wiki/Jasna_G%C3%B3ra',
      ),
    ],
    zeitleiste: [
      '1917: Erscheinungen und Sonnenwunder',
      '1930: Anerkennung durch die Kirche',
      '2017: Heiligsprechung von zwei der Kinder',
    ],
  ),
  EnergieLocationDetail(
    name: 'Jasna Góra in Tschenstochau',
    videoUrls: [
      'lrPGknOeghs',
    ],
    description: 'Kloster mit dem Bild der Schwarzen Madonna',
    detailedInfo:
        'Das Kloster der Pauliner bewahrt eine Ikone der Maria mit dunklem Gesicht und zwei Narben auf der Wange. Räuber sollen sie 1430 mit dem Schwert verletzt haben. Für viele Polen ist sie die Königin ihres Landes.\n\n1655 hielt das Kloster einer schwedischen Belagerung stand, was als Wunder galt. In der kommunistischen Zeit war Jasna Góra ein Ort des stillen Widerstands. Jedes Jahr pilgern Hunderttausende zu Fuß aus ganz Polen hierher, manche zwei Wochen lang.',
    position: const LatLng(50.8125, 19.0972),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Schwarze Madonna',
      'Polen',
      'Pauliner',
      'Wallfahrt',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f6/Jasna_G%C3%B3ra_-_widok_do_NE.jpg/960px-Jasna_G%C3%B3ra_-_widok_do_NE.jpg'
    ],
    sources: const [
      'Wikipedia: Jasna Góra | https://de.wikipedia.org/wiki/Jasna_G%C3%B3ra',
      'Jasna Góra, eigene Seite | https://jasnagora.pl/',
    ],
    jahr: 1382,
    verbindungen: [
      KartenVerbindung(
        'Fátima',
        'Beide Orte gehören zu den großen Marienwallfahrten Europas.',
        '1917',
        'Wikipedia: Jasna Góra | https://de.wikipedia.org/wiki/Jasna_G%C3%B3ra',
      ),
      KartenVerbindung(
        'Montserrat',
        'Montserrat und Tschenstochau verehren eine Schwarze Madonna.',
        '1382',
        'Wikipedia: Montserrat (Berg) | https://de.wikipedia.org/wiki/Montserrat_(Berg)',
      ),
      KartenVerbindung(
        'Altötting',
        'Altötting und Tschenstochau sind beide Wallfahrten zu einer Schwarzen Madonna.',
        '1489',
        'Wikipedia: Altötting | https://de.wikipedia.org/wiki/Alt%C3%B6tting',
      ),
    ],
    zeitleiste: [
      '1382: Gründung des Klosters',
      '1430: Überfall auf das Bild',
      '1655: Belagerung durch die Schweden',
    ],
  ),
  EnergieLocationDetail(
    name: 'Sarnath',
    description: 'Hier hielt Buddha seine erste Lehrrede',
    detailedInfo:
        'Nach seinem Erwachen in Bodhgaya ging Siddhartha Gautama in den Hirschpark von Sarnath. Hier sprach er zu fünf früheren Gefährten über die vier edlen Wahrheiten. Buddhisten nennen das „das Rad der Lehre in Bewegung setzen“.\n\nKaiser Ashoka ließ im 3. Jahrhundert v. Chr. eine Säule mit vier Löwen errichten, heute das Wappen Indiens. Die große Dhamekh-Stupa markiert den Ort der Rede. Mönche aus vielen Ländern beten hier, abends hört man die Gesänge aus den Klöstern.',
    position: const LatLng(25.3811, 83.0214),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Buddha',
      'Lehrrede',
      'Hirschpark',
      'Buddhismus',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/7/78/Sarnath1.jpg'
    ],
    videoUrls: const ['t1UmtBd9TCI'],
    sources: const [
      'Wikipedia: Sarnath | https://de.wikipedia.org/wiki/Sarnath',
      'Archaeological Survey of India: Sarnath | https://asi.nic.in/',
    ],
    jahr: -528,
    verbindungen: [
      KartenVerbindung(
        'Bodhgaya',
        'In Bodhgaya erwachte Buddha, in Sarnath lehrte er zum ersten Mal.',
        '528 v. Chr.',
        'Wikipedia: Sarnath | https://de.wikipedia.org/wiki/Sarnath',
      ),
    ],
    zeitleiste: [
      'um 528 v. Chr.: Erste Lehrrede',
      'um 250 v. Chr.: Säule des Ashoka',
      '1835: Grabungen beginnen',
    ],
  ),
  EnergieLocationDetail(
    name: 'Arunachala',
    description: 'Heiliger Berg in Tiruvannamalai, Ort des Ramana Maharshi',
    detailedInfo:
        'Arunachala gilt den Hindus als Shiva selbst in Gestalt eines Berges. Bei Vollmond gehen Hunderttausende barfuß die 14 Kilometer um ihn herum. Am Fuß steht einer der größten Tempel Indiens.\n\n1896 kam der junge Ramana Maharshi hierher und blieb bis zu seinem Tod 1950. Er lehrte vor allem eine Frage: „Wer bin ich?“ Viele Suchende aus dem Westen kamen zu ihm, darunter Paul Brunton, der ihn in Europa bekannt machte. Sein Ashram steht allen offen.',
    position: const LatLng(12.2403, 79.0576),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Arunachala',
      'Ramana Maharshi',
      'Shiva',
      'Selbsterforschung',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/3/37/Arunachala.JPG'
    ],
    videoUrls: const ['HoW7Je6Liwg'],
    sources: const [
      'Wikipedia: Arunachala | https://de.wikipedia.org/wiki/Arunachala',
      'Sri Ramanasramam | https://www.sriramanamaharshi.org/',
    ],
    jahr: 1896,
    verbindungen: [
      KartenVerbindung(
        'Kailash',
        'Kailash und Arunachala werden beide als Wohnsitz oder Gestalt Shivas umrundet.',
        '1896',
        'Wikipedia: Arunachala | https://de.wikipedia.org/wiki/Arunachala',
      ),
    ],
    zeitleiste: [
      '1896: Ankunft von Ramana Maharshi',
      '1934: Buch von Paul Brunton',
      '1950: Tod von Ramana',
    ],
  ),
  EnergieLocationDetail(
    name: 'Shwedagon-Pagode',
    videoUrls: [
      'WK0OIVpY7RU',
    ],
    description: 'Goldene Pagode in Rangun mit Reliquien Buddhas',
    detailedInfo:
        'Die Shwedagon ist fast 100 Meter hoch und mit Tonnen Gold bedeckt. An der Spitze sitzen Tausende Diamanten. Nach der Überlieferung liegen darin acht Haare Buddhas. Historiker setzen den Bau zwischen das 6. und 10. Jahrhundert.\n\nGläubige gehen im Uhrzeigersinn um die Pagode und gießen Wasser über die Figur ihres Wochentags. 1988 und 2007 sammelten sich hier Mönche und Menschen zu Protesten gegen die Militärregierung. Für Myanmar ist die Pagode Herz und Zeichen zugleich.',
    position: const LatLng(16.7983, 96.1494),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Pagode',
      'Myanmar',
      'Gold',
      'Buddhismus',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/9/95/Burma_Rangun_Shwedagon_Pagode_200302160384.JPG'
    ],
    sources: const [
      'Wikipedia: Shwedagon | https://de.wikipedia.org/wiki/Shwedagon',
      'Wikipedia: Shwedagon-Pagode | https://de.wikipedia.org/wiki/Shwedagon-Pagode',
    ],
    jahr: 600,
    verbindungen: [
      KartenVerbindung(
        'Borobudur',
        'Shwedagon und Borobudur gehören zu den größten buddhistischen Bauten Südostasiens.',
        '800',
        'Wikipedia: Shwedagon | https://de.wikipedia.org/wiki/Shwedagon',
      ),
      KartenVerbindung(
        'Goldener Fels von Kyaiktiyo',
        'Beide Orte gehören zu den drei heiligsten Stätten Myanmars.',
        '600',
        'Wikipedia: Goldener Fels | https://de.wikipedia.org/wiki/Goldener_Fels',
      ),
      KartenVerbindung(
        'Bagan',
        'Bagan und die Shwedagon sind die Herzen des Buddhismus in Myanmar.',
        '1044',
        'Wikipedia: Bagan | https://de.wikipedia.org/wiki/Bagan',
      ),
    ],
    zeitleiste: [
      '6. bis 10. Jahrhundert: Bau',
      '1768: Erdbeben und Neubau der Spitze',
      '2007: Proteste der Mönche',
    ],
  ),
  EnergieLocationDetail(
    name: 'Goldener Fels von Kyaiktiyo',
    description: 'Vergoldeter Fels am Rand eines Abgrunds',
    detailedInfo:
        'Auf einem Berg in Myanmar liegt ein großer Felsblock auf der Kante eines Felsens. Er ist mit Blattgold bedeckt, oben steht eine kleine Pagode. Nach der Überlieferung hält ihn ein Haar Buddhas im Gleichgewicht.\n\nGeologen sehen einen Block aus Granit, der auf einer kleinen Auflage ruht und durch Verwitterung so geformt wurde. Er bewegt sich nicht. Pilger kleben Blättchen aus Gold auf den Stein, Frauen dürfen ihn nach alter Regel nicht berühren. Besonders voll ist es in der Nacht zum Vollmond.',
    position: const LatLng(17.4815, 97.0982),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Goldener Felsen',
      'Myanmar',
      'Pilger',
      'Haar Buddhas',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6e/Myanmar_Kyaiktiyo_Golden_Rock_Pilgrim_Season.jpg/960px-Myanmar_Kyaiktiyo_Golden_Rock_Pilgrim_Season.jpg'
    ],
    sources: const [
      'Wikipedia: Goldener Fels | https://de.wikipedia.org/wiki/Goldener_Fels',
      'Wikipedia: Goldener Felsen | https://de.wikipedia.org/wiki/Goldener_Felsen',
    ],
    jahr: 574,
    verbindungen: [
      KartenVerbindung(
        'Shwedagon-Pagode',
        'Beide Orte gehören zu den drei heiligsten Stätten Myanmars.',
        '600',
        'Wikipedia: Goldener Fels | https://de.wikipedia.org/wiki/Goldener_Fels',
      ),
    ],
    zeitleiste: [
      '574 v. Chr.: Ankunft des Haares nach der Überlieferung',
      '1990er-Jahre: Straße für Pilger gebaut',
    ],
  ),
  EnergieLocationDetail(
    name: 'Ise-Schrein',
    description: 'Höchster Schrein des Shintō, alle 20 Jahre neu gebaut',
    detailedInfo:
        'Im Ise-Schrein wird Amaterasu verehrt, die Göttin der Sonne. Alle 20 Jahre bauen Zimmerleute die Schreine neben dem alten Platz genau gleich wieder auf, aus frischem Zypressenholz. Zuletzt geschah das 2013 zum 62. Mal.\n\nSo bleibt das Wissen der Handwerker lebendig, und das Heiligtum ist immer neu und immer alt zugleich. Den innersten Bereich dürfen nur Priester und die kaiserliche Familie betreten. Der Weg durch den alten Wald zum Schrein gilt vielen als Ort tiefer Ruhe.',
    position: const LatLng(34.455, 136.7259),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Shintō',
      'Amaterasu',
      'Japan',
      'Erneuerung',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2b/Ise_Grand_Shrine%2C_Mie_Prefecture%3B_November_2016_%2801%29.jpg/960px-Ise_Grand_Shrine%2C_Mie_Prefecture%3B_November_2016_%2801%29.jpg'
    ],
    sources: const [
      'Wikipedia: Ise-jingū | https://de.wikipedia.org/wiki/Ise-jing%C5%AB',
      'Ise Jingu, eigene Seite | https://www.isejingu.or.jp/en/',
    ],
    jahr: -4,
    verbindungen: [
      KartenVerbindung(
        'Fushimi Inari-Taisha',
        'Ise und Fushimi Inari gehören zu den wichtigsten Schreinen des Shintō.',
        '711',
        'Wikipedia: Ise-jingū | https://de.wikipedia.org/wiki/Ise-jing%C5%AB',
      ),
    ],
    zeitleiste: [
      '4 v. Chr.: Gründung nach der Überlieferung',
      '690: Erste Erneuerung',
      '2013: 62. Erneuerung',
    ],
  ),
  EnergieLocationDetail(
    name: 'Fushimi Inari-Taisha',
    description: 'Tausende rote Tore auf dem Berg Inari in Kyoto',
    detailedInfo:
        'Über den Berg Inari ziehen sich Wege, gesäumt von rund 10.000 roten Toren. Jedes wurde von einer Firma oder Familie gestiftet, ihr Name steht auf der Rückseite. Inari ist der Gott des Reises und des Wohlstands, Füchse sind seine Boten.\n\nDer Weg bis zum Gipfel dauert zwei bis drei Stunden. Je höher man steigt, desto ruhiger wird es. Viele Besucher erleben das Gehen durch die Tore wie ein langsames Durchschreiten von Schwellen.',
    position: const LatLng(34.9672, 135.7732),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Torii',
      'Kyoto',
      'Fuchs',
      'Shintō',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/KyotoFushimiInariLarge.jpg/960px-KyotoFushimiInariLarge.jpg'
    ],
    videoUrls: const ['fnxwLMaZ34I'],
    sources: const [
      'Wikipedia: Fushimi Inari-Taisha | https://de.wikipedia.org/wiki/Fushimi_Inari-Taisha',
      'Fushimi Inari-Taisha, eigene Seite | https://inari.jp/en/',
    ],
    jahr: 711,
    verbindungen: [
      KartenVerbindung(
        'Ise-Schrein',
        'Beide Schreine sind Ziele großer Pilgerfahrten im Shintō.',
        '711',
        'Wikipedia: Fushimi Inari-Taisha | https://de.wikipedia.org/wiki/Fushimi_Inari-Taisha',
      ),
      KartenVerbindung(
        'Kōya-san',
        'Kūkai soll auch dem Schrein von Inari besonders verbunden gewesen sein.',
        '823',
        'Wikipedia: Kōya-san | https://de.wikipedia.org/wiki/K%C5%8Dya-san',
      ),
    ],
    zeitleiste: [
      '711: Gründung',
      '1499: Heutige Haupthalle',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kōya-san',
    description: 'Klosterstadt des Shingon-Buddhismus in den Bergen',
    detailedInfo:
        'Der Mönch Kūkai gründete 816 auf einer Hochebene eine Stadt aus Klöstern. Heute gibt es über 100 Tempel, in vielen kann man übernachten und morgens an der Meditation teilnehmen. Gegessen wird nach der Küche der Mönche, ohne Fleisch.\n\nDer Friedhof Okunoin ist der größte Japans, unter alten Zedern stehen über 200.000 Grabsteine. Nach dem Glauben der Shingon ist Kūkai nicht gestorben, sondern sitzt in tiefer Meditation in seinem Grab. Mönche bringen ihm zweimal täglich Essen.',
    position: const LatLng(34.2125, 135.5864),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Kūkai',
      'Shingon',
      'Tempel',
      'Meditation',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/eb/Kongobuji-Koyasan-Portal.JPG/960px-Kongobuji-Koyasan-Portal.JPG'
    ],
    sources: const [
      'Wikipedia: Kōya-san | https://de.wikipedia.org/wiki/K%C5%8Dya-san',
      'UNESCO: Sacred Sites and Pilgrimage Routes in the Kii Mountain Range | https://whc.unesco.org/en/list/1142',
    ],
    jahr: 816,
    verbindungen: [
      KartenVerbindung(
        'Fushimi Inari-Taisha',
        'Kūkai soll auch dem Schrein von Inari besonders verbunden gewesen sein.',
        '823',
        'Wikipedia: Kōya-san | https://de.wikipedia.org/wiki/K%C5%8Dya-san',
      ),
      KartenVerbindung(
        'Kloster Shaolin',
        'Shaolin und Kōya-san sind Klöster, in denen ostasiatische Wege der Meditation entstanden.',
        '816',
        'Wikipedia: Shaolin | https://de.wikipedia.org/wiki/Shaolin',
      ),
      KartenVerbindung(
        'Eihei-ji',
        'Eihei-ji und Kōya-san sind Hauptklöster zweier großer Schulen des japanischen Buddhismus.',
        '1244',
        'Wikipedia: Eihei-ji | https://de.wikipedia.org/wiki/Eihei-ji',
      ),
    ],
    zeitleiste: [
      '816: Gründung durch Kūkai',
      '835: Kūkai geht in Meditation',
      '2004: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Katharinenkloster am Sinai',
    description: 'Ältestes durchgehend bewohntes Kloster der Christenheit',
    detailedInfo:
        'Am Fuß des Berges, auf dem Moses die Zehn Gebote empfangen haben soll, ließ Kaiser Justinian um 550 ein Kloster bauen. Seitdem leben hier ununterbrochen Mönche. Im Hof wächst ein Busch, der als Nachfahre des brennenden Dornbuschs gilt.\n\nDie Bibliothek ist nach der vatikanischen eine der bedeutendsten der Welt, mit sehr alten Ikonen und Handschriften. Pilger steigen nachts die 3.750 Stufen auf den Gipfel, um den Sonnenaufgang zu sehen. Das Kloster steht auch unter dem Schutz von Muslimen, ein Brief Mohammeds soll das zusagen.',
    position: const LatLng(28.5558, 33.9756),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Sinai',
      'Moses',
      'brennender Dornbusch',
      'Kloster',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6b/Katharinenkloster_Sinai_BW_2.jpg/960px-Katharinenkloster_Sinai_BW_2.jpg'
    ],
    videoUrls: const ['Wxype_PzoBg'],
    sources: const [
      'Wikipedia: Katharinenkloster (Sinai) | https://de.wikipedia.org/wiki/Katharinenkloster_(Sinai)',
      'UNESCO: Saint Catherine Area | https://whc.unesco.org/en/list/954',
    ],
    jahr: 550,
    verbindungen: [
      KartenVerbindung(
        'Berg Athos',
        'Das Katharinenkloster und der Athos gehören zu den ältesten Zentren des orthodoxen Mönchtums.',
        '550',
        'Wikipedia: Katharinenkloster (Sinai) | https://de.wikipedia.org/wiki/Katharinenkloster_(Sinai)',
      ),
    ],
    zeitleiste: [
      'um 550: Bau unter Justinian',
      '1844: Teile des Codex Sinaiticus werden entdeckt',
      '2002: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Adam’s Peak',
    description: 'Berg mit Fußabdruck, heilig für vier Religionen',
    detailedInfo:
        'Auf dem Gipfel des Sri Pada liegt eine Vertiefung im Fels, die wie ein großer Fußabdruck aussieht. Buddhisten sehen darin den Fuß Buddhas, Hindus den Fuß Shivas, Muslime und Christen den Fuß Adams.\n\nIn der Pilgerzeit von Dezember bis Mai steigen Menschen in der Nacht über mehr als 5.000 Stufen hinauf, um bei Sonnenaufgang oben zu sein. Dann wirft der Berg einen dreieckigen Schatten über das Land. Vielen bedeutet dieser Moment, an dem sich alle Religionen einen Gipfel teilen, besonders viel.',
    position: const LatLng(6.8083, 80.5),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Sri Pada',
      'Fußabdruck',
      'Pilger',
      'Sri Lanka',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3b/Sri_Pada_04.jpg/960px-Sri_Pada_04.jpg'
    ],
    sources: const [
      'Wikipedia: Adam’s Peak | https://de.wikipedia.org/wiki/Adam%E2%80%99s_Peak',
      'Wikipedia: Adam’s Peak | https://de.wikipedia.org/wiki/Adam%E2%80%99s_Peak',
    ],
    jahr: 1100,
    verbindungen: [
      KartenVerbindung(
        'Bodhgaya',
        'Buddhisten pilgern zu den Orten Buddhas, in Sri Lanka gilt Adam’s Peak als einer davon.',
        '1100',
        'Wikipedia: Adam’s Peak | https://de.wikipedia.org/wiki/Adam%E2%80%99s_Peak',
      ),
    ],
    zeitleiste: [
      'um 1100: Königliche Pilgerfahrten bezeugt',
      '1344: Besuch von Ibn Battuta',
    ],
  ),
  EnergieLocationDetail(
    name: 'Montserrat',
    description: 'Kloster im gezackten Berg bei Barcelona',
    detailedInfo:
        'Der Berg Montserrat sieht aus wie eine Säge aus rosa Fels. Mitten in der Wand liegt ein Benediktinerkloster mit der „Moreneta“, einer Schwarzen Madonna aus dem 12. Jahrhundert. Täglich singt der Knabenchor Escolania, einer der ältesten Chöre Europas.\n\nWagner soll hier die Idee zur Gralsburg seines „Parsifal“ bekommen haben. Wanderwege führen zu Einsiedeleien hoch in den Felsen. Für viele Katalanen ist der Berg ein Ort, an dem Glaube und Heimat zusammengehören.',
    position: const LatLng(41.597, 1.8309),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Schwarze Madonna',
      'Kloster',
      'Katalonien',
      'Escolania',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/2/28/Montserrat2.jpeg'
    ],
    sources: const [
      'Wikipedia: Montserrat (Berg) | https://de.wikipedia.org/wiki/Montserrat_(Berg)',
      'Abadia de Montserrat | https://abadiamontserrat.net/',
    ],
    jahr: 1025,
    verbindungen: [
      KartenVerbindung(
        'Jasna Góra in Tschenstochau',
        'Montserrat und Tschenstochau verehren eine Schwarze Madonna.',
        '1382',
        'Wikipedia: Montserrat (Berg) | https://de.wikipedia.org/wiki/Montserrat_(Berg)',
      ),
    ],
    zeitleiste: [
      '1025: Gründung des Klosters',
      '1811: Zerstörung durch Napoleons Truppen',
      '1844: Wiederaufbau',
    ],
  ),
  EnergieLocationDetail(
    name: 'Iona',
    description: 'Insel des Columban, Wiege des Christentums in Schottland',
    detailedInfo:
        'Im Jahr 563 landete der irische Mönch Columban mit zwölf Gefährten auf der kleinen Insel. Von hier aus brachten sie das Christentum nach Schottland und Nordengland. Im Kloster entstand vermutlich das prächtige Book of Kells.\n\nWikinger überfielen die Insel mehrmals. Im 20. Jahrhundert baute die Iona Community die Abtei wieder auf, sie lädt Menschen jeden Glaubens zu Gebet und Arbeit ein. Viele schottische Könige liegen hier begraben. Der Ort gilt als „dünner Ort“, an dem Himmel und Erde nah sind.',
    position: const LatLng(56.33, -6.41),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Columban',
      'Hebriden',
      'Abtei',
      'Kelten',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/Iona_Abbey_-_July_2011.jpeg/960px-Iona_Abbey_-_July_2011.jpeg'
    ],
    sources: const [
      'Wikipedia: Iona | https://de.wikipedia.org/wiki/Iona',
      'Historic Environment Scotland: Iona Abbey | https://www.historicenvironment.scot/visit-a-place/places/iona-abbey-and-nunnery/',
    ],
    jahr: 563,
    verbindungen: [
      KartenVerbindung(
        'Skellig Michael',
        'Iona und Skellig Michael sind Inseln der irischen Mönche des frühen Mittelalters.',
        '600',
        'Wikipedia: Iona | https://de.wikipedia.org/wiki/Iona',
      ),
      KartenVerbindung(
        'Fingalshöhle',
        'Staffa liegt nur zehn Kilometer von Iona entfernt.',
        '1772',
        'Wikipedia: Fingalshöhle | https://de.wikipedia.org/wiki/Fingalsh%C3%B6hle',
      ),
      KartenVerbindung(
        'Taizé',
        'Taizé und die Iona Community laden junge Menschen zu Gebet und Arbeit ein.',
        '1938',
        'Wikipedia: Communauté de Taizé | https://de.wikipedia.org/wiki/Communaut%C3%A9_de_Taiz%C3%A9',
      ),
    ],
    zeitleiste: [
      '563: Ankunft Columbans',
      '795: Erster Überfall der Wikinger',
      '1938: Gründung der Iona Community',
    ],
  ),
  EnergieLocationDetail(
    name: 'Croagh Patrick',
    description: 'Heiliger Berg Irlands, Pilgerweg am letzten Sonntag im Juli',
    detailedInfo:
        'Der Heilige Patrick soll 441 vierzig Tage auf dem Gipfel gefastet und gebetet haben. Am „Reek Sunday“, dem letzten Sonntag im Juli, steigen bis zu 25.000 Menschen hinauf, manche barfuß. Oben steht eine kleine Kapelle.\n\nSchon vor dem Christentum war der Berg heilig. Zur Erntezeit feierten Kelten hier das Fest Lughnasa. Von oben sieht man die Clew Bay mit ihren vielen kleinen Inseln. Der Aufstieg über Geröll ist steil und dauert zwei Stunden.',
    position: const LatLng(53.7608, -9.6597),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Sankt Patrick',
      'Irland',
      'Pilgerberg',
      'Reek Sunday',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/Croagh_Patrick_Irland%4020160531_04.jpg/960px-Croagh_Patrick_Irland%4020160531_04.jpg'
    ],
    videoUrls: const ['bak9toPu8cA'],
    sources: const [
      'Wikipedia: Croagh Patrick | https://de.wikipedia.org/wiki/Croagh_Patrick',
      'Croagh Patrick, Besucherzentrum | https://www.croagh-patrick.com/',
    ],
    jahr: 441,
    verbindungen: [
      KartenVerbindung(
        'Skellig Michael',
        'Croagh Patrick und Skellig Michael sind Ziele irischer Pilger.',
        '441',
        'Wikipedia: Croagh Patrick | https://de.wikipedia.org/wiki/Croagh_Patrick',
      ),
    ],
    zeitleiste: [
      'vor 441: Keltisches Heiligtum',
      '441: Fasten des Patrick',
      '1905: Kapelle auf dem Gipfel',
    ],
  ),
  EnergieLocationDetail(
    name: 'Altötting',
    videoUrls: [
      'T6e7mSDXthM',
    ],
    description: 'Gnadenkapelle mit der Schwarzen Madonna, Herz Bayerns',
    detailedInfo:
        'Die achteckige Gnadenkapelle ist eines der ältesten Gotteshäuser Bayerns. 1489 soll ein ertrunkenes Kind nach dem Gebet seiner Mutter vor dem Marienbild wieder lebendig geworden sein. Seitdem kommen Pilger, heute rund eine Million im Jahr.\n\nDie Wände der Kapelle sind mit Tausenden Votivtafeln bedeckt, gemalten Dankesbildern für Rettung aus Not. In silbernen Urnen liegen die Herzen bayerischer Könige. Papst Benedikt XVI. stammte aus der Gegend und kam als Kind oft hierher.',
    position: const LatLng(48.2267, 12.6783),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Wallfahrt',
      'Bayern',
      'Gnadenkapelle',
      'Schwarze Madonna',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/360alt%C3%B6tting_Kopie.jpg/960px-360alt%C3%B6tting_Kopie.jpg'
    ],
    sources: const [
      'Wikipedia: Altötting | https://de.wikipedia.org/wiki/Alt%C3%B6tting',
      'Wallfahrt Altötting | https://www.altoetting.de/',
    ],
    jahr: 1489,
    verbindungen: [
      KartenVerbindung(
        'Jasna Góra in Tschenstochau',
        'Altötting und Tschenstochau sind beide Wallfahrten zu einer Schwarzen Madonna.',
        '1489',
        'Wikipedia: Altötting | https://de.wikipedia.org/wiki/Alt%C3%B6tting',
      ),
    ],
    zeitleiste: [
      'um 700: Bau der Kapelle',
      '1489: Erstes Wunder',
      '1980: Besuch von Johannes Paul II.',
    ],
  ),
  EnergieLocationDetail(
    name: 'Odilienberg',
    description: 'Kloster der Heiligen Odilie über dem Elsass, mit Heidenmauer',
    detailedInfo:
        'Auf dem Berg über dem Elsass gründete die Heilige Odilie um 690 ein Kloster. Sie wurde blind geboren und soll bei ihrer Taufe sehend geworden sein, deshalb kommen Menschen mit Augenleiden zu ihrer Quelle.\n\nUm den Gipfel zieht sich die „Heidenmauer“, über zehn Kilometer lang, aus Steinblöcken mit Klammern aus Holz. Wer sie baute, ist offen, Forscher setzen sie meist ins 7. Jahrhundert. In esoterischen Büchern gilt der Berg als Kraftort, an dem sich Linien kreuzen. Seit 1931 wird hier Tag und Nacht ununterbrochen gebetet.',
    position: const LatLng(48.4377, 7.4049),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Heidenmauer',
      'Elsass',
      'Odilie',
      'Kloster',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/25/Mont_Sainte_Odile.jpg/960px-Mont_Sainte_Odile.jpg'
    ],
    videoUrls: const ['Slfr0ORJhfk'],
    sources: const [
      'Wikipedia: Odilienberg | https://de.wikipedia.org/wiki/Odilienberg',
      'Mont Sainte-Odile | https://www.mont-sainte-odile.com/',
    ],
    jahr: 690,
    verbindungen: [
      KartenVerbindung(
        'Externsteine',
        'Externsteine und Odilienberg werden in Büchern über Kraftorte in Mitteleuropa oft zusammen genannt.',
        '1929',
        'Wikipedia: Odilienberg | https://de.wikipedia.org/wiki/Odilienberg',
      ),
    ],
    zeitleiste: [
      'um 690: Gründung durch Odilie',
      '1931: Beginn der ewigen Anbetung',
    ],
  ),
  EnergieLocationDetail(
    name: 'Emei Shan',
    description: 'Heiliger Berg des Buddhismus in Sichuan',
    detailedInfo:
        'Der Emei ist einer der vier heiligen Berge des chinesischen Buddhismus, geweiht dem Bodhisattva Samantabhadra. Seit dem 1. Jahrhundert entstanden hier Klöster, heute stehen noch rund 30. Eine goldene Figur auf dem Gipfel ist 48 Meter hoch.\n\nVom Gipfel sieht man oft auf ein Meer aus Wolken. Manchmal erscheint darin ein Regenbogenkreis mit dem eigenen Schatten in der Mitte, das „Buddhalicht“. Physiker nennen es eine Glorie. Pilger sahen darin früher eine Einladung ins Paradies, manche sprangen.',
    position: const LatLng(29.51, 103.3317),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Emei',
      'Samantabhadra',
      'Wolkenmeer',
      'Klöster',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/8/83/EmeiShanTop.jpg'
    ],
    sources: const [
      'Wikipedia: Emei Shan | https://de.wikipedia.org/wiki/Emei_Shan',
      'UNESCO: Mount Emei Scenic Area | https://whc.unesco.org/en/list/779',
    ],
    jahr: 100,
    verbindungen: [
      KartenVerbindung(
        'Kailash',
        'Emei und Kailash gehören zu den heiligen Bergen Asiens.',
        '1996',
        'Wikipedia: Emei Shan | https://de.wikipedia.org/wiki/Emei_Shan',
      ),
      KartenVerbindung(
        'Tai Shan',
        'Tai Shan und Emei Shan gehören zu den großen heiligen Bergen Chinas.',
        '1987',
        'Wikipedia: Tai Shan | https://de.wikipedia.org/wiki/Tai_Shan',
      ),
    ],
    zeitleiste: [
      '1. Jahrhundert: Erster Tempel',
      '1996: Welterbe',
      '2006: Goldene Figur auf dem Gipfel',
    ],
  ),
  EnergieLocationDetail(
    name: 'Tai Shan',
    description: 'Der östliche heilige Berg, Opferstätte der Kaiser',
    detailedInfo:
        'Seit über 3.000 Jahren gilt der Tai Shan als heiligster der fünf Berge Chinas. Kaiser stiegen hinauf, um dem Himmel zu opfern und ihre Herrschaft bestätigen zu lassen. Der erste Kaiser Qin Shihuangdi tat es 219 v. Chr.\n\nVom Fuß bis zum Gipfel führen über 6.000 Stufen, vorbei an Tempeln und Inschriften im Fels. Viele steigen in der Nacht, um den Sonnenaufgang über dem Osten zu sehen. Ein chinesisches Sprichwort sagt, wer den Tai Shan besteigt, lebt hundert Jahre.',
    position: const LatLng(36.2569, 117.1019),
    category: EnergieCategory.sacredSites,
    keywords: const [
      'Taishan',
      'Kaiser',
      'Daoismus',
      'Sonnenaufgang',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/50304-Taishan_%2849055660366%29.jpg/960px-50304-Taishan_%2849055660366%29.jpg'
    ],
    sources: const [
      'Wikipedia: Tai Shan | https://de.wikipedia.org/wiki/Tai_Shan',
      'UNESCO: Mount Taishan | https://whc.unesco.org/en/list/437',
    ],
    jahr: -219,
    verbindungen: [
      KartenVerbindung(
        'Emei Shan',
        'Tai Shan und Emei Shan gehören zu den großen heiligen Bergen Chinas.',
        '1987',
        'Wikipedia: Tai Shan | https://de.wikipedia.org/wiki/Tai_Shan',
      ),
      KartenVerbindung(
        'Himmelstempel in Peking',
        'Auf dem Tai Shan und im Himmelstempel opferten die Kaiser dem Himmel.',
        '1420',
        'Wikipedia: Himmelstempel | https://de.wikipedia.org/wiki/Himmelstempel',
      ),
    ],
    zeitleiste: [
      '219 v. Chr.: Opfer des ersten Kaisers',
      '1987: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Brocken',
    description: 'Höchster Berg des Harzes, Berg der Walpurgisnacht',
    detailedInfo:
        'In der Walpurgisnacht sollen auf dem Brocken die Hexen tanzen. Goethe ließ hier im „Faust“ die Walpurgisnacht spielen, er selbst stieg 1777 im Winter hinauf. Bis heute feiern Tausende in der Nacht zum 1. Mai im Harz.\n\nBei Nebel und tiefer Sonne sehen Wanderer manchmal ihren riesigen Schatten mit einem bunten Ring im Nebel, das „Brockengespenst“. Es ist eine Erscheinung des Lichts, nach diesem Berg benannt. Zu DDR-Zeiten war der Gipfel Sperrgebiet mit Abhöranlagen, seit 1989 ist er wieder frei.',
    position: const LatLng(51.7991, 10.6156),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Harz',
      'Walpurgisnacht',
      'Brockengespenst',
      'Goethe',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Brocken_vom_Torfhaus_neu.jpg/960px-Brocken_vom_Torfhaus_neu.jpg'
    ],
    sources: const [
      'Wikipedia: Brocken | https://de.wikipedia.org/wiki/Brocken',
      'Nationalpark Harz: Brocken | https://www.nationalpark-harz.de/',
    ],
    jahr: 1777,
    verbindungen: [
      KartenVerbindung(
        'Externsteine',
        'Brocken und Externsteine sind die bekanntesten alten Kraftorte Norddeutschlands.',
        '1777',
        'Wikipedia: Brocken | https://de.wikipedia.org/wiki/Brocken',
      ),
    ],
    zeitleiste: [
      '1777: Goethe auf dem Brocken',
      '1961: Sperrgebiet',
      '1989: Gipfel wieder frei',
    ],
  ),
  EnergieLocationDetail(
    name: 'Devils Tower',
    videoUrls: [
      'yT5xBewBuRU',
    ],
    description: 'Felsturm in Wyoming, heilig für viele Völker der Prärie',
    detailedInfo:
        'Der Turm aus Säulen von Phonolith ragt 265 Meter über das Land. Die Lakota nennen ihn Bärenhütte. Ihre Erzählung sagt, ein Bär habe Mädchen gejagt, der Felsen sei mit ihnen in den Himmel gewachsen und die Kratzspuren des Bären seien die Rillen.\n\n1906 wurde er das erste Nationaldenkmal der USA. Im Juni klettern viele Menschen hinauf, obwohl der Park bittet, das in diesem Monat aus Achtung vor den Zeremonien der Ureinwohner zu lassen. Im Film „Unheimliche Begegnung der dritten Art“ landet hier ein Raumschiff.',
    position: const LatLng(44.5906, -104.7156),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Bärenhütte',
      'Lakota',
      'Basaltsäulen',
      'Wyoming',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6a/Jeff_Fennell_-_Devils_Tower_%28by%29.jpg/960px-Jeff_Fennell_-_Devils_Tower_%28by%29.jpg'
    ],
    sources: const [
      'Wikipedia: Devils Tower National Monument | https://de.wikipedia.org/wiki/Devils_Tower_National_Monument',
      'National Park Service: Devils Tower | https://www.nps.gov/deto/',
    ],
    jahr: 1906,
    verbindungen: [
      KartenVerbindung(
        'Mount Shasta',
        'Devils Tower und Mount Shasta sind Berge, die Ureinwohner verehren und Esoteriker als Kraftorte sehen.',
        '1977',
        'Wikipedia: Devils Tower National Monument | https://de.wikipedia.org/wiki/Devils_Tower_National_Monument',
      ),
    ],
    zeitleiste: [
      '1906: Erstes Nationaldenkmal',
      '1977: Film von Steven Spielberg',
      '1995: Bitte um freiwilligen Kletterverzicht im Juni',
    ],
  ),
  EnergieLocationDetail(
    name: 'Haleakalā',
    description: 'Vulkan auf Maui, Haus der Sonne',
    detailedInfo:
        'Haleakalā heißt „Haus der Sonne“. Nach der Sage fing hier der Halbgott Māui die Sonne mit einem Seil, damit sie langsamer über den Himmel zieht und die Menschen mehr Licht haben. Der Krater ist so groß, dass Manhattan hineinpassen würde.\n\nZum Sonnenaufgang stehen Hunderte am Rand, über den Wolken, in über 3.000 Metern Höhe. Hawaiianer singen dort oft einen Gruß an die Sonne. Weil die Luft so klar ist, stehen auf dem Gipfel auch große Teleskope.',
    position: const LatLng(20.7133, -156.2575),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Maui',
      'Vulkan',
      'Sonnenaufgang',
      'Hawaii',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/Haleakal%C4%81_2017%289%29.jpg/960px-Haleakal%C4%81_2017%289%29.jpg'
    ],
    videoUrls: const ['yYDhq79j_TQ'],
    sources: const [
      'Wikipedia: Haleakalā | https://de.wikipedia.org/wiki/Haleakal%C4%81',
      'National Park Service: Haleakalā | https://www.nps.gov/hale/',
    ],
    jahr: 1916,
    verbindungen: [
      KartenVerbindung(
        'Kīlauea',
        'Kīlauea und Haleakalā sind die großen Vulkane Hawaiis mit eigener Überlieferung.',
        '1916',
        'Wikipedia: Haleakalā | https://de.wikipedia.org/wiki/Haleakal%C4%81',
      ),
    ],
    zeitleiste: [
      '1916: Teil eines Nationalparks',
      '1961: Eigener Nationalpark',
      '2020: Sonnenteleskop in Betrieb',
    ],
  ),
  EnergieLocationDetail(
    name: 'Isla del Sol',
    description: 'Sonneninsel im Titicacasee, Geburtsort der Sonne der Inka',
    detailedInfo:
        'Nach der Überlieferung der Inka stieg hier die Sonne aus dem See empor, und die ersten Inka, Manco Cápac und Mama Ocllo, wurden auf die Erde geschickt. Auf der Insel stehen Ruinen von Tempeln und eine Treppe mit einer Quelle, die ewige Jugend schenken soll.\n\nDer Titicacasee liegt auf 3.800 Metern Höhe. Es gibt keine Autos auf der Insel, die Wege führen über alte Terrassen. Taucher fanden 2000 im See Reste eines alten Tempels, gebaut lange vor den Inka.',
    position: const LatLng(-16.0206, -69.1764),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Titicacasee',
      'Inka',
      'Sonne',
      'Bolivien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Lago_Titicaca_y_Las_ruinas_chinkana.jpg/960px-Lago_Titicaca_y_Las_ruinas_chinkana.jpg'
    ],
    sources: const [
      'Wikipedia: Isla del Sol | https://de.wikipedia.org/wiki/Isla_del_Sol',
      'Wikipedia: Isla del Sol | https://de.wikipedia.org/wiki/Isla_del_Sol',
    ],
    jahr: 1450,
    verbindungen: [
      KartenVerbindung(
        'Machu Picchu',
        'Isla del Sol und Machu Picchu sind beide heilige Orte der Inka.',
        '1450',
        'Wikipedia: Isla del Sol | https://de.wikipedia.org/wiki/Isla_del_Sol',
      ),
    ],
    zeitleiste: [
      'um 1450: Inka-Tempel',
      '2000: Funde unter Wasser',
    ],
  ),
  EnergieLocationDetail(
    name: 'Roraima',
    description: 'Tafelberg im Regenwald, Vorbild für die vergessene Welt',
    detailedInfo:
        'Der Roraima ist ein Tafelberg mit senkrechten Wänden und einem flachen Gipfel aus schwarzem Fels. Auf ihm wachsen Pflanzen, die es nirgends sonst gibt. Arthur Conan Doyle schrieb nach Berichten darüber „Die vergessene Welt“ mit Dinosauriern auf einem solchen Berg.\n\nFür die Pemón ist der Berg der Stumpf eines riesigen Baumes, aus dem alle Früchte der Welt kamen. Wer hinaufsteigt, wandert durch Nebel und Felsen in seltsamen Formen. Der Gipfel ist rund zwei Milliarden Jahre alt.',
    position: const LatLng(5.1433, -60.7625),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Tepui',
      'Tafelberg',
      'Venezuela',
      'Pemón',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Abismo_com_fim.jpg/960px-Abismo_com_fim.jpg'
    ],
    sources: const [
      'Wikipedia: Mount Roraima | https://en.wikipedia.org/wiki/Mount_Roraima',
      'UNESCO: Canaima National Park | https://whc.unesco.org/en/list/701',
    ],
    jahr: 1884,
    verbindungen: [
      KartenVerbindung(
        'Uluru',
        'Roraima und Uluru gehören zu den ältesten Felsen der Erde, beide sind heilig für die Menschen ringsum.',
        '1884',
        'Wikipedia: Mount Roraima | https://en.wikipedia.org/wiki/Mount_Roraima',
      ),
    ],
    zeitleiste: [
      '1884: Erste Besteigung durch Europäer',
      '1912: Roman von Conan Doyle',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kata Tjuta',
    videoUrls: [
      'exyW4aRdqSk',
    ],
    description: 'Die vielen Köpfe neben dem Uluru',
    detailedInfo:
        'Kata Tjuta heißt „viele Köpfe“. 36 rote Kuppeln aus Konglomerat stehen nahe dem Uluru in der Wüste. Für die Anangu ist der Ort so heilig, dass vieles darüber nur eingeweihten Männern erzählt werden darf.\n\nDurch das „Tal der Winde“ führt ein Weg zwischen den Kuppeln. Bei Wind singen die Felsen manchmal. Der Ort gehört zum Welterbe Uluru-Kata Tjuta, das die Anangu seit 1985 wieder besitzen und gemeinsam mit dem Staat verwalten.',
    position: const LatLng(-25.2992, 130.7581),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Olgas',
      'Anangu',
      'Australien',
      'Tjukurpa',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Kata_Tju%E1%B9%AFa1.jpg/960px-Kata_Tju%E1%B9%AFa1.jpg'
    ],
    sources: const [
      'Wikipedia: Kata Tjuṯa | https://de.wikipedia.org/wiki/Kata_Tju%E1%B9%AFa',
      'Parks Australia: Uluru-Kata Tjuta National Park | https://parksaustralia.gov.au/uluru/',
    ],
    jahr: 1987,
    verbindungen: [
      KartenVerbindung(
        'Uluru',
        'Kata Tjuta liegt 30 Kilometer vom Uluru entfernt und gehört zum selben Welterbe.',
        '1987',
        'Wikipedia: Kata Tjuṯa | https://de.wikipedia.org/wiki/Kata_Tju%E1%B9%AFa',
      ),
    ],
    zeitleiste: [
      '1985: Rückgabe an die Anangu',
      '1987: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Blautopf',
    description: 'Tiefblaue Quelle in Blaubeuren',
    detailedInfo:
        'Der Blautopf ist eine Quelle, deren Wasser so blau leuchtet, dass man es für gefärbt halten könnte. Die Farbe entsteht, weil das sehr klare Wasser rotes Licht schluckt. Eduard Mörike erzählte die Geschichte der schönen Lau, einer Nixe, die hier wohnt und lachen lernen muss.\n\nUnter dem Topf beginnt ein riesiges Höhlensystem. Taucher erforschen es seit den 1980er-Jahren, 2010 fanden sie eine gewaltige Halle, den „Apokalypse-Dom“. Wer am Ufer steht, spürt die Ruhe des tiefen Wassers.',
    position: const LatLng(48.4161, 9.7839),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Quelle',
      'Schwäbische Alb',
      'Höhle',
      'Schöne Lau',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Blautopf_juni_2020.jpg/960px-Blautopf_juni_2020.jpg'
    ],
    videoUrls: const ['FF2kfmw9Zc0'],
    sources: const [
      'Wikipedia: Blautopf | https://de.wikipedia.org/wiki/Blautopf',
      'Stadt Blaubeuren: Blautopf | https://www.blaubeuren.de/',
    ],
    jahr: 1985,
    verbindungen: [
      KartenVerbindung(
        'Untersberg',
        'Blautopf und Untersberg sind Orte mit Höhlen und Sagen von Wesen im Inneren.',
        '1853',
        'Wikipedia: Blautopf | https://de.wikipedia.org/wiki/Blautopf',
      ),
    ],
    zeitleiste: [
      '1853: Mörikes Erzählung',
      '1985: Beginn der Höhlentauchgänge',
      '2010: Große Halle entdeckt',
    ],
  ),
  EnergieLocationDetail(
    name: 'Insel im Bleder See',
    videoUrls: [
      '2akshZ6gn34',
    ],
    description: 'Kircheninsel mit Wunschglocke in den Julischen Alpen',
    detailedInfo:
        'Mitten im See liegt die einzige natürliche Insel Sloweniens. Schon vor dem Christentum stand hier ein Heiligtum der Göttin Živa. Heute führt eine Treppe mit 99 Stufen zur Marienkirche. Bräutigame tragen ihre Braut hinauf, so will es der Brauch.\n\nIm Turm hängt eine Wunschglocke. Wer sie läutet, dessen Wunsch soll sich erfüllen. Hinüber kommt man mit den Holzbooten der Pletna-Fahrer, deren Recht seit Kaiserin Maria Theresia an einige Familien vererbt wird.',
    position: const LatLng(46.3644, 14.0947),
    category: EnergieCategory.kraftorte,
    keywords: const [
      'Bled',
      'Wunschglocke',
      'Insel',
      'Slowenien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Bled-Island-Castle-2021-Luka-Peternel.jpg/960px-Bled-Island-Castle-2021-Luka-Peternel.jpg'
    ],
    sources: const [
      'Wikipedia: Lake Bled | https://en.wikipedia.org/wiki/Lake_Bled',
      'Bled, Tourismus | https://www.bled.si/de/',
    ],
    jahr: 1465,
    verbindungen: [
      KartenVerbindung(
        'Untersberg',
        'Bled und Untersberg sind Orte der Alpen mit alten Sagen.',
        '1534',
        'Wikipedia: Lake Bled | https://en.wikipedia.org/wiki/Lake_Bled',
      ),
    ],
    zeitleiste: [
      'um 800: Altes Heiligtum',
      '1465: Kirche erwähnt',
      '1534: Wunschglocke',
    ],
  ),
  EnergieLocationDetail(
    name: 'Eisriesenwelt',
    description: 'Größte Eishöhle der Welt im Tennengebirge',
    detailedInfo:
        'Die Eisriesenwelt ist über 40 Kilometer lang, die ersten Kilometer sind mit Eis gefüllt. Im Winter strömt kalte Luft hinein und lässt Schmelzwasser zu Säulen, Vorhängen und Wasserfällen aus Eis gefrieren.\n\nDurch die Höhle geht man mit Karbidlampen, elektrisches Licht gibt es nicht. Die Einheimischen hielten den Eingang früher für den Weg zur Hölle und mieden ihn. Erst 1879 wagte sich Anton von Posselt hinein. Heute ist sie eine der meistbesuchten Höhlen Europas.',
    position: const LatLng(47.511, 13.1931),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Eishöhle',
      'Werfen',
      'Eis',
      'Salzburg',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Eisriesenwelt_Werfen_Austria_02.jpg/960px-Eisriesenwelt_Werfen_Austria_02.jpg'
    ],
    videoUrls: const ['MjiXSMzteAs'],
    sources: const [
      'Wikipedia: Eisriesenwelt | https://de.wikipedia.org/wiki/Eisriesenwelt',
      'Eisriesenwelt, eigene Seite | https://www.eisriesenwelt.at/',
    ],
    jahr: 1879,
    verbindungen: [
      KartenVerbindung(
        'Untersberg',
        'Eisriesenwelt und Untersberg liegen beide im Land Salzburg und haben große Eishöhlen.',
        '1879',
        'Wikipedia: Eisriesenwelt | https://de.wikipedia.org/wiki/Eisriesenwelt',
      ),
      KartenVerbindung(
        'Höhlen von Škocjan',
        'Škocjan und die Eisriesenwelt gehören zu den großen Schauhöhlen der Alpen.',
        '1986',
        'Wikipedia: Höhlen von Škocjan | https://de.wikipedia.org/wiki/H%C3%B6hlen_von_%C5%A0kocjan',
      ),
    ],
    zeitleiste: [
      '1879: Erste Erkundung',
      '1912: Erforschung durch Alexander von Mörk',
      '1920: Für Besucher geöffnet',
    ],
  ),
  EnergieLocationDetail(
    name: 'Höhlen von Škocjan',
    description: 'Unterirdische Schlucht mit tosendem Fluss',
    detailedInfo:
        'Der Fluss Reka verschwindet hier in den Karst und hat eine unterirdische Schlucht von über 140 Metern Tiefe gegraben. Besucher gehen auf einer Brücke hoch über dem tosenden Wasser. Es ist eine der größten unterirdischen Schluchten der Welt.\n\nIn der Steinzeit und der Bronzezeit opferten Menschen am Eingang Schmuck und Waffen. Vielleicht sahen sie in dem Loch, das einen Fluss verschluckt, einen Eingang zur Unterwelt. Seit 1986 sind die Höhlen Welterbe.',
    position: const LatLng(45.6622, 13.9883),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Karst',
      'Höhle',
      'Schlucht',
      'Slowenien',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/70/SkocjanskeJame_2013jpg.jpg/960px-SkocjanskeJame_2013jpg.jpg'
    ],
    videoUrls: const ['2tCC7HABCbo'],
    sources: const [
      'Wikipedia: Höhlen von Škocjan | https://de.wikipedia.org/wiki/H%C3%B6hlen_von_%C5%A0kocjan',
      'UNESCO: Škocjan Caves | https://whc.unesco.org/en/list/390',
    ],
    jahr: 1884,
    verbindungen: [
      KartenVerbindung(
        'Eisriesenwelt',
        'Škocjan und die Eisriesenwelt gehören zu den großen Schauhöhlen der Alpen.',
        '1986',
        'Wikipedia: Höhlen von Škocjan | https://de.wikipedia.org/wiki/H%C3%B6hlen_von_%C5%A0kocjan',
      ),
      KartenVerbindung(
        'Höhle von Postojna',
        'Postojna und Škocjan liegen im slowenischen Karst nur 30 Kilometer auseinander.',
        '1818',
        'Wikipedia: Höhlen von Postojna | https://de.wikipedia.org/wiki/H%C3%B6hlen_von_Postojna',
      ),
    ],
    zeitleiste: [
      'um 1000 v. Chr.: Opfergaben',
      '1884: Erste große Erforschung',
      '1986: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Glühwürmchenhöhle Waitomo',
    description: 'Sternenhimmel aus Glühwürmchen unter der Erde',
    detailedInfo:
        'In der Höhle gleitet man im Boot lautlos durch die Dunkelheit. An der Decke leuchten Tausende blaugrüne Punkte wie Sterne. Es sind Larven einer Mücke, die mit ihrem Licht Insekten in klebrige Fäden locken.\n\nDer Māori-Häuptling Tane Tinorau erkundete die Höhle 1887 mit dem Landvermesser Fred Mace. Heute gehört sie wieder zum Teil seinen Nachkommen. Wer spricht, lässt die Lichter erlöschen, deshalb ist es in der Höhle sehr still.',
    position: const LatLng(-38.2607, 175.1033),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Glühwürmchen',
      'Neuseeland',
      'Māori',
      'Höhle',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a1/Waitomo_Cave_Entrance_n.jpg/960px-Waitomo_Cave_Entrance_n.jpg'
    ],
    videoUrls: const ['MmTit3KI71A'],
    sources: const [
      'Wikipedia: Waitomo Caves | https://de.wikipedia.org/wiki/Waitomo_Caves',
      'Waitomo Glowworm Caves | https://www.waitomo.com/',
    ],
    jahr: 1887,
    verbindungen: [
      KartenVerbindung(
        'Aoraki',
        'Waitomo und Aoraki sind Orte Neuseelands, die den Māori heilig sind.',
        '1887',
        'Wikipedia: Waitomo Caves | https://de.wikipedia.org/wiki/Waitomo_Caves',
      ),
    ],
    zeitleiste: [
      '1887: Erkundung durch Tane Tinorau',
      '1889: Erste Besucher',
      '1989: Teile an die Familie zurückgegeben',
    ],
  ),
  EnergieLocationDetail(
    name: 'Jeita-Grotte',
    description: 'Tropfsteinhöhle mit unterirdischem Fluss bei Beirut',
    detailedInfo:
        'Die Jeita-Grotte besteht aus zwei Teilen: unten fließt ein Fluss, den man im Boot befährt, oben liegt eine trockene Halle mit Tropfsteinen. Einer davon ist über acht Meter lang und gehört zu den längsten der Welt.\n\nDer Amerikaner William Thomson fand den Eingang 1836. Im Bürgerkrieg diente die Höhle als Lager für Munition. Aus ihrem Wasser trinkt heute ein großer Teil von Beirut. Die Stille der Tropfsteinhalle ist ein starker Gegensatz zur lauten Hauptstadt.',
    position: const LatLng(33.9434, 35.6414),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Tropfstein',
      'Libanon',
      'Fluss',
      'Grotte',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/0/09/Upper_Jeita_Grotto.jpg'
    ],
    videoUrls: const ['XzIZw0P4Bgg'],
    sources: const [
      'Wikipedia: Jeita-Grotte | https://de.wikipedia.org/wiki/Jeita-Grotte',
      'Jeita Grotto, eigene Seite | https://www.jeitagrotto.com/',
    ],
    jahr: 1836,
    verbindungen: [
      KartenVerbindung(
        'Baalbek',
        'Jeita und Baalbek sind die bekanntesten Ziele im Libanon.',
        '1969',
        'Wikipedia: Jeita-Grotte | https://de.wikipedia.org/wiki/Jeita-Grotte',
      ),
    ],
    zeitleiste: [
      '1836: Entdeckt',
      '1958: Untere Grotte geöffnet',
      '1969: Obere Grotte geöffnet',
    ],
  ),
  EnergieLocationDetail(
    name: 'Fingalshöhle',
    description: 'Höhle aus Basaltsäulen auf Staffa, die singt',
    detailedInfo:
        'Die Höhle auf der unbewohnten Insel Staffa ist aus sechseckigen Säulen gebaut, als hätte ein Architekt sie entworfen. Das Meer schlägt hinein, und der Klang hallt wie in einer Kathedrale. Die Gälen nannten sie „Höhle der Melodie“.\n\nFelix Mendelssohn besuchte sie 1829 und schrieb danach die Ouvertüre „Die Hebriden“. Die Säulen entstanden, als Lava vor rund 60 Millionen Jahren langsam abkühlte. In der irischen Sage baute der Riese Fionn eine Brücke von hier bis zum Giant’s Causeway.',
    position: const LatLng(56.4339, -6.3361),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Staffa',
      'Basalt',
      'Mendelssohn',
      'Hebriden',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f6/Fingals_cave_2022.jpg/960px-Fingals_cave_2022.jpg'
    ],
    sources: const [
      'Wikipedia: Fingalshöhle | https://de.wikipedia.org/wiki/Fingalsh%C3%B6hle',
      'National Trust for Scotland: Staffa | https://www.nts.org.uk/visit/places/staffa',
    ],
    jahr: 1772,
    verbindungen: [
      KartenVerbindung(
        'Iona',
        'Staffa liegt nur zehn Kilometer von Iona entfernt.',
        '1772',
        'Wikipedia: Fingalshöhle | https://de.wikipedia.org/wiki/Fingalsh%C3%B6hle',
      ),
    ],
    zeitleiste: [
      '1772: Besuch von Joseph Banks',
      '1829: Besuch von Mendelssohn',
      '1986: Insel kommt zum National Trust',
    ],
  ),
  EnergieLocationDetail(
    name: 'Höhle von Postojna',
    description: 'Tropfsteinhöhle mit Eisenbahn und Grottenolm',
    detailedInfo:
        'In der Höhle von Postojna fährt man mit einer kleinen Bahn kilometerweit in den Berg. Dort öffnen sich Hallen voller weißer Tropfsteine, der bekannteste heißt „Brillant“. Seit 1818 kommen Besucher, über 40 Millionen bisher.\n\nIn den Becken lebt der Grottenolm, ein blasses Tier ohne Augen, das bis zu 100 Jahre alt wird. Die Menschen früher hielten ihn für ein Drachenbaby. 2016 legte ein Olm im Aquarium der Höhle Eier, die Geburt wurde live übertragen.',
    position: const LatLng(45.7828, 14.2039),
    category: EnergieCategory.crystalCaves,
    keywords: const [
      'Grottenolm',
      'Tropfstein',
      'Karst',
      'Höhlenbahn',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/7/72/Burger_PostojnskaJama.jpg'
    ],
    videoUrls: const ['i3uyxDWewOU'],
    sources: const [
      'Wikipedia: Höhlen von Postojna | https://de.wikipedia.org/wiki/H%C3%B6hlen_von_Postojna',
      'Postojnska jama, eigene Seite | https://www.postojnska-jama.eu/de/',
    ],
    jahr: 1818,
    verbindungen: [
      KartenVerbindung(
        'Höhlen von Škocjan',
        'Postojna und Škocjan liegen im slowenischen Karst nur 30 Kilometer auseinander.',
        '1818',
        'Wikipedia: Höhlen von Postojna | https://de.wikipedia.org/wiki/H%C3%B6hlen_von_Postojna',
      ),
    ],
    zeitleiste: [
      '1818: Für Besucher geöffnet',
      '1872: Erste Höhlenbahn',
      '2016: Grottenolm-Junge schlüpfen',
    ],
  ),
  EnergieLocationDetail(
    name: 'Rishikesh',
    description: 'Welthauptstadt des Yoga am Ganges',
    detailedInfo:
        'Rishikesh liegt dort, wo der Ganges aus dem Himalaya kommt. Seit Jahrhunderten leben hier Weise und Asketen. Jeden Abend werden am Ufer Lichter zum Fluss geschwenkt, die Zeremonie heißt Ganga Aarti.\n\n1968 kamen die Beatles in den Ashram von Maharishi Mahesh Yogi, um Meditation zu lernen. Sie schrieben hier viele Lieder des „Weißen Albums“. Seitdem strömen Menschen aus aller Welt nach Rishikesh. Der alte Ashram steht leer und ist als Park zu besuchen.',
    position: const LatLng(30.1003, 78.3028),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Yoga',
      'Ganges',
      'Beatles',
      'Ashram',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ca/A_temple_on_the_east_banks_of_Ganges%2C_Rishikesh.jpg/960px-A_temple_on_the_east_banks_of_Ganges%2C_Rishikesh.jpg'
    ],
    videoUrls: const ['psvW8NgtTb4'],
    sources: const [
      'Wikipedia: Rishikesh | https://de.wikipedia.org/wiki/Rishikesh',
      'Uttarakhand Tourism: Rishikesh | https://uttarakhandtourism.gov.in/',
    ],
    jahr: 1968,
    verbindungen: [
      KartenVerbindung(
        'Bodhgaya',
        'Rishikesh und Bodhgaya sind die großen Orte für Meditation in Nordindien.',
        '1968',
        'Wikipedia: Rishikesh | https://de.wikipedia.org/wiki/Rishikesh',
      ),
    ],
    zeitleiste: [
      '1968: Die Beatles im Ashram',
      '2015: Erster Internationaler Yogatag',
    ],
  ),
  EnergieLocationDetail(
    name: 'Tsuglagkhang in Dharamsala',
    description: 'Tempel des Dalai Lama im Exil',
    detailedInfo:
        'Nach seiner Flucht aus Tibet 1959 ließ sich der Dalai Lama in McLeod Ganj oberhalb von Dharamsala nieder. Der Tempel neben seiner Wohnung ist das Zentrum des tibetischen Buddhismus im Exil. Hier unterrichtet er, wenn er nicht reist.\n\nRund um den Tempel leben Tausende Tibeter, Mönche diskutieren im Hof über Philosophie, laut und mit Klatschen. Seit den 1980er-Jahren treffen sich der Dalai Lama und westliche Forscher zu Gesprächen über Geist und Gehirn. Daraus entstand Forschung zur Meditation.',
    position: const LatLng(32.2326, 76.3243),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Dalai Lama',
      'Tibet',
      'Exil',
      'Meditation',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Interior_of_Main_Monks%27_Hall_-_Tsuglagkhang_Complex_-_McLeod_Ganj_-_Himachal_Pradesh_-_India_%2826171197073%29.jpg/960px-Interior_of_Main_Monks%27_Hall_-_Tsuglagkhang_Complex_-_McLeod_Ganj_-_Himachal_Pradesh_-_India_%2826171197073%29.jpg'
    ],
    sources: const [
      'Wikipedia: McLeod Ganj | https://en.wikipedia.org/wiki/McLeod_Ganj',
      'Central Tibetan Administration | https://tibet.net/',
    ],
    jahr: 1959,
    verbindungen: [
      KartenVerbindung(
        'Potala in Lhasa',
        'Der Potala war der Sitz des Dalai Lama, bis er 1959 nach Indien floh.',
        '1959',
        'Wikipedia: McLeod Ganj | https://en.wikipedia.org/wiki/McLeod_Ganj',
      ),
    ],
    zeitleiste: [
      '1959: Flucht aus Tibet',
      '1960: Exilregierung in Dharamsala',
      '1987: Erste Gespräche mit Forschern',
    ],
  ),
  EnergieLocationDetail(
    name: 'Kloster Shaolin',
    description: 'Kloster am Berg Song, Wiege des Chan und des Kung Fu',
    detailedInfo:
        'Das Kloster wurde 495 gegründet. Hier soll der indische Mönch Bodhidharma neun Jahre in einer Höhle vor einer Wand meditiert haben. Er gilt als Begründer des Chan-Buddhismus, in Japan Zen genannt.\n\nDie Mönche entwickelten Übungen, um nach langem Sitzen den Körper zu stärken. Daraus wurde das Kung Fu von Shaolin. Heute ist das Kloster auch ein großes Geschäft mit Shows und Schulen. Der Abt Shi Yongxin musste 2025 wegen Vorwürfen der Veruntreuung sein Amt aufgeben.',
    position: const LatLng(34.502, 112.93),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Shaolin',
      'Kung Fu',
      'Chan',
      'Bodhidharma',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/0/09/Shaolinsi.JPG'
    ],
    videoUrls: const ['kNRBcReXWLg'],
    sources: const [
      'Wikipedia: Shaolin | https://de.wikipedia.org/wiki/Shaolin',
      'UNESCO: Historic Monuments of Dengfeng | https://whc.unesco.org/en/list/1305',
    ],
    jahr: 495,
    verbindungen: [
      KartenVerbindung(
        'Kōya-san',
        'Shaolin und Kōya-san sind Klöster, in denen ostasiatische Wege der Meditation entstanden.',
        '816',
        'Wikipedia: Shaolin | https://de.wikipedia.org/wiki/Shaolin',
      ),
    ],
    zeitleiste: [
      '495: Gründung',
      'um 527: Bodhidharma in der Höhle nach der Überlieferung',
      '2010: Welterbe',
      '2025: Abt wird abgesetzt',
    ],
  ),
  EnergieLocationDetail(
    name: 'Eihei-ji',
    description: 'Hauptkloster des Sōtō-Zen in den Bergen von Fukui',
    detailedInfo:
        'Der Mönch Dōgen gründete das Kloster 1244 in einem Wald voller Zedern. Er lehrte, dass einfaches Sitzen, Zazen, schon das Erwachen selbst ist. Bis heute üben hier rund 150 Mönche nach seinen strengen Regeln.\n\nDer Tag beginnt um drei Uhr morgens. Auch Putzen, Kochen und Essen sind Übung, jede Bewegung hat ihre Form. Besucher können an kurzen Aufenthalten teilnehmen. Dōgens Schriften gehören zu den wichtigsten Texten des Zen.',
    position: const LatLng(36.0561, 136.3555),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Zen',
      'Dōgen',
      'Zazen',
      'Kloster',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ef/Eiheiji08bs3200.jpg/960px-Eiheiji08bs3200.jpg'
    ],
    sources: const [
      'Wikipedia: Eihei-ji | https://de.wikipedia.org/wiki/Eihei-ji',
      'Daihonzan Eiheiji | https://daihonzan-eiheiji.com/en/',
    ],
    jahr: 1244,
    verbindungen: [
      KartenVerbindung(
        'Kōya-san',
        'Eihei-ji und Kōya-san sind Hauptklöster zweier großer Schulen des japanischen Buddhismus.',
        '1244',
        'Wikipedia: Eihei-ji | https://de.wikipedia.org/wiki/Eihei-ji',
      ),
    ],
    zeitleiste: [
      '1244: Gründung durch Dōgen',
      '1253: Tod Dōgens',
    ],
  ),
  EnergieLocationDetail(
    name: 'Taizé',
    description: 'Ökumenische Brüdergemeinschaft im Burgund',
    detailedInfo:
        'Frère Roger kam 1940 in das kleine Dorf und versteckte Flüchtlinge vor den Nazis. Daraus entstand eine Gemeinschaft von Brüdern aus verschiedenen Kirchen. Jede Woche kommen Tausende junge Menschen, schlafen in Zelten und beten dreimal am Tag.\n\nBekannt sind die einfachen Gesänge, die viele Male wiederholt werden, bis sie still im Inneren weiterklingen. Dazwischen gibt es lange Stille. Frère Roger wurde 2005 während eines Gebets von einer verwirrten Frau getötet.',
    position: const LatLng(46.5136, 4.6769),
    category: EnergieCategory.meditationCenters,
    keywords: const [
      'Taizé',
      'Gesänge',
      'Jugend',
      'Gebet',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/80/Altarkreuz_in_der_Kirche_der_Vers%C3%B6hnung_in_Taiz%C3%A9.jpg/960px-Altarkreuz_in_der_Kirche_der_Vers%C3%B6hnung_in_Taiz%C3%A9.jpg'
    ],
    videoUrls: const ['-QMcjjLjbZw'],
    sources: const [
      'Wikipedia: Communauté de Taizé | https://de.wikipedia.org/wiki/Communaut%C3%A9_de_Taiz%C3%A9',
      'Communauté de Taizé | https://www.taize.fr/de',
    ],
    jahr: 1940,
    verbindungen: [
      KartenVerbindung(
        'Iona',
        'Taizé und die Iona Community laden junge Menschen zu Gebet und Arbeit ein.',
        '1938',
        'Wikipedia: Communauté de Taizé | https://de.wikipedia.org/wiki/Communaut%C3%A9_de_Taiz%C3%A9',
      ),
    ],
    zeitleiste: [
      '1940: Ankunft von Frère Roger',
      '1949: Erste Brüder legen Gelübde ab',
      '2005: Tod von Frère Roger',
    ],
  ),
  EnergieLocationDetail(
    name: 'Abu Simbel',
    description:
        'Felsentempel Ramses II., in den die Sonne zweimal im Jahr scheint',
    detailedInfo:
        'Vier Figuren von Ramses II., jede 20 Meter hoch, sitzen vor dem Felsentempel. Zweimal im Jahr, um den 22. Februar und den 22. Oktober, fällt die aufgehende Sonne 60 Meter tief bis in das Allerheiligste und beleuchtet drei der vier Götterbilder.\n\nIn den 1960er-Jahren drohte der Stausee von Assuan den Tempel zu überfluten. Ingenieure zerlegten ihn in über 1.000 Blöcke und bauten ihn 65 Meter höher wieder auf. Das Sonnenwunder trifft seitdem einen Tag später ein.',
    position: const LatLng(22.3458, 31.6153),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Ramses',
      'Sonnenwunder',
      'Nubien',
      'Tempel',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/e/ea/%D9%85%D8%B9%D8%A8%D8%AF_%D8%A7%D8%A8%D9%88%D8%B3%D9%85%D8%A8%D9%84.jpg'
    ],
    videoUrls: const ['_2KGxE4rrwY'],
    sources: const [
      'Wikipedia: Abu Simbel | https://de.wikipedia.org/wiki/Abu_Simbel',
      'UNESCO: Nubian Monuments from Abu Simbel to Philae | https://whc.unesco.org/en/list/88',
    ],
    jahr: -1264,
    verbindungen: [
      KartenVerbindung(
        'Karnak',
        'Ramses II. baute auch im Tempel von Karnak, die Säulenhalle trägt seine Bilder.',
        '1264 v. Chr.',
        'Wikipedia: Abu Simbel | https://de.wikipedia.org/wiki/Abu_Simbel',
      ),
      KartenVerbindung(
        'Philae',
        'Philae und Abu Simbel wurden zusammen vor dem Stausee gerettet.',
        '1980',
        'Wikipedia: Philae | https://de.wikipedia.org/wiki/Philae',
      ),
    ],
    zeitleiste: [
      'um 1264 v. Chr.: Bau',
      '1813: Wiederentdeckt',
      '1968: Versetzung abgeschlossen',
      '1979: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Philae',
    description: 'Tempel der Isis auf einer Insel im Nil',
    detailedInfo:
        'Auf Philae wurde die Göttin Isis verehrt, die Mutter des Horus, länger als an jedem anderen Ort Ägyptens. Noch im 5. Jahrhundert, als das Land längst christlich war, beteten hier Priester. Hier steht auch die letzte bekannte Inschrift in Hieroglyphen, aus dem Jahr 394.\n\nDer Stausee hätte die Insel unter Wasser gesetzt. Zwischen 1972 und 1980 wurden alle Tempel abgebaut und auf die höhere Nachbarinsel Agilkia gebracht. Abends gibt es eine Licht- und Klangschau.',
    position: const LatLng(24.0208, 32.8894),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Isis',
      'Nil',
      'Assuan',
      'Tempel',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8d/Philae_Temple_R05.jpg/960px-Philae_Temple_R05.jpg'
    ],
    sources: const [
      'Wikipedia: Philae | https://de.wikipedia.org/wiki/Philae',
      'UNESCO: Nubian Monuments from Abu Simbel to Philae | https://whc.unesco.org/en/list/88',
    ],
    jahr: -380,
    verbindungen: [
      KartenVerbindung(
        'Abu Simbel',
        'Philae und Abu Simbel wurden zusammen vor dem Stausee gerettet.',
        '1980',
        'Wikipedia: Philae | https://de.wikipedia.org/wiki/Philae',
      ),
      KartenVerbindung(
        'Dendera',
        'In Dendera und Philae wurden die Göttinnen Hathor und Isis besonders verehrt.',
        '380 v. Chr.',
        'Wikipedia: Philae | https://de.wikipedia.org/wiki/Philae',
      ),
    ],
    zeitleiste: [
      'um 380 v. Chr.: Ältester Teil',
      '394: Letzte Hieroglyphen-Inschrift',
      '1980: Versetzung abgeschlossen',
    ],
  ),
  EnergieLocationDetail(
    name: 'Prambanan',
    description: 'Hindutempel auf Java, Shiva geweiht',
    detailedInfo:
        'Der Haupttempel von Prambanan ist 47 Meter hoch und Shiva geweiht, daneben stehen Tempel für Brahma und Vishnu. An den Wänden erzählen Reliefs die Geschichte des Ramayana. Gebaut wurde die Anlage um 850, nur wenige Kilometer vom buddhistischen Borobudur entfernt.\n\nEin Erdbeben 2006 beschädigte viele Tempel. In Vollmondnächten wird auf einer Bühne vor den Türmen das Ramayana getanzt. Eine Sage erzählt von einer Prinzessin, die zu Stein wurde und als Figur im Tempel steht.',
    position: const LatLng(-7.752, 110.4914),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Shiva',
      'Java',
      'Ramayana',
      'Hindu',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/54/Prambanan_09N8007.jpg/960px-Prambanan_09N8007.jpg'
    ],
    videoUrls: const ['rzjypDLjTgo'],
    sources: const [
      'Wikipedia: Prambanan | https://de.wikipedia.org/wiki/Prambanan',
      'UNESCO: Prambanan Temple Compounds | https://whc.unesco.org/en/list/642',
    ],
    jahr: 850,
    verbindungen: [
      KartenVerbindung(
        'Borobudur',
        'Prambanan und Borobudur liegen nah beieinander und entstanden fast zur selben Zeit.',
        '850',
        'Wikipedia: Prambanan | https://de.wikipedia.org/wiki/Prambanan',
      ),
    ],
    zeitleiste: [
      'um 850: Bau',
      '1918: Beginn der Wiederherstellung',
      '1991: Welterbe',
      '2006: Erdbeben',
    ],
  ),
  EnergieLocationDetail(
    name: 'Sonnentempel von Konark',
    description: 'Tempel in Form eines Sonnenwagens',
    detailedInfo:
        'Der Tempel ist als riesiger Wagen des Sonnengottes Surya gebaut, mit 24 Rädern aus Stein und sieben Pferden. Die Räder dienen zugleich als Sonnenuhren, ihr Schatten zeigt die Zeit genau an.\n\nSeeleute nannten den Turm, der damals über 60 Meter hoch war, die „Schwarze Pagode“, weil er ihnen als Wegmarke diente. Der Turm stürzte ein. Was steht, ist die Vorhalle, die zum Schutz mit Sand gefüllt wurde. Die Reliefs zeigen Musik, Tanz und Liebe.',
    position: const LatLng(19.8874, 86.0946),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Surya',
      'Sonnenwagen',
      'Odisha',
      'Sonnenuhr',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/49/KONARK_SUN_Temple.jpg/960px-KONARK_SUN_Temple.jpg'
    ],
    sources: const [
      'Wikipedia: Sonnentempel von Konark | https://de.wikipedia.org/wiki/Sonnentempel_von_Konark',
      'UNESCO: Sun Temple, Konârak | https://whc.unesco.org/en/list/246',
    ],
    jahr: 1250,
    verbindungen: [
      KartenVerbindung(
        'Ellora',
        'Konark und Ellora gehören zu den großen Tempeln aus Stein in Indien.',
        '1984',
        'Wikipedia: Sonnentempel von Konark | https://de.wikipedia.org/wiki/Sonnentempel_von_Konark',
      ),
      KartenVerbindung(
        'Tempel von Khajuraho',
        'In Konark und Khajuraho zeigen Reliefs auch Szenen der Liebe.',
        '1986',
        'Wikipedia: Khajuraho | https://de.wikipedia.org/wiki/Khajuraho',
      ),
    ],
    zeitleiste: [
      'um 1250: Bau',
      '1903: Vorhalle mit Sand gefüllt',
      '1984: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Tempel von Khajuraho',
    videoUrls: [
      'nbeSLcjE_EU',
    ],
    description: 'Tempel der Chandella mit Figuren der Liebe',
    detailedInfo:
        'Die Herrscher der Chandella bauten zwischen 950 und 1050 über 80 Tempel, 25 sind erhalten. Die Wände sind voller Figuren: Götter, Tänzerinnen, Musiker und Paare in Umarmung. Die Liebesbilder machten den Ort im Westen berühmt.\n\nSie machen nur einen kleinen Teil der Figuren aus. Gelehrte deuten sie als Zeichen, dass das Weltliche zum Heiligen gehört, manche verbinden sie mit Lehren des Tantra. Ein britischer Offizier fand die überwucherten Tempel 1838 wieder.',
    position: const LatLng(24.8517, 79.9261),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Tantra',
      'Chandella',
      'Skulpturen',
      'Hindu',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fe/Kandariya_Mahadeva_Temple%2C_Khajuraho%2C_Madhya_Pradesh%2C_India_002.jpg/960px-Kandariya_Mahadeva_Temple%2C_Khajuraho%2C_Madhya_Pradesh%2C_India_002.jpg'
    ],
    sources: const [
      'Wikipedia: Khajuraho | https://de.wikipedia.org/wiki/Khajuraho',
      'UNESCO: Khajuraho Group of Monuments | https://whc.unesco.org/en/list/240',
    ],
    jahr: 950,
    verbindungen: [
      KartenVerbindung(
        'Sonnentempel von Konark',
        'In Konark und Khajuraho zeigen Reliefs auch Szenen der Liebe.',
        '1986',
        'Wikipedia: Khajuraho | https://de.wikipedia.org/wiki/Khajuraho',
      ),
    ],
    zeitleiste: [
      'um 950 bis 1050: Bau',
      '1838: Wiederentdeckt',
      '1986: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Meenakshi-Tempel',
    videoUrls: [
      'Ys7jsKUyqKo',
    ],
    description: 'Tempelstadt in Madurai mit bunten Tortürmen',
    detailedInfo:
        'Der Tempel in Madurai ist der Göttin Meenakshi und ihrem Gatten Shiva geweiht. 14 Tortürme sind mit Tausenden bunten Figuren bedeckt, der höchste ist über 50 Meter hoch. Jeden Tag kommen bis zu 15.000 Menschen.\n\nJeden Abend tragen Priester Shiva in einer Sänfte zu Meenakshi, damit beide die Nacht zusammen verbringen. Im April feiert die Stadt ihre Hochzeit mit einem großen Fest. Der Tempel ist Mittelpunkt der Stadt, die Straßen sind in Ringen um ihn angelegt.',
    position: const LatLng(9.9194, 78.1195),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Madurai',
      'Shiva',
      'Parvati',
      'Gopuram',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/36/Madurai_meenakshi_temple.jpg/960px-Madurai_meenakshi_temple.jpg'
    ],
    sources: const [
      'Wikipedia: Minakshi-Tempel | https://de.wikipedia.org/wiki/Minakshi-Tempel',
      'Meenakshi Amman Temple | https://maduraimeenakshi.hrce.tn.gov.in/',
    ],
    jahr: 1600,
    verbindungen: [
      KartenVerbindung(
        'Ellora',
        'Ellora und der Meenakshi-Tempel gehören zu den bedeutendsten Shiva-Tempeln Indiens.',
        '1600',
        'Wikipedia: Minakshi-Tempel | https://de.wikipedia.org/wiki/Minakshi-Tempel',
      ),
      KartenVerbindung(
        'Virupaksha-Tempel in Hampi',
        'Hampi und Madurai zeigen die Baukunst Südindiens.',
        '1600',
        'Wikipedia: Virupaksha Temple, Hampi | https://en.wikipedia.org/wiki/Virupaksha_Temple,_Hampi',
      ),
    ],
    zeitleiste: [
      'um 1600: Heutiger Bau unter den Nayaks',
      '1995: Erneuerung der Türme',
    ],
  ),
  EnergieLocationDetail(
    name: 'Virupaksha-Tempel in Hampi',
    description: 'Lebender Tempel in den Ruinen von Vijayanagara',
    detailedInfo:
        'Hampi war Hauptstadt des Reiches Vijayanagara, eine der größten Städte der Welt um 1500. Heute liegen ihre Ruinen zwischen riesigen runden Felsblöcken. Mittendrin steht der Virupaksha-Tempel, der seit über 1.000 Jahren benutzt wird.\n\nIn einem dunklen Raum wirft ein kleines Loch das Bild des Torturms auf den Kopf gestellt an die Wand, eine natürliche Lochkamera. Der Tempelelefant Lakshmi segnet Besucher mit dem Rüssel. 1565 wurde die Stadt nach einer Schlacht geplündert und verlassen.',
    position: const LatLng(15.3352, 76.4587),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Hampi',
      'Vijayanagara',
      'Shiva',
      'Felsen',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/004_Virupaksha_Temple_surrounding.jpg/960px-004_Virupaksha_Temple_surrounding.jpg'
    ],
    sources: const [
      'Wikipedia: Virupaksha Temple, Hampi | https://en.wikipedia.org/wiki/Virupaksha_Temple,_Hampi',
      'UNESCO: Group of Monuments at Hampi | https://whc.unesco.org/en/list/241',
    ],
    jahr: 1350,
    verbindungen: [
      KartenVerbindung(
        'Meenakshi-Tempel',
        'Hampi und Madurai zeigen die Baukunst Südindiens.',
        '1600',
        'Wikipedia: Virupaksha Temple, Hampi | https://en.wikipedia.org/wiki/Virupaksha_Temple,_Hampi',
      ),
    ],
    zeitleiste: [
      '7. Jahrhundert: Erster Schrein',
      'um 1350: Aufstieg der Hauptstadt',
      '1565: Zerstörung',
      '1986: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Akropolis von Athen',
    description: 'Burgberg mit dem Parthenon der Athena',
    detailedInfo:
        'Auf dem Felsen über Athen ließ Perikles im 5. Jahrhundert v. Chr. den Parthenon für die Göttin Athena bauen. Seine Säulen sind leicht nach innen geneigt und in der Mitte etwas dicker, damit sie für das Auge vollkommen gerade wirken.\n\nIm Lauf der Zeit war der Parthenon Kirche, Moschee und Pulverlager. 1687 explodierte bei einer Belagerung das Pulver und zerriss das Dach. Viele Figuren brachte Lord Elgin um 1800 nach London. Griechenland fordert sie bis heute zurück.',
    position: const LatLng(37.9715, 23.7265),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Parthenon',
      'Athena',
      'Perikles',
      'Antike',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/Attica_06-13_Athens_50_View_from_Philopappos_-_Acropolis_Hill.jpg/960px-Attica_06-13_Athens_50_View_from_Philopappos_-_Acropolis_Hill.jpg'
    ],
    videoUrls: const ['YnQqbWYZFyE'],
    sources: const [
      'Wikipedia: Akropolis (Athen) | https://de.wikipedia.org/wiki/Akropolis_(Athen)',
      'UNESCO: Acropolis, Athens | https://whc.unesco.org/en/list/404',
    ],
    jahr: -447,
    verbindungen: [
      KartenVerbindung(
        'Delphi',
        'Athen und Delphi waren die wichtigsten Heiligtümer des alten Griechenland.',
        '447 v. Chr.',
        'Wikipedia: Akropolis (Athen) | https://de.wikipedia.org/wiki/Akropolis_(Athen)',
      ),
    ],
    zeitleiste: [
      '447 v. Chr.: Baubeginn des Parthenon',
      '1687: Explosion',
      'um 1801: Figuren nach London',
      '1987: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Ephesos',
    videoUrls: [
      'gZK1DYwbQT4',
    ],
    description: 'Stadt des Artemistempels, eines der sieben Weltwunder',
    detailedInfo:
        'In Ephesos stand der Tempel der Artemis, eines der sieben Weltwunder der Antike. Heute ragt von ihm nur eine Säule aus einem Sumpf. Die Stadt selbst gehört zu den besten erhaltenen Städten der Römer, mit der Fassade der Celsus-Bibliothek und einem Theater für 25.000 Menschen.\n\nDer Apostel Paulus predigte hier, nach christlicher Überlieferung verbrachte Maria ihre letzten Jahre in einem Haus auf dem Berg in der Nähe. Seit 1895 graben österreichische Archäologen in Ephesos.',
    position: const LatLng(37.9397, 27.3486),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Artemis',
      'Weltwunder',
      'Celsus-Bibliothek',
      'Maria',
    ],
    imageUrls: const [
      'https://upload.wikimedia.org/wikipedia/commons/d/d0/Efes_1.jpg'
    ],
    sources: const [
      'Wikipedia: Ephesos | https://de.wikipedia.org/wiki/Ephesos',
      'UNESCO: Ephesus | https://whc.unesco.org/en/list/1018',
    ],
    jahr: -550,
    verbindungen: [
      KartenVerbindung(
        'Delphi',
        'Der Tempel der Artemis in Ephesos und das Orakel von Delphi waren große Heiligtümer der griechischen Welt.',
        '550 v. Chr.',
        'Wikipedia: Ephesos | https://de.wikipedia.org/wiki/Ephesos',
      ),
    ],
    zeitleiste: [
      'um 550 v. Chr.: Großer Artemistempel',
      '356 v. Chr.: Brand des Tempels',
      '1895: Österreichische Grabung',
      '2015: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Himmelstempel in Peking',
    description: 'Hier betete der Kaiser für eine gute Ernte',
    detailedInfo:
        'Zweimal im Jahr ging der Kaiser von China in feierlichem Zug hierher, um für eine gute Ernte zu beten. Die runde Halle mit drei blauen Dächern wurde ohne einen einzigen Nagel gebaut. Rund ist hier der Himmel, eckig die Erde.\n\nAn der Echomauer hört man ein Flüstern auf der anderen Seite des Hofes. Auf dem runden Altar spricht man in der Mitte und hört die eigene Stimme verstärkt. Heute treffen sich im Park jeden Morgen Menschen zu Tai-Chi, Gesang und Spiel.',
    position: const LatLng(39.8823, 116.4068),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Kaiser',
      'Ernte',
      'Peking',
      'Himmel',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5f/Temple_of_Heaven_20160323_01.jpg/960px-Temple_of_Heaven_20160323_01.jpg'
    ],
    videoUrls: const ['dcjY3FAcE_M'],
    sources: const [
      'Wikipedia: Himmelstempel | https://de.wikipedia.org/wiki/Himmelstempel',
      'UNESCO: Temple of Heaven | https://whc.unesco.org/en/list/881',
    ],
    jahr: 1420,
    verbindungen: [
      KartenVerbindung(
        'Tai Shan',
        'Auf dem Tai Shan und im Himmelstempel opferten die Kaiser dem Himmel.',
        '1420',
        'Wikipedia: Himmelstempel | https://de.wikipedia.org/wiki/Himmelstempel',
      ),
    ],
    zeitleiste: [
      '1420: Bau unter dem Yongle-Kaiser',
      '1889: Halle brennt nach Blitz ab und wird neu gebaut',
      '1998: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Uxmal',
    description: 'Maya-Stadt mit der Pyramide des Zauberers',
    detailedInfo:
        'Die Pyramide des Zauberers hat einen ovalen Grundriss, das ist bei den Maya einmalig. Die Sage erzählt, ein Zwerg habe sie in einer Nacht gebaut. Tatsächlich entstand sie in fünf Bauphasen über Jahrhunderte.\n\nDie Fassaden der Gebäude sind mit Mosaiken aus Stein bedeckt, oft mit Masken des Regengottes Chaac. Wasser war hier knapp, die Menschen sammelten Regen in Zisternen. Wer in die Hände klatscht, hört vor der Pyramide ein Echo, das wie der Ruf eines Vogels klingt.',
    position: const LatLng(20.3594, -89.7714),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Maya',
      'Yucatán',
      'Pyramide',
      'Puuc',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/23/Uxmal_totale.jpg/960px-Uxmal_totale.jpg'
    ],
    videoUrls: const ['8ETJc13-gis'],
    sources: const [
      'Wikipedia: Uxmal | https://de.wikipedia.org/wiki/Uxmal',
      'UNESCO: Pre-Hispanic Town of Uxmal | https://whc.unesco.org/en/list/791',
    ],
    jahr: 700,
    verbindungen: [
      KartenVerbindung(
        'Chichén Itzá',
        'Uxmal und Chichén Itzá sind die großen Maya-Städte von Yucatán.',
        '700',
        'Wikipedia: Uxmal | https://de.wikipedia.org/wiki/Uxmal',
      ),
    ],
    zeitleiste: [
      'um 700: Aufstieg',
      'um 1000: Verlassen',
      '1996: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Chavín de Huántar',
    description: 'Tempel mit Gängen voller Klang in den Anden',
    detailedInfo:
        'Unter dem Tempel von Chavín liegen dunkle Gänge aus Stein. In ihrer Mitte steht der Lanzón, ein Stein mit einem Gesicht halb Mensch, halb Jaguar. Die Priester lenkten Licht und Wasser durch Schächte und bliesen auf Muschelhörnern.\n\nForscher der Universität Stanford maßen den Klang in den Gängen und fanden, dass er Besucher verwirren und ergreifen konnte. Auf Steinen sieht man Figuren mit dem Kaktus San Pedro, der Visionen auslöst. Chavín war vor 3.000 Jahren ein Ort der Pilger.',
    position: const LatLng(-9.5939, -77.1778),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Chavín',
      'Anden',
      'Lanzón',
      'Muschelhörner',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/13/Chav%C3%ADn_de_Huantar_Ao%C3%BBt_2007_-_Plaza_%28bannerportada_esvoy%29.jpg/960px-Chav%C3%ADn_de_Huantar_Ao%C3%BBt_2007_-_Plaza_%28bannerportada_esvoy%29.jpg'
    ],
    videoUrls: const ['qCVNgXSYn4M'],
    sources: const [
      'Wikipedia: Chavín de Huántar | https://de.wikipedia.org/wiki/Chav%C3%ADn_de_Hu%C3%A1ntar',
      'UNESCO: Chavin (Archaeological Site) | https://whc.unesco.org/en/list/330',
    ],
    jahr: -900,
    verbindungen: [
      KartenVerbindung(
        'Machu Picchu',
        'Chavín ist mehr als 2.000 Jahre älter als die Bauten der Inka.',
        '900 v. Chr.',
        'Wikipedia: Chavín de Huántar | https://de.wikipedia.org/wiki/Chav%C3%ADn_de_Hu%C3%A1ntar',
      ),
    ],
    zeitleiste: [
      'um 900 v. Chr.: Bau',
      'um 200 v. Chr.: Verlassen',
      '1985: Welterbe',
    ],
  ),
  EnergieLocationDetail(
    name: 'Bagan',
    description: 'Ebene mit über 2.000 Tempeln am Irrawaddy',
    detailedInfo:
        'Zwischen 1044 und 1287 ließen die Könige von Bagan über 10.000 Tempel und Pagoden bauen. Über 2.000 stehen noch auf der weiten Ebene am Fluss Irrawaddy. Wer bei Sonnenaufgang auf einen Tempel steigt, sieht die Spitzen aus dem Dunst ragen.\n\nKönig Anawrahta machte den Theravada-Buddhismus hier zur Religion des Reiches. Erdbeben beschädigten viele Tempel, zuletzt 2016. Seit 2019 ist Bagan Welterbe.',
    position: const LatLng(21.1319, 94.8624),
    category: EnergieCategory.ancientTemples,
    keywords: const [
      'Tempel',
      'Myanmar',
      'Pagoden',
      'Ballon',
    ],
    imageUrls: const [
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Bagan01.jpg/960px-Bagan01.jpg'
    ],
    videoUrls: const ['2NB1vnLL_10'],
    sources: const [
      'Wikipedia: Bagan | https://de.wikipedia.org/wiki/Bagan',
      'UNESCO: Bagan | https://whc.unesco.org/en/list/1588',
    ],
    jahr: 1044,
    verbindungen: [
      KartenVerbindung(
        'Shwedagon-Pagode',
        'Bagan und die Shwedagon sind die Herzen des Buddhismus in Myanmar.',
        '1044',
        'Wikipedia: Bagan | https://de.wikipedia.org/wiki/Bagan',
      ),
    ],
    zeitleiste: [
      '1044: Krönung Anawrahtas',
      '1287: Ende des Reiches',
      '2016: Erdbeben',
      '2019: Welterbe',
    ],
  ),
];
