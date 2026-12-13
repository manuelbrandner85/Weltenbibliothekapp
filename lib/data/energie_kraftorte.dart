// Places of the Energie map. Each place stands here once. Entries that
// were merged keep their earlier names, so old bookmarks still work.

import 'package:latlong2/latlong.dart';

import '../screens/energie/energie_karte_tab_pro.dart';

final List<EnergieLocationDetail> allEnergieLocations = [
  EnergieLocationDetail(
    name: 'Stonehenge',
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
];
