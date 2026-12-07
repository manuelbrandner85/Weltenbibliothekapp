import 'dart:async';
import 'dart:math' as math;
import '../../widgets/cinematic/wb_adaptive_backdrop.dart';
import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/free_api_service.dart';
import '../../services/openclaw_dashboard_service.dart';
import '../../services/storage_service.dart';
import '../../services/numerology_service.dart';
import '../../models/energie_profile.dart';
import 'package:url_launcher/url_launcher.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import 'energie_live_chat_screen.dart';
import 'energie_community_tab_modern.dart';
import '../../services/chat/recent_rooms_service.dart';
import '../shared/bookmarks_screen.dart';
import '../shared/stats_dashboard_screen.dart';
import '../shared/notification_center_screen.dart';
import '../../services/world_subscription_service.dart';
import '../../config/wb_design.dart';
import 'spirit_tab_modern.dart';
import '../../services/mentor_service.dart';
import '../ursprung/mentor_session_screen.dart';
import 'calculators/tarot_lexicon_screen.dart';
import '../../data/tarot_minor_arcana.dart';
import '../../widgets/mentor_hero_card.dart';
import 'chakra_hub_screen.dart';
import '../../widgets/daily_mantra_banner.dart'; // 🌙 F1 Tages-Mantra
import '../../widgets/daily_path_widget.dart';
import '../../services/spirit_reading_service.dart';
import '../../services/tabbar_service.dart';
import '../../core/storage/unified_storage_service.dart';
import '../../widgets/wb_section_header.dart';
import '../../widgets/wb_collapsible_section.dart';
import '../../core/responsive.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
// ═══════════════════════════════════════════════════════════════════════════
// ENERGIE HOME DASHBOARD V7 – REDESIGN 2026
// "Mystical Cosmos" · Amethyst-Purple · Aura FX · Spiritual Panels
// ═══════════════════════════════════════════════════════════════════════════

class EnergieHomeTabV5 extends StatefulWidget {
  /// Callback zum Umschalten der Bottom-Tab-Navigation des Parents.
  /// Wenn gesetzt: Home-Buttons wie "Spirit" schalten den Tab um,
  /// statt einen neuen Screen zu pushen → identische Darstellung
  /// wie beim direkten Tab-Klick.
  final ValueChanged<int>? onSwitchTab;

  const EnergieHomeTabV5({super.key, this.onSwitchTab});

  @override
  State<EnergieHomeTabV5> createState() => _EnergieHomeTabV5State();
}

