// People this person has blocked. The list belongs to the account and is
// kept by the worker (/api/blocks, migration v225), so it is the same on
// every phone. A copy on the phone filters chats, posts and comments at once
// and without a connection.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/api_config.dart';
import '../upload_auth.dart';

class BlockedPerson {
  const BlockedPerson(
      {required this.id, required this.name, this.uid, this.avatar});

  /// Profile id.
  final String id;
  final String name;

  /// Sign-in id, which messages and posts carry.
  final String? uid;
  final String? avatar;

  factory BlockedPerson.fromJson(Map<String, dynamic> j) => BlockedPerson(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? 'Mitglied'}',
        uid: j['uid']?.toString(),
        avatar: j['avatar']?.toString(),
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'uid': uid, 'avatar': avatar};
}

String? _signIn() {
  try {
    return Supabase.instance.client.auth.currentUser?.id;
  } catch (_) {
    return null;
  }
}

class UserBlockService extends ChangeNotifier {
  UserBlockService({
    http.Client? client,
    Future<Map<String, String>> Function()? auth,
    String? Function()? account,
  })  : _client = client ?? http.Client(),
        _auth = auth ?? identityHeaders,
        _account = account ?? _signIn;

  static final UserBlockService instance = UserBlockService();

  final http.Client _client;
  final Future<Map<String, String>> Function() _auth;
  final String? Function() _account;

  static const _cacheKey = 'blocked_people_v1';

  /// Lists of older versions, kept on the phone only. They are taken over
  /// into the account once.
  static const _oldKeys = ['chat_blocked_users', 'community_blocked_authors'];

  static const String _offline =
      'Keine Verbindung. Bitte prüfe dein Internet und versuche es noch einmal.';

  List<BlockedPerson> _people = const [];
  Set<String> _old = {};
  Set<String> _keys = {};
  Future<void>? _loading;
  String? _loadedFor;
  DateTime? _asked;

  List<BlockedPerson> get people => _people;

  /// Reads the copy on the phone, then asks the account (at most every ten
  /// minutes unless [force]).
  Future<void> load({bool force = false}) =>
      _loading ??= _load(force).whenComplete(() => _loading = null);

  Future<void> _load(bool force) async {
    final me = _account() ?? '';
    final prefs = await SharedPreferences.getInstance();
    if (_loadedFor != me) {
      _loadedFor = me;
      _asked = null;
      _people = _cached(prefs, me);
      _old = {
        for (final k in _oldKeys)
          for (final n in prefs.getStringList(k) ?? const <String>[])
            if (n.trim().isNotEmpty) n.trim().toLowerCase(),
      };
      _changed();
    }
    if (me.isEmpty) return;
    final asked = _asked;
    if (!force &&
        _old.isEmpty &&
        asked != null &&
        DateTime.now().difference(asked) < const Duration(minutes: 10)) {
      return;
    }
    try {
      for (final name in _old.toList()) {
        // 409: the person does not exist any more.
        final r = await _send('POST', _target(name, true));
        if (r.statusCode != 200 && r.statusCode != 409) return;
        _old.remove(name);
      }
      for (final k in _oldKeys) {
        await prefs.remove(k);
      }
      final r = await _send('GET');
      if (r.statusCode == 200) await _take(r, me);
    } catch (_) {
      // Without a connection the copy on the phone counts.
    }
  }

  static final _uuid =
      RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$', caseSensitive: false);

  static Map<String, dynamic> _target(String idOrName, bool blocked) => {
        if (_uuid.hasMatch(idOrName)) 'id': idOrName else 'name': idOrName,
        'blocked': blocked,
      };

  List<BlockedPerson> _cached(SharedPreferences prefs, String me) {
    try {
      final d = jsonDecode(prefs.getString(_cacheKey) ?? '');
      if (d is Map && d['account'] == me && d['people'] is List) {
        return _parse(d['people'] as List);
      }
    } catch (_) {/* nothing kept yet */}
    return const [];
  }

  static List<BlockedPerson> _parse(List list) => [
        for (final m in list.whereType<Map>())
          BlockedPerson.fromJson(Map<String, dynamic>.from(m)),
      ];

  Future<http.Response> _send(String method,
      [Map<String, dynamic>? body]) async {
    final uri = Uri.parse('${ApiConfig.workerUrl}/api/blocks');
    final headers = {'Content-Type': 'application/json', ...await _auth()};
    final r = method == 'GET'
        ? _client.get(uri, headers: headers)
        : _client.post(uri, headers: headers, body: jsonEncode(body));
    return r.timeout(const Duration(seconds: 12));
  }

  Future<void> _take(http.Response r, String me) async {
    final d = jsonDecode(utf8.decode(r.bodyBytes));
    if (d is! Map || d['blocks'] is! List) return;
    _people = _parse(d['blocks'] as List);
    _asked = DateTime.now();
    _changed();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _cacheKey,
        jsonEncode({
          'account': me,
          'people': [for (final p in _people) p.toJson()],
        }));
  }

  void _changed() {
    _keys = {
      ..._old,
      for (final p in _people) ...{
        p.id.toLowerCase(),
        // Accounts without a name all carry the same word.
        if (p.name != 'Mitglied') p.name.toLowerCase(),
        if ((p.uid ?? '').isNotEmpty) p.uid!.toLowerCase(),
      },
    };
    notifyListeners();
  }

  /// Null = done, otherwise the reason in one sentence.
  Future<String?> block({String? id, String? name}) => _set(id, name, true);

  Future<String?> unblock({String? id, String? name}) => _set(id, name, false);

  Future<String?> _set(String? id, String? name, bool on) async {
    final useId = id != null && _uuid.hasMatch(id);
    final target = useId ? id : (name ?? '').trim();
    if (target.isEmpty) return 'Diese Person lässt sich nicht blockieren.';
    final http.Response r;
    try {
      r = await _send('POST', _target(target, on));
    } catch (_) {
      return _offline;
    }
    try {
      if (r.statusCode == 200) {
        await _take(r, _account() ?? '');
        return null;
      }
      final d = jsonDecode(utf8.decode(r.bodyBytes));
      final text = d is Map ? d['error'] : null;
      if (text is String && text.trim().isNotEmpty) return text;
    } catch (_) {/* no JSON */}
    return 'Das hat gerade nicht geklappt. Bitte gleich noch einmal.';
  }

  bool isBlockedSync(String? nameOrId) {
    final k = nameOrId?.trim().toLowerCase() ?? '';
    return k.isNotEmpty && _keys.contains(k);
  }

  /// Messages without those of blocked people.
  Iterable<Map<String, dynamic>> filterMessages(
      Iterable<Map<String, dynamic>> messages) {
    if (_keys.isEmpty) return messages;
    return messages.where((m) =>
        !isBlockedSync(m['username']?.toString()) &&
        !isBlockedSync(m['user_id']?.toString()));
  }
}
