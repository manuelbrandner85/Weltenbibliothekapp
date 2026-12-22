// One door into the Spirit diary for every tool.

import 'spirit_diary.dart';

class SpiritTagebuch {
  const SpiritTagebuch._();

  /// Writes an own entry into the Spirit diary. [werkzeug] is the name shown
  /// above the entry, [titel] its first line, [text] the rest. Empty parts are
  /// left out; an entry without any text is not saved.
  static Future<void> eintragen({
    required String werkzeug,
    required String titel,
    required String text,
  }) async {
    final inhalt = tagebuchText(titel, text);
    if (inhalt.isEmpty) return;
    await SpiritDiary.saveNote(
      tool: werkzeug.trim().isEmpty ? 'Spirit' : werkzeug.trim(),
      result: inhalt,
      note: '',
    );
  }

  /// [titel] and [text] as one diary text.
  static String tagebuchText(String titel, String text) =>
      [titel.trim(), text.trim()].where((t) => t.isNotEmpty).join('\n');
}
