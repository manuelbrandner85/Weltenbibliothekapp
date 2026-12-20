// Posts of a world: read, write, like, comment, save, report.

import 'dart:async';

import 'package:weltenbibliothek/services/letzter_stand.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/community_post.dart';
import '../../services/chat/user_block_service.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/community_moderation.dart';
import '../../services/community_service.dart';
import '../../services/moderation_queue_service.dart';
import '../../services/my_role.dart';
import '../../services/user_service.dart';
import '../../utils/wb_error_text.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/community_actions_bar.dart';
import '../../widgets/community_safety.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'blocked_people_screen.dart';

const _soft = TextStyle(color: Colors.white60, fontSize: 14);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _heading = TextStyle(
  color: Colors.white,
  fontSize: 20,
  fontWeight: FontWeight.w600,
);
const _sheetColor = Color(0xFF15161A);
const _sheetShape = WBSlabShape(
  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
);

enum _View {
  latest('Neueste'),
  popular('Beliebt'),
  discussed('Diskutiert'),
  photos('Mit Foto'),
  saved('Gespeichert'),
  mine('Meine');

  const _View(this.label);
  final String label;
}

/// Flips the bookmark of a post and returns all bookmarks of the world.
/// The stored list counts, not what a page has in memory.
Future<Set<String>> togglePostBookmark(String world, String postId) async {
  final prefs = await SharedPreferences.getInstance();
  final key = '${world}_bookmarks';
  final ids = {...?prefs.getStringList(key)};
  if (!ids.remove(postId)) ids.add(postId);
  await prefs.setStringList(key, ids.toList());
  return ids;
}

class WorldPostsScreen extends StatefulWidget {
  const WorldPostsScreen(
      {super.key, required this.world, this.postId, this.ownPage = false});

  final WBWorld world;

  /// Post to show on its own first, for example from the search.
  final String? postId;

  /// Opened on its own instead of inside the community tab.
  final bool ownPage;

  @override
  State<WorldPostsScreen> createState() => _WorldPostsScreenState();
}

class _WorldPostsScreenState extends State<WorldPostsScreen> {
  static final _blocks = UserBlockService.instance;

  final _service = CommunityService();
  List<CommunityPost> _posts = const [];
  Set<String> _liked = {};
  Set<String> _saved = {};
  _View _view = _View.latest;
  String? _tag;
  late String? _only = widget.postId;
  bool _loading = true;
  String? _error;

  String get _savedKey => '${widget.world.name}_bookmarks';
  WorldType get _type => WorldType.values.byName(widget.world.name);
  Color get _accent => context.wb.palette(widget.world).primary;

  @override
  void initState() {
    super.initState();
    _blocks.addListener(_onBlocks);
    unawaited(_blocks.load());
    MyRole.instance.addListener(_onBlocks);
    unawaited(MyRole.instance.refresh());
    _load();
  }

