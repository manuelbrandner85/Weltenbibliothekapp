// Real works of art for the deities, pictures from Wikimedia Commons.

import 'akten/akten_modell.dart';

const goetterBilder = <String, AktenBild>{
  'Zeus': AktenBild(
    datei: 'goetter/zeus.webp',
    breite: 631,
    hoehe: 960,
    text:
        'Der Zeus von Otricoli. Der römische Marmorkopf entstand nach einem '
        'griechischen Vorbild und steht heute in den Vatikanischen Museen.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Zeus_Otricoli_Pio-Clementino_Inv257.jpg',
  ),
  'Hera': AktenBild(
    datei: 'goetter/hera.webp',
    breite: 526,
    hoehe: 960,
    text:
        'Die Hera Campana im Louvre, eine römische Marmorfigur des 2. '
        'Jahrhunderts.',
    herkunft: 'Marie-Lan Nguyen, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Hera_Campana_Louvre_Ma2283.jpg',
  ),
  'Poseidon': AktenBild(
    datei: 'goetter/poseidon.webp',
    breite: 640,
    hoehe: 960,
    text:
        'Poseidon von der Insel Milos, Marmor, 125 bis 100 vor Christus. Er '
        'steht im Nationalmuseum in Athen.',
    herkunft: 'George E. Koronaios, CC0',
    url:
        'https://commons.wikimedia.org/wiki/File:Marble_statue_of_Poseidon_from_Melos._125-100_B.C.jpg',
  ),
  'Demeter': AktenBild(
    datei: 'goetter/demeter.webp',
    breite: 500,
    hoehe: 836,
    text:
        'Demeter aus ihrem Heiligtum in Knidos, um 350 vor Christus, heute '
        'im British Museum.',
    herkunft: 'Andres Rueda, CC BY 2.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Marble_statue_of_Demeter,_Sanctuary_of_Demeter,_Knidos,_350-330_BC_-_British_Museum.jpg',
  ),
  'Apollon': AktenBild(
    datei: 'goetter/apollon.webp',
    breite: 640,
    hoehe: 960,
    text: 'Der Apollo vom Belvedere in den Vatikanischen Museen.',
    herkunft: 'Marie-Lan Nguyen, CC BY 2.5',
    url:
        'https://commons.wikimedia.org/wiki/File:Belvedere_Apollo_Pio-Clementino_Inv1015_n3.jpg',
  ),
  'Artemis': AktenBild(
    datei: 'goetter/artemis.webp',
    breite: 720,
    hoehe: 960,
    text:
        'Die Diana von Versailles im Louvre. Artemis greift nach einem '
        'Pfeil, neben ihr springt ein Hirsch.',
    herkunft: 'Shonagon, CC0',
    url:
        'https://commons.wikimedia.org/wiki/File:Diane_de_Versailles_-_Mus%C3%A9e_du_Louvre_AGER_Ma_589.jpg',
  ),
  'Ares': AktenBild(
    datei: 'goetter/ares.webp',
    breite: 600,
    hoehe: 960,
    text:
        'Der Ares Ludovisi in Rom, eine römische Kopie nach einem '
        'griechischen Werk.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Ares_Ludovisi_Altemps_Inv8602_n2.jpg',
  ),
  'Aphrodite': AktenBild(
    datei: 'goetter/aphrodite.webp',
    breite: 572,
    hoehe: 960,
    text:
        'Die Venus von Milo im Louvre, griechischer Marmor, gefunden 1820 '
        'auf der Insel Milos.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Venus_de_Milo_Louvre_Ma399_n4.jpg',
  ),
  'Hephaistos': AktenBild(
    datei: 'goetter/hephaistos.webp',
    breite: 960,
    hoehe: 957,
    text:
        'Hephaistos gibt der Göttin Thetis die neuen Waffen für ihren Sohn '
        'Achill. Bemalte Trinkschale aus Athen, um 490 vor Christus.',
    herkunft: 'Foundry Painter (name vase), gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Hephaistos_Thetis_at_Kylix_by_the_Foundry_Painter_Antikensammlung_Berlin_F2294.jpg',
  ),
  'Athene': AktenBild(
    datei: 'goetter/athene.webp',
    breite: 540,
    hoehe: 960,
    text:
        'Die Athena Varvakeion in Athen. Sie ist eine kleine römische Kopie '
        'der riesigen Goldstatue im Parthenon.',
    herkunft: 'Nikos Kitsakis, CC BY 4.0',
    url: 'https://commons.wikimedia.org/wiki/File:Varvakeion_Athena.jpg',
  ),
  'Hermes': AktenBild(
    datei: 'goetter/hermes.webp',
    breite: 541,
    hoehe: 960,
    text:
        'Hermes mit dem kleinen Dionysos, gefunden 1877 in Olympia. Die '
        'Figur wird dem Bildhauer Praxiteles zugeschrieben.',
    herkunft: 'Dwaisman, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Hermes_and_the_infant_Dionysus_by_Praxiteles.jpg',
  ),
  'Dionysos': AktenBild(
    datei: 'goetter/dionysos.webp',
    breite: 858,
    hoehe: 960,
    text:
        'Dionysos im Schiff, umgeben von Delfinen und Weintrauben. '
        'Trinkschale des Exekias, um 530 vor Christus.',
    herkunft: 'Exekias, CC BY 2.5',
    url:
        'https://commons.wikimedia.org/wiki/File:Exekias_Dionysos_Staatliche_Antikensammlungen_2044.jpg',
  ),
  'Hekate': AktenBild(
    datei: 'goetter/hekate.webp',
    breite: 348,
    hoehe: 960,
    text:
        'Hekate mit drei Körpern, römische Marmorfigur in den Vatikanischen '
        'Museen.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Hecate_Chiaramonti_Inv1922.jpg',
  ),
  'Persephone': AktenBild(
    datei: 'goetter/persephone.webp',
    breite: 796,
    hoehe: 960,
    text:
        'Persephone und Hades auf ihrem Thron. Tontafel aus dem Heiligtum '
        'der Persephone in Lokri in Süditalien.',
    herkunft: 'AlMare, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Locri_Pinax_Of_Persephone_And_Hades.jpg',
  ),
  'Isis': AktenBild(
    datei: 'goetter/isis.webp',
    breite: 520,
    hoehe: 960,
    text:
        'Isis stillt den kleinen Horus. Ägyptische Statuette im Metropolitan '
        'Museum.',
    herkunft: 'unbekannt, CC0',
    url:
        'https://commons.wikimedia.org/wiki/File:Isis_nursing_Horus_MET_17.190.1641_front.jpg',
  ),
  'Osiris': AktenBild(
    datei: 'goetter/osiris.webp',
    breite: 723,
    hoehe: 960,
    text:
        'Osiris als Herrscher des Jenseits, Wandbild im Grab des Sennedjem '
        'bei Luxor.',
    herkunft: 'Ignati, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Detail_aus_dem_Grab_des_Sennudjem.jpg',
  ),
  'Bastet': AktenBild(
    datei: 'goetter/bastet.webp',
    breite: 640,
    hoehe: 960,
    text:
        'Die Gayer-Anderson-Katze im British Museum, Bronze aus der '
        'ägyptischen Spätzeit.',
    herkunft: 'unbekannt, CC BY 2.5',
    url:
        'https://commons.wikimedia.org/wiki/File:Gayer-Anderson_Cat_01-black.jpg',
  ),
  'Thoth': AktenBild(
    datei: 'goetter/thoth.webp',
    breite: 768,
    hoehe: 960,
    text:
        'Thoth in Gestalt eines Pavians. Ägyptische Figur im Metropolitan '
        'Museum.',
    herkunft: 'unbekannt, CC0',
    url:
        'https://commons.wikimedia.org/wiki/File:Thoth_as_baboon_MET_LC-10_130_1940_EGDP023515.jpg',
  ),
  'Maat': AktenBild(
    datei: 'goetter/maat.webp',
    breite: 723,
    hoehe: 960,
    text:
        'Maat mit ihrer Feder auf dem Kopf. Relief aus dem Grab des Königs '
        'Sethos I., heute in Florenz.',
    herkunft: 'NeverBeGameOver, CC BY 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Relief_of_Maat,_KV17,_Tomb_of_Seti_I,_Museo_Archeologico_Nazionale_Florence,_MET_Divine_Egypt_Dec_2025.jpg',
  ),
  'Odin': AktenBild(
    datei: 'goetter/odin.webp',
    breite: 330,
    hoehe: 484,
    text: 'Odin als Wanderer. Zeichnung von Georg von Rosen, 1886.',
    herkunft: 'Georg von Rosen, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Georg_von_Rosen_-_Oden_som_vandringsman,_1886_(Odin,_the_Wanderer).jpg',
  ),
  'Lakshmi': AktenBild(
    datei: 'goetter/lakshmi.webp',
    breite: 678,
    hoehe: 960,
    text: 'Lakshmi auf der Lotosblüte. Gemälde von Raja Ravi Varma, 1896.',
    herkunft: 'Raja Ravi Varma, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Raja_Ravi_Varma,_Goddess_Lakshmi,_1896.jpg',
  ),
  'Kali': AktenBild(
    datei: 'goetter/kali.webp',
    breite: 691,
    hoehe: 960,
    text: 'Kali. Druck nach Raja Ravi Varma.',
    herkunft: 'Raja Ravi Varma, gemeinfrei',
    url: 'https://commons.wikimedia.org/wiki/File:Kali_by_Raja_Ravi_Varma.jpg',
  ),
  'Brigid': AktenBild(
    datei: 'goetter/brigid.webp',
    breite: 946,
    hoehe: 960,
    text: 'Die Ankunft der Brigid. Gemälde von John Duncan, 1917.',
    herkunft: 'John Duncan, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Thecomingofbrideduncan1917.jpg',
  ),
  'Shiva': AktenBild(
    datei: 'goetter/shiva.webp',
    breite: 747,
    hoehe: 960,
    text: 'Shiva als Herr des Tanzes im Flammenkranz, Bronze aus Südindien.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Shiva_as_the_Lord_of_Dance_LACMA_edit.jpg',
  ),
  'Inanna': AktenBild(
    datei: 'goetter/inanna.webp',
    breite: 720,
    hoehe: 960,
    text:
        'Das Burney-Relief, um 1800 vor Christus. Viele Forscher erkennen '
        'darin Ischtar, andere ihre Schwester Ereschkigal.',
    herkunft: 'Gennadii Saus i Segura, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Relieve_Reina_de_la_Noche_(ca._1800_a.C).jpg',
  ),
  'Loki': AktenBild(
    datei: 'goetter/loki.webp',
    breite: 500,
    hoehe: 623,
    text:
        'Loki mit einem Fischernetz. Isländische Handschrift des 18. '
        'Jahrhunderts.',
    herkunft: 'unbekannt, gemeinfrei',
    url: 'https://commons.wikimedia.org/wiki/File:Processed_SAM_loki.jpg',
  ),
  'Mithras': AktenBild(
    datei: 'goetter/mithras.webp',
    breite: 960,
    hoehe: 886,
    text: 'Mithras tötet den Stier. Römisches Relief im Louvre.',
    herkunft: 'Jastrow, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Mithras_tauroctony_Louvre_Ma3441b.jpg',
  ),
  'Freya': AktenBild(
    datei: 'goetter/freya.webp',
    breite: 500,
    hoehe: 843,
    text:
        'Freya betrachtet ihre Halskette Brisingamen. Gemälde von James '
        'Doyle Penrose, 1890.',
    herkunft: 'James Doyle Penrose (1862-1932), gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Freyja_and_the_Necklace_by_James_Doyle_Penrose,_1890.jpg',
  ),
  'Sarasvati': AktenBild(
    datei: 'goetter/sarasvati.webp',
    breite: 500,
    hoehe: 809,
    text: 'Sarasvati mit der Laute Vina. Gemälde von Raja Ravi Varma, 1896.',
    herkunft: 'Raja Ravi Varma, gemeinfrei',
    url: 'https://commons.wikimedia.org/wiki/File:Saraswati.jpg',
  ),
  'Ganesha': AktenBild(
    datei: 'goetter/ganesha.webp',
    breite: 704,
    hoehe: 960,
    text: 'Ganesha auf seinem Thron. Indische Miniatur aus Basohli, um 1730.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Ganesha_Basohli_miniature_circa_1730_Dubost_p73.jpg',
  ),
  'Quan Yin': AktenBild(
    datei: 'goetter/quan_yin.webp',
    breite: 500,
    hoehe: 774,
    text:
        'Guanyin, Holzfigur aus China, um 1025. Sie steht im Kunstmuseum von '
        'Honolulu.',
    herkunft: 'Haa900, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Kuan-yan_bodhisattva,_Northern_Sung_dynasty,_China,_c._1025,_wood,_Honolulu_Academy_of_Arts.jpg',
  ),
  'Schamasch': AktenBild(
    datei: 'goetter/schamasch.webp',
    breite: 330,
    hoehe: 499,
    text:
        'Die Tafel des Schamasch aus Sippar, 9. Jahrhundert vor Christus. '
        'Der Sonnengott sitzt rechts, vor ihm steht die Sonnenscheibe.',
    herkunft: 'Katolophyromai, CC0',
    url: 'https://commons.wikimedia.org/wiki/File:Tablet_of_Shamash_(2).jpg',
  ),
  'Vishnu': AktenBild(
    datei: 'goetter/vishnu.webp',
    breite: 754,
    hoehe: 960,
    text: 'Vishnu, Miniatur zum Gedicht Gita Govinda.',
    herkunft: 'Manaku of Guler, gemeinfrei',
    url: 'https://commons.wikimedia.org/wiki/File:Vishnu_from_Gita_Govinda.jpg',
  ),
  'Krishna': AktenBild(
    datei: 'goetter/krishna.webp',
    breite: 500,
    hoehe: 731,
    text:
        'Krishna hält den Berg Govardhan wie einen Schirm über die Hirten. '
        'Indische Miniatur im Metropolitan Museum.',
    herkunft: 'Miskin, CC0',
    url:
        'https://commons.wikimedia.org/wiki/File:Krishna_Holds_Up_Mount_Govardhan_(MET_70694)_cropped.png',
  ),
  'Quetzalcóatl': AktenBild(
    datei: 'goetter/quetzalc_atl.webp',
    breite: 960,
    hoehe: 702,
    text:
        'Quetzalcóatl als gefiederte Schlange und als Gott des Windes. '
        'Mexikanische Bilderhandschrift des 16. Jahrhunderts.',
    herkunft: 'unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Quetzalc%C3%B3atl_como_la_serpiente_emplumada_y_el_dios_del_viento_Eh%C3%A9catl,_en_el_folio_19.jpg',
  ),
  'Thor': AktenBild(
    datei: 'goetter/thor.webp',
    breite: 649,
    hoehe: 960,
    text: 'Thor im Kampf mit den Riesen. Gemälde von Mårten Eskil Winge, 1872.',
    herkunft: 'Mårten Eskil Winge, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Thor%27s_Battle_Against_the_J%C3%B6tnar_(1872)_by_M%C3%A5rten_Eskil_Winge.jpg',
  ),
  'Frigg': AktenBild(
    datei: 'goetter/frigg.webp',
    breite: 960,
    hoehe: 652,
    text: 'Frigg spinnt die Wolken. Zeichnung von John Charles Dollman, 1909.',
    herkunft: 'John Charles Dollman, gemeinfrei',
    url: 'https://commons.wikimedia.org/wiki/File:FriggSpinning.jpg',
  ),
  'Marduk': AktenBild(
    datei: 'goetter/marduk.webp',
    breite: 960,
    hoehe: 708,
    text:
        'Ein Gott mit Blitzen jagt ein Mischwesen. Zeichnung von 1853 nach '
        'einem Relief aus Nimrud. Früher hielt man die beiden für Marduk und '
        'Tiamat. Wahrscheinlich ist es der Gott Ninurta mit dem Löwenadler '
        'Anzu.',
    herkunft: 'editor Austen Henry Layard , drawing by L. Gruner, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Chaos_Monster_and_Sun_God.png',
  ),
  'Tezcatlipoca': AktenBild(
    datei: 'goetter/tezcatlipoca.webp',
    breite: 960,
    hoehe: 960,
    text:
        'Tezcatlipoca auf Seite 17 des Codex Borgia, einer mexikanischen '
        'Bilderhandschrift aus der Zeit vor den Spaniern. Um ihn herum '
        'stehen die zwanzig Tageszeichen.',
    herkunft: 'unbekannt, gemeinfrei',
    url: 'https://commons.wikimedia.org/wiki/File:Codex_Borgia_page_17.jpg',
  ),
  'Anubis': AktenBild(
    datei: 'goetter/anubis.webp',
    breite: 500,
    hoehe: 375,
    text:
        'Anubis als liegender Schakal. Holzfigur aus dem Grab des '
        'Tutanchamun, um 1325 vor Christus.',
    herkunft: 'Jon Bodsworth, frei verwendbar',
    url: 'https://commons.wikimedia.org/wiki/File:Tutankhamun_jackal.jpg',
  ),
  'Horus': AktenBild(
    datei: 'goetter/horus.webp',
    breite: 631,
    hoehe: 960,
    text:
        'Horus als Falke mit der Doppelkrone. Granitstatue im Tempel von '
        'Edfu.',
    herkunft: 'Marc Ryckaert, CC BY-SA 4.0',
    url: 'https://commons.wikimedia.org/wiki/File:Edfu_Horus_R02.jpg',
  ),
};
