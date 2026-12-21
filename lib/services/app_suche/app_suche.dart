// One search for the whole app.
//
// Every kind of content registers one [SuchQuelle] in app_suche_quellen.dart.
// Content that ships with the app is listed completely ([LokaleQuelle]), so
// its hits can also be opened by id; content of the server answers one query
// at a time ([NetzQuelle]). A source that fails is named in the result instead
// of looking like "nothing found".

import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart';

import '../../data/symbole/symbol_lexikon.dart' show symbolNorm;
import '../../utils/suche.dart';

typedef SuchOeffner = FutureOr<void> Function(BuildContext context);

class SuchTreffer {
  SuchTreffer({
    required this.id,
    required this.titel,
    required this.untertitel,
    required this.welt,
    required this.oeffnen,
    this.worte = '',
    this.alteIds = const [],
  });

  /// Unique within its source.
  final String id;
  final String titel;
  final String untertitel;

  /// materie, energie, vorhang, ursprung or empty for the whole app.
  final String welt;
  final SuchOeffner oeffnen;

  /// Further text that finds the entry, never shown.
  final String worte;

  /// Ids from before a rename, so that saved links still open.
  final List<String> alteIds;

  late final String _titel = symbolNorm(titel);
  late final String _kurz = '$_titel ${symbolNorm(untertitel)}';
  late final String _alles = '$_kurz ${symbolNorm(worte)}';

  /// 0 is the best hit, null is none. [q] and [teile] are normalised.
  int? rang(String q, List<String> teile) {
    if (_titel == q) return 0;
    if (_titel.startsWith(q)) return 1;
    if (' $_titel'.contains(' $q')) return 2;
    if (teile.every(_titel.contains)) return 3;
    if (teile.every(_kurz.contains)) return 4;
    // Inside long texts only beginnings of words count.
    final alles = ' $_alles';
    if (teile.every((t) => alles.contains(' $t'))) return 5;
    return null;
  }
}

abstract class SuchQuelle {
  const SuchQuelle({
    required this.id,
    required this.name,
    required this.icon,
    this.hoechstens = 6,
  });

  final String id;

  /// Headline of the group, also used when the source fails.
  final String name;
  final IconData icon;

  /// Hits shown before "Mehr anzeigen".
  final int hoechstens;

  Future<List<SuchTreffer>> suche(String eingabe);
}

List<SuchTreffer> ordneTreffer(Iterable<SuchTreffer> alle, String eingabe) {
  final q = symbolNorm(eingabe);
  if (q.length < 2) return const [];
  final teile = q.split(' ').where((t) => t.length > 1).toList();
  if (teile.isEmpty) return const [];
  final nachRang = <int, List<SuchTreffer>>{};
  for (final t in alle) {
    final r = t.rang(q, teile);
    if (r != null) (nachRang[r] ??= []).add(t);
  }
  if (nachRang.isEmpty) {
    // Nothing fits exactly: forgive a typing error in the title.
    return [
      for (final t in alle)
        if (sucheAehnlich(q, t.titel)) t,
    ];
  }
  return [for (var r = 0; r <= 5; r++) ...?nachRang[r]];
}

class LokaleQuelle extends SuchQuelle {
  LokaleQuelle({
    required super.id,
    required super.name,
    required super.icon,
    super.hoechstens,
    required List<SuchTreffer> Function() eintraege,
  }) : _bauen = eintraege;

  final List<SuchTreffer> Function() _bauen;
  late final List<SuchTreffer> eintraege = List.unmodifiable(_bauen());

  SuchTreffer? nachId(String id) {
    for (final t in eintraege) {
      if (t.id == id || t.alteIds.contains(id)) return t;
    }
    return null;
  }

  @override
  Future<List<SuchTreffer>> suche(String eingabe) async =>
      ordneTreffer(eintraege, eingabe);
}

class NetzQuelle extends SuchQuelle {
  const NetzQuelle({
    required super.id,
    required super.name,
    required super.icon,
    super.hoechstens,
    required this.frage,
  });

  /// Throws when the server cannot be reached.
  final Future<List<SuchTreffer>> Function(String eingabe) frage;

  @override
  Future<List<SuchTreffer>> suche(String eingabe) => frage(eingabe);
}

/// Lists that come from the server once and are then searched on the phone.
class GeladeneQuelle extends SuchQuelle {
  GeladeneQuelle({
    required super.id,
    required super.name,
    required super.icon,
    super.hoechstens,
    required this.laden,
  });

  final Future<List<SuchTreffer>> Function() laden;
  Future<List<SuchTreffer>>? _liste;

