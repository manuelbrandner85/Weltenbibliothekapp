// The register of the search: what can be found and what a tap opens.
//
// New content: add one entry to [_baueQuellen]. Files below lib/data/akten are
// found on their own through akten_katalog.dart, new symbols, teachings and
// books through their catalogues. Tools and pages are in
// app_suche_werkzeuge.dart, content of the server in app_suche_netz.dart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/akten/akten_modell.dart';
import '../../data/buecher/buch_katalog.dart';
import '../../data/crystal_library.dart';
import '../../data/erklaert/enthuellungen.dart';
import '../../data/erklaert/erklaert_katalog.dart';
import '../../data/erklaert/erklaert_modell.dart';
import '../../data/erklaert/netzwerke.dart';
import '../../data/lehre/lehre_katalog.dart';
import '../../data/mantras_extended.dart';
import '../../data/mudras.dart';
import '../../data/symbole/symbol_lexikon.dart';
import '../../data/tarot_minor_arcana.dart';
import '../../data/karten_umzug.dart';
import '../../data/unified_map_data.dart';
import '../../data/unseen_archive.dart';
import '../../data/unseen_world.dart';
import '../../data/vorhang/begriffe.dart';
import '../../data/versteckte_botschaften/kapitel.dart';
import '../../screens/energie/mudras_screen.dart';
import '../../screens/energie/spirit_tab_modern.dart';
import '../../screens/research/timeline_screen.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../screens/shared/erklaert/erklaert_screen.dart';
import '../../screens/shared/lehre_screens.dart';
import '../../screens/shared/unified_world_map_screen.dart';
import '../../screens/ursprung/nature_place_screen.dart';
import '../../screens/ursprung/planet/naturphaenomene_screen.dart';
import '../../screens/ursprung/planet/naturphaenomene_wissen.dart';
import '../../screens/ursprung/planet/sternenhimmel_daten.dart';
import '../../screens/ursprung/planet/sternenhimmel_screen.dart';
import '../../screens/ursprung/planet/voelker_daten.dart';
import '../../screens/ursprung/planet/voelker_detail.dart';
import '../../screens/ursprung/planet/voelker_stimmen.dart';
import '../../screens/vorhang/botschaften/botschaften_screen.dart';
import '../../screens/vorhang/symbole/symbol_detail_screen.dart';
import '../../screens/vorhang/unseen/unseen_archive_screen.dart';
import '../../screens/vorhang/unseen/unseen_screen.dart';
import '../../screens/vorhang/unseen/unseen_world_screen.dart';
import '../../screens/vorhang/vorhang_research_tab.dart';
import '../../screens/wissen/buecher/buchseite.dart';
import '../../screens/wissen/wissen_ort.dart';
import '../../widgets/lesson_series_screen.dart';
import '../../widgets/wb/wb_box_decoration.dart' show WBWorld;
import '../learning_module_service.dart';
import '../live_room.dart' show worldNames;
import 'app_suche.dart';
import 'app_suche_heilkunde.dart';
import 'app_suche_netz.dart';
import 'app_suche_ursprung.dart';
import 'app_suche_verborgen.dart';
import 'app_suche_vorhang.dart';
import 'app_suche_werkzeuge.dart';
import '../wissensraum/wissensraum_suche.dart';

/// The search of the app. Lists are built on the first search.
final AppSuche appSuche =
    AppSuche(List.unmodifiable(_baueQuellen()), umgezogen: _umgezogen);

/// Entries that were told twice or belong to another kind of content now.
const _umgezogen = {
  'werkzeug/energie/Selbstversuch nach Geheimakte':
      'werkzeug/ursprung/Fernwahrnehmung',
  'akte/akten_schrank/akten_schrank_bilderberg':
      'akte/elitentreffen/elitentreffen_bilderberg',
  'akte/recht/recht_grundgesetz': 'akte/deutschland/deutschland_grundgesetz',
  'erklaert/netzwerke/bilderberg':
      'akte/elitentreffen/elitentreffen_bilderberg',
  'erklaert/netzwerke/davos': 'akte/elitentreffen/elitentreffen_davos',
  'erklaert/netzwerke/bohemiangrove':
      'akte/elitentreffen/elitentreffen_bohemian',
  'erklaert/netzwerke/lecercle': 'akte/elitentreffen/elitentreffen_cercle',
};

