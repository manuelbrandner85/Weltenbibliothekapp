// "Nicht stören": until when callers are asked first and other notices wait.
// The server keeps the time (user_push_preferences.dnd_until).

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'call_api.dart';

abstract class QuietStore {
  Future<DateTime?> fetch();
  Future<void> save(DateTime? until);
}

class SupabaseQuietStore implements QuietStore {
  const SupabaseQuietStore();

  SupabaseClient get _db => Supabase.instance.client;
  String get _me {
    final id = _db.auth.currentUser?.id;
    if (id == null) throw const CallError('Bitte melde dich zuerst an.');
    return id;
  }

  @override
  Future<DateTime?> fetch() async {
    final row = await _db
        .from('user_push_preferences')
        .select('dnd_until')
        .eq('user_id', _me)
        .maybeSingle();
    return DateTime.tryParse('${row?['dnd_until'] ?? ''}')?.toLocal();
  }

  @override
  Future<void> save(DateTime? until) async {
    final row = <String, dynamic>{
      'dnd_until': until?.toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    final changed = await _db
        .from('user_push_preferences')
        .update(row)
        .eq('user_id', _me)
        .select('user_id');
    if (changed.isEmpty) {
      await _db
          .from('user_push_preferences')
          .insert(<String, dynamic>{'user_id': _me, ...row});
    }
  }
}

class CallQuiet {
  CallQuiet({this.store = const SupabaseQuietStore()});
  static final CallQuiet instance = CallQuiet();

  final QuietStore store;
  final ValueNotifier<DateTime?> until = ValueNotifier<DateTime?>(null);

  Future<void> load() async {
    try {
      until.value = await store.fetch();
    } catch (_) {/* stays as it was; shown again at the next visit */}
  }

  /// Null ends the quiet time. Shows the new state only once it is stored.
  Future<void> set(DateTime? to) async {
    try {
      await store.save(to);
    } on CallError {
      rethrow;
    } catch (_) {
      throw const CallError(
          'Das hat gerade nicht geklappt. Bitte prüfe dein Internet.');
    }
    until.value = to;
  }
}

/// The next eight o'clock in the morning.
DateTime nextMorning(DateTime now) {
  final today = DateTime(now.year, now.month, now.day, 8);
  return today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, 8);
}
