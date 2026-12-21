// The conversation with one friend or a group of friends: text, pictures,
// GIFs, things from the app, voice messages and the calls in between.
// Messages stay until somebody deletes them; per chat they can vanish after
// 24 hours instead.

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/calls/call_api.dart' show CallMember;
import '../../services/chat/chat_image_pick.dart';
import '../../services/chat/chat_merge.dart';
import '../../services/chat/friend_service.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/push_notification_manager.dart';
import '../../services/restriction_guard.dart';
import '../../services/voice_message_sender.dart';
import '../../utils/entwurf.dart';
import '../../widgets/android_voice_recorder.dart' show deleteVoiceRecording;
import '../../widgets/chat/chat_floating_bar.dart';
import '../../widgets/chat/chat_message_bubble.dart';
import '../../widgets/chat/chat_reactions_bar.dart';
import '../../widgets/chat/chat_reply_quote.dart';
import '../../widgets/chat/chat_scroll.dart';
import '../../widgets/chat/chat_tools.dart' show pickChatTool;
import '../../widgets/chat/chat_world_style.dart';
import '../../widgets/chat/voice_hold.dart';
import '../../widgets/chat/voice_send_status_bar.dart';
import '../../widgets/community_safety.dart' show askReportReason;
import '../../widgets/media_widgets.dart' show GifPickerWidget;
import '../../widgets/restriction_gate.dart';
import '../../widgets/wb_skeleton.dart';
import '../calls/call_sheets.dart' show CallInk, SheetChoice, startCall;
import 'freunde_teile.dart';

const _reactions = ['❤️', '👍', '😂', '😮', '😢', '🙏'];

DateTime _at(Map<String, dynamic> m) =>
    DateTime.tryParse('${m['created_at'] ?? ''}')?.toLocal() ?? DateTime.now();

/// "Heute", "Gestern", "Montag, 15. Dezember".
String chatDay(DateTime t, DateTime now) {
  final days = DateTime(now.year, now.month, now.day)
      .difference(DateTime(t.year, t.month, t.day))
      .inDays;
  if (days <= 0) return 'Heute';
  if (days == 1) return 'Gestern';
  const d = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag'
  ];
  const m = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember'
  ];
  return '${d[t.weekday - 1]}, ${t.day}. ${m[t.month - 1]}'
      '${t.year == now.year ? '' : ' ${t.year}'}';
}

/// Messages, calls and days in the order they are shown. Entries are a
/// message (Map), a [DmCall] or the text of a day.
List<Object> chatTimeline(
    List<Map<String, dynamic>> messages, List<DmCall> calls, DateTime now) {
  final all = <Object>[...messages, ...calls];
  DateTime at(Object o) =>
      o is DmCall ? o.at : _at(o as Map<String, dynamic>);
  all.sort((a, b) => at(a).compareTo(at(b)));
  final out = <Object>[];
  String? day;
  for (final o in all) {
    final d = chatDay(at(o), now);
    if (d != day) out.add(day = d);
    out.add(o);
  }
  return out;
}

class DirektChatScreen extends StatefulWidget {
  const DirektChatScreen({
    super.key,
    required this.chat,
    this.service,
    this.record = false,
    this.now,
    this.mic,
  });

  final DirectChat chat;
  final FriendService? service;

  /// Starts a hands-free voice message at once (after a missed call).
  final bool record;

  /// For previews and tests.
  final DateTime? now;
  final VoiceMic? mic;

  @override
  State<DirektChatScreen> createState() => _DirektChatScreenState();
}