String weltName(String welt) => worldNames[welt] ?? '';

/// World of an Akten area.
String weltDerAkte(AktenBereich b) => aktenMaterie.contains(b)
    ? 'materie'
    : aktenEnergie.contains(b)
        ? 'energie'
        : aktenUrsprung.contains(b)
            ? 'ursprung'
            : 'vorhang';

/// World of an area that explains something.
String weltDerErklaerung(ErklaertBereich b) =>
    b.id == netzwerkeBereich.id ? 'vorhang' : 'materie';

SuchOeffner suchSeite(Widget Function() bauen) =>
    (context) => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => bauen()),
        );

String mitWelt(String welt, String rest) {
  final name = weltName(welt);
  if (name.isEmpty) return rest;
  return rest.isEmpty ? name : '$name · $rest';
}

List<SuchQuelle> _baueQuellen() => [
      LokaleQuelle(
        id: 'werkzeug',
        name: 'Werkzeuge und Seiten',
        icon: Icons.build_outlined,
        eintraege: suchWerkzeuge,
      ),
      _SymbolQuelle(),
      LokaleQuelle(
        id: 'lehre',
        name: 'Lehren',
        icon: Icons.auto_stories_outlined,
        eintraege: _lehren,
      ),
      LokaleQuelle(
        id: 'buch',
        name: 'Bücher',
        icon: Icons.menu_book_rounded,
        eintraege: _buecher,
      ),
      LokaleQuelle(
        id: 'akte',
        name: 'Akten',
        icon: Icons.folder_open_rounded,
        eintraege: _akten,
      ),
      LokaleQuelle(
        id: 'begriff',
        name: 'Kurz erklärt',
        icon: Icons.psychology_alt_rounded,
        eintraege: _begriffe,
      ),
      LokaleQuelle(
        id: 'erklaert',
        name: 'Einfach erklärt',
        icon: Icons.school_outlined,
        eintraege: _erklaert,
      ),
      LokaleQuelle(
        id: 'botschaft',
        name: 'Versteckte Botschaften',
        icon: Icons.movie_filter_outlined,
        eintraege: _botschaften,
      ),
      LokaleQuelle(
        id: 'vorhang_mehr',
        name: 'Versuche, Gespräche und Zeichen',
        icon: Icons.psychology_alt_rounded,
        eintraege: vorhangTreffer,
      ),
      LokaleQuelle(
        id: 'verborgen',
        name: 'Verborgenes Wissen',
        icon: Icons.lock_open_rounded,
        eintraege: verborgenTreffer,
      ),
      LokaleQuelle(
        id: 'unseen',
        name: 'Übernatürliches',
        icon: Icons.nights_stay_outlined,
        eintraege: _uebernatuerliches,
      ),
      LokaleQuelle(
        id: 'ort',
        name: 'Orte auf der Karte',
        icon: Icons.place_outlined,
        eintraege: _orte,
      ),
      LokaleQuelle(
        id: 'volk',
        name: 'Völker und Sprachen',
        icon: Icons.groups,
        eintraege: _voelker,
      ),
      LokaleQuelle(
        id: 'heilkunde',
        name: 'Heilkunde',
        icon: Icons.spa,
        eintraege: heilkundeTreffer,
      ),
      LokaleQuelle(
        id: 'frage',
        name: 'Große Fragen',
        icon: Icons.forum_outlined,
        eintraege: fragenTreffer,
      ),
      LokaleQuelle(
        id: 'alter_text',
        name: 'Alte Texte im Original',
        icon: Icons.history_edu_outlined,
        eintraege: alteTexteTreffer,
      ),
      LokaleQuelle(
        id: 'urzeit',
        name: 'Zeitleiste der Menschheit',
        icon: Icons.timeline_rounded,
        eintraege: urzeitTreffer,
      ),
      LokaleQuelle(
        id: 'vergessen',
        name: 'Vergessenes Wissen',
        icon: Icons.auto_stories_outlined,
        eintraege: vergessenTreffer,
      ),
      LokaleQuelle(
        id: 'planet',
        name: 'Himmel und Natur',
        icon: Icons.public,
        eintraege: _planet,
      ),
      LokaleQuelle(
        id: 'spirit',
        name: 'Steine, Karten und Reihen',
        icon: Icons.diamond_outlined,
        eintraege: _spiritInhalte,
      ),
      // Weltenbibliothek 7.0: knowledge rooms, history book, world library.
      LokaleQuelle(
        id: 'wissensraum',
        name: 'Wissensräume',
        icon: Icons.hub_rounded,
        eintraege: wissensraumTreffer,
      ),
      ...netzQuellen(),
    ];

