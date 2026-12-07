// "Meine Menschen": birth data of family and friends. Stays on the device.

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

  static List<SpiritPerson> all() => [
        for (final j in SqliteStorageService.instance.getAllSync(_box))
          SpiritPerson.fromJson(j as Map),
      ]..sort((a, b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));

  static Future<void> save(SpiritPerson p) =>
      SqliteStorageService.instance.put(_box, p.id, p.toJson());

  static Future<void> delete(String id) =>
      SqliteStorageService.instance.delete(_box, id);
}
