// "Meine Menschen": birth data of family and friends. Stays on the device.

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;

import '../models/energie_profile.dart';
import 'spirit_store.dart';
import 'sqlite_storage_service.dart';

class SpiritPerson {
  const SpiritPerson({
    required this.id,
    required this.firstName,
    required this.birthDate,
    this.lastName = '',
    this.hour,
    this.minute,
    this.place = '',
    this.latitude,
    this.longitude,
  });

  final String id;
  final String firstName;
  final String lastName;
  final DateTime birthDate;

  /// Null if the birth time is unknown.
  final int? hour;
  final int? minute;
  final String place;
  final double? latitude;
  final double? longitude;

  String get fullName => '$firstName $lastName'.trim();

  /// True for the user, whose data comes from the profile (see spiritMe).
  bool get istIch => id == 'me';

  /// The same birth data in the form the calculators work with.
  EnergieProfile get alsProfil => EnergieProfile(
        username: '',
        firstName: firstName,
        lastName: lastName,
        birthDate: birthDate,
        birthPlace: place,
        birthTime: hour == null
            ? null
            : '${hour.toString().padLeft(2, '0')}:'
                '${(minute ?? 0).toString().padLeft(2, '0')}',
        birthTimeUnknown: hour == null,
        birthLatitude: latitude,
        birthLongitude: longitude,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'first': firstName,
        'last': lastName,
        'birth': birthDate.toIso8601String().substring(0, 10),
        'hour': hour,
        'minute': minute,
        'place': place,
        'lat': latitude,
        'lng': longitude,
      };

  factory SpiritPerson.fromJson(Map<dynamic, dynamic> j) => SpiritPerson(
        id: j['id'] as String,
        firstName: j['first'] as String,
        lastName: j['last'] as String? ?? '',
        birthDate: DateTime.parse(j['birth'] as String),
        hour: j['hour'] as int?,
        minute: j['minute'] as int?,
        place: j['place'] as String? ?? '',
        latitude: (j['lat'] as num?)?.toDouble(),
        longitude: (j['lng'] as num?)?.toDouble(),
      );
}

class SpiritPeople {
  const SpiritPeople._();
  static const _box = 'spirit_people';

