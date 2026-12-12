// Globale Suche — welt-übergreifende Suche über Chats / Profile / Module.
//
// Aufruf: `GlobalSearchSheet.open(context)`. Öffnet ein Vollbild-
// Dialog-Sheet mit Live-Suche. Debounce 300ms, parallele Queries auf
// drei Tabellen, kategorisiert dargestellt.
//
// Bewusst MVP-scope: nur Tabellen die anon-readable sind (chat_messages
// hat aktuell GRANT-ALL TO anon laut CLAUDE.md; profiles + vorhang_modules
// haben Read-Policies für authentifizierte User). Wenn der User nicht
// angemeldet ist, werden leere Resultate angezeigt.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/buecher/buch_katalog.dart';
import '../models/knowledge_extended_models.dart';
import '../services/unified_knowledge_service.dart';
import '../screens/shared/knowledge_reader_mode.dart';
import '../screens/wissen/buecher/buchseite.dart';
import '../screens/wissen/cinematic_book_reader_screen.dart';
import 'user_quick_profile_sheet.dart';

class GlobalSearchSheet {
  static Future<void> open(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: true,
      barrierLabel: 'Suche schließen',
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => const _GlobalSearchView(),
      transitionBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.97, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class _GlobalSearchView extends StatefulWidget {
  const _GlobalSearchView();

  @override
  State<_GlobalSearchView> createState() => _GlobalSearchViewState();
}

class _GlobalSearchViewState extends State<_GlobalSearchView> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  bool _loading = false;
  List<_Hit> _profiles = const [];
  List<_Hit> _messages = const [];
  List<_Hit> _modules = const [];
  List<_Hit> _knowledge = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChange(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
  }

  Future<void> _search(String q) async {
    final query = q.trim();
    if (query.length < 2) {
      setState(() {
        _profiles = const [];
        _messages = const [];
        _modules = const [];
        _knowledge = const [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);

    final supa = Supabase.instance.client;
    final like = '%${query.replaceAll('%', '').replaceAll('_', '')}%';

    final Future<List<_Hit>> profilesFut = supa
        .from('profiles')
        .select('username,display_name,avatar_url,role')
        .or('username.ilike.$like,display_name.ilike.$like')
        .limit(8)
        .then((rows) => (rows as List)
            .map((r) => _Hit(
                  title: (r['display_name'] as String?)?.isNotEmpty == true
                      ? r['display_name'] as String
                      : (r['username'] as String? ?? '?'),
                  subtitle: '@${r['username'] ?? ''}',
                  category: _HitCategory.profile,
                  data: Map<String, dynamic>.from(r as Map),
                ))
            .toList())
        .onError((_, __) => <_Hit>[]);

    final Future<List<_Hit>> messagesFut = supa
        .from('chat_messages')
        .select('id,username,message,room_id,realm,created_at')
        .ilike('message', like)
        .order('created_at', ascending: false)
        .limit(10)
        .then((rows) => (rows as List)
            .map((r) => _Hit(
                  title: (r['message'] as String?) ?? '',
                  subtitle:
                      '@${r['username'] ?? '?'} · ${r['realm'] ?? ''} / ${r['room_id'] ?? ''}',
                  category: _HitCategory.message,
                  data: Map<String, dynamic>.from(r as Map),
                ))
            .toList())
        .onError((_, __) => <_Hit>[]);

    final Future<List<_Hit>> modulesFut = supa
        .from('vorhang_modules')
        .select('module_code,title,branch,description')
        .or('title.ilike.$like,description.ilike.$like,module_code.ilike.$like')
        .limit(8)
        .then((rows) => (rows as List)
            .map((r) => _Hit(
                  title: (r['title'] as String?) ??
                      (r['module_code'] as String? ?? '?'),
                  subtitle:
                      'Vorhang · ${r['branch'] ?? ''} · ${r['module_code'] ?? ''}',
                  category: _HitCategory.module,
                  data: Map<String, dynamic>.from(r as Map),
                ))
            .toList())
        .onError((_, __) => <_Hit>[]);

    // Local knowledge library (bundled, all 4 worlds). No network needed.
    final Future<List<_Hit>> knowledgeFut = UnifiedKnowledgeService()
        .search(query)
        .then((entries) => entries
            .take(10)
            .map((e) => _Hit(
                  title: e.title,
                  subtitle: '${_worldLabel(e.world)} · ${e.description}',
                  category: _HitCategory.knowledge,
                  data: {'entry': e},
                ))
            .toList())
        .onError((_, __) => <_Hit>[]);

    // Complete books, also without network.
    final books = query.trim().isEmpty
        ? const <_Hit>[]
        : [
            for (final b in buchKatalog.where((b) => b.passtZu(query)).take(8))
              _Hit(
                title: b.titel,
                subtitle: '${_worldLabel(b.welt)} · Buch von ${b.autor}',
                category: _HitCategory.knowledge,
                data: {'buch': b},
              ),
          ];

    try {
      final results = await Future.wait(
              [profilesFut, messagesFut, modulesFut, knowledgeFut])
          .timeout(const Duration(seconds: 6));
      if (!mounted) return;
      setState(() {
        _profiles = results[0];
        _messages = results[1];
        _modules = results[2];
        _knowledge = [...books, ...results[3]];
        _loading = false;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ GlobalSearch error: $e');
      if (mounted) {
        setState(() {
          _knowledge = books;
          _loading = false;
        });
      }
    }
  }

  static String _worldLabel(String world) {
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

  bool get _hasResults =>
      _profiles.isNotEmpty ||
      _messages.isNotEmpty ||
      _modules.isNotEmpty ||
      _knowledge.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final maxWidth = mq.size.width > 720 ? 680.0 : mq.size.width - 32;
    final maxHeight = mq.size.height * 0.78;

    return SafeArea(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: maxWidth,
            constraints: BoxConstraints(maxHeight: maxHeight),
            decoration: WBBoxDecoration(
              color: const Color(0xFF100E0C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFEBBE3A).withValues(alpha: 0.35),
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black54, blurRadius: 28),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                if (_loading)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation(Color(0xFFEBBE3A)),
                  )
                else
                  Container(height: 2, color: Colors.transparent),
                Flexible(child: _buildBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFFEBBE3A), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              autocorrect: false,
              onChanged: _onChange,
              decoration: const InputDecoration(
                hintText: 'Suche User, Wissen, Nachrichten …',
                hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Schließen',
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_ctrl.text.trim().length < 2) {
      return Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Text(
            'Mindestens 2 Zeichen eingeben.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
          ),
        ),
      );
    }
    if (!_loading && !_hasResults) {
      return Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sentiment_dissatisfied_rounded,
                color: Colors.white24, size: 32),
            const SizedBox(height: 10),
            Text(
              'Keine Treffer.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ],
        ),
      );
    }
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        if (_profiles.isNotEmpty) ..._buildSection('Profile', _profiles),
        if (_knowledge.isNotEmpty) ..._buildSection('Wissen', _knowledge),
        if (_messages.isNotEmpty) ..._buildSection('Nachrichten', _messages),
        if (_modules.isNotEmpty) ..._buildSection('Vorhang-Module', _modules),
      ],
    );
  }

