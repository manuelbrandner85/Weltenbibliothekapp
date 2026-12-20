// The stores of this phone whose entries can move along with the account.
// Every store stays where it is; here it is only read as entries with an id
// and written back after entries came from another phone.
//
// Preferences are read and written without waiting for the disk, so nothing
// can come in between reading a store and writing it back.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../favorites_service.dart';
import '../mein_wissen/tresor.dart' show TresorEintrag;
import '../sqlite_storage_service.dart';
import 'mitnahme_stand.dart';

const _welten = ['materie', 'energie', 'vorhang', 'ursprung'];

/// The store cannot be read yet. Nothing may be concluded from that.
class SpeicherNichtBereit implements Exception {
  const SpeicherNichtBereit();
}

/// The stored text is damaged.
class SpeicherBeschaedigt implements Exception {
  const SpeicherBeschaedigt();
}

abstract class MitnahmeSpeicher {
  const MitnahmeSpeicher(this.art);

  final String art;

  Future<Map<String, Daten>> lies(SharedPreferences p);

  /// Replaces the store. [zeit] is the time of the last change of an entry.
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
      int Function(String id) zeit);

  /// Same text = same content, for entries that got different ids on two
  /// phones. Null: the id says it all.
  String? inhalt(Daten d) => null;
}

/// All kinds, in the order they are sent.
const mitnahmeSpeicher = <MitnahmeSpeicher>[
  _TresorSpeicher(),
  _KartenSpeicher(),
  _ListenSpeicher('merken', 'merkliste_v1'),
  _SymbolSpeicher(),
  _ListenSpeicher('buch', 'buch_gemerkt'),
  _ZeichenSpeicher(),
  _FavoritenSpeicher(),
  _BeitragSpeicher(),
  _WissenSpeicher(),
];

/// Newest first; entries of the same age keep their place.
List<String> _neuesteZuerst(
    Iterable<String> ids, int Function(String id) zeit) {
  final liste = ids.toList();
  final platz = {for (var i = 0; i < liste.length; i++) liste[i]: i};
  return liste
    ..sort((a, b) {
      final n = zeit(b).compareTo(zeit(a));
      return n != 0 ? n : platz[a]!.compareTo(platz[b]!);
    });
}

/// A plain list of ids, newest first.
class _ListenSpeicher extends MitnahmeSpeicher {
  const _ListenSpeicher(super.art, this.key);
  final String key;

  @override
  Future<Map<String, Daten>> lies(SharedPreferences p) async => {
        for (final e in p.getStringList(key) ?? const <String>[])
          if (e.isNotEmpty) e: <String, dynamic>{},
      };

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
          int Function(String id) zeit) async =>
      p.setStringList(key, _neuesteZuerst(alle.keys, zeit));
}

/// "Q123" or "Q123|Name".
class _SymbolSpeicher extends MitnahmeSpeicher {
  const _SymbolSpeicher() : super('symbol');
  static const _key = 'symbole_gemerkt';

  @override
  Future<Map<String, Daten>> lies(SharedPreferences p) async => {
        for (final e in p.getStringList(_key) ?? const <String>[])
          if (e.split('|').first case final id when id.isNotEmpty)
            id: <String, dynamic>{
              if (e.contains('|')) 'n': e.substring(e.indexOf('|') + 1),
            },
      };

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
          int Function(String id) zeit) async =>
      p.setStringList(_key, [
        for (final id in _neuesteZuerst(alle.keys, zeit))
          '${alle[id]!['n'] ?? ''}'.isEmpty ? id : '$id|${alle[id]!['n']}',
      ]);
}

/// Bookmarks inside the books: "<book>/<chapter>/<character>".
class _ZeichenSpeicher extends MitnahmeSpeicher {
  const _ZeichenSpeicher() : super('zeichen');
  static const _key = 'buch_zeichen_';

  @override
  Future<Map<String, Daten>> lies(SharedPreferences p) async {
    final out = <String, Daten>{};
    try {
      for (final k in p.getKeys()) {
        if (!k.startsWith(_key)) continue;
        for (final j in jsonDecode(p.getString(k) ?? '[]') as List) {
          final [a, b, text] = j as List;
          out['${k.substring(_key.length)}/${a as int}/${b as int}'] = {
            'x': text as String,
          };
        }
      }
    } catch (_) {
      throw const SpeicherBeschaedigt();
    }
    return out;
  }

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
      int Function(String id) zeit) async {
    final buecher = <String, List<List<Object>>>{
      for (final k in p.getKeys())
        if (k.startsWith(_key)) k.substring(_key.length): [],
    };
    for (final e in alle.entries) {
      final teile = e.key.split('/');
      if (teile.length < 3) continue;
      final b = int.tryParse(teile.removeLast());
      final a = int.tryParse(teile.removeLast());
      if (a == null || b == null) continue;
      (buecher[teile.join('/')] ??= []).add([a, b, '${e.value['x'] ?? ''}']);
    }
    for (final e in buecher.entries) {
      e.value.sort((a, b) {
        final n = (a[0] as int).compareTo(b[0] as int);
        return n != 0 ? n : (a[1] as int).compareTo(b[1] as int);
      });
    }
    // All values first, then the waiting for the disk.
    await Future.wait([
      for (final e in buecher.entries)
        p.setString('$_key${e.key}', jsonEncode(e.value)),
    ]);
  }
}

