// Reads every store of saved things of the app and says how an entry opens
// and how it is removed again.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../models/community_post.dart';
import '../../models/favorite.dart';
import '../../services/app_suche/app_suche_quellen.dart' show appSuche;
import '../../services/buecher_service.dart';
import '../../services/community_service.dart';
import '../../services/favorites_service.dart';
import '../../services/gespeichert.dart';
import '../../services/mein_wissen/mein_wissen.dart';
import '../../services/mein_wissen/tresor.dart';
import '../../services/mein_wissen/wissens_profil.dart' show kWelten;
import '../../services/merkliste.dart';
import '../../services/mitnahme/mitnahme_signal.dart';
import '../../services/unified_knowledge_service.dart';
import '../../widgets/spirit_for_you.dart' show openSpiritTool;
import '../energie/calculators/sacred_symbols_screen.dart';
import '../energie/spirit_tool_info.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import '../materie/kaninchenbau/services/saved_threads_service.dart';
import '../mein_wissen/mw_teile.dart' show mwDatum, mwMeldung;
import '../mein_wissen/tresor_screen.dart' show oeffneTresorEintrag;
import '../shared/knowledge_reader_mode.dart';
import '../shared/unified_world_map_screen.dart';
import '../shared/world_posts_screen.dart';
import '../wissen/buecher/buchseite.dart';
import '../wissen/buecher/leser.dart';
import '../wissen/cinematic_book_reader_screen.dart';
import '../wissen/wissen_ort.dart' show WissenArtikelScreen, weltAus;

class GespeichertQuelle {
  const GespeichertQuelle(this.name, this.lade, {this.netz});

  final String name;
  final Future<List<GespeicherterEintrag>> Function() lade;

  /// What is missing when the internet is missing; null = on this phone.
  final String? netz;
}

const gespeichertQuellen = <GespeichertQuelle>[
  GespeichertQuelle('gemerkt', _gemerkt),
  GespeichertQuelle('buecher', _buecher),
  GespeichertQuelle('wissen', _wissen),
  GespeichertQuelle('tresor', _tresor),
  GespeichertQuelle('zeichen', _zeichen),
  GespeichertQuelle('favoriten', _favoriten),
  GespeichertQuelle('symbole', _symbole),
  GespeichertQuelle('quellen', _recherche),
  GespeichertQuelle('beitraege', _beitraege, netz: 'Deine gemerkten Beiträge'),
  GespeichertQuelle('faelle', _faelle, netz: 'Deine Fälle'),
];

Future<void> _seite(BuildContext context, Widget w) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => w));

Future<void> _imNetz(BuildContext context, Uri uri) async {
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    mwMeldung(context, 'Diese Seite lässt sich gerade nicht öffnen.');
  }
}

/// Teachings, files and symbols saved with "Merken".
Future<List<GespeicherterEintrag>> _gemerkt() async => [
      for (final w in kWelten)
        for (final (quelle, t) in await Merkliste.inWelt(w))
          GespeicherterEintrag(
            art: GespeichertArt.wissen,
            welt: t.welt,
            titel: t.titel,
            unter: t.untertitel,
            oeffnen: (c) async => MeinWissen.oeffne(c, quelle, t.id),
            entfernen: () => Merkliste.entferne(quelle, t),
          ),
    ];

Future<List<GespeicherterEintrag>> _buecher() async => [
      for (final b in await BuecherService.instance.gemerkt())
        GespeicherterEintrag(
          art: GespeichertArt.buch,
          welt: b.welt,
          titel: b.titel,
          unter: b.autor,
          oeffnen: (c) => _seite(c, BuchAnsicht(b)),
          entfernen: () => BuecherService.instance.setzeGemerkt(b.id, false),
        ),
    ];

