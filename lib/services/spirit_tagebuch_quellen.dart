// The journals that the Spirit tools keep on their own, read for the one
// Spirit diary. Nothing here moves or deletes anything: every tool keeps its
// own list exactly as it was. A list that cannot be read is reported by name
// and does not hide the others.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/energie/lenormand.dart';
import '../data/energie/pilgerweg_wege.dart';
import '../utils/saved_entries.dart';
import 'energie/fruehere_leben_ablage.dart';
import 'energie/geistfuehrer_galerie.dart';
import 'energie/inneres_kind_gespraech.dart';
import 'energie/kaffeesatz.dart';
import 'energie/klartraum_kurs.dart';
import 'energie/kraftort_heute_wahl.dart';
import 'energie/lenormand_legung.dart';
import 'energie/pilgerweg_stand.dart';
import 'energie/sigillen.dart';
import 'energie/zeichen_muster.dart';
import 'storage_service.dart';

/// One entry found in a journal of a tool.
class TagebuchFund {
  const TagebuchFund({
    required this.id,
    required this.wann,
    required this.tool,
    required this.text,
    this.werkzeug,
    this.nurHier = false,
  });

  /// Stable id, unique across all journals.
  final String id;
  final DateTime wann;

  /// Name shown in the diary.
  final String tool;
  final String text;

  /// Title of the Spirit tool that holds the entry.
  final String? werkzeug;

  /// The tool promises to keep the entry on this phone only, so a note to it
  /// must not be uploaded either.
  final bool nurHier;
}

/// All entries and the names of the journals that could not be read.
class TagebuchFunde {
  const TagebuchFunde(this.eintraege, this.fehlend);
  final List<TagebuchFund> eintraege;
  final List<String> fehlend;
}

String _join(Iterable<Object?> parts) => parts
    .map((p) => '${p ?? ''}'.trim())
    .where((p) => p.isNotEmpty)
    .join('\n');

DateTime? _zeit(Object? v) => DateTime.tryParse('${v ?? ''}')?.toLocal();

/// Raw maps of a list in the preferences, also when it is stored as a list of
/// texts.
List<Map<String, dynamic>> _roh(SharedPreferences prefs, String key) =>
    savedEntries(prefs, key, (m) => m);

const _numerologieStimmung = {
  'happy': 'froh',
  'neutral': 'ausgeglichen',
  'sad': 'traurig',
  'excited': 'begeistert',
  'anxious': 'unruhig',
  'peaceful': 'friedlich',
};

// ── Journals ─────────────────────────────────────────────────────────────

Future<List<TagebuchFund>> _numerologie() async {
  final s = StorageService();
  return [
    for (final e in s.getNumerologyJournalEntries())
      if (_zeit(e['timestamp']) case final wann?)
        TagebuchFund(
          id: 'numerologie_${e['id'] ?? e['timestamp']}',
          wann: wann,
          tool: 'Numerologie-Tagebuch',
          text: _join([
            e['content'],
            if (_numerologieStimmung[e['mood']] case final m?) 'Stimmung: $m',
          ]),
          werkzeug: 'Numerologie',
        ),
    for (final e in s.getNumerologyMilestones())
      if (_zeit(e['date']) case final wann?)
        TagebuchFund(
          id: 'meilenstein_${e['id'] ?? e['date']}',
          wann: wann,
          tool: 'Numerologie-Meilenstein',
          text: _join([e['title'], e['description']]),
          werkzeug: 'Numerologie',
        ),
  ];
}

Future<List<TagebuchFund>> _gematria() async {
  final box = StorageService().getBoxSync('gematria_journal');
  return [
    for (final raw in box.values)
      if (raw is Map)
        if (_zeit(raw['timestamp']) case final wann?)
          TagebuchFund(
            id: 'gematria_${raw['id'] ?? raw['timestamp']}',
            wann: wann,
            tool: 'Gematria-Tagebuch',
            // Only what was written; the computed sums are no statement.
            text: _join([
              raw['text'],
              if ('${raw['mood'] ?? ''}'.trim().isNotEmpty)
                'Stimmung: ${raw['mood']}',
            ]),
            werkzeug: 'Gematria',
          ),
  ];
}