class _EnergieHomeTabV5State extends State<EnergieHomeTabV5>
    with TickerProviderStateMixin {
  // ── Animations ─────────────────────────────────────────────────────────
  late AnimationController _auraCtrl;
  late AnimationController _entryCtrl;
  late AnimationController _orbitCtrl;
  late Animation<double> _entryAnim;

  // ── Services ───────────────────────────────────────────────────────────
  final _dash = OpenClawDashboardService();

  // ── Free API ───────────────────────────────────────────────────────────
  final _freeApi = FreeApiService.instance;
  DailyQuote? _dailyQuote;
  SunData? _sunData;
  MoonPhase? _moonPhaseData;
  List<DonkiEvent> _donkiEvents = [];
  bool _cosmicLoading = true;

  // ── State ──────────────────────────────────────────────────────────────
  EnergieProfile? _profile;
  bool _loading = true;
  String? _errorMessage;
  int _articles = 0, _sessions = 0, _bookmarks = 0, _shares = 0;
  List<Map<String, dynamic>> _latestArticles = [];
  List<Map<String, dynamic>> _trending = [];
  int _notifs = 0;
  bool _worldSubscribed = false;
  final _worldSubSvc = WorldSubscriptionService();
  final _scrollCtrl = ScrollController();
  double _scrollOffset = 0;
  Timer? _liveTimer;
  RealtimeChannel? _channel;
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _statsChannel;

  // ── Colors (via WbDesign-Tokens wo möglich) ────────────────────────────
  static const _bg = WbDesign.bgEnergie;
  static const _card = WbDesign.surfaceEnergie;
  static const _cardB = WbDesign.surfaceEnergieAlt;
  static const _purple = WbDesign.energiePurple;
  static const _purpleD = WbDesign.energiePurpleDark;
  static const _purpleL = WbDesign.energiePurpleLight;
  static const _gold = WbDesign.energieGold;
  static const _teal = WbDesign.energieTeal;
  static const _pink = WbDesign.energiePink;
  static const _green = WbDesign.energieGreen;
  static const _indigo = Color(0xFF5C6BC0);

  @override
  void initState() {
    super.initState();
    _auraCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _entryAnim = CurvedAnimation(
      parent: _entryCtrl,
      curve: Curves.easeOutCubic,
    );
    _entryCtrl.forward();
    _scrollCtrl.addListener(() {
      final newOffset = _scrollCtrl.offset;
      if ((newOffset - _scrollOffset).abs() > 1.0) {
        setState(() => _scrollOffset = newOffset);
      }
    });
    _loadAll();
    _loadWorldSubscription();
    _loadCosmicData();
    _startLive();
  }

  @override
  void dispose() {
    _auraCtrl.dispose();
    _entryCtrl.dispose();
    _orbitCtrl.dispose();
    _scrollCtrl.dispose();
    _liveTimer?.cancel();
    _channel?.unsubscribe();
    _notifChannel?.unsubscribe();
    _statsChannel?.unsubscribe();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────
  Future<void> _loadAll() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _errorMessage = null;
      });
    }
    try {
      await Future.wait([_loadProfile(), _loadStats(), _loadContent()]);
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Daten konnten nicht geladen werden. Bitte Verbindung prüfen.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadProfile() async {
    _profile = StorageService().getEnergieProfile();
  }

  Future<void> _loadStats() async {
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return;

      final results = await Future.wait([
        // Eigene Community-Beiträge (Energie-Welt)
        Supabase.instance.client
            .from('community_posts')
            .select('id, likes_count')
            .eq('user_id', uid)
            .eq('world', 'energie'),
        // Eigene Chat-Nachrichten (alle Energie-Räume)
        Supabase.instance.client
            .from('chat_messages')
            .select('id, created_at')
            .eq('user_id', uid)
            .like('room_id', 'energie%')
            .order('created_at', ascending: false)
            .limit(500),
      ]);

      final posts = (results[0] as List?) ?? [];
      final msgs = (results[1] as List?) ?? [];
      final likes = posts.fold<int>(
        0,
        (s, p) => s + ((p['likes_count'] as num?)?.toInt() ?? 0),
      );
      final streak = _calcStreak(
        msgs
            .map((m) => DateTime.tryParse(m['created_at'] as String? ?? ''))
            .whereType<DateTime>()
            .toList(),
      );

      if (mounted) {
        setState(() {
          _articles = posts.length;
          _sessions = msgs.length;
          _bookmarks = likes;
          _shares = streak;
        });
      }
    } catch (_) {}
  }

  int _calcStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;
    final daySet = dates.map((d) => DateTime(d.year, d.month, d.day)).toSet();
    int streak = 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!daySet.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (daySet.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> _loadContent() async {
    try {
      _latestArticles = await _dash.getRecentArticles(
        realm: 'energie',
        limit: 6,
      );
      _trending = await _dash.getTrendingTopics(realm: 'energie', limit: 8);
      final uid = Supabase.instance.client.auth.currentUser?.id ??
          await StorageService().getUserId('energie');
      // Unread-Count direkt aus DB (kein Umweg über getNotifications-Normalisierung)
      final unreadResult = await Supabase.instance.client
          .from('notifications')
          .select('id')
          .eq('user_id', uid!)
          .isFilter('read_at', null);
      if (mounted) {
        setState(() {
          _notifs = (unreadResult as List).length;
        });
      }
    } catch (_) {}
  }

  void _startLive() {
    final client = Supabase.instance.client;

    // Realtime: community_posts → Content + Stats neu laden
    _channel = client.channel('energie_home_content')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'community_posts',
        callback: (_) {
          if (mounted) {
            _loadContent();
            _loadStats();
          }
        },
      )
      ..subscribe();

    // Realtime: chat_messages + community_posts → Stats neu laden
    _statsChannel = client.channel('energie_home_stats')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'chat_messages',
        callback: (_) {
          if (mounted) _loadStats();
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'community_posts',
        callback: (_) {
          if (mounted) _loadStats();
        },
      )
      ..subscribe();

    // Realtime: notifications → Glocken-Badge sofort aktualisieren
    final uid = client.auth.currentUser?.id;
    if (uid != null) {
      _notifChannel = client.channel('energie_home_notifs')
        ..onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (_) {
            if (mounted) setState(() => _notifs++);
          },
        )
        ..onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (_) {
            if (mounted) _refreshNotifCount();
          },
        )
        ..subscribe();
    }

    _liveTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (mounted) _loadAll();
    });
  }

  Future<void> _loadWorldSubscription() async {
    final subscribed = await _worldSubSvc.isSubscribed('energie');
    if (mounted) setState(() => _worldSubscribed = subscribed);
  }

  Future<void> _loadCosmicData() async {
    if (mounted) setState(() => _cosmicLoading = true);
    final results = await Future.wait([
      _freeApi.fetchDailyQuote(tags: 'wisdom,inspirational,spirituality'),
      _freeApi.fetchSunriseSunset(),
      _freeApi.fetchDonkiEvents(daysBack: 7),
    ]);
    if (!mounted) return;
    setState(() {
      _dailyQuote = results[0] as DailyQuote?;
      _sunData = results[1] as SunData?;
      _donkiEvents = (results[2] as List<DonkiEvent>?) ?? [];
      _moonPhaseData = _freeApi.calcMoonPhase();
      _cosmicLoading = false;
    });
  }

  Future<void> _toggleWorldSubscription() async {
    final newState = await _worldSubSvc.toggle('energie');
    if (mounted) {
      setState(() => _worldSubscribed = newState);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newState
                ? '🔔 Artikel-Benachrichtigungen aktiviert'
                : '🔕 Artikel-Benachrichtigungen deaktiviert',
          ),
          duration: const Duration(seconds: 2),
          backgroundColor:
              newState ? const Color(0xFF7C4DFF) : Colors.grey[800],
        ),
      );
    }
  }

  Future<void> _refreshNotifCount() async {
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return;
      final result = await Supabase.instance.client
          .from('notifications')
          .select('id')
          .eq('user_id', uid)
          .isFilter('read_at', null);
      if (mounted) setState(() => _notifs = (result as List).length);
    } catch (_) {}
  }

  // ── Navigation ─────────────────────────────────────────────────────────
  Future<void> _go(Widget screen) =>
      Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));

  /// Zum Spirit-Tab wechseln: bevorzugt via Parent-Tab-Switch
  /// (identisches Look & State wie Bottom-Nav-Klick); fällt auf
  /// Navigator.push zurück, wenn kein Callback vorhanden ist.
  void _openSpiritTab() {
    final cb = widget.onSwitchTab;
    if (cb != null) {
      // Spirit tab index from the single nav source of truth.
      cb(TabBarService.energieSpiritIndex);
    } else {
      _go(const SpiritTabModern());
    }
  }

  void _goArticle(Map<String, dynamic> a) {
    final url = a['url'] as String?;
    if (url != null && url.isNotEmpty) {
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      _go(const KaninchenbauScreen());
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 5) return '🌙 Stille Stunden';
    if (h < 12) return '☀️ Guten Morgen';
    if (h < 17) return '🌤 Guten Tag';
    if (h < 21) return '🌅 Guten Abend';
    return '🌙 Gute Nacht';
  }

  String get _moonPhase {
    final now = DateTime.now();
    final daysSinceNew = now.difference(DateTime(2000, 1, 6)).inDays % 29;
    if (daysSinceNew < 4) return '🌑 Neumond';
    if (daysSinceNew < 8) return '🌒 Zunehmend';
    if (daysSinceNew < 11) return '🌓 Halbmond';
    if (daysSinceNew < 15) return '🌔 Fast Voll';
    if (daysSinceNew < 19) return '🌕 Vollmond';
    if (daysSinceNew < 22) return '🌖 Abnehmend';
    if (daysSinceNew < 26) return '🌗 Halbmond';
    return '🌘 Alt';
  }

  /// E6: Mondphasen-basierte Tagesempfehlung.
  _DailyRec get _dailyRecommendation {
    final now = DateTime.now();
    final daysSinceNew = now.difference(DateTime(2000, 1, 6)).inDays % 29;
    if (daysSinceNew < 4) {
      return _DailyRec(
        theme: 'Neubeginn & Intention',
        tool: 'Numerologie & Tarot',
        hint: 'Der Neumond eignet sich, um Absichten zu setzen.',
        icon: Icons.brightness_3,
      );
    }
    if (daysSinceNew < 11) {
      return _DailyRec(
        theme: 'Wachstum & Aufbau',
        tool: 'Chakren & Affirmationen',
        hint: 'Zunehmender Mond -- Energie aufbauen und naehren.',
        icon: Icons.spa_rounded,
      );
    }
    if (daysSinceNew < 19) {
      return _DailyRec(
        theme: 'Manifestation & Klarheit',
        tool: 'Meditation & Frequenzen',
        hint: 'Vollmond -- Hoehepunkt der Energie, ideal zum Manifestieren.',
        icon: Icons.brightness_7,
      );
    }
    return _DailyRec(
      theme: 'Loslassen & Reinigung',
      tool: 'Schattenarbeit & Atem',
      hint: 'Abnehmender Mond -- bewusst loslassen, was nicht mehr dient.',
      icon: Icons.brightness_4,
    );
  }

  Widget _buildDailyToolRecommendationSliver() {
    final rec = _dailyRecommendation;
    const purple = Color(0xFF7C4DFF);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: GestureDetector(
          onTap: _openSpiritTab,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  purple.withValues(alpha: 0.18),
                  const Color(0xFF26C6DA).withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: purple.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: purple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    rec.icon,
                    color: const Color(0xFFCE93D8),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$_moonEmoji ',
                            style: const TextStyle(fontSize: 13),
                          ),
                          const Text(
                            'TAGES-EMPFEHLUNG',
                            style: TextStyle(
                              color: Color(0xFFCE93D8),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rec.theme,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${rec.tool} · ${rec.hint}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _moonEmoji => _moonPhase.split(' ').first;
  String get _moonName {
    final parts = _moonPhase.split(' ');
    return parts.length > 1 ? parts.skip(1).join(' ') : _moonPhase;
  }

  // ══════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: WbAdaptiveBackdrop(
            fallbackImage: 'assets/backdrops/world_energie.webp',
            videoAsset: 'assets/videos/world_energie_loop.mp4',
            overlayColor: _bg.withValues(alpha: 0.5),
          ),
        ),
        DefaultTextStyle.merge(
          style: const TextStyle(
            decoration: TextDecoration.none,
            decorationColor: Colors.transparent,
            fontFamily: 'Roboto',
            letterSpacing: 0.1,
            height: 1.25,
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                if (_errorMessage != null)
                  Material(
                    color: Colors.transparent,
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFF4A148C),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.wifi_off,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Aktualisieren',
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                              size: 18,
                            ),
                            onPressed: _loadAll,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadAll,
                    color: _purple,
                    backgroundColor: _cardB,
                    displacement: 60,
                    child: CustomScrollView(
                      controller: _scrollCtrl,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        _buildHeroHeader(),
                        // 🧠 Mentor direkt unter Hero -- Top-Sichtbarkeit
                        _buildMentorBanner(),
                        // 🃏 Tageskarte (v95 -- deterministisch pro User+Datum)
                        _buildDailyTarotCard(),
                        _buildMysticBanner(),
                        // 🌙 F1: Tages-Mantra aus daily_mantras-Tabelle (gewichtetes
                        // Random pro Tag, deterministisch via Datum-Seed).
                        const SliverToBoxAdapter(child: DailyMantraBanner()),
                        _buildDailyQuoteSliver(),
                        // ✨ E6: Tages-Empfehlung basierend auf Mondphase
                        _buildDailyToolRecommendationSliver(),
                        _buildCosmicEnergySliver(),
                        _buildLiveStatBanner(),
                        const SliverToBoxAdapter(child: DailyPathWidget()),
                        _buildActionGrid(),
                        const SliverToBoxAdapter(
                          child: _RecentSpiritReadingsSection(),
                        ),
                        _buildRecentRooms(),
                        _buildSectionTitle(
                          'Spirituelle Themen',
                          subtitle: 'Im Fokus',
                        ),
                        _buildTrendingChips(),
                        _buildSectionTitle(
                          'Neueste Artikel',
                          subtitle: 'Wissen & Weisheit',
                        ),
                        _buildArticleCards(),
                        _buildExploreSection(),
                        const SliverPadding(
                            padding: EdgeInsets.only(bottom: 120)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── HERO HEADER ────────────────────────────────────────────────────────
  Widget _buildHeroHeader() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _entryAnim,
        child: SizedBox(
          height: 220,
          child: Stack(
            children: [
              // Aura background
              AnimatedBuilder(
                animation: _orbitCtrl,
                builder: (_, __) => CustomPaint(
                  painter: _AuraPainter(
                    orbitProgress: _orbitCtrl.value,
                    auraProgress: _auraCtrl.value,
                    scrollOffset: _scrollOffset,
                    color: _purple,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              // Fade to bg
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, _bg],
                    stops: const [0.45, 1.0],
                  ),
                ),
              ),
              // Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildAuraOrb(),
                          const SizedBox(width: 14),
                          Expanded(child: _buildGreetingText()),
                          _buildArticleAlertToggle(),
                          const SizedBox(width: 8),
                          _buildNotifBell(),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInlineSearch(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuraOrb() {
    return AnimatedBuilder(
      animation: _auraCtrl,
      builder: (_, __) => GestureDetector(
        onTap: () => _go(const StatsDashboardScreen(world: 'energie')),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _purple.withValues(alpha: 0.45 + _auraCtrl.value * 0.2),
                _purpleD.withValues(alpha: 0.1),
              ],
            ),
            border: Border.all(
              color: _purpleL.withValues(alpha: 0.4 + _auraCtrl.value * 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _purple.withValues(alpha: 0.25 + _auraCtrl.value * 0.2),
                blurRadius: 18,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Center(
            child: Text(
              _profile?.avatarEmoji ?? '✨',
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingText() {
    final name = (_profile?.firstName.isNotEmpty == true)
        ? _profile!.firstName
        : _profile?.username ?? 'Suchende/r';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greeting,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Flexible(
              child: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_profile?.isAdmin() == true) ...[
              const SizedBox(width: 8),
              _AdminBadge(isRoot: _profile!.isRootAdmin()),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            AnimatedBuilder(
              animation: _auraCtrl,
              builder: (_, __) => Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _purple.withValues(alpha: 0.5 + _auraCtrl.value * 0.5),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _purple.withValues(alpha: 0.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Welt der ENERGIE',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildArticleAlertToggle() {
    return Tooltip(
      message: _worldSubscribed
          ? 'Artikel-Alerts deaktivieren'
          : 'Artikel-Alerts aktivieren',
      child: GestureDetector(
        onTap: _toggleWorldSubscription,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _worldSubscribed
                ? _purple.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.17),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _worldSubscribed
                  ? _purple.withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.30),
            ),
          ),
          child: Icon(
            _worldSubscribed ? Icons.newspaper : Icons.newspaper_outlined,
            color: _worldSubscribed ? _purple : Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildNotifBell() {
    return GestureDetector(
      onTap: () async {
        await _go(const NotificationCenterScreen(world: 'energie'));
        _refreshNotifCount();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
            ),
            child: Icon(
              _notifs > 0 ? Icons.notifications : Icons.notifications_outlined,
              color: _notifs > 0 ? _gold : Colors.white,
              size: 22,
            ),
          ),
          if (_notifs > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: _pink,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Text(
                  _notifs > 9 ? '9+' : '$_notifs',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInlineSearch() {
    return GestureDetector(
      onTap: () => _go(const KaninchenbauScreen()),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
          boxShadow: [
            BoxShadow(color: _purple.withValues(alpha: 0.12), blurRadius: 12),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: _purpleL.withValues(alpha: 0.9),
              size: 20,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Spirituelle Themen suchen…',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _purple.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _purple.withValues(alpha: 0.3)),
              ),
              child: const Text(
                'Suche',
                style: TextStyle(
                  color: _purpleL,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── DAILY QUOTE (Quotable API) ─────────────────────────────────────────
  Widget _buildDailyQuoteSliver() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: _cosmicLoading
            ? _cosmicShimmer(80)
            : _dailyQuote == null
                ? const SizedBox.shrink()
                : AnimatedBuilder(
                    animation: _auraCtrl,
                    builder: (_, __) => Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _indigo.withValues(alpha: 0.4),
                            _purpleD.withValues(
                                alpha: 0.6 + _auraCtrl.value * 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _purpleL.withValues(
                            alpha: 0.18 + _auraCtrl.value * 0.08,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('✨', style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              const Text(
                                'Tägliche Weisheit',
                                style: TextStyle(
                                  color: _purpleL,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '"${_dailyQuote!.content}"',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '— ${_dailyQuote!.author}',
                              style: TextStyle(
                                color: _gold.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  // ── COSMIC ENERGY (Moon + Sunrise + NASA DONKI) ─────────────────────────
  Widget _buildCosmicEnergySliver() {
    // B1: the four cosmic cards (Moon, Sun, Tagesenergie, DONKI) are bundled
    // into ONE collapsible "Kosmos heute" panel, folded by default to cut
    // overload. Nothing removed — one tap reveals the full block.
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: _cosmicLoading
            ? _cosmicShimmer(140)
            : WbCollapsibleSection(
                label: 'Kosmos heute',
                accent: _purple,
                accentBright: _purpleL,
                trailing: 'Mond · Sonne · Zahl',
                bodyBuilder: (_) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Mondphase
                        Expanded(child: _buildMoonCard()),
                        const SizedBox(width: 10),
                        // Sonnenaufgang / Sonnenuntergang
                        Expanded(child: _buildSunCard()),
                      ],
                    ),
                    // Numerologische Tagesenergie-Zahl
                    const SizedBox(height: 10),
                    _buildDayEnergyCard(),
                    // NASA DONKI Sonnenstürme
                    if (_donkiEvents.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildDonkiCard(),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  // ── TAGESENERGIE (numerologische Tageszahl) ─────────────────────────────
  /// Reduces today's date to a single numerology digit (1-9) and surfaces its
  /// meaning. Complements the moon/sun cards in the cosmic-energy section.
  Widget _buildDayEnergyCard() {
    final number = NumerologyService().calculateLifePath(DateTime.now());
    final meaning = NumerologyService().getLifePathMeaning(number);
    // Headline = first part before the dash, detail = remainder.
    final dashIdx = meaning.indexOf(' - ');
    final headline = dashIdx > 0 ? meaning.substring(0, dashIdx) : meaning;
    final detail = dashIdx > 0 ? meaning.substring(dashIdx + 3) : '';

    return AnimatedBuilder(
      animation: _auraCtrl,
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _indigo.withValues(alpha: 0.35),
              _purpleD.withValues(alpha: 0.5 + _auraCtrl.value * 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _gold.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            // Big number disc
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    _gold.withValues(alpha: 0.9),
                    _purpleL.withValues(alpha: 0.9),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _gold.withValues(alpha: 0.3 + _auraCtrl.value * 0.2),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TAGESENERGIE',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    headline,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (detail.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Tagesenergie teilen',
              icon: Icon(
                Icons.ios_share,
                color: _gold.withValues(alpha: 0.85),
                size: 20,
              ),
              onPressed: () => _shareDayEnergy(number, headline, detail),
            ),
          ],
        ),
      ),
    );
  }

  void _shareDayEnergy(int number, String headline, String detail) {
    final moon = _moonPhaseData ?? _freeApi.calcMoonPhase();
    final buffer = StringBuffer()
      ..writeln('🌌 Meine Energie des Tages')
      ..writeln()
      ..writeln('🔢 Tagesenergie $number — $headline')
      ..writeln(detail);
    buffer
      ..writeln()
      ..writeln(
        '${moon.emoji} ${moon.name} · ${moon.illuminationPercent}% beleuchtet',
      );
    if (_dailyQuote != null) {
      buffer
        ..writeln()
        ..writeln('✨ "${_dailyQuote!.content}" — ${_dailyQuote!.author}');
    }
    buffer
      ..writeln()
      ..write('— Weltenbibliothek');
    Share.share(buffer.toString().trim(), subject: 'Meine Energie des Tages');
  }

  Widget _buildMoonCard() {
    final moon = _moonPhaseData ?? _freeApi.calcMoonPhase();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _purpleL.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(moon.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(
            moon.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${moon.illuminationPercent}% beleuchtet',
            style: TextStyle(
              color: _purpleL.withValues(alpha: 0.7),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: moon.phase,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                _purpleL.withValues(alpha: 0.7),
              ),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSunCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('☀️', style: TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          const Text(
            'Sonnenenergie',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          if (_sunData != null) ...[
            _sunRow('🌅', 'Aufgang', _sunData!.sunriseFormatted),
            const SizedBox(height: 4),
            _sunRow('🌇', 'Untergang', _sunData!.sunsetFormatted),
            if (_sunData!.dayLength != null) ...[
              const SizedBox(height: 4),
              _sunRow(
                '⏱',
                'Tageslicht',
                '${_sunData!.dayLength!.inHours}h ${_sunData!.dayLength!.inMinutes % 60}min',
              ),
            ],
          ] else
            Text(
              'München · CET',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
        ],
      ),
    );
  }

  Widget _sunRow(String emoji, String label, String value) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white38, fontSize: 11),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: _gold.withValues(alpha: 0.85),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDonkiCard() {
    final latest = _donkiEvents.first;
    final date = latest.parsedStart;
    final dateStr =
        date != null ? '${date.day}.${date.month}.${date.year}' : 'kürzlich';

    return AnimatedBuilder(
      animation: _auraCtrl,
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.orange.withValues(alpha: 0.12 + _auraCtrl.value * 0.06),
              Colors.red.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🌞', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'NASA DONKI — Sonnenaktivität',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_donkiEvents.length} Ereignisse',
                    style: const TextStyle(color: Colors.orange, fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              latest.intensityLabel,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (latest.note != null && latest.note!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                latest.note!.length > 120
                    ? '${latest.note!.substring(0, 120)}…'
                    : latest.note!,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              'Letztes Ereignis: $dateStr · Quelle: NASA DONKI',
              style: const TextStyle(color: Colors.white38, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cosmicShimmer(double height) {
    return AnimatedBuilder(
      animation: _auraCtrl,
      builder: (_, __) => Container(
        height: height,
        decoration: BoxDecoration(
          color: _card.withValues(alpha: 0.5 + _auraCtrl.value * 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ── MYSTIC BANNER (Moon / Spirit Portal) ───────────────────────────────
  Widget _buildMysticBanner() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: GestureDetector(
          onTap: _openSpiritTab,
          child: AnimatedBuilder(
            animation: _auraCtrl,
            builder: (_, __) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _purpleD.withValues(alpha: 0.8),
                    _purple.withValues(alpha: 0.3 + _auraCtrl.value * 0.1),
                    _gold.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _purpleL.withValues(
                    alpha: 0.2 + _auraCtrl.value * 0.1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _purple.withValues(
                      alpha: 0.12 + _auraCtrl.value * 0.08,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Animated moon
                  AnimatedBuilder(
                    animation: _orbitCtrl,
                    builder: (_, __) => Transform.rotate(
                      angle: _orbitCtrl.value * math.pi * 2 * 0.1,
                      child: Text(
                        _moonEmoji,
                        style: TextStyle(fontSize: 36 + _auraCtrl.value * 4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spirituelles Zentrum',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              _moonName,
                              style: TextStyle(
                                color: _purpleL.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Text(
                              '  ·  ',
                              style: TextStyle(
                                color: Colors.white24,
                                fontSize: 12,
                              ),
                            ),
                            const Text(
                              'Chakras · Spirit',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _purple.withValues(alpha: 0.3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Text(
                      'Öffnen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── LIVE STAT BANNER ───────────────────────────────────────────────────
  Widget _buildLiveStatBanner() {
    final stats = [
      _StatDef(
        icon: Icons.edit_note,
        label: 'Beiträge',
        value: _articles,
        color: _purple,
      ),
      _StatDef(
        icon: Icons.chat_bubble_outline,
        label: 'Nachrichten',
        value: _sessions,
        color: _teal,
      ),
      _StatDef(
        icon: Icons.favorite_border,
        label: 'Likes',
        value: _bookmarks,
        color: _pink,
      ),
      _StatDef(
        icon: Icons.local_fire_department,
        label: 'Streak',
        value: _shares,
        color: _gold,
      ),
    ];

    return SliverToBoxAdapter(
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(_entryAnim),
        child: FadeTransition(
          opacity: _entryAnim,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: _cardB,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: stats.asMap().entries.map((e) {
                final i = e.key;
                final s = e.value;
                return Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        _go(const StatsDashboardScreen(world: 'energie')),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: i < stats.length - 1
                          ? BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                            )
                          : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(s.icon, color: s.color, size: 18),
                          const SizedBox(height: 5),
                          _loading
                              ? _Shimmer(w: 26, h: 16, r: 4)
                              : Text(
                                  '${s.value}',
                                  style: TextStyle(
                                    color: s.color,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                          const SizedBox(height: 1),
                          Text(
                            s.label,
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  // ── 🃏 TAGESKARTE (v95) ─────────────────────────────────────────────────
  // Deterministisch pro (User-ID + Datum). Jeder User bekommt heute seine
  // eigene Karte, die ganzen Tag stabil bleibt. Keine SharedPrefs noetig --
  // Seed = Hash aus username+yyyy-MM-dd liefert immer dieselbe Karte.
  Widget _buildDailyTarotCard() {
    final today = DateTime.now();
    final dateKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final seed = '${_profile?.username ?? "anon"}-$dateKey'.hashCode;
    final all = [..._tarotMajor22, ...tarotMinorArcana];
    final card = all[seed.abs() % all.length];
    final reversed = (seed >> 8).isOdd; // ~50% reversed
    final accent = _suiteAccent(card.suit);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TarotLexiconScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.18),
                  Colors.white.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: accent.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Transform.rotate(
                  angle: reversed ? math.pi : 0,
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: 0.55),
                          accent.withValues(alpha: 0.12),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.55),
                        width: 1.4,
                      ),
                    ),
                    child: Text(
                      card.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'TAGESKARTE',
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.9),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (reversed)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.orange.withValues(alpha: 0.5),
                                ),
                              ),
                              child: const Text(
                                'umgekehrt',
                                style: TextStyle(
                                  color: Colors.orangeAccent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reversed ? card.reversedMeaning : card.meaning,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: accent.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _suiteAccent(TarotSuit s) => switch (s) {
        TarotSuit.major => const Color(0xFFFFD54F),
        TarotSuit.wands => const Color(0xFFFF6B6B),
        TarotSuit.cups => const Color(0xFF4FC3F7),
        TarotSuit.swords => const Color(0xFFB39DDB),
        TarotSuit.pentacles => const Color(0xFF81C784),
      };

  // Reduzierte Major-Arcana Liste fuer Daily-Card-Pool.
  static const List<TarotCard> _tarotMajor22 = [
    TarotCard(
      index: 0,
      name: 'Der Narr',
      nameEn: 'The Fool',
      suit: TarotSuit.major,
      emoji: '🃏',
      element: 'Aether',
      meaning: 'Neuer Anfang, naives Vertrauen, Sprung ins Unbekannte.',
      reversedMeaning: 'Unverantwortlichkeit, Naivität ohne Erkenntnis.',
    ),
    TarotCard(
      index: 1,
      name: 'Der Magier',
      nameEn: 'The Magician',
      suit: TarotSuit.major,
      emoji: '🪄',
      element: 'Aether',
      meaning: 'Willenskraft, Manifestation, aktive Schöpfung.',
      reversedMeaning: 'Manipulation, fehlende Konzentration.',
    ),
    TarotCard(
      index: 2,
      name: 'Die Hohepriesterin',
      nameEn: 'The High Priestess',
      suit: TarotSuit.major,
      emoji: '🌙',
      element: 'Aether',
      meaning: 'Intuition, verborgenes Wissen, Stille.',
      reversedMeaning: 'Verdrängung der inneren Stimme.',
    ),
    TarotCard(
      index: 3,
      name: 'Die Herrscherin',
      nameEn: 'The Empress',
      suit: TarotSuit.major,
      emoji: '👑',
      element: 'Aether',
      meaning: 'Fülle, Mutterprinzip, Schöpfung.',
      reversedMeaning: 'Erstickende Fürsorge.',
    ),
    TarotCard(
      index: 4,
      name: 'Der Herrscher',
      nameEn: 'The Emperor',
      suit: TarotSuit.major,
      emoji: '🏛️',
      element: 'Aether',
      meaning: 'Struktur, Vaterprinzip, klare Grenzen.',
      reversedMeaning: 'Starre Tyrannei.',
    ),
    TarotCard(
      index: 5,
      name: 'Der Hierophant',
      nameEn: 'The Hierophant',
      suit: TarotSuit.major,
      emoji: '🔑',
      element: 'Aether',
      meaning: 'Tradition, spirituelle Lehre, Initiation.',
      reversedMeaning: 'Dogmatismus.',
    ),
    TarotCard(
      index: 6,
      name: 'Die Liebenden',
      nameEn: 'The Lovers',
      suit: TarotSuit.major,
      emoji: '💞',
      element: 'Aether',
      meaning: 'Wahl aus dem Herzen, Vereinigung.',
      reversedMeaning: 'Disharmonie, Bindungsangst.',
    ),
    TarotCard(
      index: 7,
      name: 'Der Wagen',
      nameEn: 'The Chariot',
      suit: TarotSuit.major,
      emoji: '🏎️',
      element: 'Aether',
      meaning: 'Triumph durch Willenskraft.',
      reversedMeaning: 'Kontrollverlust.',
    ),
    TarotCard(
      index: 8,
      name: 'Die Kraft',
      nameEn: 'Strength',
      suit: TarotSuit.major,
      emoji: '🦁',
      element: 'Aether',
      meaning: 'Sanfte Stärke, innere Tapferkeit, Geduld.',
      reversedMeaning: 'Selbstzweifel.',
    ),
    TarotCard(
      index: 9,
      name: 'Der Eremit',
      nameEn: 'The Hermit',
      suit: TarotSuit.major,
      emoji: '🕯️',
      element: 'Aether',
      meaning: 'Inneres Licht, Rückzug, Weisheits-Suche.',
      reversedMeaning: 'Isolation.',
    ),
    TarotCard(
      index: 10,
      name: 'Das Rad des Schicksals',
      nameEn: 'Wheel of Fortune',
      suit: TarotSuit.major,
      emoji: '🎡',
      element: 'Aether',
      meaning: 'Wendepunkt, Zyklus, Schicksal.',
      reversedMeaning: 'Widerstand gegen den Wandel.',
    ),
    TarotCard(
      index: 11,
      name: 'Die Gerechtigkeit',
      nameEn: 'Justice',
      suit: TarotSuit.major,
      emoji: '⚖️',
      element: 'Aether',
      meaning: 'Wahrheit, Ausgleich, karmische Balance.',
      reversedMeaning: 'Unfairness.',
    ),
    TarotCard(
      index: 12,
      name: 'Der Gehängte',
      nameEn: 'The Hanged Man',
      suit: TarotSuit.major,
      emoji: '🙃',
      element: 'Aether',
      meaning: 'Perspektivwechsel, Hingabe, freiwillige Pause.',
      reversedMeaning: 'Festhalten, Stagnation.',
    ),
    TarotCard(
      index: 13,
      name: 'Der Tod',
      nameEn: 'Death',
      suit: TarotSuit.major,
      emoji: '💀',
      element: 'Aether',
      meaning: 'Transformation, Ende eines Zyklus, Neugeburt.',
      reversedMeaning: 'Widerstand gegen Veränderung.',
    ),
    TarotCard(
      index: 14,
      name: 'Die Mässigkeit',
      nameEn: 'Temperance',
      suit: TarotSuit.major,
      emoji: '🌊',
      element: 'Aether',
      meaning: 'Alchemie, Balance, geduldige Mischung.',
      reversedMeaning: 'Überschuss, Ungeduld.',
    ),
    TarotCard(
      index: 15,
      name: 'Der Teufel',
      nameEn: 'The Devil',
      suit: TarotSuit.major,
      emoji: '😈',
      element: 'Aether',
      meaning: 'Bindung, Schatten, Sucht.',
      reversedMeaning: 'Befreiung aus alten Mustern.',
    ),
    TarotCard(
      index: 16,
      name: 'Der Turm',
      nameEn: 'The Tower',
      suit: TarotSuit.major,
      emoji: '🗼',
      element: 'Aether',
      meaning: 'Plötzliche Erkenntnis, Zerstörung falscher Strukturen.',
      reversedMeaning: 'Vermeidung der Erschütterung.',
    ),
    TarotCard(
      index: 17,
      name: 'Der Stern',
      nameEn: 'The Star',
      suit: TarotSuit.major,
      emoji: '⭐',
      element: 'Aether',
      meaning: 'Hoffnung, Heilung, Inspiration.',
      reversedMeaning: 'Verlust der Hoffnung.',
    ),
    TarotCard(
      index: 18,
      name: 'Der Mond',
      nameEn: 'The Moon',
      suit: TarotSuit.major,
      emoji: '🌕',
      element: 'Aether',
      meaning: 'Illusion, Unterbewusstes, Traum.',
      reversedMeaning: 'Verwirrung lichtet sich.',
    ),
    TarotCard(
      index: 19,
      name: 'Die Sonne',
      nameEn: 'The Sun',
      suit: TarotSuit.major,
      emoji: '☀️',
      element: 'Aether',
      meaning: 'Lebensfreude, Klarheit, Erfolg.',
      reversedMeaning: 'Vorübergehende Trübung.',
    ),
    TarotCard(
      index: 20,
      name: 'Das Gericht',
      nameEn: 'Judgement',
      suit: TarotSuit.major,
      emoji: '📯',
      element: 'Aether',
      meaning: 'Erwachen, Berufung, höhere Einsicht.',
      reversedMeaning: 'Selbstverurteilung.',
    ),
    TarotCard(
      index: 21,
      name: 'Die Welt',
      nameEn: 'The World',
      suit: TarotSuit.major,
      emoji: '🌍',
      element: 'Aether',
      meaning: 'Vollendung, Ganzheit, Zyklus abgeschlossen.',
      reversedMeaning: 'Unvollendete Aufgaben.',
    ),
  ];

  // ── 🧠 MENTOR HERO CARD (Top-Position, cinematic) ───────────────────────
  Widget _buildMentorBanner() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: MentorHeroCard(
          world: 'energie',
          mentorName: 'Heiler',
          tagline: 'KI-Mentor für Energie & Heilung',
          icon: Icons.favorite_rounded,
          userFirstName: _profile?.firstName,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MentorSessionScreen(
                personality: MentorPersonality.heiler,
                world: 'energie',
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── ACTION GRID ─────────────────────────────────────────────────────────
  Widget _buildActionGrid() {
    final tiles = [
      _TileDef(
        icon: Icons.self_improvement_rounded,
        label: 'Üben & Spirit',
        sub: 'Tools · Meditation · Chakras',
        gradient: [
          const Color(0xFF3E0D6B),
          const Color(0xFF6A1B9A),
          const Color(0xFFAB47BC),
        ],
        badge: 0,
        onTap: _openSpiritTab,
      ),
      _TileDef(
        icon: Icons.forum_rounded,
        label: 'Live Chat',
        sub: 'Spiritueller Austausch',
        gradient: [
          const Color(0xFF004D40),
          const Color(0xFF00796B),
          const Color(0xFF26C6DA),
        ],
        badge: _notifs,
        onTap: () => _go(const EnergieLiveChatScreen()),
      ),
      _TileDef(
        icon: Icons.spa_rounded,
        label: 'Chakras',
        sub: 'Energie & Balance',
        gradient: [
          const Color(0xFF880E4F),
          const Color(0xFFC2185B),
          const Color(0xFFEC407A),
        ],
        badge: 0,
        onTap: () => _go(const ChakraHubScreen()),
      ),
      _TileDef(
        icon: Icons.collections_bookmark_rounded,
        label: 'Gespeichert',
        sub: 'Deine Weisheiten',
        gradient: [
          const Color(0xFF4A3B00),
          const Color(0xFF827717),
          const Color(0xFFFFD54F),
        ],
        badge: _bookmarks > 0 ? _bookmarks : 0,
        onTap: () => _go(const BookmarksScreen()),
      ),
      // Community-Feed (vom Community-Tab ausgelagert).
      _TileDef(
        icon: Icons.dynamic_feed_rounded,
        label: 'Beiträge',
        sub: 'Community-Feed lesen & teilen',
        gradient: [
          const Color(0xFF4A148C),
          const Color(0xFF7B1FA2),
          const Color(0xFFAB47BC),
        ],
        badge: 0,
        onTap: () => _go(const EnergiePostsScreen()),
      ),
    ];

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.2),
            end: Offset.zero,
          ).animate(_entryAnim),
          child: FadeTransition(
            opacity: _entryAnim,
            // Responsive Modul-Grid: 3 Spalten auf Tablets, sonst 2.
            child: _buildActionGridRows(tiles, context.isTablet ? 3 : 2),
          ),
        ),
      ),
    );
  }

  /// Layouts the module tiles into responsive rows of [columns] each.
  /// The last row is padded with empty slots so all tiles keep equal width.
  Widget _buildActionGridRows(List<_TileDef> tiles, int columns) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += columns) {
      final cells = <Widget>[];
      for (var c = 0; c < columns; c++) {
        if (c > 0) cells.add(const SizedBox(width: 10));
        final idx = i + c;
        cells.add(idx < tiles.length
            ? _buildActionTile(tiles[idx])
            : const Expanded(child: SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(Row(children: cells));
    }
    return Column(children: rows);
  }

  Widget _buildActionTile(_TileDef t) {
    return Expanded(
      child: GestureDetector(
        onTap: t.onTap,
        child: Container(
          // Responsive Hoehe: kleine Phones / grosse System-Fonts brauchen
          // mehr Platz fuer Label + Sub, damit nichts abgeschnitten wird.
          height: context.isSmallPhone ? 116 : context.rw(108),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: t.gradient,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: t.gradient.last.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // Decorative circles
                Positioned(
                  right: -16,
                  bottom: -16,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(t.icon, color: Colors.white, size: 20),
                      ),
                      const Spacer(),
                      Text(
                        t.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        t.sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge
                if (t.badge > 0)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        t.badge > 9 ? '9+' : '${t.badge}',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: t.gradient.last,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── SECTION TITLE ──────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title, {String subtitle = ''}) {
    // Unified accent-bar header (Feature A1) — matches all four worlds.
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WbSectionHeader(
                    label: title,
                    accent: _purple,
                    accentBright: _purpleL,
                  ),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5, left: 13),
                      child: Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _go(const KaninchenbauScreen()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _purple.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  'Alle →',
                  style: TextStyle(
                    color: _purpleL,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── RECENT ROOMS ───────────────────────────────────────────────────────
  // dart2js stolpert über const Map<String, Record> → final genutzt.
  static final Map<String, (String, String)> _recentRoomMeta = {
    'meditation': ('🧘', 'Meditation'),
    'astralreisen': ('🌌', 'Astralreisen'),
    'chakren': ('🔥', 'Chakren'),
    'spiritualitaet': ('🔮', 'Spiritualität'),
    'heilung': ('💫', 'Heilung'),
    'tarot': ('🃏', 'Tarot'),
    'astrologie': ('🌠', 'Astrologie'),
  };

  Widget _buildRecentRooms() {
    return SliverToBoxAdapter(
      child: FutureBuilder<List<String>>(
        future: RecentRoomsService.instance.get('energie'),
        builder: (ctx, snap) {
          final rooms = snap.data ?? const <String>[];
          if (rooms.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.history, size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(
                      'Zuletzt besucht',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: rooms.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (c, i) {
                      final id = rooms[i];
                      final meta = _recentRoomMeta[id] ?? ('💬', id);
                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EnergieLiveChatScreen(initialRoom: id),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _purple.withValues(alpha: 0.4),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                meta.$1,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                meta.$2,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── TRENDING CHIPS ─────────────────────────────────────────────────────
  Widget _buildTrendingChips() {
    final topics = _trending.isNotEmpty
        ? _trending
            .map((t) => t['topic'] ?? t['title'] ?? '')
            .whereType<String>()
            .toList()
        : [
            'Meditation',
            'Chakra',
            'Mondkraft',
            'Astrologie',
            'Traumdeutung',
            'Heilung',
            'Bewusstsein',
          ];
    final chipColors = [
      _purple,
      _teal,
      _pink,
      _gold,
      _green,
      _indigo,
      _purpleL,
    ];

    return SliverToBoxAdapter(
      child: SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _loading ? 6 : topics.length,
          itemBuilder: (ctx, i) {
            if (_loading) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _Shimmer(w: 85, h: 36, r: 20),
              );
            }
            final topic = topics[i];
            final c = chipColors[i % chipColors.length];
            return GestureDetector(
              onTap: _openSpiritTab,
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: c.withValues(alpha: 0.3)),
                ),
                child: Text(
                  topic,
                  style: TextStyle(
                    color: c,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── ARTICLE CARDS ──────────────────────────────────────────────────────
  Widget _buildArticleCards() {
    if (_loading) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: List.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _Shimmer(w: double.infinity, h: 88, r: 16),
              ),
            ),
          ),
        ),
      );
    }

    if (_latestArticles.isEmpty) {
      return SliverToBoxAdapter(
        child: GestureDetector(
          onTap: _openSpiritTab,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _purple.withValues(alpha: 0.15)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.auto_stories,
                  color: _purpleL.withValues(alpha: 0.4),
                  size: 44,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Spirit-Inhalte entdecken',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Zum Spirit-Bereich →',
                  style: TextStyle(
                    color: _purpleL,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((ctx, i) {
        if (i >= _latestArticles.length) return null;
        final a = _latestArticles[i];
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _FeaturedArticleCard(
              article: a,
              onTap: () => _goArticle(a),
              accent: _purple,
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            i == _latestArticles.length - 1 ? 0 : 10,
          ),
          child: _ArticleCard(
            article: a,
            onTap: () => _goArticle(a),
            accent: _purple,
          ),
        );
      }, childCount: _latestArticles.length),
    );
  }

  // ── EXPLORE SECTION ────────────────────────────────────────────────────
  Widget _buildExploreSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: GestureDetector(
          onTap: () => _go(const StatsDashboardScreen(world: 'energie')),
          child: AnimatedBuilder(
            animation: _auraCtrl,
            builder: (_, __) => Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _purpleD.withValues(alpha: 0.7),
                    _purple.withValues(alpha: 0.3 + _auraCtrl.value * 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _purple.withValues(
                    alpha: 0.25 + _auraCtrl.value * 0.1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _purple.withValues(
                      alpha: 0.15 + _auraCtrl.value * 0.08,
                    ),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Statistiken & Insights',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Deine spirituelle Reise',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Öffnen',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AURA PAINTER
// ═══════════════════════════════════════════════════════════════════════════
class _AuraPainter extends CustomPainter {
  final double orbitProgress;
  final double auraProgress;
  final double scrollOffset;
  final Color color;

  _AuraPainter({
    required this.orbitProgress,
    required this.auraProgress,
    required this.scrollOffset,
    required this.color,
  });

  static final List<Offset> _stars = List.generate(35, (i) {
    final rng = math.Random(i * 11 + 7);
    return Offset(rng.nextDouble(), rng.nextDouble());
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [Color(0xFF08040F), Color(0xFF0D061A), Color(0xFF080410)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Aura glow
    final glow1 = Paint()
      ..color = color.withValues(
        alpha: 0.06 + math.sin(auraProgress * math.pi) * 0.04,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.3),
      size.width * 0.55,
      glow1,
    );

    final glow2 = Paint()
      ..color = const Color(
        0xFFFFD54F,
      ).withValues(alpha: 0.03 + auraProgress * 0.02)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);
    canvas.drawCircle(
      Offset(size.width * 0.75, size.height * 0.6),
      size.width * 0.3,
      glow2,
    );

    // Orbiting particles
    final particlePaint = Paint()..color = color.withValues(alpha: 0.25);
    for (int p = 0; p < 3; p++) {
      final angle = orbitProgress * math.pi * 2 + p * (math.pi * 2 / 3);
      final radius = 30.0 + p * 15;
      final cx = size.width * 0.75 + math.cos(angle) * radius;
      final cy = size.height * 0.25 + math.sin(angle) * radius * 0.6;
      canvas.drawCircle(
        Offset(cx, cy - scrollOffset * 0.1),
        2.0 + p * 0.5,
        particlePaint,
      );
    }

    // Stars
    final starPaint = Paint();
    for (var i = 0; i < _stars.length; i++) {
      final s = _stars[i];
      final twinkle = math.sin(auraProgress * math.pi * 2 + i * 0.9);
      final alpha = (0.15 + twinkle * 0.12).clamp(0.03, 0.35);
      starPaint.color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height - scrollOffset * 0.12),
        1.0 + (i % 3) * 0.4,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_AuraPainter old) =>
      old.orbitProgress != orbitProgress ||
      old.auraProgress != auraProgress ||
      old.scrollOffset != scrollOffset;
}

// ═══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════

class _AdminBadge extends StatelessWidget {
  final bool isRoot;
  const _AdminBadge({required this.isRoot});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isRoot
                ? [Colors.amber.shade700, Colors.orange.shade500]
                : [const Color(0xFF9C27B0), const Color(0xFF6A1B9A)],
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          isRoot ? '👑 ROOT' : '✨ ADM',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}

class _StatDef {
  final IconData icon;
  final String label;
  final int value;
  final Color color;
  const _StatDef({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}

class _TileDef {
  final IconData icon;
  final String label, sub;
  final List<Color> gradient;
  final int badge;
  final VoidCallback onTap;
  const _TileDef({
    required this.icon,
    required this.label,
    required this.sub,
    required this.gradient,
    required this.badge,
    required this.onTap,
  });
}

class _Shimmer extends StatelessWidget {
  final double w, h, r;
  const _Shimmer({required this.w, required this.h, required this.r});
  @override
  Widget build(BuildContext context) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(r),
        ),
      );
}

// Featured card (large)
class _FeaturedArticleCard extends StatelessWidget {
  final Map<String, dynamic> article;
  final VoidCallback onTap;
  final Color accent;
  const _FeaturedArticleCard({
    required this.article,
    required this.onTap,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final title = (article['title'] ?? 'Artikel').toString();
    final source =
        (article['source'] ?? article['realm'] ?? 'Energie').toString();
    final date =
        (article['created_at'] ?? article['publishedAt'] ?? '').toString();
    final tags = (article['tags'] as List?)?.take(2).toList() ?? [];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFF1A0830), accent.withValues(alpha: 0.12)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'TOP ARTIKEL',
                        style: TextStyle(
                          color: accent,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (date.isNotEmpty)
                  Text(
                    _fmtDate(date),
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.35,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.source_outlined,
                  color: accent.withValues(alpha: 0.7),
                  size: 13,
                ),
                const SizedBox(width: 4),
                Text(
                  source,
                  style: TextStyle(
                    color: accent.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                ...tags.take(2).map(
                      (t) => Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t.toString(),
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: accent,
                    size: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      final diff = DateTime.now().difference(d);
      if (diff.inDays > 7) return '${d.day}.${d.month}.${d.year}';
      if (diff.inDays > 0) return 'vor ${diff.inDays}T';
      if (diff.inHours > 0) return 'vor ${diff.inHours}h';
      return 'jetzt';
    } catch (_) {
      return '';
    }
  }
}

// Normal article card
class _ArticleCard extends StatelessWidget {
  final Map<String, dynamic> article;
  final VoidCallback onTap;
  final Color accent;
  const _ArticleCard({
    required this.article,
    required this.onTap,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final title = (article['title'] ?? 'Artikel').toString();
    final source =
        (article['source'] ?? article['realm'] ?? 'Energie').toString();
    final date =
        (article['created_at'] ?? article['publishedAt'] ?? '').toString();
    final type = (article['type'] ?? 'article').toString();
    final icon = type == 'video'
        ? Icons.play_circle_outline
        : type == 'meditation'
            ? Icons.self_improvement
            : Icons.auto_stories;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFF0E0A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent.withValues(alpha: 0.18)),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        source,
                        style: TextStyle(
                          color: accent.withValues(alpha: 0.7),
                          fontSize: 11,
                        ),
                      ),
                      if (date.isNotEmpty) ...[
                        const Text(
                          ' · ',
                          style: TextStyle(color: Colors.white24, fontSize: 11),
                        ),
                        Text(
                          _fmtDate(date),
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white24,
              size: 13,
            ),
          ],
        ),
      ),
    );
  }

  String _fmtDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      final diff = DateTime.now().difference(d);
      if (diff.inDays > 7) return '${d.day}.${d.month}.${d.year}';
      if (diff.inDays > 0) return 'vor ${diff.inDays}T';
      if (diff.inHours > 0) return 'vor ${diff.inHours}h';
      return 'jetzt';
    } catch (_) {
      return '';
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// LETZTE SPIRIT-READINGS · Surface der gespeicherten Tool-Ergebnisse + Streak
// ═══════════════════════════════════════════════════════════════════════════

class _RecentSpiritReadingsSection extends StatefulWidget {
  const _RecentSpiritReadingsSection();

  @override
  State<_RecentSpiritReadingsSection> createState() =>
      _RecentSpiritReadingsSectionState();
}

class _RecentSpiritReadingsSectionState
    extends State<_RecentSpiritReadingsSection> {
  static const Color _gold = Color(0xFFFFD54F);
  static const Color _accent = Color(0xFF7C4DFF);
  List<SpiritReading> _readings = [];
  int _streak = 0;
  bool _loading = true;

  // dart2js stolpert ueber const Map<String, Record> -> echte Klasse.
  static final Map<String, _ToolMeta> _toolMeta = {
    'tarot': const _ToolMeta('🃏', 'Tarot', Color(0xFF8E5AE2)),
    'runes': const _ToolMeta('ᚱ', 'Runen', Color(0xFF1B5E20)),
    'akasha': const _ToolMeta('🌌', 'Akasha', Color(0xFF7C4DFF)),
    'iching': const _ToolMeta('☯️', 'I-Ging', Color(0xFFD32F2F)),
    'geometry': const _ToolMeta('🔯', 'Geometrie', Color(0xFF00BCD4)),
    'birth_chart': const _ToolMeta('♓', 'Horoskop', Color(0xFF7E57C2)),
    'biorhythm': const _ToolMeta('📊', 'Biorhythmus', Color(0xFF26C6DA)),
    'transformation': const _ToolMeta(
      '🦋',
      'Transformation',
      Color(0xFFFF7043),
    ),
    'human_design': const _ToolMeta('🌀', 'Human Design', Color(0xFF00ACC1)),
    'shamanic_journey': const _ToolMeta('🥁', 'Schamanen', Color(0xFF6D4C41)),
    'affirmation': const _ToolMeta('💫', 'Affirmation', Color(0xFFE91E63)),
    'mantra': const _ToolMeta('🕉️', 'Mantra', Color(0xFFFFB300)),
    'godoracle': const _ToolMeta('🏛️', 'Götter', Color(0xFF6A1B9A)),
    'numerology': const _ToolMeta('🔢', 'Numerologie', Color(0xFF42A5F5)),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final userId = await UnifiedStorageService().getCurrentUserId();
      if (userId == null || userId.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final list = await SpiritReadingService.instance.recentAllTools(
        userId,
        limit: 8,
      );
      // Streak = aufeinanderfolgende Tage mit mind. 1 Reading
      final days = <String>{};
      for (final r in list) {
        days.add(r.createdAt.toIso8601String().substring(0, 10));
      }
      int streak = 0;
      var check = DateTime.now();
      // Toleranz: Tag 0 (heute) ODER Tag 1 (gestern) als Start
      for (int i = 0; i < 60; i++) {
        final key = check.toIso8601String().substring(0, 10);
        if (days.contains(key)) {
          streak++;
        } else if (i == 0) {
          // Heute fehlt, akzeptiere wenn gestern existiert
          check = check.subtract(const Duration(days: 1));
          continue;
        } else {
          break;
        }
        check = check.subtract(const Duration(days: 1));
      }
      if (mounted) {
        setState(() {
          _readings = list;
          _streak = streak;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 130,
        child: WBLoading(world: WBWorld.energie),
      );
    }
    if (_readings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _accent.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Text("✨", style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Noch keine Readings",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Probiere ein Spirit-Tool — Tarot, Runen, I-Ging…",
                      style: TextStyle(color: Colors.white60, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              const Text(
                "✨ Deine Readings",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_streak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _gold.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    "🔥 $_streak",
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _readings.length,
            itemBuilder: (_, i) {
              final r = _readings[i];
              final meta =
                  _toolMeta[r.tool] ?? _ToolMeta('📿', r.tool, _accent);
              final emoji = meta.emoji;
              final label = meta.label;
              final color = meta.color;
              return Container(
                width: 160,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.18),
                      color.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            label,
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        r.summary ?? "—",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          height: 1.3,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _relTime(r.createdAt),
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _relTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 2) return "jetzt";
    if (diff.inHours < 1) return "vor ${diff.inMinutes}m";
    if (diff.inHours < 24) return "vor ${diff.inHours}h";
    if (diff.inDays < 7) return "vor ${diff.inDays}d";
    return "${dt.day}.${dt.month}.";
  }
}

class _ToolMeta {
  final String emoji;
  final String label;
  final Color color;
  const _ToolMeta(this.emoji, this.label, this.color);
}

// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class _DailyRec {
  final String theme;
  final String tool;
  final String hint;
  final IconData icon;
  const _DailyRec({
    required this.theme,
    required this.tool,
    required this.hint,
    required this.icon,
  });
}
