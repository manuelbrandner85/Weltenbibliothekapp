// PREVIEWS (screenshot tests only): part of world_admin_dashboard library.
part of '../world_admin_dashboard.dart';

Widget _adminPreview(Widget child) => Scaffold(
      backgroundColor: _kAdminBg,
      body: SafeArea(child: child),
    );

Widget adminLogPreview(List<Map<String, dynamic>> logs) =>
    _adminPreview(_AuditLogTab(
        world: 'all',
        accent: _kAdminGold,
        accentBright: _kAdminGoldBright,
        isRootAdmin: true,
        sample: logs));

Widget adminLivesPreview(List<Map<String, dynamic>> lives) =>
    _adminPreview(_LivesTab(
        accent: _kAdminGold, accentBright: _kAdminGoldBright, sample: lives));

Widget adminReportsPreview(List<Map<String, dynamic>> reports) =>
    _adminPreview(_ReportsInboxTab(
        accent: _kAdminGold,
        accentBright: _kAdminGoldBright,
        canDelete: true,
        isRootAdmin: true,
        onOpenUser: (_) {},
        onChanged: () {},
        sample: reports));

Widget adminQuizPreview(List<Map<String, dynamic>> questions) =>
    _adminPreview(SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _QuizForm(
          questions: questions,
          accent: _kAdminGold,
          accentBright: _kAdminGoldBright),
    ));

Widget adminAppErrorsPreview(Map<String, dynamic> data) =>
    _adminPreview(SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _AppErrorsSection(accent: _kAdminGold, loader: (_) async => data),
    ));

Widget adminRequestsPreview(List<Map<String, dynamic>> requests) =>
    _adminPreview(_AccountRequestsSection(
        accent: _kAdminGold,
        accentBright: _kAdminGoldBright,
        sample: requests));
