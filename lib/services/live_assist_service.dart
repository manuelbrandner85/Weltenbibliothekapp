// AI help in a live room, free only: the worker's own AI route (Workers AI
// and the free chain behind it) and its free translation route. Nothing is
// sent unless the person taps a button; what goes out is the question and
// the subtitles of the talk that are on this phone.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'live_transcript.dart';

/// Languages the subtitles can be translated into.
const translateTargets = <String, String>{
  'de': 'Deutsch',
  'en': 'Englisch',
  'fr': 'Französisch',
  'es': 'Spanisch',
  'it': 'Italienisch',
  'tr': 'Türkisch',
  'pl': 'Polnisch',
  'ru': 'Russisch',
  'ar': 'Arabisch',
};

/// Last lines of the talk as plain text, newest last, at most [maxChars].
String transcriptTail(List<TranscriptLine> lines, {int maxChars = 6000}) {
  final out = <String>[];
  var used = 0;
  for (var i = lines.length - 1; i >= 0; i--) {
    final l = '${lines[i].name}: ${lines[i].text}';
    if (used + l.length + 1 > maxChars) break;
    out.add(l);
    used += l.length + 1;
  }
  return out.reversed.join('\n');
}

const _system = 'Du hilfst in einem Live-Gespräch der Weltenbibliothek. '
    'Antworte kurz, klar und in einfachem Deutsch. Stütze dich auf das '
    'Gesagte und sag offen, wenn das Gespräch etwas nicht hergibt. Trenne '
    'Belege von Vermutungen. Erfinde keine Quellen. Erzähle zuerst die '
    'verborgene Seite und sag immer, wer das vertritt, dann die offizielle '
    'Version. Belehre nicht. Stelle Unbewiesenes nie als Tatsache hin.';

class LiveAssistResult {
  const LiveAssistResult.ok(String this.text) : error = null;
  const LiveAssistResult.fail(String this.error) : text = null;
  final String? text;
  final String? error;
}

class LiveAssistService {
  LiveAssistService({http.Client? client}) : _client = client;
  static final LiveAssistService instance = LiveAssistService();

  final http.Client? _client;
  final Map<String, String> _translated = {};

  Future<LiveAssistResult> _ask(String question, int maxTokens) async {
    final c = _client ?? http.Client();
    try {
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/ai/ask'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'question': question,
              'system': _system,
              'mode': 'live',
              'max_tokens': maxTokens,
            }),
          )
          .timeout(const Duration(seconds: 40));
      if (res.statusCode != 200) {
        return const LiveAssistResult.fail(
            'Die KI ist gerade ausgelastet. Bitte gleich noch einmal.');
      }
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final a = body is Map ? body['answer'] : null;
      if (a is! String || a.trim().isEmpty) {
        return const LiveAssistResult.fail('Die KI hat nichts geantwortet.');
      }
      return LiveAssistResult.ok(a.trim());
    } catch (_) {
      return const LiveAssistResult.fail(
          'Keine Verbindung zur KI. Bitte prüfe dein Internet.');
    } finally {
      if (_client == null) c.close();
    }
  }

  /// A question about the talk so far.
  Future<LiveAssistResult> ask(String question, List<TranscriptLine> lines) {
    final q = question.trim();
    if (q.length < 3) {
      return Future.value(const LiveAssistResult.fail(
          'Bitte stell eine Frage in ein paar Worten.'));
    }
    final talk = transcriptTail(lines);
    final prompt = talk.isEmpty
        ? 'Frage aus dem Live: $q'
        : 'Bisher im Live gesagt (Untertitel):\n$talk\n\nFrage: $q';
    return _ask(prompt, 500);
  }

  /// Short summary of the talk so far: main points and open questions.
  Future<LiveAssistResult> summarize(List<TranscriptLine> lines) {
    final talk = transcriptTail(lines, maxChars: 9000);
    if (talk.length < 80) {
      return Future.value(const LiveAssistResult.fail(
          'Es wurde noch zu wenig gesagt. Schalte die Untertitel ein und '
          'versuch es später.'));
    }
    return _ask(
        'Fasse dieses Live-Gespräch zusammen: höchstens 6 Stichpunkte mit '
        'den wichtigsten Aussagen, danach "Offene Fragen" mit bis zu 3 '
        'Punkten.\n\n$talk',
        600);
  }

  /// Translation of one subtitle line; cached per line and language.
  Future<LiveAssistResult> translate(String text, String target,
      {String source = 'de'}) async {
    final t = text.trim();
    if (t.isEmpty || !translateTargets.containsKey(target)) {
      return const LiveAssistResult.fail('Diese Sprache gibt es hier nicht.');
    }
    if (target == source) return LiveAssistResult.ok(t);
    final key = '$source>$target:$t';
    final hit = _translated[key];
    if (hit != null) return LiveAssistResult.ok(hit);
    final c = _client ?? http.Client();
    try {
      final res = await c
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/translate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': t, 'source': source, 'target': target}),
          )
          .timeout(const Duration(seconds: 20));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final out = body is Map ? body['translated'] : null;
      if (res.statusCode != 200 || out is! String || out.trim().isEmpty) {
        return const LiveAssistResult.fail('Übersetzen klappt gerade nicht.');
      }
      if (_translated.length > 500) _translated.clear();
      _translated[key] = out.trim();
      return LiveAssistResult.ok(out.trim());
    } catch (_) {
      return const LiveAssistResult.fail('Keine Verbindung zum Übersetzer.');
    } finally {
      if (_client == null) c.close();
    }
  }
}
