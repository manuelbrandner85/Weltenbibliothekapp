// One message of the notification list: what it is, which world it belongs to
// and what a tap opens. The list in the app and the notification on the phone
// use the same function, so both lead to the same place.

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/energie/spirit_tab_modern.dart'
    show oeffneSpiritWerkzeug;
import '../../screens/freunde/direkt_chat_screen.dart';
import '../../screens/freunde/freunde_screen.dart';
import '../../screens/materie/recherche_tief/beobachten_screen.dart';
import '../../screens/materie/tresor/tresor_screen.dart';
import '../../screens/mein_wissen/forschungsraeume_screen.dart';
import '../../screens/mein_wissen/themen_wache_screen.dart';
import '../../screens/shared/guild_detail_screen.dart';
import '../../screens/shared/mediathek_screen.dart';
import '../../screens/shared/private_rooms_screen.dart';
import '../../screens/shared/world_admin_dashboard.dart';
import '../../screens/shared/world_posts_screen.dart';
import '../../screens/wissen/wissen_ort.dart';
import '../../widgets/user_quick_profile_sheet.dart';
import '../../widgets/werkstatt/werkstatt_auftrag_ansicht.dart';
import '../app_suche/app_suche_netz.dart';
import '../app_suche/app_suche_quellen.dart';
import '../chat/friend_service.dart';
import '../chat/private_room_service.dart';
import '../live_room.dart';
import '../spirit_erinnerungen.dart' show SpiritErinnerungen;
import '../tresor_service.dart';
import 'neues_im_bestand.dart';

/// [data] is the map of the server, title and text are only used for the list.
class Mitteilung {
  const Mitteilung(this.zeile);

  final Map<String, dynamic> zeile;

  Map<String, dynamic> get data => zeile['data'] is Map
      ? Map<String, dynamic>.from(zeile['data'] as Map)
      : const {};

  String get id => '${zeile['id'] ?? ''}';

  /// The server keeps the exact kind in data, the column only knows a few.
  String get art => '${data['type'] ?? zeile['type'] ?? ''}';

  String get welt => weltDerMitteilung(data);

  bool get gelesen => zeile['read_at'] != null || zeile['is_read'] == true;

  /// Notes such as "system" only say something and lead nowhere.
  bool get hatZiel =>
      istZiel('${data['deeplink'] ?? ''}') ||
      (artName != 'Hinweis' && artName != 'Nachricht');

  /// Kept on this phone, not on the server.
  bool get lokal => id.startsWith(NeuesImBestand.vorsilbe);

  String get titel {
    final t = ohneSymbole('${zeile['title'] ?? ''}');
    return switch (art) {
      'follow' => 'Jemand folgt dir',
      'achievement' => 'Erfolg erreicht',
      'like' => 'Gefällt jemandem',
      _ => t.isEmpty ? artName : t,
    };
  }

  String get text => ohneSymbole('${zeile['body'] ?? zeile['message'] ?? ''}');

  DateTime? get wann =>
      DateTime.tryParse('${zeile['created_at'] ?? ''}')?.toLocal();

  String get artName => switch (art) {
        'chat_message' || 'message' => 'Nachricht',
        'dm_message' => 'Direktnachricht',
        'friend_ask' => 'Freundschaftsanfrage',
        'friend_yes' => 'Neuer Freund',
        'call_incoming' || 'call_cancel' => 'Anruf',
        'mention' => 'Erwähnung',
        'reply' => 'Antwort',
        'comment' => 'Kommentar',
        'like' => 'Gefällt mir',
        'follow' => 'Folgt dir',
        'achievement' || 'xp' => 'Erfolg',
        'new_article' => 'Neuer Artikel',
        'research_watch' => 'Beobachtetes Thema',
        'research_room' => 'Forschungsraum',
        'livekit_invite' ||
        'voice_join' ||
        'voice_started' ||
        'private_live' =>
          'Livestream',
        'live_reminder' => 'Termin',
        'werkstatt' => 'Werkstatt',
        'tresor' => 'Neu im Tresor',
        'tresor_anfrage' => 'Anfrage zum Tresor',
        'tresor_antwort' => 'Antwort zum Tresor',
        'neu_buch' => 'Neues Buch',
        'neu_akte' => 'Neue Akte',
        'neu_ort' => 'Neuer Ort',
        'neu_video' => 'Neues Video',
        _ => 'Hinweis',
      };

