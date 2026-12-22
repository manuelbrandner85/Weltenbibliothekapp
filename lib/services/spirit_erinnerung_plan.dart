// Which Spirit reminders the user wants, one by one, and when they ring.
// The dates are worked out here from data the app already has (moon,
// transits, Guter Tag, biorhythm, sigils, bind rune, mantra, pilgrim way);
// the ringing itself goes through [SpiritErinnerungen]. New moon stays with
// the reminder of the new moon wishes ([NeumondErinnerung]), so it never
// rings twice.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/spirit_practice.dart' show dayKey, daysBetween;
import 'energie/pilgerweg_stand.dart';
import 'energie/sigillen.dart';
import 'guter_tag.dart';
import 'neumond_wuensche.dart';
import 'personal_transits.dart';
import 'push_notification_manager.dart';
import 'spirit_erinnerungen.dart';
import 'storage_service.dart';

/// The kinds of reminders, each on its own switch.
enum ErinnerungsArt {
  neumond('Neumond', 'Am Abend jedes Neumonds, gut für neue Wünsche.'),
  vollmond('Vollmond', 'Am Abend jedes Vollmonds, gut für einen Rückblick.'),
  transit('Starker Transit',
      'Am Tag, an dem dein stärkster Transit am genauesten steht.'),
  guterTag('Guter Tag für dein Vorhaben',
      'Am Morgen des Tages, der nach alten Regeln am besten passt.'),
  biorhythmus('Biorhythmus-Wechseltage',
      'Morgens an Tagen, an denen eine Kurve die Mitte kreuzt.'),
  sigillen('Ende der Sigillen-Ruhezeit',
      'Wenn eine Sigille lange genug geruht hat.'),
  binderune('7 Tage Binderune', 'Am siebten Tag deiner Binderune.'),
  mantra('21 Tage Mantra', 'Jeden Morgen, solange deine 21 Tage laufen.'),
  pilgerweg('Pilgerweg', 'Jeden Tag zur gewählten Zeit, solange du gehst.'),
  morgen('Morgenroutine', 'Jeden Morgen zur gewählten Zeit.'),
  abend('Abendroutine', 'Jeden Abend zur gewählten Zeit.');

  const ErinnerungsArt(this.titel, this.wann);
  final String titel;

  /// When it rings, in one sentence.
  final String wann;

  /// Title of the Spirit tool a tap on the reminder opens.
  String get werkzeug => switch (this) {
        neumond => 'Neumond-Wünsche',
        vollmond => 'Mondkalender',
        transit => 'Planeten & Transite',
        guterTag => 'Guter Tag',
        biorhythmus => 'Biorhythmus',
        sigillen => 'Sigillen',
        binderune => 'Binderune',
        mantra => 'Mantra-Praxis',
        pilgerweg => 'Pilgerwege von zu Hause',
        morgen || abend => 'Deine Praxis',
      };

  /// Kinds that ring at a time the user chooses.
  bool get mitUhrzeit => this == morgen || this == abend || this == pilgerweg;

  /// Minutes after midnight if nothing was chosen.
  int get vorgabeMinuten => switch (this) {
        morgen => 7 * 60,
        abend => 21 * 60,
        pilgerweg => 17 * 60,
        _ => 9 * 60,
      };
}

/// Key under which the mantra journey keeps its first day as "2026-12-07"
/// (the same as MantraSerie.startSchluessel in mantra_serie.dart, written
/// out here so the two files do not import each other).
const mantra21Schluessel = 'mantra_serie_start_v1';

/// Key of the bind rune worn for a week (see BindRuneScreen).
const binderuneWocheSchluessel = 'bind_rune_week_v1';

/// One moment with its text.
class ErinnerungsTermin {
  const ErinnerungsTermin(this.wann, this.titel, this.text);
  final DateTime wann;
  final String titel;
  final String text;
}

/// Pure date logic, without storage, so it can be tested.
class ErinnerungsTermine {
  const ErinnerungsTermine._();

  static const zyklen = {'Körper': 23, 'Gefühl': 28, 'Geist': 33};

  /// Days in the next [tage] days, from tomorrow on, at which one of the
  /// three biorhythm curves crosses the middle line, with the curves.
  static List<(DateTime, List<String>)> biorhythmusWechsel(
      DateTime geburt, DateTime jetzt,
      {int tage = 30}) {
    final out = <(DateTime, List<String>)>[];
    for (var i = 1; i <= tage; i++) {
      final tag = DateTime(jetzt.year, jetzt.month, jetzt.day + i);
      final n = daysBetween(geburt, tag);
      if (n < 1) continue;
      final welche = [
        for (final e in zyklen.entries)
          if (_kreuzt(n, e.value)) e.key,
      ];
      if (welche.isNotEmpty) out.add((tag, welche));
    }
    return out;
  }