  @override
  void dispose() {
    _blocks.removeListener(_onBlocks);
    MyRole.instance.removeListener(_onBlocks);
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    // Before any post shows, also without a connection.
    setState(() {
      _saved = (prefs.getStringList(_savedKey) ?? const []).toSet();
    });
    if (_loading && _posts.isEmpty) {
      final alt = await LetzterStand.sofort(
          () => _service.fetchPosts(worldType: _type));
      if (!mounted) return;
      if (alt != null && alt.isNotEmpty) {
        setState(() {
          _posts = alt;
          _loading = false;
        });
      }
    }
    try {
      final posts = await _service.fetchPosts(worldType: _type);
      final liked = await _service.likedPosts(
          [for (final p in posts) p.id]).catchError((_) => <String>{});
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _liked = liked;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = wbErrorText(e);
      });
    }
  }

  List<CommunityPost> get _shown {
    final list = [
      for (final p in _posts)
        if (!_isBlocked(p) &&
            (_only == null || p.id == _only) &&
            (_tag == null || p.tags.contains(_tag)))
          p,
    ];
    switch (_view) {
      case _View.latest:
        return list;
      case _View.popular:
        return list..sort((a, b) => b.likes.compareTo(a.likes));
      case _View.discussed:
        return list..sort((a, b) => b.comments.compareTo(a.comments));
      case _View.photos:
        return list.where((p) => p.hasMedia && p.isImage).toList();
      case _View.saved:
        return list.where((p) => _saved.contains(p.id)).toList();
      case _View.mine:
        return list.where(_isMine).toList();
    }
  }

  bool _isMine(CommunityPost p) =>
      p.authorId != null && p.authorId == _service.userId;

  Future<void> _toggleSaved(CommunityPost post) async {
    final ids = await togglePostBookmark(widget.world.name, post.id);
    if (mounted) setState(() => _saved = ids);
  }

  void _onBlocks() {
    if (mounted) setState(() {});
  }

  bool _isBlocked(CommunityPost p) =>
      _blocks.isBlockedSync(p.authorUsername) ||
      _blocks.isBlockedSync(p.authorId);

  Future<void> _block(CommunityPost post) =>
      confirmAndBlock(context, id: post.authorId, name: post.authorUsername);

  /// The team removes something of another person, with a reason.
  Future<void> _remove(CommunityPost post) async {
    final reason = await askRemoveReason(context, 'Beitrag');
    if (reason == null || !mounted) return;
    final problem =
        await const CommunityModeration().remove('post', post.id, reason);
    if (!mounted) return;
    if (problem != null) {
      WBToast.error(context, problem);
      return;
    }
    WBToast.success(context, 'Beitrag entfernt');
    await _load();
  }

  Future<void> _write([CommunityPost? post]) async {
    if (_service.userId == null) {
      WBToast.info(context, 'Melde dich an, um Beiträge zu schreiben.');
      return;
    }
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _sheetColor,
      shape: _sheetShape,
      builder: (_) => _Composer(world: widget.world, type: _type, post: post),
    );
    if (done == true) await _load();
  }

  Future<void> _delete(CommunityPost post) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('Beitrag löschen?'),
        content: const Text('Der Beitrag wird für alle dauerhaft gelöscht.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await _service.deletePost(post.id, post.authorUsername);
      await _load();
      if (mounted) WBToast.success(context, 'Beitrag gelöscht');
    } catch (e) {
      if (mounted) WBToast.error(context, wbErrorText(e));
    }
  }

  Future<void> _report(CommunityPost post) async {
    final reason = await askReportReason(context, 'den Beitrag');
    if (reason == null) return;
    final sent = await ModerationQueueService.instance.reportPost(
      postId: post.id,
      reporterId: _service.userId ?? UserService.getCurrentUserId(),
      reporterName: UserService.getCurrentUsername(),
      authorUsername: post.authorUsername,
      reason: reason,
    );
    if (!mounted) return;
    if (sent) {
      WBToast.success(context, 'Danke, die Meldung ist angekommen.');
    } else {
      WBToast.error(
          context, 'Die Meldung ging nicht durch. Versuch es erneut.');
    }
  }

  void _menu(CommunityPost post) {
    final mine = _isMine(post);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _sheetColor,
      shape: _sheetShape,
      builder: (sheet) {
        Widget item(IconData icon, String label, VoidCallback run) => ListTile(
              leading: Icon(icon, color: Colors.white70),
              title: Text(label, style: _text),
              onTap: () {
                Navigator.pop(sheet);
                run();
              },
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(Icons.ios_share_rounded, 'Teilen', () => _share(post)),
              if (mine) ...[
                item(Icons.edit, 'Bearbeiten', () => _write(post)),
                item(Icons.delete_outline, 'Löschen', () => _delete(post)),
              ] else ...[
                item(Icons.flag_outlined, 'Melden', () => _report(post)),
                item(
                  Icons.block,
                  '${post.authorUsername} blockieren',
                  () => _block(post),
                ),
                if (MyRole.instance.isTeam)
                  item(Icons.delete_outline, 'Als Team entfernen',
                      () => _remove(post)),
              ],
            ],
          ),
        );
      },
    );
  }

  void _share(CommunityPost post) =>
      Share.share('${post.content}\n\nAus der Weltenbibliothek');

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    return WBScaffold(
      world: widget.world,
      appBar: widget.ownPage
          ? WBGlassAppBar(world: widget.world, title: 'Beiträge')
          : null,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'write_${widget.world.name}',
        onPressed: _write,
        backgroundColor: _accent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.edit),
        label: const Text('Schreiben'),
      ),
      body: RefreshIndicator(
        color: _accent,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(kWBMargin, 4, kWBMargin, 110),
          children: [
            WBTabs(
              world: widget.world,
              labels: [for (final v in _View.values) v.label],
              selected: _view.index,
              onSelected: (i) => setState(() => _view = _View.values[i]),
            ),
            const SizedBox(height: 14),
            if (_tag != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _tag = null),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text('Nur $_tag'),
                  style: TextButton.styleFrom(foregroundColor: _accent),
                ),
              ),
            if (_only != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _only = null),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Alle Beiträge zeigen'),
                  style: TextButton.styleFrom(foregroundColor: _accent),
                ),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: WBLoading(),
              )
            else if (_error != null && _posts.isEmpty)
              _Note(
                _error!,
                action: 'Nochmal laden',
                accent: _accent,
                onTap: () {
                  setState(() => _loading = true);
                  _load();
                },
              )
            else if (shown.isEmpty)
              _Note(_emptyText, accent: _accent)
            else
              for (final p in shown) _card(p),
            if (_blocks.people.isNotEmpty && !_loading)
              TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const BlockedPeopleScreen())),
                style: TextButton.styleFrom(foregroundColor: _accent),
                child:
                    Text('Blockierte Personen (${_blocks.people.length})'),
              ),
          ],
        ),
      ),
    );
  }

  String get _emptyText {
    if (_only != null) {
      return 'Dieser Beitrag ist nicht mehr unter den neuesten hundert.';
    }
    if (_tag != null) return 'Zu diesem Stichwort gibt es hier nichts.';
    switch (_view) {
      case _View.photos:
        return 'Noch kein Beitrag mit Foto.';
      case _View.saved:
        return 'Tippe bei einem Beitrag auf das Lesezeichen. Dann steht er '
            'hier.';
      case _View.mine:
        return 'Du hast hier noch nichts geschrieben.';
      case _View.latest:
      case _View.popular:
      case _View.discussed:
        return 'Noch keine Beiträge. Schreib den ersten.';
    }
  }

  Widget _card(CommunityPost post) {
    final saved = _saved.contains(post.id);
    return Padding(
      key: ValueKey(post.id),
      padding: const EdgeInsets.only(bottom: 14),
      child: WBPanel(
        world: widget.world,
        padding: const EdgeInsets.fromLTRB(18, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: PlainText(
                    '${post.authorUsername}, ${_ago(post.createdAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _soft,
                  ),
                ),
                IconButton(
                  tooltip: saved ? 'Nicht mehr speichern' : 'Speichern',
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_border,
                    color: saved ? _accent : Colors.white60,
                  ),
                  onPressed: () => _toggleSaved(post),
                ),
                IconButton(
                  tooltip: 'Mehr',
                  icon: const Icon(Icons.more_vert, color: Colors.white60),
                  onPressed: () => _menu(post),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlainText(post.content, style: _text),
                  if (post.hasMedia && post.isImage) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        post.mediaUrl!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Text(
                          'Das Foto lässt sich gerade nicht laden.',
                          style: _soft,
                        ),
                      ),
                    ),
                  ],
                  if (post.tags.isNotEmpty)
                    Wrap(
                      spacing: 14,
                      children: [
                        for (final t in post.tags)
                          TextButton(
                            onPressed: () => setState(() => _tag = t),
                            style: TextButton.styleFrom(
                              foregroundColor: _accent,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(44, 44),
                            ),
                            child: Text(t),
                          ),
                      ],
                    ),
                  CommunityActionsBar(
                    post: post,
                    accent: _accent,
                    liked: _liked.contains(post.id),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _ago(DateTime time) {
    final d = DateTime.now().difference(time);
    if (d.inMinutes < 1) return 'gerade eben';
    if (d.inMinutes < 60) return 'vor ${d.inMinutes} Min.';
    if (d.inHours < 24) return 'vor ${d.inHours} Std.';
    if (d.inDays == 1) return 'gestern';
    if (d.inDays < 14) return 'vor ${d.inDays} Tagen';
    return 'am ${time.day}.${time.month}.${time.year}';
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {required this.accent, this.action, this.onTap});

  final String text;
  final Color accent;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Text(text, textAlign: TextAlign.center, style: _text),
            if (action != null)
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(foregroundColor: accent),
                child: Text(action!),
              ),
          ],
        ),
      );
}