  IconData get icon => switch (art) {
        'chat_message' ||
        'message' ||
        'dm_message' =>
          Icons.chat_bubble_outline,
        'friend_ask' || 'friend_yes' => Icons.person_add_rounded,
        'call_incoming' || 'call_cancel' => Icons.phone_in_talk_rounded,
        'mention' => Icons.alternate_email_rounded,
        'reply' => Icons.forum_outlined,
        'comment' => Icons.forum_outlined,
        'like' => Icons.favorite_border,
        'follow' => Icons.person_outline,
        'achievement' || 'xp' => Icons.emoji_events_rounded,
        'new_article' => Icons.article_outlined,
        'research_watch' => Icons.search_rounded,
        'research_room' => Icons.groups,
        'livekit_invite' ||
        'voice_join' ||
        'voice_started' ||
        'private_live' ||
        'live_reminder' =>
          Icons.sensors_rounded,
        'werkstatt' => Icons.construction_rounded,
        'tresor' || 'tresor_anfrage' => Icons.lock_rounded,
        'tresor_antwort' => Icons.lock_open_rounded,
        'neu_buch' => Icons.menu_book_rounded,
        'neu_akte' => Icons.folder_open_rounded,
        'neu_ort' => Icons.place_outlined,
        'neu_video' => Icons.play_circle_outline,
        _ => Icons.info_outline,
      };
}