  /// The curve sin(2πn/T) changes sides between day n-1 and day n, or
  /// lies exactly on the line on day n.
  static bool _kreuzt(int n, int t) {
    if ((2 * n) % t == 0) return true;
    // Half periods since birth: a change of the count is a crossing.
    return (2 * n) ~/ t != (2 * (n - 1)) ~/ t && (2 * (n - 1)) % t != 0;
  }

  /// [tage] days at [minuten] after midnight, the first still to come.
  static List<DateTime> taeglich(int minuten, DateTime jetzt,
          {int tage = 14}) =>
      [
        for (var i = 0; i <= tage; i++)
          if (DateTime(jetzt.year, jetzt.month, jetzt.day + i, minuten ~/ 60,
                  minuten % 60)
              case final w when w.isAfter(jetzt))
            w,
      ].take(tage).toList();

  /// Day 7 of a bind rune that was first worn on [start], at 19 o'clock.
  static DateTime binderuneTag7(DateTime start) =>
      DateTime(start.year, start.month, start.day + 6, 19);

  /// Mornings of the 21 days from [start] on that are still to come, at
  /// most [hoechstens].
  static List<DateTime> mantraTage(DateTime start, DateTime jetzt,
          {int minuten = 8 * 60, int hoechstens = 14}) =>
      [
        for (var i = 0; i < 21; i++)
          if (DateTime(start.year, start.month, start.day + i, minuten ~/ 60,
                  minuten % 60)
              case final w when w.isAfter(jetzt))
            w,
      ].take(hoechstens).toList();

  /// A day at [stunde]; if that is over, null.
  static DateTime? amTag(DateTime tag, int stunde, DateTime jetzt) {
    final w = DateTime(tag.year, tag.month, tag.day, stunde);
    return w.isAfter(jetzt) ? w : null;
  }
}

/// What the user chose, and planning it.
class SpiritErinnerungPlan {
  const SpiritErinnerungPlan._();

  static const _kWahl = 'spirit_erinnerung_wahl_v1';
  static const _kZeiten = 'spirit_erinnerung_zeiten_v1';
  static const _kVorhaben = 'spirit_erinnerung_vorhaben_v1';

  static Future<Set<ErinnerungsArt>> gewaehlt() async {
    final p = await SharedPreferences.getInstance();
    final namen = p.getStringList(_kWahl) ?? const [];
    final out = {
      for (final a in ErinnerungsArt.values)
        if (namen.contains(a.name)) a,
    };
    // New moon lives with the new moon wishes.
    if (await NeumondErinnerung.an()) {
      out.add(ErinnerungsArt.neumond);
    } else {
      out.remove(ErinnerungsArt.neumond);
    }
    return out;
  }

  static Future<Map<ErinnerungsArt, int>> zeiten() async {
    final roh = (await SharedPreferences.getInstance()).getString(_kZeiten);
    final out = {
      for (final a in ErinnerungsArt.values)
        if (a.mitUhrzeit) a: a.vorgabeMinuten,
    };
    if (roh == null) return out;
    try {
      final m = jsonDecode(roh) as Map<String, dynamic>;
      for (final a in out.keys.toList()) {
        final v = m[a.name];
        if (v is int && v >= 0 && v < 24 * 60) out[a] = v;
      }
    } catch (_) {
      // Damaged: the usual times.
    }
    return out;
  }

  static Future<String> vorhabenName() async =>
      (await SharedPreferences.getInstance()).getString(_kVorhaben) ??
      vorhaben.first.name;

  static Future<void> setzeZeit(ErinnerungsArt a, int minuten) async {
    final z = await zeiten();
    z[a] = minuten;
    await (await SharedPreferences.getInstance()).setString(
        _kZeiten, jsonEncode({for (final e in z.entries) e.key.name: e.value}));
  }

  static Future<void> setzeVorhaben(String name) async =>
      (await SharedPreferences.getInstance()).setString(_kVorhaben, name);

