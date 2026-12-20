// Admin area: sentences of the log, quiz check, warnings, goals of a message.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/knowledge_extended_models.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart';
import 'package:weltenbibliothek/services/nachrichten/mitteilung.dart';

void main() {
  test('the log speaks in sentences and never shows an id as a name', () {
    expect(
        auditSentence({
          'action': 'warning',
          'admin_username': 'Mira',
          'target_username': 'tom',
        }),
        'Mira hat tom verwarnt.');
    expect(
        auditSentence({
          'action': 'unban',
          'admin_username': 'Mira',
          'target_identity': '11111111-2222-4333-8444-555555555555',
        }),
        'Mira hat die Sperre von einer Person aufgehoben.');
    expect(auditSentence({'action': 'undo_ban', 'admin_username': 'Mira'}),
        'Rückgängig gemacht: Mira hat eine Person gesperrt.');
    expect(
        auditSentence({
          'action': 'article_delete',
          'admin_username': 'Mira',
        }),
        'Mira hat den Artikel gelöscht.');
  });

  test('warnings for several people say who was missed', () {
    expect(bulkWarnText({'warned': 2, 'banned': 0, 'failed': []}, {}),
        '2 Personen verwarnt.');
    final text = bulkWarnText({
      'warned': 2,
      'banned': 1,
      'failed': [
        {'user_id': 'a', 'error': 'Server'},
      ],
    }, {
      'a': 'tom'
    });
    expect(text, contains('Eine davon ist jetzt gesperrt'));
    expect(text, contains('@tom (Server)'));
  });

  test('a quiz needs a question, two answers and the right one', () {
    final good = quizQuestions([
      {
        'question': 'Frage?',
        'options': ['a', 'b'],
        'correct_index': 1,
      },
    ]);
    expect(quizProblem(good), isNull);
    good.first['question'] = ' ';
    expect(quizProblem(good), isNotNull);
    expect(quizQuestions('kein Quiz'), isEmpty);
  });

  test('only known places of the app can be opened by a message', () {
    expect(istZiel('chat/energie'), isTrue);
    expect(istZiel('erfolge'), isTrue);
    expect(istZiel('chat/mars'), isFalse);
    expect(istZiel('/admin'), isFalse);
    expect(istZiel(''), isFalse);
    expect(
        const Mitteilung({
          'data': {'type': 'admin_broadcast', 'deeplink': 'live/vorhang'},
        }).hatZiel,
        isTrue);
  });

  test('picture and credit of an article survive storing', () {
    final e = KnowledgeEntry(
      id: 'artikel_1',
      world: 'materie',
      title: 'T',
      description: '',
      fullContent: 'x',
      category: 'c',
      type: 'article',
      tags: const [],
      createdAt: DateTime.utc(2026),
      imageUrl: 'https://example.org/a.jpg',
      imageCredit: 'Bild: Ana',
    );
    final back = KnowledgeEntry.fromJson(e.toJson()).copyWith(viewCount: 3);
    expect(back.imageUrl, e.imageUrl);
    expect(back.imageCredit, 'Bild: Ana');
  });
}