/// Signs such as "☯" find their symbol too.
class _SymbolQuelle extends LokaleQuelle {
  _SymbolQuelle()
      : super(
          id: 'symbol',
          name: 'Symbole',
          icon: Icons.change_history_outlined,
          eintraege: _symbole,
        );

  @override
  Future<List<SuchTreffer>> suche(String eingabe) async => [
        for (final s in sucheSymbole(eingabe))
          if (nachId(s.id) case final t?) t,
      ];
}

List<SuchTreffer> _symbole() => [
      for (final s in alleSymbole)
        SuchTreffer(
          id: s.id,
          titel: s.name,
          untertitel: 'Symbol · ${symbolGruppe(s.gruppe)?.name ?? ''}',
          welt: 'vorhang',
          worte: s.weitere.join(' '),
          oeffnen: suchSeite(() => SymbolDetailScreen(symbol: s)),
        ),
    ];

List<SuchTreffer> _lehren() => [
      for (final l in alleLehren) ...[
        SuchTreffer(
          id: l.id,
          titel: l.title,
          untertitel: mitWelt(l.world, 'Lehre von ${l.author}'),
          welt: l.world,
          worte: l.intro,
          oeffnen:
              suchSeite(() => LehreScreen(world: weltAus(l.world), lehre: l)),
        ),
        for (var i = 0; i < l.lessons.length; i++)
          SuchTreffer(
            id: '${l.id}/$i',
            titel: l.lessons[i].title,
            untertitel: mitWelt(l.world, 'Lektion aus ${l.title}'),
            welt: l.world,
            worte: '${l.lessons[i].kern} ${l.lessons[i].erklaerung}',
            oeffnen: suchSeite(() =>
                LektionScreen(world: weltAus(l.world), lehre: l, index: i)),
          ),
      ],
    ];

List<SuchTreffer> _buecher() => [
      for (final b in buchKatalog)
        SuchTreffer(
          id: b.id,
          titel: b.titel,
          untertitel: mitWelt(b.welt, 'Buch von ${b.autor}'),
          welt: b.welt,
          worte: '${b.ruecken} ${b.gruppe} ${b.uebersetzer ?? ''} '
              '${b.einordnung}',
          oeffnen: suchSeite(() => BuchAnsicht(b)),
        ),
    ];

String _aktenText(AktenBereich b, AktenThema t) => [
      b.titel,
      t.zeit,
      t.erzaehlt,
      t.unterlagen,
      for (final a in t.abschnitte) '${a.titel} ${a.text}',
    ].join(' ');

List<SuchTreffer> _akten() => [
      for (final b in alleAktenBereiche) ...[
        SuchTreffer(
          id: b.id,
          titel: b.titel,
          untertitel: mitWelt(weltDerAkte(b), b.kurz),
          welt: weltDerAkte(b),
          worte: b.einleitung,
          oeffnen: suchSeite(() =>
              AktenBereichScreen(world: weltAus(weltDerAkte(b)), bereich: b)),
        ),
        for (final t in b.themen)
          SuchTreffer(
            id: aktenKennung(b, t),
            alteIds: ['${b.id}/${t.id}'],
            titel: t.titel,
            untertitel: mitWelt(weltDerAkte(b), 'Akte · ${t.kurz}'),
            welt: weltDerAkte(b),
            worte: _aktenText(b, t),
            oeffnen: suchSeite(() =>
                AktenThemaScreen(world: weltAus(weltDerAkte(b)), thema: t)),
          ),
      ],
    ];

