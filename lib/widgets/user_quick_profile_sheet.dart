// Quick-Profile-Bottom-Sheet — kurze Vorschau eines Users.
//
// Wird vom Avatar-/Namens-Tap in Chat-Bubbles ausgelöst. Zeigt Username,
// Avatar mit XP-Ring, Level, Welt + Rolle, Online-Status, Bio und Actions
// (Erwähnen + In aktiven Live-Call einladen). Lädt das Profil lazy aus
// `profiles` über Supabase (anon-Read).
//
// Konsolidiert die frühere separate UserProfileSheet — es gibt jetzt nur
// noch dieses eine Sheet für alle Chat-Profil-Previews.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/livekit_call_provider.dart';
import '../screens/calls/call_sheets.dart' show startCall;
import '../screens/freunde/freunde_teile.dart'
    show openDirectChat, openFriendById;
import '../services/calls/call_api.dart' show CallMember;
import '../services/chat/freunde_zaehler.dart' show FriendAcceptLog;
import '../services/chat/friend_service.dart';
import '../services/chat/user_block_service.dart';
import '../services/livestream_invite_service.dart';
import '../services/role_lookup_service.dart';
import '../services/user_service.dart';
import 'xp_avatar_ring.dart';
import 'community_safety.dart';
import 'wb/wb_role_badge.dart';
import '../utils/wb_network_image.dart';
import '../screens/shared/private_rooms_screen.dart';
import '../services/chat/private_room_service.dart' show PrivateRoomMember;

class UserQuickProfileSheet {
  static Future<void> show(
    BuildContext context, {
    required String username,
    String? avatarUrl,
    String? displayName,
    Color accent = const Color(0xFFEBBE3A),
    void Function(String username)? onMention,
    String? privateWorld,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFF100E0C),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _QuickProfileContent(
        username: username,
        initialAvatarUrl: avatarUrl,
        initialDisplayName: displayName,
        accent: accent,
        onMention: onMention,
        privateWorld: privateWorld,
      ),
    );
  }
}

class _QuickProfileContent extends StatefulWidget {
  final String username;
  final String? initialAvatarUrl;
  final String? initialDisplayName;
  final Color accent;
  final void Function(String username)? onMention;

  /// World of the chat; when set, "Privat schreiben" opens a private room.
  final String? privateWorld;

  const _QuickProfileContent({
    required this.username,
    required this.initialAvatarUrl,
    required this.initialDisplayName,
    required this.accent,
    required this.onMention,
    this.privateWorld,
  });

  @override
  State<_QuickProfileContent> createState() => _QuickProfileContentState();
}

class _QuickProfileContentState extends State<_QuickProfileContent> {
  String? _userId;
  String? _avatarUrl;
  String? _displayName;
  String? _role;
  String? _bio;
  String? _world;
  int _xp = 0;
  bool _isOnline = false;
  bool _loading = true;

  /// Friendship with this person: none, friend, asked, asks. Null while
  /// unknown; then the button opens the card, which asks the server.
  String? _friendState;
  bool _friendBusy = false;

