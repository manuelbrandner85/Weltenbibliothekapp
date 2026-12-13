// Subtitles of one live talk. They stay on the phone; only the leader of the
// room can share them, after looking through every line (table
// live_transcripts, v175). Then members find them in the app search.

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// One spoken line.
class TranscriptLine {
  TranscriptLine({
    required this.identity,
    required this.name,
    required this.text,
    required this.time,
  });

  final String identity;
  final String name;
  String text;
  final DateTime time;
}

/// Lines of the current talk, oldest first.
class LiveTranscript extends ChangeNotifier {
  /// Long talks keep the newest lines only.
  static const maxLines = 2000;

  final List<TranscriptLine> _lines = [];
  List<TranscriptLine> get lines => List.unmodifiable(_lines);
  bool get isEmpty => _lines.isEmpty;

  void add(String identity, String name, String text, DateTime time) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _lines.add(
      TranscriptLine(identity: identity, name: name, text: clean, time: time),
    );
    if (_lines.length > maxLines) _lines.removeAt(0);
    notifyListeners();
  }

  /// Empty text removes the line.
  void edit(TranscriptLine line, String text) {
    final clean = text.trim();
    if (clean.isEmpty) {
      remove(line);
      return;
    }
    line.text = clean;
    notifyListeners();
  }

  void remove(TranscriptLine line) {
    if (_lines.remove(line)) notifyListeners();
  }

  void clear() {
    if (_lines.isEmpty) return;
    _lines.clear();
    notifyListeners();
  }

  /// "Name: text" per line, as it is saved and searched.
  String asText() =>
      [for (final l in _lines) '${l.name}: ${l.text}'].join('\n');
}

/// Whether [identity] may change [line]: own lines, or every line for the
/// leader of the room.
bool mayChangeLine(TranscriptLine line, String? identity, bool leader) =>
    leader || (identity != null && line.identity == identity);

class SharedTranscript {
  const SharedTranscript({
    required this.id,
    required this.world,
    required this.title,
    required this.body,
    required this.by,
    required this.when,
    required this.mine,
  });

  final String id;
  final String world;
  final String title;
  final String body;
  final String by;
  final DateTime when;
  final bool mine;

  factory SharedTranscript.fromRow(
    Map<String, dynamic> r,
    String? me,
  ) =>
      SharedTranscript(
        id: '${r['id']}',
        world: '${r['world'] ?? ''}',
        title: '${r['title'] ?? ''}',
        body: '${r['body'] ?? ''}',
        by: '${r['name'] ?? ''}',
        when: DateTime.tryParse('${r['created_at']}')?.toLocal() ??
            DateTime.now(),
        mine: me != null && r['created_by'] == me,
      );
}

class LiveTranscriptService {
  LiveTranscriptService._();
  static final LiveTranscriptService instance = LiveTranscriptService._();

  SupabaseClient get _db => Supabase.instance.client;

  static const maxBody = 60000;

  /// Throws when the server does not take it.
  Future<void> share(String world, String title, String body) async {
    if (_db.auth.currentUser == null) {
      throw StateError('not signed in');
    }
    final text =
        body.length > maxBody ? body.substring(body.length - maxBody) : body;
    await _db.from('live_transcripts').insert({
      'world': world,
      'title': title.trim(),
      'body': text,
    });
  }

  Future<void> remove(String id) =>
      _db.from('live_transcripts').delete().eq('id', id);

  String? get me => _db.auth.currentUser?.id;
}