  static List<SpiritPerson> all() {
    final people = <SpiritPerson>[];
    for (final j in SqliteStorageService.instance.getAllSync(_box)) {
      try {
        people.add(SpiritPerson.fromJson(j as Map));
      } catch (e) {
        // One damaged entry must not hide the others.
        debugPrint('Meine Menschen, Eintrag: $e');
      }
    }
    return people
      ..sort((a, b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
  }

  static Future<void> save(SpiritPerson p) =>
      SqliteStorageService.instance.put(_box, p.id, p.toJson());

  static Future<void> delete(String id) =>
      SqliteStorageService.instance.delete(_box, id);

  static const _statusBox = 'spirit_people_status';
  static const _statusKey = 'uebernahme';
  static Future<int>? _running;

  /// Takes people over once who were entered in older tools (partner data and
  /// saved charts of others). The old entries stay where they are. Returns how
  /// many entries were added or completed.
  ///
  /// Waits for the profile [ich], otherwise the user's own charts would turn
  /// up as somebody else.
  static Future<int> uebernehmen(SpiritPerson? ich) => ich == null
      ? Future.value(0)
      : _running ??= _uebernehmen(ich).whenComplete(() => _running = null);

  static Future<int> _uebernehmen(SpiritPerson ich) async {
    final db = SqliteStorageService.instance;
    final saved = db.getSync(_statusBox, _statusKey);
    final status = saved is Map ? saved : const {};
    // Charts saved later are not people to take over. Old ones that only
    // arrive now from the account are.
    final since =
        DateTime.tryParse('${status['seit']}') ?? DateTime.now().toUtc();
    final done = {
      for (final q in status['quellen'] as List? ?? const []) '$q',
    };
    final old = <AlteAngabe>[];
    for (final j in db.getAllSync('partner_profiles')) {
      final a = j is Map ? AlteAngabe.ausPartner(j) : null;
      if (a != null) old.add(a);
    }
    for (final table in const [
      'natal_charts',
      'human_design_charts',
      'soul_contracts',
    ]) {
      for (final row in await SpiritStore.of(table).rows()) {
        final a = AlteAngabe.ausZeile(table, row);
        if (a != null) old.add(a);
      }
    }
    final fresh = [
      for (final a in old)
        if (!done.contains(a.quelle) &&
            (a.gespeichert == null || !a.gespeichert!.isAfter(since)))
          a,
    ];
    final changed = menschenUebernehmen(all(), fresh, ich: ich);
    for (final p in changed) {
      await save(p);
    }
    if (saved is! Map || fresh.isNotEmpty) {
      await db.put(_statusBox, _statusKey, {
        'seit': since.toIso8601String(),
        'quellen': [...done, for (final a in fresh) a.quelle],
      });
    }
    return changed.length;
  }
}

/// Birth data from an older tool.
class AlteAngabe {
  const AlteAngabe({
    required this.quelle,
    required this.person,
    this.gespeichert,
  });

  /// Table and id, so that nobody is taken over twice.
  final String quelle;
  final SpiritPerson person;
  final DateTime? gespeichert;

  /// Titles that name no person.
  static const _ohneName = {'', 'ich', 'chart', 'hd-chart'};

  static AlteAngabe? ausPartner(Map<dynamic, dynamic> j) => _aus(
        'partner_profiles/${j['id']}',
        name: j['name'],
        birth: j['birthDate'],
      );

  static AlteAngabe? ausZeile(String table, Map<String, dynamic> r) => _aus(
        '$table/${r['id']}',
        name: r['label'] ?? r['full_name'],
        birth: r['birth_date'],
        time: r['birth_time_unknown'] == true ? null : r['birth_time'],
        place: r['birth_place'],
        latitude: r['birth_latitude'],
        longitude: r['birth_longitude'],
        saved: r['computed_at'],
      );

  static AlteAngabe? _aus(
    String quelle, {
    Object? name,
    Object? birth,
    Object? time,
    Object? place,
    Object? latitude,
    Object? longitude,
    Object? saved,
  }) {
    final full = '${name ?? ''}'.trim().replaceAll(RegExp(r'\s+'), ' ');
    final date = DateTime.tryParse('${birth ?? ''}');
    if (_ohneName.contains(full.toLowerCase()) || date == null) return null;
    final cut = full.lastIndexOf(' ');
    final clock = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch('${time ?? ''}');
    final hour = clock == null ? null : int.parse(clock[1]!);
    final known = hour != null && hour < 24;
    return AlteAngabe(
      quelle: quelle,
      gespeichert: DateTime.tryParse('${saved ?? ''}')?.toUtc(),
      person: SpiritPerson(
        id: 'alt_${quelle.replaceAll('/', '_')}',
        firstName: cut < 0 ? full : full.substring(0, cut),
        lastName: cut < 0 ? '' : full.substring(cut + 1),
        birthDate: DateTime(date.year, date.month, date.day),
        hour: known ? hour : null,
        minute: known ? int.parse(clock![2]!) : null,
        place: place is String ? place : '',
        latitude: latitude is num ? latitude.toDouble() : null,
        longitude: longitude is num ? longitude.toDouble() : null,
      ),
    );
  }
}

bool _derselbe(SpiritPerson a, SpiritPerson b) {
  if (a.birthDate.year != b.birthDate.year ||
      a.birthDate.month != b.birthDate.month ||
      a.birthDate.day != b.birthDate.day) {
    return false;
  }
  if (a.fullName.toLowerCase() == b.fullName.toLowerCase()) return true;
  return (a.lastName.isEmpty || b.lastName.isEmpty) &&
      a.firstName.toLowerCase() == b.firstName.toLowerCase();
}

/// The people to save when [alte] entries join those [vorhanden]: new ones,
/// and known ones that gain a birth time or place. Nothing already entered is
/// overwritten, and the user [ich] never becomes one of the others.
@visibleForTesting
List<SpiritPerson> menschenUebernehmen(
  List<SpiritPerson> vorhanden,
  List<AlteAngabe> alte, {
  required SpiritPerson ich,
}) {
  final people = [...vorhanden];
  final changed = <String, SpiritPerson>{};
  for (final a in alte) {
    final p = a.person;
    if (_derselbe(p, ich)) continue;
    final i = people.indexWhere((x) => _derselbe(x, p));
    if (i < 0) {
      people.add(p);
      changed[p.id] = p;
      continue;
    }
    final known = people[i];
    final time = known.hour == null && p.hour != null;
    final place = known.latitude == null &&
        (known.place.isEmpty || known.place == p.place) &&
        (p.latitude != null || (known.place.isEmpty && p.place.isNotEmpty));
    if (!time && !place) continue;
    final more = SpiritPerson(
      id: known.id,
      firstName: known.firstName,
      lastName: known.lastName,
      birthDate: known.birthDate,
      hour: time ? p.hour : known.hour,
      minute: time ? p.minute : known.minute,
      place: place ? p.place : known.place,
      latitude: place ? p.latitude : known.latitude,
      longitude: place ? p.longitude : known.longitude,
    );
    people[i] = more;
    changed[more.id] = more;
  }
  return [...changed.values];
}
