// Tells what has been added to the library: books, files, places on the map
// and videos. The app compares its own catalogue with the one it knew before,
// so nothing about the reader goes to a server. New finds always stand in the
// notification list; the switches decide whether the phone shows them too.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/shared/mediathek_screen.dart';
import '../../theme/wb_cinematic_tokens.dart' show WBWorld;
import '../../widgets/wb/wb_world_home.dart';
import '../app_suche/app_suche.dart';
import '../app_suche/app_suche_quellen.dart';
import '../archive_video_service.dart';
import '../push_notification_manager.dart';
import '../push_preferences_service.dart';

/// One thing that can be new.
typedef BestandEintrag = (String id, String titel, String welt);

/// Lists what exists now. Throws when it cannot be loaded.
typedef BestandLaden = Future<List<BestandEintrag>> Function();

const _mehrzahl = {
  'neu_buch': ('Neues Buch', 'neue Bücher'),
  'neu_akte': ('Neue Akte', 'neue Akten'),
  'neu_ort': ('Neuer Ort auf der Karte', 'neue Orte auf der Karte'),
  'neu_video': ('Neues Video', 'neue Videos'),
};

class NeuesImBestand {
  NeuesImBestand({
    Map<String, BestandLaden>? bestand,
    this.melde = _aufDemHandy,
    DateTime Function()? jetzt,
  })  : _bestand = bestand ?? _ganzerBestand,
        _jetzt = jetzt ?? DateTime.now;

  static final NeuesImBestand instance = NeuesImBestand();

  static const vorsilbe = 'neu-';
  static const _kListe = 'neues_im_bestand_liste';
  static const _kOffen = 'neues_im_bestand_offen';
  static const _kGemeldet = 'neues_im_bestand_gemeldet';
  static const _hoechstens = 60;

  final Map<String, BestandLaden> _bestand;
  final Future<void> Function(String titel, String text, Map<String, dynamic>)
      melde;
  final DateTime Function() _jetzt;

  /// Rises whenever the list has changed.
  final ValueNotifier<int> stand = ValueNotifier(0);

  AppLifecycleListener? _hoerer;
  DateTime? _zuletzt;
  Future<void>? _laeuft;

  /// Looks at the start and whenever the app comes back, at most hourly.
  void start() {
    _hoerer ??= AppLifecycleListener(onResume: _vielleicht);
    _vielleicht();
  }

  void _vielleicht() {
    final z = _zuletzt;
    if (z != null && _jetzt().difference(z) < const Duration(hours: 1)) return;
    pruefe();
  }

  Future<void> pruefe() =>
      _laeuft ??= _pruefe().whenComplete(() => _laeuft = null);

