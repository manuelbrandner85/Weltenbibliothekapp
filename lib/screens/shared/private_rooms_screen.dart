// Private chat rooms: list of my rooms, open invitations (accept or
// decline), a new room with invited people and the chat of one room. Nobody
// is added without saying yes; only members and the main admin see a room;
// messages disappear after 6 hours like in the live chat.

import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/chat/chat_image_pick.dart';
import '../../services/chat/chat_merge.dart';
import '../../services/chat/chat_theme_service.dart';
import '../../services/chat/private_room_service.dart';
import '../../services/chat/user_block_service.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/live_room.dart' show openPrivateLive;
import '../../services/live_tools.dart' show privateLevelName;
import '../../services/voice_message_sender.dart';
import '../../widgets/android_voice_recorder.dart';
import '../../widgets/chat/chat_atmosphere_background.dart';
import '../../widgets/chat/chat_avatar.dart';
import '../../widgets/chat/chat_floating_bar.dart';
import '../../widgets/chat/chat_message_bubble.dart';
import '../../widgets/chat/chat_reply_quote.dart';
import '../../widgets/chat/chat_scroll.dart';
import '../../widgets/chat/chat_world_style.dart';
import '../../widgets/chat/voice_send_status_bar.dart';
import '../calls/call_people_sheet.dart';
import '../../widgets/restriction_gate.dart';
import '../../services/restriction_guard.dart';

String? _myId() {
  try {
    return Supabase.instance.client.auth.currentUser?.id;
  } catch (_) {
    return null;
  }
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Opens the room list, or a new room with [startWith] when given.
Future<void> openPrivateRooms(
  BuildContext context, {
  required String world,
  PrivateRoomMember? startWith,
}) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PrivateRoomsScreen(world: world, startWith: startWith),
  ));
}

class PrivateRoomsScreen extends StatefulWidget {
  const PrivateRoomsScreen({
    super.key,
    required this.world,
    this.startWith,
    this.service,
    this.embedded = false,
  });

  final String world;
  final PrivateRoomMember? startWith;
  final PrivateRoomService? service;

  /// Shown as a tab of the community page: no own title bar.
  final bool embedded;

  @override
  State<PrivateRoomsScreen> createState() => _PrivateRoomsScreenState();
}

class _PrivateRoomsScreenState extends State<PrivateRoomsScreen> {
  PrivateRoomService get _svc => widget.service ?? PrivateRoomService.instance;
  ChatWorldStyle get _style => ChatWorldStyle.byName(widget.world);

  List<PrivateRoom> _rooms = const [];

