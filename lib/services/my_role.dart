// The team role of the person using this phone, for the chat and the live.
//
// Same source as the admin dashboard (AdminResolver: sign-in, assigned role
// in the database, saved profile). The role only decides which buttons show;
// the worker checks it again at every action.
library;

import 'package:flutter/foundation.dart';

import '../core/auth/admin_resolver.dart';
import '../core/constants/roles.dart';

class MyRole extends ChangeNotifier {
  MyRole({Future<String> Function()? resolve})
      : _resolve = resolve ?? AdminResolver.resolveCurrentRole;

  static final MyRole instance = MyRole();

  final Future<String> Function() _resolve;
  String _role = AppRoles.user;
  bool _running = false;

  String get role => _role;

  /// Moderator, admin or main admin.
  bool get isTeam => AppRoles.canViewModTools(_role);

  bool get isRoot => AppRoles.isRootAdmin(_role);

  /// Asks again. A team role found once stays until the app is closed: a
  /// slow network answers "user" and the buttons would come and go.
  Future<void> refresh() async {
    if (_running) return;
    _running = true;
    try {
      final next = await _resolve();
      if (isTeam && !AppRoles.canViewModTools(next)) return;
      if (next == _role) return;
      _role = next;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('my_role: $e');
    } finally {
      _running = false;
    }
  }
}
