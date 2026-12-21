// What the search asks the server. Every function throws when the server does
// not answer; the search then names the group that is missing.

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/shared/book_detail_screen.dart';
import '../../screens/shared/knowledge_reader_mode.dart';
import '../../screens/shared/mediathek_screen.dart';
import '../../screens/shared/vier_linsen_screen.dart';
import '../../screens/shared/welt_live_chat_screen.dart';
import '../../screens/shared/world_posts_screen.dart';
import '../../screens/ursprung/ursprung_lesson_screen.dart';
import '../../screens/ursprung/ursprung_timeline_screen.dart';
import '../../screens/vorhang/vorhang_lesson_screen.dart';
import '../../screens/wissen/cinematic_book_reader_screen.dart';
import '../../screens/wissen/wissen_ort.dart';
import '../../theme/wb_cinematic_tokens.dart' show WBWorld;
import '../../widgets/user_quick_profile_sheet.dart';
import '../archive_video_service.dart';
import '../cross_world_topics_service.dart';
import '../live_room.dart' show worldNames;
import '../unified_knowledge_service.dart';
import 'app_suche.dart';
import '../../widgets/vorhang_lektionen.dart' show weltDerLektion;
import 'app_suche_live.dart';
import 'app_suche_quellen.dart' show mitWelt, suchSeite;

List<SuchQuelle> netzQuellen() => [
      const NetzQuelle(
        id: 'artikel_app',
        name: 'Artikel',
        icon: Icons.article_outlined,
        frage: _appArtikel,
      ),
      const NetzQuelle(
        id: 'artikel',
        name: 'Neue Artikel',
        icon: Icons.newspaper,
        frage: _artikel,
      ),
      NetzQuelle(
        id: 'vorhang_modul',
        name: 'Lektionen in Vorhang und Energie',
        icon: Icons.school_rounded,
        frage: (q) => _module(
          'vorhang_modules',
          'vorhang',
          q,
          (code) => VorhangLessonScreen(moduleCode: code),
        ),
      ),
      NetzQuelle(
        id: 'ursprung_modul',
        name: 'Lektionen im Ursprung',
        icon: Icons.school_rounded,
        frage: (q) => _module(
          'ursprung_modules',
          'ursprung',
          q,
          (code) => UrsprungLessonScreen(moduleCode: code),
        ),
      ),
      const NetzQuelle(
        id: 'originalquelle',
        name: 'Originalquellen',
        icon: Icons.history_edu,
        frage: _originalquellen,
      ),
      GeladeneQuelle(
        id: 'zeitleiste',
        name: 'Zeitleiste',
        icon: Icons.timeline,
        laden: _zeitleiste,
      ),
      GeladeneQuelle(
        id: 'thema',
        name: 'Ein Thema, vier Blickwinkel',
        icon: Icons.hub_outlined,
        laden: _themen,
      ),
      const NetzQuelle(
        id: 'video',
        name: 'Videos',
        icon: Icons.play_circle_outline,
        frage: _videos,
      ),
      NetzQuelle(
        id: 'live',
        name: 'Live-Termine und Untertitel',
        icon: Icons.schedule_rounded,
        hoechstens: 6,
        frage: (q) => liveSuche(suchMuster(q), q, chat: chatDerWelt),
      ),
      const NetzQuelle(
        id: 'beitrag',
        name: 'Beiträge',
        icon: Icons.forum_outlined,
        hoechstens: 4,
        frage: _beitraege,
      ),
      const NetzQuelle(
        id: 'nachricht',
        name: 'Nachrichten im Chat',
        icon: Icons.chat_bubble_outline,
        hoechstens: 4,
        frage: _nachrichten,
      ),
      const NetzQuelle(
        id: 'mitglied',
        name: 'Mitglieder',
        icon: Icons.person_outline,
        hoechstens: 4,
        frage: _mitglieder,
      ),
    ];

/// Chat of one world.
Widget chatDerWelt(String welt) => switch (welt) {
      'energie' => const WeltLiveChatScreen(world: WBWorld.energie),
      'vorhang' => const WeltLiveChatScreen(world: WBWorld.vorhang),
      'ursprung' => const WeltLiveChatScreen(world: WBWorld.ursprung),
      _ => const WeltLiveChatScreen(world: WBWorld.materie),
    };

SupabaseClient get _db => Supabase.instance.client;

/// Letters, numbers and spaces only, so nothing can change the filter.
/// Empty when there is nothing left to ask for.
String suchMuster(String eingabe) {
  final worte =
      eingabe.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
  return worte.length < 2 ? '' : '%${worte.replaceAll(' ', '%')}%';
}

