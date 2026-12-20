// Live pins: a long press on the map or "Mein Punkt" in the menu. Whoever has
// the map open sees the pin for five minutes. Nothing is sent before the tap
// on "Pin senden".
// Shared by the Materie, Energie and Ursprung maps.

import 'dart:ui' show FontFeature;

import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/live_map_pins_service.dart';

/// Where the own live pin goes.
enum LivePunktWahl { standort, mitte }

/// The own position, rounded to two decimals (about one kilometre), so a pin
/// never points at a front door.
LatLng livePunktGerundet(double lat, double lng) => LatLng(
    double.parse(lat.toStringAsFixed(2)), double.parse(lng.toStringAsFixed(2)));

/// Explains who sees the pin and lets the user choose the place. Returns null
/// when the sheet is closed without a choice.
Future<LivePunktWahl?> kartenLivePunktWaehlen(BuildContext context,
        {required Color farbe, required Color flaeche}) =>
    showModalBottomSheet<LivePunktWahl>(
      context: context,
      isScrollControlled: true,
      backgroundColor: flaeche,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 20, bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Mein Live-Punkt',
                  style: TextStyle(
                      color: farbe, fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 6, 20, 8),
                child: Text(
                  'Alle, die diese Karte gerade offen haben, sehen den Punkt '
                  'mit deinem Namen. Nach fünf Minuten ist er weg. Er wandert '
                  'nicht mit dir mit.\n\n'
                  'Es wird noch nichts gesendet. Erst wählst du die Stelle, '
                  'dann bestätigst du.',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.45),
                ),
              ),
              ListTile(
                minVerticalPadding: 12,
                leading: Icon(Icons.my_location, color: farbe),
                title: const Text('Meinen Standort nehmen',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: const Text('Auf etwa einen Kilometer gerundet',
                    style: TextStyle(color: Colors.white60, fontSize: 14)),
                onTap: () => Navigator.pop(ctx, LivePunktWahl.standort),
              ),
              ListTile(
                minVerticalPadding: 12,
                leading: Icon(Icons.map, color: farbe),
                title: const Text('Mitte der Karte nehmen',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: const Text('Ohne deinen Standort abzufragen',
                    style: TextStyle(color: Colors.white60, fontSize: 14)),
                onTap: () => Navigator.pop(ctx, LivePunktWahl.mitte),
              ),
              ListTile(
                minVerticalPadding: 12,
                leading: const Icon(Icons.close, color: Colors.white60),
                title: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white70, fontSize: 16)),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );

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
