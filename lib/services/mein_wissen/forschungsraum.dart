// "Forschungsräume": a workspace for one topic with notes, links and sources
// of the library (tables research_rooms, research_room_members,
// research_room_items, migration v200). Private for the owner until they
// invite someone by user name; the invited person decides. Members read and
// add; everyone deletes their own entries, the owner deletes the room.

import 'package:supabase_flutter/supabase_flutter.dart';

class Forschungsraum {
  const Forschungsraum({
    required this.id,
    required this.titel,
    required this.thema,
    required this.von,
    required this.meiner,
    required this.eingeladen,
    required this.mitglieder,
    required this.eintraege,
    required this.zuletzt,
  });

  final String id;
  final String titel;
  final String thema;

  /// Name of the owner.
  final String von;
  final bool meiner;

  /// Invited, not decided yet: nothing of the room is visible.
  final bool eingeladen;
  final int mitglieder;
  final int eintraege;
  final DateTime zuletzt;

  static Forschungsraum aus(Map r) => Forschungsraum(
        id: '${r['id']}',
        titel: '${r['title'] ?? ''}',
        thema: '${r['topic'] ?? ''}',
        von: '${r['owner_name'] ?? 'Mitglied'}',
        meiner: r['is_owner'] == true,
        eingeladen: r['state'] == 'invited',
        mitglieder: (r['members'] as num?)?.toInt() ?? 1,
        eintraege: (r['items'] as num?)?.toInt() ?? 0,
        zuletzt: DateTime.tryParse('${r['updated_at']}')?.toLocal() ??
            DateTime.now(),
      );
}

class RaumEintrag {
  const RaumEintrag({
    required this.id,
    required this.art,
    required this.text,
    required this.url,
    required this.vonMir,
    required this.von,
    required this.zeit,
  });

  final String id;

  /// 'notiz', 'link' or 'quelle'.
  final String art;
  final String text;
  final String? url;
  final bool vonMir;
  final String von;
  final DateTime zeit;
}

class RaumPerson {
  const RaumPerson(this.name, this.leitet, this.eingeladen, this.id);
  final String name;
  final bool leitet;
  final bool eingeladen;
  final String id;
}

class RaumFehler implements Exception {
  const RaumFehler(this.text);
  final String text;
  @override
  String toString() => text;
}

/// Checks before anything goes to the server; null means fine.
String? pruefeRaumTitel(String t) {
  final s = t.trim();
  if (s.length < 3) return 'Der Name braucht mindestens drei Zeichen.';
  if (s.length > 80) return 'Der Name darf höchstens 80 Zeichen haben.';
  return null;
}

String? pruefeLink(String url) {
  final u = Uri.tryParse(url.trim());
  if (u == null ||
      !(u.scheme == 'https' || u.scheme == 'http') ||
      u.host.isEmpty) {
    return 'Bitte eine Adresse mit https:// eingeben.';
  }
  if (url.length > 1000) return 'Diese Adresse ist zu lang.';
  return null;
}

abstract class RaumSpeicher {
  bool get angemeldet;
  Future<List<Forschungsraum>> meine();
  Future<String> neu(String titel, String thema);
  Future<void> loeschen(String raumId);
  Future<void> einladen(String raumId, String name);
  Future<void> antworten(String raumId, bool annehmen);
  Future<void> verlassen(String raumId);
  Future<void> entferneMitglied(String raumId, String userId);
  Future<List<RaumPerson>> personen(String raumId);
  Future<List<RaumEintrag>> eintraege(String raumId);
  Future<void> lege(String raumId, String art, String text, {String? url});
  Future<void> entferneEintrag(String id);

  /// Whether other members may invite me. True when never changed.
  Future<bool> einladungenErlaubt();
  Future<void> setzeEinladungen(bool erlaubt);

  /// Never again invitations from the person who invited me to [raumId].
  Future<void> sperren(String raumId);

  /// How many people I blocked, and lifting all of these blocks.
  Future<int> gesperrte();
  Future<void> sperrenAufheben();
}

class Forschungsraeume implements RaumSpeicher {
  Forschungsraeume._();
  static final Forschungsraeume instance = Forschungsraeume._();