String _s(Object? v) => v?.toString() ?? '';

/// Part of [text] around the first searched word.
String auszug(String text, String eingabe, {int laenge = 90}) {
  final glatt = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (glatt.length <= laenge) return glatt;
  final wort = eingabe.trim().split(RegExp(r'\s+')).first.toLowerCase();
  final i = glatt.toLowerCase().indexOf(wort);
  var von = i < 30 ? 0 : i - 25;
  if (von > 0) von = glatt.indexOf(' ', von) + 1;
  final bis = von + laenge < glatt.length ? von + laenge : glatt.length;
  return '${von > 0 ? '… ' : ''}${glatt.substring(von, bis).trim()}'
      '${bis < glatt.length ? ' …' : ''}';
}

/// Hits in the title first, the others in the order of the server.
List<SuchTreffer> _titelZuerst(List<SuchTreffer> alle, String q) {
  final vorn = ordneTreffer(alle, q);
  return [
    ...vorn,
    for (final t in alle)
      if (!vorn.contains(t)) t,
  ];
}

Future<List<SuchTreffer>> _appArtikel(String q) async => _titelZuerst([
      // Articles of the team come from [_artikel], not twice.
      for (final e in (await UnifiedKnowledgeService().search(q))
          .where((e) => !UnifiedKnowledgeService.istOnlineArtikel(e.id))
          .take(30))
        SuchTreffer(
          id: e.id,
          titel: e.title,
          untertitel: mitWelt(e.world, e.description),
          welt: e.world,
          oeffnen: suchSeite(
            () => e.type == 'book'
                ? CinematicBookReaderScreen(book: e)
                : KnowledgeReaderMode(entry: e, world: e.world),
          ),
        ),
    ], q);

Future<List<SuchTreffer>> _artikel(String q) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from('articles')
      .select('id,title,world,category')
      .eq('is_published', true)
      .or('title.ilike.$like,content.ilike.$like')
      .limit(20);
  return _titelZuerst([
    for (final r in rows)
      SuchTreffer(
        id: _s(r['id']),
        titel: _s(r['title']),
        untertitel: mitWelt(_s(r['world']), 'Artikel'),
        welt: _s(r['world']),
        oeffnen: suchSeite(
          () => WissenArtikelScreen(
            id: _s(r['id']),
            titel: _s(r['title']),
            welt: _s(r['world']),
          ),
        ),
      ),
  ], q);
}

/// Lessons about the shadow stand in Energie.
String _weltDesModuls(String welt, String code) =>
    welt == 'vorhang' ? weltDerLektion(code).name : welt;

Future<List<SuchTreffer>> _module(
  String tabelle,
  String welt,
  String q,
  Widget Function(String code) seite,
) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from(tabelle)
      .select('module_code,title,subtitle')
      .or(
        'title.ilike.$like,subtitle.ilike.$like,'
        'theory_content.ilike.$like,module_code.ilike.$like',
      )
      .order('module_code', ascending: true)
      .limit(20);
  return _titelZuerst([
    for (final r in rows)
      SuchTreffer(
        id: _s(r['module_code']),
        titel: _s(r['title']),
        untertitel: mitWelt(
          _weltDesModuls(welt, _s(r['module_code'])),
          _s(r['subtitle']).isEmpty
              ? 'Lektion ${_s(r['module_code'])}'
              : _s(r['subtitle']),
        ),
        welt: _weltDesModuls(welt, _s(r['module_code'])),
        oeffnen: suchSeite(() => seite(_s(r['module_code']))),
      ),
  ], q);
}

Future<List<SuchTreffer>> _originalquellen(String q) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from('bibliothek_books')
      .select()
      .or('title.ilike.$like,author.ilike.$like,summary.ilike.$like')
      .order('title', ascending: true)
      .limit(24);
  return _titelZuerst([
    for (final r in rows)
      SuchTreffer(
        id: _s(r['id']),
        titel: _s(r['title']),
        untertitel: mitWelt('ursprung', 'Quelle von ${_s(r['author'])}'),
        welt: 'ursprung',
        oeffnen: suchSeite(
          () => BookDetailScreen(book: Map<String, dynamic>.from(r)),
        ),
      ),
  ], q);
}