List<SuchTreffer> _begriffe() => [
      for (final b in vorhangBegriffe)
        SuchTreffer(
          id: b.name,
          titel: b.name,
          untertitel: mitWelt('vorhang', b.gruppe),
          welt: 'vorhang',
          worte: b.text,
          oeffnen: suchSeite(() => BegriffScreen(b)),
        ),
    ];

List<SuchTreffer> _erklaert() => [
      for (final b in alleErklaertBereiche) ...[
        SuchTreffer(
          id: b.id,
          titel: b.titel,
          untertitel: mitWelt(weltDerErklaerung(b), b.kurz),
          welt: weltDerErklaerung(b),
          worte: b.einleitung,
          oeffnen: suchSeite(
              () => ErklaertBereichScreen(world: weltAus(weltDerErklaerung(b)), bereich: b)),
        ),
        for (final t in b.themen)
          SuchTreffer(
            id: '${b.id}/${t.id}',
            titel: t.titel,
            untertitel: mitWelt(weltDerErklaerung(b), t.kurz),
            welt: weltDerErklaerung(b),
            worte: [
              b.titel,
              for (final a in t.abschnitte) '${a.titel} ${a.text}',
              for (final s in t.stationen) s.text,
            ].join(' '),
            oeffnen: suchSeite(() => ErklaertThemaScreen(
                world: weltAus(weltDerErklaerung(b)), bereich: b, thema: t)),
          ),
      ],
      for (final e in enthuellungen)
        SuchTreffer(
          id: 'zeitleiste/${e.id}',
          titel: e.titel,
          untertitel: mitWelt('materie', 'Ans Licht gekommen ${e.jahr}'),
          welt: 'materie',
          worte: '${e.geheim} ${e.wie} ${e.folge}',
          oeffnen: suchSeite(() => EnthuellungScreen(e)),
        ),
      ...ursprungErklaert(),
    ];

List<SuchTreffer> _botschaften() => [
      for (final f in alleFaelle)
        SuchTreffer(
          id: f.id,
          titel: f.titel,
          untertitel: 'Vorhang · Versteckte Botschaft · ${f.jahr}',
          welt: 'vorhang',
          worte: '${f.kurz} ${f.sehen} ${f.behauptung} ${f.danach}',
          oeffnen: suchSeite(() => BotschaftFallScreen(fall: f)),
        ),
      for (final t in alleThemen)
        SuchTreffer(
          id: 'thema/${t.id}',
          titel: t.titel,
          untertitel: 'Vorhang · ${t.kurz}',
          welt: 'vorhang',
          worte: [
            for (final a in t.abschnitte) '${a.titel} ${a.text}',
          ].join(' '),
          oeffnen: suchSeite(() => BotschaftThemaScreen(thema: t)),
        ),
    ];

SuchOeffner _archiv(ArchiveItem i, List<ArchiveItem> liste, String titel) {
  if (i.parts.isEmpty) {
    return suchSeite(() => ArchiveItemsScreen(title: titel, items: liste));
  }
  return identical(liste, archiveFilms)
      ? suchSeite(() => ArchiveFilmScreen(item: i))
      : suchSeite(() => ArchiveListenScreen(item: i));
}

List<SuchTreffer> _archivListe(
        List<ArchiveItem> liste, String titel, String art) =>
    [
      for (final i in liste)
        SuchTreffer(
          id: '$titel/${i.id}',
          titel: i.title,
          untertitel: 'Vorhang · $art, ${i.sub}',
          welt: 'vorhang',
          worte: i.text,
          oeffnen: _archiv(i, liste, titel),
        ),
    ];

