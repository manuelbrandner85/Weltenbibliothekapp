// Long press on a map sends a live pin. Whoever has the map open sees it for
// five minutes.
// Shared by the Materie and Energie maps.

import 'dart:ui' show FontFeature;

import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/live_map_pins_service.dart';

Future<void> kartenLivePinSenden(BuildContext context, LatLng latlng,
    {required WBWorld world,
    required Color accent,
    required Color flaeche}) async {
  final controller = TextEditingController();
  final messenger = ScaffoldMessenger.of(context);
  final user = Supabase.instance.client.auth.currentUser;
  final userMeta = user?.userMetadata ?? const {};
  final authorName = (userMeta['username'] as String?) ??
      (userMeta['display_name'] as String?) ??
      user?.email?.split('@').first ??
      'Anonym';
  final avatarUrl = userMeta['avatar_url'] as String?;

  final result = await showModalBottomSheet<String?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: flaeche,
    shape: const WBSlabShape(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(ctx).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 4,
            alignment: Alignment.center,
            decoration: WBBoxDecoration(
              world: world,
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.location_on, color: accent, size: 22),
              const SizedBox(width: 8),
              const Text(
                'Live-Pin senden',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${latlng.latitude.toStringAsFixed(4)}°, ${latlng.longitude.toStringAsFixed(4)}°  ·  Verschwindet nach 5 Min',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 14,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: 80,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Was willst du markieren? (optional)',
              hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
              filled: true,
              fillColor: accent.withValues(alpha: 0.06),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.25)),
              ),
              focusedBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: accent, width: 1.5),
              ),
              enabledBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: accent.withValues(alpha: 0.25)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, null),
                  child: Text(
                    'Abbrechen',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                  icon: const Icon(Icons.send, size: 18),
                  label: const Text('Pin senden'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  if (result == null || !context.mounted) return;

  final gesendet = await LiveMapPinsService.instance.sendPin(
    world: world.name,
    lat: latlng.latitude,
    lon: latlng.longitude,
    label: result,
    authorName: authorName,
    authorAvatarUrl: avatarUrl,
  );
  if (context.mounted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(gesendet
            ? 'Live-Pin gesendet. Wer die Karte gerade offen hat, sieht ihn.'
            : 'Der Live-Pin wurde nicht gesendet. Bitte versuche es noch '
                'einmal.'),
        backgroundColor: gesendet ? accent : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
