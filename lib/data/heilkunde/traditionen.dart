// How peoples healed, from the Nile to Australia.

import '../akten/akten_modell.dart';
import 'heilkunde_modell.dart';

const List<Heiltradition> heiltraditionen = [
  Heiltradition(
    id: 'aegypten',
    name: 'Altes Ägypten',
    ort: 'Niltal',
    zeit: 'etwa 2700 bis 30 v. Chr.',
    text: [
      'Im Jahr 1873 kaufte der Forscher Georg Ebers in Luxor eine alte Schriftrolle. Sie ist über achtzehn Meter lang und wurde im 16. Jahrhundert vor Christus beschrieben. Heute liegt der Papyrus Ebers in der Universitätsbibliothek Leipzig. Er ist die größte erhaltene Aufzeichnung über die Heilkunde der Ägypter. Im Zweiten Weltkrieg wurde er beschädigt, und mehrere Spalten des Textes gingen verloren.',
      'Rund 880 Heilmittel und Sprüche stehen darin, geordnet nach Beschwerden. Es geht um den Bauch, um Augen, Haut, Zähne, Wunden und um Frauenleiden. Viele Rezepte beginnen mit einer Beobachtung und enden mit einer genauen Anleitung. Daneben stehen Zaubersprüche gegen Dämonen. Für die Menschen am Nil war das kein Widerspruch. Der Spruch half der Seele, das Mittel dem Körper, und beides gehörte zusammen.',
      'Auch über das Herz machten sich die Schreiber Gedanken. Sie hielten es für die Mitte des Körpers, von der Gefäße in alle Richtungen führen. Dass das Blut im Kreis fließt, wussten sie noch nicht. Ein anderer Text, der Papyrus Edwin Smith, beschreibt vor allem Verletzungen. Er wirkt an vielen Stellen erstaunlich nüchtern und zeigt, wie genau die Ärzte ihre Kranken untersuchten.',
      'Als Begründer dieser Kunst verehrten die Ägypter Imhotep, einen hohen Beamten und Priester, der um 2700 vor Christus lebte. Später wurde er sogar als Gott der Heilung angesehen, und Kranke pilgerten zu seinen Tempeln. In Alexandria trafen ägyptische und griechische Ärzte aufeinander. So wanderte ein Teil des Wissens weiter nach Europa. Vieles ist aber für immer verloren, und manche Pflanzennamen in den Texten kann bis heute niemand sicher deuten.'
    ],
    heute:
        'Der Papyrus Ebers ist eingelesen und im Internet für alle zu sehen. Die Rezepte sind ein Schatz für die Forschung, aber keine Anleitung zum Nachmachen, denn sie enthalten auch schädliche Zutaten.',
    bild: AktenBild(
        datei: 'heilkunde/v_aegypten.webp',
        breite: 960,
        hoehe: 1178,
        text:
            'Eine Seite aus dem Papyrus Ebers, um 1550 v. Chr., im Nachdruck von 1875',
        herkunft: 'Wellcome Collection, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:G._Ebers_(ed.),_Papyros_Ebers,_1875_Wellcome_L0016592.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Papyrus Ebers',
          'https://de.wikipedia.org/wiki/Papyrus_Ebers'),
      AktenQuelle('Wikipedia: Medizin im Alten Ägypten',
          'https://de.wikipedia.org/wiki/Medizin_im_Alten_Ägypten')
    ],
  ),
  Heiltradition(
    id: 'mesopotamien',
    name: 'Mesopotamien',
    ort: 'Land zwischen Euphrat und Tigris, heute vor allem Irak',
    zeit: 'etwa 2700 bis 500 v. Chr.',
    text: [
      'Zwischen Euphrat und Tigris schrieben Menschen ihr Wissen in feuchten Ton. Deshalb können wir heute noch lesen, wie sie Kranke behandelten. Aus der Zeit um 2100 bis 2000 vor Christus stammen Anweisungen für Breiumschläge und Arzneien, die ganz ohne Zauberei auskommen. Viel später sammelte der assyrische König Assurbanipal in Ninive eine große Bibliothek. Tausende Rezepte auf Tontafeln sind aus ihr erhalten.',
      'Zwei Berufe kümmerten sich um die Kranken. Der Asu arbeitete mit Pflanzen, Mineralien, Salben und Verbänden. Der Aschipu deutete Zeichen, sprach Beschwörungen und suchte nach dem Grund des Leidens. Oft arbeiteten beide nebeneinander. Krankheit galt häufig als Werk eines Dämons oder als Strafe der Götter. Trotzdem schaute man genau hin und beschrieb Augen, Haut, Puls und Verhalten der Kranken.',
      'Um das 11. Jahrhundert vor Christus ordnete der Gelehrte Esagil-kin-apli dieses Wissen zu einem Handbuch. Darin stehen Zeichen einer Krankheit und die Aussicht auf Besserung. Auf den Tafeln finden sich auch Senfsamen, Kamille, Honig, Sesamöl und Mohnsaft. Die Zutaten mischte man mit Bier, Wein, Milch, Öl oder Wasser. Manche Mittel waren schon damals über tausend Jahre alt.',
      'Wer als Arzt schnitt, trug ein hohes Risiko. Das Gesetz des Königs Hammurapi aus dem 18. Jahrhundert vor Christus legte fest, wie viel eine gelungene Operation kostete. Misslang sie, drohten dem Arzt harte Strafen. Bezahlung und Strafe hingen davon ab, ob der Kranke frei oder versklavt war. Auch das gehört zu dieser frühen Heilkunde, die viel wusste und doch nicht alle Menschen gleich behandelte.'
    ],
    heute:
        'Forschende übersetzen die Tafeln bis heute, und viele liegen noch ungelesen in Museen. Kriege und Raubgrabungen im Irak haben in den letzten Jahrzehnten viel zerstört.',
    bild: AktenBild(
        datei: 'heilkunde/v_mesopotamien.webp',
        breite: 960,
        hoehe: 799,
        text:
            'Bruchstück einer Tontafel mit medizinischem Text, 9. bis 7. Jahrhundert v. Chr.',
        herkunft: 'The MET, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Cuneiform_tablet_fragment_of_a_medical_text_c_9_to_7_BCE.png'),
    quellen: [
      AktenQuelle('Wikipedia: Medizin des Altertums',
          'https://de.wikipedia.org/wiki/Medizin_des_Altertums'),
      AktenQuelle(
          'Hektoen International: Medicine in ancient Nineveh (englisch)',
          'https://hekint.org/medicine-in-ancient-nineveh/')
    ],
  ),
  Heiltradition(
    id: 'griechenland',
    name: 'Griechenland und die vier Säfte',
    ort: 'Griechenland, Insel Kos',
    zeit: 'ab dem 5. Jahrhundert v. Chr.',
    text: [
      'Auf der Insel Kos wurde um 460 vor Christus Hippokrates geboren, der berühmteste Arzt der Antike. Sicher weiß man über sein Leben nur wenig. Unter seinem Namen sind mindestens sechzig Schriften überliefert, die viele verschiedene Verfasser über mehrere Jahrhunderte schrieben. Sie suchten den Grund einer Krankheit in der Natur, in Luft, Wasser, Nahrung und Lebensweise. Der Zorn der Götter trat dabei in den Hintergrund.',
      'Aus diesem Denken entstand die Lehre von den vier Säften. Blut, Schleim, gelbe Galle und schwarze Galle sollten im Körper im Gleichgewicht sein. Jeder Saft gehörte zu einer Jahreszeit und zu einem Element. War einer zu stark, wurde der Mensch krank. Ärzte verordneten dann Ruhe, passende Speisen, Bäder und Bewegung, aber auch Abführmittel und Aderlass.',
      'Über zweitausend Jahre lang prägte diese Lehre die Heilkunde in Europa und im Orient. Wörter wie Choleriker, Melancholiker und Phlegmatiker erinnern noch heute daran. Sie hatte auch eine dunkle Seite. Unzählige Kranke wurden durch Aderlass und starkes Abführen zusätzlich geschwächt. Erst im 19. Jahrhundert löste die Lehre von den Zellen, die Rudolf Virchow begründete, das alte Bild endgültig ab.',
      'Geblieben ist eine Haltung. Der Arzt soll genau beobachten, dem Kranken nützen und ihm nicht schaden. Der Eid, der den Namen des Hippokrates trägt, verpflichtet zur Verschwiegenheit und zur Achtung vor den Leidenden. Einige Stellen des alten Textes passen nicht mehr in unsere Zeit. An seine Stelle ist heute meist das Genfer Gelöbnis getreten, das Ärztinnen und Ärzte immer wieder erneuert haben.'
    ],
    heute:
        'Der Blick auf Schlaf, Essen, Bewegung und Umwelt ist aktueller denn je. Die vier Säfte selbst gelten als überholt und sind vor allem für die Geschichte wichtig.',
    bild: AktenBild(
        datei: 'heilkunde/v_griechenland.webp',
        breite: 860,
        hoehe: 1200,
        text: 'Hippokrates, Kupferstich von Paulus Pontius nach Rubens, 1638',
        herkunft:
            'Paulus Pontius / After Peter Paul Rubens, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Hippocrates_rubens.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Hippokrates von Kos',
          'https://de.wikipedia.org/wiki/Hippokrates_von_Kos'),
      AktenQuelle('Wikipedia: Humoralpathologie',
          'https://de.wikipedia.org/wiki/Humoralpathologie')
    ],
  ),
  Heiltradition(
    id: 'rom',
    name: 'Dioskurides und das alte Rom',
    ort: 'Römisches Reich',
    zeit: '1. bis 3. Jahrhundert n. Chr.',
    text: [
      'Ein Arzt aus Kleinasien reiste im ersten Jahrhundert durch den Osten des Römischen Reiches und schaute sich Heilpflanzen mit eigenen Augen an. Er hieß Dioskurides. Sein Werk über die Arzneistoffe umfasst fünf Bücher und behandelt Kräuter, Öle, Harze, Weine, Tiere und Mineralien. Zu den Pflanzen beschrieb er Namen, Herkunft, Aussehen und Wirkung. Neu war, dass er die Mittel nach ihrer Wirkung ordnete.',
      'Über 1600 Jahre lang schlugen Ärzte und Apotheker bei ihm nach. Sein Buch wurde ins Lateinische, Syrische, Arabische und in viele andere Sprachen übertragen. Eine besonders schöne Abschrift entstand um das Jahr 512 in Konstantinopel für die Prinzessin Anicia Juliana. Sie heißt Wiener Dioskurides und zeigt Hunderte gemalte Pflanzen, manche so genau, dass man sie noch heute erkennt.',
      'Nicht weniger wichtig wurde Galen aus Pergamon, geboren 129 nach Christus. Er versorgte zuerst verletzte Gladiatoren und lernte dabei viel über Muskeln, Sehnen und Wunden. Später behandelte er in Rom vornehme Familien und begleitete den Kaiser Mark Aurel. Galen führte die Lehre von den vier Säften fort und schrieb so viel, dass seine Meinung über Jahrhunderte kaum jemand anzweifelte.',
      'Diese große Verehrung bremste auch den Fortschritt. Galen hatte vor allem Tiere untersucht und übertrug manches falsch auf den Menschen. Wer ihm widersprach, hatte es schwer. Erst in der Neuzeit prüften Forscher wie Andreas Vesal seine Angaben am menschlichen Körper nach. Auch bei Dioskurides stehen neben brauchbaren Hinweisen giftige Stoffe wie Blei und Quecksilber. Alte Bücher verdienen deshalb Achtung und zugleich einen wachen Blick.'
    ],
    heute:
        'Kräuterbücher folgen noch immer dem Muster von Dioskurides: Name, Aussehen, Standort, Nutzen. Der Wiener Dioskurides gehört zum Weltdokumentenerbe der UNESCO.',
    bild: AktenBild(
        datei: 'heilkunde/v_rom.webp',
        breite: 960,
        hoehe: 1009,
        text: 'Dioskurides auf einem Blatt der Wiener Handschrift, um 512',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Dioscorides_Vienna_(detail).jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Pedanios Dioskurides',
          'https://de.wikipedia.org/wiki/Pedanios_Dioskurides'),
      AktenQuelle('Wikipedia: Galenos', 'https://de.wikipedia.org/wiki/Galenos')
    ],
  ),
  Heiltradition(
    id: 'ayurveda',
    name: 'Ayurveda',
    ort: 'Indien, Sri Lanka und Nepal',
    zeit: 'seit mehr als 2000 Jahren',
    text: [
      'Das Wort Ayurveda kommt aus dem Sanskrit und bedeutet Wissen vom Leben. Die Heilkunde aus Indien fragt zuerst, wie ein Mensch lebt, isst, schläft und fühlt. Ihre ältesten großen Bücher tragen die Namen der Ärzte Charaka und Sushruta. Ein dritter wichtiger Gelehrter, Vagbhata, schrieb später eine beliebte Zusammenfassung. In den Schriften geht es um Krankheiten, Pflanzen, Ernährung und sogar um Operationen.',
      'Drei Kräfte sollen den Körper lenken. Vata steht für Bewegung, Pitta für Feuer und Verdauung, Kapha für Festigkeit und Ruhe. Jeder Mensch hat nach dieser Vorstellung seine eigene Mischung. Gerät sie durcheinander, entstehen Beschwerden. Darum gibt es keine Ernährung, die für alle gleich gut ist. Warme, frisch gekochte Speisen, Gewürze, Ölmassagen und ein geregelter Tag sollen das Gleichgewicht wiederherstellen.',
      'Berühmt wurde das Buch, das Sushruta zugeschrieben wird. Es beschreibt zahlreiche Werkzeuge und Eingriffe, darunter die Wiederherstellung einer verletzten Nase mit Haut aus dem Gesicht. Als britische Ärzte im 18. Jahrhundert eine ähnliche Operation in Indien sahen, staunten sie. Berichte darüber beeinflussten die Chirurgie in Europa. Solches Können wurde oft in Familien weitergegeben.',
      'Eine Schattenseite darfst du kennen. In einem Zweig des Ayurveda werden Pflanzen absichtlich mit Metallen verarbeitet. Forscher untersuchten 193 Produkte aus dem Internet und fanden in jedem fünften Blei, Quecksilber oder Arsen. Es gab schwere Vergiftungen. Kaufe deshalb keine Pillen und Pulver aus unbekannter Quelle, und sprich vor jeder Kur mit deinem Arzt, vor allem in der Schwangerschaft oder wenn du Medikamente nimmst.'
    ],
    heute:
        'In Indien gibt es staatlich geregelte Studiengänge und eigene Krankenhäuser für Ayurveda. In Europa kennt man vor allem Massagen, Gewürzküche und Kuren.',
    bild: AktenBild(
        datei: 'heilkunde/v_ayurveda.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Dhanvantari, der Arzt der Götter, als Skulptur',
        herkunft: 'Rajasekhar1961, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Dhanvantari_sculpture.jpg'),
    quellen: [
      AktenQuelle(
          'Wikipedia: Ayurveda', 'https://de.wikipedia.org/wiki/Ayurveda')
    ],
  ),
  Heiltradition(
    id: 'china',
    name: 'Chinesische Medizin',
    ort: 'China und Ostasien',
    zeit: 'seit mehr als 2000 Jahren',
    text: [
      'Nach der Legende kostete der Urkaiser Shennong Hunderte Kräuter selbst, um ihre Wirkung zu prüfen. Die ältesten erhaltenen Bücher stammen aus den Jahrhunderten um Christi Geburt. Das bekannteste trägt den Namen des Gelben Kaisers, Huangdi. Es beschreibt den Menschen als Teil der Natur und rät, sich nach Tageslicht und Jahreszeiten zu richten.',
      'Im Mittelpunkt steht das Qi, eine Lebenskraft, die durch Bahnen im Körper fließen soll. Yin und Yang, das Kühle und das Warme, sollen sich die Waage halten. Wer behandelt, fühlt lange den Puls, betrachtet die Zunge und stellt viele Fragen. Zu den Verfahren gehören Kräutermischungen, Nadeln, Wärme, Massage, Ernährung und langsame Bewegungen wie Qigong.',
      'Im 16. Jahrhundert schuf der Arzt Li Shizhen nach jahrzehntelanger Arbeit ein gewaltiges Arzneibuch mit fast 1900 Stoffen. Viel später half altes Wissen bei einer großen Entdeckung. Die Forscherin Tu Youyou durchsuchte überlieferte Rezepte und gewann in den 1970er Jahren aus dem Einjährigen Beifuß den Stoff Artemisinin. Er rettet vielen Menschen mit Malaria das Leben. 2015 bekam sie dafür den Nobelpreis.',
      'Schwierig bleibt der Umgang mit seltenen Tieren. Nashorn, Tiger, Schuppentier und Bär wurden für Arzneien gejagt, und der verbotene Handel bedroht ganze Arten. Auch einige Pflanzen sind gefährlich. Osterluzeigewächse enthalten eine Säure, die Nieren zerstört und Krebs auslösen kann. In Deutschland sind solche Arzneien verboten. Seriöse Praxen arbeiten mit geprüften Kräutern aus der Apotheke und verzichten auf geschützte Arten.',
      'Was wir heute als eine einheitliche Lehre kennen, wurde erst im 20. Jahrhundert so zusammengefasst. Nach der Gründung der Volksrepublik fehlten auf dem Land Ärzte. Der Staat förderte deshalb das alte Wissen, ordnete es neu und verband es mit moderner Medizin. Aus vielen Schulen und Familienrezepten wurde ein gemeinsames Fach, das an Hochschulen gelehrt wird. Manches ging dabei verloren, anderes blieb gerade dadurch erhalten.'
    ],
    heute:
        'In China stehen beide Heilweisen in vielen Krankenhäusern nebeneinander. Bei uns ist die Akupunktur am bekanntesten.',
    bild: AktenBild(
        datei: 'heilkunde/v_china.webp',
        breite: 824,
        hoehe: 647,
        text: 'Heilpflanzen auf Seiten des Bencao Gangmu',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Bencao_Gangmu_33-36.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Traditionelle chinesische Medizin',
          'https://de.wikipedia.org/wiki/Traditionelle_chinesische_Medizin'),
      AktenQuelle(
          'Wikipedia: Tu Youyou', 'https://de.wikipedia.org/wiki/Tu_Youyou')
    ],
  ),
  Heiltradition(
    id: 'tibet',
    name: 'Tibetische Medizin',
    ort: 'Hochland von Tibet, Bhutan, Ladakh, Mongolei',
    zeit: 'seit dem 7. Jahrhundert',
    text: [
      'Hoch im Himalaya trafen sich Händler, Mönche und Ärzte aus vielen Ländern. Ab dem 7. Jahrhundert kamen Einflüsse aus Indien, China, Persien und sogar aus der griechischen Heilkunde nach Tibet. Sie verbanden sich mit der älteren Tradition der Einheimischen. Aus dem Buddhismus stammt der Gedanke, dass auch Gier, Hass und Verblendung den Menschen krank machen können.',
      'Das wichtigste Lehrbuch heißt Gyüshi, die Vier Tantras. In seiner bekannten Form geht es auf den Arzt Yuthok Yönten Gönpo zurück, der im 12. Jahrhundert lebte. Generationen von Schülern lernten den Text auswendig. Im 17. Jahrhundert ließ der Regent Sanggye Gyatsho große Rollbilder malen, die den Inhalt zeigen. Auf ihnen wachsen Krankheiten und Behandlungen wie Äste und Blätter an einem Baum.',
      'Drei Kräfte bestimmen nach dieser Lehre das Befinden. Sie heißen Wind, Galle und Schleim und sollen ausgeglichen sein. Um eine Störung zu erkennen, fühlt der Arzt mit mehreren Fingern den Puls, betrachtet die Zunge und prüft den Urin. Er rät zuerst zu anderem Essen und Verhalten. Erst danach folgen Kräuterpillen, Bäder, Wärme oder Massagen.',
      'Im 20. Jahrhundert wurden in Tibet viele Klöster und Schulen zerstört. Ärzte flohen nach Indien und bauten ihre Ausbildung dort neu auf. Andere Sorgen kommen heute dazu. Manche Hochgebirgspflanzen werden durch die große Nachfrage selten. Einige überlieferte Pillen enthalten außerdem bearbeitetes Quecksilber oder andere Metalle. Nimm solche Mittel nicht auf eigene Faust ein, auch wenn sie als kostbar gelten.'
    ],
    heute:
        'In Lhasa und im indischen Dharamsala wird die Heilkunst gelehrt. Auch in Bhutan und der Mongolei gehört sie zum Alltag.',
    bild: AktenBild(
        datei: 'heilkunde/v_tibet.webp',
        breite: 815,
        hoehe: 1126,
        text:
            'Wurzel von Gesundheit und Krankheit, tibetisches Lehrbild der Medizin',
        herkunft: 'Sangye Gyamtso, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:A_Medical_Thangka_-_Root_of_Health_and_Disease.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Tibetische Medizin',
          'https://de.wikipedia.org/wiki/Tibetische_Medizin')
    ],
  ),
  Heiltradition(
    id: 'arabisch',
    name: 'Arabische Medizin und Ibn Sina',
    ort: 'Von Persien bis Spanien',
    zeit: '8. bis 13. Jahrhundert',
    text: [
      'Während in Europa viele antike Bücher verschwanden, wurden sie in Bagdad übersetzt, verglichen und verbessert. Gelehrte aus verschiedenen Völkern und Religionen arbeiteten dort zusammen und schrieben auf Arabisch. Sie kannten Hippokrates, Galen und Dioskurides und ergänzten eigenes Wissen und Erfahrungen aus Persien und Indien. Es entstanden große Krankenhäuser, in denen Ärzte Kranke versorgten und zugleich Schüler unterrichteten.',
      'Der bekannteste unter ihnen ist Ibn Sina, in Europa Avicenna genannt. Er wurde kurz vor dem Jahr 980 bei Buchara geboren und starb 1037 in Hamadan. Sein Leben war unruhig. Er diente Fürsten, reiste mit auf Feldzüge und schrieb trotzdem unermüdlich. Neben der Medizin beschäftigte er sich mit Philosophie, Dichtung und den Sternen.',
      'Sein Hauptwerk heißt Kanon der Medizin. In fünf Büchern ordnet er alles, was man damals über den Körper, einzelne Arzneien, Krankheiten und zusammengesetzte Mittel wusste. Er beschrieb auch, wie Gefühle auf den Körper wirken. Im 12. Jahrhundert wurde das Werk in Toledo ins Lateinische übersetzt. Über fünfhundert Jahre lernten Studenten in Asien und Europa daraus.',
      'Viele Dinge aus unserer Apotheke haben auf diesem Weg zu uns gefunden. Worte wie Sirup und Alkohol stammen aus dem Arabischen. Eigene Apotheken gab es in Bagdad schon früh, und ihre Arbeit wurde überwacht. Auch dieses Wissen hatte Grenzen. Es stützte sich weiter auf die vier Säfte, und manches starke Mittel schadete mehr, als es half. In Europa vergaß man später oft, wem man so viel verdankte.'
    ],
    heute:
        'In Pakistan, Indien und Bangladesch lebt diese Tradition als Unani weiter, das heißt so viel wie griechische Medizin.',
    bild: AktenBild(
        datei: 'heilkunde/v_arabisch.webp',
        breite: 846,
        hoehe: 1200,
        text: 'Anfang einer Handschrift des „Kanon der Medizin“ von 1597',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Avicenna_canon_1597.jpg'),
    quellen: [
      AktenQuelle(
          'Wikipedia: Avicenna', 'https://de.wikipedia.org/wiki/Avicenna')
    ],
  ),
  Heiltradition(
    id: 'kloster',
    name: 'Klostermedizin',
    ort: 'Deutschland und Westeuropa',
    zeit: '6. bis 12. Jahrhundert',
    text: [
      'Nach dem Ende des Römischen Reiches bewahrten in Westeuropa vor allem Klöster das alte Wissen. Benedikt von Nursia machte die Pflege der Kranken zu einer wichtigen Aufgabe seiner Mönche. Sie schrieben Bücher ab, führten Krankenzimmer und legten Kräutergärten an. Der Klosterplan von Sankt Gallen zeigt eigene Beete für Heilpflanzen. Der Abt Walahfrid Strabo von der Insel Reichenau besang 24 Gewächse seines Gartens in einem langen Gedicht.',
      'Um das Jahr 800 entstand im Kloster Lorsch in Hessen ein besonderes Buch. Das Lorscher Arzneibuch enthält 482 Rezepte und ist das älteste erhaltene medizinische Buch Deutschlands. Im Vorwort verteidigen die Mönche ihre Kunst. Manche Christen hielten es damals für falsch, in Gottes Plan einzugreifen. Die Schreiber antworteten, Helfen sei ein Gebot der Nächstenliebe. Heilmittel sollten auch für Arme bezahlbar sein und möglichst aus heimischen Pflanzen kommen.',
      'Dreihundert Jahre später lebte am Rhein die Äbtissin Hildegard von Bingen. Sie wurde 1098 geboren und starb 1179. Neben Visionen und Musik werden ihr zwei Werke über Natur und Heilkunde zugeschrieben. Darin geht es um Kräuter, Bäume, Tiere, Steine und Metalle. Die Texte sind nur in späteren Abschriften erhalten. Darum ist bis heute nicht ganz klar, was wirklich von ihr selbst stammt.',
      'Auch Klosterrezepte konnten irren und schaden. Krankheiten galten als von Gott geschickt, und Seuchen stand man hilflos gegenüber. Was heute unter dem Namen Hildegard verkauft wird, ist zum großen Teil erst im 20. Jahrhundert entstanden. Im 12. Jahrhundert endete die große Zeit der Klosterärzte. Kirchliche Verbote und neue hohe Schulen wie in Salerno brachten die Medizin in andere Hände.'
    ],
    heute:
        'Das Lorscher Arzneibuch liegt in Bamberg und gehört seit 2013 zum Weltdokumentenerbe der UNESCO. Viele Klostergärten kannst du besuchen.',
    bild: AktenBild(
        datei: 'heilkunde/v_kloster.webp',
        breite: 899,
        hoehe: 1200,
        text: 'Blatt aus dem Lorscher Arzneibuch, um 800',
        herkunft: 'Mönche des Kloster Lorsch, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Lorscher_Arzneibuch,_Blatt_9r.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Klostermedizin',
          'https://de.wikipedia.org/wiki/Klostermedizin'),
      AktenQuelle('Wikipedia: Lorscher Arzneibuch',
          'https://de.wikipedia.org/wiki/Lorscher_Arzneibuch'),
      AktenQuelle('Wikipedia: Hildegard von Bingen',
          'https://de.wikipedia.org/wiki/Hildegard_von_Bingen')
    ],
  ),
  Heiltradition(
    id: 'paracelsus',
    name: 'Paracelsus',
    ort: 'Schweiz, Süddeutschland, Österreich',
    zeit: '1493 oder 1494 bis 1541',
    text: [
      'Bei Einsiedeln in der Schweiz kam Theophrastus von Hohenheim zur Welt, der sich später Paracelsus nannte. Sein Vater war Arzt und nahm ihn früh mit zu den Kranken. In Kärnten lernte der Junge auch Bergwerke und Schmelzöfen kennen. Er zog durch viele Länder und hörte überall zu. Gelehrte Bücher allein genügten ihm nicht, er wollte aus der Natur und aus Erfahrung lernen.',
      'Im Jahr 1527 wurde er Stadtarzt in Basel. Dort hielt er Vorlesungen auf Deutsch, obwohl an den Universitäten nur Latein üblich war. Ein bekanntes Lehrbuch warf er öffentlich ins Feuer. Damit machte er sich viele Feinde. Auch die Apotheker ärgerten sich, weil er sie strenger prüfen wollte. Nach einem verlorenen Streit um sein Honorar musste er die Stadt verlassen.',
      'Sein berühmtester Gedanke lautet sinngemäß, dass allein die Dosis ein Ding zum Gift macht. Er suchte nach dem wirksamen Teil in Pflanzen und Mineralien und gilt deshalb als Wegbereiter der Arzneichemie. Außerdem schrieb er über die Krankheiten der Bergleute. Das war eine der ersten Schriften, die ein Leiden mit der täglichen Arbeit der Menschen in Verbindung brachte.',
      'Gegen die Syphilis empfahl er Quecksilber in genau bemessener Menge. Andere gaben es wahllos, und viele Kranke starben daran. Sicher war auch sein Weg nicht, denn Quecksilber ist in jeder Form gefährlich. In seinen eigenen Knochen fanden Forscher sehr hohe Mengen davon. Vielleicht hat es ihn selbst getötet. Seine Schriften mischen genaue Beobachtung mit Sternenkunde, Glaube und Geheimlehren, und gerade das macht ihn bis heute rätselhaft.'
    ],
    heute:
        'Der Satz von der Dosis gilt in jeder Apotheke. Er erinnert auch daran, dass pflanzliche Mittel in falscher Menge schaden können.',
    bild: AktenBild(
        datei: 'heilkunde/v_paracelsus.webp',
        breite: 757,
        hoehe: 950,
        text: 'Paracelsus, nach dem Bildnis von Augustin Hirschvogel',
        herkunft: 'Wellcome Collection, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Aureolus_Theophrastus_Bombastus_von_Hohenheim_(Paracelsus)._Wellcome_V0004455.jpg'),
    quellen: [
      AktenQuelle(
          'Wikipedia: Paracelsus', 'https://de.wikipedia.org/wiki/Paracelsus')
    ],
  ),
  Heiltradition(
    id: 'kneipp',
    name: 'Sebastian Kneipp',
    ort: 'Bad Wörishofen, Bayern',
    zeit: '1821 bis 1897',
    text: [
      'Als armer Webersohn wurde Sebastian Kneipp 1821 in Stephansried geboren. Er wollte Priester werden, doch schon als Schüler wurde er schwer krank, vermutlich an Tuberkulose. 1848 fiel ihm ein altes Buch über die Kraft des frischen Wassers in die Hände. Daraufhin stieg er mehrmals in der Woche für wenige Augenblicke in die eiskalte Donau. Nach seinen eigenen Worten wurde er so wieder gesund.',
      'Später behandelte er als Geistlicher andere Menschen, oft ohne Geld zu nehmen. Das brachte ihm Anzeigen wegen Kurpfuscherei ein. 1853 musste er eine Strafe von zwei Gulden zahlen. Die Leute kamen trotzdem. In Wörishofen wurde der Andrang so groß, dass aus dem Dorf ein Kurort entstand. Sein Buch „Meine Wasser-Kur“ erschien 1886 und machte ihn weit über Bayern hinaus bekannt.',
      'Wasser war für ihn nur ein Teil des Ganzen. Aus seiner Lehre wurden fünf Säulen: Wasser, Bewegung, einfache Ernährung, Heilpflanzen und eine gute Ordnung im Leben. Er mahnte zum Maßhalten und wurde mit den Jahren selbst milder, also kürzer und weniger kalt in seinen Anwendungen. Das Wassertreten, der Knieguss und das Taulaufen sind bis heute beliebt.',
      'Erfunden hat Kneipp die Wasserkur nicht. Schon im 18. Jahrhundert schrieb der Arzt Johann Siegmund Hahn darüber, und Vincenz Prießnitz führte in Gräfenberg eine berühmte Heilstätte. Kaltes Wasser ist auch nicht für jeden gut. Bei Herzkrankheit, Durchblutungsstörungen, Blasenentzündung oder kalten Füßen solltest du darauf verzichten oder vorher fragen. Und eine Tuberkulose gehört heute unbedingt in ärztliche Behandlung.'
    ],
    heute:
        'Seit 2015 steht das Kneippen im deutschen Verzeichnis des immateriellen Kulturerbes. Wassertretbecken findest du in vielen Gemeinden.',
    bild: AktenBild(
        datei: 'heilkunde/v_kneipp.webp',
        breite: 702,
        hoehe: 1000,
        text: 'Sebastian Kneipp, fotografiert 1890',
        herkunft: 'Hans Bischoff, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Sebastian_Kneipp_by_Bischoff,_1890.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Sebastian Kneipp',
          'https://de.wikipedia.org/wiki/Sebastian_Kneipp')
    ],
  ),
  Heiltradition(
    id: 'nordamerika',
    name: 'Völker Nordamerikas',
    ort: 'USA und Kanada',
    zeit: 'seit Jahrtausenden bis heute',
    text: [
      'Es gibt nicht die eine indianische Medizin. Hunderte Völker leben zwischen Arktis und Wüste, und jedes hat eigene Pflanzen, Lieder und Heilerinnen und Heiler. Gemeinsam ist vielen der Gedanke, dass Körper, Seele, Gemeinschaft und Land zusammengehören. Gutes Essen, sauberes Wasser und reine Luft gelten ebenfalls als Medizin. Wer eine Pflanze sammelt, bittet oft vorher um Erlaubnis und dankt danach.',
      'In den Ebenen nutzten viele Völker die Wurzel des Schmalblättrigen Sonnenhuts. Die Cheyenne nahmen sie bei Halsschmerzen, die Kiowa bei Husten, die Lakota bei Schmerzen. Im hohen Norden gehörten Weide und Igelkraftwurz dazu, im Südwesten Yucca und Mesquite. Siedler übernahmen manche dieser Pflanzen. Über die Schweiz und Deutschland wurde der Sonnenhut später zu einem bekannten Erkältungsmittel.',
      'Mit der Besiedlung kamen Krieg, Vertreibung und eingeschleppte Seuchen, an denen sehr viele Menschen starben. 1883 richtete die Regierung der USA Gerichte ein, die heilige Zeremonien wie den Sonnentanz bestraften. Geistige Führer kamen ins Gefängnis. Erst 1978 sicherte ein Gesetz den Völkern ausdrücklich zu, ihre überlieferte Religion frei auszuüben. Vieles hatte nur überlebt, weil Familien es heimlich weitergaben.',
      'Bis heute gibt es Streit um den Umgang mit diesem Wissen. Fremde verkaufen Zeremonien, obwohl sie nicht zu diesen Völkern gehören. Wild wachsende Pflanzen wie der Sonnenhut werden zu stark gesammelt. Viele Gemeinschaften sagen deshalb offen, dass nicht alles für jeden bestimmt ist. Respekt heißt hier, zuzuhören, nichts nachzuspielen und beim Kauf auf Pflanzen aus Anbau zu achten.'
    ],
    heute:
        'In manchen Kliniken arbeiten Ärztinnen und traditionelle Heiler zusammen. Viele Gemeinschaften pflegen wieder eigene Gärten und ihre alte Küche.',
    bild: AktenBild(
        datei: 'heilkunde/v_nordamerika.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Mandan-Frauen sammeln Beeren, fotografiert von Edward S. Curtis',
        herkunft: 'Edward S. Curtis, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mandan_girls_gathering_berries.JPG'),
    quellen: [
      AktenQuelle('National Library of Medicine: Healing Plants (englisch)',
          'https://www.nlm.nih.gov/nativevoices/exhibition/healing-ways/medicine-ways/healing-plants.html'),
      AktenQuelle('National Library of Medicine: Zeittafel 1883 (englisch)',
          'https://www.nlm.nih.gov/nativevoices/timeline/364.html'),
      AktenQuelle('Wikipedia: American Indian Religious Freedom Act (englisch)',
          'https://en.wikipedia.org/wiki/American_Indian_Religious_Freedom_Act'),
      AktenQuelle('Wikipedia: Echinacea (englisch)',
          'https://en.wikipedia.org/wiki/Echinacea')
    ],
  ),
  Heiltradition(
    id: 'anden',
    name: 'Anden und Amazonas',
    ort: 'Bolivien, Peru, Ecuador, Brasilien',
    zeit: 'seit der Zeit vor den Inka bis heute',
    text: [
      'Nördlich von La Paz leben die Kallawaya, die wandernden Heiler der Anden. Ihre Wurzeln reichen in die Zeit vor den Inka zurück. Mit Beuteln voller Kräuter zogen die Männer zu Fuß über die Berge, lernten unterwegs und behandelten Kranke. Frauen begleiten Schwangere und Kinder und weben Stoffe mit alten Mustern. Die Heiler verwenden untereinander eine eigene Geheimsprache.',
      'Etwa 980 Pflanzen gehören zu ihrem Schatz, einer der reichsten der Welt. Dazu kommen Rituale für Mutter Erde und für die Berge. 2003 ehrte die UNESCO dieses Weltbild, seit 2008 steht es auf der Liste des immateriellen Kulturerbes. Die Forscherin Ina Rösing, die lange dort lebte, sah darin auch Gefahren. Ruhm und Geld von außen könnten eine lebendige Kultur verändern.',
      'Aus den Bergwäldern der Anden stammt auch die Chinarinde. Im 17. Jahrhundert kam sie nach Europa und half gegen das Wechselfieber, das wir heute Malaria nennen. Die schöne Geschichte von der geheilten Gräfin Chinchón stimmt wohl nicht. 1820 gewannen zwei französische Apotheker aus der Rinde den Wirkstoff Chinin. Lange war er das wichtigste Mittel gegen diese Krankheit.',
      'Der Reichtum daran landete anderswo. Niederländer und Briten brachten Samen aus Südamerika fort und legten in Asien große Plantagen an. Die Menschen der Anden bekamen davon fast nichts. Solche Erfahrungen wiederholten sich bei Pflanzen aus dem Amazonasgebiet. Das Nagoya-Protokoll, das seit 2014 gilt, soll Völker und Herkunftsländer fair beteiligen, wenn andere ihre Pflanzen und ihr Wissen nutzen. In der Umsetzung bleibt viel zu tun.'
    ],
    heute:
        'Kallawaya behandeln bis heute Menschen in Bolivien. Wird der Regenwald gerodet, verschwinden Pflanzen und mit ihnen auch das Wissen über sie.',
    bild: AktenBild(
        datei: 'heilkunde/v_anden.webp',
        breite: 861,
        hoehe: 898,
        text: 'Kallawaya, reisende Heilkundige aus Bolivien, in Panama',
        herkunft: 'gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Kallawaya_Panama.jpg'),
    quellen: [
      AktenQuelle('UNESCO: Weltbild der Kallawaya (englisch)',
          'https://ich.unesco.org/en/RL/andean-cosmovision-of-the-kallawaya-00048'),
      AktenQuelle(
          'Wikipedia: Kallawaya', 'https://de.wikipedia.org/wiki/Kallawaya'),
      AktenQuelle('Wikipedia: Chinarindenbäume',
          'https://de.wikipedia.org/wiki/Chinarindenbäume'),
      AktenQuelle('Wikipedia: Nagoya-Protokoll',
          'https://de.wikipedia.org/wiki/Nagoya-Protokoll')
    ],
  ),
  Heiltradition(
    id: 'australien',
    name: 'Aborigines Australiens',
    ort: 'Australien',
    zeit: 'seit Zehntausenden Jahren bis heute',
    text: [
      'Auf dem australischen Kontinent leben die ältesten durchgehend bestehenden Kulturen der Welt. Viele Menschen dort nennen sich lieber nach ihrem Volk, zum Beispiel Anangu oder Bundjalung. Für sie ist Gesundheit mehr als ein Körper ohne Schmerzen. Familie, Ahnen, Lieder und das eigene Land gehören dazu. Wer von seinem Land getrennt wird, kann nach dieser Vorstellung krank werden.',
      'In der westlichen Wüste heißen die Heilerinnen und Heiler Ngangkari. Sie lernen schon als Kinder von ihren Großeltern. Sie singen, massieren und lösen, was den Geist eines Menschen beschwert. Sie kümmern sich auch um Streit in der Gemeinschaft und um seelische Not. In Südaustralien arbeiten Ngangkari inzwischen offiziell in Krankenhäusern mit, Seite an Seite mit Ärztinnen und Pflegern.',
      'Die Pflanzen wechseln von Gegend zu Gegend. Blätter von Emubüschen legte man auf Wunden, und Dampf aus gekochten Teebaumblättern atmete man bei Erkältung ein. Das starke Teebaumöl, das wir aus Läden kennen, ist dagegen eine Erfindung des 20. Jahrhunderts. Ein Korkholzbaum diente im Osten beim Fischfang und bei Zeremonien. Aus ihm gewann man später einen Stoff gegen Seekrankheit, den Soldaten vor der Landung in der Normandie bekamen.',
      'Durch die Kolonisierung verloren viele Völker ihr Land, und Kinder wurden ihren Familien weggenommen. Weil das Wissen mündlich weitergegeben wurde, ist besonders im Süden und Osten viel für immer verschwunden. Firmen nutzten Pflanzen, ohne die Menschen zu fragen oder zu beteiligen. Heute entscheiden Gemeinschaften selbst, was sie zeigen. Manche Geschichten sind nur für bestimmte Personen gedacht, und das sollte man achten.'
    ],
    heute:
        'Heilzentren wie Akeyulerre in Alice Springs geben das Wissen an Jüngere weiter. Bitte beachte, dass Aborigines oft keine Bilder von Verstorbenen sehen möchten.',
    bild: AktenBild(
        datei: 'heilkunde/v_australien.webp',
        breite: 960,
        hoehe: 720,
        text:
            'Blüte von Eremophila longifolia, einer Heilpflanze der Aborigines',
        herkunft: 'Mark Marathon, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Eremophila_longifolia_flowerii.jpg'),
    quellen: [
      AktenQuelle('Wikipedia: Bush medicine (englisch)',
          'https://en.wikipedia.org/wiki/Bush_medicine'),
      AktenQuelle(
          'Australian Indigenous HealthInfoNet: Traditional healing (englisch)',
          'https://healthinfonet.ecu.edu.au/learn/cultural-ways/traditional-healing-and-medicine/'),
      AktenQuelle(
          'Wikipedia: Teebaumöl', 'https://de.wikipedia.org/wiki/Teebaumöl')
    ],
  ),
];