/// Hearts in the knowledge area.
Future<List<GespeicherterEintrag>> _wissen() async {
  final dienst = UnifiedKnowledgeService();
  return [
    for (final e in await dienst.getFavorites())
      GespeicherterEintrag(
        art: e.type == 'book' ? GespeichertArt.buch : GespeichertArt.wissen,
        welt: e.world,
        titel: e.title,
        unter: e.description,
        oeffnen: (c) => _seite(
            c,
            e.type == 'book'
                ? CinematicBookReaderScreen(book: e)
                : KnowledgeReaderMode(entry: e, world: e.world)),
        entfernen: () => dienst.removeFavorite(e.id),
      ),
  ];
}

/// Own passages and notes.
Future<List<GespeicherterEintrag>> _tresor() async => [
      for (final e in await Tresor.alle())
        GespeicherterEintrag(
          art: GespeichertArt.stelle,
          welt: e.welt,
          titel: e.text.isNotEmpty ? e.text : e.notiz,
          unter: [
            e.titel.isEmpty ? 'Notiz vom ${mwDatum(e.zeit)}' : e.titel,
            if (e.text.isNotEmpty && e.notiz.isNotEmpty) e.notiz,
          ].join(' · '),
          zeit: e.zeit,
          oeffnen: e.quelle.isEmpty ? null : (c) => oeffneTresorEintrag(c, e),
          entfernen: () => Tresor.entferne(e.id),
          frage: e.art == 'notiz'
              ? 'Diese Notiz löschen? Das lässt sich nicht rückgängig machen.'
              : 'Diese Stelle mit deiner Notiz löschen? Das lässt sich nicht '
                  'rückgängig machen.',
        ),
    ];

/// Bookmarks inside the complete books.
Future<List<GespeicherterEintrag>> _zeichen() async => [
      for (final b in buchKatalog)
        for (final m in await BuecherService.instance.lesezeichen(b.id))
          GespeicherterEintrag(
            art: GespeichertArt.stelle,
            welt: b.welt,
            titel: m.text,
            unter: 'Lesezeichen in „${b.titel}“',
            oeffnen: (c) => _seite(c, Leser(b, start: m.stelle)),
            entfernen: () async {
              await BuecherService.instance.aendereLesezeichen(b.id, weg: [m]);
            },
          ),
    ];

final _uuid = RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-');

/// The article behind a favourite. Older ones carry it only as their id.
String? _artikelId(Favorite f) {
  final id = f.metadata?['article_id'];
  if (id != null) return '$id';
  return f.type == FavoriteType.research && _uuid.hasMatch(f.id) ? f.id : null;
}

/// Hearts at articles, sources and tools, bookmarks of places.
Future<List<GespeicherterEintrag>> _favoriten() async {
  await FavoritesService.init();
  final liste = [...FavoritesService.getAllFavorites()]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return [for (final f in liste) _favorit(f)];
}

GespeicherterEintrag _favorit(Favorite f) {
  final artikel = _artikelId(f);
  final uri = Uri.tryParse(f.url ?? '');
  final (welt, art) = favoritEinordnen(f.id, f.metadata,
      istArtikel: f.type == FavoriteType.research || artikel != null);
  final lat = (f.metadata?['lat'] as num?)?.toDouble();
  final lon = (f.metadata?['lng'] as num?)?.toDouble();
  return GespeicherterEintrag(
    art: art,
    welt: welt,
    titel: f.title,
    unter: f.description ?? '',
    zeit: f.createdAt,
    oeffnen: (c) async {
      if (art == GespeichertArt.ort) {
        return _seite(
            c, UnifiedWorldMapScreen(world: welt, lat: lat, lon: lon));
      }
      if (art == GespeichertArt.werkzeug) {
        final alt = f.id.substring('spirit_tool_'.length);
        final name = kMovedSpiritTools[alt] ?? alt;
        if (kSpiritToolInfo.containsKey(name)) {
          openSpiritTool?.call(c, name);
        } else if (!await appSuche.oeffne(
                c, 'werkzeug', 'energie/spirit/$name') &&
            c.mounted) {
          // Tools that moved to another world open from there.
          mwMeldung(c, 'Dieses Werkzeug gibt es nicht mehr.');
        }
        return;
      }
      if (uri != null && uri.hasScheme) return _imNetz(c, uri);
      return _seite(
          c,
          artikel == null
              ? KaninchenbauScreen(initialTopic: f.title)
              : WissenArtikelScreen(
                  id: artikel,
                  titel: f.title,
                  welt: welt.isEmpty ? 'materie' : welt,
                ));
    },
    entfernen: () => FavoritesService.deleteFavorite(f.id),
  );
}

