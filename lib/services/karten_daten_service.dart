// Places from the database next to the built-in ones: approved suggestions
// of users, and the video an admin chose for a place. Users write their own
// suggestions straight into Supabase; RLS lets them add rows with status
// 'offen' only. Approving and choosing videos goes through the worker.

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/karten_modell.dart';

/// A suggested place as the admin sees it.
class KartenVorschlag {
  const KartenVorschlag({
    required this.id,
    required this.welt,
    required this.name,
    required this.beschreibung,
    required this.quelle,
    required this.kategorie,
    required this.lat,
    required this.lng,
    required this.status,
    this.grund,
  });

  factory KartenVorschlag.ausJson(Map<String, dynamic> j) => KartenVorschlag(
        id: '${j['id']}',
        welt: '${j['welt']}',
        name: '${j['name']}',
        beschreibung: '${j['beschreibung']}',
        quelle: '${j['quelle']}',
        kategorie: '${j['kategorie'] ?? ''}',
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        status: '${j['status']}',
        grund: j['grund'] as String?,
      );

  final String id;
  final String welt;
  final String name;
  final String beschreibung;
  final String quelle;
  final String kategorie;
  final double lat;
  final double lng;
  final String status;
  final String? grund;

  /// As a place of the map. The text comes from a user, so it is marked.
  KartenOrt alsOrt() => KartenOrt(
        name: name,
        badge: 'Vorschlag',
        founded: 'Von der Gemeinschaft vorgeschlagen und geprüft',
        description: beschreibung,
        category: kategorie,
        land: '',
        lat: lat,
        lng: lng,
        quellen: ['Quelle des Vorschlags | $quelle'],
      );
}

/// A video an admin chose for a place.
class KartenVideoWahl {
  const KartenVideoWahl(this.ort, this.videoId, this.video);
  final String ort;
  final String videoId;
  final KartenVideo video;
}

/// Checks the fields of a new suggestion. Null when everything is fine,
/// otherwise a sentence that says what is missing.
String? kartenVorschlagFehler({
  required String name,
  required String beschreibung,
  required String quelle,
  required double? lat,
  required double? lng,
}) {
  if (name.trim().length < 3) return 'Bitte gib dem Ort einen Namen.';
  if (name.trim().length > 120) return 'Der Name ist zu lang.';
  if (beschreibung.trim().length < 40) {
    return 'Bitte beschreibe in ein paar Sätzen, was dort war oder ist '
        '(mindestens 40 Zeichen).';
  }
  if (beschreibung.trim().length > 3000) return 'Die Beschreibung ist zu lang.';
  final q = Uri.tryParse(quelle.trim());
  if (q == null || q.scheme != 'https' || q.host.isEmpty) {
    return 'Bitte nenne eine Quelle als Link, der mit https:// beginnt.';
  }
  if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) {
    return 'Bitte wähle den Ort auf der Karte (lange drücken) oder gib die '
        'Koordinaten an.';
  }
  return null;
}

class KartenDatenService {
  KartenDatenService._();
  static final KartenDatenService instance = KartenDatenService._();

  final Map<String, List<KartenOrt>> _orte = {};
  final Map<String, Map<String, KartenVideoWahl>> _videos = {};

  SupabaseClient? get _db {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Approved suggestions of a world. Empty without network.
  Future<List<KartenOrt>> freigegebeneOrte(String welt,
      {bool neu = false}) async {
    if (!neu && _orte.containsKey(welt)) return _orte[welt]!;
    final db = _db;
    if (db == null) return const [];
    try {
      final rows = await db
          .from('karten_vorschlaege')
          .select('id,welt,name,beschreibung,quelle,kategorie,lat,lng,status')
          .eq('welt', welt)
          .eq('status', 'freigegeben')
          .limit(300);
      final liste = [
        for (final r in rows) KartenVorschlag.ausJson(r).alsOrt(),
      ];
      return _orte[welt] = liste;
    } catch (e) {
      if (kDebugMode) debugPrint('Karten: Vorschläge nicht geladen: $e');
      return const [];
    }
  }

  /// Videos the admin chose instead of the built-in ones, by place name.
  Future<Map<String, KartenVideoWahl>> videoWahl(String welt,
      {bool neu = false}) async {
    if (!neu && _videos.containsKey(welt)) return _videos[welt]!;
    final db = _db;
    if (db == null) return const {};
    try {
      final rows = await db
          .from('karten_video_wahl')
          .select('ort,video_id,titel,kanal')
          .eq('welt', welt);
      final karte = <String, KartenVideoWahl>{
        for (final r in rows)
          '${r['ort']}': KartenVideoWahl(
            '${r['ort']}',
            '${r['video_id']}',
            KartenVideo('${r['titel']}', '${r['kanal']}'),
          ),
      };
      return _videos[welt] = karte;
    } catch (e) {
      if (kDebugMode) debugPrint('Karten: Videowahl nicht geladen: $e');
      return const {};
    }
  }

  /// Sends a suggestion. Returns null on success or a readable error.
  Future<String?> vorschlagen({
    required String welt,
    required String name,
    required String beschreibung,
    required String quelle,
    required String kategorie,
    required double? lat,
    required double? lng,
  }) async {
    final fehler = kartenVorschlagFehler(
        name: name,
        beschreibung: beschreibung,
        quelle: quelle,
        lat: lat,
        lng: lng);
    if (fehler != null) return fehler;
    final db = _db;
    if (db == null || db.auth.currentUser == null) {
      return 'Zum Vorschlagen musst du angemeldet sein.';
    }
    try {
      await db.from('karten_vorschlaege').insert({
        'welt': welt,
        'name': name.trim(),
        'beschreibung': beschreibung.trim(),
        'quelle': quelle.trim(),
        'kategorie': kategorie.isEmpty ? null : kategorie,
        'lat': lat,
        'lng': lng,
      });
      return null;
    } on PostgrestException catch (e) {
      if (e.message.contains('fünf Vorschläge')) {
        return 'Heute sind schon fünf Vorschläge von dir eingegangen. '
            'Morgen geht es weiter.';
      }
      if (e.message.contains('für dich gesperrt')) return e.message;
      return 'Der Vorschlag konnte nicht gespeichert werden. '
          'Bitte versuche es später noch einmal.';
    } catch (_) {
      return 'Keine Verbindung. Bitte versuche es später noch einmal.';
    }
  }
}

/// Reads the 11-character YouTube id from a link or a bare id. Null when it
/// is not a YouTube video.
String? kartenVideoId(String eingabe) {
  final t = eingabe.trim();
  final nurId = RegExp(r'^[A-Za-z0-9_-]{11}$');
  if (nurId.hasMatch(t)) return t;
  final uri = Uri.tryParse(t);
  if (uri == null || !uri.hasScheme) return null;
  final host = uri.host.replaceFirst('www.', '').replaceFirst('m.', '');
  String? id;
  if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
    id = uri.pathSegments.first;
  } else if (host == 'youtube.com' || host == 'youtube-nocookie.com') {
    id = uri.queryParameters['v'];
    if (id == null &&
        uri.pathSegments.length >= 2 &&
        ['embed', 'shorts', 'live'].contains(uri.pathSegments.first)) {
      id = uri.pathSegments[1];
    }
  }
  return id != null && nurId.hasMatch(id) ? id : null;
}