  Future<void> _pruefe() async {
    _zuletzt = _jetzt();
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final e in _bestand.entries) {
        await _vergleiche(prefs, e.key, e.value);
      }
      await _melden(prefs);
    } catch (e) {
      debugPrint('Neues im Bestand: $e');
    }
  }

  Future<void> _vergleiche(
      SharedPreferences prefs, String art, BestandLaden laden) async {
    final List<BestandEintrag> alle;
    try {
      alle = await laden();
    } catch (e) {
      // Looked at again next time, nothing is lost.
      debugPrint('Neues im Bestand, $art: $e');
      return;
    }
    if (alle.isEmpty) return;
    final key = 'neues_im_bestand_$art';
    final bekannt = prefs.getStringList(key);
    if (bekannt != null) {
      final alt = bekannt.toSet();
      final neu = [
        for (final e in alle)
          if (!alt.contains(e.$1)) e,
      ];
      if (neu.isNotEmpty) await _schreibe(prefs, art, neu);
    }
    // The first look only learns what already exists.
    await prefs.setStringList(
        key, {...?bekannt, for (final e in alle) e.$1}.toList());
  }

  Future<void> _schreibe(
      SharedPreferences prefs, String art, List<BestandEintrag> neu) async {
    final welten = {for (final e in neu) e.$3};
    final (eins, viele) = _mehrzahl[art]!;
    final namen = neu.take(3).map((e) => e.$2).join(', ');
    final rest = neu.length - 3;
    final zeile = <String, dynamic>{
      'id': '$vorsilbe$art-${_jetzt().microsecondsSinceEpoch}',
      'type': art,
      'title': neu.length == 1 ? eins : '${neu.length} $viele',
      'body': rest > 0 ? '$namen und $rest weitere' : namen,
      'created_at': _jetzt().toUtc().toIso8601String(),
      'is_read': false,
      'data': {
        'type': art,
        if (welten.length == 1) 'world': welten.first,
        'anzahl': neu.length,
        'ids': [for (final e in neu.take(40)) e.$1],
        'titel': [for (final e in neu.take(40)) e.$2],
      },
    };
    await _sichern(prefs, [zeile, ..._liste(prefs)].take(_hoechstens).toList());
    await prefs.setStringList(
        _kOffen, [...?prefs.getStringList(_kOffen), zeile['id'] as String]);
  }

  Future<void> _melden(SharedPreferences prefs) async {
    final ids = prefs.getStringList(_kOffen) ?? const [];
    if (ids.isEmpty) return;
    final wahl = PushPreferencesService.instance;
    await wahl.init();
    final zeilen = [
      for (final z in _liste(prefs))
        if (ids.contains(z['id']) &&
            z['is_read'] != true &&
            wahl.isTypeEnabled('${z['type']}'))
          z,
    ];
    if (zeilen.isNotEmpty && wahl.neuesGesammelt) {
      final heute = _jetzt().toIso8601String().substring(0, 10);
      if (prefs.getString(_kGemeldet) == heute) return;
      await prefs.setString(_kGemeldet, heute);
      if (zeilen.length > 1) {
        await melde(
            'Neu in der Bibliothek',
            [for (final z in zeilen) '${z['title']}: ${z['body']}'].join('\n'),
            {'type': 'neu', 'route': '/notification_center'});
        await prefs.setStringList(_kOffen, const []);
        return;
      }
    }
    for (final z in zeilen) {
      await melde('${z['title']}', '${z['body']}',
          Map<String, dynamic>.from(z['data'] as Map));
    }
    await prefs.setStringList(_kOffen, const []);
  }

  List<Map<String, dynamic>> _liste(SharedPreferences prefs) {
    try {
      return [
        for (final z in jsonDecode(prefs.getString(_kListe) ?? '[]') as List)
          Map<String, dynamic>.from(z as Map),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> _sichern(
      SharedPreferences prefs, List<Map<String, dynamic>> liste) async {
    await prefs.setString(_kListe, jsonEncode(liste));
    stand.value++;
  }

  Future<List<Map<String, dynamic>>> liste() async =>
      _liste(await SharedPreferences.getInstance());

  Future<int> ungelesen() async =>
      (await liste()).where((z) => z['is_read'] != true).length;

  /// Without [id] all of them.
  Future<void> alsGelesen([String? id]) async {
    final prefs = await SharedPreferences.getInstance();
    await _sichern(prefs, [
      for (final z in _liste(prefs))
        id == null || z['id'] == id ? {...z, 'is_read': true} : z,
    ]);
  }

  /// Without [id] all of them.
  Future<void> loesche([String? id]) async {
    final prefs = await SharedPreferences.getInstance();
    await _sichern(prefs, [
      for (final z in _liste(prefs))
        if (id != null && z['id'] != id) z,
    ]);
  }
}

Future<void> _aufDemHandy(
        String titel, String text, Map<String, dynamic> data) =>
    PushNotificationManager.instance.showNeues(titel, text, data);

Future<List<BestandEintrag>> _ausDerSuche(String quelle) async => [
      for (final t in (appSuche.quelle(quelle)! as LokaleQuelle).eintraege)
        (t.id, t.titel, t.welt),
    ];

final Map<String, BestandLaden> _ganzerBestand = {
  'neu_buch': () => _ausDerSuche('buch'),
  'neu_akte': () => _ausDerSuche('akte'),
  'neu_ort': () => _ausDerSuche('ort'),
  'neu_video': _videos,
};

Future<List<BestandEintrag>> _videos() async {
  final rows = await Supabase.instance.client
      .from('archive_videos')
      .select('id,youtube_title,raw_title,worlds,created_at')
      .eq('status', 'confirmed')
      .gte(
          'created_at',
          DateTime.now()
              .toUtc()
              .subtract(const Duration(days: 30))
              .toIso8601String())
      .order('created_at', ascending: false)
      .limit(200);
  return [
    for (final r in rows)
      if (ArchiveVideo.fromJson(Map<String, dynamic>.from(r)) case final v)
        (v.id, v.title, v.worlds.isEmpty ? '' : v.worlds.first),
  ];
}

const _quelleZuArt = {'neu_buch': 'buch', 'neu_akte': 'akte', 'neu_ort': 'ort'};

/// Opens a find, or a list of them if there are several.
Future<bool> oeffneNeues(
    BuildContext context, Map<String, dynamic> data) async {
  final ids = [for (final i in data['ids'] as List? ?? const []) '$i'];
  final titel = [for (final t in data['titel'] as List? ?? const []) '$t'];
  final art = '${data['type']}';
  if (ids.isEmpty || ids.length != titel.length) return false;
  if (ids.length == 1) return _oeffneEins(context, art, ids.first);
  await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => _NeuesListe(art: art, ids: ids, titel: titel)));
  return true;
}

Future<bool> _oeffneEins(BuildContext context, String art, String id) async {
  final quelle = _quelleZuArt[art];
  if (quelle != null) return appSuche.oeffne(context, quelle, id);
  try {
    final r = await Supabase.instance.client
        .from('archive_videos')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (r == null || !context.mounted) return false;
    final video = ArchiveVideo.fromJson(Map<String, dynamic>.from(r));
    await suchSeite(() => ArchivVideoScreen(
        video: video, primary: const Color(0xFFEBBE3A)))(context);
    return true;
  } catch (e) {
    debugPrint('Neues Video öffnen: $e');
    return false;
  }
}

class _NeuesListe extends StatelessWidget {
  const _NeuesListe(
      {required this.art, required this.ids, required this.titel});

  final String art;
  final List<String> ids;
  final List<String> titel;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.neutral,
        title: '${ids.length} ${_mehrzahl[art]?.$2 ?? 'neue Einträge'}',
        children: [
          for (var i = 0; i < ids.length; i++)
            WBLinkRow(
              accent: const Color(0xFFEBBE3A),
              link: WBTodayLink(
                icon: Icons.auto_awesome_rounded,
                label: titel[i],
                sub: 'Ansehen',
                onTap: () async {
                  final bote = ScaffoldMessenger.of(context);
                  if (!await _oeffneEins(context, art, ids[i])) {
                    bote.showSnackBar(const SnackBar(
                        content: Text('Das lässt sich gerade nicht öffnen.')));
                  }
                },
              ),
            ),
        ],
      );
}
