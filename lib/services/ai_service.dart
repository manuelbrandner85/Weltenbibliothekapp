import 'dart:convert';
import 'dart:typed_data';
import '../config/api_config.dart';
import 'image_analysis_service.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

/// 🤖 KI-SERVICE für Weltenbibliothek
/// Nutzt Cloudflare AI Workers für echte KI-Analyse
class AIService {
  static final String _workerUrl = ApiConfig.aiApiUrl;

  /// 📸 BILD-FORENSIK mit echter KI (delegiert an ImageAnalysisService v2)
  ///
  /// Nutzt Hugging Face API (kostenlos) für echte KI-Analyse:
  /// - Bildklassifikation (google/vit-base-patch16-224)
  /// - KI/Deep-Fake Erkennung (umm-maybe/AI-image-detector)
  /// - Bildbeschreibung (Salesforce/blip-image-captioning-base)
  /// - Lokale EXIF + Byte-Forensik (immer verfügbar)
  static Future<Map<String, dynamic>> analyzeImage(String base64Image) async {
    // 🤖 ECHTE FORENSISCHE ANALYSE (keine Fake-Daten!)
    // Jedes Bild wird individuell analysiert

    try {
      // Base64 → Bytes → ImageAnalysisService (mit HF API + lokaler Forensik)
      final bytes = Uint8List.fromList(base64.decode(base64Image));
      return await ImageAnalysisService.analyzeImage(bytes);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Forensische Analyse fehlgeschlagen: $e');
      return _fallbackImageAnalysis();
    }
  }

  /// 🕸️ NETZWERK-ANALYSE mit KI
  ///
  /// Analysiert Macht-Netzwerke und Verbindungen
  static Future<Map<String, dynamic>> analyzeNetwork(String entity) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_workerUrl/ai/network'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'entity': entity,
              'depth': 3, // 3 Ebenen tief
              'focus': 'power_structure',
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Netzwerk-Analyse fehlgeschlagen');
      }
    } catch (e) {
      return _fallbackNetworkAnalysis(entity);
    }
  }

  /// 📊 EVENT-VORHERSAGE mit KI
  ///
  /// Nutzt historische Muster für Trend-Vorhersagen
  static Future<List<Map<String, dynamic>>> predictEvents(
      String category) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_workerUrl/ai/predict'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'category': category,
              'timeframe': '2024-2026',
              'perspective': 'alternative',
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['predictions']);
      } else {
        throw Exception('Vorhersage fehlgeschlagen');
      }
    } catch (e) {
      return _fallbackEventPredictions(category);
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // FALLBACK-FUNKTIONEN (wenn Worker nicht erreichbar)
  // ═══════════════════════════════════════════════════════════════════

  static Map<String, dynamic> _fallbackImageAnalysis() {
    return {
      'overallVerdict': 'ANALYSE NICHT MÖGLICH',
      'manipulationScore': 0,
      'confidence': 0,
      'evidence': ['⚠️ Bildanalyse konnte nicht durchgeführt werden'],
      'warnings': [
        'Das Bildformat wird nicht unterstützt oder die Datei ist beschädigt',
        'Bitte verwenden Sie JPEG oder PNG Formate'
      ],
      'isLocalFallback': true,
      'isRealAI': false,
      'tests': {},
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  static Map<String, dynamic> _fallbackNetworkAnalysis(String entity) {
    return {
      'nodes': [
        {'id': entity, 'type': 'center', 'influence': 100},
      ],
      'connections': [],
      'isLocalFallback': true,
    };
  }

  static List<Map<String, dynamic>> _fallbackEventPredictions(String category) {
    return [
      {
        'title': 'Offline-Modus',
        'probability': 0,
        'description': 'KI-Worker nicht erreichbar',
      }
    ];
  }
}