Future<List<SuchTreffer>> _zeitleiste() async {
  final rows = await _db
      .from('ursprung_timeline')
      .select('slug,title,year_label,summary,details')
      .order('sort_order', ascending: true);
  return [
    for (final r in rows)
      SuchTreffer(
        id: _s(r['slug']),
        titel: _s(r['title']),
        untertitel: mitWelt('ursprung', 'Zeitleiste, ${_s(r['year_label'])}'),
        welt: 'ursprung',
        worte: '${_s(r['summary'])} ${_s(r['details'])}',
        oeffnen: suchSeite(() => UrsprungTimelineScreen(slug: _s(r['slug']))),
      ),
  ];
}

Future<List<SuchTreffer>> _themen() async {
  final rows = await _db
      .from('cross_world_topics')
      .select()
      .order('sort_order', ascending: true);
  final themen = [
    for (final r in rows)
      CrossWorldTopic.fromJson(Map<String, dynamic>.from(r)),
  ];
  return [
    for (final t in themen)
      SuchTreffer(
        id: t.slug,
        titel: t.title,
        untertitel: 'Alle vier Welten · ${t.subtitle ?? ''}',
        welt: '',
        worte: t.lenses.values.join(' '),
        oeffnen: suchSeite(() => VierLinsenScreen(topic: t)),
      ),
  ];
}

Future<List<SuchTreffer>> _videos(String q) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from('archive_videos')
      .select()
      .eq('status', 'confirmed')
      .or('youtube_title.ilike.$like,raw_title.ilike.$like')
      .order('created_at', ascending: false)
      .limit(30);
  final videos = [
    for (final r in rows) ArchiveVideo.fromJson(Map<String, dynamic>.from(r)),
  ];
  return [
    for (final v in videos)
      SuchTreffer(
        id: v.id,
        titel: v.title,
        untertitel: mitWelt(v.worlds.isEmpty ? '' : v.worlds.first, 'Video'),
        welt: v.worlds.isEmpty ? '' : v.worlds.first,
        oeffnen: suchSeite(
          () => ArchivVideoScreen(video: v, primary: const Color(0xFFEBBE3A)),
        ),
      ),
  ];
}

Future<List<SuchTreffer>> _beitraege(String q) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from('community_posts')
      .select('id,content,world')
      .ilike('content', like)
      .order('created_at', ascending: false)
      .limit(20);
  return [
    for (final r in rows)
      SuchTreffer(
        id: _s(r['id']),
        titel: auszug(_s(r['content']), q),
        untertitel: mitWelt(_s(r['world']), 'Beitrag'),
        welt: _s(r['world']),
        oeffnen: suchSeite(
          () => WorldPostsScreen(
            world: weltAus(_s(r['world'])),
            postId: _s(r['id']),
            ownPage: true,
          ),
        ),
      ),
  ];
}

Future<List<SuchTreffer>> _nachrichten(String q) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from('chat_messages')
      .select('id,username,message,room_id')
      .ilike('message', like)
      .eq('is_deleted', false)
      .order('created_at', ascending: false)
      .limit(20);
  return [
    for (final r in rows)
      SuchTreffer(
        id: _s(r['id']),
        titel: auszug(_s(r['message']), q),
        untertitel: mitWelt(
          weltDesRaums(_s(r['room_id'])),
          'Nachricht von ${_s(r['username'])}',
        ),
        welt: weltDesRaums(_s(r['room_id'])),
        oeffnen: suchSeite(() => chatDerWelt(weltDesRaums(_s(r['room_id'])))),
      ),
  ];
}

/// Room names begin with their world, "materie-recherche" for example.
String weltDesRaums(String raum) {
  for (final w in worldNames.keys) {
    if (raum.startsWith(w)) return w;
  }
  return '';
}

Future<List<SuchTreffer>> _mitglieder(String q) async {
  final like = suchMuster(q);
  if (like.isEmpty) return const [];
  final rows = await _db
      .from('profiles')
      .select('username,display_name,avatar_url')
      .or('username.ilike.$like,display_name.ilike.$like')
      .limit(12);
  return [
    for (final r in rows)
      if (_s(r['username']).isNotEmpty)
        SuchTreffer(
          id: _s(r['username']),
          titel: _s(r['display_name']).isEmpty
              ? _s(r['username'])
              : _s(r['display_name']),
          untertitel: 'Mitglied · ${_s(r['username'])}',
          welt: '',
          oeffnen: (context) => UserQuickProfileSheet.show(
            context,
            username: _s(r['username']),
            avatarUrl: r['avatar_url'] as String?,
            displayName: r['display_name'] as String?,
          ),
        ),
  ];
}
