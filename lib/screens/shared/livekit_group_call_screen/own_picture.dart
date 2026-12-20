part of '../livekit_group_call_screen.dart';

/// Choose an own picture (gallery or camera) and show it to everybody in
/// the live, or stop showing it.
Future<void> _showOwnPictureSheet(
  BuildContext context,
  LiveKitCallService svc,
  String world,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  void say(String text, {Duration? time}) => messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      duration: time ?? const Duration(seconds: 4),
      behavior: SnackBarBehavior.floating,
    ));

  if (!LiveStageService.instance.mayDraw) {
    say('Gerade zeigen nur die Gäste auf der Bühne Bilder. Heb die Hand, '
        'dann kann dich die Leitung auf die Bühne holen.');
    return;
  }
  final accent = WbDesign.accent(world);
  final showing = svc.ownPicture != null;
  Widget row(BuildContext ctx, IconData icon, String text, String value) =>
      ListTile(
        leading: Icon(icon, color: accent),
        title: Text(text, style: const TextStyle(color: Colors.white)),
        onTap: () => Navigator.pop(ctx, value),
      );
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: WbDesign.surface(world),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 2),
            child: Text('Eigenes Bild zeigen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Text('Alle im Live sehen es groß statt deines Profilbilds.',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
          ),
          row(ctx, Icons.photo_library, 'Bild aus der Galerie', 'gallery'),
          row(ctx, Icons.photo_camera, 'Foto aufnehmen', 'camera'),
          if (showing)
            row(ctx, Icons.close_rounded, 'Bild nicht mehr zeigen', 'stop'),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'stop') {
    svc.stopPicture();
    return;
  }
  try {
    final file = await pickChatImage(
      context,
      source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
      maxSide: 1600,
      quality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      say('Das Bild ist größer als 5 MB. Bitte nimm ein kleineres.');
      return;
    }
    say('Bild wird geladen …', time: const Duration(seconds: 30));
    final res = await CloudflareApiService().uploadFile(
      fileBytes: bytes,
      fileName: file.name,
      contentType: 'image/jpeg',
      type: 'image',
      userId: svc.room?.localParticipant?.identity ?? '',
    );
    final problem = svc.showPicture('${res['url'] ?? res['media_url'] ?? ''}');
    if (problem == null) {
      messenger?.hideCurrentSnackBar();
    } else {
      say(problem);
    }
  } catch (e) {
    if (kDebugMode) debugPrint('live picture failed: $e');
    say('Das Bild konnte nicht gezeigt werden. Bitte versuche es noch einmal.');
  }
}
