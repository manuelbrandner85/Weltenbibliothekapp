// Author and licence of the Wikimedia Commons pictures on the maps.
// Read from the Commons API, December 2026.

class KartenBildnachweis {
  const KartenBildnachweis(this.urheber, this.lizenz);

  final String urheber;
  final String lizenz;
}

final _commonsDatei = RegExp(
  r'^https://(?:upload|thumb)\.wikimedia\.org/wikipedia/commons/(?:thumb/)?'
  r'[0-9a-f]/[0-9a-f]{2}/([^/?]+)',
);

/// Commons file name of a picture address, with underscores.
String? commonsDatei(String url) {
  final name = _commonsDatei.firstMatch(url)?.group(1);
  if (name == null) return null;
  try {
    return Uri.decodeComponent(name);
  } catch (_) {
    return name;
  }
}

/// Page with author, licence and original size.
Uri? commonsSeite(String url) {
  final datei = commonsDatei(url);
  return datei == null
      ? null
      : Uri.https('commons.wikimedia.org', '/wiki/File:$datei');
}

KartenBildnachweis? kartenBildnachweis(String url) =>
    kartenBildnachweise[commonsDatei(url)];

const kartenBildnachweise = <String, KartenBildnachweis>{
  '"Pyramids_of_Ghizeh."_1893.jpg':
      KartenBildnachweis('Junghaendel, R. M', 'keine bekannten Beschränkungen'),
  '1211_Avenue_of_the_Americas.jpg':
      KartenBildnachweis('Coolcaesar at English Wikipedia', 'CC BY-SA 3.0'),
  '1860s_photo_of_the_Amritsar_Golden_Temple_with_the_British_style_Gothic_Clock_Tower.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  '1907_Cremation_of_Care.jpg':
      KartenBildnachweis('Gabriel Moulin', 'gemeinfrei'),
  '2013_Solstice_Newgrange.jpg': KartenBildnachweis('Dentp', 'CC BY-SA 4.0'),
  '2020-02-11_Teotihuacan_la_Avenida_de_los_Muertos_y_la_Pirámide_del_Sol.jpg':
      KartenBildnachweis('Burkhard Mücke', 'CC BY-SA 4.0'),
  '50_Hudson_Yards_(55379880087).jpg':
      KartenBildnachweis('Ajay Suresh', 'CC BY 4.0'),
  '9M-MRO_Boeing_777_Malaysia_Airlines_October_2013.jpg':
      KartenBildnachweis('Paul Rowbotham', 'CC BY-SA 2.0'),
  'A_Man_on_the_Moon,_AS11-40-5903_(cropped).jpg':
      KartenBildnachweis('Neil A. Armstrong', 'gemeinfrei'),
  'A_view_of_the_Bank_of_England,_Threadneedle_Street,_London_(NYPL_Hades-280166-1253467).tiff':
      KartenBildnachweis('Scan by NYPL', 'gemeinfrei'),
  'Aconcagua2016.jpg':
      KartenBildnachweis('Bjørn Christian Tørrissen', 'CC BY-SA 4.0'),
  'Aconcagua_(aerial).jpg':
      KartenBildnachweis('Original photo: Beatriz Moisset', 'CC BY-SA 3.0'),
  'Adyar_TG.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Aerial_image_of_the_Karlsruhe_Schlossgarten_(view_from_the_south).jpg':
      KartenBildnachweis('Carsten Steger', 'CC BY-SA 4.0'),
  'Aerial_view_of_CIA_headquarters,_Langley,_Virginia_14760v.jpg':
      KartenBildnachweis('Carol M. Highsmith', 'gemeinfrei'),
  'Aerial_view_of_Pripyat.jpg':
      KartenBildnachweis('Omar David Sandoval Sida', 'CC BY-SA 4.0'),
  'Aerial_view_of_the_Philadelphia_Naval_Shipyard_Reserve_Basin_on_19_May_1955_(80-G-668655).jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Afgevaardigden_op_het_Congres_van_Wenen,_1814-1815_Der_Wiener_Congress_1815._Sitzung_der_Bevollmächtigten_der_acht_an_dem_Tractate_von_Paris_betheiligten_Mächte_(titel_op_object),_RP-P-OB-87.274_(cropped).jpg':
      KartenBildnachweis('Rijksmuseum', 'CC0 (gemeinfrei)'),
  'Ahilya_Ghat_by_the_Ganges,_Varanasi.jpg':
      KartenBildnachweis('Ken Wieland', 'CC BY-SA 2.0'),
  'Ahu-Akivi-1.JPG': KartenBildnachweis('Ian Sewell', 'CC BY-SA 3.0'),
  'AhuTongariki.JPG': KartenBildnachweis('Ian Sewell', 'CC BY 2.5'),
  'Ai-Petri_-_view2.jpg': KartenBildnachweis('Tiia Monto', 'CC BY-SA 3.0'),
  'AinuSan.jpg': KartenBildnachweis('Torbenbrinker', 'CC BY-SA 3.0'),
  'Al_Deir_Petra.JPG': KartenBildnachweis('Azurfrog', 'CC BY-SA 3.0'),
  'Al_khazneh.jpg': KartenBildnachweis('Susanahajer', 'CC BY-SA 3.0'),
  'Albert_Stubblebine_(US_Army_major_general).jpg': KartenBildnachweis(
    'US Army Office of Public Affairs. Unknown photographer',
    'gemeinfrei',
  ),
  'Alex_Jones_DC_Press_Conference_2018-2.jpg':
      KartenBildnachweis('Jaredlholt', 'CC BY-SA 4.0'),
  'All_Gizah_Pyramids.jpg':
      KartenBildnachweis('Ricardo Liberato', 'CC BY-SA 2.0'),
  'Allen_Hynek_Jacques_Vallee_1.jpg':
      KartenBildnachweis('United States Government', 'gemeinfrei'),
  'Althingi_protest_iceland_04.04.2016.png':
      KartenBildnachweis('Thorgnyrthoroddsen', 'CC BY-SA 3.0'),
  'Ancient_City_of_Damascus-107601_(retouched).jpg': KartenBildnachweis(
    'Francesco Bandarin (Minor retouching done by Robert Prazeres)',
    'CC BY-SA 3.0 igo',
  ),
  'Angkor1866.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Angkor_Thom_(II).jpg':
      KartenBildnachweis('Supanut Arunoprayote', 'CC BY 4.0'),
  'Angkor_Wat.jpg':
      KartenBildnachweis('Bjørn Christian Tørrissen', 'CC BY-SA 4.0'),
  'Angkor_Wat_with_its_reflection_(cropped).jpg':
      KartenBildnachweis('Satdeep Gill', 'CC BY-SA 4.0'),
  'Anonymous_-_Prise_de_la_Bastille.jpg':
      KartenBildnachweis('Unidentified painter', 'gemeinfrei'),
  'Aoraki_Mount_Cook.JPG': KartenBildnachweis('C.M. Lynch', 'CC BY-SA 3.0'),
  'Apollo_11_Launch_-_GPN-2000-000630.jpg':
      KartenBildnachweis('NASA', 'gemeinfrei'),
  'Approaching_Omaha.jpg':
      KartenBildnachweis('Taak at English Wikipedia', 'gemeinfrei'),
  'Aqui_Mora_o_Povo_Indígena_Pirahã.jpg':
      KartenBildnachweis('Mariana PA Vasconcelos', 'CC BY-SA 4.0'),
  'Area51_Tikaboo_Peak_07.2008.jpg': KartenBildnachweis('Geckow', 'gemeinfrei'),
  'Area_51_Groom_Lake.jpg': KartenBildnachweis('NASA', 'GFDL'),
  'Area_51_Main_Gate.jpg':
      KartenBildnachweis('David James Henry', 'CC BY-SA 4.0'),
  'Aspen_Institute_HQ_(55264579171).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 4.0'),
  'Atlantic_Council_(55265049794).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 4.0'),
  'Atlantis_Kircher_Mundus_subterraneus_1678.jpg':
      KartenBildnachweis('Athanasius Kircher', 'gemeinfrei'),
  'Atomic_cloud_over_Hiroshima_-_NARA_542192_-_Edit.jpg':
      KartenBildnachweis('George R. Caron', 'gemeinfrei'),
  'Attack_on_Pearl_Harbor_Japanese_planes_view.jpg':
      KartenBildnachweis('Imperial Japanese Navy', 'gemeinfrei'),
  'Aurelio_Peccei_(1976).jpg':
      KartenBildnachweis('Koen Suyk / Anefo', 'CC BY-SA 3.0'),
  'Ausangate.jpg': KartenBildnachweis('Edubucher', 'CC BY-SA 3.0'),
  'Austin_Texas_skyline,_December_2023_-_Day.jpg':
      KartenBildnachweis('Steve', 'CC BY-SA 2.0'),
  'Avebury_aerial.jpg': KartenBildnachweis('Detmar Owen', 'CC BY-SA 4.0'),
  'BBC_Broadcasting_House_(geograph_4148807).jpg':
      KartenBildnachweis('Paul Gillett', 'CC BY-SA 2.0'),
  'BIZ-Turm_in_Basel_(2023).jpg':
      KartenBildnachweis('JoachimKohler-HB', 'CC BY-SA 4.0'),
  'BRP_Lumbini_Ashoka_pillar.jpg':
      KartenBildnachweis('Bibek Raj Pandeya', 'CC BY-SA 4.0'),
  'BRP_Lumbini_Mayadevi_temple.jpg':
      KartenBildnachweis('Bibek Raj Pandeya', 'CC BY-SA 4.0'),
  'Bad_aibling_station_3.jpg':
      KartenBildnachweis('Dr. Johannes W. Dietrich', 'gemeinfrei'),
  'Banco_de_Inglaterra,_Londres,_Inglaterra,_2014-08-11,_DD_141.JPG':
      KartenBildnachweis('Diego Delso', 'CC BY-SA 4.0'),
  'Bank_for_International_Settlements_in_the_late_afternoon.jpg':
      KartenBildnachweis('Michal Pleskowicz', 'CC BY-SA 4.0'),
  'Bank_junction_-_2020-09-20_(2).jpg':
      KartenBildnachweis('The wub', 'CC BY-SA 4.0'),
  'Basel_-_Bank_für_internationalen_Zahlungsausgleich2.jpg':
      KartenBildnachweis('Taxiarchos228', 'Freie Kunst'),
  'Bauwboschkraal_Stone_Ruins_30-April_2023.jpg':
      KartenBildnachweis('Sháron Viljoen', 'CC BY-SA 4.0'),
  'Bayon,_Angkor_Thom,_Camboya,_2013-08-17,_DD_37.JPG':
      KartenBildnachweis('Diego Delso', 'CC BY-SA 3.0'),
  'Belgique_-_Bruxelles_-_Schuman_-_Berlaymont_-_01.jpg':
      KartenBildnachweis('EmDee', 'CC BY-SA 4.0'),
  'Bell_rock_sedona_arizona.jpg':
      KartenBildnachweis('Tomas Castelazo', 'CC BY-SA 3.0'),
  'Berlin,_Kreuzberg,_Rudi-Dutschke-Strasse,_Axel-Springer-Hochhaus.jpg':
      KartenBildnachweis('Jörg Zägel', 'CC BY-SA 3.0'),
  'Berlin,_Mitte,_Am_Kupfergraben,_Magnushaus_02.jpg':
      KartenBildnachweis('Jörg Zägel', 'CC BY-SA 3.0'),
  'Berlin_-_Checkpoint_Charlie_1963.jpg':
      KartenBildnachweis('Roger Wollstadt', 'CC BY-SA 2.0'),
  'Berlin_1989,_Fall_der_Mauer,_Chute_du_mur_18.jpg':
      KartenBildnachweis('Raphaël Thiémard from Belgique', 'CC BY-SA 2.0'),
  'Bernadette_Soubirous.jpg':
      KartenBildnachweis('abbé P. Bernadou', 'gemeinfrei'),
  'Bernhard_of_Lippe-Biesterfeld_1976.jpg':
      KartenBildnachweis('Rob Mieremet for Anefo', 'CC BY-SA 3.0 nl'),
  'Bertelsmann_Corporate_Center_Gütersloh_2011.jpg': KartenBildnachweis(
    'Bertelsmann Unternehmenskommunikation',
    'CC BY-SA 3.0 de',
  ),
  'Bilderberg_-_Oosterbeek.jpg':
      KartenBildnachweis('Michiel1972', 'CC BY-SA 4.0'),
  'Bill_&_Melinda_Gates_Foundation_NE.jpg':
      KartenBildnachweis('Sea Cow', 'CC BY-SA 4.0'),
  'Bodh_Gaya_1899.jpg':
      KartenBildnachweis('Bourne & Shepherd, Calcutta', 'gemeinfrei'),
  'Bodhi_Tree_Distant_View_-_panoramio.jpg':
      KartenBildnachweis('Neil Satyam', 'CC BY-SA 3.0'),
  'Bohemian_Grove_Members_During_Spring_Jinx_Encampment.jpg':
      KartenBildnachweis('Brianhama', 'CC BY-SA 4.0'),
  'Borobudur-Nothwest-view.jpg':
      KartenBildnachweis('Gunawan Kartapranata', 'gemeinfrei'),
  'Bosnian_Pyramids_Ravne_Tunnels.JPG':
      KartenBildnachweis('TheBIHLover', 'CC BY-SA 4.0'),
  'Bosnian_Sun_Pyramid_Lookout.jpg':
      KartenBildnachweis('TheBIHLover', 'CC BY-SA 4.0'),
  'Boulder_Creek,_California.jpg':
      KartenBildnachweis('John Pilge', 'gemeinfrei'),
  'Bowing_chladni_plate.png': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'BradfordNH_TownHall.jpg': KartenBildnachweis('Magicpiano', 'CC BY-SA 4.0'),
  'Bronze_Age_burial_mound_in_northern_Mongolia_near_Jargalant.jpg':
      KartenBildnachweis('Richard Mortel', 'CC BY 2.0'),
  'Bundesarchiv_Bild_183-1990-0116-014,_Berlin,_Stasi-Zentrale_gestürmt.jpg':
      KartenBildnachweis('Uhlemann, Thomas', 'CC BY-SA 3.0 de'),
  'Buzz_salutes_the_U.S._Flag.jpg':
      KartenBildnachweis('NASA / Neil A. Armstrong', 'gemeinfrei'),
  'C-54_dropping_candy_during_Berlin_Airlift_c1949.jpg':
      KartenBildnachweis('USAF', 'gemeinfrei'),
  'C-54_landing_at_Tempelhof.jpg':
      KartenBildnachweis('Henry Ries / USAF', 'gemeinfrei'),
  'CDC_Cifton_Road_campus_1963.jpg': KartenBildnachweis(
    'U.S. Centers for Disease Control and Prevention',
    'gemeinfrei',
  ),
  'CDC_HDR_I.jpg':
      KartenBildnachweis('Nrbelex at nl. en.wikipedia', 'CC BY-SA 2.5'),
  'CERN-aerial_1.jpg':
      KartenBildnachweis('Brücke-Osteuropa', 'CC0 (gemeinfrei)'),
  'CERN_Globe_of_Science_and_Innovation.jpg':
      KartenBildnachweis('Adam Nieman', 'CC BY-SA 2.0'),
  'CH-53_landing_at_Defense_Attaché_Office_compound,_Operation_Frequent_Wind.jpg':
      KartenBildnachweis('Dirck Halstead', 'gemeinfrei'),
  'Cambridge_Analytica_protest_Parliament_Square6.jpg':
      KartenBildnachweis('Jwslubbock', 'CC BY-SA 4.0'),
  'Cantera_de_moais.jpg': KartenBildnachweis('Dropus', 'CC BY-SA 4.0'),
  'Carnac_Alignement_de_Menec_2.jpg':
      KartenBildnachweis('Zairon', 'CC BY-SA 4.0'),
  'Carnac_Alignement_de_Menec_5.jpg':
      KartenBildnachweis('Zairon', 'CC BY-SA 4.0'),
  'CastleCrags.jpg': KartenBildnachweis(
    'Paphrag at English Wikipedia',
    'frei mit Namensnennung',
  ),
  'Cathedral_Rock_-_Sedona_AZ-1.jpg':
      KartenBildnachweis('Terrydarc', 'CC BY-SA 3.0'),
  'Cathédrale_Notre-Dame_-_labyrinthe.jpg':
      KartenBildnachweis('Ebe94', 'CC BY-SA 3.0'),
  'Cayce_1910.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Center_for_Strategic_and_International_Studies_(CSIS)_(53820665676).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 2.0'),
  'Centre_de_la_galerie_-_Fossati_Gaspard_-_1852.jpg':
      KartenBildnachweis('Gaspare Fossati', 'gemeinfrei'),
  'Chalice_Well_(3093313875).jpg':
      KartenBildnachweis('Kurt Thomas Hunt from USA', 'CC BY 2.0'),
  'Charles_Darwin_by_Julia_Margaret_Cameron,_c._1868.jpg':
      KartenBildnachweis('Julia Margaret Cameron / Adam Cuerden', 'gemeinfrei'),
  'Chatham_House_over_the_Jubilee_weekend_(7345325368).jpg':
      KartenBildnachweis('Chatham House', 'CC BY 2.0'),
  'Chernobyl_New_Safe_Confinement_August_2016.jpg':
      KartenBildnachweis('Cls14', 'CC BY-SA 4.0'),
  'Chichen-Itza-Ballcourt-Panorama-2010.jpg':
      KartenBildnachweis('Bjørn Christian Tørrissen', 'CC BY-SA 3.0'),
  'ChichenItzaEquinox.jpg': KartenBildnachweis('ATSZ56', 'gemeinfrei'),
  'Chichen_Itza_3.jpg': KartenBildnachweis('Daniel Schwen', 'CC BY-SA 4.0'),
  'Chief_Little_Wound_and_Family.jpg':
      KartenBildnachweis('Heyn Photo', 'gemeinfrei'),
  'Church_of_the_Gesù,_Rome.jpg':
      KartenBildnachweis('Alessio Damato', 'CC BY-SA 3.0'),
  'Church_of_the_Holy_Sepulchre_by_Félix_Bonfils.jpg':
      KartenBildnachweis('Félix Bonfils', 'gemeinfrei'),
  'Church_of_the_Holy_Sepulchre_by_Gerd_Eichmann_(cropped).jpg':
      KartenBildnachweis('Gerd Eichmann', 'CC BY-SA 4.0'),
  'City_of_Davos.jpg': KartenBildnachweis('MadGeographer', 'CC BY-SA 3.0'),
  'Comcast_Philly.JPG': KartenBildnachweis('Smallbones', 'gemeinfrei'),
  'Complejo_de_Ħaġar_Qim,_isla_de_Malta,_Malta,_2021-08-25,_DD_69.jpg':
      KartenBildnachweis('Diego Delso', 'CC BY-SA 4.0'),
  'Courtyard_and_Mahabharata_Reliefs_at_the_Kailasa_Temple,_Ellora_01.jpg':
      KartenBildnachweis('Rohit Sharma', 'CC BY-SA 4.0'),
  'Cristales_cueva_de_Naica.JPG':
      KartenBildnachweis('Alexander Van Driessche', 'CC BY 3.0'),
  'Crowd_outside_nyse.jpg': KartenBildnachweis('US-gov', 'gemeinfrei'),
  'DARPA_HQ_(52368078715).jpg': KartenBildnachweis('ajay_suresh', 'CC BY 2.0'),
  'DC-1914-27-d-Sarajevo-cropped.jpg':
      KartenBildnachweis('Achille Beltrame', 'gemeinfrei'),
  'DNA_Model_Crick-Watson.jpg': KartenBildnachweis('Alkivar', 'gemeinfrei'),
  'Damas_de_la_terrasse_Baudin.jpg':
      KartenBildnachweis('Joseph-Philibert Girault de Prangey', 'gemeinfrei'),
  'Damascus,_Syria,_The_Umayyad_Mosque,_The_Courtyard,_Islamic_Art.jpg':
      KartenBildnachweis('Vyacheslav Argenberg', 'CC BY 4.0'),
  'David_Roberts-IsraelitesLeavingEgypt_1828.jpg':
      KartenBildnachweis('David Roberts', 'gemeinfrei'),
  'David_Rockefeller,_1984_(cropped)_(2).jpg':
      KartenBildnachweis('Gotfryd, Bernard, photographer', 'gemeinfrei'),
  'Dealey_Plaza_2003.jpg': KartenBildnachweis('Brodie319', 'gemeinfrei'),
  'Declaration_of_Independence_(1819),_by_John_Trumbull.jpg':
      KartenBildnachweis('John Trumbull', 'gemeinfrei'),
  'Deering2.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Delphi,_Greece_-_panoramio.jpg':
      KartenBildnachweis('tamara semina', 'CC BY-SA 3.0'),
  'Delphi_Temple_of_Apollo.jpg': KartenBildnachweis('Skyring', 'CC BY-SA 4.0'),
  'Dendera_7_977.PNG': KartenBildnachweis('Ijanderson977', 'gemeinfrei'),
  'Dendera_Krypta_48_(cropped).jpg':
      KartenBildnachweis('Olaf Tausch', 'CC BY 3.0'),
  'Down_House.jpg': KartenBildnachweis(
    'Anthonyeatworld at English Wikipedia',
    'CC BY-SA 3.0',
  ),
  'Downtown_Phoenix_Skyline_at_Night.jpg':
      KartenBildnachweis('Alan Stark', 'CC BY-SA 2.0'),
  'Dyatlov_Pass_incident_02.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Eccles_Building_(26088200676).jpg':
      KartenBildnachweis('Federalreserve', 'gemeinfrei'),
  'Edgar_Mitchell_cropped.jpg': KartenBildnachweis('NASA', 'gemeinfrei'),
  'Edward_Snowden_2013-10-9_(1)_(cropped).jpg':
      KartenBildnachweis('unbekannt', 'CC BY 3.0'),
  'Ehemalige-Stasi-Zentrale-Frankfurter-Allee-Ruschestr-Berlin-Lichtenberg.jpg':
      KartenBildnachweis('Gunnar Klack', 'CC BY-SA 4.0'),
  'Ehemalige_Zentrale_der_Stasi_(Former_secret_police_headquarters)_-_geo-en.hlipp.de_-_13808.jpg':
      KartenBildnachweis('Stephen Craven', 'CC BY-SA 2.0'),
  'Einstein_patentoffice.jpg': KartenBildnachweis(
    'Lucien Chavan [ 1 ] (1868 - 1942), a friend of Einstein\'s when he was living in Berne',
    'gemeinfrei',
  ),
  'Einsteinhausberne.jpg': KartenBildnachweis('Gerd Kortemeyer', 'gemeinfrei'),
  'Ellora_Cave_16_Kailasa_Temple.jpg':
      KartenBildnachweis('Shishirdasika', 'CC BY-SA 4.0'),
  'Embassy_of_Ecuador,_London_(2016)_09.JPG':
      KartenBildnachweis('Paasikivi', 'CC BY-SA 4.0'),
  'Entree_scpo.jpg': KartenBildnachweis('peco', 'CC BY-SA 3.0'),
  'Episode_4_of_Kilauea\'s_December_2024_eruption_2025-01-16.jpg':
      KartenBildnachweis('USGS/K. Lynn', 'gemeinfrei'),
  'Esalen_Institute.jpg': KartenBildnachweis('Callaban', 'CC BY-SA 4.0'),
  'Eton_College.jpg': KartenBildnachweis('Alwye', 'CC BY-SA 4.0'),
  'Euromaidan_2013_Mstyslav_Chernov-14.jpg':
      KartenBildnachweis('Mstyslav Chernov', 'CC BY-SA 3.0'),
  'Europäische_Zentralbank_-_European_Central_Bank_(19190136328)_(cropped).jpg':
      KartenBildnachweis('Kiefer. from Frankfurt, Germany', 'CC BY-SA 2.0'),
  'Exterior_of_the_Independence_Hall,_Aug_2019.jpg':
      KartenBildnachweis('Mys 721tx', 'CC BY-SA 3.0'),
  'Exterior_of_the_Quinta_da_Regaleira_20.jpg':
      KartenBildnachweis('Kent Wang', 'CC BY 4.0'),
  'Externsteine_1900.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Externsteine_High_Resolution_v2_2015.jpg':
      KartenBildnachweis('Tuxyso', 'CC BY-SA 3.0'),
  'Externsteine_aus_der_Luft_crop.jpg': KartenBildnachweis(
    'BeneFoto; cropped by Beyond My Ken 23:21, 5 April 2018 (UTC)',
    'CC BY-SA 4.0',
  ),
  'Externsteine_von_Westen.jpg':
      KartenBildnachweis('Jörg Braukmann', 'CC BY-SA 4.0'),
  'Findhorn-Foundation-and-Community.jpg':
      KartenBildnachweis('Findhorn Foundation', 'CC BY-SA 4.0'),
  'Flickr_-_World_Economic_Forum_-_Congress_Centre_-_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg':
      KartenBildnachweis(
    'World Economic Forum from Cologny, Switzerland',
    'CC BY-SA 2.0',
  ),
  'Flickr_-_World_Economic_Forum_-_Congress_Centre_-_World_Economic_Forum_Annual_Meeting_Davos_2005.jpg':
      KartenBildnachweis(
    'World Economic Forum from Cologny, Switzerland',
    'CC BY-SA 2.0',
  ),
  'Frankfurt_am_Main,_Seat_of_the_European_Central_Bank_(Skytower_(ECB)).jpg':
      KartenBildnachweis('Dr. Thomas Liptak', 'CC BY-SA 4.0'),
  'Franz_ferdinand.jpg': KartenBildnachweis('Carl Pietzner', 'gemeinfrei'),
  'Freemasons_Hall_(West_Entrance_-_01).jpg':
      KartenBildnachweis('Doyle of London', 'CC BY-SA 4.0'),
  'Friedrich_Hayek_portrait.jpg':
      KartenBildnachweis('DickClarkMises at English Wikipedia', 'CC BY-SA 3.0'),
  'Fukushima_Daiichi_04780015_(8388174045).jpg':
      KartenBildnachweis('IAEA Imagebank', 'CC BY-SA 2.0'),
  'Fukushima_I_by_Digital_Globe.jpg':
      KartenBildnachweis('Digital Globe', 'CC BY-SA 3.0'),
  'GCHQ-aerial.jpg': KartenBildnachweis('Ministry of Defence', 'OGL v1.0'),
  'GCHQ_at_Cheltenham,_Gloucestershire_MOD_45154333.jpg':
      KartenBildnachweis('GCHQ/Crown Copyright', 'OGL v1.0'),
  'GX-706_page1_-_Zorro_Ranch,_NM_-_Aerial_view_of_a_large_mansion_in_the_middle_of_the_desert.jpg':
      KartenBildnachweis('U.S. Department of Justice', 'gemeinfrei'),
  'Gas_leak_detected_by_Copernicus_Sentinel-2_ESA24505496.gif':
      KartenBildnachweis('European Space Agency', 'frei mit Namensnennung'),
  'Gavrilo_Princip,_outside_court.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Genbaku_Dome04-r.JPG': KartenBildnachweis('Oilstreet', 'CC BY 2.5'),
  'George_Soros,_Founder_and_Chairman_of_the_Open_Society_Foundations,_visits_the_EC_(3x4_cropped).jpg':
      KartenBildnachweis('Aris Oikonomou / European Commission', 'CC BY 4.0'),
  'George_Square_Edinburgh_buildings.jpg':
      KartenBildnachweis('Arcaist', 'CC BY-SA 4.0'),
  'Ghislaine_Maxwell_(cropped).jpg':
      KartenBildnachweis('Ghislaine Maxwell', 'CC BY-SA 4.0'),
  'Glastonbury_Abbey_church_view_from_east.jpg':
      KartenBildnachweis('Steve Slater', 'CC BY 2.0'),
  'Glastonbury_Tor,_View_From_Main_Path.jpg':
      KartenBildnachweis('Marley Sexton', 'CC0 (gemeinfrei)'),
  'Glastonbury_Tor_Looking_Up,_General_View.jpg':
      KartenBildnachweis('Marley Sexton', 'CC0 (gemeinfrei)'),
  'Goetheanum_Dornach2.jpg': KartenBildnachweis(
    'Wladyslaw, edits by: Dontpanic (aka Dogcow)',
    'CC BY-SA 3.0',
  ),
  'Goldman_Sachs_(55312935052).jpg':
      KartenBildnachweis('Ajay Suresh', 'CC BY 4.0'),
  'Golgotha_(Church_of_the_Holy_Sepulchre).jpg':
      KartenBildnachweis('Иерей Максим Массалитин', 'CC BY-SA 2.0'),
  'Golpe_de_Estado_1973.jpg': KartenBildnachweis(
    'Biblioteca del Congreso Nacional de Chile',
    'CC BY 3.0 cl',
  ),
  'Google_Campus,_Mountain_View,_CA.jpg':
      KartenBildnachweis('Austin McKinley', 'CC BY 3.0'),
  'Grande-galerie.jpg':
      KartenBildnachweis('Jon Bodsworth', 'freie Nutzung erlaubt'),
  'Great_Pyramid_of_Giza_-_Pyramid_of_Khufu.jpg':
      KartenBildnachweis('Douwe C. van der Zee', 'CC BY-SA 4.0'),
  'Grotte_Massabielle.jpg':
      KartenBildnachweis('BRUNNER Emmanuel, Manu25', 'CC BY-SA 3.0'),
  'Grumman_TBF-1_Avengers_of_VGS-29_in_flight_over_Norfolk,_Virginia_(USA),_on_1_September_1942_(80-G-427475).jpg':
      KartenBildnachweis(
    'Lt. Comdr. Horace Bristol, U.S. Navy photo 80-G-427475',
    'gemeinfrei',
  ),
  'Grünenthal_1.jpg': KartenBildnachweis('Alupus', 'CC BY-SA 3.0'),
  'Guatemala_-_Madre_y_niñas_2007.jpg':
      KartenBildnachweis('vasse nicolas,antoine', 'CC BY 2.0'),
  'Gutenberg_Bible,_Lenox_Copy,_New_York_Public_Library,_2009._Pic_01.jpg':
      KartenBildnachweis('NYC Wanderer (Kevin Eng)', 'CC BY-SA 2.0'),
  'Göbekli_Tepe,_Urfa.jpg': KartenBildnachweis('Teomancimit', 'CC BY-SA 3.0'),
  'Göbekli_Tepe_Pillar.JPG': KartenBildnachweis('Zhengan', 'CC BY-SA 4.0'),
  'Göbeklitepe_Building_C_5372_(cropped).jpg':
      KartenBildnachweis('Dosseman', 'CC BY-SA 4.0'),
  'HAARP20l.jpg':
      KartenBildnachweis('Michael Kleiman, US Air Force', 'gemeinfrei'),
  'HAARP_Antenna_Grid_with_Electrical_Transformers.jpg':
      KartenBildnachweis('Secoy, A', 'CC BY-SA 4.0'),
  'HMP_Belmarsh,_from_carpark.jpg':
      KartenBildnachweis('Neil Clifton', 'CC BY-SA 2.0'),
  'Hagia_Sophia_(228968325).jpeg':
      KartenBildnachweis('Adli Wahid', 'CC BY-SA 3.0'),
  'Haida_canoe.jpg': KartenBildnachweis('Susan Hubbard', 'CC BY 2.0'),
  'Halemaʻumaʻu_crater2.jpg':
      KartenBildnachweis('Hawaii Volcano Observatory, USGS', 'gemeinfrei'),
  'Harkness_Tower_in_full.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Harold_Pratt_House_004.JPG':
      KartenBildnachweis('Gryffindor', 'CC BY-SA 3.0'),
  'Harvard_Kennedy_School_Littauer_Building.jpg':
      KartenBildnachweis('User KAKM on en.wikipedia', 'CC BY-SA 3.0'),
  'Helicopter_evacuation_of_Saigon_atop_22_Gia_Long_Street.webp':
      KartenBildnachweis('Hubert van Es', 'gemeinfrei'),
  'Hieronymus_Bosch_013.jpg':
      KartenBildnachweis('Hieronymus Bosch', 'gemeinfrei'),
  'Hindenburg_burning.jpg': KartenBildnachweis('Gus Pasquerella', 'gemeinfrei'),
  'Hindenburg_disaster.jpg': KartenBildnachweis('Sam Shere', 'gemeinfrei'),
  'Hindenburg_wreckage_1937.jpg':
      KartenBildnachweis('Wide World Photos', 'gemeinfrei'),
  'Hoover_Tower_Stanford_January_2013.jpg':
      KartenBildnachweis('King of Hearts', 'CC BY-SA 3.0'),
  'Hopi_basketweaver.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Huanan_Seafood_Wholesale_Market.png':
      KartenBildnachweis('Chinanews.com / China News Service', 'CC BY 3.0'),
  'Hubert_Pearce_with_J._B._Rhine.png':
      KartenBildnachweis('J. B. Rhine', 'gemeinfrei'),
  'Hula_Kahiko_Hawaii_Volcanoes_National_Park_02.jpg':
      KartenBildnachweis('Ron Ardis', 'CC BY-SA 2.0'),
  'Hôtel_Savoy_The_Strand_Londres_-_edited.jpg':
      KartenBildnachweis('CVB, edited and cropped by Cart', 'CC BY-SA 4.0'),
  'I-93_Franconia_Notch.jpg': KartenBildnachweis('SayCheeeeeese', 'gemeinfrei'),
  'IAEA_02790015_(5613115146).jpg':
      KartenBildnachweis('IAEA Imagebank', 'CC BY-SA 2.0'),
  'Ian_Stevenson_(Postgraduate_Medicine,_1952).jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Icebergs_in_Hooker_Glacier_Lake_in_front_of_Aoraki_Mount_Cook.jpg':
      KartenBildnachweis('Pseudopanax at English Wikipedia', 'CC BY 3.0'),
  'Institut_fuer_Sozialforschung_02_(fcm).jpg': KartenBildnachweis(
    'Photograph: Frank C. Müller, Frankfurt am Main',
    'CC BY-SA 4.0',
  ),
  'Interior_view_of_Naqsh-e_Jahan_Square,_Isfahan_city_in_Iran_D20130605c.jpg':
      KartenBildnachweis('مسعود حسینی (masoud hoseini rik)', 'CC BY-SA 4.0'),
  'Interiors_of_Vatican_Secret_Archives_B.png':
      KartenBildnachweis('Collective', 'CC BY 3.0'),
  'International_Monetary_Fund_(IMF)_(53844898894).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 2.0'),
  'Into_the_Jaws_of_Death_23-0455M_edit.jpg': KartenBildnachweis(
    'Chief Photographer\'s Mate (CPHoM) Robert F. Sargent',
    'gemeinfrei',
  ),
  'Irelands_history.jpg': KartenBildnachweis('Tjp finn', 'CC BY-SA 4.0'),
  'Is_Snowden_a_Hero?_SnowdenHK_香港聲援斯諾登遊行_Hong_Kong_Rally_to_Support_Snowden_SML.20130615.7D.42298.jpg':
      KartenBildnachweis('See-ming Lee', 'CC BY 2.0'),
  'Jabal_Nur.JPG': KartenBildnachweis('Adiput', 'gemeinfrei'),
  'Jarwa_reserve_forest_,Andaman_Islands,_India.JPG':
      KartenBildnachweis('Harvinder Chandigarh', 'CC BY-SA 4.0'),
  'John_D._Rockefeller,_full-length_portrait,_walking_on_street_with_John_D._Rockefeller,_Jr._LCCN2005685460.tif':
      KartenBildnachweis(
    'Miscellaneous Items in High Demand, PPOC, Library of Congress',
    'gemeinfrei',
  ),
  'Jokhang_Temple_in_Tibet.jpg':
      KartenBildnachweis('onwardtibet.org', 'CC BY-SA 2.0'),
  'Jon_T._Kosloski.jpg':
      KartenBildnachweis('All-domain Anomaly Resolution Office', 'gemeinfrei'),
  'Julian_Assange_20091117_Copenhagen_2.jpg':
      KartenBildnachweis('New Media Days : Peter Erichsen', 'CC BY-SA 2.0'),
  'Julian_Assange_in_Ecuadorian_Embassy.jpg':
      KartenBildnachweis('Snapperjack from London, UK', 'CC BY-SA 2.0'),
  'Kaaba_mirror_edit_jj.jpg':
      KartenBildnachweis('Muhammad Mahdi Karim; edited by jjron', 'GFDL 1.2'),
  'KailashKoraProsternation.jpg':
      KartenBildnachweis('Jean-Marie Hullot', 'CC BY-SA 4.0'),
  'Kailash_north.JPG': KartenBildnachweis('Ondřej Žváček', 'CC BY 2.5'),
  'Karahantepe1.jpg': KartenBildnachweis('Vincent Vega', 'CC BY-SA 4.0'),
  'Karlsruhe_asv2022-10_img07_Schloss_Karlsruhe.jpg':
      KartenBildnachweis('A.Savin', 'Freie Kunst'),
  'Karnak_Hypostyle_Hall_R05.jpg':
      KartenBildnachweis('Marc Ryckaert', 'CC BY-SA 4.0'),
  'Karnak_temple_complex_2012.JPG':
      KartenBildnachweis('Taranis-iuppiter', 'CC BY-SA 3.0'),
  'Kennedys_arrive_at_Dallas_11-22-63.JPG':
      KartenBildnachweis('Cecil W. Stoughton', 'gemeinfrei'),
  'Kevadon_(thalidomide),_1960.jpg':
      KartenBildnachweis('The U.S. Food and Drug Administration', 'gemeinfrei'),
  'Korowai_Treehouse_3.jpg':
      KartenBildnachweis('♪ ~ from Jayapura, Indonesia', 'CC BY 2.0'),
  'LSE_main_entrance.jpg': KartenBildnachweis('Umezo KAMATA', 'CC BY-SA 3.0'),
  'La_Moneda_en_llamas_11-09-1973.jpg':
      KartenBildnachweis('Diario La Patria', 'CC0 (gemeinfrei)'),
  'Lebanon,_Baalbek,_Temple_of_Bacchus_2.jpg':
      KartenBildnachweis('Vyacheslav Argenberg', 'CC BY 4.0'),
  'Little_St_James_Island_(9123420726).jpg':
      KartenBildnachweis('Navin75', 'CC BY-SA 2.0'),
  'Little_St_James_Island_(9165947585).jpg':
      KartenBildnachweis('Navin75', 'CC BY-SA 2.0'),
  'Lorraine_Motel,_Memphis,_TN,_US.jpg':
      KartenBildnachweis('Bubba73', 'CC BY-SA 3.0'),
  'Lotfollah-Mosque-Isfahan_مسجد_شیخ_لطف_الله_اصفهان_12.jpg':
      KartenBildnachweis('Mostafameraji', 'CC BY-SA 4.0'),
  'Lourdes_basilique_vue_depuis_château_(3).JPG':
      KartenBildnachweis('Père Igor', 'CC BY-SA 3.0'),
  'Lubmin_Nord_Stream_Offshore-Rohr.jpg':
      KartenBildnachweis('Assenmacher', 'CC BY-SA 3.0'),
  'Lubyanka_Building.jpg': KartenBildnachweis('A.Savin', 'CC BY-SA 3.0'),
  'Lyndon_B._Johnson_taking_the_oath_of_office,_November_1963.jpg':
      KartenBildnachweis('Cecil W. Stoughton', 'gemeinfrei'),
  'Líneas_de_Nazca,_Nazca,_Perú,_2015-07-29,_DD_46.JPG':
      KartenBildnachweis('Diego Delso', 'CC BY-SA 4.0'),
  'Líneas_de_Nazca,_Nazca,_Perú,_2015-07-29,_DD_49.JPG':
      KartenBildnachweis('Diego Delso', 'CC BY-SA 4.0'),
  'MCC_New_York_jeh.JPG':
      KartenBildnachweis('Jim.henderson', 'CC0 (gemeinfrei)'),
  'Machu_Picchu,_2023_(012).jpg':
      KartenBildnachweis('Draceane', 'CC BY-SA 4.0'),
  'Machupicchu_intihuatana.JPG': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Mahabodhitemple.jpg': KartenBildnachweis('Bpilgrim', 'CC BY-SA 2.5'),
  'MaharishiUniversityofManagement,_Argiro_Hall.JPG':
      KartenBildnachweis('Keithbob', 'gemeinfrei'),
  'Mainz_Gutenbergdenkmal_2016_(cropped).jpg':
      KartenBildnachweis('Kenneth C. Zirkel', 'CC BY-SA 4.0'),
  'Makkah-1910.jpg':
      KartenBildnachweis('the Matson Collection, 1910 (LOC)', 'gemeinfrei'),
  'Mammoth_Cave_Historic_Entrance.jpg': KartenBildnachweis('NPS', 'gemeinfrei'),
  'Mammoth_Cave_Rotunda_(USGS_Lwt02830).jpg':
      KartenBildnachweis('Willis Thomas Lee', 'gemeinfrei'),
  'Manoomin_picking,_1905,_Minnesota.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Marcel-roswell-debris_0.jpg':
      KartenBildnachweis('Fort Worth Star-Telegram', 'gemeinfrei'),
  'Merneptah_Steli_(cropped).jpg':
      KartenBildnachweis('𐰇𐱅𐰚𐰤', 'CC BY-SA 4.0'),
  'Messages_of_Hope_and_Pray_for_MH370.jpg':
      KartenBildnachweis('مانفی', 'CC BY-SA 3.0'),
  'Meta_Platforms_Headquarters_Menlo_Park_California.jpg':
      KartenBildnachweis('LPS.1', 'CC0 (gemeinfrei)'),
  'Microsoft_Redmond_Campus_redevelopment_aerial_view,_Sept._2021.jpg':
      KartenBildnachweis('Atomic Taco', 'CC BY-SA 2.0'),
  'Mittelweg_38_in_Rotherbaum_Agentur_dpa_(1).jpg':
      KartenBildnachweis('Pauli-Pirat', 'CC BY-SA 4.0'),
  'Modern_wharenui_in_Te_Papa_Tongarewa.jpg':
      KartenBildnachweis('Allie_Caulfield from Germany', 'CC BY 2.0'),
  'Mongol_Shaman_just_before_rituals..jpg':
      KartenBildnachweis('Munkhbayar.B', 'CC BY-SA 4.0'),
  'Mont-Saint-Michel_vu_du_ciel.jpg':
      KartenBildnachweis('Amaustan', 'CC BY-SA 4.0'),
  'Mossack_Fonseca_HQ.JPG': KartenBildnachweis('Valenciano', 'CC BY-SA 4.0'),
  'Mount_Fuji_from_Omiya_by_Kusakabe_Kimbei_c1890.png':
      KartenBildnachweis('Kusakabe Kimbei', 'gemeinfrei'),
  'Mr._Zirkle_and_Miss_Ownbey_ESP_experiment.png':
      KartenBildnachweis('J. B. Rhine', 'gemeinfrei'),
  'Mt._Athos_(3939757657).jpg': KartenBildnachweis('Dave Proffer', 'CC BY 2.0'),
  'Mt._Shasta_-_Mt._Shastina,_CA_9-13_(22389574240).jpg': KartenBildnachweis(
    'Don Graham from Redlands, CA, USA - God bless it!',
    'CC BY-SA 2.0',
  ),
  'MtShasta_aerial.JPG': KartenBildnachweis('Ewen Denney', 'CC BY-SA 3.0'),
  'NSA-Fort_Meade-1950.png': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'NYSE_facade.jpg': KartenBildnachweis('Ryan Schwark', 'CC0 (gemeinfrei)'),
  'Nahua_man_of_Morelos.jpg':
      KartenBildnachweis('·Maunus· · ƛ ·', 'CC BY-SA 3.0'),
  'Nassau-hall-princeton.JPG': KartenBildnachweis('Dmadeo', 'CC BY-SA 3.0'),
  'National_Civil_Rights_Museum_2022a.jpg':
      KartenBildnachweis('Antony-22', 'CC BY-SA 4.0'),
  'National_Security_Agency_headquarters,_Fort_Meade,_Maryland.jpg':
      KartenBildnachweis('National Security Agency', 'gemeinfrei'),
  'Navajo_sheep_&_weaver.jpg':
      KartenBildnachweis('Pennington, William M', 'gemeinfrei'),
  'New_NATO_HQ.jpg': KartenBildnachweis('Swadim', 'CC BY-SA 4.0'),
  'Newton\'s_Principia_title_page.png':
      KartenBildnachweis('Zhaladshar at English Wikisource', 'gemeinfrei'),
  'Nikola_Tesla,_with_his_equipment_EDIT.jpg': KartenBildnachweis(
    'Photographer: Dickenson V. Alley Restored by Lošmi',
    'gemeinfrei',
  ),
  'Nomad-Tuaregs.jpg': KartenBildnachweis('Garrondo', 'CC BY-SA 3.0'),
  'Normandy_Invasion,_June_1944_-_80-G-231250.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'North-Sentinel-Island-Sentinel-2A.png':
      KartenBildnachweis('Copernicus Programme', 'frei mit Namensnennung'),
  'Notre_Dame_de_Chartres.jpg': KartenBildnachweis('Olvr', 'CC BY-SA 3.0'),
  'Novel_Coronavirus_SARS-CoV-2.jpg':
      KartenBildnachweis('NIAID - RML', 'CC BY 2.0'),
  'Ocean_Shield_deploys_the_Bluefin_21_underwater_vehicle.jpg':
      KartenBildnachweis('U.S. Navy', 'gemeinfrei'),
  'Oklahoma_City_National_Memorial_at_dusk.jpg':
      KartenBildnachweis('FL Smith', 'CC BY-SA 3.0'),
  'Oklahomacitybombing-DF-ST-98-01356.jpg':
      KartenBildnachweis('Staff Sergeant Preston Chasteen', 'gemeinfrei'),
  'Opusdeicentralhqrome.jpg': KartenBildnachweis('unbekannt', 'CC BY-SA 3.0'),
  'Origin_of_Species_title_page.jpg':
      KartenBildnachweis('John Murray, Publisher', 'gemeinfrei'),
  'Original_Headquarters_Building_(OHB)_-_Flickr_-_The_Central_Intelligence_Agency_(2).jpg':
      KartenBildnachweis('The Central Intelligence Agency', 'gemeinfrei'),
  'Orpen,_William_(Sir)_(RA)_-_The_Signing_of_Peace_in_the_Hall_of_Mirrors,_Versailles,_28th_June_1919_-_Google_Art_Project.jpg':
      KartenBildnachweis('William Orpen', 'gemeinfrei'),
  'Owl_Shrine.jpg': KartenBildnachweis('Aarkwilde', 'CC BY-SA 3.0'),
  'Palacio_de_la_Moneda_I.jpg':
      KartenBildnachweis('Rjcastillo', 'CC BY-SA 4.0'),
  'Palazzo_Magistrale_(Rome)_1.jpg':
      KartenBildnachweis('Giorgio Minguzzi', 'CC BY 2.0'),
  'Palenque_temple_1.jpg': KartenBildnachweis('Jan Harenburg', 'CC BY 4.0'),
  'Papua_20160808_0449.jpg': KartenBildnachweis('Udomunich', 'CC BY-SA 4.0'),
  'Part_of_front_of_Inanna_temple_of_Kara_Indasch_from_Uruk_Vorderasiatisches_Museum_Berlin.jpg':
      KartenBildnachweis('Picture taken by Marcus Cyron', 'CC BY-SA 3.0'),
  'Partial_view_of_Machu_Picchu_in_1911.jpg':
      KartenBildnachweis('H. L. Tucker', 'gemeinfrei'),
  'Pentagon_construction.jpg':
      KartenBildnachweis('United States Army', 'gemeinfrei'),
  'Persepolis_-_Apadana_01.jpg':
      KartenBildnachweis('Bernard Gagnon', 'CC BY-SA 4.0'),
  'Photograph_ARD_Hauptstadtstudio_Berlin_Germany.jpg':
      KartenBildnachweis('Lupus in Saxonia', 'CC BY-SA 4.0'),
  'Plato_Timaeus.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Policemen_wearing_masks_patrolling_Wuhan_Tianhe_Airport_during_Wuhan_coronavirus_outbreak.jpg':
      KartenBildnachweis('Chinanews.com / China News Service', 'CC BY 4.0'),
  'Portrait_of_Sir_Isaac_Newton,_1689.jpg':
      KartenBildnachweis('Godfrey Kneller', 'gemeinfrei'),
  'Postoyano_Feb_2001_1_(2).jpg':
      KartenBildnachweis('Cmacauley', 'CC BY-SA 4.0'),
  'Potala.jpg': KartenBildnachweis('Ondřej Žváček', 'CC BY 2.5'),
  'Poço_Iniciático,_Quinta_da_Regaleira_12.jpg':
      KartenBildnachweis('Kent Wang', 'CC BY 4.0'),
  'Pradaksina.jpg': KartenBildnachweis('Heri nugroho', 'CC BY-SA 4.0'),
  'Princeton_Engineering_(55143710117).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 4.0'),
  'Printer_in_1568-ce.png': KartenBildnachweis('Jost Amman', 'gemeinfrei'),
  'Puma_Punku10.JPG': KartenBildnachweis('Brattarb', 'CC BY-SA 3.0'),
  'Puma_Punku14.JPG': KartenBildnachweis('Brattarb', 'CC BY-SA 3.0'),
  'Puma_Punku_H_profile_wall.JPG':
      KartenBildnachweis('Janikorpi', 'CC BY-SA 3.0'),
  'RAF_Woodbridge_East_Gate.jpg':
      KartenBildnachweis('Taras Young', 'CC BY-SA 4.0'),
  'RMS_Titanic_3_(cropped_to_ship).jpg':
      KartenBildnachweis('Francis Godolphin Osbourne Stuart', 'gemeinfrei'),
  'RMS_Titanic_sea_trials_April_2,_1912_(cropped).jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Radomes_of_Bad_Aibling_Station_1.jpg':
      KartenBildnachweis('Dr. Johannes W. Dietrich', 'gemeinfrei'),
  'Ramey-dubose-debris.jpg':
      KartenBildnachweis('Fort Worth Star-Telegram', 'gemeinfrei'),
  'Randcorporationsantamonica.JPG':
      KartenBildnachweis('Coolcaesar', 'CC BY-SA 4.0'),
  'Ronald_Reagan_Building_-_Washington,_DC.jpg': KartenBildnachweis(
    'AgnosticPreachersKid at en.wikipedia',
    'CC BY-SA 3.0',
  ),
  'Rosicrucian_Egyptian_Museum_entrance.jpg':
      KartenBildnachweis('The wub', 'CC BY-SA 4.0'),
  'Roswell_Daily_Record._July_8,_1947._RAAF_Captures_Flying_Saucer_On_Ranch_in_Roswell_Region._Top_of_front_page.jpg':
      KartenBildnachweis('Roswell Daily Record', 'gemeinfrei'),
  'Royal_Society_entrance.jpg':
      KartenBildnachweis('Tom Morris', 'CC BY-SA 3.0'),
  'Russell_Targ,_physicist.jpg': KartenBildnachweis(
    'photo was taken by subject\'s wife (Patricia Targ)',
    'gemeinfrei',
  ),
  'Russian_bombardment_of_Kyiv_TV_Tower.jpg':
      KartenBildnachweis('Міністерство внутрішніх справ України', 'CC BY 4.0'),
  'SIS_building_(26327425611).jpg':
      KartenBildnachweis('Laurie Nevay', 'CC BY-SA 2.0'),
  'SRI_International_HQ.jpg':
      KartenBildnachweis('Coolcaesar at English Wikipedia', 'CC BY-SA 3.0'),
  'Saami_Family_1900.jpg': KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Sacra_di_San_Michele07.jpg':
      KartenBildnachweis('Elio Pallard', 'CC BY-SA 4.0'),
  'San_tribesman.jpg':
      KartenBildnachweis('Ian Beatty from Amherst, MA, USA', 'CC BY-SA 2.0'),
  'Schwaner_Ngadjoes_van_zuidelijk_Borneo.jpg':
      KartenBildnachweis('Amsterdam, van Kampen', 'gemeinfrei'),
  'Sedona_Arizona-27527-6.jpg': KartenBildnachweis('Ken Thomas', 'gemeinfrei'),
  'Shipibo_ladies.jpg': KartenBildnachweis('Aetheling1125', 'CC BY-SA 3.0'),
  'Siege_of_the_Bastille_(Claude_Cholat).jpg':
      KartenBildnachweis('Claude Cholat', 'gemeinfrei'),
  'Sierra_Estrella_Mountains_Near_Phoenix,_Arizona_(101299200).jpg':
      KartenBildnachweis('Ken Lund from Reno, Nevada, USA', 'CC BY-SA 2.0'),
  'Simonopetra_Aug2006.jpg':
      KartenBildnachweis('Michalis Famelis at en.wikipedia', 'CC BY-SA 3.0'),
  'Situs_Megalitikum_Gunung_Padang_Cianjur.jpg':
      KartenBildnachweis('RaiyaniM', 'CC BY-SA 4.0'),
  'Skellig_Michael03(js).jpg':
      KartenBildnachweis('Jerzy Strzelecki', 'CC BY-SA 3.0'),
  'Skellig_Michael_-_cemetery_and_large_oratory.jpg':
      KartenBildnachweis('Jibi44', 'CC BY 2.5'),
  'Skinwalker_Ranch_(10393732103).jpg':
      KartenBildnachweis('Paul from USA', 'CC BY-SA 2.0'),
  'Skull_and_Bones_Class_of_1920.jpg': KartenBildnachweis(
    'Yale Banner (reprinting list from Skull and Bones)',
    'gemeinfrei',
  ),
  'Sphinx_with_the_third_pyramid.jpg':
      KartenBildnachweis('Hesham Ebaid', 'CC0 (gemeinfrei)'),
  'St_Peter\'s_Square,_Vatican_City_-_April_2007.jpg':
      KartenBildnachweis('Diliff', 'CC BY-SA 3.0'),
  'Stonehenge2007_07_30.jpg': KartenBildnachweis('garethwiscombe', 'CC BY 2.0'),
  'Stonehenge_1877.JPG': KartenBildnachweis('Edwin J. Acott', 'gemeinfrei'),
  'Stonehenge_from_the_air_-_Philip_Henry_Sharpe_(Royal_Engineers)_-_1906.jpg':
      KartenBildnachweis('Philip Henry Sharpe', 'gemeinfrei'),
  'Stöwer_Titanic.jpg': KartenBildnachweis('Willy Stöwer', 'gemeinfrei'),
  'Sunrise_on_Mount_Shasta.jpg':
      KartenBildnachweis('Michael Zanger', 'CC BY-SA 2.0'),
  'TamatekapuaMeetingHouse.jpg': KartenBildnachweis(
    'James Shook, who retains copyright and releases the image under the license shown below',
    'CC BY 2.5',
  ),
  'Tanami_Desert_Panorama.jpg':
      KartenBildnachweis('Stephan Ridgway @Flickr', 'CC BY 2.0'),
  'Tesla_Broadcast_Tower_1904.jpeg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Tesla_Colorado_Springs_laboratory_exterior.jpg':
      KartenBildnachweis('Charles Alley, photographer', 'gemeinfrei'),
  'The_Brookings_Institution_(53822779298).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 2.0'),
  'The_Eagle,_Bene\'t_Street_-_geograph.org.uk_-_797013.jpg':
      KartenBildnachweis('Keith Edkins', 'CC BY-SA 2.0'),
  'The_Gate_of_All_Nations_also_known_as_the_Gate_of_Xerxes,_Persepolis,_Iran_(47779515191).jpg':
      KartenBildnachweis(
    'Carole Raddato from Frankfurt, Germany',
    'CC BY-SA 2.0',
  ),
  'The_Golden_Temple_of_Amrithsar_7.jpg':
      KartenBildnachweis('Shagil Kannur', 'CC BY-SA 4.0'),
  'The_Heritage_Foundation_(55266725606).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 4.0'),
  'The_Largo_di_Torre_Argentina_is_a_historic_square_in_Rome.jpg':
      KartenBildnachweis('Wilfredo Rodríguez (Wilfredor)', 'CC0 (gemeinfrei)'),
  'The_Pentagon,_Headquarters_of_the_US_Department_of_Defense_(cropped2).jpg':
      KartenBildnachweis('Touch Of Light', 'CC BY-SA 4.0'),
  'The_Pentagon_January_2008.jpg':
      KartenBildnachweis('David B. Gleason from Chicago, IL', 'CC BY-SA 2.0'),
  'The_World_Bank_Group_(53844804648).jpg':
      KartenBildnachweis('ajay_suresh', 'CC BY 2.0'),
  'The_office_of_the_Tavistock_Institute_of_Human_Relations.jpg':
      KartenBildnachweis('Sam Nightingale', 'CC BY-SA 4.0'),
  'Thomson_Reuters_building,_30_South_Colonnade,_Canary_Wharf_in_London,_June_2013_(1).JPG':
      KartenBildnachweis('Chmee2', 'CC BY-SA 3.0'),
  'Three_Cherokee.jpg': KartenBildnachweis('Henry Timberlake', 'gemeinfrei'),
  'TikTok_Headquarters.jpg': KartenBildnachweis('Coolcaesar', 'CC BY 4.0'),
  'Tikal-Plaza-And-North-Acropolis.jpg':
      KartenBildnachweis('Bjørn Christian Tørrissen', 'CC BY-SA 3.0'),
  'Tikal_Temple1_2006_08_11.JPG':
      KartenBildnachweis('Raymond Ostertag', 'CC BY-SA 2.5'),
  'Treaty_of_Versailles_Signing,_Hall_of_Mirrors.jpg': KartenBildnachweis(
    'Helen Johns Kirtland (1890-1979) and Lucian Swift Kirtland (died 1965)',
    'gemeinfrei',
  ),
  'Triskele_pattern_on_orthostat_C10_at_Newgrange.jpg':
      KartenBildnachweis('O\'Dea', 'CC BY-SA 4.0'),
  'Tunguska_Ereignis-1.jpg': KartenBildnachweis(
    'Leonid Kulik, the expedition to the Tunguska event',
    'gemeinfrei',
  ),
  'UK-2014-Oxford-All_Souls_College_03.jpg':
      KartenBildnachweis('Godot13', 'CC BY-SA 4.0'),
  'ULURU.jpg': KartenBildnachweis('Ek2030372672', 'CC BY-SA 4.0'),
  'UN_HQ_NYC.jpg': KartenBildnachweis('LPulecio-WMF', 'CC BY 4.0'),
  'USS_Arizona_Memorial_(aerial_view).jpg': KartenBildnachweis(
    'DoD photo by: PH3(AW/SW) JAYME PASTORIC, USN',
    'gemeinfrei',
  ),
  'USS_Arizona_burning_Pearl_Harbor.jpg':
      KartenBildnachweis('US National Archives', 'gemeinfrei'),
  'USS_Eldridge_(DE-173)_underway,_circa_in_1944.jpg':
      KartenBildnachweis('U.S. Navy', 'gemeinfrei'),
  'Ubirr_rock_art.JPG':
      KartenBildnachweis('Tourism NT', 'frei mit Namensnennung'),
  'UluruBaseTrees.JPG': KartenBildnachweis('Mark Andrews', 'CC BY-SA 3.0'),
  'Uluru_from_above_Iss049e010638_lrg.jpg': KartenBildnachweis(
    'NASA/JSC Gateway to Astronaut Photography of Earth / Caption by Andi Hollier, Hx5 LLC …',
    'gemeinfrei',
  ),
  'United_States_Declaration_of_Independence.jpg': KartenBildnachweis(
    'original: w:Second Continental Congress; reproduction: William Stone',
    'gemeinfrei',
  ),
  'Untersberg_Geiereck.jpg': KartenBildnachweis('unbekannt', 'CC BY-SA 3.0'),
  'Untersberg_salzburg_sunset.jpg':
      KartenBildnachweis('Arne Müseler', 'CC BY-SA 3.0 de'),
  'Uruk_Archaeological_site_at_Warka.jpg':
      KartenBildnachweis('SAC Andy Holmes (RAF)', 'OGL v1.0'),
  'Vatopedi_monastery.jpg': KartenBildnachweis('Θεοδωρος', 'gemeinfrei'),
  'View_of_Mount_Fuji_from_Ōwakudani_20211202.jpg':
      KartenBildnachweis('Suicasmo', 'CC BY-SA 4.0'),
  'Views_of_the_LHC_tunnel_sector_3-4,_tirage_2.jpg':
      KartenBildnachweis('Maximilien Brice (CERN)', 'CC BY-SA 3.0'),
  'Vincenzo_Camuccini_-_La_morte_di_Cesare.jpg':
      KartenBildnachweis('Vincenzo Camuccini', 'gemeinfrei'),
  'Virginia_2nd_Amendment_Rally_(2020_Jan)_-_49416341132.jpg':
      KartenBildnachweis('Anthony Crider', 'CC BY 2.0'),
  'Visoko_from_the_Visočica_hill.jpg':
      KartenBildnachweis('Mhare', 'CC BY-SA 4.0'),
  'WTC_smoking_on_9-11.jpeg':
      KartenBildnachweis('Flickr user Michael Foran', 'CC BY 2.0'),
  'Wall_Street_(55314253740).jpg':
      KartenBildnachweis('Ajay Suresh', 'CC BY 4.0'),
  'Walpi_(Hopi),_ca._1873-1881.jpg': KartenBildnachweis(
    'SMU Central University Libraries',
    'keine bekannten Beschränkungen',
  ),
  'Wandjina_rock_art.jpg': KartenBildnachweis(
    'Claire Taylor from Everywhere, Australia',
    'CC BY-SA 2.0',
  ),
  'Wardenclyffe_Tower_-_1904.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Warka_vase_(background_retouched).jpg': KartenBildnachweis(
    'Osama Shukir Muhammed Amin FRCP(Glasg)',
    'CC BY-SA 4.0',
  ),
  'WatergateFromAir.JPG':
      KartenBildnachweis('Indutiomarus at English Wikipedia', 'gemeinfrei'),
  'Watergate_complex.jpg': KartenBildnachweis(
    'U.S. District Court for the District of Columbia',
    'gemeinfrei',
  ),
  'West_and_East_Germans_at_the_Brandenburg_Gate_in_1989.jpg':
      KartenBildnachweis('unbekannt', 'CC BY-SA 3.0'),
  'Wfm_x51_area51_warningsign.jpg': KartenBildnachweis('X51', 'CC BY-SA 3.0'),
  'Wiltshire-Avebury.jpg': KartenBildnachweis('MikPeach', 'CC BY-SA 4.0'),
  'World_Economic_Forum_headquarters_(cropped).jpg':
      KartenBildnachweis('Alexey M', 'CC BY-SA 4.0'),
  'World_Health_Organization_@_Pregny-Chambésy_(50636746028).jpg':
      KartenBildnachweis('Guilhem Vellut from Annecy, France', 'CC BY 2.0'),
  'World_Trade_Center,_New_York_City_-_aerial_view_(March_2001).jpg':
      KartenBildnachweis('Jeffmock', 'gemeinfrei'),
  'Wuhan_Institute_of_Virology_main_entrance.jpg':
      KartenBildnachweis('Ureem2805', 'CC BY-SA 4.0'),
  'Yaks-Kailash-Manasarovar.jpg':
      KartenBildnachweis('Jean-Marie Hullot', 'CC BY-SA 4.0'),
  'Yale_Skull_and_Bones_facade_from_angle.JPG':
      KartenBildnachweis('BoolaBoola2', 'gemeinfrei'),
  'Yonaguni_Monument_Terraces_midpart_NWW.jpg':
      KartenBildnachweis('Melkov', 'CC0 (gemeinfrei)'),
  'ZA77_Teotihuacán_edo_de_mex_Herberto_de_la_rosa.jpg':
      KartenBildnachweis('Hdlrosa', 'CC BY-SA 4.0'),
  'ZDF_auf_dem_Lerchenberg_in_Mainz.jpg':
      KartenBildnachweis('Bodow', 'CC BY-SA 4.0'),
  'Zentrale_des_Bundesnachrichtendienst,_Berlin.jpg': KartenBildnachweis(
    'Jan Kleihues (Stefan Müller, photographer)',
    'CC BY-SA 4.0',
  ),
  'Zodiaque_de_Dendéra_-_Musée_du_Louvre_Antiquités_Egyptiennes_D_38_;_E_13482.jpg':
      KartenBildnachweis('Shonagon', 'CC0 (gemeinfrei)'),
  'Памятник_дятловцам_на_Михайловском_кладбище.jpg': KartenBildnachweis(
    'Дмитрий Никишин. The original uploader was Futball80 at Russian Wikipedia',
    'gemeinfrei',
  ),
  'Первый_в_мире_искусственный_спутник_Земли.jpg':
      KartenBildnachweis('Andrey Butko', 'CC BY-SA 3.0'),
  'Тунгус_метеорит_Топи_Тунгуски_до14сент1930_ВС1931.JPG':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  'Grand_Orient_de_France_2.jpg':
      KartenBildnachweis('Hypsibius', 'CC BY-SA 4.0'),
  'House_of_the_Temple.JPG':
      KartenBildnachweis('APK', 'CC BY-SA 3.0'),
  'Deutsche_Bundesbank_03.jpg':
      KartenBildnachweis('Thomas Kroemer', 'CC BY-SA 4.0'),
  'Schweizerische_Nationalbank_Swiss_National_Bank_in_Bern_by_Robbie_Conceptuel.png':
      KartenBildnachweis('Conceptuel', 'CC0'),
  'People\'s_Bank_of_China_Headquarter,_Beijing.jpg':
      KartenBildnachweis('Max12Max', 'CC BY-SA 4.0'),
  '25_Bank_Street_2012.JPG':
      KartenBildnachweis('Lord Mauleverer', 'CC BY-SA 3.0'),
  'State_Street_Bank_-_One_Congress,_Boston,_MA.jpg':
      KartenBildnachweis('Daderot', 'CC0'),
  'ICPO-Interpol_Lione.JPG':
      KartenBildnachweis('Massimiliano Mariani', 'CC BY-SA 3.0'),
  'Europol_building,_The_Hague,_the_Netherlands_-_931.jpg':
      KartenBildnachweis('OSeveno', 'CC BY-SA 3.0'),
  'Caserne_Mortier_Paris_1900.jpg':
      KartenBildnachweis('Unknown authorUnknown author', 'gemeinfrei'),
  'Bundesamt_fuer_Verfassungsschutz.jpg':
      KartenBildnachweis('The original uploader was Stefan Kühn at German Wikipedia.', 'CC BY-SA 3.0'),
  'Apple_park_cupertino_2019.jpg':
      KartenBildnachweis('Arne Müseler', 'CC BY-SA 3.0 de'),
  'Pioneer_Building,_San_Francisco_(2019)_-1.jpg':
      KartenBildnachweis('HaeB', 'CC BY-SA 4.0'),
  'The_New_York_Times_building_2.jpg':
      KartenBildnachweis('Kurt Kaiser', 'CC0'),
  'Al_Jazeera_English_Newsdesk.jpg':
      KartenBildnachweis('Wittylama', 'CC BY-SA 3.0'),
  'Les-bourgeois-de-Calais.jpg':
      KartenBildnachweis('User:Introvert', 'CC BY-SA 3.0'),
  'MIT_Dome_night1_Edit.jpg':
      KartenBildnachweis('Fcb981, this edited version by Thermos', 'CC BY-SA 3.0'),
  'Konrad-Adenauer-Stiftung_Ostseite.jpg':
      KartenBildnachweis('Stefan Knauf', 'gemeinfrei'),
  'Stiftung_Wissenschaft_und_Politik_Berlin.jpg':
      KartenBildnachweis('Gerd Fahrenhorst', 'CC BY 4.0'),
  'MSC_Hotel_Bayerischer_Hof_2010.jpg':
      KartenBildnachweis('Kathrin Möbius', 'CC BY 3.0 de'),
  'Château_de_la_Muette,_Paris_2012.jpg':
      KartenBildnachweis('patrick janicek, postprocessed by the uploader (perspective correction, removal ', 'CC BY 2.0'),
  'Centre_William-Rappard_1.jpg':
      KartenBildnachweis('Jérémy Toma', 'CC BY-SA 4.0'),
  'World_Council_of_Churches_Headquarters-05.jpg':
      KartenBildnachweis('MHM55', 'CC BY-SA 4.0'),
  'AlAzhar_Mosque.jpg':
      KartenBildnachweis('Mohamed Ouda', 'CC BY-SA 3.0'),
  'CatalHoyukSouthArea.JPG':
      KartenBildnachweis('unbekannt', 'CC BY-SA 3.0'),
  'Tell_es-sultan.jpg':
      KartenBildnachweis('Fullo88 at Italian Wikipedia', 'gemeinfrei'),
  'Dancing_Girl_of_Mohenjo-daro.jpg':
      KartenBildnachweis('Photograph: Joe Ravi', 'CC BY-SA 3.0'),
  'Sacsayhuamán,_Cusco,_Perú,_2015-07-31,_DD_25.JPG':
      KartenBildnachweis('Diego Delso', 'CC BY-SA 4.0'),
  'Great-Zimbabwe-2.jpg':
      KartenBildnachweis('Image taken by Jan Derk in 1997 in Zimbabwe.', 'gemeinfrei'),
  'Bet_Giyorgis_church_Lalibela_01.jpg':
      KartenBildnachweis('Giustino', 'CC BY 2.0'),
  'Maryam_Sion_in_Axum_Nebenbau_mit_der_Bundeslade_2010.jpg':
      KartenBildnachweis('JensiS65', 'CC BY-SA 3.0'),
  'Orkney_Skara_Brae.jpg':
      KartenBildnachweis('Dr. John F. Burka', 'CC BY-SA 3.0'),
  'Orkney_Ring_of_Brodgar_03.jpg':
      KartenBildnachweis('PaulT (Gunther Tschuch)', 'CC BY-SA 4.0'),
  'Chauvet´s_cave_horses.jpg':
      KartenBildnachweis('Thomas T. from somewhere on Earth', 'CC BY-SA 2.0'),
  'Lascaux2.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  '18_Entrada_principal_del_Museo_de_Altamira.jpg':
      KartenBildnachweis('Museo de Altamira y E. Dohijo', 'CC BY-SA 3.0'),
  'Calendar_aswan.JPG':
      KartenBildnachweis('Raymbetz', 'CC BY-SA 3.0'),
  'Gold_Mask_(黄金面罩).jpg':
      KartenBildnachweis('momo', 'CC BY 2.0'),
  'Knossos_-_North_Portico_02.jpg':
      KartenBildnachweis('Bernard Gagnon', 'CC BY-SA 3.0'),
  'PeruCaral01.jpg':
      KartenBildnachweis('Håkan Svensson Xauxa', 'CC BY 2.5'),
  'Monks_Mound_in_July.JPG':
      KartenBildnachweis('Skubasteve834', 'CC BY-SA 3.0'),
  'Nan_madol.jpg':
      KartenBildnachweis('NOAA', 'gemeinfrei'),
  'Derinkuyu,_Underground_City_27.jpg':
      KartenBildnachweis('Gökhan Can', 'CC BY-SA 4.0'),
  'Tafeln-Goseck.jpg':
      KartenBildnachweis('Tnemtsoni', 'CC BY-SA 3.0'),
  'Himmelsscheibe.Nebra.vorne.P1034154.jpg':
      KartenBildnachweis('WFS.Berlin', 'CC0'),
  'Malta_04_Hypogeum_Hal_Saflieni.jpg':
      KartenBildnachweis('-jkb-', 'CC BY-SA 3.0'),
  'Blombos.jpg':
      KartenBildnachweis('Vincent Mourre / Inrap', 'CC BY-SA 3.0'),
  'Mungo_Great_Wall.JPG':
      KartenBildnachweis('Papphase', 'gemeinfrei'),
  'Landscape_Dogon_Mali.png':
      KartenBildnachweis('Martin Wegmann', 'CC BY-SA 3.0'),
  'Kogisiedlung.jpg':
      KartenBildnachweis('Thomas Dahlberg', 'CC BY-SA 3.0'),
  'La_peregrinación_a_Wirikuta_de_los_wixaritari.jpg':
      KartenBildnachweis('Kauyumarie', 'CC BY-SA 4.0'),
  'DSC02291_(30833676408).jpg':
      KartenBildnachweis('Andrew Arch from Melbourne, Australia', 'CC BY-SA 2.0'),
  'National_Ainu_Museum_20260822a.jpg':
      KartenBildnachweis('掬茶', 'CC BY-SA 4.0'),
  'Jurte_der_tuvinischen_Reiternomaden_in_der_Steppe_bei_Kyzyl.jpg':
      KartenBildnachweis('Dr. Andreas Hugentobler', 'CC BY 2.0 de'),
  'Haida_Gwaii_(Queen_Charlotte_Islands)_-_Graham_Island_-_scenes_around_the_Haida_Heritage_centre_-_the_museum_buildings_-_(21533671266).jpg':
      KartenBildnachweis('Murray Foubister', 'CC BY-SA 2.0'),
  'Canyon_de_Chelly,_Navajo.jpg':
      KartenBildnachweis('Edward S. Curtis', 'gemeinfrei'),
  'New_Hamlet_-_Plum_Village4.jpg':
      KartenBildnachweis('Geoff Livingston', 'CC BY-SA 2.0'),
  'Auroville_Township_1.jpg':
      KartenBildnachweis('IM3847', 'CC BY-SA 4.0'),
  'Hammersmith_Hospital,_London_in_spring_2013_(1).JPG':
      KartenBildnachweis('Chmee2', 'CC BY-SA 3.0'),
  'The_Marfa_Mystery_Lights_(3525821502).jpg':
      KartenBildnachweis('Jon Hanson from Vienna, VA, USA', 'CC BY 2.0'),
  'Nave_espacial_iluminada_Varginha.JPG':
      KartenBildnachweis('Oluap2512', 'CC BY-SA 3.0'),
  'Kecksburg_UFO.JPG':
      KartenBildnachweis('Ryright', 'CC BY-SA 3.0'),
  'Lonnie_Zamora-tuig_van_24_April_1964_te_Secorro,_NM,_a.jpg':
      KartenBildnachweis('JMK', 'CC BY-SA 3.0'),
  'Shag_Harbour.jpg':
      KartenBildnachweis('J5255', 'CC BY-SA 4.0'),
  'Wright-Patterson_Air_Force_Base_from_70º.jpg':
      KartenBildnachweis('Nyttend', 'gemeinfrei'),
  'Bletchley_Park_Mansion.jpg':
      KartenBildnachweis('DeFacto', 'CC BY-SA 4.0'),
  'Los_Alamos_Tech_Area_annotated.jpg':
      KartenBildnachweis('Los Alamos National Laboratory', 'gemeinfrei'),
  'Haus_der_Wannsee-Konferenz_02-2014.jpg':
      KartenBildnachweis('A.Savin', 'CC BY-SA 3.0'),
  'Nuremberg_Aerial_Justizpalast.JPG':
      KartenBildnachweis('Nicohofmann', 'CC BY-SA 3.0'),
  'Radiostacja-gliwicka-2012.jpg':
      KartenBildnachweis('GregorioW This image was created with Hugin.', 'CC BY-SA 3.0'),
  'Reichstagsbrand.jpg':
      KartenBildnachweis('Unknown authorUnknown author', 'gemeinfrei'),
  'USS_Maddox_(DD-731)_is_refueled_in_the_South_China_Sea_in_1964.jpg':
      KartenBildnachweis('U.S. Navy', 'gemeinfrei'),
  'Události_na_náměstí_Tian_an_men,_Čína_1989,_foto_Jiří_Tondl.jpg':
      KartenBildnachweis('Jiří Tondl (Blow up)', 'CC BY-SA 4.0'),
  'Bhopal-Union_Carbide_1.jpg':
      KartenBildnachweis('The original uploader was Simone.lippi at Italian Wikipedia.', 'CC BY-SA 2.0'),
  'Three_Mile_Island_(color)-2.jpg':
      KartenBildnachweis('United States Department of Energy', 'gemeinfrei'),
  '2021_storming_of_the_United_States_Capitol_09.jpg':
      KartenBildnachweis('Tyler Merbler', 'CC BY 2.0'),
  'Pan_American_World_Airways_-_Pan_Am_Boeing_747-121_N739PA_"Clipper_Maid_of_the_Seas"_(25017912834).jpg':
      KartenBildnachweis('Kambui', 'CC BY 2.0'),
  'Tuskegee_study.jpg':
      KartenBildnachweis('Uploaded by Taco325i', 'gemeinfrei'),
  'Cuban_missiles.jpg':
      KartenBildnachweis('see above', 'gemeinfrei'),
  'St_michaels_mount.jpg':
      KartenBildnachweis('me', 'CC BY-SA 3.0'),
  'Monte_Sant\'Angelo_-_Comune_di_Monte_Sant\'Angelo_-_2024-09-22_20-09-30_001.jpg':
      KartenBildnachweis('Dclorenzo', 'CC BY-SA 4.0'),
  '97599_stella_maris_monastery_PikiWiki_Israel.jpg':
      KartenBildnachweis('זאב שטיין', 'CC BY 2.5'),
  'Rollright_Stones_(part),_Oxfordshire_-_geograph.org.uk_-_605694.jpg':
      KartenBildnachweis('Brian Robert Marshall', 'CC BY-SA 2.0'),
  'Calanais_Stones_-_geograph.org.uk_-_1236575.jpg':
      KartenBildnachweis('Stephen Branley', 'CC BY-SA 2.0'),
  'CastleriggStoneCircle(SimonLedingham)Jul2005.jpg':
      KartenBildnachweis('Simon Ledingham', 'CC BY-SA 2.0'),
  'Collage_de_Santiago_de_Compostela.jpg':
      KartenBildnachweis('Alonso de Mendoza', 'CC BY-SA 4.0'),
  'Rila_Monastery,_August_2013.jpg':
      KartenBildnachweis('Raggatt2000', 'CC BY-SA 3.0'),
  'Meteora_with_view_over_Kastraki.jpg':
      KartenBildnachweis('User:Alma', 'CC BY-SA 3.0'),
  'Sanctuary_of_Fatima.jpg':
      KartenBildnachweis('tomasz przechlewski from Sopot, Poland', 'CC BY 2.0'),
  'Jasna_Góra_-_widok_do_NE.jpg':
      KartenBildnachweis('Damian27 at Polish Wikipedia', 'CC BY-SA 3.0'),
  'Sarnath1.jpg':
      KartenBildnachweis('unbekannt', 'CC BY-SA 2.5'),
  'Arunachala.JPG':
      KartenBildnachweis('Poetseer', 'CC BY-SA 3.0'),
  'Burma_Rangun_Shwedagon_Pagode_200302160384.JPG':
      KartenBildnachweis('Dr.A.Hugentobler', 'CC BY-SA 2.5'),
  'Myanmar_Kyaiktiyo_Golden_Rock_Pilgrim_Season.jpg':
      KartenBildnachweis('Thorsten Bachner', 'CC BY-SA 3.0'),
  'Ise_Grand_Shrine,_Mie_Prefecture;_November_2016_(01).jpg':
      KartenBildnachweis('雷太', 'CC BY 2.0'),
  'KyotoFushimiInariLarge.jpg':
      KartenBildnachweis('Paul Vlaar', 'CC BY-SA 3.0'),
  'Kongobuji-Koyasan-Portal.JPG':
      KartenBildnachweis('WolfgangMichel', 'CC0'),
  'Katharinenkloster_Sinai_BW_2.jpg':
      KartenBildnachweis('Berthold Werner', 'CC BY-SA 3.0'),
  'Sri_Pada_04.jpg':
      KartenBildnachweis('Bernard Gagnon', 'CC BY-SA 3.0'),
  'Montserrat2.jpeg':
      KartenBildnachweis('Aufnahme: Stephan Dörner, 2003', 'CC BY-SA 3.0'),
  'Iona_Abbey_-_July_2011.jpeg':
      KartenBildnachweis('Akela NDE (talk)', 'CC BY-SA 2.0 fr'),
  'Croagh_Patrick_Irland@20160531_04.jpg':
      KartenBildnachweis('Hajotthu', 'CC BY-SA 3.0'),
  '360altötting_Kopie.jpg':
      KartenBildnachweis('Martin Wimmer', 'CC BY-SA 3.0'),
  'Mont_Sainte_Odile.jpg':
      KartenBildnachweis('Nicoleon', 'CC BY-SA 4.0'),
  'EmeiShanTop.jpg':
      KartenBildnachweis('unbekannt', 'gemeinfrei'),
  '50304-Taishan_(49055660366).jpg':
      KartenBildnachweis('xiquinhosilva', 'CC BY 2.0'),
  'Brocken_vom_Torfhaus_neu.jpg':
      KartenBildnachweis('Axel Hindemith', 'CC BY-SA 3.0'),
  'Jeff_Fennell_-_Devils_Tower_(by).jpg':
      KartenBildnachweis('Jeff Fennell from Oregon, USA', 'CC BY 2.0'),
  'Haleakalā_2017(9).jpg':
      KartenBildnachweis('Ekrem Canli', 'CC BY-SA 4.0'),
  'Lago_Titicaca_y_Las_ruinas_chinkana.jpg':
      KartenBildnachweis('WilmerTicona', 'CC BY-SA 4.0'),
  'Abismo_com_fim.jpg':
      KartenBildnachweis('Rubens de Camargo Vianna Filho', 'CC BY-SA 4.0'),
  'Kata_Tjuṯa1.jpg':
      KartenBildnachweis('Dagmar Hollmann', 'CC BY-SA 4.0'),
  'Blautopf_juni_2020.jpg':
      KartenBildnachweis('BPA', 'CC BY-SA 4.0'),
  'Bled-Island-Castle-2021-Luka-Peternel.jpg':
      KartenBildnachweis('Luka Peternel', 'CC BY-SA 4.0'),
  'Eisriesenwelt_Werfen_Austria_02.jpg':
      KartenBildnachweis('unbekannt', 'CC BY-SA 3.0'),
  'SkocjanskeJame_2013jpg.jpg':
      KartenBildnachweis('Lander at Slovenian Wikipedia', 'CC BY-SA 3.0'),
  'Waitomo_Cave_Entrance_n.jpg':
      KartenBildnachweis('unbekannt', 'CC BY 2.5'),
  'Upper_Jeita_Grotto.jpg':
      KartenBildnachweis('kcakduman', 'CC BY 2.0'),
  'Fingals_cave_2022.jpg':
      KartenBildnachweis('Thecheeseistalking99', 'CC BY-SA 4.0'),
  'Burger_PostojnskaJama.jpg':
      KartenBildnachweis('Original uploader was Boštjan Burger (Lander) at sl.wikipedia', 'CC BY-SA 3.0'),
  'A_temple_on_the_east_banks_of_Ganges,_Rishikesh.jpg':
      KartenBildnachweis('Fred Hsu from San Jose, United States', 'CC BY 2.0'),
  'Interior_of_Main_Monks\'_Hall_-_Tsuglagkhang_Complex_-_McLeod_Ganj_-_Himachal_Pradesh_-_India_(26171197073).jpg':
      KartenBildnachweis('Adam Jones from Kelowna, BC, Canada', 'CC BY-SA 2.0'),
  'Shaolinsi.JPG':
      KartenBildnachweis('User:Yaoleilei', 'CC BY-SA 3.0'),
  'Eiheiji08bs3200.jpg':
      KartenBildnachweis('663highland', 'CC BY 2.5'),
  'Altarkreuz_in_der_Kirche_der_Versöhnung_in_Taizé.jpg':
      KartenBildnachweis('Christian Pulfrich', 'CC BY-SA 4.0'),
  'معبد_ابوسمبل.jpg':
      KartenBildnachweis('Khalil aswan', 'CC BY-SA 3.0'),
  'Philae_Temple_R05.jpg':
      KartenBildnachweis('Marc Ryckaert', 'CC BY 3.0'),
  'Prambanan_09N8007.jpg':
      KartenBildnachweis('Nomo michael hoefner http://www.zwo5.de', 'CC BY-SA 3.0'),
  'KONARK_SUN_Temple.jpg':
      KartenBildnachweis('Arpan Mahajan', 'CC BY-SA 4.0'),
  'Kandariya_Mahadeva_Temple,_Khajuraho,_Madhya_Pradesh,_India_002.jpg':
      KartenBildnachweis('WarmaFiesta', 'CC BY-SA 4.0'),
  'Madurai_meenakshi_temple.jpg':
      KartenBildnachweis('No machine-readable author provided. Ssriraman assumed (based on copyright claim', 'gemeinfrei'),
  '004_Virupaksha_Temple_surrounding.jpg':
      KartenBildnachweis('Shivajidesai29', 'CC BY-SA 4.0'),
  'Attica_06-13_Athens_50_View_from_Philopappos_-_Acropolis_Hill.jpg':
      KartenBildnachweis('A.Savin', 'CC BY-SA 3.0'),
  'Efes_1.jpg':
      KartenBildnachweis('c4d-Jack // Frank Willeke', 'CC BY-SA 3.0'),
  'Temple_of_Heaven_20160323_01.jpg':
      KartenBildnachweis('Shujianyang', 'CC BY-SA 4.0'),
  'Uxmal_totale.jpg':
      KartenBildnachweis('HJPD', 'CC BY-SA 3.0'),
  'Chavín_de_Huantar_Août_2007_-_Plaza_(bannerportada_esvoy).jpg':
      KartenBildnachweis('Martin St-Amant (S23678)', 'CC BY 3.0'),
  'Bagan01.jpg':
      KartenBildnachweis('https://www.flickr.com/people/20952281@N06/', 'CC BY 2.0'),
  'Amazon_spheres_W.jpg':
      KartenBildnachweis('Sea Cow', 'CC BY-SA 4.0'),
};

