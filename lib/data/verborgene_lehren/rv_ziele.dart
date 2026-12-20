// Target pictures for the blind test in remote viewing. All are real
// photographs from Wikimedia Commons with a free licence. [RvZiel.art] keeps
// the four choices of one round clearly different.

class RvZiel {
  const RvZiel(this.id, this.art, this.text, this.herkunft, this.url);

  final String id;

  /// Kind of motif, for example 'burg'.
  final String art;
  final String text;
  final String herkunft;
  final String url;

  String get datei => 'verborgen/ziele/$id.webp';
}

const rvZiele = [
  RvZiel(
      'z01',
      'bruecke',
      'Alte Steinbrücke mit mehreren Bögen über einem ruhigen Fluss.',
      'Jacek Halicki, CC BY-SA 3.0 pl',
      'https://commons.wikimedia.org/wiki/File:2014_Bardo,_most_gotycki,_10.JPG'),
  RvZiel(
      'z02',
      'bruecke',
      'Platz mit Laternen am Fluss, dahinter eine Hängebrücke im Abendlicht.',
      'Moahim, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2017_-_%D0%9A%D0%B8%D1%97%D0%B2_-_%D0%A1%D0%B2%D1%96%D1%82%D0%B0%D0%BD%D0%BE%D0%BA_%D0%BD%D0%B0%D0%B4_%D0%94%D0%BD%D1%96%D0%BF%D1%80%D0%BE%D0%BC.jpg'),
  RvZiel(
      'z03',
      'leuchtturm',
      'Roter Leuchtturm auf einem Felsen im Meer.',
      'Gordon Leggett, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2016-11-13_01_Kjeungskj%C3%A6r_Lighthouse,_S%C3%B8r-Tr%C3%B8ndelag,_Norway.jpg'),
  RvZiel(
      'z04',
      'sterne',
      'Sternspuren im Kreis über einem Leuchtturm bei Nacht.',
      'Antoine Lamielle, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2017-04_Circumpolar_trails_sunset_at_La_Hague_lighthouse.jpg'),
  RvZiel(
      'z05',
      'kueste',
      'Grüne Steilküste mit kleinem weißem Leuchtturm.',
      'Superbass, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2019-07-20-Dingle_Lighthouse-0673.jpg'),
  RvZiel(
      'z06',
      'muehle',
      'Dunkle Holzwindmühle auf einer Wiese.',
      'DeFacto, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Brill_windmill_April_2017.jpg'),
  RvZiel(
      'z07',
      'muehle',
      'Runde Steinwindmühle mit schrägen Flügeln.',
      'Benh LIEU SONG, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Moulin_Moidrey.jpg'),
  RvZiel(
      'z08',
      'burg',
      'Burg am See vor hohen Bergen in der Dämmerung.',
      'Giles Laurent, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:001_Chateau_de_Chillon_and_Dents_du_Midi_Photo_by_Giles_Laurent.jpg'),
  RvZiel(
      'z09',
      'burg',
      'Burg auf einem Felsen über einem vereisten See.',
      'Jakub Hałun, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:20170305_Niedzica_zamek_5195.jpg'),
  RvZiel(
      'z10',
      'burg',
      'Schloss, das sich im Herbst im Wasser spiegelt.',
      'Rbrechko, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:46-233-0009_Svirzh_Castle_RB.jpg'),
  RvZiel(
      'z11',
      'hoehle',
      'Weiße Tropfsteine, die von der Decke hängen.',
      'Jacek Halicki, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2015_Jaskinia_Nied%C5%BAwiedzia_w_Kletnie,_szata_naciekowa_26.jpg'),
  RvZiel(
      'z12',
      'hoehle',
      'Offene Höhle mit Blick in den grünen Wald.',
      'Uoaei1, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Baden_K%C3%B6nigsh%C3%B6hle_01.jpg'),
  RvZiel(
      'z13',
      'schiff',
      'Kreuzfahrtschiff zwischen Eisschollen.',
      'Gordon Leggett, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2015-09-18_MS_OCEAN_ENDEAVOUR_-_IMO_7625811,_at_Qeqertarsuaq_Island_(Karrat_Fjord),_Greenland.jpg'),
  RvZiel(
      'z14',
      'schiff',
      'Weiße Fähre in einem Fluss voller Eis.',
      'Cephas, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Alphonse-Desjardins_(cropped).jpg'),
  RvZiel(
      'z15',
      'flugzeug',
      'Passagierflugzeug vor einem verschneiten Vulkan.',
      'Nikita Zhuravlev, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Aurora_Airlines_-_Airbus_A319_-_RA-73678.png'),
  RvZiel(
      'z16',
      'vogel',
      'Leichter Drachenflieger mit einer Reihe großer Vögel.',
      'Roy Egloff, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:CH.VD.Bex_2007-09-02_Airshow_287_16x9-R_5120x2880.jpg'),
  RvZiel(
      'z17',
      'fallschirm',
      'Mehrere blaue Fallschirme am Himmel.',
      'Roy Egloff, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:CH.VD.Bex_2007-09-02_Airshow_396_16x9-R_5120x2880_(cropped).jpg'),
  RvZiel('z18', 'berg', 'Rote, zackige Felsnadeln.', 'Myrabella, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:01_Calanche_Piana.jpg'),
  RvZiel(
      'z19',
      'see',
      'Türkisfarbener Bergsee von oben.',
      'Chensiyuan, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:1_lake_louise_pano_2019.jpg'),
  RvZiel(
      'z20',
      'zug',
      'Schwarze Dampflokomotive am Bahnsteig.',
      'JoachimKohler-HB, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:%22Pannekoektrein%22_Station_Marrum-Westernijkerk.jpg'),
  RvZiel(
      'z21',
      'zug',
      'Grüne Dampflokomotive im Freien.',
      'CEphoto, Uwe Aranas, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Chiang_Mai_Thailand_Chiang-Mai-Railway-Station-08.jpg'),
  RvZiel(
      'z22',
      'tunnel',
      'Eisenbahntunnel mit Lichtern.',
      'Siegele Roland, CC BY-SA 3.0 at',
      'https://commons.wikimedia.org/wiki/File:2010-10-09_Arlbergtunnel.jpg'),
  RvZiel(
      'z23',
      'aufzug',
      'Glaskugel auf Schienen an einem steilen Hang.',
      'Diego Delso, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Ascensor_del_Monte_de_San_Pedro,_La_Coru%C3%B1a,_Espa%C3%B1a,_2015-09-25,_DD_113.JPG'),
  RvZiel(
      'z24',
      'insel',
      'Runde Vulkaninsel im blauen Meer von oben.',
      'Carsten Steger, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Aerial_image_of_Alicudi_(view_from_the_south).jpg'),
  RvZiel(
      'z25',
      'berg',
      'Gerippter Vulkankegel im Morgenlicht mit Rauch.',
      'Jakub Hałun, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Batok,_view_from_Bromo_volcano,_Java,_Indonesia,_20220820_0539_9409.jpg'),
  RvZiel(
      'z26',
      'ballon',
      'Bunter Heißluftballon, der am Boden zusammenfällt.',
      'Jakub Hałun, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:20090502_Collapsing_a_balloon_Yangshuo_5928.jpg'),
  RvZiel(
      'z27',
      'ballon',
      'Roter Heißluftballon über einem Feld.',
      'Jakub Hałun, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:20190720_Jurajskie_Zawody_Balonowe_0706_0446_DxO.jpg'),
  RvZiel(
      'z28',
      'menschen',
      'Fischer schieben ein Boot aus dem Wasser.',
      'Tomascastelazo, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Acapulco_fishermen.jpg'),
  RvZiel(
      'z29',
      'strand',
      'Sandweg zwischen Holzzäunen in den Dünen.',
      'Jebulon, CC0',
      'https://commons.wikimedia.org/wiki/File:Acc%C3%A8s_plage,_Sainte-Marie,_R%C3%A9_island,_august_2015.jpg'),
  RvZiel(
      'z30',
      'strand',
      'Strand mit einer Reihe Strandkörbe.',
      'Radomianin, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Baltic_Sea_view_from_Schmiedeberg_hill_in_Rerik,_2025-06-23.jpg'),
  RvZiel(
      'z31',
      'blumen',
      'Wald voller blauer Blumen mit einem Weg.',
      'Rhododendrites, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Bluebells_in_the_Brooklyn_Botanic_Garden_(42915p).jpg'),
  RvZiel(
      'z32',
      'bank',
      'Verzierte Gartenbank vor Efeu.',
      'Dietmar Rabich, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Bredevoort_(NL),_Parkbank_--_2016_--_1398.jpg'),
  RvZiel(
      'z33',
      'tor',
      'Runde Maueröffnung mit Blick in einen Garten.',
      'Dominicus Johannes Bergsma, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Doorgang_in_muur._Locatie,_Chinese_tuin_Het_Verborgen_Rijk_van_Ming._Locatie._Hortus_Haren_01.jpg'),
  RvZiel(
      'z34',
      'pferd',
      'Zwei Pferde ziehen einen Pflug.',
      'Ralf Roletschek, CC BY-SA 2.5',
      'https://commons.wikimedia.org/wiki/File:04-09-12-Schaupfl%C3%BCgen-Fahrenwalde-RalfR-IMG_1232.jpg'),
  RvZiel(
      'z35',
      'pferd',
      'Helles Pferd mit dunklem Fohlen im flachen Wasser.',
      'Alberto-g-rovi, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Animales-aiguamolls_l%27emporda-2013_(8).JPG'),
  RvZiel(
      'z36',
      'pferd',
      'Schwarzer Umriss eines Pferdes vor gelbem Himmel.',
      'Dietrich Krieger, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Auf_dem_Gehrenberg_6.jpg'),
  RvZiel(
      'z37',
      'buecher',
      'Hohe, moderne Bücherregale in vielen Reihen.',
      'Diego Delso, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Biblioteca_Vasconcelos,_Ciudad_de_M%C3%A9xico,_M%C3%A9xico,_2015-07-20,_DD_16-18_HDR.JPG'),
  RvZiel(
      'z38',
      'saal',
      'Langer Saal mit Säulen und Holzbänken.',
      'Terragio67, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Cesena_-_Biblioteca_Malatestiana_-_2025-09-09_22-03-05_001.jpg'),
  RvZiel(
      'z39',
      'buecher',
      'Prunkvoller alter Büchersaal mit Globen.',
      'Václav Jiroušek, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Clementinum_baroque_library_2.jpg'),
  RvZiel(
      'z40',
      'blitz',
      'Blitz am violetten Himmel über einem Baum.',
      'Friedrich Haag, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:004_2018_05_14_Extremes_Wetter.jpg'),
  RvZiel(
      'z41',
      'blitz',
      'Grün leuchtender Turm und Blitze.',
      'Linie29, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Funkturm_Arsenal_Blitze.jpg'),
  RvZiel(
      'z42',
      'schiff',
      'Segelschiff in einem Hafen vor bunten Häusern.',
      'Christian Ferrer, CC BY 4.0',
      'https://commons.wikimedia.org/wiki/File:Escale_%C3%A0_S%C3%A8te_2022_D.jpg'),
  RvZiel(
      'z43',
      'schiff',
      'Großer Dreimaster am Kai bei Sonnenuntergang.',
      'Christian Ferrer, CC BY 4.0',
      'https://commons.wikimedia.org/wiki/File:Escale_%C3%A0_S%C3%A8te_2022_G.jpg'),
  RvZiel(
      'z44',
      'treppe',
      'Blau gestrichene Gasse mit Stufen.',
      'Fbrandao.1963, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2018_01_(Blue)_-_Chaouen.jpg'),
  RvZiel(
      'z45',
      'treppe',
      'Wendeltreppe, von unten gesehen.',
      'Hans A. Rosbach, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Alberta_iel%C4%81_12_20120728-05.JPG'),
  RvZiel(
      'z46',
      'statue',
      'Grüne Bronzefigur mit Flügeln auf einem Dach.',
      'Hubertl, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2014-12-18_Fortuna,_Johannes_Benk_at_Neue_Burg,_Vienna_-hu-_6224.jpg'),
  RvZiel(
      'z47',
      'statue',
      'Marmorbüste eines Mannes mit langem Haar.',
      'François Dieussart, gemeinfrei',
      'https://commons.wikimedia.org/wiki/File:Fran%C3%A7ois_Dieussart_-_Bust_of_Archduke_Leopold_Wilhelm_of_Austria.jpg'),
  RvZiel(
      'z48',
      'wasserfall',
      'Wasserfall unter einem kleinen Tempel am Hang.',
      'AngMoKio, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Chang_Chun_Shrine_amk.jpg'),
  RvZiel(
      'z49',
      'tempel',
      'Breiter Tempel mit gelbem Dach und roten Säulen.',
      'CEphoto, Uwe Aranas, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Kaohsiung_Taiwan_Kaohsiung-Confucius-Temple-01.jpg'),
  RvZiel(
      'z50',
      'regenbogen',
      'Klosterberg mit einem Regenbogen.',
      'Eric Kilby, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Mont-Saint-Michel_with_the_rainbow.jpg'),
  RvZiel(
      'z51',
      'turm',
      'Schmales Hochhaus mit spitzem Dach.',
      'Norbert Nagel, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:01-01-2014_-_Messeturm_-_trade_fair_tower_-_Frankfurt-_Germany_-_01.jpg'),
  RvZiel(
      'z52',
      'schnee',
      'Runder Metallturm und Hütte im Schnee.',
      'Jacek Halicki, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2015_Wie%C5%BCa_widokowa_na_Bor%C3%B3wkowej_01.jpg'),
  RvZiel(
      'z53',
      'nebel',
      'Hügel mit Herbstwald und Nebel im Tal.',
      'Rbrechko, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:21-224-5054_NNP_Synevyr_RB_18.jpg'),
  RvZiel('z54', 'nebel', 'Bäume im goldenen Nebel.', 'Kuhnmi, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Baumsilhouetten_am_Uetliberg_mit_Novembernebel_und_Sonnenstrahlen.jpg'),
  RvZiel(
      'z55',
      'wasserfall',
      'Vereister, großer Wasserfall.',
      'The Cosmonaut, editing by Wilfredor, CC BY-SA 2.5 ca',
      'https://commons.wikimedia.org/wiki/File:American_and_Bridal_Veil_Falls_winter.jpg'),
  RvZiel(
      'z56',
      'wasserfall',
      'Wasserfall im dichten Wald mit Farnen.',
      'Dietmar Rabich, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Beech_Forest_(AU),_Great_Otway_National_Park,_Beauchamp_Falls_--_2019_--_1271.jpg'),
  RvZiel(
      'z57',
      'baum',
      'Einzelner schiefer Baum an einem Sandweg.',
      'Kreuzschnabel, CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:2014_Track_on_Fremington_Edge.jpg'),
  RvZiel(
      'z58',
      'nebel',
      'Allee mit alten Bäumen im Nebel.',
      'Superbass, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2019-11-30-Marienallee_Dahlem-7978.jpg'),
  RvZiel(
      'z59',
      'gasse',
      'Enge Gasse mit Laterne am Abend.',
      'Superbass, CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:2025-07-28-rue_du_Petit-Fort_(Dinan)-4472.jpg'),
];
