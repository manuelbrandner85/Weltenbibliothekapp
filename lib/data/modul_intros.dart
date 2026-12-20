// Short intros shown the first time a module of a world is opened. One
// row per module: world, id, title, one sentence and the photo. The photos
// are not bundled (a Shorebird patch cannot add assets): they live in
// pages_extra/intros/ and are served by Cloudflare Pages.
//
// Ids: '<world>:<label slug>' for start-page links, ways, sub-ways and the
// tabs of the bottom bar; '<world>:tool:<first tool id>' for a tool group;
// 'energie:spirit:<tile slug>' for a Spirit tool tile.

class ModulIntro {
  const ModulIntro(this.world, this.id, this.title, this.sentence, this.image);

  /// Name of the world (WBWorld.name).
  final String world;
  final String id;
  final String title;
  final String sentence;

  /// Path below pages_extra/intros/, also the path of the address.
  final String image;
}

/// Lowercase ASCII key of a label: umlauts spelled out, other signs '_'.
String modulIntroSlug(String label) {
  final s = label
      .toLowerCase()
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss')
      .replaceAll(RegExp('[^a-z0-9]+'), '_');
  return s.replaceAll(RegExp(r'^_+|_+$'), '');
}

/// Id of a link, way or tab with [label] in the world [world].
String modulIntroWayId(String world, String label) {
  final id = '$world:${modulIntroSlug(label)}';
  return _umbenannt[id] ?? id;
}

/// Renamed ways keep their id, so a seen intro is not shown again.
const _umbenannt = {'ursprung:lehren': 'ursprung:bibliothek'};

/// Id of the tool group whose first tool is [firstToolId].
String modulIntroToolId(String world, String firstToolId) =>
    '$world:tool:$firstToolId';

/// Id of the Spirit tool tile [tile].
String modulIntroSpiritId(String tile) =>
    'energie:spirit:${modulIntroSlug(tile)}';

ModulIntro? modulIntroById(String id) => _byId[id];

final Map<String, ModulIntro> _byId = {
  for (final m in kModulIntros) m.id: m,
};

