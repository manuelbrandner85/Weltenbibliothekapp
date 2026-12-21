// Lists that stay on this phone only: what was seen on a journey, letters,
// dialogues, signs and nights. Nothing here is ever sent anywhere.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/saved_entries.dart';

/// One stored thing with a stable id.
abstract class Eintrag {
  const Eintrag();
  String get id;
  Map<String, dynamic> toJson();
}

class Ablage<T extends Eintrag> {
  const Ablage(this.schluessel, this.fromJson);

  final String schluessel;
  final T Function(Map<String, dynamic>) fromJson;

  Future<List<T>> alle() async => savedEntries(
      await SharedPreferences.getInstance(), schluessel, fromJson);

  /// Adds [e] in front or puts it in the place of the entry with its id.
  /// False if the phone could not store it.
  Future<bool> speichere(T e) async {
    final liste = await alle();
    final i = liste.indexWhere((x) => x.id == e.id);
    if (i < 0) {
      liste.insert(0, e);
    } else {
      liste[i] = e;
    }
    return _schreibe(liste);
  }

  /// Adds many at once and skips those that are there already. Returns how
  /// many were new, -1 if storing failed.
  Future<int> uebernimm(Iterable<T> neue) async {
    final liste = await alle();
    final da = {for (final e in liste) e.id};
    final dazu = [
      for (final e in neue)
        if (da.add(e.id)) e,
    ];
    if (dazu.isEmpty) return 0;
    return await _schreibe([...liste, ...dazu]) ? dazu.length : -1;
  }

  Future<bool> loesche(String id) async =>
      _schreibe((await alle()).where((e) => e.id != id).toList());

  /// Removes everything, also the copy that is kept of damaged data.
  Future<bool> loescheAlles() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('${schluessel}_sicherung');
    return p.remove(schluessel);
  }

  Future<bool> _schreibe(List<T> liste) async {
    final p = await SharedPreferences.getInstance();
    return p.setString(
        schluessel, jsonEncode([for (final e in liste) e.toJson()]));
  }
}

String neueId() => DateTime.now().microsecondsSinceEpoch.toString();

/// What somebody saw on a guided journey.
class ReiseNotiz extends Eintrag {
  const ReiseNotiz({
    required this.id,
    required this.am,
    required this.reise,
    required this.weg,
    required this.felder,
  });

  @override
  final String id;
  final DateTime am;

  /// Id of the journey.
  final String reise;

  /// Choices made on the way.
  final List<String> weg;

  /// Key of the field and what was written there.
  final Map<String, String> felder;

  String feld(String key) => felder[key] ?? '';

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'am': am.toUtc().toIso8601String(),
        'reise': reise,
        'weg': weg,
        'felder': felder,
      };

  static ReiseNotiz fromJson(Map<String, dynamic> j) => ReiseNotiz(
        id: j['id'] as String,
        am: DateTime.parse(j['am'] as String).toLocal(),
        reise: j['reise'] as String? ?? '',
        weg: [for (final w in j['weg'] as List? ?? const []) '$w'],
        felder: {
          for (final e in (j['felder'] as Map? ?? const {}).entries)
            '${e.key}': '${e.value}',
        },
      );
}

const fruehereLebenAblage =
    Ablage<ReiseNotiz>('fruehere_leben_tagebuch_v1', ReiseNotiz.fromJson);