List<SuchTreffer> _uebernatuerliches() {
  // The same case can stand in two lists.
  final gesehen = <String>{};
  return [
    for (final e in findUnseen(''))
      if (gesehen.add('${e.title}|${e.sub}'))
        SuchTreffer(
          id: '${e.title}|${e.sub}',
          titel: e.title,
          untertitel: 'Vorhang · ${e.sub}',
          welt: 'vorhang',
          worte: '${e.told} ${e.known}',
          oeffnen: suchSeite(() => UnseenEntryScreen(entry: e)),
        ),
    for (final g in sameBeings)
      SuchTreffer(
        id: 'wesen/${g.title}',
        titel: g.title,
        untertitel: 'Vorhang · Dasselbe Wesen bei vielen Völkern',
        welt: 'vorhang',
        worte: '${g.told} ${g.why} ${g.beings.map((b) => b.$1).join(' ')}',
        oeffnen: suchSeite(() => SameBeingScreen(group: g)),
      ),
    for (final p in hauntedPins)
      if (gesehen.add('spuk/${p.article}'))
        SuchTreffer(
          id: 'spuk/${p.article}',
          titel: p.article.replaceFirst('en:', ''),
          untertitel: 'Vorhang · Spukort, ${p.land}',
          welt: 'vorhang',
          oeffnen: suchSeite(() => const HauntedWorldScreen()),
        ),
    for (final p in archivePictures)
      SuchTreffer(
        id: 'bild/${p.page}',
        titel: p.title,
        untertitel: 'Vorhang · Archivbild, ${p.when}',
        welt: 'vorhang',
        worte: '${p.told} ${p.known}',
        oeffnen: suchSeite(() => ArchivePictureScreen(picture: p)),
      ),
    ..._archivListe(archiveFilms, 'Filme', 'Film'),
    ..._archivListe(archiveAudiobooks, 'Hörbücher', 'Hörbuch'),
    ..._archivListe(archiveFiles, 'Geheimakten', 'Geheimakte'),
    ..._archivListe(archiveBooks, 'Alte Bücher', 'Altes Buch'),
    for (final s in archiveSounds)
      SuchTreffer(
        id: 'ton/${s.title}',
        titel: s.title,
        untertitel: 'Vorhang · Tonaufnahme, ${s.sub}',
        welt: 'vorhang',
        worte: s.text,
        oeffnen: suchSeite(() => const ArchiveSoundsScreen()),
      ),
  ];
}

/// Id of a place on the map where it stood before.
String _alteOrtId(String schluessel) {
  final i = schluessel.indexOf('|');
  final ebene = switch (schluessel.substring(0, i)) {
    // Only places of research moved away from Ursprung.
    'ursprung' => MapLayers.forschung,
    final w => MapLayers.forWorld(w),
  };
  return '${ebene.id}/${schluessel.substring(i + 1)}';
}

List<SuchTreffer> _orte() {
  final gesehen = <String>{};
  return [
    for (final m in buildUnifiedMarkers())
      if (gesehen.add('${m.layerId}/${m.name}'))
        SuchTreffer(
          id: '${m.layerId}/${m.name}',
          alteIds: [
            for (final n in m.alteNamen) '${m.layerId}/$n',
            for (final k in kartenOrtFrueher(
                MapLayers.byId(m.layerId).world, m.name))
              _alteOrtId(k),
          ],
          titel: m.name,
          untertitel:
              mitWelt(MapLayers.byId(m.layerId).world, 'Ort auf der Karte'),
          welt: MapLayers.byId(m.layerId).world,
          worte: [m.description, ...m.alteNamen].join(' '),
          oeffnen: suchSeite(() => UnifiedWorldMapScreen(
                world: MapLayers.byId(m.layerId).world,
                lat: m.position.latitude,
                lon: m.position.longitude,
              )),
        ),
  ];
}

List<SuchTreffer> _voelker() => [
      for (final v in kVoelker)
        SuchTreffer(
          id: v.id,
          titel: v.name,
          untertitel: 'Ursprung · Volk, ${v.region}',
          welt: 'ursprung',
          worte: '${v.eigenbezeichnung} ${v.laender} ${v.sprache} '
              '${v.sprachfamilie} ${v.lebensweise} ${v.weltbild} '
              '${volkMehr[v.id]?.worte ?? ''}',
          oeffnen: suchSeite(() => VolkDetailScreen(volk: v)),
        ),
    ];

