// Podcast per world. Users read released episodes straight from Supabase
// (RLS: status 'freigegeben'); the admin side talks to the worker
// (/api/admin/podcast). Audio files are MP3 release assets in the public repo.

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';
import 'admin_api_client.dart';

class PodcastLine {
  final String speaker;

  /// Raw text; English terms are marked «like this» for the voice.
  final String text;

  /// Mood of the line (see [podcastMoods]); the voice speaks it that way.
  final String mood;
  const PodcastLine(this.speaker, this.text, [this.mood = 'neutral']);

  /// Text as listeners read it, without the «» marks.
  String get readable => text.replaceAll(RegExp('[«»]'), '');

  Map<String, dynamic> toJson() =>
      {'sprecher': speaker, 'text': text, 'gefuehl': mood};

  static List<PodcastLine> listFrom(dynamic raw) => raw is List
      ? raw
          .whereType<Map>()
          .map((m) => PodcastLine(
              m['sprecher']?.toString() ?? '',
              m['text']?.toString() ?? '',
              m['gefuehl']?.toString() ?? 'neutral'))
          .where((l) => l.speaker.isNotEmpty && l.text.isNotEmpty)
          .toList()
      : const <PodcastLine>[];
}

/// Moods a script line can have, with their German names.
const podcastMoods = {
  'neutral': 'neutral',
  'freudig': 'freudig',
  'lachend': 'lachend',
  'schmunzelnd': 'schmunzelnd',
  'ernst': 'ernst',
  'nachdenklich': 'nachdenklich',
  'ueberrascht': 'überrascht',
  'ruhig': 'ruhig',
};

class PodcastSource {
  final String kind; // 'link' | 'text'
  final String value;
  final String title;
  const PodcastSource(this.kind, this.value, this.title);

  bool get isLink => kind == 'link';
  Map<String, dynamic> toJson() => {'art': kind, 'wert': value, 'titel': title};

  static List<PodcastSource> listFrom(dynamic raw) => raw is List
      ? raw
          .whereType<Map>()
          .map((m) => PodcastSource(m['art']?.toString() ?? 'link',
              m['wert']?.toString() ?? '', m['titel']?.toString() ?? ''))
          .where((s) => s.value.isNotEmpty)
          .toList()
      : const <PodcastSource>[];
}

class PodcastEpisode {
  final String id;
  final String world;
  final String topic;
  final int episodeNo;
  final String title;
  final String summary;
  final String format;
  final int minutes;
  final String tone;
  final List<String> speakers;
  final List<PodcastSource> sources;
  final List<PodcastLine> script;
  final String status;
  final String? audioUrl;
  final String? probeUrl;

  /// Confirmed cover picture (users see only this one).
  final String? coverUrl;

  /// Picture the AI suggested, waiting for the admin's OK.
  final String? coverCandidate;
  final int? durationSec;
  final int? sizeBytes;
  final String? error;
  final DateTime? releasedAt;
  final DateTime? updatedAt;

  const PodcastEpisode({
    required this.id,
    required this.world,
    required this.topic,
    required this.episodeNo,
    required this.title,
    required this.summary,
    required this.format,
    required this.minutes,
    required this.tone,
    required this.speakers,
    required this.sources,
    required this.script,
    required this.status,
    this.audioUrl,
    this.probeUrl,
    this.coverUrl,
    this.coverCandidate,
    this.durationSec,
    this.sizeBytes,
    this.error,
    this.releasedAt,
    this.updatedAt,
  });

  String get displayTitle => title.isNotEmpty ? title : topic;

  factory PodcastEpisode.fromJson(Map<String, dynamic> j) {
    final sp = j['speakers'];
    return PodcastEpisode(
      id: j['id']?.toString() ?? '',
      world: j['world']?.toString() ?? '',
      topic: j['topic']?.toString() ?? '',
      episodeNo: (j['episode_no'] as num?)?.toInt() ?? 1,
      title: j['title']?.toString() ?? '',
      summary: j['summary']?.toString() ?? '',
      format: j['format']?.toString() ?? 'gespraech',
      minutes: (j['minutes'] as num?)?.toInt() ?? 10,
      tone: j['tone']?.toString() ?? '',
      speakers: sp is List ? sp.map((e) => e.toString()).toList() : const [],
      sources: PodcastSource.listFrom(j['sources']),
      script: PodcastLine.listFrom(j['script']),
      status: j['status']?.toString() ?? 'freigegeben',
      audioUrl: j['audio_url']?.toString(),
      probeUrl: j['probe_url']?.toString(),
      coverUrl: j['cover_url']?.toString(),
      coverCandidate: j['cover_candidate']?.toString(),
      durationSec: (j['duration_sec'] as num?)?.toInt(),
      sizeBytes: (j['size_bytes'] as num?)?.toInt(),
      error: j['error']?.toString(),
      releasedAt: DateTime.tryParse(j['released_at']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? ''),
    );
  }
}