  /// Only for the main admin: rooms of other people.
  List<PrivateRoom> _others = const [];
  String? _serverMe;
  String? get _me => _serverMe ?? _myId();
  List<PrivateRoomInvitation> _invites = const [];
  final Set<String> _answering = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    UserBlockService.instance.load().ignore();
    _load();
    if (widget.startWith != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _create(preset: [widget.startWith!]);
      });
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final all = await _svc.overview();
      List<PrivateRoomInvitation> invites = const [];
      try {
        invites = await _svc.invitations();
      } on PrivateRoomError catch (_) {/* rooms still show */}
      if (!mounted) return;
      setState(() {
        _rooms = all.mine;
        _others = all.others;
        _serverMe = all.me;
        _invites = invites;
        _loading = false;
      });
    } on PrivateRoomError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _create({List<PrivateRoomMember> preset = const []}) async {
    final nameCtrl = TextEditingController(
        text: preset.length == 1 ? 'Mit ${preset.first.name}' : '');
    final people = <PrivateRoomMember>[...preset];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: _style.pageTone,
          title: const Text('Neuer privater Raum',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: preset.isEmpty,
                maxLength: 60,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Name des Raums',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final p in people)
                  InputChip(
                    label: Text(p.name),
                    onDeleted: () => setD(() => people.remove(p)),
                    deleteButtonTooltipMessage: '${p.name} entfernen',
                  ),
              ]),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showCallPeopleSheet(ctx,
                      title: 'Wer darf in den Raum?',
                      exclude: {
                        ...people.map((p) => p.id),
                        if (_myId() != null) _myId()!,
                      });
                  if (picked == null) return;
                  setD(() {
                    for (final m in picked) {
                      if (!people.any((p) => p.id == m.id)) {
                        people.add(PrivateRoomMember(
                            id: m.id, name: m.name, avatar: m.avatar));
                      }
                    }
                  });
                },
                icon: const Icon(Icons.person_add_rounded),
                label: const Text('Personen einladen'),
              ),
              const Text(
                'Eingeladene bekommen eine Einladung und entscheiden selbst. '
                'Den Raum sehen nur, wer annimmt, und der Haupt-Admin. '
                'Nachrichten verschwinden nach 6 Stunden.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Anlegen')),
          ],
        ),
      ),
    );
    final name = nameCtrl.text.trim();
    if (ok != true || !mounted) return;
    if (name.isEmpty) {
      _toast(context, 'Bitte gib dem Raum einen Namen.');
      return;
    }
    try {
      final room = await _svc.create(
          name, widget.world, people.map((p) => p.id).toList());
      if (!mounted) return;
      await _open(room);
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    }
  }

  Future<void> _answer(PrivateRoomInvitation inv, bool accept) async {
    setState(() => _answering.add(inv.roomId));
    try {
      final room = await _svc.respond(inv.roomId, accept: accept);
      if (!mounted) return;
      setState(() =>
          _invites = _invites.where((i) => i.roomId != inv.roomId).toList());
      if (accept && room != null) {
        await _open(room);
      } else {
        _toast(context, 'Einladung abgelehnt.');
      }
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    } finally {
      if (mounted) setState(() => _answering.remove(inv.roomId));
    }
  }

  Widget _inviteCard(PrivateRoomInvitation inv) {
    final rs = ChatWorldStyle.byName(inv.world);
    final busy = _answering.contains(inv.roomId);
    return Container(
      decoration: BoxDecoration(
        color: rs.otherBubble,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: rs.accent.withValues(alpha: 0.7)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ChatAvatar(
              name: inv.invitedBy,
              style: rs,
              imageUrl: inv.invitedByAvatar,
              size: 42),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(inv.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              Text('${inv.invitedBy} lädt dich ein · ${inv.members} im Raum',
                  style: TextStyle(color: rs.nameColor, fontSize: 14)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton(
            onPressed: busy ? null : () => _answer(inv, false),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            child: const Text('Ablehnen'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: busy ? null : () => _answer(inv, true),
            style: FilledButton.styleFrom(
              backgroundColor: rs.ownBubble.first,
              foregroundColor: Colors.white,
            ),
            child: const Text('Annehmen'),
          ),
        ]),
      ]),
    );
  }

  Future<void> _open(PrivateRoom room) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PrivateRoomChatScreen(room: room, service: _svc),
    ));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'direct_messages',
        page: !widget.embedded,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final s = _style;
    return Scaffold(
      backgroundColor: s.pageTone,
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: s.pageTone,
              foregroundColor: Colors.white,
              title: const Text('Private Räume'),
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'private_${widget.world}',
        backgroundColor: s.ownBubble.first,
        foregroundColor: Colors.white,
        onPressed: _me == null ? null : () => _create(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Neuer Raum'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ChatAtmosphereBackground(
              style: s,
              theme: const ChatPersonalTheme(dim: 0.82, motion: false),
            ),
          ),
          _body(s),
        ],
      ),
    );
  }

  Widget _body(ChatWorldStyle s) {
    if (_me == null && !_loading) {
      return const _Notice(
          'Bitte starte die App neu, damit dein Profil angemeldet ist.');
    }
    if (_loading && _rooms.isEmpty && _others.isEmpty) {
      return const WBListLoading();
    }
    if (_error != null && _rooms.isEmpty && _others.isEmpty) {
      return _Notice(_error!, onRetry: _load);
    }
    if (_rooms.isEmpty && _invites.isEmpty && _others.isEmpty) {
      return const _Notice(
          'Noch kein privater Raum. Lege einen an und lade Menschen ein, '
          'mit denen du in Ruhe schreiben möchtest. Sie entscheiden selbst, '
          'ob sie beitreten.');
    }
    final head = <Widget>[
      if (_invites.isNotEmpty)
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 4, 4, 2),
          child: Text('Einladungen',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
        ),
      for (final inv in _invites) _inviteCard(inv),
      if ((_invites.isNotEmpty || _others.isNotEmpty) && _rooms.isNotEmpty)
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 8, 4, 2),
          child: Text('Meine Räume',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
        ),
      for (final r in _rooms) _roomCard(r),
      if (_others.isNotEmpty)
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 8, 4, 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Räume anderer',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700)),
              Text(
                  'Nur du als Haupt-Admin siehst sie. Öffnest du einen, wird '
                  'das festgehalten.',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      for (final r in _others) _roomCard(r),
    ];
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
        itemCount: head.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) => head[i],
      ),
    );
  }

  Widget _roomCard(PrivateRoom r) {
    final rs = ChatWorldStyle.byName(r.world);
    final lead = r.members.isNotEmpty ? r.members.first : null;
    return Material(
      color: rs.otherBubble,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(r),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            ChatAvatar(
              name: r.name,
              style: rs,
              imageUrl: r.members.length == 2
                  ? r.members
                      .firstWhere((m) => m.id != _me, orElse: () => lead!)
                      .avatar
                  : null,
              size: 46,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(r.isMember ? r.preview : _ownerOf(r),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 14)),
                  Text('${r.joined.length} Mitglieder',
                      style: TextStyle(color: rs.nameColor, fontSize: 13)),
                ],
              ),
            ),
            if (r.unread > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: rs.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${r.unread}',
                    semanticsLabel: '${r.unread} neue Nachrichten',
                    style: TextStyle(
                        color: rs.accent.computeLuminance() > 0.4
                            ? Colors.black
                            : Colors.white,
                        fontWeight: FontWeight.w700)),
              ),
          ]),
        ),
      ),
    );
  }

  String _ownerOf(PrivateRoom r) {
    for (final m in r.members) {
      if (m.isOwner) return 'Angelegt von ${m.name}';
    }
    return 'Ohne Ersteller';
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text, {this.onRetry});
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_rounded, color: Colors.white70, size: 40),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Nochmal versuchen'),
              ),
            ],
          ]),
        ),
      );
}

