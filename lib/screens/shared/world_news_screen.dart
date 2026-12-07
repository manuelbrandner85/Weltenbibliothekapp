// What is new in a world: rooms, topics and articles.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/favorite.dart';
import '../../services/chat/recent_rooms_service.dart';
import '../../services/openclaw_dashboard_service.dart';
import '../../services/world_subscription_service.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/trending_rooms_section.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb_section_header.dart';
import '../energie/energie_live_chat_screen.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import '../materie/materie_live_chat_screen.dart';

const _roomNames = {
  'politik': 'Politik',
  'geschichte': 'Geschichte',
  'ufo': 'UFOs',
  'verschwoerungen': 'Verschwörungen',
  'wissenschaft': 'Wissenschaft',
  'heilung': 'Heilung',
  'forschung': 'Forschung',
  'meditation': 'Meditation',
  'astralreisen': 'Astralreisen',
  'chakren': 'Chakren',
  'spiritualitaet': 'Spiritualität',
  'tarot': 'Tarot',
  'astrologie': 'Astrologie',
};

const _topics = {
  WBWorld.materie: [
    'UFO',
    'Geopolitik',
    'Technologie',
    'Medien',
    'Wissenschaft',
    'Geschichte',
  ],
  WBWorld.energie: [
    'Meditation',
    'Chakren',
    'Mondzyklus',
    'Numerologie',
    'Traumdeutung',
    'Kristalle',
  ],
};

class WorldNewsScreen extends StatefulWidget {
  const WorldNewsScreen({super.key, required this.world});

  /// Materie or Energie.
  final WBWorld world;

  @override
  State<WorldNewsScreen> createState() => _WorldNewsScreenState();
}

class _WorldNewsScreenState extends State<WorldNewsScreen> {
  final _dash = OpenClawDashboardService();
  final _subscriptions = WorldSubscriptionService();

  bool _loading = true;
  bool _subscribed = false;
  List<Map<String, dynamic>> _articles = [];
  List<String> _trending = [];
  List<String> _rooms = [];

  String get _realm => widget.world.name;

  @override
  void initState() {
    super.initState();
    _load();
    _subscriptions.isSubscribed(_realm).then((v) {
      if (mounted) setState(() => _subscribed = v);
    });
  }

  Future<void> _load() async {
    final articles = await _dash.getRecentArticles(realm: _realm, limit: 10);
    final trending = await _dash.getTrendingTopics(realm: _realm, limit: 8);
    final rooms = await RecentRoomsService.instance.get(_realm);
    if (!mounted) return;
    setState(() {
      _articles = articles;
      _trending = [
        for (final t in trending)
          if ('${t['topic'] ?? t['title'] ?? ''}'.trim().isNotEmpty)
            '${t['topic'] ?? t['title']}'.trim(),
      ];
      _rooms = rooms;
      _loading = false;
    });
  }

