// 🟢 UPDATE HISTORY SCREEN – Zeigt alle vergangenen Releases und OTA-Patches
//
// Liest public.update_history aus Supabase (read-only, absteigend nach Datum).
// Jeder Eintrag zeigt: Typ (Release/Patch), Version, Datum, Changelog.
// Pull-to-Refresh + Skeleton-Loading + freundlicher Leer-/Fehler-Zustand.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../utils/changelog_translator.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../widgets/wb_empty_text.dart';
import '../../data/neuigkeiten.dart';
import '../../widgets/news/news_item_card.dart';

class UpdateHistoryScreen extends StatefulWidget {
  const UpdateHistoryScreen({super.key});

  static const routeName = '/update_history';

  @override
  State<UpdateHistoryScreen> createState() => _UpdateHistoryScreenState();
}

class _UpdateHistoryScreenState extends State<UpdateHistoryScreen> {
  static const _bg = Color(0xFF090706);
  static const _card = Color(0xFF120F0E);
  static const _cyan = Color(0xFF00E5FF);
  static const _purple = Color(0xFF7C4DFF);

  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      final rows = await Supabase.instance.client
          .from('update_history')
          .select(
              'type, version, patch_number, changelog, published_at, github_run_url')
          .order('published_at', ascending: false)
          .limit(50)
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      setState(() {
        _items = List<Map<String, dynamic>>.from(rows as List);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = 'Laden fehlgeschlagen. Bitte erneut versuchen.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: const WBGlassAppBar(
        title: 'Update-Verlauf',
        world: WBWorld.neutral,
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: WBBoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0E0C0B),
                    Color(0xFF080706),
                    Color(0xFF000004)
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: WBVignette())),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildSkeleton();
    if (_errorMsg != null) return _buildError();
    if (_items.isEmpty) return _buildEmpty();
    return RefreshIndicator(
      color: _cyan,
      backgroundColor: _card,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        itemCount: _items.length,
        itemBuilder: (context, i) => _buildItem(_items[i]),
      ),
    );
  }

  // ── Skeleton ─────────────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      itemCount: 5,
      itemBuilder: (_, __) => _SkeletonCard(),
    );
  }

  // ── Empty ─────────────────────────────────────────────────────────────────

  Widget _buildEmpty() {
    return RefreshIndicator(
      color: _cyan,
      backgroundColor: _card,
      onRefresh: _load,
      child: ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.3),
          Column(
            children: [
              Icon(Icons.history,
                  size: 56, color: Colors.white.withValues(alpha: 0.15)),
              const SizedBox(height: 16),
              WBEmptyText(
                'Noch keine Einträge',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Releases und OTA-Patches erscheinen hier\nnach dem nächsten Workflow-Run.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────────

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off,
                size: 48, color: Colors.white.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            Text(
              _errorMsg!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Erneut versuchen'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _cyan,
                side: BorderSide(color: _cyan.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── List item ─────────────────────────────────────────────────────────────

  Widget _buildItem(Map<String, dynamic> item) {
    final isRelease = item['type'] == 'release';
    final version = item['version'] as String? ?? '?';
    final patchNumber = item['patch_number'] as int?;
    final changelog = item['changelog'] as String?;
    final publishedAt = item['published_at'] as String?;
    final runUrl = item['github_run_url'] as String?;

    final color = isRelease ? _purple : _cyan;
    final label = isRelease ? 'Release' : 'Patch';
    final icon = isRelease ? Icons.new_releases : Icons.bolt;

    String title = 'v$version';
    if (!isRelease && patchNumber != null) title += ' · Patch $patchNumber';

    String? dateStr;
    if (publishedAt != null) {
      try {
        final dt = DateTime.parse(publishedAt).toLocal();
        dateStr =
            '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
      } catch (e) {
        if (kDebugMode) debugPrint('update_history_screen: silent catch -> $e');
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: WBBoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: WBBoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: color, size: 13),
                      const SizedBox(width: 5),
                      Text(label,
                          style: TextStyle(
                              color: color,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ),
                if (dateStr != null)
                  Text(dateStr,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 14)),
              ],
            ),
            if (changelog != null && changelog.isNotEmpty) ...[
              const SizedBox(height: 10),
              // User-freundliche Changelog-Übersetzung statt Roh-Commits
              _FriendlyChangelogCompact(raw: changelog),
            ],
            if (runUrl != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.open_in_new,
                      size: 11, color: Colors.white.withValues(alpha: 0.3)),
                  const SizedBox(width: 4),
                  Text('CI-Run',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 14)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Animated skeleton placeholder ────────────────────────────────────────────

class _SkeletonCard extends StatefulWidget {
  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final alpha = 0.04 + _anim.value * 0.06;
        final bg = Colors.white.withValues(alpha: alpha);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            color: const Color(0xFF120F0E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                _pill(64, 22, bg),
                const SizedBox(width: 10),
                _pill(90, 14, bg),
                const Spacer(),
                _pill(52, 11, bg),
              ]),
              const SizedBox(height: 12),
              _pill(double.infinity, 11, bg),
              const SizedBox(height: 6),
              _pill(220, 11, bg),
            ],
          ),
        );
      },
    );
  }

  Widget _pill(double w, double h, Color c) => Container(
        width: w,
        height: h,
        decoration: WBBoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(6),
        ),
      );
}

/// Kompakte Changelog-Anzeige für die Update-History (eine Zeile pro Item,
/// kleinere Schrift damit mehrere Versionen übersichtlich untereinander
/// passen).
class _FriendlyChangelogCompact extends StatelessWidget {
  final String raw;
  const _FriendlyChangelogCompact({required this.raw});

  @override
  Widget build(BuildContext context) {
    final news = newsFromChangelog(raw);
    if (news != null) {
      return Column(
        children: [
          for (final item in news.items)
            NewsItemCard(item: item, compact: true),
        ],
      );
    }
    final friendly = parseFriendlyChangelog(withoutNewsLine(raw));
    if (friendly.isEmpty) {
      return Text(
        'Keine sichtbaren Änderungen.',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 14,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final cat in friendly.categories)
          if (!cat.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 4),
              child: Row(
                children: [
                  WBEmojiIcon(cat.emoji, size: 12),
                  const SizedBox(width: 5),
                  Text(
                    cat.title,
                    style: TextStyle(
                      color: cat.color,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            for (final item in cat.items)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 2),
                child: Text(
                  '•  $item',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ),
            const SizedBox(height: 4),
          ],
      ],
    );
  }
}
