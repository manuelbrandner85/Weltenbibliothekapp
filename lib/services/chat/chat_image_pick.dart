// Picks a picture for a chat message from the gallery or the camera.
//
// The app declares the CAMERA permission (live video), so Android refuses the
// camera intent until the permission is granted: ask first, explain plainly
// when it is refused.

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// Returns the picked picture or null (cancelled, refused or failed).
Future<XFile?> pickChatImage(
  BuildContext context, {
  ImageSource source = ImageSource.gallery,
  double maxSide = 1280,
  int quality = 75,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (source == ImageSource.camera) {
    var status = await Permission.camera.status;
    if (!status.isGranted) status = await Permission.camera.request();
    if (!status.isGranted) {
      messenger?.showSnackBar(SnackBar(
        content: const Text(
            'Ohne Kamera-Erlaubnis kann kein Foto aufgenommen werden.'),
        action: status.isPermanentlyDenied
            ? const SnackBarAction(
                label: 'Einstellungen', onPressed: openAppSettings)
            : null,
      ));
      return null;
    }
  }
  try {
    return await ImagePicker().pickImage(
      source: source,
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: quality,
    );
  } catch (_) {
    messenger?.showSnackBar(SnackBar(
      content: Text(source == ImageSource.camera
          ? 'Die Kamera ließ sich nicht öffnen.'
          : 'Die Galerie ließ sich nicht öffnen.'),
    ));
    return null;
  }
}
