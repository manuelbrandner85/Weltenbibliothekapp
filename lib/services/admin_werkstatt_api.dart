part of 'world_admin_service.dart';

/// Workshop: modules, tools and their contents.
extension AdminWerkstattApi on WorldAdminService {
  // ════════════════════════════════════════════════════════════
  // v128 (Task 3): MODUL-WERKSTATT (KI-gestuetzte Modul-Erstellung)
  // ════════════════════════════════════════════════════════════

  /// Liefert 3-5 KI-Themenvorschlaege fuer ein Welt-Modul.
  /// [hint] kann leer sein -> KI schlaegt frei vor.
  static Future<List<String>> getModuleTopicSuggestions({
    required String world,
    String hint = '',
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/topics',
        body: {'world': world, 'hint': hint},
      );
      final list = (data['suggestions'] as List?) ?? const [];
      return list.map((e) => e.toString()).toList();
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint(
            'getModuleTopicSuggestions: ${e.statusCode} ${e.bodySnippet}');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('getModuleTopicSuggestions: $e');
      return const [];
    }
  }

  /// Generiert ein vollstaendiges Modul (title/subtitle/branch/theory/case/exercise/xp).
  /// Returns Map oder null bei Fehler.
  static Future<Map<String, dynamic>?> generateModule({
    required String world,
    required String topic,
    String? branch,
    bool newTheme = false,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/generate',
        body: {
          'world': world,
          'topic': topic,
          if (branch != null && branch.isNotEmpty) 'branch': branch,
          if (newTheme) 'new_theme': true,
        },
        timeout: const Duration(seconds: 45),
      );
      return (data['module'] as Map?)?.cast<String, dynamic>();
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('generateModule: ${e.statusCode} ${e.bodySnippet}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('generateModule: $e');
      return null;
    }
  }

  /// Erweitert/verbessert ein bestehendes Modul via KI.
  static Future<Map<String, dynamic>?> expandModule({
    required String world,
    required Map<String, dynamic> current,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/expand',
        body: {'world': world, 'current': current},
        timeout: const Duration(seconds: 45),
      );
      return (data['module'] as Map?)?.cast<String, dynamic>();
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('expandModule: ${e.statusCode} ${e.bodySnippet}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('expandModule: $e');
      return null;
    }
  }

  /// Speichert ein neues oder bestehendes Modul.
  /// [editCode] = vorhandener module_code zum Editieren, sonst null = neu.
  /// Returns Map mit { success, module_code, action, errors? }.
  static Future<Map<String, dynamic>> saveModule({
    required String world,
    required Map<String, dynamic> module,
    String? editCode,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/save',
        body: {
          'world': world,
          'module': module,
          if (editCode != null && editCode.isNotEmpty) 'edit_code': editCode,
        },
        // Prueft jede Quelle und ergaenzt fehlende Testfragen.
        timeout: const Duration(seconds: 60),
      );
      return Map<String, dynamic>.from(data);
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('saveModule: ${e.statusCode} ${e.bodySnippet}');
      }
      return {
        'success': false,
        'errors': [e.grund]
      };
    } catch (e) {
      if (kDebugMode) debugPrint('saveModule: $e');
      return {
        'success': false,
        'errors': [e.toString()]
      };
    }
  }

  /// Liefert alle Module einer Welt fuer die Edit-Ansicht (inkl. theory_content).
  static Future<List<Map<String, dynamic>>> listWorkshopModules({
    required String world,
  }) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/module-workshop/list?world=$world');
      final list = (data['modules'] as List?) ?? const [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('listWorkshopModules: ${e.statusCode} ${e.bodySnippet}');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('listWorkshopModules: $e');
      return const [];
    }
  }

  /// W2: Loescht ein Modul endgueltig (nur Root-Admin serverseitig).
  static Future<bool> deleteWorkshopModule({
    required String world,
    required String moduleCode,
  }) async {
    try {
      final data = await AdminApiClient.instance.deleteJson(
        '/api/admin/module-workshop/module?world=$world&code=${Uri.encodeQueryComponent(moduleCode)}',
      );
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('deleteWorkshopModule: $e');
      return false;
    }
  }

  /// W2: Speichert eine neue Reihenfolge (branch_order) fuer mehrere Module.
  static Future<bool> reorderWorkshopModules({
    required String world,
    required List<Map<String, dynamic>> order, // [{module_code, branch_order}]
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/reorder',
        body: {'world': world, 'order': order},
      );
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('reorderWorkshopModules: $e');
      return false;
    }
  }

  /// W3: Generiert ein Cover-Bild per KI. Returns cover_image_url.
  static Future<String?> generateModuleCover({
    required String world,
    required String title,
    String? hint,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/cover',
        body: {'world': world, 'title': title, if (hint != null) 'hint': hint},
        timeout: const Duration(seconds: 45),
      );
      if (data['success'] == true) return data['cover_image_url'] as String?;
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('generateModuleCover: $e');
      return null;
    }
  }

  /// W5: Anzahl vorhandener Versions-Snapshots fuer ein Modul.
  static Future<int> getModuleVersionCount({
    required String world,
    required String moduleCode,
  }) async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/module-workshop/versions?world=$world&code=${Uri.encodeQueryComponent(moduleCode)}',
      );
      final list = (data['versions'] as List?) ?? const [];
      return list.length;
    } catch (e) {
      if (kDebugMode) debugPrint('getModuleVersionCount: $e');
      return 0;
    }
  }

  /// W5: Stellt die letzte Version eines Moduls wieder her.
  static Future<bool> undoModule({
    required String world,
    required String moduleCode,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/undo',
        body: {'world': world, 'code': moduleCode},
      );
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('undoModule: $e');
      return false;
    }
  }

  /// W4: Uebersetzt ein Modul in eine Zielsprache. Returns uebersetztes Modul.
  static Future<Map<String, dynamic>?> translateModule({
    required Map<String, dynamic> module,
    required String targetLang,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/translate',
        body: {'module': module, 'target_lang': targetLang},
        timeout: const Duration(seconds: 45),
      );
      if (data['success'] == true && data['module'] != null) {
        return Map<String, dynamic>.from(data['module'] as Map);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('translateModule: $e');
      return null;
    }
  }

  /// W7: Liest die Auto-Scan-Konfiguration ({enabled, worlds}).
  static Future<Map<String, dynamic>?> getScanConfig() async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/module-workshop/scan-config');
      if (data['config'] != null) {
        return Map<String, dynamic>.from(data['config'] as Map);
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('getScanConfig: $e');
      return null;
    }
  }

  /// W7: Setzt die Auto-Scan-Konfiguration.
  static Future<bool> setScanConfig(
      {bool? enabled, List<String>? worlds}) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/scan-config',
        body: {
          if (enabled != null) 'enabled': enabled,
          if (worlds != null) 'worlds': worlds,
        },
      );
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('setScanConfig: $e');
      return false;
    }
  }

  // ── Modul-Werkstatt-Automatik (Vorschlaege A/B/C/D) ─────────────────

  /// Startet einen manuellen Scan: KI analysiert den Modul-Bestand und
  /// erzeugt Vorschlaege (neue Module / Verbesserungen / Qualitaets-Findings).
  /// [modes] = Teilmenge von ['new','improve','quality'].
  /// Returns Map { success, created: { new, improve, quality } } oder null.
  static Future<Map<String, dynamic>?> scanModuleSuggestions({
    required String world,
    required List<String> modes,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/scan',
        body: {'world': world, 'modes': modes},
        timeout: const Duration(seconds: 180),
      );
      return Map<String, dynamic>.from(data);
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('scanModuleSuggestions: ${e.statusCode} ${e.bodySnippet}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('scanModuleSuggestions: $e');
      return null;
    }
  }

  /// Liefert offene (oder beliebige) Modul-Vorschlaege einer Welt.
  static Future<List<Map<String, dynamic>>> getModuleSuggestions({
    required String world,
    String status = 'pending',
  }) async {
    try {
      final data = await AdminApiClient.instance.getJson(
          '/api/admin/module-workshop/suggestions?world=$world&status=$status');
      final list = (data['suggestions'] as List?) ?? const [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('getModuleSuggestions: ${e.statusCode} ${e.bodySnippet}');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('getModuleSuggestions: $e');
      return const [];
    }
  }

  /// Nimmt einen Vorschlag an (Root-Admin only). Bei new/improve wird das
  /// Modul live geschrieben, bei quality wird das Finding als erledigt markiert.
  static Future<Map<String, dynamic>> acceptModuleSuggestion(String id) async {
    try {
      final data = await AdminApiClient.instance
          .postJson('/api/admin/module-workshop/suggestions/$id/accept',
              // Fehlende Texte und Quellen werden dabei ergaenzt.
              timeout: const Duration(seconds: 120));
      return Map<String, dynamic>.from(data);
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('acceptModuleSuggestion: ${e.statusCode} ${e.bodySnippet}');
      }
      return {'success': false, 'error': e.grund};
    } catch (e) {
      if (kDebugMode) debugPrint('acceptModuleSuggestion: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Lehnt einen Vorschlag ab.
  static Future<bool> rejectModuleSuggestion(String id) async {
    try {
      await AdminApiClient.instance
          .postJson('/api/admin/module-workshop/suggestions/$id/reject');
      return true;
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('rejectModuleSuggestion: ${e.statusCode} ${e.bodySnippet}');
      }
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('rejectModuleSuggestion: $e');
      return false;
    }
  }

  // ── Tool-Werkstatt (T1-T4) ─────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getTools(String world) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/tools?world=$world');
      return ((data['tools'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('getTools: $e');
      return const [];
    }
  }

  static Future<bool> saveTool(Map<String, dynamic> tool) async {
    try {
      final data = await AdminApiClient.instance
          .postJson('/api/admin/tools', body: tool);
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('saveTool: $e');
      return false;
    }
  }

  static Future<bool> deleteTool(String id) async {
    try {
      final data =
          await AdminApiClient.instance.deleteJson('/api/admin/tools?id=$id');
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('deleteTool: $e');
      return false;
    }
  }

  /// KI-Vorschlag im Erstellen/Aendern-Formular: {title, description}.
  static Future<Map<String, dynamic>?> getToolIdea({
    required String world,
    required String mode, // 'new' | 'extend'
    String? target,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/tools/idea',
        body: {
          'world': world,
          'mode': mode,
          if (target != null) 'target': target
        },
        timeout: const Duration(seconds: 30),
      );
      if (data['success'] == true) return data;
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('getToolIdea: $e');
      return null;
    }
  }

  /// Batch2b: KI-Komplett-Spezifikation aus einem Stichwort/Titel generieren
  /// (Zweck, Eingaben, Logik, UI, Beispiel, Edge-Cases). Liefert Markdown.
  static Future<String?> toolSpec({
    required String world,
    required String title,
    String? template,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/tool-spec',
        body: {
          'world': world,
          'title': title,
          if (template != null && template.isNotEmpty) 'template': template,
        },
        timeout: const Duration(seconds: 45),
      );
      final spec = data['spec'];
      return (spec is String && spec.isNotEmpty) ? spec : null;
    } catch (e) {
      if (kDebugMode) debugPrint('toolSpec: $e');
      return null;
    }
  }

  /// Anzahl neuer Vorschlaege oder der Grund, warum keine kamen.
  static Future<Object> scanTools(String world) async {
    try {
      final data = await AdminApiClient.instance.postJson(
          '/api/admin/tools/scan',
          body: {'world': world},
          timeout: const Duration(seconds: 120));
      return (data['created'] as num?)?.toInt() ?? 0;
    } on AdminApiException catch (e) {
      return e.grund;
    } catch (e) {
      if (kDebugMode) debugPrint('scanTools: $e');
      return 'Die Antwort des Servers war nicht lesbar. Bitte nochmal versuchen.';
    }
  }

  static Future<List<Map<String, dynamic>>> getToolSuggestions(
      String world) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/tools/suggestions?world=$world');
      return ((data['suggestions'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('getToolSuggestions: $e');
      return const [];
    }
  }

  static Future<Map<String, dynamic>> acceptToolSuggestion(String id) async {
    try {
      final data = await AdminApiClient.instance.postJson(
          '/api/admin/tools/suggestions/$id/accept',
          body: {},
          timeout: const Duration(seconds: 45));
      return Map<String, dynamic>.from(data);
    } on AdminApiException catch (e) {
      return {'success': false, 'error': e.grund};
    } catch (e) {
      if (kDebugMode) debugPrint('acceptToolSuggestion: $e');
      return {'success': false};
    }
  }

  static Future<bool> rejectToolSuggestion(String id) async {
    try {
      final data = await AdminApiClient.instance
          .postJson('/api/admin/tools/suggestions/$id/reject', body: {});
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('rejectToolSuggestion: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getToolRequests(
      String world) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/tools/requests?world=$world');
      return ((data['requests'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('getToolRequests: $e');
      return const [];
    }
  }

  /// Stellt eine Tool-Anfrage (LOGIK-Modul) -> GitHub-Issue-Bruecke.
  /// Returns Map { success, auto_created, issue_url?, prefill_url? }.
  static Future<Map<String, dynamic>> requestTool({
    required String title,
    required String description,
    String? world,
    String mode = 'new', // 'new' | 'extend'
    String? target, // bei extend: Name des bestehenden Tools
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/module-workshop/tool-request',
        body: {
          'title': title,
          'description': description,
          if (world != null) 'world': world,
          'mode': mode,
          if (target != null && target.isNotEmpty) 'target': target,
        },
        // KI-Spec + Issue-Erstellung dauert laenger als die Standard-12s.
        timeout: const Duration(seconds: 35),
      );
      return Map<String, dynamic>.from(data);
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('requestTool: ${e.statusCode} ${e.bodySnippet}');
      }
      return {'success': false, 'error': e.grund};
    } catch (e) {
      if (kDebugMode) debugPrint('requestTool: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ── Tool-Freigaben (Root-Admin gibt Admin-Anfragen frei) ──────────────
  /// Offene Tool-Bau-/Erweiterungs-Anfragen einfacher Admins (pending_approval).
  /// Nur fuer Root-Admin sinnvoll.
  static Future<List<Map<String, dynamic>>> getToolApprovals(
      String world) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/tools/approvals?world=$world');
      return ((data['approvals'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('getToolApprovals: $e');
      return const [];
    }
  }

  /// Root-Admin gibt eine Admin-Anfrage frei -> Issue + Auto-Build.
  static Future<Map<String, dynamic>> approveToolRequest(String id) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/tools/approvals/$id/approve',
        body: {},
        timeout: const Duration(seconds: 30),
      );
      return Map<String, dynamic>.from(data);
    } on AdminApiException catch (e) {
      return {'success': false, 'error': e.grund};
    } catch (e) {
      if (kDebugMode) debugPrint('approveToolRequest: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Root-Admin lehnt eine Admin-Anfrage ab.
  static Future<Map<String, dynamic>> rejectToolRequest(String id) async {
    try {
      final data = await AdminApiClient.instance
          .postJson('/api/admin/tools/approvals/$id/reject', body: {});
      return Map<String, dynamic>.from(data);
    } catch (e) {
      if (kDebugMode) debugPrint('rejectToolRequest: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ── Inhalte-Verwaltung (Materie/Energie Tool-Inhalte) ─────────────────
  static Future<List<Map<String, dynamic>>> getContentTables(
      String world) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/content/tables?world=$world');
      final list = (data['tables'] as List?) ?? const [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      if (kDebugMode) debugPrint('getContentTables: $e');
      return const [];
    }
  }

  static Future<Map<String, dynamic>> getContentRows({
    required String world,
    required String table,
  }) async {
    try {
      final data = await AdminApiClient.instance
          .getJson('/api/admin/content/rows?world=$world&table=$table');
      return {
        'rows': ((data['rows'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        'columns': ((data['columns'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
      };
    } catch (e) {
      if (kDebugMode) debugPrint('getContentRows: $e');
      return {'rows': <Map<String, dynamic>>[], 'columns': <String>[]};
    }
  }

  static Future<bool> saveContentRow({
    required String world,
    required String table,
    required Map<String, dynamic> row,
    dynamic id,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/content/row',
        body: {
          'world': world,
          'table': table,
          'row': row,
          if (id != null) 'id': id,
        },
      );
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('saveContentRow: $e');
      return false;
    }
  }

  static Future<bool> deleteContentRow({
    required String world,
    required String table,
    required dynamic id,
  }) async {
    try {
      final data = await AdminApiClient.instance.deleteJson(
          '/api/admin/content/row?world=$world&table=$table&id=${Uri.encodeQueryComponent('$id')}');
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('deleteContentRow: $e');
      return false;
    }
  }
}