  /// Switches one kind on or off and plans it. Throws
  /// [SpiritErinnerungFehler] with a message if it cannot ring.
  static Future<void> setze(ErinnerungsArt a, bool an) async {
    if (a == ErinnerungsArt.neumond) {
      final ok = await NeumondErinnerung.setze(an);
      if (an && !ok) {
        throw const SpiritErinnerungFehler(
            'Die Neumond-Erinnerung braucht erlaubte Mitteilungen. Erlaube '
            'sie in den Einstellungen der App und des Telefons.');
      }
      // Full moon depends on it: with open wishes it rings there already.
      if ((await gewaehlt()).contains(ErinnerungsArt.vollmond)) {
        try {
          await _plane(ErinnerungsArt.vollmond, DateTime.now());
        } on SpiritErinnerungFehler {
          // Planned again when the page opens.
        }
      }
      return;
    }
    final p = await SharedPreferences.getInstance();
    final namen = {...p.getStringList(_kWahl) ?? const <String>[]};
    an ? namen.add(a.name) : namen.remove(a.name);
    await p.setStringList(_kWahl, namen.toList()..sort());
    if (!an) {
      await SpiritErinnerungen.absagenAlle('${a.name}_');
      return;
    }
    try {
      await _plane(a, DateTime.now());
    } on SpiritErinnerungFehler {
      // Not possible: switched off again, so the switch tells the truth.
      namen.remove(a.name);
      await p.setStringList(_kWahl, namen.toList()..sort());
      await SpiritErinnerungen.absagenAlle('${a.name}_');
      rethrow;
    }
  }

  /// Plans everything chosen anew (the next weeks). Called when the page of
  /// the reminders opens. Asks for nothing: without permission it returns
  /// the message instead of planning.
  static Future<String?> planeAlle() async {
    final gew = await gewaehlt();
    final ohneMond = gew.where((a) => a != ErinnerungsArt.neumond).toList();
    if (ohneMond.isEmpty) return null;
    if (!await PushNotificationManager.instance.mayNotify()) {
      return 'Dieses Gerät erlaubt der App gerade keine Mitteilungen. Deine '
          'Auswahl bleibt, sie klingelt, sobald du es erlaubst.';
    }
    final now = DateTime.now();
    for (final a in ohneMond) {
      try {
        await _plane(a, now);
      } on SpiritErinnerungFehler catch (e) {
        return e.meldung;
      }
    }
    return null;
  }

  /// Plans [a] anew if the user chose it, e.g. after a bind rune was put on
  /// or a sigil was laid to rest. Never throws.
  static Future<void> neuPlanen(ErinnerungsArt a) async {
    try {
      if (!(await gewaehlt()).contains(a)) return;
      if (!await PushNotificationManager.instance.mayNotify()) return;
      await _plane(a, DateTime.now());
    } catch (_) {
      // Planned again when the page of the reminders opens.
    }
  }

  /// Why a kind cannot be chosen right now, null if it can.
  static Future<String?> gesperrt(ErinnerungsArt a) async {
    switch (a) {
      case ErinnerungsArt.transit:
      case ErinnerungsArt.biorhythmus:
        final profil =
            (await StorageService().loadEnergieProfile())?.forCalculation;
        return profil == null
            ? 'Dafür braucht die App dein Geburtsdatum. Trag es in deinem '
                'Spirit-Profil ein.'
            : null;
      default:
        return null;
    }
  }