class PrivateRoomChatScreen extends StatefulWidget {
  const PrivateRoomChatScreen({super.key, required this.room, this.service});

  final PrivateRoom room;
  final PrivateRoomService? service;

  @override
  State<PrivateRoomChatScreen> createState() => _PrivateRoomChatScreenState();
}

class _PrivateRoomChatScreenState extends State<PrivateRoomChatScreen> {
  PrivateRoomService get _svc => widget.service ?? PrivateRoomService.instance;
  late PrivateRoom _room = widget.room;
  ChatWorldStyle get _style => ChatWorldStyle.byName(_room.world);

  late final _input = EntwurfController('raum_${widget.room.id}');
  final _scroll = ScrollController();
  final _api = CloudflareApiService();
  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _replyTo;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  int _live = 0;
  String? _serverMe;
  String get _me => _serverMe ?? _myId() ?? '';
  RealtimeChannel? _channel;
  Timer? _poll;

  late final VoiceMessageSender _voice = VoiceMessageSender(
    upload: (path, onProgress) => _api.uploadVoiceMessage(
      filePath: path,
      userId: _myId() ?? '',
      roomId: 'private-${_room.id}',
      realm: _room.world,
      onProgress: onProgress,
    ),
    post: (url, d) async {
      final m = await _svc.send(_room.id,
          text: '🎤 Sprachnachricht (${d.inSeconds}s)',
          type: 'voice',
          mediaUrl: url);
      _add(m, own: true);
    },
    cleanup: deleteVoiceRecording,
  );

