// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
part of '../world_admin_dashboard.dart';

// ── M3: Moderation-Queue-Screen ────────────────────────────────────
// Shows the one report queue of the worker (/api/admin/reports): user
// reports, reported community posts and reported chat messages. Before,
// this screen read only reported_messages straight from Supabase, so post
// reports never reached anyone and the badge counted something else.
class _ModerationQueueScreen extends StatelessWidget {
  final Color accent;
  final bool isRootAdmin;
  final bool canDelete;
  const _ModerationQueueScreen({
    required this.accent,
    this.isRootAdmin = false,
    this.canDelete = false,
  });

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF080706),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: Colors.transparent,
        title: const Text('Meldungen', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: accent),
      ),
      body: _ReportsInboxTab(
        accent: accent,
        accentBright: accent,
        isRootAdmin: isRootAdmin,
        canDelete: canDelete,
        onChanged: () {},
      ),
    );
  }
}