List<SuchTreffer> _planet() => [
      for (final p in kPlanetProfiles.values)
        SuchTreffer(
          id: 'planet/${p.name}',
          titel: p.name,
          untertitel: 'Ursprung · Planet, ein Umlauf: ${p.orbit}',
          welt: 'ursprung',
          worte: '${p.mythology} ${p.weekday ?? ''}',
          oeffnen: suchSeite(() => const NightSkyScreen()),
        ),
      for (final m in kMeteorShowers)
        SuchTreffer(
          id: 'sternschnuppen/${m.name}',
          titel: m.name,
          untertitel: 'Ursprung · Sternschnuppen im Himmelskalender',
          welt: 'ursprung',
          oeffnen: suchSeite(() => const NightSkyScreen()),
        ),
      for (final k in kPhenomenonKinds)
        SuchTreffer(
          id: 'natur/${k.id}',
          titel: k.label,
          untertitel: 'Ursprung · Naturphänomen, heute auf der Erde',
          welt: 'ursprung',
          worte: k.explanation,
          oeffnen: suchSeite(() => const NaturePhenomenaScreen()),
        ),
      for (final o in naturePlaces)
        SuchTreffer(
          id: 'naturort/${o.name}',
          titel: o.name,
          untertitel: 'Ursprung · Naturort zum Hören',
          welt: 'ursprung',
          oeffnen: suchSeite(() => const NaturePlacesScreen()),
        ),
    ];

SuchOeffner _spirit(String titel) =>
    (context) => oeffneSpiritWerkzeug(context, titel);

SuchOeffner _reihe(LearningModule m) => suchSeite(() => LessonSeriesScreen(
      title: m.title,
      emoji: m.emoji,
      accent: m.accent,
      storageKey: m.storageKey,
      entries: m.entries,
      tradition: m.description,
    ));

List<SuchTreffer> _spiritInhalte() => [
      for (final k in crystalLibrary)
        SuchTreffer(
          id: 'stein/${k.name}',
          titel: k.name,
          untertitel: 'Energie · Stein, im Werkzeug Kristalle',
          welt: 'energie',
          worte: '${k.nameEn} ${k.tags.join(' ')} ${k.spiritualEffect}',
          oeffnen: _spirit('Kristalle'),
        ),
      for (final k in [...tarotMajorArcana, ...tarotMinorArcana])
        SuchTreffer(
          id: 'tarot/${k.suit.name}/${k.index}',
          titel: k.name,
          untertitel: 'Energie · Tarotkarte, im Tarot-Lexikon',
          welt: 'energie',
          worte: 'Tarot ${k.nameEn} ${k.keywords.join(' ')}',
          oeffnen: _spirit('Tarot-Lexikon'),
        ),
      for (final m in mantraLibrary)
        SuchTreffer(
          id: 'mantra/${m.id}',
          titel: m.translit,
          untertitel: 'Energie · Mantra: ${m.simpleTranslation}',
          welt: 'energie',
          worte: '${m.sanskrit} ${m.effects.join(' ')}',
          oeffnen: _spirit('Mantra-Guide'),
        ),
      for (final m in mudras)
        SuchTreffer(
          id: 'mudra/${m.id}',
          titel: m.name,
          untertitel: 'Energie · Mudra: ${m.sinn}',
          welt: 'energie',
          worte: 'Mudra Handhaltung Fingeryoga ${m.kurz} ${m.geschichte}',
          oeffnen: suchSeite(() => MudraScreen(mudra: m)),
        ),
      for (final r in LearningModuleService.instance.modules) ...[
        SuchTreffer(
          id: 'reihe/${r.storageKey}',
          titel: r.title,
          untertitel: 'Energie · Lernreihe mit ${r.lessonCount} Teilen',
          welt: 'energie',
          worte: r.description,
          oeffnen: _reihe(r),
        ),
        for (final e in r.entries)
          SuchTreffer(
            id: 'reihe/${r.storageKey}/${e.code}',
            titel: e.title,
            untertitel: 'Energie · Aus der Lernreihe ${r.title}',
            welt: 'energie',
            worte: '${e.subtitle} ${e.meaning}',
            oeffnen: _reihe(r),
          ),
      ],
    ];