  @override
  void initState() {
    super.initState();
    ChatThemeService.instance.load(_room.world);
    _input.addListener(() {
      if (mounted) setState(() {});
    });
    _input.laden();
    _load();
    _subscribe();
    // Safety net for missed live events and deleted messages.
    _poll =
        Timer.periodic(const Duration(seconds: 20), (_) => _load(quiet: true));
    // Live events only reach members; the main admin asks more often.
    if (!_room.isMember) {
      _poll?.cancel();
      _poll =
          Timer.periodic(const Duration(seconds: 6), (_) => _load(quiet: true));
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    final ch = _channel;
    if (ch != null) {
      Supabase.instance.client.removeChannel(ch).catchError((Object _) => '');
    }
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _subscribe() {
    try {
      _channel = Supabase.instance.client
          .channel('private-room-${_room.id}')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'private_room_messages',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'room_id',
              value: _room.id,
            ),
            callback: (payload) {
              final r = payload.newRecord;
              final sender = _room.members
                  .where((m) => m.id == '${r['profile_id']}')
                  .toList();
              _add({
                'id': r['id'],
                'room_id': r['room_id'],
                'user_id': r['profile_id'],
                'username': sender.isEmpty ? 'Mitglied' : sender.first.name,
                'avatar_url': sender.isEmpty ? null : sender.first.avatar,
                'content': r['content'],
                'message': r['content'],
                'message_type': r['message_type'],
                'media_url': r['media_url'],
                'reply_to_id': r['reply_to_id'],
                'reply_to_content': r['reply_to_content'],
                'reply_to_sender_name': r['reply_to_sender_name'],
                'created_at': r['created_at'],
              });
              if (sender.isEmpty) _load(quiet: true); // new member
            },
          )
          .subscribe();
    } catch (e) {
      if (kDebugMode) debugPrint('[PrivateRoom] realtime off: $e');
    }
  }

  /// [own]: just sent from here, so the list always goes to it.
  void _add(Map<String, dynamic> m, {bool own = false}) {
    if (!mounted) return;
    final id = m['id']?.toString();
    if (id != null && _messages.any((x) => x['id']?.toString() == id)) {
      if (own) _toEnd();
      return;
    }
    final atEnd = !_scroll.hasClients ||
        _scroll.position.pixels >= _scroll.position.maxScrollExtent - 120;
    setState(() => _messages = [..._messages, m]);
    if (own || atEnd) _toEnd();
  }