  /// A failed download is not kept, so the next search tries again.
  Future<List<SuchTreffer>> alle() async {
    final f = _liste ??= laden();
    try {
      return await f;
    } catch (_) {
      if (identical(_liste, f)) _liste = null;
      rethrow;
    }
  }

  @override
  Future<List<SuchTreffer>> suche(String eingabe) async =>
      ordneTreffer(await alle(), eingabe);
}

class SuchGruppe {
  const SuchGruppe(this.quelle, this.treffer);
  final SuchQuelle quelle;
  final List<SuchTreffer> treffer;
}

class SuchErgebnis {
  const SuchErgebnis({
    this.gruppen = const [],
    this.ausgefallen = const [],
    this.offen = 0,
  });

  final List<SuchGruppe> gruppen;

  /// Sources that could not be searched.
  final List<SuchQuelle> ausgefallen;

  /// Sources that still work.
  final int offen;

  int get anzahl => gruppen.fold(0, (n, g) => n + g.treffer.length);
}

class AppSuche {
  AppSuche(this.quellen,
      {this.geduld = const Duration(seconds: 8), this.umgezogen = const {}});

  final List<SuchQuelle> quellen;

  /// Entries that now stand in another source: "source/id" to "source/id".
  final Map<String, String> umgezogen;

  /// How long one source may take.
  final Duration geduld;