  @override
  void initState() {
    super.initState();
    _avatarUrl = widget.initialAvatarUrl;
    _displayName = widget.initialDisplayName;
    UserBlockService.instance.load().ignore();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await Supabase.instance.client
          .from('profiles')
          .select('id,avatar_url,display_name,role,bio,xp,world,last_seen_at')
          .ilike('username', escapeLikePattern(widget.username))
          .limit(1)
          .maybeSingle()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;
      if (res != null) {
        final lastSeen = res['last_seen_at'] as String?;
        bool online = false;
        if (lastSeen != null) {
          final dt = DateTime.tryParse(lastSeen);
          if (dt != null) {
            online =
                DateTime.now().toUtc().difference(dt.toUtc()).inMinutes < 15;
          }
        }
        // Fresh from profiles: the chat and live badges can use it too.
        RoleLookupService.instance
            .seed({res['id']?.toString() ?? '': res['role'] as String?});
        setState(() {
          _userId = res['id']?.toString();
          _avatarUrl = (res['avatar_url'] as String?) ?? _avatarUrl;
          _displayName = (res['display_name'] as String?) ?? _displayName;
          _role = res['role'] as String?;
          _bio = res['bio'] as String?;
          _world = (res['world'] as String?);
          _xp = (res['xp'] as num?)?.toInt() ?? 0;
          _isOnline = online;
          _loading = false;
        });
        _loadFriend();
      } else {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Level via the same formula as PlayerProgress: level = sqrt(xp/100).
  int get _level => math.max(1, math.sqrt(_xp / 100).floor());
  double get _progress {
    final forLevel = _level * _level * 100;
    final forNext = (_level + 1) * (_level + 1) * 100;
    final range = forNext - forLevel;
    if (range <= 0) return 1.0;
    return ((_xp - forLevel) / range).clamp(0.0, 1.0);
  }

  String _worldLabel(String world) {
    switch (world) {
      case 'materie':
        return 'Materie';
      case 'energie':
        return 'Energie';
      case 'vorhang':
        return 'Vorhang';
      case 'ursprung':
        return 'Ursprung';
      default:
        return world;
    }
  }

  bool get _isMe {
    final own = UserService.getCurrentUsername().trim().toLowerCase();
    return _userId == Supabase.instance.client.auth.currentUser?.id ||
        (own.isNotEmpty && own == widget.username.trim().toLowerCase());
  }

  void _call({required bool video}) {
    final nav = Navigator.of(context);
    final person = CallMember(
      id: _userId!,
      name:
          (_displayName?.isNotEmpty ?? false) ? _displayName! : widget.username,
      avatar: _avatarUrl,
      state: '',
    );
    nav.pop();
    startCall(nav.context, [person], video: video);
  }

  Widget _callButton(IconData icon, String label, {required bool video}) =>
      Expanded(
        child: FilledButton.icon(
          onPressed: () => _call(video: video),
          icon: Icon(icon, size: 20),
          label: Text(label),
          style: FilledButton.styleFrom(
            backgroundColor: widget.accent,
            foregroundColor: widget.accent.computeLuminance() > 0.4
                ? Colors.black
                : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );

  Widget _friendButton(IconData icon, String label,
          Future<void> Function(BuildContext context, String id) open) =>
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () {
            final nav = Navigator.of(context);
            final id = _userId!;
            nav.pop();
            open(nav.context, id);
          },
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: widget.accent,
            side: BorderSide(color: widget.accent.withValues(alpha: 0.5)),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );

  Future<void> _loadFriend() async {
    final id = _userId;
    if (id == null || _isMe) return;
    try {
      final p = await FriendService.instance.person(id);
      if (mounted && p != null) setState(() => _friendState = p.state);
    } catch (_) {/* the button opens the card instead */}
  }

  /// Asks or accepts right here, without leaving the chat.
  Future<void> _friendNow() async {
    final id = _userId;
    if (id == null || _friendBusy) return;
    final accept = _friendState == 'asks';
    setState(() => _friendBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final p = accept
          ? await FriendService.instance.answer(id, yes: true)
          : await FriendService.instance.ask(id);
      if (accept && p.isFriend) {
        FriendAcceptLog.instance.accepted(p).ignore();
      }
      if (!mounted) return;
      setState(() => _friendState = p.state);
      messenger.showSnackBar(SnackBar(
          content: Text(p.isFriend
              ? '${p.name} und du seid jetzt Freunde.'
              : 'Anfrage an ${p.name} gesendet.')));
    } on FriendError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _friendBusy = false);
    }
  }

  Widget _friendStateButton() => switch (_friendState) {
        'friend' => _friendButton(Icons.how_to_reg_rounded, 'Befreundet',
            (c, id) => openFriendById(c, id)),
        'asked' => _friendButton(Icons.schedule_rounded, 'Anfrage läuft',
            (c, id) => openFriendById(c, id)),
        'asks' || 'none' => Expanded(
            child: FilledButton.icon(
              onPressed: _friendBusy ? null : _friendNow,
              icon: Icon(
                  _friendState == 'asks'
                      ? Icons.check_rounded
                      : Icons.person_add_rounded,
                  size: 18),
              label: Text(
                  _friendState == 'asks' ? 'Annehmen' : 'Freund werden'),
              style: FilledButton.styleFrom(
                backgroundColor: widget.accent.withValues(alpha: 0.22),
                foregroundColor: widget.accent,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        _ => _friendButton(Icons.person_add_rounded, 'Freund werden',
            (c, id) => openFriendById(c, id)),
      };

  Widget _blockButton() => ListenableBuilder(
        listenable: UserBlockService.instance,
        builder: (context, _) {
          final blocks = UserBlockService.instance;
          final on = blocks.isBlockedSync(widget.username) ||
              blocks.isBlockedSync(_userId);
          return TextButton.icon(
            onPressed: () async {
              if (!on) {
                await confirmAndBlock(context,
                    id: _userId, name: widget.username);
                return;
              }
              final messenger = ScaffoldMessenger.of(context);
              final problem =
                  await blocks.unblock(id: _userId, name: widget.username);
              messenger.showSnackBar(SnackBar(
                  content: Text(problem ??
                      '${widget.username} ist nicht mehr blockiert.')));
            },
            icon: Icon(on ? Icons.lock_open_rounded : Icons.block, size: 18),
            label: Text(on ? 'Blockierung aufheben' : 'Blockieren'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
              minimumSize: const Size.fromHeight(48),
            ),
          );
        },
      );

  Future<void> _inviteToCall({
    required String roomName,
    required String world,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final uid = _userId;
    if (uid == null || uid.isEmpty) return;
    final fromName = UserService.getCurrentUsername();
    final ok = await LivestreamInviteService.instance.invite(
      roomName: roomName,
      world: world,
      fromName: fromName.isNotEmpty ? fromName : 'Jemand',
      userIds: [uid],
    );
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok
            ? '${widget.username} wurde eingeladen'
            : 'Einladung fehlgeschlagen'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name =
        (_displayName?.isNotEmpty ?? false) ? _displayName! : widget.username;

    // Active LiveKit call (if any) -> enables "invite to call".
    final call = ProviderScope.containerOf(context, listen: false)
        .read(livekitCallServiceProvider);
    final hasActiveCall = call.isConnected &&
        call.roomName != null &&
        call.roomName!.isNotEmpty &&
        (_userId?.isNotEmpty ?? false);

    final avatarChild = (_avatarUrl?.isNotEmpty ?? false)
        ? Image(image: wbNetworkImage(_avatarUrl!), fit: BoxFit.cover)
        : Container(
            color: widget.accent.withValues(alpha: 0.2),
            alignment: Alignment.center,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: widget.accent,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 4,
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          // Avatar with XP ring (only when xp is known).
          if (_xp > 0)
            XpAvatarRing(
              progress: _progress,
              level: _level,
              accent: widget.accent,
              size: 88,
              strokeWidth: 4,
              child: avatarChild,
            )
          else
            ClipOval(
              child: SizedBox(width: 76, height: 76, child: avatarChild),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_isOnline) ...[
                const SizedBox(width: 8),
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          if (widget.username != name)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '@${widget.username}',
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ),
          const SizedBox(height: 10),
          // Badges: level, world, role.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (_xp > 0) _chip('Level $_level', widget.accent),
              if (_world != null && _world!.isNotEmpty)
                _chip(_worldLabel(_world!), widget.accent),
              if (wbRoleOf(_role) != null)
                WbRoleBadge(role: _role, size: WbRoleBadgeSize.labelled),
            ],
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
            )
          else if (_bio?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 4),
              child: Text(
                _bio!,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          // ── Actions ──────────────────────────────────────────
          if (!hasActiveCall && _userId != null && !_isMe) ...[
            const SizedBox(height: 18),
            Row(children: [
              _callButton(Icons.phone_rounded, 'Anrufen', video: false),
              const SizedBox(width: 10),
              _callButton(Icons.videocam_rounded, 'Videoanruf', video: true),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              _friendButton(Icons.chat_bubble_outline_rounded, 'Nachricht',
                  (c, id) => openDirectChat(c, id)),
              const SizedBox(width: 10),
              _friendStateButton(),
            ]),
          ],
          if (hasActiveCall) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _inviteToCall(
                  roomName: call.roomName!,
                  world: call.world ?? 'materie',
                ),
                icon: const Icon(Icons.video_call_rounded, size: 20),
                label: const Text('In meinen Live-Call einladen'),
                style: FilledButton.styleFrom(
                  backgroundColor: widget.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          if (widget.privateWorld != null && _userId != null && !_isMe) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  final nav = Navigator.of(context);
                  final member = PrivateRoomMember(
                    id: _userId!,
                    name: _displayName ?? widget.username,
                    avatar: _avatarUrl,
                  );
                  nav.pop();
                  nav.push(MaterialPageRoute<void>(
                    builder: (_) => PrivateRoomsScreen(
                        world: widget.privateWorld!, startWith: member),
                  ));
                },
                icon: const Icon(Icons.lock_outline_rounded, size: 18),
                label: const Text('Privat schreiben'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: widget.accent,
                  side: BorderSide(color: widget.accent.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          if (widget.onMention != null) ...[
            SizedBox(height: hasActiveCall ? 10 : 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onMention!(widget.username);
                },
                icon: const Icon(Icons.alternate_email_rounded, size: 18),
                label: const Text('Erwähnen'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: widget.accent,
                  side: BorderSide(color: widget.accent.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          if (!_loading && !_isMe) ...[
            const SizedBox(height: 6),
            _blockButton(),
          ],
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: WBBoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Escapes `\`, `%` and `_` so a value can be used as a literal (still
/// case-insensitive) ILIKE pattern; otherwise `_` and `%` in usernames act
/// as wildcards and can match a different profile.
String escapeLikePattern(String value) =>
    value.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