  Future<void> _toggleSubscription() async {
    final on = await _subscriptions.toggle(_realm);
    if (!mounted) return;
    setState(() => _subscribed = on);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          on
              ? 'Du bekommst Bescheid, wenn es neue Artikel gibt.'
              : 'Keine Nachrichten mehr zu neuen Artikeln.',
        ),
      ),
    );
  }

  void _go(Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  String _room(String id) =>
      id.startsWith('$_realm-') ? id.substring(_realm.length + 1) : id;

  String _roomName(String id) {
    final room = _room(id);
    return _roomNames[room] ??
        (room.isEmpty ? id : room[0].toUpperCase() + room.substring(1));
  }

  void _openRoom(String id) {
    final room = _room(id);
    _go(
      widget.world == WBWorld.materie
          ? MaterieLiveChatScreen(initialRoom: room)
          : EnergieLiveChatScreen(initialRoom: room),
    );
  }

  void _openTopic(String topic) => _go(KaninchenbauScreen(initialTopic: topic));

  Future<void> _openArticle(Map<String, dynamic> a) async {
    final uri = Uri.tryParse('${a['url'] ?? ''}');
    if (uri != null && uri.hasScheme) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    final title = '${a['title'] ?? ''}'.trim();
    final text =
        '${a['content'] ?? a['summary'] ?? a['description'] ?? ''}'.trim();
    if (text.isEmpty) {
      if (title.isNotEmpty) _openTopic(title);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15161A),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(kWBMargin, 24, kWBMargin, 32),
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            SelectableText(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {
                Navigator.pop(sheet);
                _openTopic(title);
              },
              child: const Text('Dazu recherchieren'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips(Map<String, VoidCallback> items) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in items.entries)
            ActionChip(
              label: Text(e.key),
              onPressed: e.value,
              labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
              backgroundColor: const Color(0xFF1C1D21),
              side: BorderSide.none,
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(widget.world).primary;
    final topics = _trending.isEmpty ? _topics[widget.world]! : _trending;
    return WBSubPage(
      world: widget.world,
      title: 'Neues',
      onRefresh: _load,
      children: [
        Row(
          children: [
            const Expanded(child: WbSectionHeader(label: 'Artikel')),
            IconButton(
              tooltip: _subscribed
                  ? 'Nicht mehr benachrichtigen'
                  : 'Bei neuen Artikeln benachrichtigen',
              icon: Icon(
                _subscribed
                    ? Icons.notifications_active
                    : Icons.notifications_none,
                color: accent,
              ),
              onPressed: _toggleSubscription,
            ),
          ],
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_articles.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Gerade sind keine Artikel da. Zieh die Seite nach unten, um es '
              'noch einmal zu versuchen.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          )
        else
          for (final a in _articles)
            _ArticleRow(
                article: a, accent: accent, onTap: () => _openArticle(a)),
        const SizedBox(height: 28),
        const WbSectionHeader(label: 'Themen zum Nachforschen'),
        const SizedBox(height: 12),
        _chips({for (final t in topics) t: () => _openTopic(t)}),
        if (_rooms.isNotEmpty) ...[
          const SizedBox(height: 28),
          const WbSectionHeader(label: 'Zuletzt besuchte Räume'),
          const SizedBox(height: 12),
          _chips({
            for (final r in _rooms) _roomName(r): () => _openRoom(r),
          }),
        ],
        const SizedBox(height: 28),
        TrendingRoomsSection(
          realm: _realm,
          accent: accent,
          title: 'Gerade besprochen',
          roomName: _roomName,
          onRoomTap: _openRoom,
        ),
      ],
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({
    required this.article,
    required this.accent,
    required this.onTap,
  });

  final Map<String, dynamic> article;
  final Color accent;
  final VoidCallback onTap;

  static String _date(String raw) {
    final d = DateTime.tryParse(raw)?.toLocal();
    if (d == null) return '';
    final hours = DateTime.now().difference(d).inHours;
    if (hours < 1) return 'gerade eben';
    if (hours < 24) return hours == 1 ? 'vor 1 Stunde' : 'vor $hours Stunden';
    final days = hours ~/ 24;
    if (days <= 7) return days == 1 ? 'gestern' : 'vor $days Tagen';
    return '${d.day}.${d.month}.${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final title = '${article['title'] ?? 'Artikel'}';
    final source = '${article['source'] ?? ''}';
    final sub = [
      source,
      _date('${article['created_at'] ?? article['publishedAt'] ?? ''}'),
    ].where((t) => t.isNotEmpty).join(' · ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.3,
                    ),
                  ),
                  if (sub.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        sub,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            FavoriteButton(
              itemId: '${article['id'] ?? article['url'] ?? title}',
              itemType: FavoriteType.research,
              itemTitle: title,
              itemDescription: source,
              itemUrl: article['url']?.toString(),
              size: 20,
              activeColor: accent,
            ),
          ],
        ),
      ),
    );
  }
}