Future<List<TagebuchFund>> _lenormand() async => [
      for (final l in await LenormandTagebuch.alle())
        TagebuchFund(
          id: 'lenormand_${l.id}',
          wann: l.am,
          tool: 'Lenormand',
          text: _join([
            l.art.titel,
            if (l.frage.trim().isNotEmpty) 'Frage: ${l.frage}',
            if (l.karten.length <= 9)
              [for (final k in l.karten) lenormandKarte(k).name].join(', '),
            l.notiz,
          ]),
          werkzeug: 'Lenormand-Karten',
        ),
    ];

Future<List<TagebuchFund>> _sigillen() async => [
      for (final s in await SigillenBuch.alle())
        TagebuchFund(
          id: 'sigille_${s.id}',
          wann: s.am,
          tool: 'Sigille',
          text: _join([
            s.wunsch,
            if (s.ergebnis case final e?) e.titel,
            if (s.rueckblick.trim().isNotEmpty) 'Rückblick: ${s.rueckblick}',
          ]),
          werkzeug: 'Sigillen',
        ),
    ];

Future<List<TagebuchFund>> _zeichen() async => [
      for (final z in await zeichenAblage.alle())
        TagebuchFund(
          id: 'zeichen_${z.id}',
          wann: z.am,
          tool: 'Zeichen im Alltag',
          text: _join([
            '${z.art.titel}: ${z.was}',
            if (zeichenStimmungen[z.stimmung] case final s?) 'Stimmung: $s',
            z.notiz,
          ]),
          werkzeug: 'Zeichen im Alltag',
          nurHier: true,
        ),
    ];

String _felder(ReiseNotiz n) => _join(n.felder.values);

Future<List<TagebuchFund>> _geistfuehrer() async => [
      for (final n in await geistfuehrerAblage.alle())
        TagebuchFund(
          id: 'geistfuehrer_${n.id}',
          wann: n.am,
          tool: 'Geistführer',
          text: _felder(n),
          werkzeug: 'Geistführer treffen',
          nurHier: true,
        ),
    ];

Future<List<TagebuchFund>> _fruehereLeben() async => [
      for (final n in await fruehereLebenAblage.alle())
        TagebuchFund(
          id: 'fruehere_leben_${n.id}',
          wann: n.am,
          tool: 'Frühere Leben',
          text: _felder(n),
          werkzeug: 'Frühere Leben',
          nurHier: true,
        ),
    ];

Future<List<TagebuchFund>> _kaffeesatz() async => [
      for (final t in await TassenBuch.alle())
        TagebuchFund(
          id: 'tasse_${t.id}',
          wann: t.am,
          tool: 'Kaffeesatz und Wachs',
          text: _join([
            t.art.titel,
            if (t.frage.trim().isNotEmpty) 'Frage: ${t.frage}',
            if (t.marken.isNotEmpty)
              'Zeichen: ${[for (final m in t.marken) m.form.name].join(', ')}',
          ]),
          werkzeug: 'Kaffeesatz und Wachs lesen',
        ),
    ];

Future<List<TagebuchFund>> _kraftort() async => [
      for (final b in await KraftortSpeicher.besuche())
        TagebuchFund(
          id: 'kraftort_${b.zeit.toIso8601String()}',
          wann: b.zeit.toLocal(),
          tool: 'Kraftort',
          text: _join(['Besucht: ${b.name}', b.notiz]),
          werkzeug: 'Kraftort in deiner Nähe',
        ),
    ];