/// Pictures made with a local image AI (ComfyUI, FLUX.2 klein 4B) for places
/// without any free photo. The app labels each one as "KI-Bild".
const kartenKiBilder = <String, String>{
  'assets/images/karten/vorhang_agence_france_presse.jpg': 'Bürohaus an der Place de la Bourse in Paris',
  'assets/images/karten/ursprung_institut_fur_grenzgebiete_der_psychologi.jpg': 'Institutsgebäude in Freiburg',
  'assets/images/karten/ursprung_zentrum_fur_psychedelische_forschung_an_.jpg': 'Ruhiger Behandlungsraum für Studien',
  'assets/images/karten/ursprung_hessdalen.jpg': 'Das Hessdalen-Tal in der Dämmerung',
  'assets/images/karten/ursprung_ariel_schule_in_ruwa.jpg': 'Schulgelände bei Ruwa',
  'assets/images/karten/ursprung_westall.jpg': 'Wiese hinter einer Schule in Westall',
  'assets/images/karten/ursprung_geipan_in_toulouse.jpg': 'Raumfahrtzentrum in Toulouse',
  'assets/images/karten/energie_kloster_panormitis_auf_symi.jpg': 'Kloster Panormitis an seiner Bucht',
  'assets/images/karten/vorhang_vanguard.jpg': 'Bürogelände in Malvern, Pennsylvania',
  'assets/images/karten/vorhang_mossad.jpg': 'Abgeschirmtes Bürogelände in Israel',
  'assets/images/karten/vorhang_associated_press.jpg': 'Nachrichtenraum einer Agentur in New York',
  'assets/images/karten/ursprung_monroe_institut.jpg': 'Gelände am Fuß der Blue Ridge Mountains',
  'assets/images/karten/ursprung_farsight_institut.jpg': 'Arbeitsplatz für Fernwahrnehmungs-Versuche',
  'assets/images/karten/ursprung_mufon.jpg': 'Schreibtisch eines ehrenamtlichen Ermittlers',
  'assets/images/karten/vorhang_palantir.jpg': 'Bürohaus in Denver',
  'assets/images/karten/ursprung_society_for_psychical_research.jpg': 'Alte Fachbibliothek in London',
};
