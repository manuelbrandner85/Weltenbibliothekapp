// Favourites for calls (speed dial): people marked with a star in the call
// list or the people picker. Stored per member in Supabase
// (public.call_favourites, owner-only RLS, migration v209) so they follow the
// member to every phone, plus a local copy for offline use. Changes made
// offline wait in a small queue and go out on the next refresh.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'call_api.dart';

/// One person on the speed dial.
class FavouritePerson {
  final String id;
  final String name;
  final String? avatar;
  const FavouritePerson({required this.id, required this.name, this.avatar});

  CallMember toMember() =>
      CallMember(id: id, name: name, avatar: avatar, state: 'ringing');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (avatar != null) 'avatar': avatar,
      };

  factory FavouritePerson.fromJson(Map<String, dynamic> j) {
    final a = '${j['avatar'] ?? ''}'.trim();
    return FavouritePerson(
      id: '${j['id'] ?? j['person_id'] ?? ''}',
      name: '${j['name'] ?? ''}'.trim().isEmpty
          ? 'Mitglied'
          : '${j['name']}'.trim(),
      avatar: a.isEmpty ? null : a,
    );
  }
}

/// Where favourites live on the server. Swapped for a fake in tests.
abstract class FavouriteStore {
  /// Null when nobody is signed in (then only the local copy is used).
  Future<List<FavouritePerson>?> fetch();
  Future<void> add(FavouritePerson p);
  Future<void> remove(String personId);
}

/// public.call_favourites through the signed-in Supabase client.
class SupabaseFavouriteStore implements FavouriteStore {
  const SupabaseFavouriteStore();

  SupabaseClient? get _client {
    try {
      final c = Supabase.instance.client;
      return c.auth.currentUser == null ? null : c;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<FavouritePerson>?> fetch() async {
    final c = _client;
    if (c == null) return null;
    final rows = await c
        .from('call_favourites')
        .select('person_id, name, avatar, created_at')
        .order('created_at')
        .timeout(const Duration(seconds: 10));
    return rows
        .map((r) => FavouritePerson.fromJson(Map<String, dynamic>.from(r)))
        .where((p) => p.id.isNotEmpty)
        .toList();
  }

  @override
  Future<void> add(FavouritePerson p) async {
    final c = _client;
    if (c == null) throw StateError('not signed in');
    await c.from('call_favourites').upsert({
      'owner_id': c.auth.currentUser!.id,
      'person_id': p.id,
      'name': p.name.length > 80 ? p.name.substring(0, 80) : p.name,
      'avatar': p.avatar,
    }, onConflict: 'owner_id,person_id').timeout(const Duration(seconds: 10));
  }

  @override
  Future<void> remove(String personId) async {
    final c = _client;
    if (c == null) throw StateError('not signed in');
    await c
        .from('call_favourites')
        .delete()
        .eq('person_id', personId)
        .timeout(const Duration(seconds: 10));
  }
}

/// The speed dial of this member. [people] updates the UI.
class CallFavourites {
  CallFavourites({FavouriteStore? store})
      : _store = store ?? const SupabaseFavouriteStore();

  static final CallFavourites instance = CallFavourites();

  static const _kList = 'call_favourites_v1';
  static const _kPending = 'call_favourites_pending_v1';

  /// The server limit of migration v209.
  static const max = 60;

  final FavouriteStore _store;
  final ValueNotifier<List<FavouritePerson>> people =
      ValueNotifier<List<FavouritePerson>>(const []);

  /// personId -> 'add' or 'del', changes the server has not seen yet.
  final Map<String, String> _pending = {};
  final Map<String, FavouritePerson> _pendingPeople = {};
  bool _loaded = false;

  bool isFavourite(String id) => people.value.any((p) => p.id == id);

  /// Reads the local copy once (fast, works offline).
  Future<void> loadLocal() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = json.decode(prefs.getString(_kList) ?? '[]');
      if (raw is List) {
        people.value = raw
            .whereType<Map>()
            .map((m) => FavouritePerson.fromJson(Map<String, dynamic>.from(m)))
            .where((p) => p.id.isNotEmpty)
            .toList();
      }
      final pend = json.decode(prefs.getString(_kPending) ?? '{}');
      if (pend is Map) {
        pend.forEach((k, v) {
          if (v is Map) {
            _pending['$k'] = '${v['op']}';
            final p = v['person'];
            if (p is Map) {
              _pendingPeople['$k'] =
                  FavouritePerson.fromJson(Map<String, dynamic>.from(p));
            }
          }
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('call favourites local read: $e');
    }
  }

  /// Sends waiting changes, then takes the server list. Keeps the local
  /// list when offline.
  Future<void> refresh() async {
    await loadLocal();
    try {
      for (final id in _pending.keys.toList()) {
        if (_pending[id] == 'add') {
          final p = _pendingPeople[id];
          if (p != null) await _store.add(p);
        } else {
          await _store.remove(id);
        }
        _pending.remove(id);
        _pendingPeople.remove(id);
      }
      final server = await _store.fetch();
      if (server != null) people.value = server;
    } catch (e) {
      if (kDebugMode) debugPrint('call favourites refresh: $e');
    }
    await _save();
  }

  /// Stars or unstars [p]. Returns the new state (true = favourite).
  /// Throws [CallError] when the list is full.
  Future<bool> toggle(FavouritePerson p) async {
    await loadLocal();
    final now = !isFavourite(p.id);
    if (now && people.value.length >= max) {
      throw const CallError('Du hast schon 60 Favoriten. '
          'Entferne erst einen, dann geht es wieder.');
    }
    people.value = now
        ? [...people.value, p]
        : people.value.where((x) => x.id != p.id).toList();
    try {
      if (now) {
        await _store.add(p);
      } else {
        await _store.remove(p.id);
      }
      _pending.remove(p.id);
      _pendingPeople.remove(p.id);
    } catch (e) {
      // Offline or not signed in: keep it here and send it later.
      _pending[p.id] = now ? 'add' : 'del';
      if (now) _pendingPeople[p.id] = p;
    }
    await _save();
    return now;
  }

  /// Number of changes still waiting for the server.
  int get pendingCount => _pending.length;

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _kList, json.encode(people.value.map((p) => p.toJson()).toList()));
      await prefs.setString(
          _kPending,
          json.encode({
            for (final e in _pending.entries)
              e.key: {
                'op': e.value,
                if (_pendingPeople[e.key] != null)
                  'person': _pendingPeople[e.key]!.toJson(),
              },
          }));
    } catch (e) {
      if (kDebugMode) debugPrint('call favourites save: $e');
    }
  }

  /// For previews and tests: a fixed list without the server.
  void seed(List<FavouritePerson> list) {
    _loaded = true;
    people.value = list;
  }
}