/// Titles of the server begin with small pictures. The list has its own.
String ohneSymbole(String s) => s
    .replaceAll(
        RegExp(
            '[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2190}-\u{21FF}'
            '\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
            unicode: true),
        '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// World named by the message itself or by its chat room. Empty if unknown.
String weltDerMitteilung(Map<String, dynamic> data) {
  final w = '${data['world'] ?? ''}';
  if (worldNames.containsKey(w)) return w;
  return weltDesRaums('${data['room_id'] ?? data['roomId'] ?? ''}');
}

const _zielArten = {'chat', 'live', 'videos'};

/// A place the team may choose for a message: 'chat/energie', 'live/vorhang',
/// 'videos/materie' or 'erfolge'.
bool istZiel(String ziel) {
  final teile = ziel.split('/');
  return ziel == 'erfolge' ||
      (teile.length == 2 &&
          _zielArten.contains(teile[0]) &&
          worldNames.containsKey(teile[1]));
}

Future<bool> oeffneZiel(BuildContext context, String ziel) async {
  if (!istZiel(ziel)) return false;
  final nav = Navigator.of(context);
  if (ziel == 'erfolge') {
    await nav.pushNamed('/achievements');
    return true;
  }
  final art = ziel.split('/').first, welt = ziel.split('/').last;
  if (art == 'live') {
    await openLive(context, welt);
    return true;
  }
  await nav.push<void>(MaterialPageRoute(
      builder: (_) =>
          art == 'chat' ? chatDerWelt(welt) : MediathekScreen(world: welt)));
  return true;
}

/// Opens what a message is about. False when there is nothing to open.
Future<bool> oeffneMitteilung(
    BuildContext context, Map<String, dynamic> data) async {
  final nav = Navigator.of(context);
  final route = '${data['route'] ?? ''}';
  if (route.startsWith(SpiritErinnerungen.werkzeugPrefix)) {
    await oeffneSpiritWerkzeug(
        context, route.substring(SpiritErinnerungen.werkzeugPrefix.length));
    return true;
  }
  if (route.isNotEmpty) {
    await nav.pushNamed(route);
    return true;
  }
  if (istZiel('${data['deeplink'] ?? ''}')) {
    return oeffneZiel(context, '${data['deeplink']}');
  }
  Future<bool> seite(Widget w) async {
    await nav.push<void>(MaterialPageRoute(builder: (_) => w));
    return true;
  }

  final art = '${data['type'] ?? ''}';
  final welt = weltDerMitteilung(data);
  switch (art) {
    case 'livekit_invite':
    case 'live_reminder':
    case 'voice_join':
    case 'voice_started':
      if (welt.isEmpty) return false;
      await openLive(context, welt);
      return true;
    case 'private_live':
      final id = '${data['room_id'] ?? ''}';
      return id.isEmpty
          ? false
          : seite(PrivateRoomChatScreen(
              room: PrivateRoom(
                id: id,
                name: 'Privater Raum',
                world: welt.isEmpty ? 'materie' : welt,
                members: const [],
              ),
            ));
    case 'chat_message':
    case 'mention':
    case 'reply':
      return welt.isEmpty ? false : seite(chatDerWelt(welt));
    case 'dm_message':
      final chat = '${data['chat_id'] ?? ''}';
      if (chat.isEmpty)
        return seite(const FreundeScreen(tab: FreundeTab.chats));
      // Already on screen: nothing to open twice.
      if (FriendService.openChat == chat) return true;
      return seite(DirektChatScreen(
          // Name from the notice; the first load brings the rest.
          chat: DirectChat(
              id: chat,
              other: FriendPerson(
                  id: '${data['person_id'] ?? ''}',
                  name: '${data['title'] ?? 'Chat'}'))));
    case 'friend_ask':
      return seite(const FreundeScreen(tab: FreundeTab.anfragen));
    case 'friend_yes':
      return seite(const FreundeScreen(tab: FreundeTab.freunde));
    case 'call_incoming':
    case 'call_cancel':
    case 'call_missed':
      return seite(const FreundeScreen(tab: FreundeTab.anrufe));
    case 'achievement':
      await nav.pushNamed('/achievements');
      return true;
    case 'research_watch':
      return seite(data['kind'] == 'bibliothek'
          ? const ThemenWacheScreen()
          : const BeobachtenScreen());
    case 'research_room':
      return seite(const ForschungsraeumeScreen());
    case 'werkstatt':
      final id = '${data['request_id'] ?? ''}';
      return id.isEmpty ? false : seite(WerkstattAuftragScreen(id: id));
    case 'new_article':
      final id = '${data['article_id'] ?? ''}';
      return id.isEmpty
          ? false
          : seite(WissenArtikelScreen(id: id, welt: welt));
    case 'like':
    case 'comment':
      if ('${data['post_id'] ?? ''}'.isNotEmpty) {
        final id = '${data['post_id']}';
        final w = await _weltDesBeitrags(id);
        return w.isEmpty
            ? false
            : seite(
                WorldPostsScreen(world: weltAus(w), postId: id, ownPage: true));
      }
      final id = '${data['article_id'] ?? ''}';
      return id.isEmpty
          ? false
          : seite(WissenArtikelScreen(id: id, welt: welt));
    case 'guild':
      final id = '${data['guild_id'] ?? ''}';
      return id.isEmpty ? false : seite(GuildDetailScreen(guildId: id));
    case 'follow':
      final name = '${data['follower_name'] ?? ''}';
      if (name.isEmpty) return false;
      await UserQuickProfileSheet.show(context, username: name);
      return true;
    case 'tresor':
      final akte = await TresorService.instance
          .akteFuerHinweis('${data['entry_id'] ?? ''}');
      return akte == null ? false : seite(TresorAkteScreen(akte));
    case 'tresor_anfrage':
      return seite(
          const WorldAdminDashboard(world: 'materie', initialTarget: 'tresor'));
    case 'tresor_antwort':
      return seite(const TresorScreen());
    case 'neu_buch':
    case 'neu_akte':
    case 'neu_ort':
    case 'neu_video':
      return oeffneNeues(context, data);
    default:
      return false;
  }
}

Future<String> _weltDesBeitrags(String id) async {
  try {
    final r = await Supabase.instance.client
        .from('community_posts')
        .select('world')
        .eq('id', id)
        .maybeSingle();
    final w = '${r?['world'] ?? ''}';
    return weltName(w).isEmpty ? '' : w;
  } catch (e) {
    debugPrint('Welt des Beitrags: $e');
    return '';
  }
}