/// Result of creating an episode (plain class, no record types for dart2js).
class PodcastCreateResult {
  final PodcastEpisode episode;
  final String? warning;
  const PodcastCreateResult(this.episode, this.warning);
}

/// "12 Min." or "1 Std. 5 Min."; empty when unknown.
String podcastLength(int? seconds) {
  if (seconds == null || seconds <= 0) return '';
  final m = (seconds / 60).round();
  if (m < 60) return '${m < 1 ? 1 : m} Min.';
  return '${m ~/ 60} Std. ${m % 60} Min.';
}

const podcastFormatNames = {
  'gespraech': 'Zwiegespräch',
  'interview': 'Interview',
  'pro_contra': 'Pro und Contra',
  'nachrichten': 'Nachrichten',
  'erzaehlung': 'Erzählung',
};

/// The owner's own voice under two names (recording only in private storage).
const podcastOwnVoices = ['Manuel', 'Trendonix'];

const podcastWorldNames = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

/// Voice choice for new episodes.
class PodcastVoices {
  /// Own voice name -> sample available.
  final Map<String, bool> own;

  /// Audio of the newest Wondercraft episode, used as its sample.
  final String? wondercraftSample;
  const PodcastVoices(this.own, this.wondercraftSample);
}

class PodcastService {
  PodcastService._();
  static final PodcastService instance = PodcastService._();

  SupabaseClient get _db => Supabase.instance.client;
  final _api = AdminApiClient.instance;
  final _dio = Dio();

  static const _publicColumns =
      'id,world,topic,episode_no,title,summary,format,minutes,speakers,'
      'sources,script,audio_url,cover_url,duration_sec,size_bytes,released_at,'
      'created_at';

  /// Released episodes of one world, newest series first, episodes in order.
  Future<List<PodcastEpisode>> fetchReleased(String world) async {
    final rows = await _db
        .from('podcast_episodes')
        .select(_publicColumns)
        .eq('world', world)
        .eq('status', 'freigegeben')
        .order('topic', ascending: true)
        .order('episode_no', ascending: true)
        .limit(500);
    return (rows as List)
        .map((r) => PodcastEpisode.fromJson(Map<String, dynamic>.from(r)))
        .where((e) => (e.audioUrl ?? '').isNotEmpty)
        .toList();
  }

  // ── resume position ─────────────────────────────────────────────────────
  Future<Duration> savedPosition(String id) async {
    final p = await SharedPreferences.getInstance();
    return Duration(milliseconds: p.getInt('podcast_pos_$id') ?? 0);
  }

