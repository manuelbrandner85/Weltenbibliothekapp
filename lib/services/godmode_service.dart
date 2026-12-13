import 'dart:convert' show base64Encode;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

import 'admin_api_client.dart';

// Plain classes statt Dart-3-Named-Records (wuerden dart2js crashen, CLAUDE.md).

/// Die sechs God-Mode-Kategorien (Bereich).
class GodModeCategory {
  final String slug;
  final String label;
  const GodModeCategory(this.slug, this.label);

  static const List<GodModeCategory> all = [
    GodModeCategory('ui_ux', 'UI/UX & Design'),
    GodModeCategory('feature', 'Feature'),
    GodModeCategory('module', 'Modul & Inhalt'),
    GodModeCategory('bugfix', 'Bugfix'),
    GodModeCategory('performance', 'Performance'),
    GodModeCategory('other', 'Sonstiges'),
  ];

  static String labelFor(String slug) {
    for (final c in all) {
      if (c.slug == slug) return c.label;
    }
    return 'Sonstiges';
  }
}

/// Massnahmen-Typ: WAS fuer eine Aenderung (Bug, Neuerung, Erweiterung, ...).
/// Jeder Typ hat ein Emoji-Badge + eine Farbe (ARGB-Int, ohne Material-Import).
class GodModeType {
  final String slug;
  final String label;
  final String emoji;
  final int colorValue; // 0xAARRGGBB
  const GodModeType(this.slug, this.label, this.emoji, this.colorValue);

  static const List<GodModeType> all = [
    GodModeType('bug', 'Fehler/Bug', '🐞', 0xFFFF5252),
    GodModeType('neuerung', 'Neuerung', '✨', 0xFF7C4DFF),
    GodModeType('erweiterung', 'Erweiterung', '🧩', 0xFF1EDCF4),
    GodModeType('verbesserung', 'Verbesserung', '⬆️', 0xFF66BB6A),
    GodModeType('performance', 'Performance', '⚡', 0xFFFFCA28),
    GodModeType('ux', 'UX/Design', '🎨', 0xFFFF8A65),
  ];

  static GodModeType forSlug(String? slug) {
    for (final t in all) {
      if (t.slug == slug) return t;
    }
    return all[3]; // verbesserung als Default
  }
}

/// KI-Vorschlag inkl. Typ + Begruendung (Warum).
class GodModeSuggestion {
  final String type;
  final String category;
  final String title;
  final String description;
  final String reason;

  /// Nutzen (1..5) und Aufwand (1..5) -- fuer Impact-Sortierung (N2).
  final int impact;
  final int effort;

  const GodModeSuggestion({
    required this.type,
    required this.category,
    required this.title,
    required this.description,
    required this.reason,
    this.impact = 3,
    this.effort = 3,
  });

