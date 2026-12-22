// Own Spirit entries, kept on the device first. Works without login and
// without internet; changes go to Supabase as soon as both are there.

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'sqlite_storage_service.dart';

/// Server side of a [SpiritStore]; replaced in tests.
class SpiritRemote {
  const SpiritRemote();

  SupabaseClient get _db => Supabase.instance.client;

  String? get userId {
    try {
      return _db.auth.currentUser?.id;
    } catch (_) {
      // Supabase is not set up (start without internet, tests).
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetch(String table, String userId) =>
      _db.from(table).select().eq('user_id', userId);

  /// Does nothing if the id exists, so a repeated call is harmless.
  Future<void> insert(String table, Map<String, dynamic> row) =>
      _db.from(table).upsert(row, ignoreDuplicates: true);

  Future<void> update(String table, Map<String, dynamic> row) =>
      _db.from(table).update(row).eq('id', row['id'] as String);

  Future<void> delete(String table, String id) =>
      _db.from(table).delete().eq('id', id);
}

/// Device side of a [SpiritStore]; replaced in tests.
class SpiritBox {
  const SpiritBox();
  static const _box = 'spirit_store';

  dynamic read(String table) =>
      SqliteStorageService.instance.getSync(_box, table);

  Future<void> write(String table, dynamic value) =>
      SqliteStorageService.instance.put(_box, table, value);
}

class SpiritStore {
  @visibleForTesting
  SpiritStore(
    this.table, {
    this.remote = const SpiritRemote(),
    this.box = const SpiritBox(),
  }) {
    final saved = box.read(table);
    if (saved is Map) {
      _rows = [
        for (final r in saved['rows'] as List? ?? const [])
          Map<String, dynamic>.from(r as Map),
      ];
      (saved['pending'] as Map? ?? const {}).forEach((id, p) {
        _pending['$id'] = Map<String, dynamic>.from(p as Map);
      });
    }
  }

  static final _stores = <String, SpiritStore>{};

  static SpiritStore of(String table) =>
      _stores.putIfAbsent(table, () => SpiritStore(table));

  final String table;
  final SpiritRemote remote;
  final SpiritBox box;

  /// Marks rows that never leave the device.
  static const _local = '_local';

  var _rows = <Map<String, dynamic>>[];

  /// Row id to `op` (insert, update, delete) and the `user` who changed it.
  final _pending = <String, Map<String, dynamic>>{};
  Future<void>? _syncing;

  /// Column with the date of an entry.
  late final String timeColumn = const {
        'body_scan_results': 'scanned_at',
        'shamanic_journeys': 'journeyed_at',
        'soul_contracts': 'computed_at',
        'human_design_charts': 'computed_at',
        'natal_charts': 'computed_at',
        'dream_journal_v2': 'dream_date',
        'moon_journal': 'entry_date',
      }[table] ??
      'created_at';

  /// Entries of the current user, newest first.
  Future<List<Map<String, dynamic>>> rows() async {
    await sync().timeout(const Duration(seconds: 5), onTimeout: () {});
    final uid = remote.userId;
    DateTime at(Map<String, dynamic> r, String column) =>
        DateTime.tryParse('${r[column]}') ?? DateTime(1970);
    return [
      for (final r in _rows)
        if (r['user_id'] == null || r['user_id'] == uid) {...r},
    ]..sort((a, b) {
        final byDate = at(b, timeColumn).compareTo(at(a, timeColumn));
        return byDate != 0
            ? byDate
            : at(b, 'created_at').compareTo(at(a, 'created_at'));
      });
  }

  /// True for a row saved with `onlyHere`: it never leaves the device.
  static bool nurHier(Map<String, dynamic> row) => row[_local] == true;

  /// Saves [row] on the device. With [onlyHere] it is never uploaded.
  Future<Map<String, dynamic>> insert(
    Map<String, dynamic> row, {
    bool onlyHere = false,
  }) async {
    final now = DateTime.now();
    final stamp = now.toUtc().toIso8601String();
    final saved = {
      'created_at': stamp,
      timeColumn: timeColumn.endsWith('_date')
          ? now.toIso8601String().substring(0, 10)
          : stamp,
      ...row,
      'id': _newId(),
      'user_id': remote.userId,
      if (onlyHere) _local: true,
    };
    _rows.add(saved);
    if (!onlyHere) _mark(saved['id'] as String, 'insert');
    await _write();
    unawaited(sync());
    return {...saved};
  }

  Future<void> update(String id, Map<String, dynamic> changes) async {
    final i = _rows.indexWhere((r) => r['id'] == id);
    if (i < 0) throw StateError('$table: no row $id');
    _rows[i] = {..._rows[i], ...changes};
    if (_rows[i][_local] != true) _mark(id, 'update');
    await _write();
    unawaited(sync());
  }

  Future<void> delete(String id) async {
    final onlyHere = _rows.any((r) => r['id'] == id && r[_local] == true);
    _rows.removeWhere((r) => r['id'] == id);
    if (!onlyHere) _mark(id, 'delete');
    await _write();
    unawaited(sync());
  }

  /// Uploads open changes and fetches the rest. Without login or internet
  /// the entries stay on the device as they are.
  Future<void> sync() => _syncing ??= _sync().catchError((Object e) {
        debugPrint('SpiritStore $table: $e');
      }).whenComplete(() => _syncing = null);

  Future<void> _sync() async {
    final uid = remote.userId;
    if (uid == null) return;
    for (final id in _pending.keys.toList()) {
      final change = _pending[id];
      if (change == null || (change['user'] ?? uid) != uid) continue;
      try {
        final i = _rows.indexWhere((r) => r['id'] == id);
        if (change['op'] == 'delete') {
          await remote.delete(table, id);
        } else if (i >= 0) {
          // Entries made before the login now belong to this account.
          final row = _rows[i] = {..._rows[i], 'user_id': uid};
          await remote.insert(table, row);
          if (change['op'] == 'update') await remote.update(table, row);
        }
        // Changed again while uploading: keep it for the next round.
        if (identical(_pending[id], change)) _pending.remove(id);
      } on PostgrestException catch (e) {
        // One refused entry must not hold up the others.
        debugPrint('SpiritStore $table $id: ${e.message}');
      }
    }
    final fetched = await remote.fetch(table, uid);
    if (remote.userId != uid) return;
    _rows = [
      for (final r in _rows)
        if (_pending.containsKey(r['id']) ||
            r[_local] == true ||
            r['user_id'] != uid)
          r,
      for (final r in fetched)
        if (!_pending.containsKey(r['id'])) Map<String, dynamic>.from(r),
    ];
    await _write();
  }

  void _mark(String id, String op) =>
      _pending[id] = {'op': op, 'user': remote.userId};

  Future<void> _write() =>
      box.write(table, {'rows': _rows, 'pending': _pending});

  static String _newId() {
    final random = Random.secure();
    final b = List.generate(16, (_) => random.nextInt(256));
    b[6] = b[6] & 0x0f | 0x40;
    b[8] = b[8] & 0x3f | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}
