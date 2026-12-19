// Connects the personal library with what already exists in the app:
// the search register (every lesson, book, file, symbol ... with an id),
// finished lessons, books in progress, the saved list and the private
// reading trace. All on the phone; the heavy part runs in an isolate.

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/widgets.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../data/lehre/lehre_katalog.dart';
import '../app_suche/app_suche.dart';
import '../app_suche/app_suche_quellen.dart' show appSuche;
import '../buecher_service.dart';
import '../lehre_progress.dart';
import '../merkliste.dart';
import 'lese_spur.dart';
import 'wissens_profil.dart';

/// Sources of the register that hold content to read (no tools).
const kInhaltsQuellen = [
  'lehre', 'buch', 'akte', 'begriff', 'erklaert', 'botschaft', 'vorhang_mehr',
  'unseen', 'volk', 'heilkunde', 'frage', 'alter_text', 'urzeit', 'planet',
  'spirit', 'symbol', //
];

/// The next thing to do on the personal path.
class NaechsterSchritt {
  const NaechsterSchritt({
    required this.titel,
    required this.text,
    required this.welt,
    this.quelle = '',
    this.id = '',
    this.art = 'lesen',
  });

  final String titel;
  final String text;
  final String welt;

  /// Entry of the search register to open; empty for [art] 'karten'.
  final String quelle;
  final String id;

  /// 'weiterlesen', 'lektion', 'karten' or 'neu'.
  final String art;
}

class _ProfilAuftrag {
  const _ProfilAuftrag(this.signale, this.vorlieben);
  final List<Signal> signale;
  final Map<String, double> vorlieben;
}

class _EmpfehlAuftrag {
  const _EmpfehlAuftrag(this.profil, this.kandidaten, this.bekannt,
      this.abgelehnt, this.anzahl, this.nurWelt);
  final WissensProfil profil;
  final List<Kandidat> kandidaten;
  final Set<String> bekannt;
  final Set<String> abgelehnt;
  final int anzahl;
  final String? nurWelt;
}

class _VerbindAuftrag {
  const _VerbindAuftrag(this.kandidaten, this.seed, this.bevorzugt);
  final List<Kandidat> kandidaten;
  final int seed;
  final List<String> bevorzugt;
}

WissensProfil _profilJob(_ProfilAuftrag a) =>
    WissensProfil.aus(a.signale, vorlieben: a.vorlieben);

List<Empfehlung> _empfehlJob(_EmpfehlAuftrag a) => empfehle(
      a.profil,
      a.nurWelt == null
          ? a.kandidaten
          : [
              for (final k in a.kandidaten)
                if (k.welt == a.nurWelt) k,
            ],
      bekannt: a.bekannt,
      abgelehnt: a.abgelehnt,
      anzahl: a.anzahl,
    );

List<Verbindung> _verbindJob(_VerbindAuftrag a) =>
    verbindungen(a.kandidaten, a.seed, bevorzugt: a.bevorzugt);

String _kurz(String s, int n) => s.length <= n ? s : s.substring(0, n);

class MeinWissen {
  MeinWissen._();

  static List<Kandidat>? _kandidaten;

  /// Every content entry of the register as plain data.
  static List<Kandidat> kandidaten() => _kandidaten ??= [
        for (final id in kInhaltsQuellen)
          if (appSuche.quelle(id) case final LokaleQuelle q)
            for (final t in q.eintraege)
              if (t.welt.isNotEmpty)
                Kandidat(
                  quelle: id,
                  id: t.id,
                  titel: t.titel,
                  untertitel: t.untertitel,
                  welt: t.welt,
                  text: _kurz(t.worte, 600),
                ),
      ];

  static SuchTreffer? treffer(String quelle, String id) {
    final q = appSuche.quelle(quelle);
    return q is LokaleQuelle ? q.nachId(id) : null;
  }

  /// Opens an entry of the register and remembers it in the trace.
  static Future<bool> oeffne(
      BuildContext context, String quelle, String id) async {
    final t = treffer(quelle, id);
    if (t != null) {
      await LeseSpur.merke(
          quelle: quelle,
          id: id,
          titel: t.titel,
          welt: t.welt,
          text: '${t.untertitel} ${_kurz(t.worte, 400)}');
    }
    if (!context.mounted) return false;
    return appSuche.oeffne(context, quelle, id);
  }