Future<void> _ausListe(String key, String wert) async {
  final p = await SharedPreferences.getInstance();
  await p.setStringList(key, [
    for (final x in p.getStringList(key) ?? const <String>[])
      if (x != wert) x,
  ]);
  MitnahmeSignal.melde();
}

/// Marked in "Heilige Symbole".
Future<List<GespeicherterEintrag>> _symbole() async {
  const key = 'sacred_symbols_bookmarks';
  final p = await SharedPreferences.getInstance();
  return [
    for (final name in p.getStringList(key) ?? const <String>[])
      GespeicherterEintrag(
        art: GespeichertArt.wissen,
        welt: 'energie',
        titel: name,
        unter: 'Heilige Symbole',
        oeffnen: (c) => _seite(c, const SacredSymbolsScreen()),
        entfernen: () => _ausListe(key, name),
      ),
  ];
}

/// Addresses marked in "Weitere Quellen" of the research.
Future<List<GespeicherterEintrag>> _recherche() async {
  const key = 'research_bookmarks_v1';
  final p = await SharedPreferences.getInstance();
  return [
    for (final url in p.getStringList(key) ?? const <String>[])
      if (Uri.tryParse(url) case final Uri uri when uri.host.isNotEmpty)
        GespeicherterEintrag(
          art: GespeichertArt.quelle,
          welt: 'materie',
          titel: uri.host.replaceFirst('www.', ''),
          unter: 'Quelle für die Recherche',
          oeffnen: (c) => _imNetz(c, uri),
          entfernen: () => _ausListe(key, url),
        ),
  ];
}

Future<List<GespeicherterEintrag>> _beitraege() async {
  final p = await SharedPreferences.getInstance();
  final out = <GespeicherterEintrag>[];
  for (final w in kWelten) {
    final key = '${w}_bookmarks';
    final ids = p.getStringList(key) ?? const <String>[];
    if (ids.isEmpty) continue;
    final posts = await CommunityService()
        .fetchPostsByIds(ids, worldType: WorldType.values.byName(w));
    for (final b in posts) {
      out.add(GespeicherterEintrag(
        art: GespeichertArt.beitrag,
        welt: w,
        titel: b.content.trim().isEmpty ? 'Beitrag mit Bild' : b.content,
        unter: 'Von ${b.authorUsername}',
        zeit: b.createdAt,
        oeffnen: (c) => _seite(c,
            WorldPostsScreen(world: weltAus(w), postId: b.id, ownPage: true)),
        entfernen: () => _ausListe(key, b.id),
      ));
    }
  }
  return out;
}

/// Cases of the research, kept at the account.
Future<List<GespeicherterEintrag>> _faelle() async => [
      for (final t in await SavedThreadsService.instance.listMyThreads())
        GespeicherterEintrag(
          art: GespeichertArt.fall,
          welt: 'materie',
          titel: t.topic,
          unter: [
            if ((t.notes ?? '').isNotEmpty) t.notes!,
            'Vom ${mwDatum(t.createdAt.toLocal())}',
          ].join(' · '),
          worte: t.path.join(' '),
          zeit: t.createdAt,
          oeffnen: (c) => _seite(c, KaninchenbauScreen(initialTopic: t.topic)),
          entfernen: () async {
            if (!await SavedThreadsService.instance.deleteThread(t.id)) {
              throw Exception('case not deleted');
            }
          },
          frage: '„${t.topic}“ wirklich löschen?',
        ),
    ];