  List<Widget> _buildSection(String title, List<_Hit> hits) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          title,
          style: TextStyle(
            color: const Color(0xFFEBBE3A).withValues(alpha: 0.7),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ),
      ...hits.map((h) => _HitTile(hit: h)),
    ];
  }
}

enum _HitCategory { profile, message, module, knowledge }

class _Hit {
  final String title;
  final String subtitle;
  final _HitCategory category;
  final Map<String, dynamic> data;
  const _Hit({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.data,
  });
}

class _HitTile extends StatelessWidget {
  final _Hit hit;
  const _HitTile({required this.hit});

  IconData get _icon {
    switch (hit.category) {
      case _HitCategory.profile:
        return Icons.person_rounded;
      case _HitCategory.message:
        return Icons.chat_bubble_rounded;
      case _HitCategory.module:
        return Icons.school_rounded;
      case _HitCategory.knowledge:
        return Icons.menu_book_rounded;
    }
  }

  Color get _color {
    switch (hit.category) {
      case _HitCategory.profile:
        return const Color(0xFF1970FF);
      case _HitCategory.message:
        return const Color(0xFF9E38FF);
      case _HitCategory.module:
        return const Color(0xFFEBBE3A);
      case _HitCategory.knowledge:
        return const Color(0xFF00E9BB);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _color.withValues(alpha: 0.15),
        child: Icon(_icon, color: _color, size: 18),
      ),
      title: Text(
        hit.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      subtitle: Text(
        hit.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.55),
          fontSize: 14,
        ),
      ),
      onTap: () => _handleTap(context),
    );
  }

  void _handleTap(BuildContext context) {
    final nav = Navigator.of(context);
    switch (hit.category) {
      case _HitCategory.knowledge:
        final entry = hit.data['entry'];
        final book = hit.data['buch'];
        if (book is Buch) {
          nav.pop();
          nav.push(MaterialPageRoute<void>(builder: (_) => BuchAnsicht(book)));
        } else if (entry is KnowledgeEntry) {
          nav.pop();
          nav.push(MaterialPageRoute(
            builder: (_) => entry.type == 'book'
                ? CinematicBookReaderScreen(book: entry)
                : KnowledgeReaderMode(entry: entry, world: entry.world),
          ));
        } else {
          nav.pop();
        }
        break;
      case _HitCategory.profile:
        final username = (hit.data['username'] as String?) ?? '';
        nav.pop();
        if (username.isNotEmpty) {
          UserQuickProfileSheet.show(
            context,
            username: username,
            avatarUrl: hit.data['avatar_url'] as String?,
            displayName: hit.data['display_name'] as String?,
            accent: const Color(0xFF1970FF),
          );
        }
        break;
      case _HitCategory.message:
      case _HitCategory.module:
        // No deep-link target yet — just close.
        nav.pop();
        break;
    }
  }
}
