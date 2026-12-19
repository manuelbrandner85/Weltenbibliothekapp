// Role badge next to a person's name: crown for the owner (root admin),
// shield for admins, scales for moderators, quill for the editorial team.
// Normal members get nothing.
//
// [WbRoleBadge] draws a known role. [WbUserRoleBadge] looks the role up
// from profiles via RoleLookupService, keyed by the profile id or the
// server-signed LiveKit identity, so nobody can give themselves a badge by
// what they send.
library;

import 'wb_material.dart';

import '../../services/role_lookup_service.dart';
import 'wb_emoji_icon.dart';

enum WbRole { root, admin, moderator, editor }

/// profiles.role in its canonical spelling: trimmed, lower case, runs of
/// spaces and dashes as one underscore ('Root-Admin' -> 'root_admin').
/// The worker (workers/src/lib/chat-sender.js) and the database guard
/// (v207) normalise the same way.
String wbCanonicalRole(String? raw) =>
    (raw ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');

/// Role from a profiles.role value; null for members and unknown values.
/// Only the canonical staff roles get a badge. The server guards are
/// stricter (every role except '', 'user', 'member' counts as staff there),
/// so whatever shows a badge here is also protected there.
WbRole? wbRoleOf(String? raw) {
  switch (wbCanonicalRole(raw)) {
    case 'root_admin':
      return WbRole.root;
    case 'admin':
      return WbRole.admin;
    case 'moderator':
      return WbRole.moderator;
    case 'content_editor':
      return WbRole.editor;
    default:
      return null;
  }
}

/// How a role looks: picture, plain emoji (for text-only places), short
/// label for name lines, long label for profiles, colour.
class WbRoleLook {
  const WbRoleLook({
    required this.art,
    required this.emoji,
    required this.label,
    required this.longLabel,
    required this.color,
  });

  /// Render slug in assets/images/icons3d.
  final String art;
  final String emoji;
  final String label;
  final String longLabel;
  final Color color;
}

const Map<WbRole, WbRoleLook> wbRoleLooks = {
  WbRole.root: WbRoleLook(
    art: 'cab_crown',
    emoji: '👑',
    label: 'Inhaber',
    longLabel: 'Inhaber · Root-Admin',
    color: Color(0xFFE8BF4F),
  ),
  WbRole.admin: WbRoleLook(
    art: 'cab_shield',
    emoji: '🛡️',
    label: 'Admin',
    longLabel: 'Admin',
    color: Color(0xFF6FB1FF),
  ),
  WbRole.moderator: WbRoleLook(
    art: 'scales',
    emoji: '⚖️',
    label: 'Moderator',
    longLabel: 'Moderator',
    color: Color(0xFF5FD08F),
  ),
  WbRole.editor: WbRoleLook(
    art: 'cab_quill',
    emoji: '✏️',
    label: 'Redaktion',
    longLabel: 'Redaktion',
    color: Color(0xFFC39BFF),
  ),
};

/// Look for a profiles.role value, or null when no badge is shown.
WbRoleLook? wbRoleLookOf(String? raw) {
  final r = wbRoleOf(raw);
  return r == null ? null : wbRoleLooks[r];
}

enum WbRoleBadgeSize {
  /// Only the picture on a small dark disc: video tiles, stage seats.
  icon,

  /// Picture and short label: chat name lines, lists.
  compact,

  /// Larger, long label: profile sheets.
  labelled,
}

class WbRoleBadge extends StatelessWidget {
  const WbRoleBadge({
    super.key,
    required this.role,
    this.size = WbRoleBadgeSize.compact,
    this.iconSize,
  });

  /// profiles.role value; members and unknown values draw nothing.
  final String? role;
  final WbRoleBadgeSize size;

  /// Disc diameter for [WbRoleBadgeSize.icon].
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final look = wbRoleLookOf(role);
    if (look == null) return const SizedBox.shrink();
    Widget body;
    if (size == WbRoleBadgeSize.icon) {
      final d = iconSize ?? 22;
      body = Container(
          width: d,
          height: d,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xE6101014),
            border: Border.all(color: look.color, width: 1.4),
            boxShadow: const [
              BoxShadow(color: Color(0x99000000), blurRadius: 4),
            ],
          ),
          child: WBEmojiIcon(look.emoji, art: look.art, size: d * 0.56),
        );
    } else {
        final big = size == WbRoleBadgeSize.labelled;
        body = Container(
          padding: EdgeInsets.symmetric(
              horizontal: big ? 10 : 6, vertical: big ? 4 : 1.5),
          decoration: BoxDecoration(
            color: look.color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: look.color.withValues(alpha: 0.65)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WBEmojiIcon(look.emoji, art: look.art, size: big ? 14 : 11),
              SizedBox(width: big ? 6 : 4),
              Text(
                big ? look.longLabel : look.label,
                maxLines: 1,
                style: TextStyle(
                  color: look.color,
                  fontSize: big ? 13 : 11.5,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        );
    }
    return Semantics(
      label: 'Rolle: ${look.longLabel}',
      child: ExcludeSemantics(child: body),
    );
  }
}

/// Badge for the person behind [identity] (chat user id or LiveKit
/// identity). Shows nothing until profiles says they have a staff role,
/// and nothing for guests or ids that cannot be mapped to a profile.
class WbUserRoleBadge extends StatelessWidget {
  const WbUserRoleBadge({
    super.key,
    required this.identity,
    this.size = WbRoleBadgeSize.compact,
    this.iconSize,
    this.service,
    this.padding = EdgeInsets.zero,
  });

  final String? identity;
  final WbRoleBadgeSize size;
  final double? iconSize;

  /// Lookup to use; the shared one by default.
  final RoleLookupService? service;

  /// Space around the badge, only when one is shown.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (RoleLookupService.profileIdOf(identity) == null) {
      return const SizedBox.shrink();
    }
    final svc = service ?? RoleLookupService.instance;
    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        final role = svc.roleOf(identity);
        if (wbRoleOf(role) == null) return const SizedBox.shrink();
        final badge = WbRoleBadge(role: role, size: size, iconSize: iconSize);
        if (padding == EdgeInsets.zero) return badge;
        return Padding(padding: padding, child: badge);
      },
    );
  }
}
