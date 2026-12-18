// Symbol-Lexikon, Gruppe „Handzeichen und Gesten“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleHand = <Symbolzeichen>[
  Symbolzeichen(
    id: 'victory',
    name: 'Victory-Zeichen',
    weitere: ['V-Zeichen'],
    gruppe: 'hand',
    kultur: SymbolKultur.europa,
    herkunft: 'Belgien und Großbritannien, 1941',
    bedeutung:
        'Der belgische Politiker Victor de Laveleye schlug das V für Sieg '
        'und Freiheit vor, Churchill machte es berühmt. Später wurde es zum '
        'Friedensgruß.',
    heute: 'Auf Fotos weltweit.',
    wo: 'Auf Plakaten und Selbstbildern',
    erzaehlt: 'Es soll auf englische Bogenschützen von Azincourt zurückgehen, '
        'denen die Franzosen zwei Finger abschneiden wollten.',
    bekannt: 'Für diese Geschichte fehlen zeitgenössische Belege. In '
        'Großbritannien ist das V mit dem Handrücken nach vorn eine '
        'Beleidigung.',
    aehnlich: ['peace', 'daumen_hoch'],
    such: ['frieden', 'churchill', 'sieg'],
    wiki: 'Victory-Zeichen',
    wikidata: 'Q534644',
    bild: Symbolbild(
      'Churchill V sign HU 55521.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cd/Churchill_V_sign_HU_55521.jpg/500px-Churchill_V_sign_HU_55521.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Winston Churchill',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'daumen_hoch',
    name: 'Daumen hoch',
    weitere: ['Gefällt mir'],
    gruppe: 'hand',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Neuzeit',
    zeichen: '👍',
    bedeutung:
        'Der Daumen nach oben heißt heute gut oder einverstanden. In Teilen '
        'des Nahen Ostens galt er als Beleidigung.',
    heute: 'In sozialen Netzwerken und beim Trampen.',
    wo: 'Im Straßenverkehr und im Netz',
    erzaehlt: 'Im alten Rom soll Daumen hoch das Leben des Gladiators gerettet '
        'haben.',
    bekannt:
        'Überliefert ist nur der „gewendete Daumen“. Wohin er zeigte, weiß '
        'man nicht. Das heutige Bild prägte ein Gemälde von Jean-Léon '
        'Gérôme von 1872.',
    aehnlich: ['victory', 'ok_zeichen'],
    such: ['rom', 'gladiator', 'internet'],
    wiki: 'Pollice verso',
    wikidata: 'Q2741343',
    bild: Symbolbild(
      'Jean-Leon Gerome Pollice Verso (cropped2).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6d/Jean-Leon_Gerome_Pollice_Verso_%28cropped2%29.jpg/500px-Jean-Leon_Gerome_Pollice_Verso_%28cropped2%29.jpg',
      urheber: 'Jean-Léon Gérôme',
      lizenz: 'Public domain',
      zeigt: 'Ausschnitt aus Jean-Léon Gérômes Gemälde „Pollice Verso“, 1872',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'ok_zeichen',
    name: 'OK-Zeichen',
    weitere: ['Ringzeichen'],
    gruppe: 'hand',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Antike Geste, OK-Bedeutung seit dem 19. Jahrhundert',
    bedeutung:
        'Daumen und Zeigefinger bilden einen Kreis. Beim Tauchen heißt es '
        '„alles in Ordnung“, in Brasilien und der Türkei kann es '
        'beleidigen.',
    heute: 'Beim Tauchen und im Alltag.',
    wo: 'Unter Wasser und in der Küche',
    erzaehlt: 'Wer es zeigt, soll heimlich 666 meinen oder Rassist sein.',
    bekannt:
        '2017 wollten Nutzer eines Forums Medien damit hereinlegen. Danach '
        'verwendeten Rechtsextreme die Geste tatsächlich, es kommt also auf '
        'den Zusammenhang an. In der indischen Kunst ist sie die Geste des '
        'Lehrens.',
    aehnlich: ['mudra', 'zahl_666', 'daumen_hoch'],
    such: ['tauchen', 'geste', 'internet'],
    wikidata: 'Q2205649',
    bild: Symbolbild(
      'Dive-sig-ok.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/3/37/Dive-sig-ok.jpg',
      urheber: 'Mikkelbg',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'hand_hoerner',
    name: 'Gehörnte Hand',
    weitere: ['Mano cornuta', 'Pommesgabel'],
    gruppe: 'hand',
    kultur: SymbolKultur.antike,
    herkunft: 'Mittelmeerraum, Antike',
    bedeutung:
        'Zeigefinger und kleiner Finger stehen wie Hörner. In Italien wehrt '
        'die Geste nach unten den bösen Blick ab, nach oben auf jemanden '
        'gerichtet beleidigt sie.',
    heute: 'Im Heavy Metal.',
    wo: 'Auf Konzerten',
    erzaehlt: 'Musiker sollen damit dem Teufel huldigen.',
    bekannt:
        'Ronnie James Dio sagte, er habe die Geste von seiner italienischen '
        'Großmutter, die damit Unheil abwehrte. In den USA ist sie auch der '
        'Gruß der Universität von Texas.',
    aehnlich: ['nazar', 'extrem_graue_woelfe', 'baphomet'],
    such: ['metal', 'teufel', 'abwehr'],
    wiki: 'Mano cornuta',
    wikidata: 'Q859038',
    bild: Symbolbild(
      'Gesture raised fist with index and pinky lifted.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/d/d4/Gesture_raised_fist_with_index_and_pinky_lifted.jpg',
      urheber: 'Jeremykemp, Moogle516, Night Gyr',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'raute_hand',
    name: 'Raute mit den Händen',
    weitere: ['Merkel-Raute', 'Dreieckszeichen'],
    gruppe: 'hand',
    kultur: SymbolKultur.weltweit,
    herkunft: 'Neuzeit',
    bedeutung: 'Fingerspitzen berühren sich und bilden eine Raute oder ein '
        'Dreieck. Die Haltung wirkt ruhig und gesammelt.',
    heute: 'Bei Rednern und in der Musikszene, etwa bei Jay-Z.',
    wo: 'Auf Fotos und Wahlplakaten',
    erzaehlt: 'Es soll das Erkennungszeichen der Illuminaten sein.',
    bekannt:
        'Jay-Z meint damit sein Label Roc-A-Fella und den Diamanten. Angela '
        'Merkel sagte, sie habe einfach nicht gewusst, wohin mit den Armen.',
    aehnlich: ['mudra', 'auge_vorsehung', 'pareidolie'],
    such: ['merkel', 'jay-z', 'illuminaten'],
    wiki: 'Merkel-Raute',
    wikidata: 'Q14920587',
    bild: Symbolbild(
      'Angela Merkel Juli 2010 - 3zu4.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Angela_Merkel_Juli_2010_-_3zu4.jpg/500px-Angela_Merkel_Juli_2010_-_3zu4.jpg',
      urheber: 'Armin Linnartz',
      lizenz: 'CC BY-SA 3.0 de',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'gekreuzte_finger',
    name: 'Gekreuzte Finger',
    gruppe: 'hand',
    kultur: SymbolKultur.europa,
    herkunft: 'Europa, vermutlich christlicher Ursprung',
    bedeutung: 'Zeige- und Mittelfinger bilden ein kleines Kreuz, das Glück '
        'bringen soll. Hinter dem Rücken hebt es in Deutschland ein '
        'Versprechen auf.',
    heute: 'In Großbritannien und den USA wie Daumendrücken.',
    wo: 'Im Alltag',
    bekannt:
        'Dass sich verfolgte Christen so erkannten, wird oft erzählt, alte '
        'Quellen dafür fehlen.',
    aehnlich: ['kreuz_lateinisch', 'ichthys'],
    such: ['glück', 'lüge', 'daumendrücken'],
    wiki: 'Gekreuzte Finger',
    wikidata: 'Q600807',
    bild: Symbolbild(
      'Fingers Crossed.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Fingers_Crossed.jpg/500px-Fingers_Crossed.jpg',
      urheber: 'Mjt16',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'handschlag',
    name: 'Handschlag',
    weitere: ['Händedruck'],
    gruppe: 'hand',
    kultur: SymbolKultur.antike,
    herkunft: 'Griechenland, 5. Jahrhundert v. Chr. und Assyrien',
    zeichen: '🤝',
    bedeutung: 'Zwei offene Hände zeigen, dass keine Waffe darin liegt. Der '
        'Händedruck besiegelt Vertrauen und Verträge.',
    heute: 'Bei Begrüßung und Geschäft.',
    wo: 'Auf Grabsteinen, Verträgen und im Zeichen der SED',
    erzaehlt: 'Freimaurer sollen sich am Händedruck erkennen.',
    bekannt:
        'Es gibt tatsächlich Griffe der drei Grade. Sie dienen als '
        'Erkennungszeichen in der Loge, ähnlich wie Gesten in anderen '
        'Vereinen, und stehen seit dem 18. Jahrhundert in gedruckten '
        'Enthüllungsschriften. Ein Händedruck in der Öffentlichkeit sagt '
        'nichts über eine Mitgliedschaft.',
    aehnlich: ['gebo', 'zirkel_winkel', 'claddagh'],
    such: ['vertrag', 'begrüßung', 'loge'],
    wiki: 'Händeschütteln',
    wikidata: 'Q830043',
    bild: Symbolbild(
      'Hermandad - friendship.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Hermandad_-_friendship.jpg/500px-Hermandad_-_friendship.jpg',
      urheber: 'Rufino',
      lizenz: 'CC BY-SA 2.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'namaste',
    name: 'Namaste',
    weitere: ['Gefaltete Hände'],
    gruppe: 'hand',
    kultur: SymbolKultur.indien,
    herkunft: 'Indien',
    zeichen: '🙏',
    bedeutung: 'Die Hände liegen vor der Brust aneinander. Das Sanskrit-Wort '
        'bedeutet „Verbeugung vor dir“.',
    heute: 'Als Gruß in Südasien und im Yoga.',
    wo: 'In Indien und Nepal',
    bekannt:
        'Die christliche Gebetshaltung mit aneinandergelegten Händen kommt '
        'aus dem Mittelalter; so schwor man dem Lehnsherrn Treue.',
    aehnlich: ['mudra', 'om'],
    such: ['gruß', 'gebet', 'yoga'],
    wiki: 'Namaste',
    wikidata: 'Q60653',
    bild: Symbolbild(
      'Buddha anjali mudra.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Buddha_anjali_mudra.JPG/500px-Buddha_anjali_mudra.JPG',
      urheber: 'Veit Zahlaus',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'verborgene_hand',
    name: 'Hand in der Weste',
    weitere: ['Napoleon-Geste'],
    gruppe: 'hand',
    kultur: SymbolKultur.europa,
    herkunft: 'Porträtmalerei des 18. Jahrhunderts',
    bedeutung:
        'Eine Hand steckt in der Weste. Die Haltung galt als vornehm und '
        'gelassen und findet sich auf vielen Porträts.',
    heute: 'In Gemälden und Parodien.',
    wo: 'Auf Jacques-Louis Davids Bild von Napoleon 1812',
    erzaehlt: 'Sie soll zeigen, dass jemand einem Geheimbund angehört.',
    bekannt: 'Schon der griechische Redner Aischines lobte die Hand im Gewand '
        'als bescheiden. Benimmbücher des 18. Jahrhunderts empfahlen sie. '
        'Dass Napoleon Magenschmerzen hatte, ist ebenfalls nur Vermutung.',
    aehnlich: ['raute_hand', 'zirkel_winkel'],
    such: ['napoleon', 'porträt', 'geheimbund'],
    wiki: 'Hand in der Weste',
    wikidata: 'Q1175752',
    bild: Symbolbild(
      'Jacques-Louis David - The Emperor Napoleon in His Study at the Tuileries - Google Art Project.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/50/Jacques-Louis_David_-_The_Emperor_Napoleon_in_His_Study_at_the_Tuileries_-_Google_Art_Project.jpg/500px-Jacques-Louis_David_-_The_Emperor_Napoleon_in_His_Study_at_the_Tuileries_-_Google_Art_Project.jpg',
      urheber: 'Jacques-Louis David',
      lizenz: 'Public domain',
      zeigt: 'Jacques-Louis David: Napoleon in seinem Arbeitszimmer',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'schweigefinger',
    name: 'Finger auf den Lippen',
    weitere: ['Harpokrates'],
    gruppe: 'hand',
    kultur: SymbolKultur.antike,
    herkunft: 'Ägypten und Griechenland',
    bedeutung:
        'Der Finger vor dem Mund bittet um Stille. Griechen deuteten so das '
        'ägyptische Horuskind und machten es zum Gott des Schweigens.',
    heute: 'In Schulen, Bibliotheken und Krankenhäusern.',
    wo: 'An Schildern und Statuen',
    erzaehlt: 'Stars mit Finger auf den Lippen sollen auf ein Schweigegelübde '
        'hinweisen.',
    bekannt:
        'In Ägypten war der Finger am Mund einfach das Zeichen für „Kind“.',
    aehnlich: ['horusauge', 'rose'],
    such: ['stille', 'geheimnis', 'horus'],
    wiki: 'Harpokrates (griechisch-römische Zeit)',
    wikidata: 'Q787492',
    bild: Symbolbild(
      'Bronze statuette of Harpokrates MET DP20576.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/Bronze_statuette_of_Harpokrates_MET_DP20576.jpg/500px-Bronze_statuette_of_Harpokrates_MET_DP20576.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC0',
      zeigt: 'Bronzefigur des Harpokrates, Metropolitan Museum',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'segensgeste',
    name: 'Segensgeste',
    weitere: ['Benedictio'],
    gruppe: 'hand',
    kultur: SymbolKultur.christentum,
    herkunft: 'Antike Rednergeste, christlich seit dem 4. Jahrhundert',
    bedeutung:
        'Zwei oder drei Finger sind gestreckt. Zwei stehen für die beiden '
        'Naturen Christi, drei für die Dreifaltigkeit.',
    heute: 'Bei Segen und auf Ikonen.',
    wo: 'In Kirchen',
    erzaehlt:
        '„Zwei Finger hoch“ soll ein Geheimgruß sein: wie oben, so unten.',
    bekannt: 'Römische Redner hielten die Hand ähnlich, um Aufmerksamkeit zu '
        'bekommen. Die Kirche übernahm die Geste.',
    aehnlich: ['mudra', 'kreuz_lateinisch', 'baphomet'],
    such: ['segen', 'ikone', 'finger'],
    wiki: 'Segen',
    wikidata: 'Q626510',
    bild: Symbolbild(
      'Feofan Blessing.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/5/51/Feofan_Blessing.jpg',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'vulkanier',
    name: 'Vulkanischer Gruß',
    weitere: ['Segen der Kohanim'],
    gruppe: 'hand',
    kultur: SymbolKultur.judentum,
    herkunft: 'Jüdischer Priestersegen, im Fernsehen seit 1967',
    bedeutung:
        'Ring- und Mittelfinger sind gespreizt. Leonard Nimoy kannte die '
        'Haltung aus der Synagoge und nahm sie für die Figur Spock.',
    heute: 'Bei Fans von „Star Trek“ und im jüdischen Segen.',
    wo: 'Auf jüdischen Grabsteinen von Priesterfamilien',
    bekannt: 'Die Hände formen den hebräischen Buchstaben Schin, den Anfang '
        'eines Gottesnamens.',
    aehnlich: ['segensgeste', 'davidstern'],
    such: ['star trek', 'spock', 'synagoge'],
    wikidata: 'Q1529436',
    bild: Symbolbild(
      'Leonard Nimoy, 2011, ST Con-2 C.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Leonard_Nimoy%2C_2011%2C_ST_Con-2_C.jpg/500px-Leonard_Nimoy%2C_2011%2C_ST_Con-2_C.jpg',
      urheber: 'Beth Madison derivative work: Lämpel',
      lizenz: 'CC BY 2.0',
      foto: true,
      gross: true,
    ),
  ),
];