const kModulIntros = <ModulIntro>[
  // Materie
  ModulIntro('materie', 'materie:dein_tag', 'Dein Tag',
      'Wetter und drei kleine Übungen für heute.', 'materie/dein_tag.webp'),
  ModulIntro('materie', 'materie:die_welt_heute', 'Die Welt heute',
      'Was gerade auf der Erde passiert.', 'materie/die_welt_heute.webp'),
  ModulIntro('materie', 'materie:stimmt_das', 'Stimmt das?',
      'Prüfe eine Behauptung an echten Quellen.', 'materie/stimmt_das.webp'),
  ModulIntro('materie', 'materie:neues', 'Neues',
      'Artikel, Themen und Gespräche aus der Materie.', 'materie/neues.webp'),
  ModulIntro('materie', 'materie:bibliothek', 'Bibliothek',
      'Verborgenes Wissen als Lehre.', 'materie/bibliothek.webp'),
  ModulIntro('materie', 'materie:recherche', 'Recherche',
      'Alles zu einem Thema an einem Ort.', 'materie/recherche.webp'),
  ModulIntro('materie', 'materie:spurensuche', 'Spurensuche',
      'Eine Zeitleiste zu Person oder Firma.', 'materie/spurensuche.webp'),
  ModulIntro(
      'materie',
      'materie:verstehen',
      'Verstehen',
      'Geld, Politik und Wissenschaft einfach erklärt.',
      'materie/verstehen.webp'),
  ModulIntro(
      'materie',
      'materie:verflechtungen',
      'Verflechtungen',
      'Firmen, Lobby und Leaks im Zusammenhang.',
      'materie/verflechtungen.webp'),
  ModulIntro('materie', 'materie:werkzeuge', 'Werkzeuge',
      'Eine Sache selbst prüfen.', 'materie/werkzeuge.webp'),
  ModulIntro('materie', 'materie:akten', 'Akten',
      'Geheime Orte, Medizin, Tesla und Deutschland.', 'materie/akten.webp'),
  ModulIntro('materie', 'materie:gespeichert', 'Gespeichert',
      'Deine Fälle, Artikel und Beiträge.', 'materie/gespeichert.webp'),
  ModulIntro('materie', 'materie:lobby_radar', 'Lobby-Radar',
      'Wie Konzerne auf die Politik einwirken.', 'materie/lobby_radar.webp'),
  ModulIntro('materie', 'materie:leaks_suche', 'Leaks-Suche',
      'Enthüllungen und Whistleblower weltweit.', 'materie/leaks_suche.webp'),
  ModulIntro('materie', 'materie:machtkarte', 'Machtkarte',
      'Denkfabriken, Banken und Medien verbunden.', 'materie/machtkarte.webp'),
  ModulIntro(
      'materie',
      'materie:netzwerke_der_macht',
      'Netzwerke der Macht',
      'Runden, Stiftungen und wem die Medien gehören.',
      'materie/netzwerke_der_macht.webp'),
  ModulIntro('materie', 'materie:community', 'Community',
      'Tausche dich mit anderen aus.', 'materie/community.webp'),
  ModulIntro('materie', 'materie:karte', 'Karte',
      'Orte und Ereignisse auf der Weltkarte.', 'materie/karte.webp'),
  ModulIntro('materie', 'materie:wissen', 'Wissen',
      'Alles Wissen der Materie zum Nachlesen.', 'materie/wissen.webp'),
  ModulIntro('materie', 'materie:videos', 'Videos',
      'Dokumentationen und Beiträge zum Ansehen.', 'materie/videos.webp'),
  ModulIntro(
      'materie',
      'materie:tool:netz',
      'Wer steckt dahinter?',
      'Verbindungen, Macht-Netz, Sanktionen und Leaks.',
      'materie/tool_netz.webp'),
  ModulIntro(
      'materie',
      'materie:tool:studien',
      'Was sagt die Forschung?',
      'Forschung finden und verstehen.',
      'materie/tool_studien.webp'),
  ModulIntro(
      'materie',
      'materie:tool:quervergleich',
      'Stimmt diese Behauptung?',
      'Zwölf Quellen zugleich und Originale aus Archiven.',
      'materie/tool_archive.webp'),
  ModulIntro(
      'materie',
      'materie:tool:medien',
      'Kann ich diesem Text trauen?',
      'Tonfall, Wortwahl und KI-Texte erkennen.',
      'materie/tool_medien.webp'),
  ModulIntro(
      'materie',
      'materie:tool:manipulation',
      'Ist dieses Bild echt?',
      'Echt, bearbeitet oder alt?',
      'materie/tool_manipulation.webp'),
  ModulIntro(
      'materie',
      'materie:tool:domain',
      'Was steckt hinter dieser Adresse?',
      'Inhaber, Standort und alte Fassungen.',
      'materie/tool_domain.webp'),
  ModulIntro(
      'materie',
      'materie:tool:personen',
      'Wer ist das?',
      'Person oder Telefonnummer nachschlagen.',
      'materie/tool_personen.webp'),
  ModulIntro(
      'materie',
      'materie:tool:laender',
      'Was ist das für ein Land oder Ort?',
      'Vergleich, Wirtschaft, Reise und Lage.',
      'materie/tool_laender.webp'),
  ModulIntro(
      'materie',
      'materie:tool:ereignisse',
      'Was passiert gerade?',
      'Natur, Konflikte, Flüge und Störungen.',
      'materie/tool_ereignisse.webp'),
  ModulIntro(
      'materie',
      'materie:tool:passwort',
      'Sind meine Daten sicher?',
      'Passwort und E-Mail in Datenlecks suchen.',
      'materie/tool_ausfaelle.webp'),
  ModulIntro(
      'materie',
      'materie:tool:eu_parlament',
      'Wer hat wie abgestimmt?',
      'Abstimmungen im EU-Parlament.',
      'materie/tool_eu_parlament.webp'),
  ModulIntro(
      'materie',
      'materie:tool:vorhersage',
      'Was könnte als Nächstes kommen?',
      'Wahrscheinlichkeiten aus echten Zahlen.',
      'materie/tool_krypto.webp'),
  ModulIntro(
      'materie',
      'materie:tool:frei_artikel',
      'Wo kann ich das frei lesen?',
      'Bücher, Artikel und PDFs, legal und kostenlos.',
      'materie/tool_frei_artikel.webp'),
  ModulIntro(
      'materie',
      'materie:tool:filme',
      'Wo kann ich das sehen oder hören?',
      'Filme, Hörbücher und das Internet Archive.',
      'materie/tool_filme.webp'),
  ModulIntro(
      'materie',
      'materie:tool:rechner',
      'Wie viel ist das?',
      'Aufgaben, Prozente und Einheiten.',
      'materie/tool_rechner.webp'),
  ModulIntro(
      'materie',
      'materie:tool:bild_bearbeiten',
      'Wie ändere ich dieses Bild?',
      'Bearbeiten, verkleinern, freistellen.',
      'materie/tool_bild_bearbeiten.webp'),
  ModulIntro(
      'materie',
      'materie:tool:code_bild',
      'Wie zeige ich etwas schön?',
      'Code als Bild und Mockups.',
      'materie/tool_code_bild.webp'),
  ModulIntro(
      'materie',
      'materie:tool:freie_programme',
      'Gibt es das auch kostenlos?',
      'Kostenlose Alternativen zu bekannten Programmen.',
      'materie/tool_freie_programme.webp'),
  // Energie
  ModulIntro('energie', 'energie:dein_tag', 'Dein Tag',
      'Tageskarte, Mantra, Mond und Sonne.', 'energie/dein_tag.webp'),
  ModulIntro(
      'energie',
      'energie:raunaechte_und_jahresfeste',
      'Raunächte und Jahresfeste',
      'Die Feste im Lauf des Jahres.',
      'energie/raunaechte_und_jahresfeste.webp'),
  ModulIntro('energie', 'energie:neues', 'Neues',
      'Artikel, Themen und Gespräche aus der Energie.', 'energie/neues.webp'),
  ModulIntro(
      'energie',
      'energie:zusammen_meditieren',
      'Zusammen meditieren',
      'Im Chat starten, andere machen mit.',
      'energie/zusammen_meditieren.webp'),
  ModulIntro('energie', 'energie:bibliothek', 'Bibliothek',
      'Verborgenes Wissen als Lehre.', 'energie/bibliothek.webp'),
  ModulIntro('energie', 'energie:spirit', 'Spirit', 'Orakel und Berechnungen.',
      'energie/spirit.webp'),
  ModulIntro('energie', 'energie:chakren', 'Chakren', 'Die sieben Zentren.',
      'energie/chakren.webp'),
  ModulIntro('energie', 'energie:meditation', 'Meditation',
      'Geführt zur Ruhe kommen.', 'energie/meditation.webp'),
  ModulIntro('energie', 'energie:bewusstsein', 'Bewusstsein',
      'Simulation, Höhle und Stimmen im Rauschen.', 'energie/bewusstsein.webp'),
  ModulIntro('energie', 'energie:gespeichert', 'Gespeichert',
      'Deine Artikel, Beiträge und dein Wissen.', 'energie/gespeichert.webp'),
  ModulIntro('energie', 'energie:community', 'Community',
      'Austausch mit Menschen auf dem gleichen Weg.', 'energie/community.webp'),
  ModulIntro('energie', 'energie:karte', 'Karte',
      'Kraftorte auf der Weltkarte.', 'energie/karte.webp'),
  ModulIntro('energie', 'energie:wissen', 'Wissen',
      'Alles Wissen der Energie zum Nachlesen.', 'energie/wissen.webp'),
  ModulIntro('energie', 'energie:videos', 'Videos',
      'Beiträge zum Ansehen und Mitmachen.', 'energie/videos.webp'),
  ModulIntro('energie', 'energie:spirit:mondkalender', 'Mondkalender',
      'Der Mond und seine Tage.', 'energie/spirit_mondkalender.webp'),
  ModulIntro('energie', 'energie:spirit:erd_resonanz', 'Erd-Resonanz',
      'Die Schwingung der Erde.', 'energie/spirit_erd_resonanz.webp'),
  ModulIntro('energie', 'energie:spirit:mantras', 'Mantras',
      'Heilige Silben zum Sprechen.', 'energie/spirit_mantras.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:biorhythmus',
      'Biorhythmus',
      'Deine Kurven von Körper, Gefühl und Geist.',
      'energie/spirit_biorhythmus.webp'),
  ModulIntro('energie', 'energie:spirit:ihr_zwei', 'Ihr zwei',
      'Wie gut ihr zueinander passt.', 'energie/spirit_ihr_zwei.webp'),
  ModulIntro('energie', 'energie:spirit:numerologie', 'Numerologie',
      'Was deine Zahlen sagen.', 'energie/spirit_numerologie.webp'),
  ModulIntro('energie', 'energie:spirit:enneagramm', 'Enneagramm',
      'Neun Typen der Persönlichkeit.', 'energie/spirit_enneagramm.webp'),
  ModulIntro('energie', 'energie:spirit:ikigai', 'Ikigai',
      'Wofür du morgens aufstehst.', 'energie/spirit_ikigai.webp'),
  ModulIntro('energie', 'energie:spirit:handlinien', 'Handlinien',
      'Was die Linien deiner Hand zeigen.', 'energie/spirit_handlinien.webp'),
  ModulIntro('energie', 'energie:spirit:krafttiere', 'Krafttiere',
      'Das Tier, das dich begleitet.', 'energie/spirit_krafttiere.webp'),
  ModulIntro('energie', 'energie:spirit:astralreisen', 'Astralreisen',
      'Reisen mit dem Bewusstsein.', 'energie/spirit_astralreisen.webp'),
  ModulIntro('energie', 'energie:spirit:archetypen', 'Archetypen',
      'Die Urbilder in dir.', 'energie/spirit_archetypen.webp'),
  ModulIntro('energie', 'energie:spirit:chakren', 'Chakren',
      'Die Energie deiner Zentren.', 'energie/spirit_chakren.webp'),
  ModulIntro('energie', 'energie:spirit:kabbala', 'Kabbala', 'Der Lebensbaum.',
      'energie/spirit_kabbala.webp'),
  ModulIntro('energie', 'energie:spirit:hermetik', 'Hermetik',
      'Die sieben Gesetze von Hermes.', 'energie/spirit_hermetik.webp'),
  ModulIntro('energie', 'energie:spirit:gematria', 'Gematria',
      'Zahlenwerte von Wörtern.', 'energie/spirit_gematria.webp'),
  ModulIntro('energie', 'energie:spirit:lernreihen', 'Lernreihen',
      'Schritt für Schritt tiefer lernen.', 'energie/spirit_lernreihen.webp'),
  ModulIntro('energie', 'energie:spirit:spirit_profil', 'Spirit-Profil',
      'Alles über dich auf einen Blick.', 'energie/spirit_spirit_profil.webp'),
  ModulIntro('energie', 'energie:spirit:tarot', 'Tarot',
      'Karten für eine Frage.', 'energie/spirit_tarot.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:buchorakel',
      'Buchorakel',
      'Eine Frage, eine Stelle aus alten Büchern.',
      'energie/spirit_buchorakel.webp'),
  ModulIntro('energie', 'energie:spirit:pendel', 'Pendel',
      'Ja oder Nein mit dem Pendel.', 'energie/spirit_pendel.webp'),
  ModulIntro('energie', 'energie:spirit:kristalle', 'Kristalle',
      'Steine und ihre Wirkung.', 'energie/spirit_kristalle.webp'),
  ModulIntro('energie', 'energie:spirit:meditation', 'Meditation',
      'Stille für jeden Tag.', 'energie/spirit_meditation.webp'),
  ModulIntro('energie', 'energie:spirit:aura_quiz', 'Aura-Quiz',
      'Welche Farbe deine Aura hat.', 'energie/spirit_aura_quiz.webp'),
  ModulIntro('energie', 'energie:spirit:epigenetik', 'Epigenetik',
      'Wie das Leben die Gene beeinflusst.', 'energie/spirit_epigenetik.webp'),
  ModulIntro('energie', 'energie:spirit:frequenzen', 'Frequenzen',
      'Heilende Töne und Klänge.', 'energie/spirit_frequenzen.webp'),
  ModulIntro('energie', 'energie:spirit:akasha_chronik', 'Akasha-Chronik',
      'Das Gedächtnis der Welt.', 'energie/spirit_akasha_chronik.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:heilige_geometrie',
      'Heilige Geometrie',
      'Formen, die überall in der Natur stecken.',
      'energie/spirit_heilige_geometrie.webp'),
  ModulIntro('energie', 'energie:spirit:erdung', 'Erdung',
      'Fest verbunden mit der Erde.', 'energie/spirit_erdung.webp'),
  ModulIntro('energie', 'energie:spirit:transformation', 'Transformation',
      'Was sich in dir wandelt.', 'energie/spirit_transformation.webp'),
  ModulIntro('energie', 'energie:spirit:vor_nach_foto', 'Vor/Nach-Foto',
      'Deine Veränderung im Bild.', 'energie/spirit_vor_nach_foto.webp'),
  ModulIntro('energie', 'energie:spirit:heilige_symbole', 'Heilige Symbole',
      'Zeichen aus allen Kulturen.', 'energie/spirit_heilige_symbole.webp'),
  ModulIntro('energie', 'energie:spirit:yoga_asanas', 'Yoga Asanas',
      'Haltungen für Körper und Geist.', 'energie/spirit_yoga_asanas.webp'),
  ModulIntro('energie', 'energie:spirit:mudras', 'Mudras', 'Gesten der Hände.',
      'energie/spirit_mudras.webp'),
  ModulIntro('energie', 'energie:spirit:goetter_orakel', 'Götter-Orakel',
      'Botschaften der alten Götter.', 'energie/spirit_goetter_orakel.webp'),
  ModulIntro('energie', 'energie:spirit:traumdeutung', 'Traumdeutung',
      'Was deine Träume bedeuten.', 'energie/spirit_traumdeutung.webp'),
  ModulIntro('energie', 'energie:spirit:koerperscan', 'Körperscan',
      'Achtsam durch den ganzen Körper.', 'energie/spirit_koerperscan.webp'),
  ModulIntro('energie', 'energie:spirit:ahnenarbeit', 'Ahnenarbeit',
      'Die Verbindung zu deinen Ahnen.', 'energie/spirit_ahnenarbeit.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:schamanen_reise',
      'Schamanen-Reise',
      'Mit der Trommel nach innen reisen.',
      'energie/spirit_schamanen_reise.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:geburtshoroskop_360',
      'Geburtshoroskop 360°',
      'Der Himmel zu deiner Geburt.',
      'energie/spirit_geburtshoroskop_360.webp'),
  ModulIntro('energie', 'energie:spirit:human_design', 'Human Design',
      'Dein Energietyp.', 'energie/spirit_human_design.webp'),
  ModulIntro('energie', 'energie:spirit:runen_orakel', 'Runen-Orakel',
      'Antworten aus den Runen.', 'energie/spirit_runen_orakel.webp'),
  ModulIntro('energie', 'energie:spirit:affirmationen', 'Affirmationen',
      'Gute Sätze für jeden Tag.', 'energie/spirit_affirmationen.webp'),
  ModulIntro('energie', 'energie:spirit:i_ging_muenzwurf', 'I-Ging Münzwurf',
      'Drei Münzen, eine Antwort.', 'energie/spirit_i_ging_muenzwurf.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:planeten_transite',
      'Planeten & Transite',
      'Wo die Planeten gerade stehen.',
      'energie/spirit_planeten_transite.webp'),
  ModulIntro(
      'energie',
      'energie:spirit:spirituelle_recherche',
      'Spirituelle Recherche',
      'Spirituelle Themen gründlich nachschlagen.',
      'energie/spirit_spirituelle_recherche.webp'),
  // Vorhang
  ModulIntro('vorhang', 'vorhang:dein_tag', 'Dein Tag',
      'Aufgabe, Wetter und kleine Übungen.', 'vorhang/dein_tag.webp'),
  ModulIntro('vorhang', 'vorhang:stimmt_das', 'Stimmt das?',
      'Eine Behauptung prüfen.', 'vorhang/stimmt_das.webp'),
  ModulIntro('vorhang', 'vorhang:neues', 'Neues',
      'Artikel, Themen und Gespräche aus dem Vorhang.', 'vorhang/neues.webp'),
  ModulIntro('vorhang', 'vorhang:bibliothek', 'Bibliothek',
      'Verborgenes Wissen als Lehre.', 'vorhang/bibliothek.webp'),
  ModulIntro('vorhang', 'vorhang:recherche', 'Recherche',
      'Suchen, Themenmappen, kurz erklärt.', 'vorhang/recherche.webp'),
  ModulIntro('vorhang', 'vorhang:lernen', 'Lernen',
      'Macht und Manipulation verstehen.', 'vorhang/lernen.webp'),
  ModulIntro('vorhang', 'vorhang:symbole', 'Symbole',
      'Lexikon mit Herkunft und Bedeutung.', 'vorhang/symbole.webp'),
  ModulIntro(
      'vorhang',
      'vorhang:uebernatuerliches',
      'Übernatürliches',
      'Spukorte, Nahtod und Geister der Völker.',
      'vorhang/uebernatuerliches.webp'),
  ModulIntro(
      'vorhang',
      'vorhang:versteckte_botschaften',
      'Versteckte Botschaften',
      'Filme, Logen, Club 33 und Propaganda.',
      'vorhang/versteckte_botschaften.webp'),
  ModulIntro('vorhang', 'vorhang:werkzeuge', 'Werkzeuge',
      'Texte, Quellen und Körpersprache prüfen.', 'vorhang/werkzeuge.webp'),
  ModulIntro('vorhang', 'vorhang:akten', 'Akten',
      'Massenlenkung, Geheimbünde, Recht und Originale.', 'vorhang/akten.webp'),
  ModulIntro('vorhang', 'vorhang:gespeichert', 'Gespeichert',
      'Lehren, Akten, Bücher und Beiträge.', 'vorhang/gespeichert.webp'),
  ModulIntro('vorhang', 'vorhang:community', 'Community',
      'Gemeinsam hinter den Vorhang schauen.', 'vorhang/community.webp'),
  ModulIntro('vorhang', 'vorhang:karte', 'Karte',
      'Verborgene Orte auf der Karte.', 'vorhang/karte.webp'),
  ModulIntro('vorhang', 'vorhang:wissen', 'Wissen',
      'Alles Wissen des Vorhangs zum Nachlesen.', 'vorhang/wissen.webp'),
  ModulIntro('vorhang', 'vorhang:videos', 'Videos', 'Beiträge zum Ansehen.',
      'vorhang/videos.webp'),
  ModulIntro(
      'vorhang',
      'vorhang:tool:vorhang_detektor',
      'Texte prüfen',
      'Druckmittel in Texten und Quellen erkennen.',
      'vorhang/tool_vorhang_detektor.webp'),
  ModulIntro(
      'vorhang',
      'vorhang:tool:vorhang_koerpersprache',
      'Menschen lesen',
      'Körpersprache mit Bild und Quiz.',
      'vorhang/tool_vorhang_koerpersprache.webp'),
  ModulIntro(
      'vorhang',
      'vorhang:tool:vorhang_gespraeche',
      'Gespräche üben',
      'Antworten, Verhandeln und Tricks im Alltag.',
      'vorhang/tool_vorhang_gespraeche.webp'),
  ModulIntro(
      'vorhang',
      'vorhang:tool:vorhang_versuche',
      'Versuche zum Mitmachen',
      'Milgram, Asch und andere.',
      'vorhang/tool_vorhang_versuche.webp'),
  ModulIntro('vorhang', 'vorhang:tool:vorhang_bilder', 'Bilder prüfen',
      'Wenn Bilder lügen.', 'vorhang/tool_vorhang_bilder.webp'),
  // Ursprung
  ModulIntro('ursprung', 'ursprung:dein_tag', 'Dein Tag',
      'Aufgabe, Wetter und kleine Übungen.', 'ursprung/dein_tag.webp'),
  ModulIntro('ursprung', 'ursprung:draussen_jetzt', 'Draußen, jetzt',
      'Wetter, Himmel und Arten bei dir.', 'ursprung/draussen_jetzt.webp'),
  ModulIntro('ursprung', 'ursprung:neues', 'Neues',
      'Artikel, Themen und Gespräche aus dem Ursprung.', 'ursprung/neues.webp'),
  ModulIntro('ursprung', 'ursprung:bibliothek', 'Lehren',
      'Verborgenes Wissen als Lehre.', 'ursprung/bibliothek.webp'),
  ModulIntro('ursprung', 'ursprung:recherche', 'Recherche',
      'Große Fragen und deine eigene Frage.', 'ursprung/recherche.webp'),
  ModulIntro('ursprung', 'ursprung:lernen', 'Lernen',
      'Alle Module, frei zu öffnen.', 'ursprung/lernen.webp'),
  ModulIntro('ursprung', 'ursprung:lebendiger_planet', 'Lebendiger Planet',
      'Tiere, Himmel und Natur.', 'ursprung/lebendiger_planet.webp'),
  ModulIntro('ursprung', 'ursprung:heilkunde', 'Heilkunde',
      'Pflanzen, Hausmittel und Gesundheit.', 'ursprung/heilkunde.webp'),
  ModulIntro('ursprung', 'ursprung:entdecken', 'Entdecken',
      'Zeitleiste und alte Texte.', 'ursprung/entdecken.webp'),
  ModulIntro('ursprung', 'ursprung:werkzeuge', 'Werkzeuge',
      'Atem, Klang, Wahrnehmung und Wörter.', 'ursprung/werkzeuge.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:akten',
      'Akten',
      'Versunkene Welten, verborgene Religion, Vorsorge.',
      'ursprung/akten.webp'),
  ModulIntro('ursprung', 'ursprung:gespeichert', 'Gespeichert',
      'Lehren, Akten, Bücher und Beiträge.', 'ursprung/gespeichert.webp'),
  ModulIntro('ursprung', 'ursprung:artenvielfalt', 'Artenvielfalt',
      'Wo welche Tiere und Pflanzen leben.', 'ursprung/artenvielfalt.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:sternenhimmel_heute',
      'Sternenhimmel heute',
      'Sichtbare Planeten und Himmelskalender.',
      'ursprung/sternenhimmel_heute.webp'),
  ModulIntro('ursprung', 'ursprung:naturphaenomene', 'Naturphänomene',
      'Stürme, Eis und Dürre weltweit.', 'ursprung/naturphaenomene.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:voelker_der_erde',
      'Völker der Erde',
      'Ihre Geschichten, Wörter und ihr Wissen.',
      'ursprung/voelker_der_erde.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:das_geheimnis_des_wassers',
      'Das Geheimnis des Wassers',
      'Was Wasser so besonders macht.',
      'ursprung/das_geheimnis_des_wassers.webp'),
  ModulIntro('ursprung', 'ursprung:entdecker_wege', 'Entdecker-Wege',
      'Auf den Spuren großer Entdecker.', 'ursprung/entdecker_wege.webp'),
  ModulIntro('ursprung', 'ursprung:zeitleiste', 'Zeitleiste',
      'Die Ursprünge der Menschheit.', 'ursprung/zeitleiste.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:alte_texte_im_original',
      'Alte Texte im Original',
      'Urtext und Übersetzung, Wort für Wort.',
      'ursprung/alte_texte_im_original.webp'),
  ModulIntro('ursprung', 'ursprung:community', 'Community',
      'Gemeinsam nach dem Ursprung fragen.', 'ursprung/community.webp'),
  ModulIntro('ursprung', 'ursprung:karte', 'Karte',
      'Alte Stätten auf der Weltkarte.', 'ursprung/karte.webp'),
  ModulIntro('ursprung', 'ursprung:wissen', 'Wissen',
      'Alles Wissen des Ursprungs zum Nachlesen.', 'ursprung/wissen.webp'),
  ModulIntro('ursprung', 'ursprung:videos', 'Videos', 'Beiträge zum Ansehen.',
      'ursprung/videos.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:tool:ursprung_atemmeister',
      'Atem',
      'Ruhig atmen und den Atem anhalten.',
      'ursprung/tool_ursprung_atemmeister.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:tool:ursprung_gateway',
      'Bewusstsein',
      'Gateway, Fernwahrnehmung und Vorstellungskraft.',
      'ursprung/tool_ursprung_gateway.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:tool:ursprung_naturorte',
      'Naturorte',
      'Wald, Meer, Moor und Höhle hören.',
      'ursprung/tool_ursprung_naturorte.webp'),
  ModulIntro('ursprung', 'ursprung:tool:ursprung_wortlinie', 'Ursprungs-Linie',
      'Woher ein Wort kommt.', 'ursprung/tool_ursprung_wortlinie.webp'),
  ModulIntro(
      'ursprung',
      'ursprung:tool:ursprung_quanten',
      'Quantenphysik',
      'Doppelspalt, Tunneln und Unschärfe ausprobieren.',
      'ursprung/tool_ursprung_quanten.webp'),
];
