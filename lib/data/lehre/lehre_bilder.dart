// One picture per teaching, by its id.

import '../akten/akten_modell.dart';

const lehreBilder = <String, AktenBild>{
  '48_gesetze': AktenBild(
    datei: 'lehren/gesetze.webp',
    breite: 843,
    hoehe: 1216,
    text:
        'Ludwig XIV., gemalt von Hyacinthe Rigaud. Kaum jemand beherrschte '
        'das Spiel bei Hofe wie er.',
    herkunft: 'Foto: Matthieu.lett.ube, CC BY 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Hyacinthe_Rigaud%2C_Portrait'
        '_de_Louis_XIV_en_grand_manteau_royal%2C_1701-1702%2C_Paris%2C_mus%C3'
        '%A9e_du_Louvre.jpg',
  ),
  'tabula_smaragdina': AktenBild(
    datei: 'lehren/smaragd.webp',
    breite: 960,
    hoehe: 749,
    text:
        'Die Smaragdtafel als Felsen, aus einem Buch von Heinrich Khunrath, '
        'vor 1606.',
    herkunft: 'Heinrich Khunrath, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Smaragdtafel_-_Amphitheatrum'
        '_sapientiae_aeternae.jpg',
  ),
  'rosenkreuzer': AktenBild(
    datei: 'lehren/rosen.webp',
    breite: 966,
    hoehe: 1216,
    text:
        'Der Tempel der Rosenkreuzer auf Rädern, Kupferstich von 1618.',
    herkunft: 'Theophilus Schweighardt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Templeofrosycross_highres.pn'
        'g',
  ),
  'angelus_silesius': AktenBild(
    datei: 'lehren/silesius.webp',
    breite: 1001,
    hoehe: 1216,
    text:
        'Johannes Scheffler, der sich Angelus Silesius nannte.',
    herkunft: 'Unbekannt, 1677, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Johannes_Scheffler.jpg',
  ),
  'hermetische_gesetze': AktenBild(
    datei: 'lehren/hermes.webp',
    breite: 878,
    hoehe: 875,
    text:
        'Hermes Trismegistos überreicht seine Lehre. Bild im Fußboden des '
        'Doms von Siena.',
    herkunft: 'Giovanni di Stefano, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Hermes_Trismegistus_Sienna_C'
        'athedral_Mosaic.jpg',
  ),
  'stoische_uebungen': AktenBild(
    datei: 'lehren/stoa.webp',
    breite: 500,
    hoehe: 708,
    text:
        'Der Philosoph Seneca, römische Büste in Berlin.',
    herkunft: 'Sergey Sosnovskiy, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Seneca._Double_herm_with_por'
        'traits_of_Socrates_and_roman_philosopher_Seneca.jpg',
  ),
  'mystische_meditation': AktenBild(
    datei: 'lehren/mystik.webp',
    breite: 831,
    hoehe: 1216,
    text:
        'Hildegard von Bingen empfängt eine Eingebung und schreibt sie auf.',
    herkunft: 'Rupertsberger Codex, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Hildegard_von_Bingen.jpg',
  ),
  'clausewitz_vom_kriege': AktenBild(
    datei: 'lehren/clausewitz.webp',
    breite: 500,
    hoehe: 622,
    text:
        'Carl von Clausewitz.',
    herkunft: 'Karl Wilhelm Wach, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Clausewitz.jpg',
  ),
  'einstein_planck': AktenBild(
    datei: 'lehren/planck.webp',
    breite: 1216,
    hoehe: 875,
    text:
        'Berlin, 12. November 1931: Nernst, Einstein, Planck, Millikan und '
        'von Laue.',
    herkunft: 'Unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Nernst%2C_Einstein%2C_Planck'
        '%2C_Millikan%2C_Laue_in_1931.jpg',
  ),
  'mark_aurel': AktenBild(
    datei: 'lehren/aurel.webp',
    breite: 1216,
    hoehe: 810,
    text:
        'Kaiser Mark Aurel zu Pferd. Die Statue steht in Rom.',
    herkunft: 'Nicholas Hartmann, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Rome_Capitoline_Marcus_Aurel'
        'ius_statue_original.jpg',
  ),
  'humboldt_kosmos': AktenBild(
    datei: 'lehren/humboldt.webp',
    breite: 1216,
    hoehe: 871,
    text:
        'Humboldt und Bonpland am Fuß des Chimborazo.',
    herkunft: 'Friedrich Georg Weitsch, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Humboldt-Bonpland_Chimborazo'
        '.jpg',
  ),
  'geldwissen': AktenBild(
    datei: 'lehren/geldwissen.webp',
    breite: 960,
    hoehe: 994,
    text:
        'Der Geldwechsler und seine Frau, gemalt 1514.',
    herkunft: 'Quentin Massys, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Quinten_Massijs_%28I%29_-_Th'
        'e_Moneylender_and_his_Wife_-_WGA14281.jpg',
  ),
  'gedaechtnis': AktenBild(
    datei: 'lehren/gedaechtnis.webp',
    breite: 500,
    hoehe: 345,
    text:
        'Das innere Auge sieht Bilder, an denen das Gedächtnis hängt. Aus '
        'einem Buch von 1617.',
    herkunft: 'Robert Fludd, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Oculus_imaginationis_inTract'
        'atus_1_Section_2_Portion_3_Robert_Fludd%E2%80%99s_Ars_Memoriae_Fludd'
        '%2C_1617.jpg',
  ),
  'denkfehler': AktenBild(
    datei: 'lehren/denkfehler.webp',
    breite: 1216,
    hoehe: 1032,
    text:
        'Hase oder Ente? Beides steckt in derselben Zeichnung von 1892.',
    herkunft: 'Fliegende Blätter, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Kaninchen_und_Ente.png',
  ),
  'entscheiden': AktenBild(
    datei: 'lehren/entscheiden.webp',
    breite: 960,
    hoehe: 834,
    text:
        'New York, 15. Januar 2009: Nach der Landung auf dem Hudson stehen '
        'alle auf den Tragflächen.',
    herkunft: 'Greg L, CC BY 2.0',
    url:
        'https://commons.wikimedia.org/wiki/File:US_Airways_Flight_1549_%28N1'
        '06US%29_after_crashing_into_the_Hudson_River_%28crop_1%29.jpg',
  ),
  'tao_te_king': AktenBild(
    datei: 'lehren/tao.webp',
    breite: 500,
    hoehe: 911,
    text:
        'Laotse reitet auf einem Ochsen nach Westen.',
    herkunft: 'Zhang Lu, um 1500, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Zhang_Lu-Laozi_Riding_an_Ox.'
        'jpg',
  ),
  'gilgamesch': AktenBild(
    datei: 'lehren/gilgamesch.webp',
    breite: 912,
    hoehe: 1216,
    text:
        'Der Held mit dem Löwen aus dem Palast Sargons, oft Gilgamesch '
        'genannt. Heute im Louvre.',
    herkunft: 'Roi Roiability, CC BY-SA 2.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Hero_mastering_a_lion-AO_198'
        '62-Paris_2016_%2830109929844%29.jpg',
  ),
  'platon_atlantis': AktenBild(
    datei: 'lehren/platon.webp',
    breite: 500,
    hoehe: 654,
    text:
        'Platon zeigt nach oben, Aristoteles auf die Erde. Ausschnitt aus '
        'der „Schule von Athen“.',
    herkunft: 'Raffael, 1509, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Sanzio_01_Plato_Aristotle.jp'
        'g',
  ),
  'upanishaden': AktenBild(
    datei: 'lehren/upani.webp',
    breite: 1216,
    hoehe: 542,
    text:
        'Eine Seite der Prashna-Upanishad.',
    herkunft: 'Ms Sarah Welch, CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Prashna_Upanishad_sample_man'
        'uscript_page%2C_Sanskrit%2C_Devanagari_script.jpg',
  ),
  'weisheit_urvoelker': AktenBild(
    datei: 'lehren/urvoelker.webp',
    breite: 1216,
    hoehe: 912,
    text:
        'Felsbild am Nourlangie Rock im Norden Australiens.',
    herkunft: 'Saint amand, CC0',
    url:
        'https://commons.wikimedia.org/wiki/File:Nourlangie_Rock_Art_1.jpg',
  ),
  'hebel_ueberzeugung': AktenBild(
    datei: 'lehren/hebel.webp',
    breite: 1216,
    hoehe: 878,
    text:
        'Schaufenster eines Schuhhauses in Wertheim. „Winter-Schlussverkauf“ '
        'heißt: nur noch kurz.',
    herkunft: 'Landesarchiv Baden-Württemberg, CC BY 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Schaufenster_des_Schuhauses_'
        'Christoph_Diehm%2C_Maingasse_5_mit_Werbung_%22Winter-Schlussverkauf%'
        '22_-_LABW_-_Staatsarchiv_Wertheim_S-N_70_G_3149.jpg',
  ),
  'verhandeln': AktenBild(
    datei: 'lehren/verhandeln.webp',
    breite: 1216,
    hoehe: 810,
    text:
        'Camp David, 7. September 1978: Menachem Begin, Jimmy Carter und '
        'Anwar as-Sadat.',
    herkunft: 'Bill Fitz-Patrick, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Begin%2C_Carter_and_Sadat_at'
        '_Camp_David_1978.jpg',
  ),
  'rhetorik_aristoteles': AktenBild(
    datei: 'lehren/rhetorik.webp',
    breite: 330,
    hoehe: 442,
    text:
        'Aristoteles, römische Kopie nach einem Werk des Lysippos.',
    herkunft: 'Palazzo Altemps, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Aristotle_Altemps_Inv8575.jp'
        'g',
  ),
  'sunzi': AktenBild(
    datei: 'lehren/sunzi.webp',
    breite: 1216,
    hoehe: 925,
    text:
        '„Die Kunst des Krieges“ als Buch aus Bambusstreifen.',
    herkunft: 'vlasta2, CC BY 2.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Bamboo_book_-_unfolded_-_UCR'
        '.jpg',
  ),
  'gracian_handorakel': AktenBild(
    datei: 'lehren/gracian.webp',
    breite: 500,
    hoehe: 628,
    text:
        'Baltasar Gracián, Bildnis aus Graus in Spanien.',
    herkunft: 'Unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Baltasar_Graci%C3%A1n_%28ret'
        'rato_de_Graus2%29.jpg',
  ),
  'machiavelli_fuerst': AktenBild(
    datei: 'lehren/machiavelli.webp',
    breite: 945,
    hoehe: 1216,
    text:
        'Niccolò Machiavelli.',
    herkunft: 'Santi di Tito, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Portrait_of_Niccol%C3%B2_Mac'
        'hiavelli_by_Santi_di_Tito.jpg',
  ),
  'schopenhauer_recht': AktenBild(
    datei: 'lehren/schopenhauer.webp',
    breite: 929,
    hoehe: 1216,
    text:
        'Arthur Schopenhauer im Jahr 1859.',
    herkunft: 'Johann Schäfer, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Arthur_Schopenhauer_by_J_Sch'
        '%C3%A4fer%2C_1859.jpg',
  ),
  'le_bon_massen': AktenBild(
    datei: 'lehren/lebon.webp',
    breite: 1033,
    hoehe: 990,
    text:
        'Gustave Le Bon um 1900.',
    herkunft: 'Unbekannt, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Gustave_Le_Bon_about_1900.jp'
        'g',
  ),
  'behauptungen_pruefen': AktenBild(
    datei: 'lehren/pruefen.webp',
    breite: 500,
    hoehe: 646,
    text:
        'Ein Leser mit Lupe, gemalt 1895.',
    herkunft: 'Lesser Ury, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:Lesser_Ury_Leser_mit_Lupe.jp'
        'g',
  ),
  'chaos_ordnung': AktenBild(
    datei: 'lehren/chaos.webp',
    breite: 1216,
    hoehe: 912,
    text:
        'Ein Licht am Ende eines Doppelpendels. Die Bahn wiederholt sich nie.',
    herkunft: 'Cristian V., CC BY-SA 4.0',
    url:
        'https://commons.wikimedia.org/wiki/File:Chaos_Theory_%26_Double_Pend'
        'ulum_-_4.jpg',
  ),
  'gehirn_lernen': AktenBild(
    datei: 'lehren/gehirn.webp',
    breite: 500,
    hoehe: 585,
    text:
        'Nervenzellen aus dem Kleinhirn einer Taube, gezeichnet 1899.',
    herkunft: 'Santiago Ramón y Cajal, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:PurkinjeCell.jpg',
  ),
  'platon_staat': AktenBild(
    datei: 'lehren/staat.webp',
    breite: 500,
    hoehe: 527,
    text:
        'Ein Stück Papyrus aus dem 3. Jahrhundert mit Worten aus Platons '
        '„Staat“.',
    herkunft: 'Papyrus Oxyrhynchus 3679, gemeinfrei',
    url:
        'https://commons.wikimedia.org/wiki/File:P._Oxy._LII_3679.jpg',
  ),
};
