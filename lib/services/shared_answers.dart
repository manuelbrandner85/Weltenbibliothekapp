// One answer per member and topic, visible to all members: votes, "Ich
// komme", people meditating together. Table shared_answers (v144).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'storage_service.dart';

class SharedAnswer {
  const SharedAnswer(this.userId, this.name, this.answer);

  final String userId;
  final String name;
  final String answer;
}

/// Name of the member as stored in the profile, empty without a profile.
String memberName() {
  final s = StorageService();
  for (final name in [
    s.getMaterieProfile()?.username,
    s.getEnergieProfile()?.username,
  ]) {
    if (name != null && name.isNotEmpty) return name;
  }
  return '';
}

/// Answers of one topic, kept up to date while there are listeners.
class SharedAnswers extends ChangeNotifier {
  SharedAnswers(this.topic) {
    _load();
    try {
      _channel = _db
          .channel('answers_$topic')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'shared_answers',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'topic',
              value: topic,
            ),
            callback: (_) => _load(),
          )
          .subscribe();
    } catch (e) {
      debugPrint('shared answers: $e');
    }
  }

  static SupabaseClient get _db => Supabase.instance.client;

  final String topic;
  RealtimeChannel? _channel;
  bool _disposed = false;
  List<SharedAnswer> all = const [];

  static String? get _me {
    try {
      return _db.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  String? get mine {
    final me = _me;
    for (final a in all) {
      if (a.userId == me) return a.answer;
    }
    return null;
  }

  int count(String answer) => all.where((a) => a.answer == answer).length;

  Future<void> _load() async {
    try {
      final rows = await _db
          .from('shared_answers')
          .select('user_id,name,answer')
          .eq('topic', topic)
          .order('created_at')
          .limit(500);
      if (_disposed) return;
      all = [
        for (final r in rows)
          SharedAnswer('${r['user_id']}', '${r['name']}', '${r['answer']}'),
      ];
      notifyListeners();
    } catch (e) {
      debugPrint('shared answers: $e');
    }
  }

  /// False when the answer could not be saved.
  Future<bool> give(String answer) async {
    if (_me == null) return false;
    try {
      await _db.from('shared_answers').upsert(
        {'topic': topic, 'name': memberName(), 'answer': answer},
        onConflict: 'topic,user_id',
      );
    } catch (e) {
      debugPrint('shared answers: $e');
      return false;
    }
    await _load();
    return true;
  }

  Future<void> takeBack() async {
    final me = _me;
    if (me == null) return;
    try {
      await _db
          .from('shared_answers')
          .delete()
          .eq('topic', topic)
          .eq('user_id', me);
    } catch (e) {
      debugPrint('shared answers: $e');
    }
    await _load();
  }

  @override
  void dispose() {
    _disposed = true;
    _channel?.unsubscribe();
    super.dispose();
  }
}
