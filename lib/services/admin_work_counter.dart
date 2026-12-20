// Open admin work (reports + name requests + videos waiting) for the badge on
// the admin entry points. One shared notifier: the admin start page pushes
// its fresh numbers in, the entry points read them. Loads at most every two
// minutes; a failing or offline call keeps the last known number.
import 'package:flutter/foundation.dart';

import '../core/constants/roles.dart';
import 'admin_access.dart';
import 'admin_api_client.dart';
import 'admin_dashboard_api.dart';
import 'world_admin_service.dart';

class AdminWorkCounter extends ChangeNotifier {
  AdminWorkCounter._();

  static final AdminWorkCounter instance = AdminWorkCounter._();

  int _reports = 0;
  int _names = 0;
  int _videos = 0;
  int _requests = 0;
  DateTime? _lastLoaded;
  Future<void>? _running;

  int get openReports => _reports;
  int get pendingUsernameRequests => _names;
  int get pendingVideos => _videos;

  /// Sum shown in the badge.
  int get total => adminOpenWork(
        openReports: _reports,
        pendingUsernameRequests: _names,
        pendingVideos: _videos,
        accountRequests: _requests,
      );

  /// Numbers loaded elsewhere (admin start page). Counts as a fresh load.
  void setCounts({
    required int openReports,
    required int pendingUsernameRequests,
    required int pendingVideos,
    required int accountRequests,
  }) {
    _lastLoaded = DateTime.now();
    if (openReports == _reports &&
        pendingUsernameRequests == _names &&
        pendingVideos == _videos &&
        accountRequests == _requests) {
      return;
    }
    _reports = openReports;
    _names = pendingUsernameRequests;
    _videos = pendingVideos;
    _requests = accountRequests;
    notifyListeners();
  }

  /// Load again when the last load is older than two minutes (or [force]).
  /// Only call this for admins: the endpoints refuse everyone else.
  /// [role] decides which numbers count for this person.
  Future<void> refresh({required String? role, bool force = false}) {
    if (!force && !adminCountsStale(_lastLoaded, DateTime.now())) {
      return Future<void>.value();
    }
    return _running ??= _load(role).whenComplete(() => _running = null);
  }

  Future<void> _load(String? role) async {
    var reports = _reports;
    var names = _names;
    var videos = _videos;
    var requests = _requests;
    var anyOk = false;
    await Future.wait([
      () async {
        try {
          final d =
              await WorldAdminServiceV162.getReports(status: 'open', limit: 1);
          if (d != null) {
            reports = ((d['counts'] as Map?)?['open'] as num?)?.toInt() ?? 0;
            anyOk = true;
          }
        } catch (_) {/* offline: keep the last number */}
      }(),
      () async {
        try {
          final d = await AdminApiClient.instance
              .getJson('/api/admin/username-change-requests');
          names = (d['total'] as num?)?.toInt() ??
              (d['requests'] as List?)?.length ??
              0;
          anyOk = true;
        } catch (_) {/* offline: keep the last number */}
      }(),
      () async {
        try {
          // Only admins decide about videos; nobody else gets the number.
          videos = !AppRoles.canCreateAnnouncements(role)
              ? 0
              : (await WorldAdminServiceV162.getPendingVideos(
                      throwOnError: true))
                  .length;
          anyOk = true;
        } catch (_) {/* offline: keep the last number */}
      }(),
      () async {
        try {
          requests = !AppRoles.canViewUserList(role)
              ? 0
              : (await AdminDashboardApi.accountRequests()).length;
          anyOk = true;
        } catch (_) {/* offline: keep the last number */}
      }(),
    ]);
    // Nothing answered (offline): try again on the next visit, not in 2 min.
    if (!anyOk) return;
    setCounts(
      openReports: reports,
      pendingUsernameRequests: names,
      pendingVideos: videos,
      accountRequests: requests,
    );
  }
}