  /// Everything the person did, from all stores of the app.
  static Future<List<Signal>> signale() async {
    final out = <Signal>[];
    for (final e in await LeseSpur.alle()) {
      out.add(Signal(
        titel: e.titel,
        welt: e.welt,
        quelle: e.quelle == 'ort' ? '' : e.quelle,
        id: e.quelle == 'ort' ? '' : e.id,
        text: e.worte,
        zeit: e.zeit,
      ));
    }
    for (final k in await LehreProgress.load()) {
      final teile = k.split('#');
      if (teile.length != 2) continue;
      final t = treffer('lehre', '${teile[0]}/${teile[1]}');
      if (t == null) continue;
      out.add(Signal(
        titel: t.titel,
        welt: t.welt,
        quelle: 'lehre',
        id: t.id,
        text: _kurz(t.worte, 300),
        gewicht: 1.5,
      ));
    }
    try {
      for (final s in await BuecherService.instance.zuletzt()) {
        final b = buchMitId(s.id);
        if (b == null) continue;
        out.add(Signal(
          titel: b.titel,
          welt: b.welt,
          quelle: 'buch',
          id: b.id,
          text: '${b.gruppe} ${b.einordnung}',
          zeit: s.zeit,
          gewicht: 1 + s.anteil.clamp(0.0, 1.0),
        ));
      }
      for (final b in await BuecherService.instance.gemerkt()) {
        out.add(Signal(
          titel: b.titel,
          welt: b.welt,
          quelle: 'buch',
          id: b.id,
          text: '${b.gruppe} ${b.einordnung}',
          gewicht: 2,
        ));
      }
    } catch (_) {
      // Books are optional for the profile.
    }
    for (final w in kWelten) {
      try {
        for (final (quelle, t) in await Merkliste.inWelt(w)) {
          out.add(Signal(
            titel: t.titel,
            welt: t.welt,
            quelle: quelle,
            id: t.id,
            text: _kurz(t.worte, 300),
            gewicht: 2,
          ));
        }
      } catch (_) {
        // A broken saved list must not stop the profile.
      }
    }
    return out;
  }

  static Future<WissensProfil> profil([List<Signal>? signale]) async => compute(
      _profilJob,
      _ProfilAuftrag(
          signale ?? await MeinWissen.signale(), await Vorlieben.themen()));

  static Future<List<Empfehlung>> empfehlungen(
      {int anzahl = 12, String? nurWelt}) async {
    final signale = await MeinWissen.signale();
    final p = await profil(signale);
    if (p.leer) return const [];
    return compute(
      _empfehlJob,
      _EmpfehlAuftrag(
        p,
        kandidaten(),
        {for (final s in signale) s.schluessel},
        await Vorlieben.abgelehnt(),
        anzahl,
        nurWelt,
      ),
    );
  }

  /// The same pairs all day long; [seed] mixes anew.
  static Future<List<Verbindung>> verbindungenFuer(
      {int? seed, List<String> bevorzugt = const []}) {
    final heute = DateTime.now();
    return compute(
      _verbindJob,
      _VerbindAuftrag(
        kandidaten(),
        seed ?? heute.year * 10000 + heute.month * 100 + heute.day,
        bevorzugt,
      ),
    );
  }

  /// Up to four next steps: continue a book, the next lesson of a started
  /// teaching, due cards, and something from the quietest world.
  static Future<List<NaechsterSchritt>> naechsteSchritte(WissensProfil profil,
      {int faelligeKarten = 0}) async {
    final out = <NaechsterSchritt>[];
    try {
      for (final s in await BuecherService.instance.zuletzt()) {
        final b = buchMitId(s.id);
        if (b == null || s.anteil >= 0.98) continue;
        out.add(NaechsterSchritt(
          titel: 'Weiterlesen: ${b.titel}',
          text: 'Du bist bei ${s.prozent}. ${b.autor}.',
          welt: b.welt,
          quelle: 'buch',
          id: b.id,
          art: 'weiterlesen',
        ));
        break;
      }
    } catch (_) {
      // No books on this phone.
    }

    final fertig = await LehreProgress.load();
    for (final l in alleLehren) {
      final n = LehreProgress.doneIn(fertig, l.id);
      if (n == 0 || n >= l.lessons.length) continue;
      for (var i = 0; i < l.lessons.length; i++) {
        if (fertig.contains(LehreProgress.keyOf(l.id, i))) continue;
        out.add(NaechsterSchritt(
          titel: 'Nächste Lektion: ${l.lessons[i].title}',
          text: '${l.title}: $n von ${l.lessons.length} geschafft.',
          welt: l.world,
          quelle: 'lehre',
          id: '${l.id}/$i',
          art: 'lektion',
        ));
        break;
      }
      if (out.length >= 2) break;
    }

    if (faelligeKarten > 0) {
      out.add(NaechsterSchritt(
        titel: faelligeKarten == 1
            ? 'Eine Lernkarte wartet'
            : '$faelligeKarten Lernkarten warten',
        text: 'Kurz wiederholen, dann bleibt es im Kopf.',
        welt: '',
        art: 'karten',
      ));
    }

    final leise = profil.leisesteWelt;
    final tipps = profil.leer
        ? const <Empfehlung>[]
        : await empfehlungen(anzahl: 1, nurWelt: leise);
    if (tipps.isNotEmpty) {
      final k = tipps.first.kandidat;
      out.add(NaechsterSchritt(
        titel: k.titel,
        text: 'Ein Schritt in die Welt ${kWeltNamen[leise]}. '
            '${tipps.first.gruende.first}',
        welt: leise,
        quelle: k.quelle,
        id: k.id,
        art: 'neu',
      ));
    } else {
      // First steps: the opening teaching of the quietest world.
      for (final l in alleLehren) {
        if (l.world != leise) continue;
        out.add(NaechsterSchritt(
          titel: l.title,
          text: 'Ein guter Anfang in der Welt ${kWeltNamen[leise]}.',
          welt: leise,
          quelle: 'lehre',
          id: l.id,
          art: 'neu',
        ));
        break;
      }
    }
    return out;
  }

  /// Deletes the trace and the feedback. Saved entries, bookmarks and
  /// lessons stay: they have their own delete buttons.
  static Future<void> allesPersoenlicheLoeschen() async {
    await LeseSpur.loeschen();
    await Vorlieben.loeschen();
  }
}
