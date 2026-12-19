import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/prediction_outcome_service.dart';

void main() {
  test('only admins and root admins may resolve predictions', () {
    expect(canResolvePredictions('root_admin'), isTrue);
    expect(canResolvePredictions('admin'), isTrue);
    expect(canResolvePredictions('moderator'), isFalse);
    expect(canResolvePredictions('content_editor'), isFalse);
    expect(canResolvePredictions('user'), isFalse);
  });

  test('labels cover exactly the states the table allows', () {
    expect(predictionOutcomeLabels.keys.toSet(),
        {'eingetreten', 'teilweise', 'nicht_eingetreten', 'offen'});
  });

  test('worker errors become plain German', () {
    expect(outcomeErrorText(403, ''), contains('Admins'));
    expect(outcomeErrorText(400, '{"error":"outcome ist ungültig"}'),
        'outcome ist ungültig');
    expect(outcomeErrorText(400, 'kaputt'), contains('unvollständig'));
    expect(outcomeErrorText(503, '{"error":"x"}'), contains('nicht geklappt'));
  });
}
