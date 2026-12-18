// Symbol-Lexikon, Gruppe „Christentum“. Eigene Texte; Titel und Wikidata-Nummern sind
// gegen Wikipedia und Wikidata geprüft, Bilder von Wikimedia Commons.

import 'symbol_modell.dart';

const symboleChristentum = <Symbolzeichen>[
  Symbolzeichen(
    id: 'kreuz_lateinisch',
    name: 'Lateinisches Kreuz',
    weitere: ['Kreuz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft:
        'Römisches Reich, als christliches Zeichen seit dem 4. Jahrhundert '
        'verbreitet',
    zeichen: '✝',
    asset: 'assets/images/icons3d/cross.webp',
    bedeutung: 'Das Kreuz erinnert an die Hinrichtung Jesu und zugleich an die '
        'Auferstehung. Es steht für Leiden, Erlösung und den christlichen '
        'Glauben.',
    heute: 'Wichtigstes Zeichen der Christenheit.',
    wo: 'In Kirchen, auf Gräbern, Gipfeln und Schmuck',
    erzaehlt: 'Das Kreuz soll ein heidnisches Zeichen des Gottes Tammuz sein.',
    bekannt: 'Kreuzformen gibt es in vielen Kulturen. Für die Herkunft von '
        'Tammuz, verbreitet durch ein Buch des 19. Jahrhunderts, fehlen '
        'Belege.',
    aehnlich: ['kreuz_umgekehrt', 'kreuz_orthodox', 'keltenkreuz'],
    such: ['jesus', 'glaube', 'auferstehung'],
    wiki: 'Kreuz (Christentum)',
    wikidata: 'Q392371',
    bild: Symbolbild(
      'Aachen Germany Domschatz Cross-of-Lothair-01.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Aachen_Germany_Domschatz_Cross-of-Lothair-01.jpg/500px-Aachen_Germany_Domschatz_Cross-of-Lothair-01.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Lotharkreuz, um 1000, Domschatz Aachen',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Christian cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/87/Christian_cross.svg/500px-Christian_cross.svg.png',
      urheber: 'Boris23 ( talk · contribs )',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kreuz_umgekehrt',
    name: 'Petruskreuz',
    weitere: ['Umgekehrtes Kreuz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Überlieferung zum Tod des Apostels Petrus',
    bedeutung:
        'Petrus wollte nach der Überlieferung kopfüber gekreuzigt werden, '
        'weil er sich nicht wert fand, wie Jesus zu sterben. Das umgekehrte '
        'Kreuz steht deshalb für Demut.',
    heute: 'In der Kirche für Petrus, in Horrorfilmen und Metal als '
        'Gegenzeichen.',
    wo: 'An Petruskirchen und am Papstthron',
    erzaehlt: 'Als Papst Johannes Paul II. im Jahr 2000 vor einem umgekehrten '
        'Kreuz saß, hieß es, das beweise Satanismus im Vatikan.',
    bekannt:
        'Der Stuhl trug das Petruskreuz, weil der Papst als Nachfolger des '
        'Petrus gilt.',
    aehnlich: ['kreuz_lateinisch', 'schluessel_petri', 'leviathankreuz'],
    such: ['petrus', 'papst', 'demut'],
    wiki: 'Petruskreuz',
    wikidata: 'Q611126',
    bild: Symbolbild(
      'Martirio di San Pietro September 2015-1a.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/Martirio_di_San_Pietro_September_2015-1a.jpg/500px-Martirio_di_San_Pietro_September_2015-1a.jpg',
      urheber: 'Caravaggio',
      lizenz: 'Public domain',
      zeigt: 'Caravaggio: Kreuzigung des Petrus, Santa Maria del Popolo, Rom',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Peter\'s Cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/Peter%27s_Cross.svg/500px-Peter%27s_Cross.svg.png',
      urheber: 'Fibonacci and Conscious',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'kreuz_orthodox',
    name: 'Orthodoxes Kreuz',
    weitere: ['Russisches Kreuz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Byzanz und Russland',
    zeichen: '☦',
    asset: 'assets/images/icons3d/orthodox_cross.webp',
    bedeutung:
        'Oben steht der Balken für die Inschrift, unten der schräge für das '
        'Fußbrett. Das Ende, das nach oben zeigt, wird auf den guten '
        'Schächer bezogen.',
    heute: 'Zeichen der russisch-orthodoxen und anderer Kirchen.',
    wo: 'Auf Kuppeln und Gräbern',
    aehnlich: ['kreuz_lateinisch', 'patriarchenkreuz'],
    such: ['russland', 'byzanz', 'kirche'],
    wiki: 'Kreuz (Christentum)',
    wikidata: 'Q1706350',
    bild: Symbolbild(
      'St. Innocent of Moscow Russian Orthodox Church\'s dome and cross in Carol Stream, Illinois.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9d/St._Innocent_of_Moscow_Russian_Orthodox_Church%27s_dome_and_cross_in_Carol_Stream%2C_Illinois.jpg/500px-St._Innocent_of_Moscow_Russian_Orthodox_Church%27s_dome_and_cross_in_Carol_Stream%2C_Illinois.jpg',
      urheber: 'Daniel X. O\'Neil from USA',
      lizenz: 'CC BY 2.0',
      zeigt: 'Kuppelkreuz einer russisch-orthodoxen Kirche in Illinois, USA',
      foto: true,
    ),
    zeichnung: Symbolbild(
      'East-Ortho-cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/East-Ortho-cross.svg/500px-East-Ortho-cross.svg.png',
      urheber: 'njk92',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'patriarchenkreuz',
    name: 'Patriarchenkreuz',
    weitere: ['Lothringer Kreuz', 'Doppelkreuz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Byzanz, seit dem frühen Mittelalter',
    bedeutung:
        'Das Kreuz mit zwei Querbalken gehört Erzbischöfen und Patriarchen. '
        'Als Lothringer Kreuz wurde es Zeichen des Freien Frankreich unter '
        'de Gaulle.',
    heute: 'In den Wappen der Slowakei und Ungarns.',
    wo: 'Auf Wappen und Denkmälern',
    erzaehlt: 'Das Doppelkreuz auf der Kekspackung von Nabisco oder auf Exxon '
        'gilt manchen als Geheimzeichen.',
    bekannt: 'Firmen und Druckereien nutzen die Form seit langem als Schmuck '
        'oder Marke. Ein geheimer Sinn ist nicht belegt.',
    aehnlich: ['kreuz_orthodox', 'kreuz_lateinisch'],
    such: ['lothringen', 'bischof', 'slowakei'],
    wiki: 'Patriarchenkreuz',
    wikidata: 'Q754317',
    bild: Symbolbild(
      'Reliquary True Cross MNMA Cl7651.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Reliquary_True_Cross_MNMA_Cl7651.jpg/500px-Reliquary_True_Cross_MNMA_Cl7651.jpg',
      urheber: 'Unbekannt',
      lizenz: 'CC BY 3.0',
      zeigt: 'Reliquiar für das Kreuz Christi aus Frankreich, Musée de Cluny',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Patriarchal cross.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2e/Patriarchal_cross.svg/500px-Patriarchal_cross.svg.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'jerusalemkreuz',
    name: 'Jerusalemkreuz',
    weitere: ['Kreuzfahrerkreuz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Königreich Jerusalem, seit dem 12. und 13. Jahrhundert',
    bedeutung: 'Ein großes Kreuz ist von vier kleinen umgeben. Die fünf Kreuze '
        'werden als die Wunden Christi oder als Verkündung in alle vier '
        'Himmelsrichtungen gedeutet.',
    heute: 'Wappen der Franziskaner im Heiligen Land, Vorbild der Flagge '
        'Georgiens.',
    wo: 'In Jerusalem und auf Pilgerandenken',
    aehnlich: ['templerkreuz', 'kreuz_lateinisch'],
    such: ['kreuzzug', 'georgien'],
    wiki: 'Jerusalemkreuz',
    wikidata: 'Q387268',
    bild: Symbolbild(
      'The 5th station of the Cross (Jerusalem, 2013) (8683269092).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/The_5th_station_of_the_Cross_%28Jerusalem%2C_2013%29_%288683269092%29.jpg/500px-The_5th_station_of_the_Cross_%28Jerusalem%2C_2013%29_%288683269092%29.jpg',
      urheber: 'Paul Arps from The Netherlands',
      lizenz: 'CC BY 2.0',
      zeigt: 'Steinrelief mit dem Kreuz und dem Zeichen der Franziskaner',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Jerusalem Cross 2.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5f/Jerusalem_Cross_2.svg/500px-Jerusalem_Cross_2.svg.png',
      urheber: 'Amit6',
      lizenz: 'CC BY 3.0',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'chi_rho',
    name: 'Christusmonogramm',
    weitere: ['Chi-Rho', 'Konstantinisches Kreuz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Römisches Reich, seit dem frühen 4. Jahrhundert',
    zeichen: '☧',
    asset: 'assets/images/icons3d/chi_rho.webp',
    bedeutung: 'Die griechischen Buchstaben X und P sind die ersten von '
        '„Christus“. Kaiser Konstantin soll das Zeichen 312 vor der '
        'Schlacht an der Milvischen Brücke gesehen haben.',
    heute: 'In Kirchen und auf Gewändern.',
    wo: 'Auf Sarkophagen, Osterkerzen und Messgewändern',
    erzaehlt: '„In diesem Zeichen wirst du siegen“ soll am Himmel gestanden '
        'haben.',
    bekannt: 'Die beiden frühen Berichte, Laktanz und Eusebius, weichen '
        'voneinander ab: einmal ein Traum, einmal ein Himmelszeichen.',
    aehnlich: ['omega', 'ichthys', 'ihs'],
    such: ['konstantin', 'christus', 'griechisch'],
    wiki: 'Christusmonogramm',
    wikidata: 'Q151970',
    bild: Symbolbild(
      'Rom, Domitilla-Katakomben, Steintafel mit Inschrift, Alpha und Omega und Christussymbol Chi Rho.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Rom%2C_Domitilla-Katakomben%2C_Steintafel_mit_Inschrift%2C_Alpha_und_Omega_und_Christussymbol_Chi_Rho.jpg/500px-Rom%2C_Domitilla-Katakomben%2C_Steintafel_mit_Inschrift%2C_Alpha_und_Omega_und_Christussymbol_Chi_Rho.jpg',
      urheber: 'Dnalor 01',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Steintafel aus den Domitilla-Katakomben, Rom',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'ihs',
    name: 'IHS',
    weitere: ['Jesusmonogramm'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Griechische Handschriften, verbreitet im 15. Jahrhundert',
    bedeutung:
        'Es sind die ersten drei griechischen Buchstaben des Namens Jesus. '
        'Bernhardin von Siena verbreitete das Zeichen im Strahlenkranz.',
    heute: 'Emblem der Jesuiten und auf Hostien.',
    wo: 'In Kirchen und im Wappen von Papst Franziskus',
    erzaehlt: 'IHS soll für „Isis, Horus, Seth“ stehen.',
    bekannt:
        'Die Buchstaben Iota, Eta, Sigma sind als Kürzel für Jesus schon in '
        'frühen Bibelhandschriften belegt.',
    aehnlich: ['chi_rho', 'omega'],
    such: ['jesuiten', 'jesus', 'hostie'],
    wiki: 'IHS',
    wikidata: 'Q1141808',
    bild: Symbolbild(
      'IHS with cross.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f8/IHS_with_cross.jpg/500px-IHS_with_cross.jpg',
      urheber: 'user:AnonMoos (changes by Rabanus Flavus',
      lizenz: 'CC0',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'ichthys',
    name: 'Fisch',
    weitere: ['Ichthys'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Frühes Christentum, seit dem 2. Jahrhundert',
    bedeutung:
        'Das griechische Wort für Fisch ergibt die Anfangsbuchstaben von '
        '„Jesus Christus, Gottes Sohn, Erlöser“.',
    heute: 'Als Aufkleber an Autos.',
    wo: 'In Katakomben und auf Autos',
    erzaehlt: 'Verfolgte Christen sollen sich erkannt haben, indem jeder einen '
        'Bogen des Fisches in den Sand zeichnete.',
    bekannt:
        'Die Geschichte ist bekannt, aber antike Quellen dafür fehlen. Den '
        'Fisch selbst zeigen Katakombenbilder.',
    aehnlich: ['chi_rho', 'fische', 'vesica_piscis'],
    such: ['fisch', 'katakomben', 'jesus'],
    wikidata: 'Q211751',
    bild: Symbolbild(
      'Ephesus IchthysCrop.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Ephesus_IchthysCrop.jpg/500px-Ephesus_IchthysCrop.jpg',
      urheber: 'User:Mufunyo',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Inschrift in Ephesos, Türkei',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Ichthus.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/Ichthus.svg/500px-Ichthus.svg.png',
      urheber: 'Fibonacci',
      lizenz: 'Public domain',
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'auge_vorsehung',
    name: 'Auge der Vorsehung',
    weitere: ['Allsehendes Auge', 'Auge Gottes'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Christliche Kunst seit der Renaissance, im Dreieck seit dem 17. '
        'Jahrhundert',
    zeichen: '👁',
    bedeutung:
        'Das Auge im Dreieck steht für Gott, der alles sieht und für die '
        'Menschen sorgt. Das Dreieck bedeutet die Dreifaltigkeit. Für '
        'Kritiker wurde es zum Bild der Überwachung.',
    heute: 'In Kirchen, Logen und auf der Ein-Dollar-Note.',
    wo: 'Über Altären, etwa im Aachener Dom, und an Häusern',
    erzaehlt:
        'Es soll das Zeichen der Illuminaten sein, das sie auf den Dollar '
        'gesetzt haben.',
    bekannt: 'Der Illuminatenorden von 1776 hatte als Zeichen die Eule der '
        'Minerva. Das Auge auf dem Siegel der USA wurde 1782 beschlossen '
        'und ist kein Freimaurerzeichen. Vorgeschlagen hatte es 1776 der '
        'Zeichner Pierre Eugène du Simitière. Von den Beteiligten war nur '
        'Benjamin Franklin Freimaurer, und sein Entwurf wurde nicht '
        'übernommen. Logen verwenden das Auge erst seit dem Ende des 18. '
        'Jahrhunderts allgemein, als Bild für Gott, der alles sieht.',
    aehnlich: ['pyramide_dollar', 'horusauge', 'illuminaten_eule'],
    such: [
      'dreieck',
      'illuminaten',
      'freimaurer',
      'überwachung',
      'dreifaltigkeit'
    ],
    wiki: 'Auge der Vorsehung',
    wikidata: 'Q285268',
    bild: Symbolbild(
      'All Seeing Eye in St.Nikola Church in Kumanovo.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bb/All_Seeing_Eye_in_St.Nikola_Church_in_Kumanovo.jpg/500px-All_Seeing_Eye_in_St.Nikola_Church_in_Kumanovo.jpg',
      urheber: 'Neofitt',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Deckenbild in der Nikolauskirche von Kumanovo, Nordmazedonien',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'taube',
    name: 'Taube',
    weitere: ['Heiliger Geist'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Bibel, Arche Noah und Taufe Jesu',
    zeichen: '🕊',
    asset: 'assets/images/icons3d/cab_dove.webp',
    bedeutung:
        'Die Taube brachte Noah einen Ölzweig zurück. Bei der Taufe Jesu '
        'steht sie für den Heiligen Geist. In der Antike gehörte sie der '
        'Liebesgöttin.',
    heute: 'Zeichen für Frieden.',
    wo: 'In Kirchen, auf Trauerkarten und Plakaten',
    bekannt: 'Als Friedenszeichen wurde sie 1949 durch Pablo Picassos Plakat '
        'weltweit bekannt.',
    aehnlich: ['friedenstaube', 'oelzweig'],
    such: ['frieden', 'geist', 'noah'],
    wikidata: 'Q1367208',
    bild: Symbolbild(
      'Holy Spirit stained-glass window (Cathedra Petri).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cd/Holy_Spirit_stained-glass_window_%28Cathedra_Petri%29.jpg/500px-Holy_Spirit_stained-glass_window_%28Cathedra_Petri%29.jpg',
      urheber: 'Wilfredo Rodríguez (Wilfredor)',
      lizenz: 'CC0',
      zeigt: 'Fenster von Gian Lorenzo Bernini im Petersdom, um 1660',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lamm',
    name: 'Lamm Gottes',
    weitere: ['Agnus Dei', 'Osterlamm'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Bibel, christliche Kunst seit der Spätantike',
    bedeutung: 'Das Lamm mit Kreuzfahne steht für Jesus, der sich opfert und '
        'siegt. Es knüpft an das Passahlamm an.',
    heute: 'Als Gebäck zu Ostern und in Wappen.',
    wo: 'Auf Altären, in Wappen und als Kuchenform',
    aehnlich: ['kreuz_lateinisch', 'ostereier'],
    such: ['ostern', 'opfer', 'schaf'],
    wiki: 'Agnus Dei',
    wikidata: 'Q201171',
    bild: Symbolbild(
      '08. Jahrhundert circa, Tympanon-Rest in der Kirche St. Alexandri in Eldagsen (Region Hannover). Das Lamm Gottes bezwingt den geflügelten Lindwurm.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3a/08._Jahrhundert_circa%2C_Tympanon-Rest_in_der_Kirche_St._Alexandri_in_Eldagsen_%28Region_Hannover%29._Das_Lamm_Gottes_bezwingt_den_gefl%C3%BCgelten_Lindwurm.jpg/500px-08._Jahrhundert_circa%2C_Tympanon-Rest_in_der_Kirche_St._Alexandri_in_Eldagsen_%28Region_Hannover%29._Das_Lamm_Gottes_bezwingt_den_gefl%C3%BCgelten_Lindwurm.jpg',
      urheber: 'Foto: Bernd Schwabe in Hannover',
      lizenz: 'CC BY-SA 4.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'anker_kreuz',
    name: 'Ankerkreuz',
    weitere: ['Anker der Hoffnung'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Frühes Christentum',
    zeichen: '⚓',
    asset: 'assets/images/icons3d/cab_anchor.webp',
    bedeutung: 'Der Anker hält das Schiff im Sturm. Im Hebräerbrief ist er ein '
        'Bild für die Hoffnung.',
    heute: 'Zeichen für Hoffnung, Halt und Seefahrt.',
    wo: 'In Katakomben, auf Tätowierungen und an Häfen',
    aehnlich: ['herz', 'kreuz_lateinisch', 'kompassrose'],
    such: ['hoffnung', 'seefahrt'],
    wiki: 'Anker',
    wikidata: 'Q168432',
    bild: Symbolbild(
      'Catholic Encyclopedia - Anchor - 1.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/26/Catholic_Encyclopedia_-_Anchor_-_1.png/500px-Catholic_Encyclopedia_-_Anchor_-_1.png',
      urheber: 'Unbekannt',
      lizenz: 'Public domain',
      zeigt: 'Bruchstück einer Grabplatte aus der Domitilla-Katakombe, Rom',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'schluessel_petri',
    name: 'Schlüssel Petri',
    weitere: ['Himmelsschlüssel'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Matthäusevangelium 16, Papstwappen seit dem Mittelalter',
    zeichen: '🗝',
    asset: 'assets/images/icons3d/key.webp',
    bedeutung:
        'Jesus verspricht Petrus die Schlüssel des Himmelreichs. Gold und '
        'Silber stehen für die Macht zu binden und zu lösen.',
    heute: 'Auf Flagge und Wappen des Vatikans.',
    wo: 'Im Vatikan und an Petruskirchen',
    aehnlich: ['kreuz_umgekehrt', 'schluessel'],
    such: ['vatikan', 'papst', 'himmel'],
    wiki: 'Schlüssel Petri',
    wikidata: 'Q2546006',
    bild: Symbolbild(
      'Entrega de las llaves a San Pedro (Perugino).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b4/Entrega_de_las_llaves_a_San_Pedro_%28Perugino%29.jpg/500px-Entrega_de_las_llaves_a_San_Pedro_%28Perugino%29.jpg',
      urheber: 'Pietro Perugino',
      lizenz: 'Public domain',
      zeigt: 'Fresko von Pietro Perugino in der Sixtinischen Kapelle',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'dornenkrone',
    name: 'Dornenkrone',
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Passion Jesu in den Evangelien',
    bedeutung: 'Soldaten setzten Jesus eine Krone aus Dornen auf, um ihn zu '
        'verspotten. Sie steht für Leid und Würde im Leid.',
    heute: 'In Kunst und Tätowierungen.',
    wo: 'In Kirchen; die Pariser Reliquie überstand den Brand von '
        'Notre-Dame 2019',
    bekannt:
        'Ob die Reliquie echt ist, lässt sich nicht klären. Nach Paris kam '
        'sie 1239.',
    aehnlich: ['kreuz_lateinisch', 'krone'],
    such: ['passion', 'leiden'],
    wiki: 'Dornenkrone',
    wikidata: 'Q1127583',
    bild: Symbolbild(
      'Melker Altar - Dornenkrönung.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Melker_Altar_-_Dornenkr%C3%B6nung.JPG/500px-Melker_Altar_-_Dornenkr%C3%B6nung.JPG',
      urheber: 'Jörg Breu the Elder',
      lizenz: 'Public domain',
      zeigt: 'Melker Altar',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'herz_jesu',
    name: 'Herz Jesu',
    weitere: ['Heiligstes Herz'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Katholische Frömmigkeit, Visionen der Margareta Maria Alacoque, '
        '17. Jahrhundert',
    bedeutung: 'Ein brennendes Herz mit Dornen und Kreuz steht für die Liebe '
        'Christi.',
    heute: 'In katholischen Kirchen und auf Tätowierungen.',
    wo: 'In Sacré-Cœur in Paris',
    aehnlich: ['herz', 'dornenkrone'],
    such: ['liebe', 'flamme'],
    wiki: 'Heiligstes Herz Jesu',
    wikidata: 'Q408284',
    bild: Symbolbild(
      'HerzJesuVelburg.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/57/HerzJesuVelburg.jpg/500px-HerzJesuVelburg.jpg',
      urheber: 'Bremond',
      lizenz: 'CC BY 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'pelikan',
    name: 'Pelikan',
    weitere: ['Pelikan mit Jungen'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Physiologus, Spätantike',
    bedeutung: 'Nach alter Erzählung reißt sich der Pelikan die Brust auf und '
        'nährt die Jungen mit seinem Blut. Daher steht er für das Opfer '
        'Christi.',
    heute: 'In Kirchen, Wappen und bei Blutspendediensten.',
    wo: 'An Altären und Kanzeln',
    bekannt:
        'In der Natur kommt das nicht vor. Vermutlich gab die Haltung beim '
        'Füttern aus dem Kehlsack den Anstoß.',
    aehnlich: ['lamm', 'phoenix'],
    such: ['opfer', 'vogel', 'blut'],
    wiki: 'Pelikane',
    wikidata: 'Q19362900',
    bild: Symbolbild(
      'A Pelican Feeding her Young - Google Art Project (6805760) CROPPED.jpg',
      klein:
          'https://upload.wikimedia.org/wikipedia/commons/4/49/A_Pelican_Feeding_her_Young_-_Google_Art_Project_%286805760%29_CROPPED.jpg',
      urheber: 'Unknown – illuminator',
      lizenz: 'Public domain',
      zeigt: 'Gemälde „Pelikan füttert seine Jungen“',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'heiligenschein',
    name: 'Heiligenschein',
    weitere: ['Nimbus', 'Aureole'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Antike, im Christentum seit dem 4. Jahrhundert',
    bedeutung:
        'Ein Lichtkreis um den Kopf kennzeichnet Heilige. Christus trägt '
        'darin ein Kreuz.',
    heute: 'In Kunst und Redensarten.',
    wo: 'Auf Ikonen und Altarbildern',
    erzaehlt: 'Der Schein soll auf Raumfahrerhelme hinweisen.',
    bekannt:
        'Schon griechische Götter, römische Kaiser und Buddhafiguren wurden '
        'mit Lichtkreis gezeigt. Er bedeutet Glanz und Heiligkeit.',
    aehnlich: ['vesica_piscis', 'sonne'],
    such: ['licht', 'ikone', 'heilige'],
    wiki: 'Heiligenschein',
    wikidata: 'Q3341893',
    bild: Symbolbild(
      'Masaccio chapelle Brancacci.png',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/14/Masaccio_chapelle_Brancacci.png/500px-Masaccio_chapelle_Brancacci.png',
      urheber: 'Masaccio',
      lizenz: 'Public domain',
      zeigt: 'Fresko von Masaccio in der Brancacci-Kapelle, Florenz',
      foto: true,
    ),
  ),
  Symbolzeichen(
    id: 'jakobsmuschel',
    name: 'Jakobsmuschel',
    weitere: ['Pilgermuschel'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Wallfahrt nach Santiago de Compostela, seit dem 11. Jahrhundert',
    bedeutung: 'Pilger trugen die Muschel als Beweis, dass sie am Grab des '
        'Apostels Jakobus waren.',
    heute: 'Wegzeichen des Jakobswegs.',
    wo: 'Auf Schildern in ganz Europa',
    bekannt:
        'Das Logo von Shell zeigt ebenfalls diese Muschel, hat aber mit der '
        'Wallfahrt nichts zu tun.',
    aehnlich: ['jakobsleiter', 'stab_pilger'],
    such: ['pilger', 'santiago', 'weg'],
    wiki: 'Jakobsmuschel',
    wikidata: 'Q7360490',
    bild: Symbolbild(
      'Medieval pilgrim badge, ampulla (FindID 587836).jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/06/Medieval_pilgrim_badge%2C_ampulla_%28FindID_587836%29.jpg/500px-Medieval_pilgrim_badge%2C_ampulla_%28FindID_587836%29.jpg',
      urheber: 'The Portable Antiquities Scheme, Dot Boughton',
      lizenz: 'CC BY-SA 4.0',
      zeigt: 'Pilgerfläschchen aus Blei, England, Mittelalter',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'stab_pilger',
    name: 'Pilgerstab',
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Mittelalterliche Wallfahrt',
    bedeutung:
        'Der lange Stock stützte auf dem Weg und half gegen Hunde. Pilger '
        'ließen ihn vor dem Aufbruch segnen.',
    heute: 'Auf Pilgerwegen.',
    wo: 'An Figuren des heiligen Jakobus',
    aehnlich: ['jakobsmuschel', 'bischofsstab'],
    such: ['pilger', 'wandern'],
    wiki: 'Pilgerstab',
    wikidata: 'Q1635499',
    bild: Symbolbild(
      'Saint James the Greater as a pilgrim, Brabant, Brussels, 1450-1500, oak with traces of polychrome - Cinquantenaire Museum - Brussels, Belgium - DSC08618.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/Saint_James_the_Greater_as_a_pilgrim%2C_Brabant%2C_Brussels%2C_1450-1500%2C_oak_with_traces_of_polychrome_-_Cinquantenaire_Museum_-_Brussels%2C_Belgium_-_DSC08618.jpg/500px-Saint_James_the_Greater_as_a_pilgrim%2C_Brabant%2C_Brussels%2C_1450-1500%2C_oak_with_traces_of_polychrome_-_Cinquantenaire_Museum_-_Brussels%2C_Belgium_-_DSC08618.jpg',
      urheber: 'Daderot',
      lizenz: 'Public domain',
      zeigt:
          'Holzfigur des Apostels Jakobus als Pilger, Brüssel, 1450 bis 1500',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'bischofsstab',
    name: 'Bischofsstab',
    weitere: ['Krummstab', 'Hirtenstab'],
    gruppe: 'christentum',
    kultur: SymbolKultur.christentum,
    herkunft: 'Seit dem frühen Mittelalter',
    bedeutung:
        'Die gebogene Spitze erinnert an den Hirtenstab. Er steht für die '
        'Sorge des Bischofs für seine Gemeinde.',
    heute: 'Amtszeichen von Bischöfen und Äbten.',
    wo: 'In Kirchen und Wappen, etwa von Basel',
    bekannt: 'Der Papst trägt keinen Krummstab, sondern einen Kreuzstab.',
    aehnlich: ['krummstab', 'stab_pilger'],
    such: ['bischof', 'hirte', 'basel'],
    wiki: 'Krummstab',
    wikidata: 'Q506002',
    bild: Symbolbild(
      'Naumburg Bischofskrümme.jpg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/Naumburg_Bischofskr%C3%BCmme.jpg/500px-Naumburg_Bischofskr%C3%BCmme.jpg',
      urheber: 'Mar del Sur',
      lizenz: 'CC BY-SA 3.0',
      foto: true,
      gross: true,
    ),
  ),
  Symbolzeichen(
    id: 'lilie',
    name: 'Lilie',
    weitere: ['Fleur-de-lis', 'Bourbonenlilie'],
    gruppe: 'christentum',
    kultur: SymbolKultur.europa,
    herkunft: 'Französische Könige, seit dem 12. Jahrhundert',
    zeichen: '⚜',
    asset: 'assets/images/icons3d/fleur.webp',
    bedeutung:
        'Die stilisierte Blüte steht für das französische Königtum und in '
        'der Kirche für Reinheit und Maria.',
    heute: 'Zeichen der Pfadfinder, von Florenz und Québec.',
    wo: 'Auf Wappen, Kacheln und Halstüchern',
    bekannt: 'Ob die Form eine Lilie, eine Schwertlilie oder eine Lanzenspitze '
        'zeigt, ist offen. In französischen Kolonien wurde sie entflohenen '
        'Versklavten als Strafe eingebrannt.',
    aehnlich: ['wappenschild', 'pfadfinderlilie', 'rose'],
    such: ['frankreich', 'maria', 'könig'],
    wiki: 'Lilie (Heraldik)',
    wikidata: 'Q211568',
    bild: Symbolbild(
      'Roy.JPG',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c6/Roy.JPG/500px-Roy.JPG',
      urheber: 'Jebulon',
      lizenz: 'CC BY-SA 3.0',
      zeigt: 'Wappen der französischen Könige am Schloss Vincennes',
      foto: true,
      gross: true,
    ),
    zeichnung: Symbolbild(
      'Lilie stilisiert 2.svg',
      klein:
          'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Lilie_stilisiert_2.svg/500px-Lilie_stilisiert_2.svg.png',
      urheber: 'de:Benutzer:Shisma',
      lizenz: 'CC0',
      gross: true,
    ),
  ),
];
