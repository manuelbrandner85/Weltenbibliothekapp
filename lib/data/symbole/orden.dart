// Symbol-Lexikon, Gruppe „Orden und Ritter“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleOrden = <Symbolzeichen>[
  Symbolzeichen(
    id: 'templerkreuz',
    name: 'Templerkreuz',
    weitere: ['Rotes Tatzenkreuz'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Templerorden, seit 1147',
    bedeutung:
        'Das rote Kreuz auf weißem Mantel verlieh der Papst dem Orden. Rot '
        'stand für die Bereitschaft, das Leben zu geben.',
    heute: 'In Romanen, Filmen und Vereinen.',
    wo: 'In Tomar in Portugal und an Templerkirchen',
    erzaehlt: 'Die Templer sollen einen Schatz und den Heiligen Gral versteckt '
        'haben und in den Freimaurern weiterleben.',
    bekannt: '1307 ließ der hoch verschuldete König Philipp IV. sie verhaften, '
        '1312 löste der Papst den Orden auf. Ein Fortbestehen bis zu den '
        'Logen ist nicht belegt.',
    aehnlich: ['johanniterkreuz', 'eisernes_kreuz', 'baphomet'],
    such: ['templer', 'kreuzzug', 'gral'],
    wiki: 'Templerorden',
    wikidata: 'Q41300',
    bild: Symbolbild(
      'Cross of the Knights Templar.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fa/Cross_of_the_Knights_Templar.svg/500px-Cross_of_the_Knights_Templar.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'johanniterkreuz',
    name: 'Johanniterkreuz',
    weitere: ['Malteserkreuz'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Johanniterorden, heutige Form seit dem 16. Jahrhundert',
    bedeutung:
        'Die acht Spitzen werden auf die acht Seligpreisungen oder die acht '
        'Zungen des Ordens bezogen.',
    heute: 'Zeichen von Johannitern, Maltesern und vielen Rettungsdiensten.',
    wo: 'Auf Krankenwagen und Uniformen',
    bekannt: 'Auf Malta steht das Kreuz auf den Euromünzen.',
    aehnlich: ['templerkreuz', 'rotes_kreuz'],
    such: ['malta', 'rettung', 'acht'],
    wiki: 'Malteserkreuz',
    wikidata: 'Q225937',
    bild: Symbolbild(
      'Old Jerusalem Order of St. John Hospice Maltese cross.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/04/Old_Jerusalem_Order_of_St._John_Hospice_Maltese_cross.jpg/500px-Old_Jerusalem_Order_of_St._John_Hospice_Maltese_cross.jpg',
      urheber: 'Utilisateur:Djampa - User:Djampa',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Hospiz des Johanniterordens in der Altstadt von Jerusalem',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Malteserkreuz.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Malteserkreuz.svg/500px-Malteserkreuz.svg.png',
      urheber: 'Madden',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'deutschordenskreuz',
    name: 'Deutschordenskreuz',
    weitere: ['Schwarzes Kreuz'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Deutscher Orden, gegründet 1190 vor Akkon',
    bedeutung: 'Das schwarze Kreuz auf weißem Grund gehörte den Rittern, die '
        'später Preußen beherrschten. Der Orden besteht heute als '
        'katholische Gemeinschaft.',
    heute: 'Im Orden und in Museen.',
    wo: 'Auf der Marienburg',
    aehnlich: ['eisernes_kreuz', 'templerkreuz'],
    such: ['preußen', 'ritter'],
    wiki: 'Deutscher Orden',
    wikidata: 'Q48189',
    bild: Symbolbild(
      'Deutscher Orden- Ludwig von Erlichshausen - Münzkabinett, Berlin - 5519970.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Deutscher_Orden-_Ludwig_von_Erlichshausen_-_M%C3%BCnzkabinett%2C_Berlin_-_5519970.jpg/500px-Deutscher_Orden-_Ludwig_von_Erlichshausen_-_M%C3%BCnzkabinett%2C_Berlin_-_5519970.jpg',
      urheber: 'Reinhard Saczewski',
      lizenz: 'Public domain',
      zeigt: 'Münze des Hochmeisters Ludwig von Erlichshausen, 15. Jahrhundert',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Crux Ordis Teutonicorum.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/31/Crux_Ordis_Teutonicorum.svg/500px-Crux_Ordis_Teutonicorum.svg.png',
      urheber: 'David Liuzzo',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'eisernes_kreuz',
    name: 'Eisernes Kreuz',
    weitere: ['EK'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Preußen, gestiftet 1813',
    bedeutung:
        'König Friedrich Wilhelm III. stiftete es für Soldaten aller Ränge '
        'im Krieg gegen Napoleon. Karl Friedrich Schinkel zeichnete die '
        'Form.',
    heute: 'Hoheitszeichen der Bundeswehr.',
    wo: 'Auf Fahrzeugen der Bundeswehr und Denkmälern',
    erzaehlt: 'Es soll ein Nazi-Symbol sein.',
    bekannt: 'Es ist älter und als Form erlaubt. Verboten ist die Fassung von '
        '1939 mit Hakenkreuz in der Mitte.',
    aehnlich: ['deutschordenskreuz', 'johanniterkreuz'],
    such: ['preußen', 'bundeswehr', 'orden'],
    wiki: 'Eisernes Kreuz',
    wikidata: 'Q154554',
    bild: Symbolbild(
      'Decoration, military (AM 768518-4).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/08/Decoration%2C_military_%28AM_768518-4%29.jpg/500px-Decoration%2C_military_%28AM_768518-4%29.jpg',
      urheber: 'not researched',
      lizenz: 'CC BY 4.0',
      zeigt:
          'Eisernes Kreuz 2. Klasse aus dem Ersten Weltkrieg, Auckland Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Bundeswehr Iron Cross emblem 1984.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cf/Bundeswehr_Iron_Cross_emblem_1984.svg/500px-Bundeswehr_Iron_Cross_emblem_1984.svg.png',
      urheber: 'Marseille77',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'rosenkreuz',
    name: 'Rosenkreuz',
    weitere: ['Rose auf dem Kreuz'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Rosenkreuzer-Schriften, 1614 bis 1616',
    bedeutung:
        'Die Rose blüht in der Mitte des Kreuzes. Sie steht für den Geist, '
        'der sich im Leiden oder im Stoff entfaltet.',
    heute: 'Bei Gemeinschaften, die sich Rosenkreuzer nennen.',
    wo: 'In Büchern, Tempeln und Gärten',
    erzaehlt:
        'Ein Ritter Christian Rosenkreuz soll den Orden um 1400 gegründet '
        'haben.',
    bekannt: 'Die Gestalt ist erfunden. Johann Valentin Andreae nannte seine '
        '„Chymische Hochzeit“ später selbst ein Spiel.',
    aehnlich: ['rose', 'kreuz_lateinisch', 'lutherrose'],
    such: ['geheimbund', 'rose', 'andreae'],
    wiki: 'Rosenkreuzer',
    wikidata: 'Q7370143',
    bild: Symbolbild(
      'Medal, lodge (AM 2001.25.624-1).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Medal%2C_lodge_%28AM_2001.25.624-1%29.jpg/500px-Medal%2C_lodge_%28AM_2001.25.624-1%29.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 4.0',
      zeigt: 'Abzeichen des 18. Grades, Auckland Museum',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Rosy Cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Rosy_Cross.svg/500px-Rosy_Cross.svg.png',
      urheber: 'PapaRappa97',
      lizenz: 'CC BY-SA 4.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lutherrose',
    name: 'Lutherrose',
    gruppe: 'orden',
    kultur: SymbolKultur.christentum,
    herkunft: 'Martin Luther, 1530',
    bedeutung:
        'Ein schwarzes Kreuz liegt in rotem Herzen auf weißer Rose, umgeben '
        'von Blau und einem goldenen Ring. Luther erklärte jedes Teil '
        'selbst in einem Brief.',
    heute: 'Zeichen lutherischer Kirchen.',
    wo: 'In Wittenberg, Eisenach und vielen Wappen',
    aehnlich: ['rosenkreuz', 'herz', 'rose'],
    such: ['luther', 'siegel', 'reformation'],
    wiki: 'Lutherrose',
    wikidata: 'Q568848',
    bild: Symbolbild(
      'Berlin Cathedral - Western facade - Luther Rose.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/71/Berlin_Cathedral_-_Western_facade_-_Luther_Rose.jpg/500px-Berlin_Cathedral_-_Western_facade_-_Luther_Rose.jpg',
      urheber: 'Bastique',
      lizenz: 'CC BY 4.0',
      zeigt: 'Mosaik an der Westfassade des Berliner Doms, 1905',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Lutherrose.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Lutherrose.svg/500px-Lutherrose.svg.png',
      urheber: 'Jed',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'goldenes_vlies',
    name: 'Orden vom Goldenen Vlies',
    weitere: ['Widderfell'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Burgund, gestiftet 1430 von Philipp dem Guten',
    bedeutung:
        'Ein goldenes Widderfell hängt an einer Kette aus Feuerstählen. Es '
        'erinnert an die Sage von Jason.',
    heute: 'Als Hausorden in Spanien und bei den Habsburgern.',
    wo: 'Auf Porträts und Wappen',
    aehnlich: ['widder', 'krone'],
    such: ['habsburg', 'jason', 'kette'],
    wiki: 'Orden vom Goldenen Vlies',
    wikidata: 'Q465774',
    bild: Symbolbild(
      'Order of the Golden Fleece AEA Collections.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Order_of_the_Golden_Fleece_AEA_Collections.jpg/500px-Order_of_the_Golden_Fleece_AEA_Collections.jpg',
      urheber: 'Alexeinikolayevichromanov',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'drachenorden',
    name: 'Drachenorden',
    weitere: ['Societas Draconistarum'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Ungarn, 1408, Kaiser Sigismund',
    bedeutung:
        'Ein Drache mit dem Schwanz um den Hals stand für den Sieg über die '
        'Feinde des Glaubens.',
    heute: 'In Museen und Vampirgeschichten.',
    wo: 'In Wappen und an Kirchen',
    erzaehlt: 'Von ihm kommt der Name Dracula.',
    bekannt: 'Das stimmt: Vlad II. gehörte dem Orden an und hieß Dracul, sein '
        'Sohn daher Drăculea. Blut trank er nach allem, was bekannt ist, '
        'nicht.',
    aehnlich: ['drache', 'ouroboros'],
    such: ['dracula', 'ungarn', 'ritter'],
    wiki: 'Drachenorden',
    wikidata: 'Q725095',
    bild: Symbolbild(
      'Order of the Dragon. Reconstruction in Trakai Island Castle museum, Lithuania.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Order_of_the_Dragon._Reconstruction_in_Trakai_Island_Castle_museum%2C_Lithuania.jpg/500px-Order_of_the_Dragon._Reconstruction_in_Trakai_Island_Castle_museum%2C_Lithuania.jpg',
      urheber: 'Zilvinasmaigys',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Nachbildung des Ordenszeichens, Burgmuseum Trakai, Litauen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Insignia Hungary Order Ordo Draconum History.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/63/Insignia_Hungary_Order_Ordo_Draconum_History.svg/500px-Insignia_Hungary_Order_Ordo_Draconum_History.svg.png',
      urheber: 'Madboy74',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'skull_and_bones',
    name: 'Skull and Bones',
    weitere: ['Schädel mit 322'],
    gruppe: 'orden',
    kultur: SymbolKultur.amerika,
    herkunft: 'Universität Yale, gegründet 1832',
    zeichen: '☠',
    asset: 'assets/images/icons3d/cab_skull.webp',
    bedeutung:
        'Schädel, gekreuzte Knochen und die Zahl 322 sind das Zeichen einer '
        'Studentenverbindung. Jedes Jahr werden 15 neue Mitglieder gewählt.',
    heute: 'In Yale.',
    wo: 'Am fensterlosen Haus „The Tomb“ in New Haven',
    erzaehlt:
        'Der Bund soll die Welt beherrschen, und im Haus soll der Schädel '
        'Geronimos liegen.',
    bekannt: 'Mehrere Präsidenten gehörten ihm an, 2004 traten mit Bush und '
        'Kerry zwei Mitglieder gegeneinander an. Das zeigt Nähe unter '
        'Eliten. Eine Weltlenkung und Geronimos Schädel sind nicht belegt.',
    aehnlich: ['totenkopf_loge', 'totenkopf', 'bohemian_grove'],
    such: ['yale', '322', 'bush'],
    wiki: 'Skull & Bones',
    wikidata: 'Q195604',
    bild: Symbolbild(
      'Skull and Bones tomb.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Skull_and_Bones_tomb.jpg/500px-Skull_and_Bones_tomb.jpg',
      urheber: 'Detroit Publishing Co.',
      lizenz: 'Public domain',
      zeigt: 'Haus der Verbindung in New Haven, USA, genannt „the Tomb“',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Bones logo.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/4/41/Bones_logo.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
    ),
  ),
  Symbolzeichen(
    id: 'illuminaten_eule',
    name: 'Eule der Minerva',
    weitere: ['Zeichen der Illuminaten'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'Ingolstadt, Adam Weishaupt, 1776',
    zeichen: '🦉',
    asset: 'assets/images/icons3d/cab_owl.webp',
    bedeutung:
        'Die Eule auf einem Buch war das Abzeichen der unteren Stufen des '
        'Ordens. Sie steht für Weisheit. Der Bund wollte Vernunft gegen '
        'Fürsten und Kirche stärken.',
    heute: 'In Museen und Verschwörungserzählungen.',
    wo: 'In Ingolstadt',
    erzaehlt: 'Der Orden soll weiterbestehen und Regierungen lenken.',
    bekannt:
        'Kurfürst Karl Theodor verbot ihn 1784 und 1785, danach zerfiel er. '
        'Nachweise für ein Fortbestehen gibt es nicht. Spätere Gruppen '
        'nahmen nur den Namen an.',
    aehnlich: ['auge_vorsehung', 'eule', 'pyramide_dollar'],
    such: ['weishaupt', 'geheimbund', 'bayern'],
    wiki: 'Illuminatenorden',
    wikidata: 'Q133957',
    bild: Symbolbild(
      'Minerval insignia.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/16/Minerval_insignia.png/500px-Minerval_insignia.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Abzeichen aus dem Buch „Das verbesserte System der Illuminaten“',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'hosenband',
    name: 'Hosenbandorden',
    weitere: ['Order of the Garter'],
    gruppe: 'orden',
    kultur: SymbolKultur.europa,
    herkunft: 'England, Eduard III., 1348',
    bedeutung: 'Ein blaues Band trägt die Worte: Ein Schelm, wer Böses dabei '
        'denkt. Es ist der höchste Orden Englands.',
    heute: 'Im britischen Wappen.',
    wo: 'Auf Schloss Windsor',
    erzaehlt: 'Der König soll das heruntergefallene Strumpfband einer Gräfin '
        'aufgehoben haben.',
    bekannt: 'Die Geschichte ist erst viel später aufgeschrieben worden.',
    aehnlich: ['krone', 'lilie'],
    such: ['england', 'könig', 'windsor'],
    wiki: 'Hosenbandorden',
    wikidata: 'Q215248',
    bild: Symbolbild(
      'Order of the Garter badge (United Kingdom) - Tallinn Museum of Orders.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/09/Order_of_the_Garter_badge_%28United_Kingdom%29_-_Tallinn_Museum_of_Orders.jpg/500px-Order_of_the_Garter_badge_%28United_Kingdom%29_-_Tallinn_Museum_of_Orders.jpg',
      urheber: 'Borodun',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Abzeichen des Ordens, Ordensmuseum Tallinn',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Arms of the Most Noble Order of the Garter.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/aa/Arms_of_the_Most_Noble_Order_of_the_Garter.svg/500px-Arms_of_the_Most_Noble_Order_of_the_Garter.svg.png',
      urheber: 'Sodacan',
      lizenz: 'CC BY-SA 3.0',
      gross: true,
    ),
  ),
];
