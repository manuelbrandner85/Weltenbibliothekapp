// Lessons an admin opened or closed for one person.

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'invisible_auth_service.dart';

/// Module code to open (true) or closed (false) for [typ] ('vorhang' or
/// 'ursprung'). Lessons without an entry are open. [code] asks for one only.
///
/// The entry may be stored under the sign-in id, the old device id or the id
/// of the saved profile, so all of them are asked for.
Future<Map<String, bool>> ladeModulSperren(
  String typ, {
  String? userId,
  String? code,
}) async {
  try {
    final supa = Supabase.instance.client;
    final ids = <String>{};
    if (userId != null && userId.isNotEmpty) ids.add(userId);
    final legacy = InvisibleAuthService().legacyUserId;
    if (legacy != null && legacy.isNotEmpty) ids.add(legacy);
    final supaId = supa.auth.currentUser?.id;
    if (supaId != null && supaId.isNotEmpty) {
      ids.add(supaId);
      // The own profile row (also an older one linked to this sign-in);
      // the old device id itself is not readable by the app.
      try {
        final row = await supa.rpc('my_profile');
        final profileId = row is Map ? row['id'] as String? : null;
        if (profileId != null && profileId.isNotEmpty) ids.add(profileId);
      } catch (e) {
        if (kDebugMode) debugPrint('[ModulSperre] Profil: $e');
      }
    }
    if (ids.isEmpty) return {};

    var frage = supa
        .from('admin_module_access')
        .select('module_code,is_granted')
        .inFilter('user_id', ids.toList())
        .eq('module_type', typ);
    if (code != null) frage = frage.eq('module_code', code);
    final zeilen = await frage;
    return {
      for (final z in zeilen)
        if (z['module_code'] is String && z['is_granted'] is bool)
          z['module_code'] as String: z['is_granted'] as bool,
    };
  } catch (e) {
    if (kDebugMode) debugPrint('[ModulSperre] $typ: $e');
    return {};
  }
}
