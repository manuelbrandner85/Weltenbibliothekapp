// What is new in a world: rooms, topics and articles.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/favorite.dart';
import '../../services/openclaw_dashboard_service.dart';
import '../../services/world_subscription_service.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb_section_header.dart';
import '../../widgets/global_search_sheet.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import '../wissen/wissen_ort.dart' show WissenArtikelScreen;
import '../wissen/wissen_screen.dart';
import 'welt_live_chat_screen.dart';

// Shown while nothing was read much: whole questions, so a tap leads to
// useful results.
const _topics = {
  WBWorld.materie: [
    'Was hat das Pentagon zu UFOs veröffentlicht?',
    'Wem gehören die großen Medien?',
    'Was steht in den MK-Ultra-Akten?',
    'Wie beeinflussen Konzerne Gesetze?',
    'Was enthüllten die Panama Papers?',
  ],
  WBWorld.energie: [
    'Was macht Meditation mit dem Gehirn?',
    'Woher kommt die Lehre der Chakren?',
    'Beeinflusst der Mond unseren Schlaf?',
    'Warum träumen wir?',
    'Woher kommt die Numerologie?',
  ],
  WBWorld.vorhang: [
    'Wie arbeitet Propaganda?',
    'Was bedeutet das Auge in der Pyramide?',
    'Was zeigte das Milgram-Experiment?',
    'Wie erkennt man ein gefälschtes Foto?',
    'Welche Tricks nutzt Werbung?',
  ],
  WBWorld.ursprung: [
    'Wer baute Göbekli Tepe?',
    'Woher kommt die Sprache?',
    'Was wissen Naturvölker über Heilpflanzen?',
    'Was ist Bewusstsein?',
    'Wie alt sind die ältesten Höhlenbilder?',
  ],
};

/// Worlds whose new articles can be announced (all four since v204).
const _alerts = {
  WBWorld.materie,
  WBWorld.energie,
  WBWorld.vorhang,
  WBWorld.ursprung,
};

class WorldNewsScreen extends StatefulWidget {
  const WorldNewsScreen({super.key, required this.world});

  /// World whose articles, topics and chat are shown.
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

  String get _realm => widget.world.name;

  @override
  void initState() {
    super.initState();
    _load();
    if (!_alerts.contains(widget.world)) return;
    _subscriptions.isSubscribed(_realm).then((v) {
      if (mounted) setState(() => _subscribed = v);
    });
  }

  Future<void> _load() async {
    final articles = await _dash.getRecentArticles(realm: _realm, limit: 10);
    final trending = await _dash.getTrendingTopics(realm: _realm, limit: 8);
    if (!mounted) return;
    setState(() {
      _articles = articles;
      _trending = [
        for (final t in trending)
          if ('${t['topic'] ?? t['title'] ?? ''}'.trim().isNotEmpty)
            '${t['topic'] ?? t['title']}'.trim(),
      ];
      _loading = false;
    });
  }

  Future<void> _toggleSubscription() async {
    final on = !_subscribed;
    final ok = on
        ? await _subscriptions.subscribe(_realm)
        : await _subscriptions.unsubscribe(_realm);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Das hat nicht geklappt. Prüfe bitte, ob du angemeldet '
              'und mit dem Internet verbunden bist.'),
        ),
      );
      return;
    }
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

  void _openChat() => _go(WeltLiveChatScreen(world: widget.world));

  /// Each world researches in its own way: Vorhang searches the whole app,
  /// Ursprung asks the library, Materie and Energie dig in the research.
  void _openTopic(String topic) {
    switch (widget.world) {
      case WBWorld.vorhang:
        GlobalSearchSheet.open(context, frage: topic);
      case WBWorld.ursprung:
        _go(WissenScreen(welt: 'ursprung', frage: topic));
      default:
        _go(KaninchenbauScreen(initialTopic: topic));
    }
  }

  Future<void> _openArticle(Map<String, dynamic> a) async {
    final uri = Uri.tryParse('${a['url'] ?? ''}');
    if (uri != null && uri.hasScheme) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    final title = '${a['title'] ?? ''}'.trim();
    if (a['id'] != null) {
      _go(WissenArtikelScreen(
          id: '${a['id']}', titel: title, welt: widget.world.name));
      return;
    }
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
    final topics = _trending.isEmpty
        ? (_topics[widget.world] ?? const <String>[])
        : _trending;
    return WBSubPage(
      world: widget.world,
      title: 'Neues',
      onRefresh: _load,
      children: [
        Row(
          children: [
            const Expanded(child: WbSectionHeader(label: 'Artikel')),
            if (_alerts.contains(widget.world))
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
            child: WBListLoading(),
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
                article: a,
                world: _realm,
                accent: accent,
                onTap: () => _openArticle(a)),
        const SizedBox(height: 28),
        const WbSectionHeader(label: 'Themen zum Nachforschen'),
        const SizedBox(height: 12),
        _chips({for (final t in topics) t: () => _openTopic(t)}),
        const SizedBox(height: 28),
        const WbSectionHeader(label: 'Mit anderen reden'),
        const SizedBox(height: 12),
        _chips({'Chat öffnen': _openChat}),
      ],
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({
    required this.article,
    required this.world,
    required this.accent,
    required this.onTap,
  });

  final Map<String, dynamic> article;
  final String world;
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
              // The saved list opens the article itself with these.
              metadata: {
                if (article['id'] != null) 'article_id': '${article['id']}',
                'world': world,
              },
              size: 20,
              activeColor: accent,
            ),
          ],
        ),
      ),
    );
  }
}
