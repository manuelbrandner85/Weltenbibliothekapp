import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/community_post.dart';
import '../../services/community_service.dart';
import '../../widgets/community_actions_bar.dart';
import '../../widgets/wb_skeleton.dart';
import '../../widgets/wb_empty_text.dart';
import 'vorhang_live_chat_screen.dart'; // 💬 LIVE-CHAT INTEGRATION

/// Community-Tab der VORHANG-Welt.
///
/// [postsOnly] steuert den Anzeigemodus:
/// - `false` (Default, Community-Tab-Slot): zeigt NUR den Live-Chat.
/// - `true` (via [VorhangPostsScreen] vom Home-Screen): zeigt den
///   Beiträge-Feed inkl. "Beitrag erstellen"-FAB.
class VorhangCommunityTab extends StatefulWidget {
  final bool postsOnly;

  const VorhangCommunityTab({super.key, this.postsOnly = false});

  @override
  State<VorhangCommunityTab> createState() => _VorhangCommunityTabState();
}

/// Eigenständiger Beiträge-Feed-Screen für die VORHANG-Welt.
///
/// Dünner Wrapper, der den Community-Tab im Posts-Modus öffnet. Wird vom
/// Home-Screen über einen "Beiträge"-Eintrag aufgerufen.
class VorhangPostsScreen extends StatelessWidget {
  const VorhangPostsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const VorhangCommunityTab(postsOnly: true);
}

class _VorhangCommunityTabState extends State<VorhangCommunityTab> {
  static const _gold = Color(0xFFC9A84C);
  static const _bg = Color(0xFF000000);
  static const _surface = Color(0xFF0F0809);

  final _service = CommunityService();
  final _client = Supabase.instance.client;
  List<CommunityPost> _posts = [];
  bool _loading = true;
  String _view = 'feed';

  String get _userId => _client.auth.currentUser?.id ?? '';
  String get _username =>
      _client.auth.currentUser?.userMetadata?['username']?.toString() ??
      'Anonym';

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final rows = await _client
          .from('community_posts')
          .select()
          .eq('world', 'vorhang')
          .order('created_at', ascending: false)
          .limit(50);
      if (!mounted) return;
      final all = _parseRows(rows);
      setState(() {
        _posts = all;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<CommunityPost> _parseRows(List<dynamic> rows) {
    return rows
        .map<CommunityPost>((r) => CommunityPost(
              id: r['id']?.toString() ?? '',
              authorUsername: r['author']?.toString() ??
                  r['username']?.toString() ??
                  'Anonym',
              authorAvatar: r['author_avatar']?.toString() ?? '👤',
              content: r['content']?.toString() ?? '',
              createdAt: DateTime.tryParse(r['created_at']?.toString() ?? '') ??
                  DateTime.now(),
              likes: (r['likes_count'] as num?)?.toInt() ?? 0,
              comments: (r['comments_count'] as num?)?.toInt() ?? 0,
              tags: [],
              worldType: WorldType.vorhang, // FIX (U5): war faelschl. energie
            ))
        .toList();
  }

  void _showCreatePost() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Neuer Post',
              style: TextStyle(
                  color: _gold, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              maxLines: 5,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Teile deine Erkenntnisse...',
                hintStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                filled: true,
                fillColor: const Color(0x66000000),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: Colors.black,
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final text = ctrl.text.trim();
                  if (text.isEmpty) return;
                  Navigator.pop(ctx);
                  try {
                    await _client.from('community_posts').insert({
                      'user_id': _userId,
                      'world': 'vorhang',
                      'content': text,
                      'author': _username,
                      'username': _username,
                      'author_avatar': '👤',
                      'tags': <String>[],
                      'likes_count': 0,
                      'comments_count': 0,
                      'shares_count': 0,
                    });
                    _loadPosts();
                  } catch (_) {
                    _loadPosts();
                  }
                },
                child: const Text('Veröffentlichen'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'gerade eben';
    if (diff.inMinutes < 60) return 'vor ${diff.inMinutes} Min.';
    if (diff.inHours < 24) return 'vor ${diff.inHours} Std.';
    return 'vor ${diff.inDays} Tagen';
  }

  List<CommunityPost> get _displayed {
    if (_view == 'mine') {
      return _posts.where((p) => p.authorUsername == _username).toList();
    }
    return _posts;
  }

  @override
  Widget build(BuildContext context) {
    // Community-Tab-Slot: nur Live-Chat. Beiträge-Feed läuft über
    // [VorhangPostsScreen] (postsOnly=true) vom Home-Screen.
    if (!widget.postsOnly) {
      return const VorhangLiveChatScreen();
    }

    // postsOnly: eigenständiger Beiträge-Feed mit zurück-navigierbarer AppBar.
    return WBScaffold(
      world: WBWorld.vorhang,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.vorhang),
        backgroundColor: _surface,
        elevation: 0,
        title: const Text('Beiträge',
            style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: _gold),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _gold,
        foregroundColor: Colors.black,
        onPressed: _showCreatePost,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        color: _gold,
        onRefresh: _loadPosts,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildPillSwitcher()),
            if (_loading)
              // FEATURE (P4): Skeleton statt Spinner -- Premium-Feel.
              const SliverToBoxAdapter(
                child: Column(
                  children: [
                    WBSkeletonListTile(accent: _gold),
                    WBSkeletonListTile(accent: _gold),
                    WBSkeletonListTile(accent: _gold),
                    WBSkeletonListTile(accent: _gold),
                    WBSkeletonListTile(accent: _gold),
                  ],
                ),
              )
            else if (_displayed.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.article_outlined,
                          size: 48, color: _gold.withValues(alpha: 0.4)),
                      const SizedBox(height: 12),
                      const WBEmptyText(
                        'Noch keine Posts — sei der Erste!',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _buildCard(_displayed[i]),
                  childCount: _displayed.length,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: const Color(0x59000000),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vorhang Community',
            style: TextStyle(
              color: _gold,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Teile deine Erkenntnisse',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildPillSwitcher() {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          _pill('Feed', 'feed'),
          const SizedBox(width: 10),
          _pill('Meine Posts', 'mine'),
        ],
      ),
    );
  }

  Widget _pill(String label, String value) {
    final selected = _view == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _view = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.vorhang,
          color: selected ? _gold : _gold.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? _gold : _gold.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : _gold,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildCard(CommunityPost post) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: WBBoxDecoration(
        world: WBWorld.vorhang,
        color: const Color(0x59000000),
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: _gold, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: _gold.withValues(alpha: 0.2),
                  child: Text(
                    post.authorUsername.isNotEmpty
                        ? post.authorUsername[0].toUpperCase()
                        : '?',
                    style: const TextStyle(color: _gold, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    post.authorUsername,
                    style: const TextStyle(
                        color: _gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                ),
                Text(
                  _timeAgo(post.createdAt),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.content,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
            // FEATURE (V7): Like + Kommentar.
            CommunityActionsBar(post: post, accent: _gold),
          ],
        ),
      ),
    );
  }
}
