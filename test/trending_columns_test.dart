import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // The articles table has comment_count (v10 schema); comments_count made
  // the whole select fail, so trending topics never loaded.
  test('trending reads the real articles column comment_count', () {
    final src =
        File('lib/services/openclaw_dashboard_service.dart').readAsStringSync();
    expect(src, contains('comment_count'));
    expect(src, isNot(contains('comments_count')));
  });
}