Future<List<TagebuchFund>> _pilgerweg() async {
  final stand = await PilgerStand.laden();
  final namen = {for (final w in pilgerWege) w.id: w.name};
  final out = <TagebuchFund>[];
  stand.wege.forEach((weg, eintraege) {
    // One entry per day and way: walks of one day belong together.
    final proTag = <String, (DateTime, double)>{};
    for (final e in eintraege) {
      final z = e.zeit.toLocal();
      final key = '${z.year}-${z.month}-${z.day}';
      final alt = proTag[key];
      if (alt == null) {
        proTag[key] = (z, e.meter);
      } else {
        proTag[key] = (z.isAfter(alt.$1) ? z : alt.$1, alt.$2 + e.meter);
      }
    }
    proTag.forEach((key, wert) {
      out.add(TagebuchFund(
        id: 'pilger_${weg}_$key',
        wann: wert.$1,
        tool: 'Pilgerweg',
        text: '${namen[weg] ?? weg}: ${pilgerStrecke(wert.$2 / 1000)} gegangen',
        werkzeug: 'Pilgerwege von zu Hause',
      ));
    });
  });
  return out;
}

Future<List<TagebuchFund>> _inneresKind() async => [
      for (final g in await gespraecheAblage.alle())
        if (g.antworten.any((a) => a.antwort.trim().isNotEmpty))
          TagebuchFund(
            id: 'kind_gespraech_${g.id}',
            wann: g.am,
            tool: 'Inneres Kind',
            text: _join([
              for (final a in g.antworten)
                if (a.antwort.trim().isNotEmpty) '${a.frage}\n${a.antwort}',
            ]),
            werkzeug: 'Inneres Kind und Schatten',
            nurHier: true,
          ),
      for (final b in await briefeAblage.alle())
        TagebuchFund(
          id: 'kind_brief_${b.id}',
          wann: b.am,
          tool: 'Brief an dein inneres Kind',
          text: _join([b.text, b.antwort]),
          werkzeug: 'Inneres Kind und Schatten',
          nurHier: true,
        ),
    ];

Future<List<TagebuchFund>> _klartraum() async => [
      for (final n in await klartraumAblage.alle())
        if (DateTime.tryParse(n.tag) case final tag?)
          TagebuchFund(
            id: 'klartraum_${n.tag}',
            wann: DateTime(tag.year, tag.month, tag.day, 7),
            tool: 'Klartraum-Morgen',
            text: n.klar
                ? 'Klar geträumt'
                : n.erinnert
                    ? 'Traum erinnert'
                    : 'Kein Traum erinnert',
            werkzeug: 'Klartraum-Schule',
            nurHier: true,
          ),
    ];

Future<List<TagebuchFund>> _sprachAffirmationen() async {
  final prefs = await SharedPreferences.getInstance();
  return [
    for (final a in _roh(prefs, 'voice_affirmations_v1'))
      if (_zeit(a['createdAt']) case final wann?)
        TagebuchFund(
          id: 'stimme_${a['id'] ?? a['createdAt']}',
          wann: wann,
          tool: 'Sprach-Affirmation',
          text: _join(['Aufgenommen: ${a['title'] ?? ''}']),
          werkzeug: 'Voice-Affirmation',
        ),
  ];
}

/// Name for the user and how to read it.
const Map<String, Future<List<TagebuchFund>> Function()> tagebuchQuellen = {
  'Numerologie-Tagebuch': _numerologie,
  'Gematria-Tagebuch': _gematria,
  'Lenormand': _lenormand,
  'Sigillen': _sigillen,
  'Zeichen im Alltag': _zeichen,
  'Geistführer': _geistfuehrer,
  'Frühere Leben': _fruehereLeben,
  'Kaffeesatz und Wachs': _kaffeesatz,
  'Kraftort': _kraftort,
  'Pilgerweg': _pilgerweg,
  'Inneres Kind': _inneresKind,
  'Klartraum-Schule': _klartraum,
  'Sprach-Affirmationen': _sprachAffirmationen,
};

/// Reads every journal of [tagebuchQuellen]. One that fails is named in
/// [TagebuchFunde.fehlend]; the others are still read.
Future<TagebuchFunde> weitereTagebuecher() async {
  final eintraege = <TagebuchFund>[];
  final fehlend = <String>[];
  for (final q in tagebuchQuellen.entries) {
    try {
      eintraege.addAll(await q.value());
    } catch (e) {
      debugPrint('Tagebuch ${q.key}: $e');
      fehlend.add(q.key);
    }
  }
  return TagebuchFunde(eintraege, fehlend);
}