/// Writes a new post or changes an own one. Unsent text is kept as a draft.
class _Composer extends StatefulWidget {
  const _Composer({required this.world, required this.type, this.post});

  final WBWorld world;
  final WorldType type;
  final CommunityPost? post;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  late final _content = TextEditingController(text: widget.post?.content);
  late final _tags = TextEditingController(text: widget.post?.tags.join(', '));
  String? _photoUrl;
  bool _uploading = false;
  bool _sending = false;

  bool get _isNew => widget.post == null;
  String get _draftKey => 'post_draft_${widget.type.name}';

  @override
  void initState() {
    super.initState();
    if (_isNew) {
      SharedPreferences.getInstance().then((prefs) {
        final draft = prefs.getString(_draftKey) ?? '';
        if (mounted && _content.text.isEmpty) _content.text = draft;
      });
    }
  }

  @override
  void dispose() {
    _content.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _keepDraft(String text) async {
    if (!_isNew) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, text);
  }

  Future<void> _addPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      final result = await CloudflareApiService().uploadMedia(
        fileBytes: await file.readAsBytes(),
        fileName: '${DateTime.now().millisecondsSinceEpoch}_${file.name}',
        mediaType: 'image',
        worldType: widget.type.name,
        username: UserService.getCurrentUsername(),
      );
      if (mounted) setState(() => _photoUrl = result['media_url']?.toString());
    } catch (e) {
      if (mounted) WBToast.error(context, wbErrorText(e));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _send() async {
    final content = _content.text.trim();
    if (content.isEmpty) {
      WBToast.info(context, 'Schreib zuerst etwas.');
      return;
    }
    final tags = [
      for (final t in _tags.text.split(','))
        if (t.trim().isNotEmpty) t.trim(),
    ];
    setState(() => _sending = true);
    try {
      final service = CommunityService();
      if (_isNew) {
        await service.createPost(
          username: await UserService.getCurrentUsernameAsync(),
          content: content,
          tags: tags,
          worldType: widget.type,
          mediaUrl: _photoUrl,
          mediaType: _photoUrl == null ? null : 'image',
        );
        await _keepDraft('');
      } else {
        await service.editPost(widget.post!.id, content: content, tags: tags);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      WBToast.error(context, wbErrorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(widget.world).primary;
    InputDecoration field(String hint) => InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color(0x66000000),
          border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        kWBMargin,
        20,
        kWBMargin,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_isNew ? 'Neuer Beitrag' : 'Beitrag bearbeiten',
              style: _heading),
          const SizedBox(height: 4),
          const Text('Alle Mitglieder können ihn lesen.', style: _soft),
          const SizedBox(height: 14),
          TextField(
            controller: _content,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            style: _text,
            decoration: field('Was möchtest du teilen?'),
            onChanged: _keepDraft,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tags,
            style: _text,
            decoration: field('Stichwörter, mit Komma getrennt'),
          ),
          if (_photoUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(_photoUrl!, height: 160, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (_isNew)
                TextButton.icon(
                  onPressed: _uploading
                      ? null
                      : _photoUrl == null
                          ? _addPhoto
                          : () => setState(() => _photoUrl = null),
                  style: TextButton.styleFrom(foregroundColor: accent),
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    _uploading
                        ? 'Foto lädt'
                        : _photoUrl == null
                            ? 'Foto'
                            : 'Foto entfernen',
                  ),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _sending || _uploading ? null : _send,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                ),
                child: Text(_isNew ? 'Veröffentlichen' : 'Speichern'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