  Future<void> savePosition(String id, Duration pos) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('podcast_pos_$id', pos.inMilliseconds);
  }

  // ── offline copies ──────────────────────────────────────────────────────
  Future<File> _file(String id) async {
    final dir = await getApplicationDocumentsDirectory();
    final d = Directory('${dir.path}/podcast');
    if (!d.existsSync()) d.createSync(recursive: true);
    return File('${d.path}/$id.mp3');
  }

  /// The downloaded file, or null when the episode is not on the device.
  Future<File?> localFile(String id) async {
    if (kIsWeb) return null;
    final f = await _file(id);
    return f.existsSync() && f.lengthSync() > 0 ? f : null;
  }

  /// Downloads the MP3 into the app folder. [progress] gets 0..1.
  Future<File> download(PodcastEpisode e,
      {void Function(double)? progress, CancelToken? cancel}) async {
    final f = await _file(e.id);
    final tmp = File('${f.path}.part');
    try {
      await _dio.download(e.audioUrl!, tmp.path,
          cancelToken: cancel,
          options: Options(receiveTimeout: const Duration(minutes: 5)),
          onReceiveProgress: (got, total) {
        if (total > 0 && progress != null) progress(got / total);
      });
      if (f.existsSync()) f.deleteSync();
      return tmp.renameSync(f.path);
    } catch (_) {
      if (tmp.existsSync()) tmp.deleteSync();
      rethrow;
    }
  }

  Future<void> removeDownload(String id) async {
    final f = await localFile(id);
    if (f != null) f.deleteSync();
  }

  /// Shares the audio file (downloads it first when needed) with a short text
  /// that names the Weltenbibliothek.
  Future<void> share(PodcastEpisode e,
      {void Function(double)? progress}) async {
    final f = await localFile(e.id) ?? await download(e, progress: progress);
    final welt = podcastWorldNames[e.world] ?? e.world;
    await Share.shareXFiles(
      [XFile(f.path, mimeType: 'audio/mpeg', name: '${_safeName(e)}.mp3')],
      subject: e.displayTitle,
      text: '${e.displayTitle} – ein Podcast der Weltenbibliothek '
          '(Welt $welt, ${e.topic}, Folge ${e.episodeNo}).',
    );
  }

  String _safeName(PodcastEpisode e) => 'Weltenbibliothek - ${e.displayTitle}'
      .replaceAll(RegExp(r'[\\/:*?"<>|]'), '')
      .trim();

  // ── admin (worker) ──────────────────────────────────────────────────────
  Future<List<PodcastEpisode>> adminList(String world) async {
    final r = await _api.getJson('/api/admin/podcast?world=$world');
    final list = (r['episodes'] as List?) ?? const [];
    return list
        .map((e) => PodcastEpisode.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Creates an episode and lets the AI write the script (up to 2 minutes).
  /// Returns the episode and an optional warning text.
  Future<PodcastCreateResult> adminCreate({
    required String world,
    required String topic,
    required String format,
    required int minutes,
    required String tone,
    required List<String> speakers,
    required List<PodcastSource> sources,
    String next = '',
  }) async {
    final r = await _api.postJson('/api/admin/podcast',
        body: {
          'world': world,
          'topic': topic,
          'format': format,
          'minutes': minutes,
          'tone': tone,
          'speakers': speakers,
          'sources': sources.map((s) => s.toJson()).toList(),
          'next': next,
        },
        timeout: const Duration(seconds: 150));
    return PodcastCreateResult(
      PodcastEpisode.fromJson(Map<String, dynamic>.from(r['episode'] as Map)),
      r['warning']?.toString(),
    );
  }

  Future<PodcastEpisode> adminRewrite(String id, {String next = ''}) async {
    final r = await _api.postJson('/api/admin/podcast/$id/skript',
        body: {'next': next}, timeout: const Duration(seconds: 150));
    return PodcastEpisode.fromJson(Map<String, dynamic>.from(r['episode']));
  }

  Future<PodcastEpisode> adminSave(String id,
      {String? title, String? summary, List<PodcastLine>? script}) async {
    final r = await _api.putJson('/api/admin/podcast/$id', body: {
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (script != null) 'script': script.map((l) => l.toJson()).toList(),
    });
    return PodcastEpisode.fromJson(Map<String, dynamic>.from(r['episode']));
  }

  /// Voices to choose from: own voices with sample state and the newest
  /// Wondercraft episode as its sample.
  Future<PodcastVoices> adminVoices() async {
    final r = await _api.getJson('/api/admin/podcast/stimmen');
    final own = <String, bool>{};
    for (final v in (r['stimmen'] as List?) ?? const []) {
      final m = Map<String, dynamic>.from(v as Map);
      own[m['name'].toString()] = m['probe'] == true;
    }
    return PodcastVoices(own, r['wondercraft']?.toString());
  }

  /// Fetches the private sample of an own voice into a temp file.
  Future<File> adminVoiceSample(String name) async {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/stimme_$name.mp3');
    await _dio.download(
      '${ApiConfig.workerUrl}/api/admin/podcast/stimmen/$name',
      f.path,
      options: Options(
          headers: await _api.authHeaders(),
          receiveTimeout: const Duration(seconds: 60)),
    );
    return f;
  }

  /// GitHub speaks the samples of the own voices again (about 15 minutes).
  Future<void> adminMakeVoiceSamples() async {
    await _api.postJson('/api/admin/podcast/stimmen', body: const {});
  }

  Future<PodcastEpisode> adminAction(String id, String action,
      {Map<String, dynamic>? body}) async {
    final r = await _api.postJson('/api/admin/podcast/$id/$action',
        body: body ?? const {});
    return PodcastEpisode.fromJson(Map<String, dynamic>.from(r['episode']));
  }

  /// New finished episode from an MP3 made on Wondercraft.
  Future<PodcastEpisode> adminUpload({
    required String world,
    required String topic,
    required String title,
    required String summary,
    required Uint8List bytes,
    int? durationSec,
  }) async {
    final r = await _api.postJson('/api/admin/podcast/upload',
        body: {
          'world': world,
          'topic': topic,
          'title': title,
          'summary': summary,
          'durationSec': durationSec,
          'data': base64Encode(bytes),
        },
        timeout: const Duration(seconds: 180));
    return PodcastEpisode.fromJson(Map<String, dynamic>.from(r['episode']));
  }

  /// Replaces the MP3 of an episode that is not released.
  Future<PodcastEpisode> adminReplaceAudio(String id, Uint8List bytes,
      {int? durationSec}) async {
    final r = await _api.postJson('/api/admin/podcast/$id/audio',
        body: {'durationSec': durationSec, 'data': base64Encode(bytes)},
        timeout: const Duration(seconds: 180));
    await removeDownload(id);
    return PodcastEpisode.fromJson(Map<String, dynamic>.from(r['episode']));
  }

  Future<void> adminDelete(String id) async {
    await _api.deleteJson('/api/admin/podcast/$id');
    await removeDownload(id);
  }
}
