import '../config/api_config.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:io' if (dart.library.html) '../stubs/dart_io_stub.dart';

/// 🛠️ Gruppen-Tools Service
/// Verbindung zu Cloudflare Worker API für alle 18 Tools
/// (Migrated to community-api as fallback)
class GroupToolsService {
  static const String _baseUrl = '${ApiConfig.workerUrl}/api/tools';

  // ========================================
  // 🔮 ENERGIE-WELT TOOLS
  // ========================================

  /// 🧘 Meditation Sessions
  Future<List<Map<String, dynamic>>> getMeditationSessions({
    String roomId = 'meditation',
    int limit = 50,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/energie/meditation?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['sessions'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching meditation sessions: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createMeditationSession({
    required String roomId,
    required String userId,
    required int durationMinutes,
    List<String> participants = const [],
    String notes = '',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/energie/meditation'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'created_by': userId,
          'duration_minutes': durationMinutes,
          'participants': participants,
          'notes': notes,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['session_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating meditation session: $e $e');
      }
      return null;
    }
  }

  /// 🌙 Astrales Tagebuch
  Future<List<Map<String, dynamic>>> getAstralJournal({
    String roomId = 'astralreisen',
    int limit = 50,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/energie/astral?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['entries'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching astral journal: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createAstralEntry({
    required String roomId,
    required String userId,
    required String username,
    required String title,
    required String experience,
    List<String> techniques = const [],
    int successLevel = 3,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/energie/astral'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'title': title,
          'experience': experience,
          'techniques_used': techniques,
          'success_level': successLevel,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['entry_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating astral entry: $e $e');
      }
      return null;
    }
  }

  /// 💎 Chakra Scans
  Future<List<Map<String, dynamic>>> getChakraScans({
    String roomId = 'chakra',
    String? userId,
    int limit = 50,
  }) async {
    try {
      String url = '$_baseUrl/energie/chakra?room_id=$roomId&limit=$limit';
      if (userId != null) {
        url += '&user_id=$userId';
      }

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['scans'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching chakra scans: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createChakraScan({
    required String roomId,
    required String scannedUserId,
    required String scannedUsername,
    required String scannerUserId,
    required String scannerUsername,
    required Map<String, dynamic> scanData,
    List<String> blockages = const [],
    String recommendations = '',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/energie/chakra'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'scanned_user_id': scannedUserId,
          'scanned_username': scannedUsername,
          'scanner_user_id': scannerUserId,
          'scanner_username': scannerUsername,
          'scan_data': scanData,
          'blockages': blockages,
          'recommendations': recommendations,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['scan_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating chakra scan: $e $e');
      }
      return null;
    }
  }

  /// 💠 Kristall-Bibliothek
  Future<List<Map<String, dynamic>>> getCrystals({
    String roomId = 'kristalle',
    String? search,
    int limit = 100,
  }) async {
    try {
      String url = '$_baseUrl/energie/crystals?room_id=$roomId&limit=$limit';
      if (search != null && search.isNotEmpty) {
        url += '&search=${Uri.encodeQueryComponent(search)}';
      }

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['crystals'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching crystals: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> addCrystal({
    required String roomId,
    required String userId,
    required String username,
    required String crystalName,
    String crystalType = '',
    List<String> properties = const [],
    String uses = '',
    String imageUrl = '',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/energie/crystals'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'crystal_name': crystalName,
          'crystal_type': crystalType,
          'properties': properties,
          'uses': uses,
          'image_url': imageUrl,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['crystal_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error adding crystal: $e $e');
      }
      return null;
    }
  }

  /// 🎵 Frequenz-Sessions
  Future<List<Map<String, dynamic>>> getFrequencySessions({
    String roomId = 'frequenzen',
    int limit = 50,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/energie/frequency?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['sessions'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching frequency sessions: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createFrequencySession({
    required String roomId,
    required String userId,
    required String frequencyHz,
    required int durationMinutes,
    List<String> participants = const [],
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/energie/frequency'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'frequency_hz': frequencyHz,
          'duration_minutes': durationMinutes,
          'participants': participants,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['session_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating frequency session: $e $e');
      }
      return null;
    }
  }

  /// 💫 Traum-Tagebuch
  Future<List<Map<String, dynamic>>> getDreams({
    String roomId = 'traumarbeit',
    int limit = 50,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/energie/dreams?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['dreams'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching dreams: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createDream({
    required String roomId,
    required String userId,
    required String username,
    required String title,
    required String description,
    List<String> symbols = const [],
    bool lucid = false,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/energie/dreams'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'dream_title': title,
          'dream_description': description,
          'symbols': symbols,
          'lucid': lucid,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['dream_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating dream: $e $e');
      }
      return null;
    }
  }

  // ========================================
  // 🌍 MATERIE-WELT TOOLS
  // ========================================

  /// 🛸 UFO-Sichtungen
  Future<List<Map<String, dynamic>>> getUfoSightings({
    String roomId = 'ufos',
    int limit = 50,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/materie/ufos?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['sightings'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching UFO sightings: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createUfoSighting({
    required String roomId,
    required String userId,
    required String username,
    required String title,
    required String description,
    String objectType = 'light',
    int witnesses = 1,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/materie/ufos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'sighting_title': title,
          'sighting_description': description,
          'object_type': objectType,
          'witnesses': witnesses,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['sighting_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating UFO sighting: $e $e');
      }
      return null;
    }
  }

  /// 🏛️ Geschichte-Zeitleiste
  Future<List<Map<String, dynamic>>> getHistoryTimeline({
    String roomId = 'geschichte',
    int limit = 100,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/materie/history?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['events'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching history: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createHistoryEvent({
    required String roomId,
    required String userId,
    required String username,
    required String title,
    required String description,
    int? eventYear,
    String civilization = '',
    String category = '',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/materie/history'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'event_title': title,
          'event_description': description,
          'event_year': eventYear,
          'civilization': civilization,
          'category': category,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['event_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating history event: $e $e');
      }
      return null;
    }
  }

  /// 🎭 Geopolitik-Kartierung
  Future<List<Map<String, dynamic>>> getGeopoliticsEvents({
    String roomId = 'politik',
    int limit = 50,
  }) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/materie/geopolitics?room_id=$roomId&limit=$limit'),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['events'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error fetching geopolitics: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createGeopoliticsEvent({
    required String roomId,
    required String userId,
    required String username,
    required String title,
    required String description,
    List<String> tags = const [],
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/materie/geopolitics'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'event_title': title,
          'event_description': description,
          'tags': tags,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['event_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating geopolitics event: $e $e');
      }
      return null;
    }
  }

  /// 🏛️ Geschichte-Zeitleiste - GET
  Future<List<Map<String, dynamic>>> getHistoryEvents(
      {String roomId = 'geschichte', int limit = 50}) async {
    try {
      final response = await http
          .get(Uri.parse(
              '$_baseUrl/materie/history?room_id=$roomId&limit=$limit'))
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['events'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error loading history events: $e $e');
      }
      rethrow;
    }
  }

  /// 👁️ Verschwörungs-Netzwerk - GET
  Future<List<Map<String, dynamic>>> getConspiracyNetwork(
      {String roomId = 'verschwoerungen', int limit = 50}) async {
    try {
      final response = await http
          .get(Uri.parse(
              '$_baseUrl/materie/network?room_id=$roomId&limit=$limit'))
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['connections'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error loading conspiracy network: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createConspiracyConnection({
    required String roomId,
    required String userId,
    required String username,
    required String connectionTitle,
    required String connectionDescription,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/materie/network'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'connection_title': connectionTitle,
          'connection_description': connectionDescription,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['connection_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating conspiracy connection: $e $e');
      }
      return null;
    }
  }

  /// 🔬 Forschungs-Archiv - GET
  Future<List<Map<String, dynamic>>> getResearchArchive(
      {String roomId = 'technologie', int limit = 50}) async {
    try {
      final response = await http
          .get(Uri.parse(
              '$_baseUrl/materie/research?room_id=$roomId&limit=$limit'))
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['documents'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error loading research archive: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createResearchDocument({
    required String roomId,
    required String userId,
    required String username,
    required String documentTitle,
    required String documentDescription,
    String documentType = 'research',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/materie/research'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'document_title': documentTitle,
          'document_description': documentDescription,
          'document_type': documentType,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['document_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating research document: $e $e');
      }
      return null;
    }
  }

  /// 💚 Alternative Heilmethoden
  Future<List<Map<String, dynamic>>> getHealingMethods(
      {String roomId = 'gesundheit', int limit = 50}) async {
    try {
      final response = await http
          .get(Uri.parse(
              '$_baseUrl/materie/healing?room_id=$roomId&limit=$limit'))
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['methods'] ?? []);
      }
      throw Exception('HTTP ${response.statusCode}');
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      rethrow;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error loading healing methods: $e $e');
      }
      rethrow;
    }
  }

  Future<String?> createHealingMethod({
    required String roomId,
    required String userId,
    required String username,
    required String methodName,
    required String methodDescription,
    String category = 'alternative',
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/materie/healing'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'room_id': roomId,
          'user_id': userId,
          'username': username,
          'method_name': methodName,
          'method_description': methodDescription,
          'category': category,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Request Timeout (15s)');
        },
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['method_id'];
      }
      return null;
    } on SocketException {
      if (kDebugMode) {
        debugPrint('❌ Network error: Keine Internetverbindung');
      }
      return null;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Timeout: $e');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error creating healing method: $e $e');
      }
      return null;
    }
  }

  // ========================================
  // ✨ SPIRIT-WELT TOOLS
  // ========================================
  // Spirit-spezifische Gruppen-Tools werden ueber die Energie-Welt-
  // Methoden weiter oben abgebildet (Meditation, Astral, Chakra,
  // Kristalle, Frequenzen, Traeume). Eine eigene Spirit-Welt-Sektion
  // ist absichtlich leer -- spirituelle Gruppentools liegen in den
  // Energie-Methoden, kosmische/forschende Tools in der Materie-Sektion.
}