  factory GodModeSuggestion.fromJson(Map<String, dynamic> j) =>
      GodModeSuggestion(
        type: (j['type'] as String?) ?? 'verbesserung',
        category: (j['category'] as String?) ?? 'other',
        title: (j['title'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        reason: (j['reason'] as String?) ?? '',
        impact: _clamp15(j['impact']),
        effort: _clamp15(j['effort']),
      );

  static int _clamp15(dynamic v) {
    final n = v is int ? v : int.tryParse('${v ?? ''}');
    if (n == null) return 3;
    return n < 1 ? 1 : (n > 5 ? 5 : n);
  }

  /// Quick-Win-Score: hoher Nutzen, niedriger Aufwand zuerst.
  int get score => impact * 2 - effort;

  String get categoryLabel => GodModeCategory.labelFor(category);
  GodModeType get typeInfo => GodModeType.forSlug(type);
}

/// Ergebnis von suggest(): Vorschlaege + selbstgelernte Bereiche.
class GodModeSuggestResult {
  final List<GodModeSuggestion> suggestions;
  final List<String> learnedTopics;

  /// KI-Quelle: groq | openrouter | gemini | workers-ai | fallback.
  final String source;

  const GodModeSuggestResult(
    this.suggestions,
    this.learnedTopics, {
    this.source = '',
  });

  /// true, wenn echte KI geantwortet hat (kein Standard-Fallback).
  bool get isAi => source.isNotEmpty && source != 'fallback';

  static const GodModeSuggestResult empty =
      GodModeSuggestResult(<GodModeSuggestion>[], <String>[]);
}

/// Selbstgelernter / manueller Themen-Bereich.
class GodModeTopic {
  final String slug;
  final String label;
  final String origin; // 'ai' | 'manual'
  final int hitCount;

  const GodModeTopic({
    required this.slug,
    required this.label,
    required this.origin,
    required this.hitCount,
  });

  factory GodModeTopic.fromJson(Map<String, dynamic> j) => GodModeTopic(
        slug: (j['slug'] as String?) ?? '',
        label: (j['label'] as String?) ?? '',
        origin: (j['origin'] as String?) ?? 'ai',
        hitCount: (j['hit_count'] as int?) ?? 1,
      );

  bool get isAi => origin == 'ai';
}

/// Eine Chat-Nachricht (Dialog mit dem God-Mode-Assistenten).
class GodModeChatMessage {
  final String role; // 'user' | 'assistant'
  final String content;
  const GodModeChatMessage(this.role, this.content);

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
  bool get isUser => role == 'user';
}

/// Antwort des Chat-Assistenten. [readyToSubmit] != null => Auftrag fertig,
/// Admin muss nur noch bestaetigen.
class GodModeChatReply {
  final bool success;
  final String message;
  final GodModeReadyOrder? readyToSubmit;
  const GodModeChatReply({
    required this.success,
    required this.message,
    this.readyToSubmit,
  });
}

/// Fertig formulierter Auftrag aus dem Chat (wartet auf Ja/Nein des Admins).
class GodModeReadyOrder {
  final String category;
  final String type;
  final String title;
  final String description;
  const GodModeReadyOrder({
    required this.category,
    required this.type,
    required this.title,
    required this.description,
  });

  factory GodModeReadyOrder.fromJson(Map<String, dynamic> j) =>
      GodModeReadyOrder(
        category: (j['category'] as String?) ?? 'other',
        type: (j['type'] as String?) ?? 'verbesserung',
        title: (j['title'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
      );
}

/// Abgesetzter Auftrag mit Status + Links.
class GodModeRequest {
  final String id;
  final String category;
  final String? wbType;
  final String title;
  final String description;
  final String source;
  final String status;
  final int? issueNumber;
  final String? issueUrl;
  final int? prNumber;
  final String? prUrl;
  final String? error;
  final String? createdAt;
  // Werkstatt (v150): Plan, Rueckfragen, Fortschritt, Pruefungen, Vorschau.
  final String kind;
  final int progress;
  final String? step;
  final String? plan;
  final List<WerkstattFrage> questions;
  final List<WerkstattFrage> answers;
  final List<WerkstattCheck> checks;
  final List<WerkstattBild> shots;
  final List<String> images;
  final bool skipPlan;
  final int? revertPr;
  // v175: Schritte, Wuensche und Aenderungen in Alltagssprache, Teile, Pause.
  final List<WerkstattSchritt> steps;
  final List<WerkstattWunsch> wishes;
  final List<WerkstattAenderung> changes;
  final List<WerkstattTeil> parts;
  final String? ruleSuggestion;
  final String? liveCheck;
  final DateTime? resumeAt;
  final DateTime? warteBis;
  final int? partNo;

  const GodModeRequest({
    required this.id,
    required this.category,
    this.wbType,
    required this.title,
    required this.description,
    required this.source,
    required this.status,
    this.issueNumber,
    this.issueUrl,
    this.prNumber,
    this.prUrl,
    this.error,
    this.createdAt,
    this.kind = 'code',
    this.progress = 0,
    this.step,
    this.plan,
    this.questions = const [],
    this.answers = const [],
    this.checks = const [],
    this.shots = const [],
    this.images = const [],
    this.skipPlan = false,
    this.revertPr,
    this.steps = const [],
    this.wishes = const [],
    this.changes = const [],
    this.parts = const [],
    this.ruleSuggestion,
    this.liveCheck,
    this.resumeAt,
    this.warteBis,
    this.partNo,
  });

  factory GodModeRequest.fromJson(Map<String, dynamic> j) => GodModeRequest(
        id: (j['id'] as String?) ?? '',
        category: (j['category'] as String?) ?? 'other',
        wbType: j['wb_type'] as String?,
        title: (j['title'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        source: (j['source'] as String?) ?? 'manual',
        status: (j['status'] as String?) ?? 'queued',
        issueNumber: j['issue_number'] as int?,
        issueUrl: j['issue_url'] as String?,
        prNumber: j['pr_number'] as int?,
        prUrl: j['pr_url'] as String?,
        error: j['error'] as String?,
        createdAt: j['created_at'] as String?,
        kind: (j['kind'] as String?) ?? 'code',
        progress: _int(j['progress']),
        step: j['step'] as String?,
        plan: j['plan'] as String?,
        questions: WerkstattFrage.listFrom(j['questions']),
        answers: WerkstattFrage.listFrom(j['answers']),
        checks: WerkstattCheck.listFrom(j['checks']),
        shots: WerkstattBild.listFrom(j['shots']),
        images: WerkstattBild.listFrom(j['images']).map((b) => b.path).toList(),
        skipPlan: j['skip_plan'] == true,
        revertPr: j['revert_pr'] is int ? j['revert_pr'] as int : null,
        steps: WerkstattSchritt.listFrom(j['steps']),
        wishes: WerkstattWunsch.listFrom(j['wishes']),
        changes: WerkstattAenderung.listFrom(j['changes']),
        parts: WerkstattTeil.listFrom(j['parts']),
        ruleSuggestion: _text(j['rule_suggestion']),
        liveCheck: _text(j['live_check']),
        resumeAt: DateTime.tryParse('${j['resume_at'] ?? ''}')?.toLocal(),
        warteBis: DateTime.tryParse('${j['warte_bis'] ?? ''}')?.toLocal(),
        partNo: j['part_no'] is int ? j['part_no'] as int : null,
      );

  static String? _text(dynamic v) =>
      v is String && v.trim().isNotEmpty ? v.trim() : null;

  static int _int(dynamic v) {
    if (v is int) return v.clamp(0, 100);
    if (v is num) return v.round().clamp(0, 100);
    return 0;
  }

  /// Claude arbeitet gerade (Plan, Bau, Pruefung).
  bool get isRunning => const {
        'queued',
        'issue_created',
        'planning',
        'building',
        'checking'
      }.contains(status);
  bool get waitsForAnswers => status == 'awaiting_answers';
  bool get isPaused => status == 'paused';

  /// Claude ist noch da und macht nach der Antwort sofort weiter.
  bool get wartetLive =>
      waitsForAnswers && (warteBis?.isAfter(DateTime.now()) ?? false);

  /// Das Update ist unterwegs, die Kontrolle laeuft noch.
  bool get wirdVerteilt => isLive && liveCheck == 'laeuft';
  bool get isReady => status == 'ready';
  bool get isLive => status == 'merged';
  bool get isFailed => status == 'failed' || status == 'rejected';
  bool get isTool => kind == 'tool';

  String get categoryLabel => GodModeCategory.labelFor(category);
  GodModeType? get typeInfo =>
      wbType == null ? null : GodModeType.forSlug(wbType);
  bool get isAi => source == 'ai_suggestion';
  bool get isChat => source == 'chat';
}

/// Ergebnis eines Auftrag-Submits.
/// Eine Frage aus dem Plan (mit Vorschlag) oder eine gegebene Antwort.
class WerkstattFrage {
  final String frage;
  final String vorschlag;
  final String antwort;

  /// Fertige Antworten zum Antippen (kann leer sein).
  final List<String> optionen;
  const WerkstattFrage(
      {required this.frage,
      this.vorschlag = '',
      this.antwort = '',
      this.optionen = const []});

  static List<WerkstattFrage> listFrom(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => WerkstattFrage(
              frage: '${m['frage'] ?? ''}'.trim(),
              vorschlag: '${m['vorschlag'] ?? ''}'.trim(),
              antwort: '${m['antwort'] ?? ''}'.trim(),
              optionen: m['optionen'] is List
                  ? (m['optionen'] as List)
                      .map((o) => '$o'.trim())
                      .where((o) => o.isNotEmpty)
                      .toList()
                  : const [],
            ))
        .where((q) => q.frage.isNotEmpty)
        .toList();
  }
}

/// Ergebnis einer Pruefung (ok | rot | übersprungen).
class WerkstattCheck {
  final String key;
  final String result;
  const WerkstattCheck(this.key, this.result);

  static const Map<String, String> labels = {
    'records': 'Code-Regeln',
    'icons': 'Symbole',
    'analyze': 'Analyse',
    'tests': 'Tests',
    'web': 'Web-Bau',
    'shots': 'Vorschaubilder',
    'android': 'Android-Bau',
    'worker': 'Server',
  };

  String get label => labels[key] ?? key;
  bool get ok => result == 'ok';
  bool get skipped => result.startsWith('übersprungen');

  static List<WerkstattCheck> listFrom(dynamic raw) {
    if (raw is! Map) return const [];
    return raw.entries
        .map((e) => WerkstattCheck('${e.key}', '${e.value}'))
        .toList();
  }
}

/// Ein Bild im privaten Werkstatt-Speicher (Vorschau oder Anhang).
class WerkstattBild {
  final String name;
  final String path;

  /// So sah es vor der Aenderung aus.
  final bool vorher;
  const WerkstattBild(this.name, this.path, {this.vorher = false});

  static List<WerkstattBild> listFrom(dynamic raw) {
    if (raw is! List) return const [];
    final out = <WerkstattBild>[];
    for (final e in raw) {
      if (e is Map && e['path'] is String) {
        out.add(WerkstattBild('${e['name'] ?? ''}', e['path'] as String,
            vorher: e['vorher'] == true));
      } else if (e is String && e.isNotEmpty) {
        out.add(WerkstattBild('', e));
      }
    }
    return out;
  }
}

List<Map<String, dynamic>> _maps(dynamic raw) => raw is List
    ? raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList()
    : const [];

String _s(dynamic v) => v == null ? '' : '$v'.trim();

/// Ein Schritt der Liste zum Abhaken: offen | laeuft | fertig.
class WerkstattSchritt {
  final String text;
  final String status;
  const WerkstattSchritt(this.text, this.status);
  bool get fertig => status == 'fertig';
  bool get laeuft => status == 'laeuft';

  static List<WerkstattSchritt> listFrom(dynamic raw) => _maps(raw)
      .map((m) => WerkstattSchritt(_s(m['text']), _s(m['status'])))
      .where((s) => s.text.isNotEmpty)
      .toList();
}

/// Ein Wunsch aus dem Auftrag und ob er erfuellt ist.
class WerkstattWunsch {
  final String wunsch;
  final String status; // erledigt | teilweise | offen
  final String grund;
  final String bild;
  const WerkstattWunsch(this.wunsch, this.status,
      {this.grund = '', this.bild = ''});
  bool get erledigt => status == 'erledigt';

  static List<WerkstattWunsch> listFrom(dynamic raw) => _maps(raw)
      .map((m) => WerkstattWunsch(_s(m['wunsch']), _s(m['status']),
          grund: _s(m['grund']), bild: _s(m['bild'])))
      .where((w) => w.wunsch.isNotEmpty)
      .toList();
}

/// Eine Aenderung in Alltagssprache: was war, was ist jetzt, wo.
class WerkstattAenderung {
  final String titel;
  final String vorher;
  final String jetzt;
  final String wo;
  final String bild;
  const WerkstattAenderung(
      {required this.titel,
      this.vorher = '',
      this.jetzt = '',
      this.wo = '',
      this.bild = ''});

  static List<WerkstattAenderung> listFrom(dynamic raw) => _maps(raw)
      .map((m) => WerkstattAenderung(
          titel: _s(m['titel']),
          vorher: _s(m['vorher']),
          jetzt: _s(m['jetzt']),
          wo: _s(m['wo']),
          bild: _s(m['bild'])))
      .where((a) => a.titel.isNotEmpty)
      .toList();
}

/// Ein Teil eines grossen Auftrags.
class WerkstattTeil {
  final String titel;
  final String auftrag;
  const WerkstattTeil(this.titel, this.auftrag);

  static List<WerkstattTeil> listFrom(dynamic raw) => _maps(raw)
      .map((m) => WerkstattTeil(_s(m['titel']), _s(m['auftrag'])))
      .where((x) => x.titel.isNotEmpty)
      .toList();
}

/// Eine Zeile im Tagebuch eines Auftrags.
class WerkstattEreignis {
  final int id;
  final String kind;
  final String text;
  final String detail;
  final DateTime? wann;
  final bool gelesen;
  const WerkstattEreignis(
      {required this.id,
      required this.kind,
      required this.text,
      this.detail = '',
      this.wann,
      this.gelesen = false});

  bool get vonMir => kind == 'nachricht' || kind == 'frage';

  static List<WerkstattEreignis> listFrom(dynamic raw) => _maps(raw)
      .map((m) => WerkstattEreignis(
          id: m['id'] is num ? (m['id'] as num).toInt() : 0,
          kind: _s(m['kind']),
          text: _s(m['text']),
          detail: _s(m['detail']),
          wann: DateTime.tryParse(_s(m['created_at']))?.toLocal(),
          gelesen: m['gelesen_at'] != null))
      .where((e) => e.text.isNotEmpty)
      .toList();
}

/// Auftrag und neue Tagebuchzeilen in einem Abruf.
class WerkstattVerlauf {
  final GodModeRequest request;
  final List<WerkstattEreignis> events;
  const WerkstattVerlauf(this.request, [this.events = const []]);
}

/// Projektregel, die jeder Werkstatt-Auftrag beachtet.
class WerkstattRegel {
  final String id;
  final String rule;
  const WerkstattRegel(this.id, this.rule);
}

/// Antwort eines Werkstatt-Befehls.
class WerkstattErgebnis {
  final bool ok;
  final String message;
  const WerkstattErgebnis(this.ok, this.message);
}

class GodModeSubmitResult {
  final bool success;
  final String message;
  final int? issueNumber;
  final String? issueUrl;

  const GodModeSubmitResult({
    required this.success,
    required this.message,
    this.issueNumber,
    this.issueUrl,
  });
}

/// Ein Eintrag im Repo-Tab (PR / CI-Run / Issue / Commit).
class GodModeRepoEntry {
  final String title;
  final String url;
  final String meta;
  const GodModeRepoEntry({
    required this.title,
    required this.url,
    required this.meta,
  });
}

/// Live-Repo-Insights fuer den Repo-Tab (A1).
class GodModeRepoInsights {
  final List<GodModeRepoEntry> pulls;
  final List<GodModeRepoEntry> runs;
  final List<GodModeRepoEntry> issues;
  final List<GodModeRepoEntry> commits;

  /// C5: konfigurierte KI-Provider (name -> aktiv) + Auftrag-Statistik.
  final Map<String, bool> providers;
  final Map<String, int> stats;

  /// D: Pipeline-Cockpit -- Builder-Modell, letztes Release, App-Versionen.
  final String model;

  /// Klartext-Aufschluesselung Build- vs. Reasoning-Modell (Feature 3a) --
  /// vorher zeigte [model] faelschlich denselben Claude-String fuer beide.
  final String modelNote;
  final String releaseTag;
  final String releaseName;
  final String latestVersion;
  final String minVersion;

  const GodModeRepoInsights({
    required this.pulls,
    required this.runs,
    required this.issues,
    required this.commits,
    this.providers = const {},
    this.stats = const {},
    this.model = '',
    this.modelNote = '',
    this.releaseTag = '',
    this.releaseName = '',
    this.latestVersion = '',
    this.minVersion = '',
  });
  static const empty = GodModeRepoInsights(
    pulls: [],
    runs: [],
    issues: [],
    commits: [],
  );
}

/// Eine Teilaufgabe aus der Epic-Zerlegung (Batch A).
class GodModeSubtask {
  final String title;
  final String description;
  const GodModeSubtask(this.title, this.description);
}

/// Ein haeufiger Client-Laufzeitfehler (Batch E, Crash-getrieben).
class GodModeCrash {
  final String error;
  final String library;
  final String context;
  final int count;
  const GodModeCrash({
    required this.error,
    required this.library,
    required this.context,
    required this.count,
  });
}

/// Ein App-Bereich in der Abdeckungs-Karte (Batch D).
class GodModeArea {
  final String key; // materie|energie|vorhang|ursprung|shared
  final String label;
  final int screens;
  final int requests;
  final String? lastTouched;
  const GodModeArea({
    required this.key,
    required this.label,
    required this.screens,
    required this.requests,
    this.lastTouched,
  });
}

/// Client-Service fuer `/api/admin/godmode/*` (nur root_admin).
class GodModeService {
  static const _role = 'root_admin';

  /// KI-Vorschlaege generieren. [area] = optionaler Fokusbereich,
  /// [world] = optionaler Welt-Fokus (materie|energie|vorhang|ursprung).
  /// Liefert Vorschlaege (mit Typ + Warum) + selbstgelernte Bereiche.
  static Future<GodModeSuggestResult> suggest(
      {String? area, String? world, bool vote = false}) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/suggest',
        role: _role,
        body: {
          if (area != null && area.isNotEmpty) 'area': area,
          if (world != null && world.isNotEmpty) 'world': world,
          if (vote) 'vote': true,
        },
        timeout: const Duration(seconds: 50),
      );
      final list = data['suggestions'];
      final topics = data['learnedTopics'];
      final suggestions = (list is List)
          ? list
              .whereType<Map<String, dynamic>>()
              .map(GodModeSuggestion.fromJson)
              .toList()
          : <GodModeSuggestion>[];
      final learned = (topics is List)
          ? topics.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
          : <String>[];
      final source = (data['source'] as String?) ?? '';
      return GodModeSuggestResult(suggestions, learned, source: source);
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('godmode.suggest: ${e.statusCode} ${e.bodySnippet}');
      }
      return GodModeSuggestResult.empty;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.suggest: $e');
      return GodModeSuggestResult.empty;
    }
  }

  /// Chat-Dialog: der Assistent stellt Rueckfragen und formuliert den Auftrag.
  /// [history] = bisheriger Verlauf inkl. der neuen User-Nachricht.
  static Future<GodModeChatReply> chat(List<GodModeChatMessage> history) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/chat',
        role: _role,
        body: {'messages': history.map((m) => m.toJson()).toList()},
        timeout: const Duration(seconds: 35),
      );
      final ready = data['readyToSubmit'];
      return GodModeChatReply(
        success: data['success'] == true,
        message: (data['message'] as String?) ?? '',
        readyToSubmit: (ready is Map<String, dynamic>)
            ? GodModeReadyOrder.fromJson(ready)
            : null,
      );
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('godmode.chat: ${e.statusCode} ${e.bodySnippet}');
      }
      return const GodModeChatReply(
          success: false,
          message: 'Assistent nicht erreichbar -- später erneut.');
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.chat: $e');
      return const GodModeChatReply(success: false, message: 'Netzwerkfehler.');
    }
  }

  /// Batch A: grossen Auftrag in geordnete Teilaufgaben zerlegen (Preview).
  static Future<List<GodModeSubtask>> decompose({
    required String title,
    required String description,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/decompose',
        role: _role,
        body: {'title': title, 'description': description},
        timeout: const Duration(seconds: 45),
      );
      final list = data['subtasks'];
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map((m) => GodModeSubtask(
                  (m['title'] as String?) ?? '',
                  (m['description'] as String?) ?? '',
                ))
            .where((s) => s.title.isNotEmpty)
            .toList();
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.decompose: $e');
      return const [];
    }
  }

  /// Batch E: haeufigste Client-Laufzeitfehler (Crash-getriebene Fixes).
  static Future<List<GodModeCrash>> crashInsights() async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/godmode/insights',
        role: _role,
      );
      final list = data['errors'];
      if (list is List) {
        return list.whereType<Map<String, dynamic>>().map((m) {
          return GodModeCrash(
            error: (m['error'] as String?) ?? '',
            library: (m['library'] as String?) ?? '',
            context: (m['context'] as String?) ?? '',
            count: (m['count'] as int?) ?? 0,
          );
        }).toList();
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.crashInsights: $e');
      return const [];
    }
  }

  /// Batch D: App-Abdeckungs-Karte (Bereiche + wie oft/zuletzt verbessert).
  static Future<List<GodModeArea>> coverage() async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/godmode/coverage',
        role: _role,
      );
      final list = data['areas'];
      if (list is List) {
        return list.whereType<Map<String, dynamic>>().map((m) {
          return GodModeArea(
            key: (m['key'] as String?) ?? '',
            label: (m['label'] as String?) ?? '',
            screens: (m['screens'] as int?) ?? 0,
            requests: (m['requests'] as int?) ?? 0,
            lastTouched: m['last_touched'] as String?,
          );
        }).toList();
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.coverage: $e');
      return const [];
    }
  }

  /// Batch3: KI-priorisierte Roadmap aus den offenen Auftraegen (Markdown).
  static Future<String> roadmap() async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/godmode/roadmap',
        role: _role,
      );
      return (data['roadmap'] as String?) ?? '';
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.roadmap: $e');
      return '';
    }
  }

  /// Screenshot-zu-Auftrag (multimodal): Bild (base64) an die KI, die daraus
  /// einen fertigen Auftrag formuliert. Liefert null wenn nichts erkannt wurde.
  static Future<GodModeReadyOrder?> vision({
    required String imageBase64,
    required String mime,
    String? hint,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/vision',
        role: _role,
        body: {
          'image': imageBase64,
          'mime': mime,
          if (hint != null && hint.isNotEmpty) 'hint': hint,
        },
        timeout: const Duration(seconds: 50),
      );
      final order = data['order'];
      if (order is Map<String, dynamic>) {
        return GodModeReadyOrder.fromJson(order);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.vision: $e');
      return null;
    }
  }

  /// Auftrag absetzen -> GitHub-Issue -> Claude baut autonom.
  static Future<GodModeSubmitResult> submit({
    required String category,
    required String title,
    required String description,
    String? type,
    String source = 'manual',
    bool skipPlan = false,
    List<String> images = const [],
    String eigeneWorte = '',
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/request',
        role: _role,
        body: {
          'category': category,
          if (type != null && type.isNotEmpty) 'type': type,
          'title': title,
          'description': description,
          'source': source,
          if (skipPlan) 'skip_plan': true,
          if (images.isNotEmpty) 'images': images,
          if (eigeneWorte.trim().isNotEmpty) 'eigene_worte': eigeneWorte.trim(),
        },
        timeout: const Duration(seconds: 30),
      );
      return GodModeSubmitResult(
        success: data['success'] == true,
        message: (data['message'] as String?) ?? 'Auftrag angelegt.',
        issueNumber: data['issue_number'] as int?,
        issueUrl: data['issue_url'] as String?,
      );
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('godmode.submit: ${e.statusCode} ${e.bodySnippet}');
      }
      final msg = e.bodySnippet.contains('godmode_pat_missing')
          ? 'GitHub-PAT fehlt im Worker -- bitte GH_PAT setzen + Worker deployen.'
          : 'Auftrag fehlgeschlagen (${e.statusCode}).';
      return GodModeSubmitResult(success: false, message: msg);
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.submit: $e');
      return const GodModeSubmitResult(
          success: false, message: 'Netzwerkfehler.');
    }
  }

  /// Letzte 50 Auftraege mit Status + Links.
  static Future<List<GodModeRequest>> listRequests() async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/godmode/requests',
        role: _role,
      );
      final list = data['requests'];
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(GodModeRequest.fromJson)
            .toList();
      }
      return const [];
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('godmode.list: ${e.statusCode} ${e.bodySnippet}');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.list: $e');
      return const [];
    }
  }

  /// Selbstgelernte + manuelle Themen-Bereiche.
  static Future<List<GodModeTopic>> listTopics() async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/godmode/topics',
        role: _role,
      );
      final list = data['topics'];
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(GodModeTopic.fromJson)
            .toList();
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.topics: $e');
      return const [];
    }
  }

  /// A1: Live-Repo-Insights (PRs, fehlgeschlagene CI, Issues, Commits).
  static Future<GodModeRepoInsights> repoInsights() async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/godmode/repo',
        role: _role,
      );
      List<GodModeRepoEntry> parse(
          String key, GodModeRepoEntry Function(Map<String, dynamic>) f) {
        final l = data[key];
        return (l is List)
            ? l.whereType<Map<String, dynamic>>().map(f).toList()
            : <GodModeRepoEntry>[];
      }

      return GodModeRepoInsights(
        pulls: parse(
            'pulls',
            (j) => GodModeRepoEntry(
                  title: '#${j['number']} ${j['title'] ?? ''}',
                  url: (j['url'] as String?) ?? '',
                  meta: j['draft'] == true ? 'Draft' : 'offen',
                )),
        runs: parse(
            'runs',
            (j) => GodModeRepoEntry(
                  title: (j['name'] as String?) ?? 'CI',
                  url: (j['url'] as String?) ?? '',
                  meta: (j['sha'] as String?) ?? '',
                )),
        issues: parse(
            'issues',
            (j) => GodModeRepoEntry(
                  title: '#${j['number']} ${j['title'] ?? ''}',
                  url: (j['url'] as String?) ?? '',
                  meta: '',
                )),
        commits: parse(
            'commits',
            (j) => GodModeRepoEntry(
                  title: (j['message'] as String?) ?? '',
                  url: (j['url'] as String?) ?? '',
                  meta: '',
                )),
        providers: (data['providers'] is Map)
            ? (data['providers'] as Map)
                .map((k, v) => MapEntry(k.toString(), v == true))
            : const {},
        stats: (data['stats'] is Map)
            ? (data['stats'] as Map)
                .map((k, v) => MapEntry(k.toString(), (v is int) ? v : 0))
            : const {},
        model: (data['model'] as String?) ?? '',
        modelNote: (data['model_note'] as String?) ?? '',
        releaseTag: (data['release'] is Map)
            ? (((data['release'] as Map)['tag'] as String?) ?? '')
            : '',
        releaseName: (data['release'] is Map)
            ? (((data['release'] as Map)['name'] as String?) ?? '')
            : '',
        latestVersion: (data['app_version'] is Map)
            ? (((data['app_version'] as Map)['latest_version'] as String?) ??
                '')
            : '',
        minVersion: (data['app_version'] is Map)
            ? (((data['app_version'] as Map)['min_version'] as String?) ?? '')
            : '',
      );
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.repoInsights: $e');
      return GodModeRepoInsights.empty;
    }
  }

  /// G1: kurze Umsetzungs-Plan-Vorschau fuer einen Auftrag (vor dem Bauen).
  static Future<String> plan({
    required String title,
    required String description,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/plan',
        role: _role,
        body: {'title': title, 'description': description},
        timeout: const Duration(seconds: 35),
      );
      return (data['plan'] as String?) ?? '';
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.plan: $e');
      return '';
    }
  }

  /// B1: Bereich umbenennen.
  static Future<bool> renameTopic(String slug, String label) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/topics',
        role: _role,
        body: {'action': 'rename', 'slug': slug, 'label': label},
      );
      return data['success'] == true;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.renameTopic: $e');
      return false;
    }
  }

  /// B1: Bereich [from] in [into] zusammenfuehren (from wird archiviert).
  static Future<bool> mergeTopic({
    required String from,
    required String into,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/topics',
        role: _role,
        body: {'action': 'merge', 'slug': from, 'into': into},
      );
      return data['success'] == true;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.mergeTopic: $e');
      return false;
    }
  }

  /// Bereich manuell anlegen.
  static Future<bool> addTopic(String label) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/topics',
        role: _role,
        body: {'label': label},
      );
      return data['success'] == true;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.addTopic: $e');
      return false;
    }
  }

  /// Bereich archivieren (oder reaktivieren).
  static Future<bool> setTopicStatus(String slug,
      {required bool archived}) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/topics',
        role: _role,
        body: {'slug': slug, 'status': archived ? 'archived' : 'active'},
      );
      return data['success'] == true;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.setTopicStatus: $e');
      return false;
    }
  }

  /// Auftrag aus der Datenbank loeschen.
  static Future<bool> deleteRequest(String id) async {
    try {
      await AdminApiClient.instance.deleteJson(
        '/api/admin/godmode/request/$id',
        role: _role,
      );
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.deleteRequest: $e');
      return false;
    }
  }

  /// Fehlgeschlagenen Auftrag erneut als GitHub-Issue absetzen.
  static Future<GodModeSubmitResult> retryRequest(String id) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/request/$id/retry',
        role: _role,
        body: {},
        timeout: const Duration(seconds: 30),
      );
      return GodModeSubmitResult(
        success: data['success'] == true,
        message: (data['message'] as String?) ?? 'Auftrag erneut angelegt.',
        issueNumber: data['issue_number'] as int?,
        issueUrl: data['issue_url'] as String?,
      );
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('godmode.retryRequest: ${e.statusCode} ${e.bodySnippet}');
      }
      return GodModeSubmitResult(
          success: false, message: 'Fehler (${e.statusCode}).');
    } catch (e) {
      if (kDebugMode) debugPrint('godmode.retryRequest: $e');
      return const GodModeSubmitResult(
          success: false, message: 'Netzwerkfehler.');
    }
  }

  // ─────────────── Werkstatt (v150) ───────────────────────────────────

  /// Fehlertext des Workers lesbar machen ({"error": "..."}).
  static String _workerMessage(AdminApiException e, String fallback) {
    final m = RegExp(r'"error"\s*:\s*"([^"]+)"').firstMatch(e.bodySnippet);
    if (m != null) return m.group(1)!;
    if (e.statusCode == 0) return 'Keine Verbindung. Bitte nochmal versuchen.';
    return '$fallback (${e.statusCode}).';
  }

  static Future<WerkstattErgebnis> _action(
      String path, Map<String, dynamic> body, String okText) async {
    try {
      final data = await AdminApiClient.instance.postJson(path,
          role: _role, body: body, timeout: const Duration(seconds: 45));
      final m = data['message'];
      return WerkstattErgebnis(true, m is String && m.isNotEmpty ? m : okText);
    } on AdminApiException catch (e) {
      if (kDebugMode) debugPrint('werkstatt $path: ${e.statusCode}');
      return WerkstattErgebnis(false, _workerMessage(e, 'Hat nicht geklappt'));
    } catch (_) {
      return const WerkstattErgebnis(
          false, 'Keine Verbindung. Bitte nochmal versuchen.');
    }
  }

  /// Auftrag und Tagebuch. [nach] = letzte bekannte Zeile, 0 = von vorn.
  static Future<WerkstattVerlauf?> verlauf(String id, {int nach = 0}) async {
    try {
      final data = await AdminApiClient.instance.getJson(
          '/api/admin/godmode/request/$id/verlauf${nach > 0 ? '?nach=$nach' : ''}',
          role: _role);
      final row = data['request'];
      if (row is! Map<String, dynamic>) return null;
      return WerkstattVerlauf(GodModeRequest.fromJson(row),
          WerkstattEreignis.listFrom(data['events']));
    } catch (e) {
      if (kDebugMode) debugPrint('werkstatt.verlauf: $e');
      return null;
    }
  }

  /// Nachricht an Claude, waehrend er arbeitet.
  static Future<WerkstattErgebnis> nachricht(String id, String text) => _action(
      '/api/admin/godmode/request/$id/nachricht',
      {'text': text},
      'Claude liest es beim nächsten Schritt.');

  /// Frage zum Auftrag. Aendert nichts.
  static Future<WerkstattErgebnis> frage(String id, String text) => _action(
      '/api/admin/godmode/request/$id/frage',
      {'text': text},
      'Claude sieht nach.');

  /// Grossen Auftrag in Teilen bauen, einer nach dem anderen.
  static Future<WerkstattErgebnis> teilen(String id, List<WerkstattFrage> a,
          {String note = ''}) =>
      _action(
          '/api/admin/godmode/request/$id/teilen',
          {
            'answers': [
              for (final q in a) {'frage': q.frage, 'antwort': q.antwort}
            ],
            if (note.trim().isNotEmpty) 'note': note.trim(),
          },
          'Freigegeben. Claude fängt mit Teil 1 an.');

  /// Vorgeschlagene Regel merken oder verwerfen.
  static Future<WerkstattErgebnis> regel(String id, bool ja) => _action(
      '/api/admin/godmode/request/$id/regel',
      {'ja': ja},
      ja ? 'Gemerkt.' : 'In Ordnung.');

  /// Plan freigeben: Antworten auf die Fragen, danach baut Claude.
  static Future<WerkstattErgebnis> answer(String id, List<WerkstattFrage> a,
          {String note = ''}) =>
      _action(
          '/api/admin/godmode/request/$id/answers',
          {
            'answers': [
              for (final q in a) {'frage': q.frage, 'antwort': q.antwort}
            ],
            if (note.trim().isNotEmpty) 'note': note.trim(),
          },
          'Freigegeben. Claude baut jetzt.');

  /// Nachbessern auf demselben Zweig.
  static Future<WerkstattErgebnis> followup(String id, String text,
          {List<String> images = const []}) =>
      _action(
          '/api/admin/godmode/request/$id/followup',
          {'text': text, if (images.isNotEmpty) 'images': images},
          'Wunsch übergeben. Claude bessert nach.');

  static Future<WerkstattErgebnis> goLive(String id) => _action(
      '/api/admin/godmode/request/$id/live',
      {},
      'Live. Das Update erreicht die App in wenigen Minuten.');

  static Future<WerkstattErgebnis> cancel(String id) =>
      _action('/api/admin/godmode/request/$id/cancel', {}, 'Abgebrochen.');

  static Future<WerkstattErgebnis> revert(String id) => _action(
      '/api/admin/godmode/request/$id/revert',
      {},
      'Rückgängig gemacht. Das Update erreicht die App in wenigen Minuten.');

  /// Bild hochladen (JPG/PNG/WebP, max. 3,5 MB). Liefert den Speicherpfad.
  static Future<String?> uploadImage(Uint8List bytes, String mime) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/godmode/attachment',
        role: _role,
        body: {'mime': mime, 'data': base64Encode(bytes)},
        timeout: const Duration(seconds: 60),
      );
      final p = data['path'];
      return p is String && p.isNotEmpty ? p : null;
    } catch (e) {
      if (kDebugMode) debugPrint('werkstatt.upload: $e');
      return null;
    }
  }

  /// Vorschau- oder Anhangsbild laden (privat, nur mit Admin-Zugang).
  static Future<Uint8List?> loadImage(String path) async {
    try {
      final res = await AdminApiClient.instance.getRaw(
        '/api/admin/godmode/attachment?path=${Uri.encodeQueryComponent(path)}',
        role: _role,
        timeout: const Duration(seconds: 30),
      );
      if (res.statusCode != 200) return null;
      return res.bodyBytes;
    } catch (e) {
      if (kDebugMode) debugPrint('werkstatt.loadImage: $e');
      return null;
    }
  }

  static Future<List<WerkstattRegel>> rules() async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/godmode/rules', role: _role);
      final list = data['rules'];
      if (list is! List) return const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map((m) => WerkstattRegel('${m['id']}', '${m['rule'] ?? ''}'))
          .where((r) => r.rule.isNotEmpty)
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('werkstatt.rules: $e');
      return const [];
    }
  }

  static Future<WerkstattErgebnis> addRule(String rule) =>
      _action('/api/admin/godmode/rules', {'rule': rule}, 'Regel gespeichert.');

  static Future<bool> deleteRule(String id) async {
    try {
      await AdminApiClient.instance
          .deleteJson('/api/admin/godmode/rules/$id', role: _role);
      return true;
    } catch (_) {
      return false;
    }
  }
}