/// A JSON list of entries that carry their own id.
abstract class _JsonSpeicher extends MitnahmeSpeicher {
  const _JsonSpeicher(super.art, this.key);
  final String key;

  String? idVon(Daten d) {
    final id = '${d['id'] ?? ''}';
    return id.isEmpty ? null : id;
  }

  @override
  Future<Map<String, Daten>> lies(SharedPreferences p) async {
    final raw = p.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final out = <String, Daten>{};
      for (final j in jsonDecode(raw) as List) {
        if (j is! Map) continue;
        final d = Map<String, dynamic>.from(j);
        final id = idVon(d);
        if (id != null) out[id] = d;
      }
      return out;
    } catch (_) {
      throw const SpeicherBeschaedigt();
    }
  }

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
          int Function(String id) zeit) async =>
      p.setString(
          key,
          jsonEncode([
            for (final e in alle.entries) {...e.value, 'id': e.key},
          ]));
}

class _TresorSpeicher extends _JsonSpeicher {
  const _TresorSpeicher() : super('tresor', 'mein_wissen_tresor_v1');

  @override
  String? idVon(Daten d) => TresorEintrag.fromJson(d)?.id;

  /// The same passage of the same source, marked on two phones. Own notes
  /// are never put together.
  @override
  String? inhalt(Daten d) => d['a'] == 'notiz' || '${d['x'] ?? ''}'.isEmpty
      ? null
      : jsonEncode([d['x'], d['t'] ?? '', d['n'] ?? '', d['q'] ?? '']);
}

class _KartenSpeicher extends _JsonSpeicher {
  const _KartenSpeicher() : super('karte', 'wissen_lernkarten_v1');

  @override
  String? inhalt(Daten d) {
    final f = '${d['frage'] ?? ''}'.trim().toLowerCase();
    return f.isEmpty ? null : f;
  }
}

class _FavoritenSpeicher extends _JsonSpeicher {
  const _FavoritenSpeicher() : super('favorit', 'favorites_list');

  static final _zufallsId = RegExp(r'^\d+$');

  /// Only entries with a made-up id can be there twice; places and articles
  /// carry an id that is the same on every phone.
  @override
  String? inhalt(Daten d) {
    final url = '${d['url'] ?? ''}';
    return url.isEmpty || !_zufallsId.hasMatch('${d['id'] ?? ''}')
        ? null
        : jsonEncode([d['type'], url, d['title']]);
  }

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
      int Function(String id) zeit) async {
    final fertig = super.schreibe(p, alle, zeit);
    // The service keeps its own list in memory; it is read again at once.
    await FavoritesService.init();
    await fertig;
  }
}

/// Saved posts: "<world>/<post>". These lists grow at the end.
class _BeitragSpeicher extends MitnahmeSpeicher {
  const _BeitragSpeicher() : super('beitrag');

  @override
  Future<Map<String, Daten>> lies(SharedPreferences p) async => {
        for (final w in _welten)
          for (final id
              in p.getStringList('${w}_bookmarks') ?? const <String>[])
            if (id.isNotEmpty) '$w/$id': <String, dynamic>{},
      };

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
      int Function(String id) zeit) async {
    final ids = _neuesteZuerst(alle.keys, zeit).reversed.toList();
    await Future.wait([
      for (final w in _welten)
        p.setStringList('${w}_bookmarks', [
          for (final id in ids)
            if (id.startsWith('$w/')) id.substring(w.length + 1),
        ]),
    ]);
  }
}

/// Hearts in the knowledge area (local database).
class _WissenSpeicher extends MitnahmeSpeicher {
  const _WissenSpeicher() : super('wissen');
  static const _box = 'knowledge_favorites';

  @override
  Future<Map<String, Daten>> lies(SharedPreferences p) async {
    final db = SqliteStorageService.instance;
    if (!db.bereit) throw const SpeicherNichtBereit();
    return {
      for (final id in await db.getKeys(_box))
        if (db.getSync(_box, id) case final Map<dynamic, dynamic> m)
          id: Map<String, dynamic>.from(m),
    };
  }

  @override
  Future<void> schreibe(SharedPreferences p, Map<String, Daten> alle,
      int Function(String id) zeit) async {
    final db = SqliteStorageService.instance;
    final jetzt = await lies(p);
    // Both change the memory of the database first and then the disk.
    await Future.wait([
      for (final id in jetzt.keys)
        if (!alle.containsKey(id)) db.delete(_box, id),
      for (final e in alle.entries)
        if (jetzt[e.key] == null ||
            fingerabdruck(jetzt[e.key]!) != fingerabdruck(e.value))
          db.put(_box, e.key, e.value),
    ]);
  }
}
