// Places that moved to the map of another world. Saved places, visits and
// links still use the old key "world|name"; it leads to the new one here.

const kartenUmzug = <String, String>{
  'materie|Göbekli Tepe - Ältester Tempel':
      'ursprung|Göbekli Tepe',
  'materie|Stonehenge Megalithen':
      'ursprung|Stonehenge',
  'materie|Große Pyramide von Gizeh':
      'ursprung|Gizeh und seine offenen Fragen',
  'materie|Nazca-Linien - Peru':
      'ursprung|Nazca-Linien',
  'materie|Puma Punku - Bolivien':
      'ursprung|Puma Punku',
  'materie|Osterinsel Moai - Rapa Nui':
      'ursprung|Osterinsel',
  'materie|Bohemian Grove - Kalifornien':
      'vorhang|Bohemian Grove',
  'materie|Skull and Bones - Yale University':
      'vorhang|Skull & Bones',
  'materie|Bilderberg-Treffen - Verschiedene Orte':
      'vorhang|Bilderberg-Konferenz',
  'materie|Untergang von Atlantis':
      'ursprung|Untergang von Atlantis',
  'materie|Sumerische Zivilisation - Uruk':
      'ursprung|Sumerische Zivilisation - Uruk',
  'materie|Exodus aus Ägypten':
      'ursprung|Exodus aus Ägypten',
  'materie|Geburt Buddha - Lumbini':
      'ursprung|Geburt Buddha - Lumbini',
  'materie|Kreuzigung Jesu Christi':
      'ursprung|Kreuzigung Jesu Christi',
  'materie|Offenbarung Mohammed - Mekka':
      'ursprung|Offenbarung Mohammed - Mekka',
  'ursprung|Roswell':
      'materie|Roswell UFO Crash - New Mexico',
  'ursprung|Roswell Incident Site':
      'materie|Roswell UFO Crash - New Mexico',
  'ursprung|Area 51':
      'materie|Area 51 Gründung - Nevada',
  'ursprung|Area 51 / Groom Lake':
      'materie|Area 51 Gründung - Nevada',
  'ursprung|AATIP, das UFO-Programm des Pentagons':
      'materie|AATIP, das UFO-Programm des Pentagons',
  'ursprung|AATIP / AAWSAP — Pentagon UAP-Programme':
      'materie|AATIP, das UFO-Programm des Pentagons',
  'ursprung|AARO, heutige UFO-Stelle der USA':
      'materie|AARO, heutige UFO-Stelle der USA',
  'ursprung|AARO — All-Domain Anomaly Resolution Office':
      'materie|AARO, heutige UFO-Stelle der USA',
  'ursprung|MUFON':
      'materie|MUFON',
  'ursprung|MUFON HQ':
      'materie|MUFON',
  'ursprung|Zentrum für UFO-Studien':
      'materie|Zentrum für UFO-Studien',
  'ursprung|CUFOS — J. Allen Hynek Center':
      'materie|Zentrum für UFO-Studien',
  'ursprung|Skinwalker-Ranch':
      'materie|Skinwalker-Ranch',
  'ursprung|Skinwalker Ranch':
      'materie|Skinwalker-Ranch',
  'ursprung|Wald von Rendlesham':
      'materie|Wald von Rendlesham',
  'ursprung|Rendlesham Forest':
      'materie|Wald von Rendlesham',
  'ursprung|Hessdalen':
      'materie|Hessdalen',
  'ursprung|Marfa-Lichter':
      'materie|Marfa-Lichter',
  'ursprung|Varginha':
      'materie|Varginha',
  'ursprung|Ariel-Schule in Ruwa':
      'materie|Ariel-Schule in Ruwa',
  'ursprung|Kecksburg':
      'materie|Kecksburg',
  'ursprung|Westall':
      'materie|Westall',
  'ursprung|Socorro':
      'materie|Socorro',
  'ursprung|Shag Harbour':
      'materie|Shag Harbour',
  'ursprung|Projekt Blue Book in Wright-Patterson':
      'materie|Projekt Blue Book in Wright-Patterson',
  'ursprung|GEIPAN in Toulouse':
      'materie|GEIPAN in Toulouse',
  'vorhang|Aachener Dom':
      'ursprung|Aachener Dom',
  'vorhang|Alexander-Newski-Kathedrale in Sofia':
      'ursprung|Alexander-Newski-Kathedrale in Sofia',
  'vorhang|Almudena-Kathedrale':
      'ursprung|Almudena-Kathedrale',
  'vorhang|Berliner Dom':
      'ursprung|Berliner Dom',
  'vorhang|Christ-Erlöser-Kathedrale in Moskau':
      'ursprung|Christ-Erlöser-Kathedrale in Moskau',
  'vorhang|Dom des Heiligen Sava':
      'ursprung|Dom des Heiligen Sava',
  'vorhang|Dom zu Florenz':
      'ursprung|Dom zu Florenz',
  'vorhang|Dom zu Helsinki':
      'ursprung|Dom zu Helsinki',
  'vorhang|Dom zu Mailand':
      'ursprung|Dom zu Mailand',
  'vorhang|Dom zu Riga':
      'ursprung|Dom zu Riga',
  'vorhang|Dom zu Roskilde':
      'ursprung|Dom zu Roskilde',
  'vorhang|Dom zu Siena':
      'ursprung|Dom zu Siena',
  'vorhang|Dom zu Uppsala':
      'ursprung|Dom zu Uppsala',
  'vorhang|Entschlafenskathedrale in Moskau':
      'ursprung|Entschlafenskathedrale in Moskau',
  'vorhang|Frauenkirche in München':
      'ursprung|Frauenkirche in München',
  'vorhang|Grabeskirche':
      'ursprung|Grabeskirche',
  'vorhang|Kasaner Kathedrale in Sankt Petersburg':
      'ursprung|Kasaner Kathedrale in Sankt Petersburg',
  'vorhang|Kathedrale Bagrati':
      'ursprung|Kathedrale Bagrati',
  'vorhang|Kathedrale Notre-Dame de Paris':
      'ursprung|Kathedrale Notre-Dame de Paris',
  'vorhang|Kathedrale von Amiens':
      'ursprung|Kathedrale von Amiens',
  'vorhang|Kathedrale von Barcelona':
      'ursprung|Kathedrale von Barcelona',
  'vorhang|Kathedrale von Bourges':
      'ursprung|Kathedrale von Bourges',
  'vorhang|Kathedrale von Burgos':
      'ursprung|Kathedrale von Burgos',
  'vorhang|Kathedrale von Canterbury':
      'ursprung|Kathedrale von Canterbury',
  'vorhang|Kathedrale von Durham':
      'ursprung|Kathedrale von Durham',
  'vorhang|Kathedrale von Lincoln':
      'ursprung|Kathedrale von Lincoln',
  'vorhang|Kathedrale von Mexiko-Stadt':
      'ursprung|Kathedrale von Mexiko-Stadt',
  'vorhang|Kathedrale von Reims':
      'ursprung|Kathedrale von Reims',
  'vorhang|Kathedrale von Rouen':
      'ursprung|Kathedrale von Rouen',
  'vorhang|Kathedrale von Saint-Denis':
      'ursprung|Kathedrale von Saint-Denis',
  'vorhang|Kathedrale von Salisbury':
      'ursprung|Kathedrale von Salisbury',
  'vorhang|Kathedrale von San Cristóbal de La Laguna':
      'ursprung|Kathedrale von San Cristóbal de La Laguna',
  'vorhang|Kathedrale von Sevilla':
      'ursprung|Kathedrale von Sevilla',
  'vorhang|Kathedrale von Toledo':
      'ursprung|Kathedrale von Toledo',
  'vorhang|Kathedrale von Tournai':
      'ursprung|Kathedrale von Tournai',
  'vorhang|Kathedrale von Winchester':
      'ursprung|Kathedrale von Winchester',
  'vorhang|Kölner Dom':
      'ursprung|Kölner Dom',
  'vorhang|Lala-Mustafa-Pascha-Moschee':
      'ursprung|Lala-Mustafa-Pascha-Moschee',
  'vorhang|Lateranbasilika':
      'ursprung|Lateranbasilika',
  'vorhang|Markusdom':
      'ursprung|Markusdom',
  'vorhang|Mezquita-Catedral de Córdoba':
      'ursprung|Mezquita-Catedral de Córdoba',
  'vorhang|Nidarosdom':
      'ursprung|Nidarosdom',
  'vorhang|Peter-und-Paul-Kathedrale in Sankt Petersburg':
      'ursprung|Peter-und-Paul-Kathedrale in Sankt Petersburg',
  'vorhang|Selimiye-Moschee in Nikosia':
      'ursprung|Selimiye-Moschee in Nikosia',
  'vorhang|Sophienkathedrale in Kiew':
      'ursprung|Sophienkathedrale in Kiew',
  'vorhang|Speyerer Dom':
      'ursprung|Speyerer Dom',
  'vorhang|St Paul’s Cathedral':
      'ursprung|St Paul’s Cathedral',
  'vorhang|St. Patrick’s Cathedral in New York':
      'ursprung|St. Patrick’s Cathedral in New York',
  'vorhang|St.-Stephans-Basilika in Budapest':
      'ursprung|St.-Stephans-Basilika in Budapest',
  'vorhang|Stephansdom':
      'ursprung|Stephansdom',
  'vorhang|Straßburger Münster':
      'ursprung|Straßburger Münster',
  'vorhang|Territorialabtei Pannonhalma':
      'ursprung|Territorialabtei Pannonhalma',
  'vorhang|Veitsdom':
      'ursprung|Veitsdom',
  'vorhang|Washington National Cathedral':
      'ursprung|Washington National Cathedral',
  'vorhang|Wawel-Kathedrale':
      'ursprung|Wawel-Kathedrale',
  'vorhang|Westminster Abbey':
      'ursprung|Westminster Abbey',
  'vorhang|Westminster Cathedral':
      'ursprung|Westminster Cathedral',
  'vorhang|York Minster':
      'ursprung|York Minster',
  'vorhang|Zagreber Dom':
      'ursprung|Zagreber Dom',
  'vorhang|Balga':
      'ursprung|Balga',
  'vorhang|Burg Adsel':
      'ursprung|Burg Adsel',
  'vorhang|Burg Bütow':
      'ursprung|Burg Bütow',
  'vorhang|Burg Gollub':
      'ursprung|Burg Gollub',
  'vorhang|Burg Insterburg':
      'ursprung|Burg Insterburg',
  'vorhang|Burg Labiau':
      'ursprung|Burg Labiau',
  'vorhang|Burg Lochstedt':
      'ursprung|Burg Lochstedt',
  'vorhang|Burg Marienwerder':
      'ursprung|Burg Marienwerder',
  'vorhang|Burg Mewe':
      'ursprung|Burg Mewe',
  'vorhang|Burg Osterode':
      'ursprung|Burg Osterode',
  'vorhang|Burg Rehden':
      'ursprung|Burg Rehden',
  'vorhang|Burg Rößel':
      'ursprung|Burg Rößel',
  'vorhang|Burg Strasburg':
      'ursprung|Burg Strasburg',
  'vorhang|Burg Thorn':
      'ursprung|Burg Thorn',
  'vorhang|Königsberger Schloss':
      'ursprung|Königsberger Schloss',
  'vorhang|Marienburg in Malbork':
      'ursprung|Marienburg in Malbork',
  'vorhang|Memelburg':
      'ursprung|Memelburg',
  'vorhang|Neidenburg':
      'ursprung|Neidenburg',
  'vorhang|Ordensburg Barten':
      'ursprung|Ordensburg Barten',
  'vorhang|Ordensburg Stuhm':
      'ursprung|Ordensburg Stuhm',
};

/// Current key of a place.
String kartenOrtHeute(String welt, String name) =>
    kartenUmzug['$welt|$name'] ?? '$welt|$name';

final Map<String, List<String>> _frueher = () {
  final r = <String, List<String>>{};
  kartenUmzug.forEach((alt, neu) => (r[neu] ??= []).add(alt));
  return r;
}();

/// Earlier keys of a place on other maps.
List<String> kartenOrtFrueher(String welt, String name) =>
    _frueher['$welt|$name'] ?? const [];
