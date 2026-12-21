// Raetselhafte Geraete: every explanation with what speaks against it.

import 'fund.dart';
import 'fund_bilder.dart';

final List<Fund> raetselGeraete = [
  Fund(
    id: 'antikythera',
    titel: 'Der Mechanismus von Antikythera',
    zeit: 'Schiffswrack, gefunden 1901',
    kurz: 'Ein Rechner aus Bronze, der Finsternisse vorhersagte.',
    bilder: const [
      fbAntikytheraAVorn,
      fbAntikytheraAHinten,
      fbAntikytheraB,
      fbAntikytheraC,
      fbAntikytheraSchrift
    ],
    drehung: const FundDrehung(
        ordner: 'antikythera_dreh',
        bilder: 48,
        text: 'Dreh das Getriebe mit dem Finger oder dem Regler. Es ist keine '
            'Aufnahme vom Meeresgrund, sondern die Rekonstruktion eines '
            'Londoner Forscherteams von 2021. So könnten die verlorenen '
            'Räder ausgesehen haben.',
        urheber: 'Freeth, Higgon, Dacanalis und andere 2021',
        lizenz: 'CC BY 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:41598_2021_84310_MOESM2_ESM.ogv',
        breite: 720,
        hoehe: 404),
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Schwammtaucher holten 1901 Klumpen aus einem Wrack. Darin '
              'stecken 82 Bruchstücke mit 30 erhaltenen Zahnrädern, das '
              'größte 13 Zentimeter breit. Röntgenbilder machten 2005 die '
              'Schrift im Inneren lesbar. Wer an einer Kurbel drehte, sah '
              'Sonne, Mond, Mondphasen, Finsternisse und die Termine der '
              'großen Spiele.'),
      FundAbschnitt(
          'Was offen ist',
          'Gebaut wurde das Gerät zwischen dem 3. und dem 1. Jahrhundert '
              'v. Chr., über das genaue Jahr wird gestritten. Auch der Ort '
              'ist unklar. Genannt werden Rhodos und der Nordwesten '
              'Griechenlands.'),
    ],
    deutungen: const [
      FundDeutung(
          'Ein Planetenmodell zum Drehen',
          'Die Inschriften nennen Umlaufzeiten der Planeten. Ein Londoner '
              'Team baute daraus 2021 ein vollständiges Getriebe.',
          'Die Räder für die Planeten fehlen fast alle. Das Modell ist '
              'eine Rekonstruktion.',
          'Vorschlag von 2021, gut begründet, nicht bewiesen'),
      FundDeutung(
          'Es hat nie richtig funktioniert',
          '2025 rechnete ein Team mit den gemessenen Fehlern der Zähne. '
              'Danach hätte das Getriebe geklemmt.',
          'Das Team sagt selbst, dass die Scans nach 2000 Jahren im Meer '
              'täuschen können.',
          'Mehrere Versionen'),
      FundDeutung(
          'Eine Technik aus dem Nichts',
          'Vergleichbare Getriebe sind erst aus viel späterer Zeit '
              'erhalten.',
          'Cicero beschreibt ähnliche Geräte von Archimedes und '
              'Poseidonios. Bronze wurde meist eingeschmolzen, darum fehlt '
              'der Rest.',
          'Offiziell bestritten'),
    ],
    quellen: const [
      FundQuelle('Freeth und andere 2021: Ein Modell des Kosmos',
          'https://doi.org/10.1038/s41598-021-84310-w'),
      FundQuelle('Wikipedia: Antikythera mechanism',
          'https://en.wikipedia.org/wiki/Antikythera_mechanism'),
    ],
  ),
  Fund(
    id: 'bagdad_batterie',
    titel: 'Die Batterie von Bagdad',
    zeit: 'gefunden 1936',
    kurz: 'Krug, Kupfer, Eisen. Strom lässt sich damit machen. Aber hat '
        'das jemand getan?',
    bilder: const [fbBagdadZeichnung, fbBagdadTeile, fbBagdadInnen],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Ein Tonkrug mit einem Kupferrohr und einem Eisenstab, verklebt '
              'mit Bitumen, gefunden in Chudschut Rabu bei Bagdad. Die Form '
              'des Krugs passt in die Zeit zwischen 224 und 640. Seit der '
              'Plünderung von 2003 ist unklar, wo das Stück ist.'),
    ],
    deutungen: const [
      FundDeutung(
          'Eine Batterie',
          'Mit Essig oder Saft gefüllt liefern Nachbauten Strom. Im '
              'Fernsehen erzeugten zehn Krüge zusammen rund vier Volt.',
          'Das Kupferrohr war ganz mit Bitumen bedeckt, ein Draht konnte '
              'nicht daran. Es gibt keine Drähte, keine Geräte und kein '
              'einziges galvanisch vergoldetes Stück aus dieser Zeit.',
          'Von der Archäologie abgelehnt'),
      FundDeutung(
          'Ein Behälter für Schriftrollen',
          'In Seleukia fand man 1930 fast gleiche Krüge. In ihren '
              'Metallhülsen steckten Reste von Pflanzenfasern, eine sah aus '
              'wie eine Papyrusrolle.',
          'In dem Stück aus Chudschut Rabu selbst ist keine Rolle '
              'erhalten.',
          'Wahrscheinlicher'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Baghdad Battery',
          'https://en.wikipedia.org/wiki/Baghdad_Battery'),
    ],
  ),
  Fund(
    id: 'dodekaeder',
    titel: 'Die römischen Dodekaeder',
    zeit: '2. bis 4. Jahrhundert',
    kurz: 'Rund 130 Stück, zwölf Flächen, zwölf Löcher, und kein antiker '
        'Text erwähnt sie.',
    bilder: const [fbDodekaFrankfurt, fbDodekaTongeren, fbDodekaBonn],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Das erste bekannte Stück wurde 1739 gemeldet. Gefunden werden '
              'sie von Britannien bis Ungarn, in Italien nie. Sie zeigen kaum '
              'Spuren von Gebrauch und tragen weder Zahlen noch Buchstaben. '
              '2023 kam in Norton Disney in England ein fast makelloses Stück '
              'ans Licht.'),
    ],
    deutungen: const [
      FundDeutung(
          'Messgerät für Entfernungen',
          'Durch verschieden große Löcher kann man peilen und Winkel '
              'schätzen.',
          'Jedes Stück ist anders groß, und es gibt keine Skala.',
          'Mehrere Versionen'),
      FundDeutung(
          'Strickhilfe für Handschuhe',
          'Mit Nachbauten lassen sich Finger von Handschuhen stricken.',
          'Diese Technik ist erst 1535 belegt, und die Zapfen zeigen '
              'keinen Abrieb.',
          'Unwahrscheinlich'),
      FundDeutung(
          'Münzlehre',
          'Einige lagen in Münzschätzen. Mit den Löchern könnte man '
              'Münzen prüfen.',
          'Die Löcher passen von Stück zu Stück nicht zusammen.',
          'Mehrere Versionen'),
      FundDeutung(
          'Kultgegenstand',
          'Platon verband den Zwölfflächner mit dem Weltall. Manche '
              'Stücke lagen in Gräbern.',
          'Auch dafür gibt es keinen Text und kein Bild.',
          'Möglich'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Roman dodecahedron',
          'https://en.wikipedia.org/wiki/Roman_dodecahedron'),
    ],
  ),
  Fund(
    id: 'nimrud',
    titel: 'Die Linse von Nimrud',
    zeit: '8. Jahrhundert v. Chr.',
    kurz: 'Ein geschliffener Kristall aus dem Palast, 2600 Jahre vor dem '
        'Fernrohr.',
    bilder: const [fbNimrud],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Austen Henry Layard fand das Stück 1850. Es ist Bergkristall, '
              'leicht oval und grob geschliffen. Es vergrößert etwa dreifach, '
              'die Brennweite ist rund zwölf Zentimeter.'),
    ],
    deutungen: const [
      FundDeutung(
          'Teil eines Fernrohrs',
          'Der Forscher Giovanni Pettinato erklärte so, warum die Assyrer '
              'viel über den Himmel wussten.',
          'Ein Rohr oder eine zweite Linse wurde nie gefunden. Die '
              'Abbildung ist dafür zu schlecht.',
          'Offiziell bestritten'),
      FundDeutung(
          'Lupe oder Brennglas',
          'Layard fand so kleine Keilschrift, dass er selbst an eine Lupe '
              'dachte.',
          'Es gibt keinen Text, der so etwas nennt.',
          'Möglich'),
      FundDeutung(
          'Schmuckeinlage',
          'Das Stück lag bei Resten von verzierten Gegenständen. Für '
              'Schmuck reicht der grobe Schliff.',
          'Warum es gerade diese Wölbung hat, erklärt das nicht.',
          'Meinung vieler Fachleute'),
    ],
    originale: [
      archivWerk('discoveriesamong00laya', 'Layard: Der Fundbericht, 1853',
          'Aufgeschlagen ist die Seite, auf der er die Linse beschreibt.',
          start: 170),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Nimrud lens',
          'https://en.wikipedia.org/wiki/Nimrud_lens'),
    ],
  ),
  Fund(
    id: 'saqqara',
    titel: 'Der Vogel von Sakkara',
    zeit: 'um 200 v. Chr.',
    kurz: 'Ein Holzvogel ohne Beine, mit geraden Flügeln und senkrechtem '
        'Heck.',
    bilder: const [fbSaqqaraSeite, fbSaqqaraVorn],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          '1898 in einem Grab in Sakkara gefunden. Aus Maulbeerfeige '
              'geschnitzt, 18 Zentimeter Spannweite, 39 Gramm schwer.'),
    ],
    deutungen: const [
      FundDeutung(
          'Modell eines Flugzeugs',
          'Der Arzt Khalil Messiha sah darin einen Gleiter. Das '
              'senkrechte Heck erinnert an ein Flugzeug.',
          'Das Stück ist zu schwer und fliegt nicht stabil. Nachbauten '
              'gleiten erst, wenn man ein Höhenleitwerk anbaut, das am '
              'Original fehlt.',
          'Offiziell bestritten'),
      FundDeutung(
          'Falke für den Kult',
          'Der Falke steht für die Götter Horus und Re. Reliefs zeigen '
              'Vögel auf den Masten heiliger Boote.',
          'Eine Inschrift, die das bestätigt, fehlt.',
          'Wahrscheinlich'),
      FundDeutung(
          'Spielzeug oder Wetterfahne',
          'Beides passt zu Größe und Form.',
          'Auch hier gibt es keinen Beleg.',
          'Möglich'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Saqqara Bird',
          'https://en.wikipedia.org/wiki/Saqqara_Bird'),
    ],
  ),
  Fund(
    id: 'lykurg',
    titel: 'Der Becher des Lykurg',
    zeit: '4. Jahrhundert',
    kurz: 'Glas, das von Grün nach Rot wechselt, wenn Licht '
        'hindurchfällt.',
    bilder: const [fbLykurgVorn, fbLykurgRot, fbLykurgGruen],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Im Glas schweben Teilchen aus Gold und Silber, rund 70 '
              'Millionstel Millimeter klein. Von vorn beleuchtet wirkt es '
              'grün, von hinten rot. Erst 1950 war sicher, dass es Glas ist '
              'und kein Edelstein.'),
    ],
    deutungen: const [
      FundDeutung(
          'Absichtliche Nanotechnik',
          'Das Ergebnis ist so eindrucksvoll, dass man an Können denkt. '
              'Es gibt einige weitere Bruchstücke solcher Gläser.',
          'Die Mengen sind winzig, 40 Teile Gold auf eine Million. Die '
              'Farben fallen jedes Mal anders aus.',
          'Unwahrscheinlich'),
      FundDeutung(
          'Ein Zufall in der Werkstatt',
          'Römisches Silber enthält oft eine Spur Gold. Auch Goldstaub '
              'von anderen Arbeiten kann ins Glas geraten sein. Die '
              'Glasmacher wussten vielleicht nicht einmal davon.',
          'Wer den Becher schnitt, nutzte die Farben gezielt: Der zornige '
              'König glüht stärker als der Rest.',
          'Gilt als wahrscheinlich'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Lycurgus Cup',
          'https://en.wikipedia.org/wiki/Lycurgus_Cup'),
    ],
  ),
  Fund(
    id: 'visby',
    titel: 'Die Linsen von Visby',
    zeit: '11. oder 12. Jahrhundert',
    kurz: 'Kristalle aus Wikingergräbern, so gut geschliffen wie moderne '
        'Optik.',
    bilder: const [fbVisbyLinse, fbVisbyKugel],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'In Gräbern auf Gotland lagen Linsen aus Bergkristall. Die '
              'beste misst 50 Millimeter und bildet fast ohne Verzerrung ab. '
              'Ihre Form kommt der nahe, die Gelehrte erst Jahrhunderte '
              'später berechneten. In Fröjel fand man 1999 eine Werkstatt für '
              'solche Stücke.'),
    ],
    deutungen: const [
      FundDeutung(
          'Teile eines Fernrohrs',
          'Mit zwei guten Linsen ließe sich eines bauen.',
          'Man fand weder Rohr noch Text.',
          'Offiziell bestritten'),
      FundDeutung(
          'Schmuck, der zufällig vergrößert',
          'Einige sitzen in Silber, die Rückseite verdeckt. So taugt die '
              'Linse nicht zum Sehen.',
          'Die genaue Form spricht für Erfahrung mit Vergrößerung. '
              'Vielleicht sind die Linsen älter als die Fassungen.',
          'Wahrscheinlich'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Visby lenses',
          'https://en.wikipedia.org/wiki/Visby_lenses'),
    ],
  ),
  Fund(
    id: 'goldhut',
    titel: 'Der Berliner Goldhut',
    zeit: '1000 bis 800 v. Chr.',
    kurz: '74 Zentimeter hoch, aus einem einzigen Stück Gold, und '
        'vielleicht ein Kalender.',
    bilder: const [fbGoldhut, fbGoldhutDetail],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          '490 Gramm Gold, im Schnitt 0,6 Millimeter dünn und in 21 Zonen '
              'verziert. Das Museum kaufte ihn 1996. Woher er stammt, weiß '
              'niemand, denn er kam aus dem Kunsthandel. Es gibt nur vier '
              'solche Hüte.'),
    ],
    deutungen: const [
      FundDeutung(
          'Ein Kalender für Sonne und Mond',
          'Zählt man die Ringe bestimmter Zonen zusammen und zieht '
              'Schaltzonen ab, kommt man auf 1597 Tage. Das sind fast genau '
              '54 Monate.',
          'Man muss dafür entscheiden, welche Muster zählen und welche '
              'nur Zierde sind.',
          'Gut begründet, nicht bewiesen'),
      FundDeutung(
          'Hut eines Priesters oder Gottes',
          'Ein Rand und Spuren der Trageweise sprechen für eine '
              'Kopfbedeckung in einem Sonnenkult.',
          'Kein Hut wurde auf einem Toten gefunden.',
          'Weithin angenommen'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Berlin Gold Hat',
          'https://en.wikipedia.org/wiki/Berlin_Gold_Hat'),
    ],
  ),
  Fund(
    id: 'dendera',
    titel: 'Die Lampe von Dendera',
    zeit: 'Relief, 1. Jahrhundert v. Chr.',
    kurz: 'Sieht aus wie eine Glühbirne. Daneben steht geschrieben, was '
        'es ist.',
    bilder: const [fbDenderaWand, fbDenderaLinks, fbDenderaRechts],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'In der Krypta des Hathor-Tempels kommt eine Schlange aus einer '
              'Lotosblüte, umgeben von einer länglichen Hülle. Die Texte '
              'daneben nennen sie den Gott Harsomtus und geben sogar Maß und '
              'Material der Kultbilder an.'),
    ],
    deutungen: const [
      FundDeutung(
          'Elektrisches Licht',
          'Die Form erinnert an eine Birne mit Glühfaden und Kabel.',
          'Die Inschrift erklärt das Bild. Reste von Glasbirnen, Draht '
              'oder Stromquellen gibt es in ganz Ägypten nicht.',
          'Offiziell bestritten'),
      FundDeutung(
          'Schöpfung der Welt',
          'Der Gott steigt als Schlange aus dem Lotos. Die Hülle steht '
              'vielleicht für den Leib der Himmelsgöttin Nut.',
          'Die genaue Bedeutung der Hülle wird noch besprochen.',
          'Durch die Texte belegt'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Dendera light',
          'https://en.wikipedia.org/wiki/Dendera_light'),
    ],
  ),
  Fund(
    id: 'heronsball',
    titel: 'Herons Dampfkugel',
    zeit: '1. Jahrhundert',
    kurz: 'Eine Dampfmaschine in Alexandria. Warum fuhr damit keine '
        'Eisenbahn?',
    bilder: const [fbAeolipileNachbau],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Heron von Alexandria beschreibt eine Kugel über einem Kessel. '
              'Dampf strömt aus zwei gebogenen Röhren und dreht sie. Schon '
              'Vitruv kannte solche Kessel. Man kann das Gerät nach dem Text '
              'nachbauen, und es läuft.'),
    ],
    deutungen: const [
      FundDeutung(
          'Ein Wunder für den Tempel',
          'Herons Zeichnung zeigt ein Gerät, das für sich allein steht. '
              'Viele andere Geräte in seinem Buch sollten im Tempel Staunen '
              'wecken.',
          'Ob man es je wirklich benutzt hat, ist nicht überliefert.',
          'Vermutet'),
      FundDeutung(
          'Ein Lehrgerät für den Wind',
          'Vitruv erklärt an solchen Kesseln, wie Hitze und Wasser Wind '
              'erzeugen.',
          'Er beschreibt keine Kugel, die sich dreht.',
          'Überliefert, aber für den einfachen Kessel'),
      FundDeutung(
          'Der verpasste Anfang der Industrie',
          'Das Prinzip ist das einer Turbine.',
          'Die Kugel hat kaum Kraft und verbraucht viel Holz. Für eine '
              'nützliche Maschine fehlten dichte Kolben und guter Stahl.',
          'Überschätzt'),
    ],
    originale: [
      archivWerk('heronsvonalexandhero', 'Herons Druckwerke, 1899',
          'Griechisch und deutsch, mit Zeichnungen vieler Automaten.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Aeolipile', 'https://en.wikipedia.org/wiki/Aeolipile'),
    ],
  ),
  Fund(
    id: 'erdbeben',
    titel: 'Zhang Hengs Erdbebenmelder',
    zeit: '132',
    kurz: 'Acht Drachen, acht Kröten, und eine Kugel fiel, als niemand '
        'etwas spürte.',
    bilder: const [fbSeismoNachbau, fbSeismoInnen],
    abschnitte: const [
      FundAbschnitt(
          'Was belegt ist',
          'Die Chronik der Späteren Han beschreibt ein Bronzegefäß am Hof '
              'in Luoyang. Bebte fern die Erde, ließ ein Drache eine Kugel in '
              'das Maul einer Kröte fallen. Das zeigte die Richtung an. '
              'Einmal meldete es ein Beben, das keiner bemerkt hatte. Tage '
              'später kam ein Bote aus dem Nordwesten.'),
      FundAbschnitt(
          'Was offen ist',
          'Das Original ist verloren. Alle Nachbauten sind Vermutungen '
              'über das Innere. Ob es die Richtung wirklich sicher anzeigen '
              'konnte, weiß man nicht.'),
    ],
    deutungen: const [
      FundDeutung(
          'Hängendes Pendel',
          'Die Chronik spricht von einer Säule im Inneren, die schwingt.',
          'Nachbauten reagieren oft auch auf andere Stöße.',
          'Vorschlag'),
      FundDeutung(
          'Stehendes Pendel',
          'Der japanische Forscher Akitsune Imamura zeigte, dass eine '
              'stehende Stange bei leichten Beben umkippt.',
          'Der Text lässt beides zu.',
          'Vorschlag'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Zhang Heng', 'https://en.wikipedia.org/wiki/Zhang_Heng'),
    ],
  ),
];
