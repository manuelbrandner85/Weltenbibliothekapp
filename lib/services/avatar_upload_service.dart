/// 👤 AVATAR UPLOAD SERVICE
/// Handles avatar image selection, upload, and storage
///
/// Features:
/// - Image picker integration
/// - Image compression
/// - Upload to Cloudflare R2
/// - Local caching
/// - Avatar management
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:io' if (dart.library.html) '../stubs/dart_io_stub.dart';
import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/api_config.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import 'upload_auth.dart';

/// Exception mit nutzerlesbarer deutscher Fehlermeldung. Wird von
/// [AvatarUploadService.uploadAvatarOrThrow] geworfen — Caller kann den Text
/// 1:1 im Error-Dialog anzeigen.
class AvatarUploadException implements Exception {
  final String message;
  AvatarUploadException(this.message);
  @override
  String toString() => message;
}

class AvatarUploadService {
  static const String _avatarKeyPrefix = 'user_avatar_';

  final ImagePicker _picker = ImagePicker();

  /// Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    if (kIsWeb) return null;
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        if (kDebugMode) {
          debugPrint('🖼️ Image picked: ${image.path}');
        }
        return File(image.path);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error picking image: $e');
      }
      return null;
    }
  }

  /// Pick image from camera
  Future<File?> pickImageFromCamera() async {
    if (kIsWeb) return null;
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        if (kDebugMode) {
          debugPrint('📸 Photo taken: ${image.path}');
        }
        return File(image.path);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error taking photo: $e');
      }
      return null;
    }
  }

  /// Upload avatar to Cloudflare R2 — Legacy-API mit null-Return bei Fehler.
  /// Bestehende Caller erwarten `String?`. Backward-compatible.
  /// Für Error-Dialogs lieber [uploadAvatarOrThrow] nutzen.
  Future<String?> uploadAvatar(File imageFile, String userId) async {
    try {
      return await uploadAvatarOrThrow(imageFile, userId);
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ uploadAvatar swallowed: $e');
      return null;
    }
  }

  /// Upload avatar direkt zu Supabase Storage (Bucket: avatars).
  /// Pfad: {userId}/avatar.jpg — upsert:true ersetzt automatisch das alte Bild.
  /// Speichert die öffentliche URL in profiles.avatar_url.
  Future<String> uploadAvatarOrThrow(File imageFile, String userId) async {
    if (kDebugMode) {
      debugPrint('⬆️ Uploading avatar for user $userId to Supabase Storage...');
    }

    try {
      final client = Supabase.instance.client;

      // InvisibleAuth-Fallback: ohne echte Supabase-Session kann der Client
      // nicht direkt in Storage schreiben (RLS). Dann laeuft der Upload ueber
      // den Worker (/api/avatar/upload, service-role) der auch InvisibleAuth-
      // IDs (legacy_user_id) korrekt in profiles.avatar_url patcht.
      if (client.auth.currentUser == null) {
        return await _uploadViaWorker(imageFile, userId);
      }

      final bytes = await imageFile.readAsBytes();
      // Dateiendung aus Pfad ermitteln, fallback auf jpg
      final ext = imageFile.path.split('.').last.toLowerCase();
      final safeExt =
          ['jpg', 'jpeg', 'png', 'webp'].contains(ext) ? ext : 'jpg';
      final storagePath = '$userId/avatar.$safeExt';
      final mimeType = safeExt == 'png' ? 'image/png' : 'image/jpeg';

      // Altes Bild mit upsert:true überschreiben (gleicher Pfad)
      await client.storage.from('avatars').uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(upsert: true, contentType: mimeType),
          );

      // Cache-Buster damit der Browser/App-Cache das neue Bild lädt
      final publicUrl =
          client.storage.from('avatars').getPublicUrl(storagePath);
      final avatarUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      // profiles.avatar_url in Supabase DB aktualisieren
      await client
          .from('profiles')
          .update({'avatar_url': publicUrl}).eq('id', userId);

      await saveAvatarUrl(userId, avatarUrl);
      if (kDebugMode) debugPrint('✅ Avatar uploaded: $avatarUrl');
      return avatarUrl;
    } on AvatarUploadException {
      rethrow;
    } on StorageException catch (e) {
      if (kDebugMode) debugPrint('❌ Supabase Storage error: $e');
      if (e.statusCode == '413') {
        throw AvatarUploadException('Bild zu groß. Bitte kleineres wählen.');
      }
      throw AvatarUploadException('Upload fehlgeschlagen: ${e.message}');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error uploading avatar: $e');
      throw AvatarUploadException(
        'Verbindung fehlgeschlagen. Bitte erneut versuchen.',
      );
    }
  }

  /// Worker-Upload-Pfad fuer InvisibleAuth-User (keine Supabase-Session).
  /// Postet das Bild an /api/avatar/upload (service-role serverseitig).
  Future<String> _uploadViaWorker(File imageFile, String userId) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final ext = imageFile.path.split('.').last.toLowerCase();
      final safeExt =
          ['jpg', 'jpeg', 'png', 'webp'].contains(ext) ? ext : 'jpg';
      final uri = Uri.parse('${ApiConfig.workerUrl}/api/avatar/upload');
      final request = http.MultipartRequest('POST', uri);
      // The worker saves the picture for this sign-in only.
      request.headers.addAll(await identityHeaders());
      request.fields['userId'] = userId;
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: 'avatar.$safeExt',
      ));
      final streamed =
          await request.send().timeout(const Duration(seconds: 30));
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode != 200) {
        throw AvatarUploadException(
            'Upload fehlgeschlagen (${res.statusCode}).');
      }
      final data = json.decode(res.body) as Map<String, dynamic>;
      final url =
          (data['avatar_url'] ?? data['media_url'] ?? data['url'])?.toString();
      if (url == null || url.isEmpty) {
        throw AvatarUploadException('Server lieferte keine Bild-URL.');
      }
      final avatarUrl = '$url?t=${DateTime.now().millisecondsSinceEpoch}';
      await saveAvatarUrl(userId, avatarUrl);
      if (kDebugMode) debugPrint('✅ Avatar via Worker uploaded: $avatarUrl');
      return avatarUrl;
    } on AvatarUploadException {
      rethrow;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Worker avatar upload error: $e');
      throw AvatarUploadException(
        'Verbindung fehlgeschlagen. Bitte erneut versuchen.',
      );
    }
  }

  /// Save avatar URL to local storage
  Future<void> saveAvatarUrl(String userId, String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_avatarKeyPrefix$userId', url);

      if (kDebugMode) {
        debugPrint('💾 Avatar URL saved locally');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error saving avatar URL: $e');
      }
    }
  }

  /// Get avatar URL from local storage
  Future<String?> getAvatarUrl(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('$_avatarKeyPrefix$userId');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error getting avatar URL: $e');
      }
      return null;
    }
  }

  /// Delete avatar aus Supabase Storage + profiles.avatar_url leeren.
  Future<bool> deleteAvatar(String userId) async {
    try {
      if (kDebugMode) debugPrint('🗑️ Deleting avatar for user $userId...');
      final client = Supabase.instance.client;
      // Alle gängigen Endungen versuchen
      for (final ext in ['jpg', 'jpeg', 'png', 'webp']) {
        try {
          await client.storage.from('avatars').remove(['$userId/avatar.$ext']);
        } catch (e) {
          if (kDebugMode)
            debugPrint('avatar_upload_service: silent catch -> $e');
        }
      }
      await client
          .from('profiles')
          .update({'avatar_url': null}).eq('id', userId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_avatarKeyPrefix$userId');
      if (kDebugMode) debugPrint('✅ Avatar deleted');
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error deleting avatar: $e');
      return false;
    }
  }

  /// Show image source selection dialog
  static Future<ImageSource?> showImageSourceDialog(
      BuildContext context) async {
    return showDialog<ImageSource>(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('Profilbild auswählen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galerie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  /// Avatar widget with cached image
  static Widget avatarWidget({
    String? avatarUrl,
    required String userName,
    double size = 40,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[300],
        ),
        child: avatarUrl != null && avatarUrl.isNotEmpty
            ? ClipOval(
                child: CachedNetworkImage(
                  imageUrl: avatarUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const WBLoading(),
                  errorWidget: (context, url, error) => Icon(
                    Icons.person,
                    size: size * 0.6,
                    color: Colors.grey[600],
                  ),
                ),
              )
            : Icon(
                Icons.person,
                size: size * 0.6,
                color: Colors.grey[600],
              ),
      ),
    );
  }
}
