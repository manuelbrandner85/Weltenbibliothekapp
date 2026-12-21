// The lucid dreaming course: progress, nights and what they add up to.
// Everything stays on this phone. The dreams themselves live in the dream
// journal, a night only knows the id of its dream.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'fruehere_leben_ablage.dart';

/// Day as yyyy-mm-dd, the way the dream journal keeps it.
String klartraumTagKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// How far somebody is in the course. A lesson opens on the morning after
/// the one before it was finished: 30 days, and a pause costs nothing.
class KlartraumStand {
  const KlartraumStand({this.fertig = 0, this.zuletzt = ''});

  static const _key = 'klartraum_kurs_v1';
  static const tage = 30;

  /// Number of finished lessons.
  final int fertig;

  /// Day on which the last one was finished.
  final String zuletzt;

  bool get begonnen => fertig > 0;
  bool get geschafft => fertig >= tage;

  /// Whether today's lesson is done already.
  bool heuteFertig(DateTime jetzt) => zuletzt == klartraumTagKey(jetzt);

  /// Highest lesson (1 to 30) that may be read today.
  int offenBis(DateTime jetzt) =>
      geschafft || heuteFertig(jetzt) ? fertig.clamp(1, tage) : fertig + 1;

  /// After [tag] is finished. Lessons that were read before change nothing.
  KlartraumStand nach(int tag, DateTime jetzt) =>
      tag != fertig + 1 || tag > offenBis(jetzt)
          ? this
          : KlartraumStand(fertig: tag, zuletzt: klartraumTagKey(jetzt));

  static Future<KlartraumStand> lade() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return const KlartraumStand();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return KlartraumStand(
        fertig: (j['fertig'] as int).clamp(0, tage),
        zuletzt: j['zuletzt'] as String,
      );
    } catch (_) {
      return const KlartraumStand();
    }
  }

  Future<bool> speichere() async =>
      (await SharedPreferences.getInstance()).setString(
          _key, jsonEncode({'fertig': fertig, 'zuletzt': zuletzt}));
}

/// One morning. There is one entry a day, its id is the day.
class KlartraumNacht extends Eintrag {
  const KlartraumNacht({
    required this.tag,
    required this.erinnert,
    required this.klar,
    required this.technik,
    this.traum,
  });

  /// Day of waking up, yyyy-mm-dd.
  final String tag;
  final bool erinnert;
  final bool klar;

  /// Id of the technique or 'keine'.
  final String technik;

  /// Id of the row in the dream journal.
  final String? traum;

  @override
  String get id => tag;

  @override
  Map<String, dynamic> toJson() => {
        'tag': tag,
        'erinnert': erinnert,
        'klar': klar,
        'technik': technik,
        'traum': traum,
      };

  static KlartraumNacht fromJson(Map<String, dynamic> j) => KlartraumNacht(
        tag: j['tag'] as String,
        erinnert: j['erinnert'] as bool,
        klar: j['klar'] as bool,
        technik: j['technik'] as String? ?? 'keine',
        traum: j['traum'] as String?,
      );
}

const klartraumAblage =
    Ablage<KlartraumNacht>('klartraum_naechte_v1', KlartraumNacht.fromJson);

/// Counts of nights, computed from the morning log and the dream journal.
class KlartraumStatistik {
  KlartraumStatistik(
    Iterable<KlartraumNacht> naechte,
    Iterable<Map<String, dynamic>> traeume,
    DateTime jetzt,
  ) {
    final tage = {for (final n in naechte) n.tag: n};
    // A dream in the journal proves that the night was remembered.
    for (final t in traeume) {
      final am = DateTime.tryParse('${t['dream_date'] ?? t['created_at']}');
      if (am == null) continue;
      final tag = klartraumTagKey(am.isUtc ? am.toLocal() : am);
      final alt = tage[tag];
      tage[tag] = KlartraumNacht(
        tag: tag,
        erinnert: true,
        klar: (alt?.klar ?? false) || t['lucid'] == true,
        technik: alt?.technik ?? 'keine',
        traum: alt?.traum,
      );
    }
    final heute = DateTime(jetzt.year, jetzt.month, jetzt.day);
    for (final n in tage.values) {
      final am = DateTime.tryParse(n.tag);
      if (am == null || am.isAfter(heute)) continue;
      gesamt++;
      if (n.erinnert) erinnert++;
      if (n.klar) klar++;
      final t = proTechnik.putIfAbsent(n.technik, () => [0, 0]);
      t[0]++;
      if (n.klar) t[1]++;
    }
    for (var w = 3; w >= 0; w--) {
      var g = 0, e = 0, k = 0;
      for (var d = 0; d < 7; d++) {
        final n = tage[klartraumTagKey(
            DateTime(heute.year, heute.month, heute.day - w * 7 - d))];
        if (n == null) continue;
        g++;
        if (n.erinnert) e++;
        if (n.klar) k++;
      }
      wochen.add([g, e, k]);
    }
    for (var d = tage.containsKey(klartraumTagKey(heute)) ? 0 : 1;
        tage.containsKey(klartraumTagKey(
            DateTime(heute.year, heute.month, heute.day - d)));
        d++) {
      serie++;
    }
  }

  /// Nights with an entry, nights remembered, lucid nights.
  int gesamt = 0;
  int erinnert = 0;
  int klar = 0;

  /// Mornings in a row with an entry, up to today or yesterday.
  int serie = 0;

  /// The last four weeks, oldest first: entries, remembered, lucid.
  final List<List<int>> wochen = [];

  /// Technique to nights and lucid nights.
  final Map<String, List<int>> proTechnik = {};

  int get prozentErinnert => gesamt == 0 ? 0 : (erinnert * 100 / gesamt).round();
}