  SupabaseClient get _db => Supabase.instance.client;
  String? get _ich {
    try {
      return _db.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  @override
  bool get angemeldet => _ich != null;

  static RaumFehler _fehler(Object e) {
    final t = e.toString();
    if (t.contains('too many rooms')) {
      return const RaumFehler(
          'Du hast schon 20 Räume. Lösche zuerst einen alten.');
    }
    if (t.contains('room full')) {
      return const RaumFehler('Dieser Raum ist voll (500 Einträge).');
    }
    if (t.contains('member is restricted')) {
      return const RaumFehler(
          'Dein Konto ist gerade gesperrt oder stummgeschaltet. Darum geht das nicht.');
    }
    return const RaumFehler(
        'Das ging gerade nicht. Bitte prüfe dein Internet und versuche es noch einmal.');
  }

  Future<T> _mach<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on RaumFehler {
      rethrow;
    } catch (e) {
      throw _fehler(e);
    }
  }

  @override
  Future<List<Forschungsraum>> meine() => _mach(() async {
        final rows = await _db.rpc('my_research_rooms') as List;
        return [for (final r in rows.whereType<Map>()) Forschungsraum.aus(r)];
      });

  @override
  Future<String> neu(String titel, String thema) => _mach(() async {
        final f = pruefeRaumTitel(titel);
        if (f != null) throw RaumFehler(f);
        final row = await _db
            .from('research_rooms')
            .insert({'title': titel.trim(), 'topic': thema.trim()})
            .select('id')
            .single();
        return '${row['id']}';
      });

  @override
  Future<void> loeschen(String raumId) =>
      _mach(() => _db.from('research_rooms').delete().eq('id', raumId));

  Future<void> _antwort(Object? r) async {
    if (r is Map && r['error'] != null) throw RaumFehler('${r['error']}');
  }

  @override
  Future<void> einladen(String raumId, String name) => _mach(() async {
        if (name.trim().length < 2) {
          throw const RaumFehler(
              'Bitte den Namen eingeben, wie er im Profil steht.');
        }
        await _antwort(await _db.rpc('research_room_invite',
            params: {'p_room': raumId, 'p_name': name.trim()}));
      });

  @override
  Future<void> antworten(String raumId, bool annehmen) =>
      _mach(() async => _antwort(await _db.rpc('research_room_answer',
          params: {'p_room': raumId, 'p_accept': annehmen})));

  @override
  Future<void> verlassen(String raumId) => _mach(() => _db
      .from('research_room_members')
      .delete()
      .eq('room_id', raumId)
      .eq('user_id', _ich ?? ''));

  @override
  Future<void> entferneMitglied(String raumId, String userId) => _mach(() => _db
      .from('research_room_members')
      .delete()
      .eq('room_id', raumId)
      .eq('user_id', userId));

  @override
  Future<List<RaumPerson>> personen(String raumId) => _mach(() async {
        final rows = await _db
            .rpc('research_room_people', params: {'p_room': raumId}) as List;
        return [
          for (final r in rows.whereType<Map>())
            RaumPerson('${r['name']}', r['role'] == 'owner',
                r['state'] == 'invited', '${r['user_id']}'),
        ];
      });

  @override
  Future<List<RaumEintrag>> eintraege(String raumId) => _mach(() async {
        final rows = await _db
            .rpc('research_room_entries', params: {'p_room': raumId}) as List;
        final ich = _ich;
        return [
          for (final r in rows.whereType<Map>())
            RaumEintrag(
              id: '${r['id']}',
              art: '${r['kind']}',
              text: '${r['text'] ?? ''}',
              url: r['url'] == null ? null : '${r['url']}',
              vonMir: '${r['author_id']}' == ich,
              von: '${r['author_name'] ?? 'Mitglied'}',
              zeit: DateTime.tryParse('${r['created_at']}')?.toLocal() ??
                  DateTime.now(),
            ),
        ];
      });

  @override
  Future<void> lege(String raumId, String art, String text, {String? url}) =>
      _mach(() async {
        if (url != null) {
          final f = pruefeLink(url);
          if (f != null) throw RaumFehler(f);
        }
        if (text.trim().isEmpty && url == null) {
          throw const RaumFehler('Bitte etwas eintragen.');
        }
        await _db.from('research_room_items').insert({
          'room_id': raumId,
          'kind': art,
          'text': text.trim().length > 4000
              ? text.trim().substring(0, 4000)
              : text.trim(),
          if (url != null) 'url': url.trim(),
        });
      });

  @override
  Future<void> entferneEintrag(String id) =>
      _mach(() => _db.from('research_room_items').delete().eq('id', id));

  @override
  Future<bool> einladungenErlaubt() => _mach(() async {
        final ich = _ich;
        if (ich == null) return true;
        final row = await _db
            .from('research_room_settings')
            .select('invites_allowed')
            .eq('user_id', ich)
            .maybeSingle();
        return row == null || row['invites_allowed'] != false;
      });

  @override
  Future<void> sperren(String raumId) => _mach(() async => _antwort(await _db
      .rpc('research_room_block_inviter', params: {'p_room': raumId})));

  @override
  Future<int> gesperrte() => _mach(() async {
        final ich = _ich;
        if (ich == null) return 0;
        final rows = await _db
            .from('research_room_blocks')
            .select('blocked_id')
            .eq('user_id', ich) as List;
        return rows.length;
      });

  @override
  Future<void> sperrenAufheben() => _mach(() async {
        final ich = _ich;
        if (ich == null) return;
        await _db.from('research_room_blocks').delete().eq('user_id', ich);
      });

  @override
  Future<void> setzeEinladungen(bool erlaubt) =>
      _mach(() async => _antwort(await _db
          .rpc('research_room_set_invites', params: {'p_allowed': erlaubt})));
}
