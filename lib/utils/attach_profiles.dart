import 'package:supabase_flutter/supabase_flutter.dart';

/// Adds `profiles: {username, avatar_url}` to each row with a `user_id`.
///
/// Guild tables point to auth.users, not to profiles, so PostgREST cannot
/// embed `profiles(...)` there; the query failed and lists stayed empty.
Future<List<Map<String, dynamic>>> attachProfiles(
    SupabaseClient client, List<Map<String, dynamic>> rows) async {
  final ids = rows
      .map((r) => r['user_id']?.toString())
      .whereType<String>()
      .where((id) => id.isNotEmpty)
      .toSet()
      .toList();
  if (ids.isEmpty) return rows;
  final byId = <String, Map<String, dynamic>>{};
  try {
    final res = await client
        .from('profiles')
        .select('id, username, avatar_url')
        .inFilter('id', ids)
        .timeout(const Duration(seconds: 10));
    for (final p in List<Map<String, dynamic>>.from(res as List)) {
      byId[p['id'].toString()] = p;
    }
  } catch (_) {
    // Names are optional; the rows are still shown.
  }
  return rows
      .map((r) => {...r, 'profiles': byId[r['user_id']?.toString()]})
      .toList();
}