class _DirektChatScreenState extends State<DirektChatScreen>
    with WidgetsBindingObserver {
  static const _s = ChatWorldStyle.direkt;
  static const _pageSize = 60;

  FriendService get _svc => widget.service ?? FriendService.instance;
  DateTime get _now => widget.now ?? DateTime.now();
  late DirectChat _chat = widget.chat;
  late final _input = EntwurfController('direkt_${widget.chat.id}');
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _api = CloudflareApiService();
  List<Map<String, dynamic>> _messages = [];
  List<DmCall> _calls = [];
  bool _more = false;
  bool _loadingMore = false;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String? _serverMe;
  String get _me => _serverMe ?? '';
  Map<String, dynamic>? _replyTo;
  Map<String, dynamic>? _editing;
  final Set<String> _writing = {};
  RealtimeChannel? _channel;
  Timer? _poll;
  Timer? _soon;
  final Map<String, Timer> _typing = {};
  DateTime? _toldTyping;
  String _lastInput = '';
  bool _front = true;
  final _playNext = ValueNotifier<String?>(null);

  late final VoiceMessageSender _voice = VoiceMessageSender(
    upload: (path, onProgress) => _api.uploadVoiceMessage(
      filePath: path,
      userId: _userId,
      roomId: 'dm-${_chat.id}',
      onProgress: onProgress,
    ),
    post: (url, d) async {
      final m = await _svc.send(
        _chat.id,
        type: 'voice',
        mediaUrl: url,
        seconds: d.inSeconds,
        wave: _voice.pending?.wave,
        replyTo: _replyTo?['id']?.toString(),
      );
      if (mounted) setState(() => _replyTo = null);
      _add(m);
    },
    cleanup: deleteVoiceRecording,
  );

  late final VoiceHoldController _hold = VoiceHoldController(
    onSend: _voice.send,
    onHint: (t) {
      if (mounted) friendToast(context, t);
    },
    mic: widget.mic,
    mayStart: () {
      if (!_voice.busy) return true;
      friendToast(context, 'Die letzte Sprachnachricht wird noch gesendet.');
      return false;
    },
  );

  String get _userId {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? _me;
    } catch (_) {
      return _me; // tests run without Supabase
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FriendService.openChat = _chat.id;
    unawaited(PushNotificationManager.instance
        .cancelPlanned(dmNoticeId(_chat.id)));
    _input.addListener(_onInput);
    _input.laden();
    _load().then((_) {
      if (widget.record && mounted && _chat.refusal == null) _hold.tap();
    });
    _subscribe();
    // Safety net for missed live events.
    _poll =
        Timer.periodic(const Duration(seconds: 20), (_) => _load(quiet: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (FriendService.openChat == _chat.id) FriendService.openChat = null;
    _poll?.cancel();
    _soon?.cancel();
    for (final t in _typing.values) {
      t.cancel();
    }
    final ch = _channel;
    if (ch != null) {
      Supabase.instance.client.removeChannel(ch).catchError((Object _) => '');
    }
    _hold.dispose();
    _playNext.dispose();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _front = state == AppLifecycleState.resumed;
    // Behind another app its messages need a notice again.
    if (_front) {
      FriendService.openChat = _chat.id;
      _load(quiet: true);
    } else if (FriendService.openChat == _chat.id) {
      FriendService.openChat = null;
    }
  }

  // ── Live ──────────────────────────────────────────────────────────────
  void _subscribe() {
    try {
      var ch = Supabase.instance.client.channel('dm-${_chat.id}');
      for (final table in const [
        'dm_messages',
        'dm_reactions',
        'dm_receipts'
      ]) {
        ch = ch.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'chat_id',
            value: _chat.id,
          ),
          callback: (_) => _reloadSoon(),
        );
      }
      _channel = ch
          .onBroadcast(event: 'typing', callback: _onTyping)
          .subscribe();
    } catch (e) {
      if (kDebugMode) debugPrint('[DirectChat] realtime off: $e');
    }
  }

  void _reloadSoon() {
    _soon?.cancel();
    _soon = Timer(
        const Duration(milliseconds: 250), () => _load(quiet: true));
  }

  void _onTyping(Map<String, dynamic> p) {
    final body = p['payload'] is Map ? p['payload'] as Map : p;
    final id = '${body['id'] ?? ''}';
    // Only names of this chat are shown, never a text from the event.
    if (!mounted || id == _me || !_chat.members.any((m) => m.id == id)) return;
    _typing[id]?.cancel();
    _typing[id] = Timer(const Duration(seconds: 5), () {
      _typing.remove(id);
      if (mounted) setState(() {});
    });
    setState(() {});
  }

  void _onInput() {
    if (!mounted) return;
    final text = _input.text;
    if (text == _lastInput) return;
    final typed = text.length > _lastInput.length;
    _lastInput = text;
    setState(() {});
    final now = DateTime.now();
    if (!typed ||
        _me.isEmpty ||
        (_toldTyping != null && now.difference(_toldTyping!).inSeconds < 3)) {
      return;
    }
    _toldTyping = now;
    _channel
        ?.sendBroadcastMessage(event: 'typing', payload: {'id': _me})
        .ignore();
  }

  // ── Messages ──────────────────────────────────────────────────────────
  void _toEnd() => scrollChatToEnd(_scroll);

  void _add(Map<String, dynamic> m) {
    if (!mounted) return;
    setState(() => _put(m));
    _toEnd();
  }

  /// Puts a new or changed message into the list.
  void _put(Map<String, dynamic> m) {
    final i = _messages.indexWhere((x) => x['id'] == m['id']);
    _messages = i < 0 ? [..._messages, m] : ([..._messages]..[i] = m);
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final page = await _svc.messages(_chat.id);
      if (!mounted) return;
      final atEnd = !_scroll.hasClients || _scroll.position.extentAfter < 120;
      final merged =
          mergeChatMessages(_messages, page.messages, limit: _pageSize);
      final before = _messages.length + _calls.length;
      setState(() {
        // Older pages stay on screen; without them the server decides.
        if (_messages.isEmpty || merged.length <= page.messages.length) {
          _more = page.more;
        }
        _messages = merged;
        final known = {for (final c in page.calls) c.id};
        final first = page.messages.isEmpty ? null : _at(page.messages.first);
        _calls = [
          for (final c in _calls)
            if (!known.contains(c.id) && first != null && c.at.isBefore(first))
              c,
          ...page.calls,
        ];
        _chat = page.chat;
        _serverMe = page.me ?? _serverMe;
        _loading = false;
        _error = null;
      });
      if (!quiet || (atEnd && _messages.length + _calls.length > before)) {
        _toEnd();
      }
      if (_front && _chat.unread > 0) {
        try {
          await _svc.read(_chat.id);
        } on FriendError catch (_) {
          // The next load marks them again.
        }
      }
    } on FriendError catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!quiet || _messages.isEmpty) _error = e.message;
      });
    }
  }

  Future<void> _older() async {
    if (_loadingMore || _messages.isEmpty) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _svc.messages(_chat.id,
          before: '${_messages.first['created_at']}');
      if (!mounted) return;
      final ids = {for (final m in _messages) m['id']};
      final calls = {for (final c in _calls) c.id};
      final below = _scroll.hasClients ? _scroll.position.extentAfter : 0.0;
      setState(() {
        _messages = [
          for (final m in page.messages)
            if (!ids.contains(m['id'])) m,
          ..._messages,
        ];
        _calls = [
          for (final c in page.calls)
            if (!calls.contains(c.id)) c,
          ..._calls,
        ];
        _more = page.more;
      });
      // Stay at the message that was on top before.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo((_scroll.position.maxScrollExtent - below)
              .clamp(0.0, _scroll.position.maxScrollExtent));
        }
      });
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final edit = _editing;
    try {
      if (edit != null) {
        final m = await _svc.edit('${edit['id']}', text);
        if (!mounted) return;
        setState(() {
          _put(m);
          _editing = null;
        });
        _input.clear();
      } else {
        final m = await _svc.send(_chat.id,
            text: text, replyTo: _replyTo?['id']?.toString());
        _input.clear();
        if (mounted) setState(() => _replyTo = null);
        _add(m);
      }
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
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
        if (mounted) friendToast(context, 'Das Bild ist größer als 5 MB.');
        return;
      }
      if (mounted) friendToast(context, 'Bild wird gesendet …');
      final res = await _api.uploadFile(
        fileBytes: bytes,
        fileName: file.name,
        contentType: 'image/jpeg',
        type: 'image',
        userId: _userId,
      );
      final url = (res['url'] ?? res['media_url'])?.toString();
      if (url == null) throw const FriendError('Das Bild kam nicht an.');
      await _sendMedia('image', url);
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    } catch (e) {
      if (kDebugMode) debugPrint('[DirectChat] image failed: $e');
      if (mounted) {
        friendToast(
            context,
            'Das Bild konnte nicht gesendet werden. Bitte versuche es noch '
            'einmal.');
      }
    }
  }

  Future<void> _sendMedia(String type, String url) async {
    try {
      final m = await _svc.send(_chat.id,
          type: type, mediaUrl: url, replyTo: _replyTo?['id']?.toString());
      if (mounted) setState(() => _replyTo = null);
      _add(m);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Future<void> _attach() async {
    final what = await friendSheet<String>(
        context,
        Builder(
          builder: (c) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SheetChoice(
                  icon: Icons.image,
                  label: 'Bild aus der Galerie',
                  onTap: () => Navigator.pop(c, 'gallery')),
              SheetChoice(
                  icon: Icons.photo_camera,
                  label: 'Foto aufnehmen',
                  onTap: () => Navigator.pop(c, 'camera')),
              SheetChoice(
                  icon: Icons.gif_box,
                  label: 'GIF suchen',
                  onTap: () => Navigator.pop(c, 'gif')),
              SheetChoice(
                  icon: Icons.auto_stories_rounded,
                  label: 'Aus der App teilen',
                  detail: 'Akte, Buchstelle, Kartenort, Tageskarte und mehr',
                  onTap: () => Navigator.pop(c, 'app')),
            ]),
          ),
        ));
    if (!mounted) return;
    switch (what) {
      case 'gallery':
        await _sendImage(ImageSource.gallery);
      case 'camera':
        await _sendImage(ImageSource.camera);
      case 'gif':
        await _gif();
      case 'app':
        await _fromApp();
    }
  }

  Future<void> _gif() async {
    final url = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CallInk.sheet,
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(c).height * 0.7,
          child: GifPickerWidget(onGifSelected: (u) => Navigator.pop(c, u)),
        ),
      ),
    );
    if (url != null && url.isNotEmpty) await _sendMedia('gif', url);
  }

  Future<void> _fromApp() async {
    final world = await friendSheet<String>(
        context,
        Builder(
          builder: (c) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SheetChoice(
                  icon: Icons.folder_open_rounded,
                  label: 'Materie',
                  detail: 'Akten, Orte, Dokumente, Buchstellen',
                  onTap: () => Navigator.pop(c, 'materie')),
              SheetChoice(
                  icon: Icons.self_improvement,
                  label: 'Energie',
                  detail: 'Tageskarte, Traum, Mond, Meditation',
                  onTap: () => Navigator.pop(c, 'energie')),
              SheetChoice(
                  icon: Icons.auto_stories,
                  label: 'Vorhang',
                  detail: 'Symbole, Tricks durchschauen',
                  onTap: () => Navigator.pop(c, 'vorhang')),
              SheetChoice(
                  icon: Icons.forest,
                  label: 'Ursprung',
                  detail: 'Naturorte, Völker, alte Texte',
                  onTap: () => Navigator.pop(c, 'ursprung')),
            ]),
          ),
        ));
    if (world == null || !mounted) return;
    final text = await pickChatTool(context, world, CallInk.gold);
    if (text == null || text.trim().isEmpty) return;
    try {
      _add(await _svc.send(_chat.id, text: text));
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  // ── One message ───────────────────────────────────────────────────────
  Future<void> _react(Map<String, dynamic> m, String emoji) async {
    try {
      final now = await _svc.react('${m['id']}', emoji);
      if (mounted) setState(() => _put(now));
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Future<void> _toText(Map<String, dynamic> m) async {
    final id = '${m['id']}';
    if (!_writing.add(id)) return;
    setState(() {});
    try {
      final text = (await _svc.transcribe(id)).trim();
      if (mounted) {
        setState(() => _put({...m, 'transcript': text}));
        if (text.isEmpty) {
          friendToast(context, 'In der Aufnahme war nichts zu verstehen.');
        }
      }
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    } finally {
      _writing.remove(id);
      if (mounted) setState(() {});
    }
  }

  Future<void> _actions(Map<String, dynamic> m) async {
    if (m['deleted'] == true) return;
    final own = m['user_id'] == _me;
    final type = '${m['message_type']}';
    final isText = type == 'text';
    final mine = m['my_reaction']?.toString();
    HapticFeedback.selectionClick();
    final pick = await friendSheet<String>(
        context,
        Builder(
          builder: (c) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final e in _reactions)
                      Semantics(
                        button: true,
                        selected: mine == e,
                        label: 'Mit $e antworten',
                        excludeSemantics: true,
                        child: InkResponse(
                          onTap: () => Navigator.pop(c, 'emoji:$e'),
                          radius: 28,
                          child: Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: mine == e ? CallInk.goldSoft : null,
                            ),
                            child:
                                Text(e, style: const TextStyle(fontSize: 26)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: CallInk.line),
              SheetChoice(
                  icon: Icons.reply,
                  label: 'Antworten',
                  onTap: () => Navigator.pop(c, 'reply')),
              if (isText)
                SheetChoice(
                    icon: Icons.content_copy,
                    label: 'Text kopieren',
                    onTap: () => Navigator.pop(c, 'copy')),
              if (own && isText)
                SheetChoice(
                    icon: Icons.edit_rounded,
                    label: 'Bearbeiten',
                    onTap: () => Navigator.pop(c, 'edit')),
              if (own)
                SheetChoice(
                    icon: Icons.delete_outline_rounded,
                    label: 'Für alle löschen',
                    onTap: () => Navigator.pop(c, 'delete')),
              if (!own)
                SheetChoice(
                    icon: Icons.flag_outlined,
                    label: 'Melden',
                    detail: 'Nur diese eine Nachricht geht an das Team',
                    onTap: () => Navigator.pop(c, 'report')),
            ]),
          ),
        ));
    if (pick == null || !mounted) return;
    if (pick.startsWith('emoji:')) return _react(m, pick.substring(6));
    switch (pick) {
      case 'reply':
        setState(() {
          _replyTo = m;
          _editing = null;
        });
        _focus.requestFocus();
      case 'copy':
        await Clipboard.setData(ClipboardData(text: '${m['message'] ?? ''}'));
        if (mounted) friendToast(context, 'Kopiert');
      case 'edit':
        setState(() {
          _editing = m;
          _replyTo = null;
        });
        _input.text = '${m['message'] ?? ''}';
        _focus.requestFocus();
      case 'delete':
        await _delete(m);
      case 'report':
        final code = await askReportReason(context, 'diese Nachricht');
        if (code == null) return;
        try {
          await _svc.report('${m['id']}', code);
          if (mounted) {
            friendToast(context, 'Danke. Das Team sieht sich das an.');
          }
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
    }
  }

  Future<void> _delete(Map<String, dynamic> m) async {
    if (!await _sure(
        'Nachricht löschen?',
        'Sie verschwindet für alle in diesem Chat und lässt sich nicht '
            'zurückholen.',
        'Löschen')) {
      return;
    }
    try {
      await _svc.delete('${m['id']}');
      await _load(quiet: true);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Future<bool> _sure(String title, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          backgroundColor: CallInk.sheet,
          title: Text(title, style: const TextStyle(color: CallInk.text)),
          content: Text(text,
              style: const TextStyle(color: CallInk.text2, height: 1.45)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(d, true), child: Text(yes)),
          ],
        ),
      ) ==
      true;

  // ── The chat ──────────────────────────────────────────────────────────
  Future<void> _call(bool video) => startCall(
      context,
      _chat.isGroup
          ? [
              for (final m in _chat.members)
                if (m.id != _me) callMemberOf(m),
            ]
          : <CallMember>[if (_chat.other != null) callMemberOf(_chat.other!)],
      video: video);

  Future<void> _set({bool? muted, bool? vanish}) async {
    try {
      final c = await _svc.set(_chat.id, muted: muted, vanish: vanish);
      if (!mounted) return;
      setState(() => _chat = c);
      if (vanish != null) await _load(quiet: true);
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Future<void> _menu() async {
    final c0 = _chat;
    final pick = await friendSheet<String>(
        context,
        Builder(
          builder: (c) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SheetChoice(
                  icon: c0.isGroup
                      ? Icons.people_rounded
                      : Icons.person_outline_rounded,
                  label: c0.isGroup ? 'Mitglieder' : 'Zur Person',
                  onTap: () => Navigator.pop(c, 'who')),
              SheetChoice(
                  icon: Icons.notifications_off_rounded,
                  label: c0.muted ? 'Stumm aufheben' : 'Stumm schalten',
                  detail: c0.muted
                      ? 'Du bekommst dann wieder Hinweise'
                      : 'Keine Hinweise aus diesem Chat',
                  onTap: () => Navigator.pop(c, 'mute')),
              SheetChoice(
                  icon: Icons.timer_outlined,
                  label: c0.vanish
                      ? 'Nachrichten wieder behalten'
                      : 'Nach 24 Stunden verschwinden',
                  detail: c0.vanish
                      ? 'Neue Nachrichten bleiben stehen'
                      : 'Gilt für alle neuen Nachrichten in diesem Chat',
                  onTap: () => Navigator.pop(c, 'vanish')),
              SheetChoice(
                  icon: Icons.delete_outline_rounded,
                  label: 'Verlauf leeren',
                  detail: 'Nur für dich, andere behalten ihn',
                  onTap: () => Navigator.pop(c, 'clear')),
              if (c0.isGroup)
                SheetChoice(
                    icon: Icons.exit_to_app,
                    label: 'Gruppe verlassen',
                    onTap: () => Navigator.pop(c, 'leave')),
            ]),
          ),
        ));
    if (pick == null || !mounted) return;
    switch (pick) {
      case 'who':
        await _who();
      case 'mute':
        await _set(muted: !c0.muted);
      case 'vanish':
        await _set(vanish: !c0.vanish);
      case 'clear':
        if (!await _sure(
            'Verlauf leeren?',
            'Alle Nachrichten bis jetzt verschwinden bei dir. Das lässt sich '
                'nicht zurückholen.',
            'Leeren')) {
          return;
        }
        try {
          await _svc.clear(_chat.id);
          if (!mounted) return;
          setState(() {
            _messages = [];
            _calls = [];
          });
          await _load(quiet: true);
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
      case 'leave':
        if (!await _sure(
            'Gruppe verlassen?',
            'Du liest danach nicht mehr mit. Die anderen schreiben weiter.',
            'Verlassen')) {
          return;
        }
        try {
          await _svc.leaveGroup(_chat.id);
          if (mounted) Navigator.of(context).pop();
        } on FriendError catch (e) {
          if (mounted) friendToast(context, e.message);
        }
    }
  }

  Future<void> _who() async {
    if (!_chat.isGroup) {
      final p = _chat.other;
      if (p == null) return;
      await friendSheet<void>(
          context, FriendPersonSheet(person: p, service: _svc, now: widget.now));
      if (mounted) await _load(quiet: true);
      return;
    }
    final pick = await friendSheet<String>(
        context,
        Builder(
          builder: (c) => SingleChildScrollView(
            padding: const EdgeInsets.only(top: 20, bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(_chat.title,
                      style: const TextStyle(
                          color: CallInk.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w600)),
                ),
                for (final m in _chat.members)
                  FriendRow(
                    avatar: FriendAvatar(
                        name: m.name,
                        url: m.avatar,
                        online: m.online,
                        size: 44),
                    title: m.id == _me ? '${m.name} (du)' : m.name,
                    line: m.role == 'owner' ? 'hat die Gruppe angelegt' : null,
                    trailing: _chat.iLead && m.id != _me
                        ? IconButton(
                            tooltip: '${m.name} entfernen',
                            onPressed: () => Navigator.pop(c, 'out:${m.id}'),
                            icon: const Icon(Icons.person_remove_rounded,
                                color: CallInk.text3),
                          )
                        : null,
                  ),
                if (_chat.iLead) ...[
                  SheetChoice(
                      icon: Icons.person_add_rounded,
                      label: 'Freunde dazuholen',
                      onTap: () => Navigator.pop(c, 'add')),
                  SheetChoice(
                      icon: Icons.edit_rounded,
                      label: 'Gruppe umbenennen',
                      onTap: () => Navigator.pop(c, 'name')),
                ],
              ],
            ),
          ),
        ));
    if (pick == null || !mounted) return;
    try {
      DirectChat? now;
      if (pick.startsWith('out:')) {
        final id = pick.substring(4);
        final name = _chat.members.firstWhere((m) => m.id == id).name;
        if (!await _sure('$name entfernen?',
            '$name liest danach nicht mehr mit.', 'Entfernen')) {
          return;
        }
        now = await _svc.changeGroup(_chat.id, remove: id);
      } else if (pick == 'add') {
        final inside = {for (final m in _chat.members) m.id};
        final friends = (await _svc.friends())
            .friends
            .where((f) => !inside.contains(f.id))
            .toList();
        if (!mounted) return;
        final ids = await friendSheet<List<String>>(
            context,
            PickFriendsSheet(
                friends: friends,
                title: 'Wen möchtest du dazuholen?',
                button: 'Dazuholen',
                max: 8 - inside.length));
        if (ids == null || ids.isEmpty) return;
        now = await _svc.changeGroup(_chat.id, add: ids);
      } else if (pick == 'name') {
        final name = await _askName();
        if (name == null) return;
        now = await _svc.changeGroup(_chat.id, name: name);
      }
      if (now != null && mounted) {
        final c = now;
        setState(() => _chat = c);
        await _load(quiet: true);
      }
    } on FriendError catch (e) {
      if (mounted) friendToast(context, e.message);
    }
  }

  Future<String?> _askName() async {
    var name = _chat.title;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: CallInk.sheet,
        title: const Text('Gruppe umbenennen',
            style: TextStyle(color: CallInk.text)),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          maxLength: 60,
          style: const TextStyle(color: CallInk.text),
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Abbrechen')),
          FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Speichern')),
        ],
      ),
    );
    name = name.trim();
    return ok == true && name.isNotEmpty ? name : null;
  }

  // ── Screen ────────────────────────────────────────────────────────────
  String get _underTitle {
    if (_typing.isNotEmpty) {
      if (!_chat.isGroup) return 'schreibt gerade …';
      final names = [
        for (final m in _chat.members)
          if (_typing.containsKey(m.id)) m.name,
      ];
      return names.length == 1
          ? '${names.first} schreibt gerade …'
          : '${names.length} schreiben gerade …';
    }
    if (_chat.isGroup) return '${_chat.members.length} Mitglieder';
    final p = _chat.other;
    return p == null ? '' : seenText(p, _now) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (RestrictionGuard.instance.isRestricted('direct_messages')) {
      return const RestrictionGate(
          scope: 'direct_messages', page: true, child: SizedBox.shrink());
    }
    final under = _underTitle;
    final canCall = _chat.isGroup || _chat.other != null;
    return Scaffold(
      backgroundColor: CallInk.page,
      appBar: AppBar(
        backgroundColor: CallInk.sheet,
        foregroundColor: CallInk.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: Semantics(
          button: true,
          child: InkWell(
            onTap: _who,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                FriendAvatar(
                  name: _chat.title,
                  url: _chat.other?.avatar,
                  online: _chat.other?.online ?? false,
                  group: _chat.isGroup,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_chat.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w600)),
                      if (under.isNotEmpty)
                        Text(under,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13,
                                color: _typing.isNotEmpty
                                    ? CallInk.gold
                                    : CallInk.text2)),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ),
        actions: [
          if (canCall) ...[
            IconButton(
                tooltip: 'Anrufen',
                onPressed: () => _call(false),
                icon: const Icon(Icons.phone_rounded)),
            IconButton(
                tooltip: 'Videoanruf',
                onPressed: () => _call(true),
                icon: const Icon(Icons.videocam_rounded)),
          ],
          IconButton(
              tooltip: 'Mehr',
              onPressed: _menu,
              icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: Column(children: [
        if (_chat.vanish)
          Container(
            width: double.infinity,
            color: CallInk.goldSoft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Row(children: [
              Icon(Icons.timer_outlined, size: 16, color: CallInk.gold),
              SizedBox(width: 8),
              Expanded(
                child: Text('Neue Nachrichten verschwinden nach 24 Stunden',
                    style: TextStyle(color: CallInk.gold, fontSize: 13)),
              ),
            ]),
          ),
        Expanded(child: ChatStayAtEnd(controller: _scroll, child: _list())),
        VoiceSendStatusBar(sender: _voice, accent: CallInk.gold),
        _bottom(),
      ]),
    );
  }

  Widget _bottom() {
    final no = _chat.refusal;
    if (no != null) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Text(no,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CallInk.text2, fontSize: 14, height: 1.45)),
        ),
      );
    }
    final hasText = _input.text.trim().isNotEmpty;
    return ListenableBuilder(
      listenable: _hold,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 4),
            child: VoiceLockHint(controller: _hold, style: _s),
          ),
          ChatFloatingBar(
            style: _s,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_replyTo != null)
                ChatReplyQuote(
                  style: _s,
                  label: 'Antwort an',
                  senderName: _replyTo!['username']?.toString(),
                  content: _shortOf(_replyTo!),
                  onClose: () => setState(() => _replyTo = null),
                ),
              if (_editing != null)
                ChatReplyQuote(
                  style: _s,
                  label: 'Bearbeiten',
                  senderName: '',
                  content: _shortOf(_editing!),
                  onClose: () {
                    setState(() => _editing = null);
                    _input.clear();
                  },
                ),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: _hold.active
                      ? VoiceHoldPanel(controller: _hold, style: _s)
                      : _field(),
                ),
                VoiceHoldButton(
                  key: const ValueKey('voice_button'),
                  controller: _hold,
                  style: _s,
                  enabled: !_sending,
                  onSendText: hasText && !_hold.active ? _send : null,
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _field() =>
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        IconButton(
          tooltip: 'Bild, GIF oder etwas aus der App',
          onPressed: _attach,
          icon: Icon(Icons.add_rounded, color: _s.nameColor),
        ),
        Expanded(
          child: TextField(
            controller: _input,
            focusNode: _focus,
            minLines: 1,
            maxLines: 5,
            maxLength: 4000,
            style: const TextStyle(color: Colors.white),
            cursorColor: CallInk.gold,
            decoration: const InputDecoration(
              hintText: 'Nachricht',
              hintStyle: TextStyle(color: Colors.white60),
              border: InputBorder.none,
              counterText: '',
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            ),
          ),
        ),
      ]);

  static String _shortOf(Map<String, dynamic> m) =>
      switch ('${m['message_type']}') {
        'voice' => 'Sprachnachricht',
        'image' => 'Bild',
        'gif' => 'GIF',
        _ => '${m['message'] ?? ''}',
      };

  Widget _list() {
    if (_loading && _messages.isEmpty) return const WBListLoading();
    if (_error != null && _messages.isEmpty) {
      return _Middle(_error!, action: 'Noch einmal', onTap: _load);
    }
    if (_messages.isEmpty && _calls.isEmpty) {
      return _Middle(_chat.isGroup
          ? 'Schreib der Gruppe die erste Nachricht.'
          : 'Schreib ${_chat.title} die erste Nachricht. Nur ihr beide lest '
              'hier mit.');
    }
    final items = chatTimeline(_messages, _calls, _now);
    final top = _more ? 1 : 0;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
      itemCount: items.length + top,
      itemBuilder: (_, n) {
        if (n < top) {
          return Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: CallInk.gold),
              onPressed: _loadingMore ? null : _older,
              child: Text(_loadingMore ? 'Lädt …' : 'Ältere Nachrichten'),
            ),
          );
        }
        final i = n - top;
        final o = items[i];
        if (o is String) return _Pill(o);
        if (o is DmCall) return _callLine(o);
        return _bubble(items, i, o as Map<String, dynamic>);
      },
    );
  }

  bool _follows(Object? a, Map<String, dynamic> b) =>
      a is Map<String, dynamic> &&
      a['message_type'] != 'info' &&
      a['user_id'] == b['user_id'];

  Widget _bubble(List<Object> items, int i, Map<String, dynamic> m) {
    if (m['message_type'] == 'info') return _Pill('${m['message'] ?? ''}');
    final own = m['user_id'] == _me;
    final deleted = m['deleted'] == true;
    final id = '${m['id']}';
    final prev = i > 0 ? items[i - 1] : null;
    final next = i + 1 < items.length ? items[i + 1] : null;
    final shown = deleted
        ? {
            'id': m['id'],
            'user_id': m['user_id'],
            'username': m['username'],
            'avatar_url': m['avatar_url'],
            'created_at': m['created_at'],
            'message_type': 'text',
            'message': '_Nachricht gelöscht_',
          }
        : {...m, 'content': m['message'], 'tick': _chat.tickOf(_at(m))};
    final voice = !deleted && m['message_type'] == 'voice';
    final reactions = m['reactions'];
    final myName = _chat.members
        .where((p) => p.id == _me)
        .map((p) => p.name)
        .followedBy(const ['']).first;
    return Column(
      key: ValueKey(id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChatMessageBubble(
          msg: shown,
          own: own,
          showName: _chat.isGroup,
          grouped: _follows(prev, m),
          groupedNext: _follows(next, m),
          style: _s,
          ownUserId: _me,
          onLongPress: deleted ? null : () => _actions(m),
          voiceQueue: voice ? _playNext : null,
          onVoiceDone: voice ? () => _playAfter(id) : null,
          voiceFooter: voice ? _words(m, own) : null,
        ),
        if (!deleted && reactions is Map && reactions.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
                left: own ? 0 : ChatMessageBubble.otherInset,
                right: own ? ChatMessageBubble.ownInset : 0,
                top: 4),
            child: Align(
              alignment: own ? Alignment.centerRight : Alignment.centerLeft,
              child: ChatReactionsBar(
                message: m,
                currentUsername: myName,
                style: _s,
                onReact: (e) => _react(m, e),
              ),
            ),
          ),
      ],
    );
  }

  /// The next message starts by itself when it is a voice message too.
  void _playAfter(String id) {
    final i = _messages.indexWhere((m) => '${m['id']}' == id);
    if (i < 0 || i + 1 >= _messages.length) return;
    final next = _messages[i + 1];
    if (next['message_type'] == 'voice' && next['deleted'] != true) {
      _playNext.value = '${next['id']}';
    }
  }

  Widget _words(Map<String, dynamic> m, bool own) {
    final text = '${m['transcript'] ?? ''}'.trim();
    if (text.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SelectableText(text,
            style: const TextStyle(
                color: CallInk.text, fontSize: 15, height: 1.4)),
      );
    }
    final busy = _writing.contains('${m['id']}');
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: _s.nameColor,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(48, 40),
      ),
      onPressed: busy ? null : () => _toText(m),
      child: Text(busy ? 'Wird aufgeschrieben …' : 'Als Text lesen'),
    );
  }

  Widget _callLine(DmCall c) {
    final time = ChatMessageBubble.clock(c.at.toIso8601String());
    final canLeave =
        c.outgoing && !c.answered && c.ended && _chat.refusal == null;
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
        decoration: BoxDecoration(
          color: CallInk.raised,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CallInk.line),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(c.video ? Icons.videocam_rounded : Icons.phone_rounded,
                    size: 17,
                    color: c.missedByMe ? CallInk.missed : CallInk.text2),
                const SizedBox(width: 8),
                Flexible(
                  child: Text('${c.label}, $time',
                      style: TextStyle(
                          color: c.missedByMe ? CallInk.missed : CallInk.text2,
                          fontSize: 14)),
                ),
                const SizedBox(width: 8),
              ]),
            ),
            if (c.missedByMe)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: CallInk.gold),
                onPressed: () => _call(c.video),
                child: const Text('Zurückrufen'),
              ),
            if (canLeave)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: CallInk.gold),
                onPressed: _hold.tap,
                child: const Text('Sprachnachricht'),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CallInk.text3, fontSize: 13)),
        ),
      );
}

class _Middle extends StatelessWidget {
  const _Middle(this.text, {this.action, this.onTap});
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: CallInk.text2, fontSize: 16, height: 1.5)),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(
                  style: TextButton.styleFrom(foregroundColor: CallInk.gold),
                  onPressed: onTap,
                  child: Text(action!)),
            ],
          ]),
        ),
      );
}
