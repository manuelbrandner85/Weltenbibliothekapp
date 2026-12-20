// Like and comments below a post.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/community_post.dart';
import '../services/chat/user_block_service.dart';
import '../services/community_moderation.dart';
import '../services/community_service.dart';
import '../services/my_role.dart';
import '../utils/wb_error_text.dart';
import '../utils/wb_toast.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import 'community_safety.dart';
import 'wb_empty_text.dart';
import '../services/achievement_service.dart';

class CommunityActionsBar extends StatefulWidget {
  final CommunityPost post;
  final Color accent;
  final bool liked;

  const CommunityActionsBar({
    super.key,
    required this.post,
    required this.accent,
    this.liked = false,
  });

  @override
  State<CommunityActionsBar> createState() => _CommunityActionsBarState();
}

class _CommunityActionsBarState extends State<CommunityActionsBar> {
  final _service = CommunityService();
  late int _likes = widget.post.likes;
  late int _comments = widget.post.comments;
  late bool _liked = widget.liked;
  bool _busy = false;

  @override
  void didUpdateWidget(CommunityActionsBar old) {
    super.didUpdateWidget(old);
    if (identical(old.post, widget.post)) return;
    _likes = widget.post.likes;
    _comments = widget.post.comments;
    _liked = widget.liked;
  }

  void _flip() => setState(() {
        _liked = !_liked;
        _likes += _liked ? 1 : -1;
      });

  Future<void> _toggleLike() async {
    if (_busy) return;
    if (_service.userId == null) {
      WBToast.info(context, 'Melde dich an, um Beiträge zu mögen.');
      return;
    }
    _busy = true;
    _flip();
    try {
      await _service.setLiked(widget.post.id, liked: _liked);
      if (_liked) {
        await AchievementService()
            .countDifferent('social_butterfly', widget.post.id);
      }
    } catch (e) {
      if (mounted) {
        _flip();
        WBToast.error(context, wbErrorText(e));
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _openComments() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF161311),
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CommentSheet(
        post: widget.post,
        accent: widget.accent,
        onCountChanged: (by) {
          if (mounted) {
            setState(() => _comments = (_comments + by).clamp(0, 1 << 31));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          _ActionButton(
            icon: _liked ? Icons.favorite : Icons.favorite_border,
            label: '$_likes',
            color: _liked ? widget.accent : Colors.white60,
            onTap: _toggleLike,
          ),
          const SizedBox(width: 20),
          _ActionButton(
            icon: Icons.mode_comment_outlined,
            label: '$_comments',
            color: Colors.white60,
            onTap: _openComments,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _CommentSheet extends StatefulWidget {
  final CommunityPost post;
  final Color accent;
  final ValueChanged<int> onCountChanged;

  const _CommentSheet({
    required this.post,
    required this.accent,
    required this.onCountChanged,
  });

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  final _service = CommunityService();
  final _ctrl = TextEditingController();
  List<Map<String, dynamic>> _comments = [];
  static final _blocks = UserBlockService.instance;
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _blocks.addListener(_onBlocks);
    _blocks.load().ignore();
    _load();
  }

  void _onBlocks() {
    if (mounted) setState(() {});
  }

  static String _nameOf(Map<String, dynamic> c) =>
      (c['username'] ?? c['profiles']?['username'] ?? 'Anonym').toString();

  void _menu(Map<String, dynamic> c) {
    final id = '${c['id'] ?? ''}';
    final author = c['user_id']?.toString();
    final mine = author != null && author == _service.userId;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF15161A),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) {
        Widget item(IconData icon, String label, VoidCallback run) => ListTile(
              leading: Icon(icon, color: Colors.white70),
              title: Text(label,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              onTap: () {
                Navigator.pop(sheet);
                run();
              },
            );
        return SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (mine)
              item(Icons.delete_outline, 'Löschen', () => _delete(id))
            else ...[
              item(Icons.flag_outlined, 'Melden', () => _report(id)),
              item(Icons.block, '${_nameOf(c)} blockieren',
                  () => confirmAndBlock(context, id: author, name: _nameOf(c))),
              if (MyRole.instance.isTeam)
                item(Icons.delete_outline, 'Als Team entfernen',
                    () => _remove(id)),
            ],
          ]),
        );
      },
    );
  }

  Future<void> _delete(String id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => WBAlertDialog(
        title: const Text('Kommentar löschen?'),
        content: const Text('Der Kommentar wird für alle dauerhaft gelöscht.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await _service.deleteComment(id);
      _gone(id);
    } catch (e) {
      if (mounted) WBToast.error(context, wbErrorText(e));
    }
  }

  void _gone(String id) {
    widget.onCountChanged(-1);
    if (!mounted) return;
    setState(
        () => _comments = _comments.where((c) => '${c['id']}' != id).toList());
    WBToast.success(context, 'Kommentar entfernt');
  }

  Future<void> _report(String id) async {
    final reason = await askReportReason(context, 'den Kommentar');
    if (reason == null) return;
    final problem = await const CommunityModeration().reportComment(id, reason);
    if (!mounted) return;
    if (problem == null) {
      WBToast.success(context, 'Danke, die Meldung ist angekommen.');
    } else {
      WBToast.error(context, problem);
    }
  }

  Future<void> _remove(String id) async {
    final reason = await askRemoveReason(context, 'Kommentar');
    if (reason == null) return;
    final problem =
        await const CommunityModeration().remove('comment', id, reason);
    if (problem == null) {
      _gone(id);
    } else if (mounted) {
      WBToast.error(context, problem);
    }
  }

  @override
  void dispose() {
    _blocks.removeListener(_onBlocks);
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final c = await _service.getComments(widget.post.id);
      if (mounted)
        setState(() {
          _comments = c;
          _loading = false;
          _failed = false;
        });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
      if (_comments.isNotEmpty) WBToast.error(context, wbErrorText(e));
    }
  }

  bool _failed = false;

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _service.commentOnPost(widget.post.id, text);
      _ctrl.clear();
      widget.onCountChanged(1);
      await _load();
    } catch (e) {
      if (mounted) WBToast.error(context, wbErrorText(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final shown = _blocks.filterMessages(_comments).toList(growable: false);
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: WBBoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Text('Kommentare',
                style: TextStyle(
                    color: widget.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const WBListLoading()
                  : shown.isEmpty
                      ? Center(
                          child: _failed
                              ? TextButton(
                                  onPressed: _load,
                                  child: const Text(
                                      'Die Kommentare laden gerade nicht. '
                                      'Noch einmal versuchen',
                                      textAlign: TextAlign.center))
                              : const WBEmptyText('Noch keine Kommentare.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white60)))
                      : ListView.builder(
                          controller: scrollCtrl,
                          padding: const EdgeInsets.all(16),
                          itemCount: shown.length,
                          itemBuilder: (_, i) {
                            final c = shown[i];
                            final user = _nameOf(c);
                            final body =
                                (c['content'] ?? c['comment'] ?? '').toString();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(user,
                                              style: TextStyle(
                                                  color: widget.accent,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14)),
                                          const SizedBox(height: 2),
                                          Text(body,
                                              style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Mehr',
                                    icon: const Icon(Icons.more_vert,
                                        color: Colors.white60, size: 20),
                                    onPressed: () => _menu(c),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
            // Eingabe-Zeile
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Kommentar schreiben...',
                        hintStyle: const TextStyle(color: Colors.white60),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        border: WBInsetBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.send_rounded, color: widget.accent),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