  SuchQuelle? quelle(String id) {
    for (final q in quellen) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Gives a new result whenever a source has answered. Best group first.
  Stream<SuchErgebnis> suche(String eingabe) {
    final aus = StreamController<SuchErgebnis>();
    final treffer = <SuchQuelle, List<SuchTreffer>>{};
    final weg = <SuchQuelle>{};
    var offen = quellen.length;

    SuchErgebnis stand() {
      final q = symbolNorm(eingabe);
      final teile = q.split(' ').where((t) => t.length > 1).toList();
      int rang(SuchQuelle s) => treffer[s]!.first.rang(q, teile) ?? 6;
      final reihe = [
        for (final s in quellen)
          if (treffer[s]?.isNotEmpty ?? false) s,
      ];
      // Guesses for a typing error only help while nothing fits exactly.
      bool geraten(SuchQuelle s) => s is! NetzQuelle && rang(s) > 5;
      if (reihe.any((s) => !geraten(s))) reihe.removeWhere(geraten);
      final platz = {for (var i = 0; i < quellen.length; i++) quellen[i]: i};
      reihe.sort((a, b) {
        final r = rang(a).compareTo(rang(b));
        return r != 0 ? r : platz[a]!.compareTo(platz[b]!);
      });
      return SuchErgebnis(
        gruppen: [for (final s in reihe) SuchGruppe(s, treffer[s]!)],
        ausgefallen: [
          for (final s in quellen)
            if (weg.contains(s)) s,
        ],
        offen: offen,
      );
    }

    Future<void> frage(SuchQuelle s) async {
      try {
        treffer[s] = await Future.sync(() => s.suche(eingabe)).timeout(geduld);
      } catch (e) {
        debugPrint('Suche in ${s.id}: $e');
        weg.add(s);
      }
      offen--;
      if (aus.isClosed) return;
      aus.add(stand());
      if (offen == 0) await aus.close();
    }

    aus.onListen = () {
      if (quellen.isEmpty) {
        aus.add(const SuchErgebnis());
        aus.close();
      }
      for (final s in quellen) {
        frage(s);
      }
    };
    return aus.stream;
  }

  /// Entry of a list on the phone, also when it has moved since.
  SuchTreffer? lokal(String quelleId, String id) {
    final ziel = umgezogen['$quelleId/$id'];
    if (ziel != null) {
      final i = ziel.indexOf('/');
      return lokal(ziel.substring(0, i), ziel.substring(i + 1));
    }
    final q = quelle(quelleId);
    return q is LokaleQuelle ? q.nachId(id) : null;
  }

  /// Entry with this id, or with exactly this title. Null when it does not
  /// exist any more; throws when its list cannot be loaded.
  Future<SuchTreffer?> eintrag(String quelleId,
      {String id = '', String titel = ''}) async {
    if (id.isNotEmpty) {
      if (lokal(quelleId, id) case final t?) return t;
    }
    final q = quelle(quelleId);
    final alle = switch (q) {
      LokaleQuelle() => q.eintraege,
      GeladeneQuelle() => await q.alle(),
      _ => const <SuchTreffer>[],
    };
    for (final t in alle) {
      if (id.isNotEmpty ? t.id == id : t.titel == titel) return t;
    }
    return null;
  }

  /// Opens an entry by its id. False when that is not possible.
  Future<bool> oeffne(BuildContext context, String quelleId, String id) async {
    try {
      final t = await eintrag(quelleId, id: id);
      if (t == null || !context.mounted) return false;
      await t.oeffnen(context);
      return true;
    } catch (e) {
      debugPrint('Öffnen von $quelleId/$id: $e');
      return false;
    }
  }

  /// Entries of the app that fit a whole question. First all its words
  /// together, then the single ones.
  Future<List<(SuchQuelle, SuchTreffer)>> zuFrage(String frage,
      {int hoechstens = 8}) async {
    final worte = stichworte(frage);
    final funde = <(SuchQuelle, SuchTreffer)>[];
    final gesehen = <SuchTreffer>{};
    for (final w in {worte.join(' '), ...worte}) {
      for (final s in quellen.whereType<LokaleQuelle>()) {
        for (final t in (await s.suche(w)).take(2)) {
          if (funde.length >= hoechstens) return funde;
          if (gesehen.add(t)) funde.add((s, t));
        }
      }
    }
    return funde;
  }

  /// Titles that are written almost like [eingabe].
  List<String> aehnliche(String eingabe, {int hoechstens = 4}) {
    final q = symbolNorm(eingabe);
    if (q.length < 4) return const [];
    final funde = <String, int>{};
    for (final s in quellen.whereType<LokaleQuelle>()) {
      for (final t in s.eintraege) {
        var best = 99;
        for (final w in [t._titel, ...t._titel.split(' ')]) {
          if ((w.length - q.length).abs() > 2 || w.length < 4) continue;
          final d = schreibAbstand(w, q);
          if (d < best) best = d;
        }
        final erlaubt = q.length < 7 ? 1 : 2;
        if (best > 0 && best <= erlaubt) {
          final alt = funde[t.titel];
          if (alt == null || best < alt) funde[t.titel] = best;
        }
      }
    }
    final reihe = funde.keys.toList()
      ..sort((a, b) {
        final d = funde[a]!.compareTo(funde[b]!);
        return d != 0 ? d : a.length.compareTo(b.length);
      });
    return reihe.take(hoechstens).toList();
  }
}

const _fuellworte = {
  'aber', 'alle', 'auch', 'auf', 'aus', 'bei', 'beim', 'das', 'dem', 'den',
  'der', 'des', 'die', 'dies', 'diese', 'dieser', 'ein', 'eine', 'einem',
  'einen', 'einer', 'eines', 'es', 'etwas', 'fuer', 'gab', 'gibt', 'hat',
  'hatte', 'haben', 'ich', 'im', 'in', 'ist', 'kann', 'man', 'mehr', 'mein',
  'meine', 'mit', 'nach', 'nicht', 'ob', 'oder', 'sich', 'sie', 'sind', 'so',
  'steckt', 'ueber', 'um', 'und', 'unter', 'verbindet', 'vom', 'von', 'vor',
  'war', 'waren', 'warum', 'was', 'welche', 'welcher', 'welches', 'wem',
  'wen', 'wer', 'wie', 'wieso', 'wird', 'wo', 'woher', 'wurde', 'wurden',
  'zu', 'zum', 'zur', 'zwischen', 'bedeutet', 'bedeuten', 'bedeutung',
  'erklaere', 'erzaehl', 'mir', 'bitte', 'weiss', 'wissen', //
};

/// Words of a question that carry its meaning.
List<String> stichworte(String frage) => [
      for (final w in symbolNorm(frage).split(' '))
        if (w.length > 2 && !_fuellworte.contains(w)) w,
    ];

/// Wrong, missing and swapped letters between two words.
int schreibAbstand(String a, String b) {
  var vorvor = <int>[];
  var vor = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final jetzt = List<int>.filled(b.length + 1, i);
    for (var j = 1; j <= b.length; j++) {
      final gleich = a[i - 1] == b[j - 1] ? 0 : 1;
      var d = vor[j - 1] + gleich;
      if (vor[j] + 1 < d) d = vor[j] + 1;
      if (jetzt[j - 1] + 1 < d) d = jetzt[j - 1] + 1;
      if (i > 1 &&
          j > 1 &&
          a[i - 1] == b[j - 2] &&
          a[i - 2] == b[j - 1] &&
          vorvor[j - 2] + 1 < d) {
        d = vorvor[j - 2] + 1;
      }
      jetzt[j] = d;
    }
    vorvor = vor;
    vor = jetzt;
  }
  return vor.last;
}
