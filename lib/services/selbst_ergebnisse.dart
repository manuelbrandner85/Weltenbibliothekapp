// Results of Enneagram, Ikigai, the lines of the hand and the Aura-Quiz. The
// newest one is kept on the device for "Dein Überblick", every one goes into
// the diary.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/enneagramm.dart';

class EnneagrammErgebnis {
  const EnneagrammErgebnis(this.typ, this.fluegel, this.gleichauf, this.at);

  /// 1 to 9.
  final int typ;

  /// The neighbour with more points, null if both are level.
  final int? fluegel;

  /// All types with the most points, [typ] included.
  final List<int> gleichauf;
  final DateTime? at;

  EnneagrammTyp get text => enneagrammTypen[typ - 1];
  String get name => gleichauf
      .map((t) => 'Typ $t: ${enneagrammTypen[t - 1].name}')
      .join(' und ');
}

/// Points per type, type 1 first. [antworten] in the order of the screen.
List<int> enneagrammPunkte(Map<int, int> antworten) {
  final punkte = List.filled(9, 0);
  antworten.forEach((i, wert) => punkte[i % 9] += wert);
  return punkte;
}

EnneagrammErgebnis enneagrammAuswerten(Map<int, int> antworten, DateTime at) {
  final punkte = enneagrammPunkte(antworten);
  final most = punkte.reduce((a, b) => a > b ? a : b);
  final vorn = [
    for (var i = 0; i < 9; i++)
      if (punkte[i] == most) i + 1
  ];
  final typ = vorn.first;
  final links = typ == 1 ? 9 : typ - 1;
  final rechts = typ == 9 ? 1 : typ + 1;
  final vergleich = punkte[links - 1].compareTo(punkte[rechts - 1]);
  return EnneagrammErgebnis(
      typ,
      vergleich == 0
          ? null
          : vergleich > 0
              ? links
              : rechts,
      vorn,
      at);
}

/// What was written down for a tool, with the day.
class SelbstNotiz {
  const SelbstNotiz(this.werte, this.at);

  final Map<String, String> werte;
  final DateTime? at;

  static SelbstNotiz? lesen(String? raw) {
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SelbstNotiz({
        for (final e in (map['werte'] as Map).entries) '${e.key}': '${e.value}'
      }, DateTime.tryParse('${map['at']}'));
    } catch (_) {
      return null;
    }
  }
}

const _enneagramm = 'selbst_enneagramm_v1';
const ikigaiSchluessel = 'selbst_ikigai_v1';
const handlinienSchluessel = 'selbst_handlinien_v1';

/// Newest Aura-Quiz result: 'farben' holds the strongest colours, comma
/// separated (more than one when they are level).
const auraSchluessel = 'selbst_aura_v1';

Future<void> speichereSelbst(
    String schluessel, Map<String, String> werte) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(schluessel,
      jsonEncode({'werte': werte, 'at': DateTime.now().toIso8601String()}));
}

Future<SelbstNotiz?> ladeSelbst(String schluessel) async => SelbstNotiz.lesen(
    (await SharedPreferences.getInstance()).getString(schluessel));

Future<void> speichereEnneagramm(EnneagrammErgebnis e) =>
    speichereSelbst(_enneagramm, {
      'vorn': e.gleichauf.join(','),
      if (e.fluegel != null) 'fluegel': '${e.fluegel}',
    });

Future<EnneagrammErgebnis?> ladeEnneagramm() async {
  final notiz = await ladeSelbst(_enneagramm);
  if (notiz == null) return null;
  final vorn = [
    for (final t in (notiz.werte['vorn'] ?? '').split(','))
      if (int.tryParse(t) case final n? when n >= 1 && n <= 9) n
  ];
  if (vorn.isEmpty) return null;
  return EnneagrammErgebnis(
      vorn.first, int.tryParse(notiz.werte['fluegel'] ?? ''), vorn, notiz.at);
}

Future<void> speichereAura(List<String> farben) =>
    speichereSelbst(auraSchluessel, {'farben': farben.join(',')});

class AuraErgebnis {
  const AuraErgebnis(this.farben, this.at);

  /// The strongest colours, e.g. ['Blau'] or ['Blau', 'Grün'] when level.
  final List<String> farben;
  final DateTime? at;
}

/// Colours of the newest Aura-Quiz, or null.
Future<AuraErgebnis?> ladeAura() async {
  final notiz = await ladeSelbst(auraSchluessel);
  if (notiz == null) return null;
  final farben = [
    for (final f in (notiz.werte['farben'] ?? '').split(','))
      if (f.trim().isNotEmpty) f.trim(),
  ];
  return farben.isEmpty ? null : AuraErgebnis(farben, notiz.at);
}