  /// The moments of one kind, the next first. Empty if there is nothing to
  /// remind of (e.g. no sigil resting).
  static Future<List<ErinnerungsTermin>> termine(
      ErinnerungsArt a, DateTime jetzt) async {
    final zeiten = await SpiritErinnerungPlan.zeiten();
    switch (a) {
      case ErinnerungsArt.neumond:
        return [
          for (final t in NeumondErinnerung.termine(0, jetzt))
            ErinnerungsTermin(t, 'Heute ist Neumond',
                'Ein guter Abend, um deine Wünsche aufzuschreiben.'),
        ];
      case ErinnerungsArt.vollmond:
        // With open wishes the new moon reminder rings at full moon already.
        final mitWuenschen = await NeumondErinnerung.an() &&
            (await NeumondWuensche.alle()).any((w) => w.stand.laeuft);
        if (mitWuenschen) return const [];
        return [
          for (final t in NeumondErinnerung.termine(180, jetzt))
            ErinnerungsTermin(t, 'Heute ist Vollmond',
                'Ein guter Abend, um zurückzuschauen und loszulassen.'),
        ];
      case ErinnerungsArt.transit:
        final profil = await StorageService().loadEnergieProfile();
        final liste = transitsForProfile(profil, jetzt);
        if (liste == null) return const [];
        final out = <ErinnerungsTermin>[];
        for (final t in liste) {
          final w = ErinnerungsTermine.amTag(t.strongest, 9, jetzt);
          if (w == null) continue;
          out.add(ErinnerungsTermin(
              w,
              'Heute steht dein Transit genau',
              // Notifications show on the lock screen: nothing personal.
              'Schau in deine Transite, was heute für dich gilt.'));
        }
        return out..sort((x, y) => x.wann.compareTo(y.wann));
      case ErinnerungsArt.guterTag:
        final name = await vorhabenName();
        final v = vorhaben.firstWhere((x) => x.name == name,
            orElse: () => vorhaben.first);
        final morgen = DateTime(jetzt.year, jetzt.month, jetzt.day + 1);
        final best = guteTage(v, morgen, anzahl: 1);
        return [
          for (final g in best)
            if (ErinnerungsTermine.amTag(g.tag, 8, jetzt) case final w?)
              ErinnerungsTermin(w, 'Ein guter Tag für dein Vorhaben',
                  'Heute passt dein Vorhaben nach alten Regeln besonders gut.'),
        ];
      case ErinnerungsArt.biorhythmus:
        final profil =
            (await StorageService().loadEnergieProfile())?.forCalculation;
        if (profil == null) return const [];
        return [
          for (final (tag, _)
              in ErinnerungsTermine.biorhythmusWechsel(profil.birthDate, jetzt))
            ErinnerungsTermin(
                DateTime(tag.year, tag.month, tag.day, 8),
                'Biorhythmus: ein Wechseltag',
                'Heute kreuzt eine deiner Kurven die Mitte. '
                    'Nimm dir nichts zu Großes vor.'),
        ].take(8).toList();
      case ErinnerungsArt.sigillen:
        return [
          for (final s in await SigillenBuch.alle())
            if (s.ruhtBis != null && s.ergebnis == null)
              if (_sigillenZeit(s.ruhtBis!) case final w when w.isAfter(jetzt))
                ErinnerungsTermin(w, 'Deine Sigille hat genug geruht',
                    'Schau nach, was aus deinem Wunsch geworden ist.'),
        ];
      case ErinnerungsArt.binderune:
        final roh = (await SharedPreferences.getInstance())
            .getString(binderuneWocheSchluessel);
        if (roh == null) return const [];
        try {
          final m = jsonDecode(roh) as Map<String, dynamic>;
          final start = DateTime.parse(m['start'] as String);
          final w = ErinnerungsTermine.binderuneTag7(start);
          if (!w.isAfter(jetzt)) return const [];
          return [
            ErinnerungsTermin(w, 'Tag 7 deiner Binderune',
                'Deine Woche ist um. Schau zurück, was sich bewegt hat.'),
          ];
        } catch (_) {
          return const [];
        }
      case ErinnerungsArt.mantra:
        final roh = (await SharedPreferences.getInstance())
            .getString(mantra21Schluessel);
        final start = roh == null ? null : DateTime.tryParse(roh)?.toLocal();
        if (start == null) return const [];
        return [
          for (final w in ErinnerungsTermine.mantraTage(start, jetzt))
            ErinnerungsTermin(
                w,
                'Dein Mantra, Tag ${daysBetween(start, w) + 1} von 21',
                'Ein paar Minuten für dein Mantra.'),
        ];
      case ErinnerungsArt.pilgerweg:
        final stand = await PilgerStand.laden();
        if (stand.aktiv == null) return const [];
        return [
          for (final w in ErinnerungsTermine.taeglich(zeiten[a]!, jetzt))
            ErinnerungsTermin(w, 'Dein Pilgerweg wartet',
                'Ein Spaziergang heute bringt dich eine Station weiter.'),
        ];
      case ErinnerungsArt.morgen:
        return [
          for (final w in ErinnerungsTermine.taeglich(zeiten[a]!, jetzt))
            ErinnerungsTermin(w, 'Deine Morgenroutine',
                'Ein paar ruhige Minuten für dich, bevor der Tag beginnt.'),
        ];
      case ErinnerungsArt.abend:
        return [
          for (final w in ErinnerungsTermine.taeglich(zeiten[a]!, jetzt))
            ErinnerungsTermin(w, 'Deine Abendroutine',
                'Schau auf deinen Tag zurück und lass ihn los.'),
        ];
    }
  }

  /// A rest that ends at midnight rings at ten in the morning.
  static DateTime _sigillenZeit(DateTime bis) =>
      bis.hour == 0 && bis.minute == 0
          ? DateTime(bis.year, bis.month, bis.day, 10)
          : bis;

  static Future<void> _plane(ErinnerungsArt a, DateTime jetzt) async {
    await SpiritErinnerungen.absagenAlle('${a.name}_');
    for (final (i, t) in (await termine(a, jetzt)).indexed) {
      await SpiritErinnerungen.planen(
        id: '${a.name}_${dayKey(t.wann)}_$i',
        titel: t.titel,
        text: t.text,
        wann: t.wann,
        werkzeug: a.werkzeug,
      );
    }
  }
}
