import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

/// Takes writes and forgets them: the service reads from its own cache.
class MemoryDatabase extends Fake implements Database {
  @override
  Future<int> insert(String table, Map<String, Object?> values,
          {String? nullColumnHack,
          ConflictAlgorithm? conflictAlgorithm}) async =>
      1;

  @override
  Future<int> delete(String table,
          {String? where, List<Object?>? whereArgs}) async =>
      1;
}
