part of '../home_tab_v5.dart';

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
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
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
  final String photo;
  final int badge;
  final VoidCallback onTap;
  const _TileDef({
    required this.icon,
    required this.label,
    required this.sub,
    required this.photo,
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
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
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
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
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
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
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
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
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
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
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
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: const Color(0xFF0E0A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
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
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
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
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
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
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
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
                        WBEmojiIcon(emoji, size: 18),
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