  void _toEnd() => scrollChatToEnd(_scroll);

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final page = await _svc.messages(_room.id);
      if (!mounted) return;
      final atEnd = !_scroll.hasClients || _scroll.position.extentAfter < 120;
      final merged = mergeChatMessages(_messages, page.messages, limit: 200);
      final grow = atEnd && merged.length > _messages.length;
      setState(() {
        _messages = merged;
        if (page.room != null) _room = page.room!;
        _live = page.live;
        _serverMe = page.me ?? _serverMe;
        _loading = false;
        _error = null;
      });
      if (!quiet || grow) _toEnd();
    } on PrivateRoomError catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!quiet || _messages.isEmpty) _error = e.message;
      });
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final m = await _svc.send(_room.id,
          text: text, replyTo: _replyTo?['id']?.toString());
      _input.clear();
      if (mounted) setState(() => _replyTo = null);
      _add(m, own: true);
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendImage(ImageSource source) async {
    try {
      final file = await pickChatImage(context,
          source: source, maxSide: 1600, quality: 80);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (mounted) _toast(context, 'Das Bild ist größer als 5 MB.');
        return;
      }
      if (mounted) _toast(context, 'Bild wird gesendet …');
      final res = await _api.uploadFile(
        fileBytes: bytes,
        fileName: file.name,
        contentType: 'image/jpeg',
        type: 'image',
        userId: _myId() ?? '',
      );
      final url = (res['url'] ?? res['media_url'])?.toString();
      if (url == null) throw const PrivateRoomError('Upload fehlgeschlagen');
      final m = await _svc.send(_room.id,
          text: '📷 Bild', type: 'image', mediaUrl: url);
      _add(m, own: true);
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    } catch (e) {
      if (kDebugMode) debugPrint('[PrivateRoom] image failed: $e');
      if (mounted) {
        _toast(context,
            'Das Bild konnte nicht gesendet werden. Bitte versuche es noch einmal.');
      }
    }
  }

  Future<void> _attach() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: _style.pageTone,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(Icons.image, color: _style.nameColor),
            title: const Text('Bild aus der Galerie',
                style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: Icon(Icons.photo_camera, color: _style.nameColor),
            title: const Text('Foto aufnehmen',
                style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ]),
      ),
    );
    if (source != null) await _sendImage(source);
  }

  Future<void> _voiceRecord() async {
    if (_voice.busy) {
      _toast(context, 'Die letzte Sprachnachricht wird noch gesendet.');
      return;
    }
    final rec = await showVoiceRecorderSheet(context);
    if (rec == null || !mounted) return;
    await _voice.send(rec);
  }

  Future<void> _messageActions(Map<String, dynamic> m) async {
    final author = m['user_id']?.toString() ?? '';
    final mayDelete = author == _me || _room.mayDeleteOf(author);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _style.pageTone,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(Icons.reply, color: _style.nameColor),
            title:
                const Text('Antworten', style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(ctx, 'reply'),
          ),
          ListTile(
            leading: Icon(Icons.content_copy, color: _style.nameColor),
            title: const Text('Text kopieren',
                style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(ctx, 'copy'),
          ),
          if (mayDelete)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFFF8A80)),
              title:
                  const Text('Löschen', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
        ]),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'reply') setState(() => _replyTo = m);
    if (choice == 'copy') {
      await Clipboard.setData(
          ClipboardData(text: (m['content'] ?? m['message'] ?? '').toString()));
      if (mounted) _toast(context, 'Kopiert');
    }
    if (choice == 'delete') {
      try {
        await _svc.deleteMessage(_room.id, m['id'].toString());
        if (mounted) {
          setState(() =>
              _messages = _messages.where((x) => x['id'] != m['id']).toList());
        }
      } on PrivateRoomError catch (e) {
        if (mounted) _toast(context, e.message);
      }
    }
  }

  Future<void> _invite() async {
    final picked = await showCallPeopleSheet(context,
        title: 'Wen möchtest du einladen?',
        exclude: _room.members.map((m) => m.id).toSet());
    if (picked == null || picked.isEmpty) return;
    try {
      final r = await _svc.invite(_room.id, picked.map((m) => m.id).toList());
      if (mounted) {
        setState(() => _room = r);
        _toast(
            context,
            'Einladung geschickt an ${picked.map((m) => m.name).join(', ')}. '
            'Sie treten bei, wenn sie annehmen.');
      }
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    }
  }

  Future<void> _change(Future<PrivateRoom> Function() change,
      [String? done]) async {
    try {
      final r = await change();
      if (!mounted) return;
      setState(() => _room = r);
      if (done != null) _toast(context, done);
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    }
  }

  Future<bool> _sure(String title, String text, String yes, String no) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d, false), child: Text(no)),
            FilledButton(
                onPressed: () => Navigator.pop(d, true), child: Text(yes)),
          ],
        ),
      ) ==
      true;

  Future<void> _leaveRoom() async {
    if (!await _sure(
        'Raum verlassen?',
        'Du siehst den Raum danach nicht mehr. Jemand kann dich wieder einladen.',
        'Verlassen',
        'Bleiben')) {
      return;
    }
    try {
      await _svc.leave(_room.id);
      if (mounted) Navigator.of(context).pop();
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    }
  }

  Future<void> _deleteRoom() async {
    if (!await _sure(
        'Raum löschen?',
        '„${_room.name}“ verschwindet mit allen Nachrichten für alle '
            'Mitglieder. Ein laufender Livestream endet. Das lässt sich nicht '
            'rückgängig machen.',
        'Löschen',
        'Behalten')) {
      return;
    }
    try {
      await _svc.deleteRoom(_room.id);
      if (!mounted) return;
      _toast(context, 'Der Raum ist gelöscht.');
      Navigator.of(context).pop();
    } on PrivateRoomError catch (e) {
      if (mounted) _toast(context, e.message);
    }
  }

  String? _placeOf(PrivateRoomMember m) {
    if (m.isPending) return 'eingeladen, hat noch nicht angenommen';
    if (m.isOwner) return 'hat den Raum angelegt';
    final name = privateLevelName(m.level);
    return name.isEmpty ? null : name;
  }

  Widget? _memberMenu(BuildContext sheet, PrivateRoomMember m) {
    if (m.id == _me || m.rank >= _room.myRank) return null;
    final canName = _room.canManage && !m.isPending && !m.isOwner;
    if (!canName && !_room.canModerate) return null;
    return PopupMenuButton<String>(
      tooltip: '${m.name} verwalten',
      icon: const Icon(Icons.more_vert, color: Colors.white70),
      color: _style.otherBubble,
      onSelected: (v) async {
        Navigator.pop(sheet);
        if (v == 'remove') {
          if (!await _sure(
              '${m.name} entfernen?',
              '${m.name} sieht den Raum danach nicht mehr.',
              'Entfernen',
              'Behalten')) {
            return;
          }
          await _change(() => _svc.remove(_room.id, m.id));
        } else {
          final on = v == 'mod_on';
          await _change(
              () => _svc.setModerator(_room.id, m.id, on: on),
              on
                  ? '${m.name} ist jetzt Moderator in diesem Raum.'
                  : '${m.name} ist kein Moderator mehr.');
        }
      },
      itemBuilder: (_) => [
        if (canName)
          PopupMenuItem(
            value: m.isModerator ? 'mod_off' : 'mod_on',
            enabled: m.isModerator || _room.active,
            child: Text(
                m.isModerator
                    ? 'Moderator-Rechte wegnehmen'
                    : 'Zum Moderator machen',
                style: const TextStyle(color: Colors.white)),
          ),
        const PopupMenuItem(
          value: 'remove',
          child: Text('Aus dem Raum nehmen',
              style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Future<void> _members() async {
    const red = Color(0xFFFF8A80);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _style.pageTone,
      isScrollControlled: true,
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
            child: Text('Mitglieder',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
          ),
          for (final m in _room.members)
            ListTile(
              leading: ChatAvatar(
                  name: m.name, style: _style, imageUrl: m.avatar, size: 40),
              title: Text(m.name, style: const TextStyle(color: Colors.white)),
              subtitle: _placeOf(m) == null
                  ? null
                  : Text(_placeOf(m)!,
                      style: TextStyle(
                          color:
                              m.isPending ? Colors.white70 : _style.nameColor)),
              trailing: _memberMenu(ctx, m),
            ),
          if (_room.canManage)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                  _room.active
                      ? 'Moderatoren helfen nur in diesem Raum und nur, '
                          'solange er aktiv ist.'
                      : 'Moderatoren kannst du ernennen, sobald im Raum '
                          'wieder geschrieben wird.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          const Divider(color: Colors.white12, height: 1),
          if (_room.isMember)
            ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.white70),
              title: const Text('Raum verlassen',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _leaveRoom();
              },
            ),
          if (_room.canManage)
            ListTile(
              leading: const Icon(Icons.delete_forever_rounded, color: red),
              title: const Text('Raum löschen', style: TextStyle(color: red)),
              onTap: () {
                Navigator.pop(ctx);
                _deleteRoom();
              },
            ),
        ]),
      ),
    );
  }

  Future<void> _openLive() async {
    await openPrivateLive(context,
        roomId: _room.id, title: _room.name, world: _room.world);
    if (mounted) _load(quiet: true);
  }

  Widget _liveBanner(ChatWorldStyle s) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Material(
          color: s.otherBubble,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _openLive,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Row(children: [
                const Icon(Icons.sensors_rounded,
                    color: Color(0xFFFF5252), size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                      'Livestream läuft · $_live '
                      '${_live == 1 ? 'Person' : 'Personen'}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                Text('Beitreten',
                    style: TextStyle(
                        color: s.nameColor, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = _style;
    final theme = ChatThemeService.instance.of(_room.world);
    final me = _me;
    if (RestrictionGuard.instance.isRestricted('direct_messages')) {
      return const RestrictionGate(
          scope: 'direct_messages', page: true, child: SizedBox.shrink());
    }
    return Scaffold(
      backgroundColor: s.pageTone,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: s.pageTone.withValues(alpha: 0.92),
        foregroundColor: Colors.white,
        title: GestureDetector(
          onTap: _members,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_room.name, overflow: TextOverflow.ellipsis),
            Text('${_room.joined.length} Mitglieder · privat',
                style: const TextStyle(fontSize: 13, color: Colors.white70)),
          ]),
        ),
        actions: [
          IconButton(
            tooltip: _live > 0 ? 'Zum Livestream' : 'Livestream starten',
            onPressed: _openLive,
            icon: Icon(Icons.sensors_rounded,
                color: _live > 0 ? const Color(0xFFFF5252) : null),
          ),
          if (_room.canManage)
            IconButton(
              tooltip: 'Personen einladen',
              onPressed: _invite,
              icon: const Icon(Icons.person_add_rounded),
            ),
          IconButton(
            tooltip: 'Mitglieder und Raum verwalten',
            onPressed: _members,
            icon: const Icon(Icons.people_rounded),
          ),
        ],
      ),
      body: Stack(children: [
        Positioned.fill(
          child: ChatAtmosphereBackground(
              style: s, theme: theme, activity: _messages.length ~/ 4),
        ),
        Column(children: [
          if (_live > 0) _liveBanner(s),
          Expanded(
            child: ListenableBuilder(
              listenable: UserBlockService.instance,
              builder: (_, __) => ChatStayAtEnd(
                controller: _scroll,
                child: _list(s, me, theme),
              ),
            ),
          ),
          VoiceSendStatusBar(sender: _voice),
          ChatFloatingBar(
            style: s,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_replyTo != null)
                ChatReplyQuote(
                  style: s,
                  label: 'Antwort an',
                  senderName: _replyTo!['username']?.toString(),
                  content: _replyTo!['content']?.toString(),
                  onClose: () => setState(() => _replyTo = null),
                ),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                IconButton(
                  tooltip: 'Bild oder Foto senden',
                  onPressed: _attach,
                  icon: Icon(Icons.add_rounded, color: s.nameColor),
                ),
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 2000,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Nachricht an den Raum',
                      hintStyle: TextStyle(color: Colors.white60),
                      border: InputBorder.none,
                      counterText: '',
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _input.text.trim().isEmpty
                      ? 'Sprachnachricht aufnehmen'
                      : 'Senden',
                  onPressed: _sending
                      ? null
                      : (_input.text.trim().isEmpty ? _voiceRecord : _send),
                  icon: Icon(
                    _input.text.trim().isEmpty
                        ? Icons.mic_none_rounded
                        : Icons.send_rounded,
                    color: s.nameColor,
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _list(ChatWorldStyle s, String me, ChatPersonalTheme theme) {
    if (_loading && _messages.isEmpty) {
      return const WBListLoading();
    }
    if (_error != null && _messages.isEmpty) {
      return _Notice(_error!, onRetry: _load);
    }
    if (_messages.isEmpty) {
      return const _Notice('Hier ist es noch still. Mitlesen können nur die '
          'Mitglieder und der Haupt-Admin. Nachrichten verschwinden nach '
          '6 Stunden.');
    }
    final shown = UserBlockService.instance
        .filterMessages(_messages)
        .toList(growable: false);
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
      itemCount: shown.length,
      itemBuilder: (_, i) {
        final m = shown[i];
        final prev = i > 0 ? shown[i - 1] : null;
        final next = i + 1 < shown.length ? shown[i + 1] : null;
        final grouped = prev != null &&
            prev['user_id']?.toString() == m['user_id']?.toString();
        return ChatMessageBubble(
          key: ValueKey(m['id']),
          msg: m,
          own: m['user_id']?.toString() == me,
          grouped: grouped,
          groupedNext: next != null &&
              next['user_id']?.toString() == m['user_id']?.toString(),
          style: s,
          ownUserId: me,
          textScale: theme.textScale,
          compact: theme.compact,
          onLongPress: () => _messageActions(m),
        );
      },
    );
  }
}
