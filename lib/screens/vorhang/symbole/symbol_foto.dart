// Symbol-Lexikon: the reader's own photo next to the symbols, to compare by
// eye. The photo stays on the phone and nothing is recognised automatically.

import 'dart:async';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_box_decoration.dart';

const _gold = Color(0xFFEBBE3A);

/// The photo to compare with, null without one.
final ValueNotifier<Uint8List?> symbolFoto = ValueNotifier(null);

Future<void> waehleSymbolFoto(BuildContext context) async {
  final quelle = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: const Color(0xFF0F0809),
    shape: const WBSlabShape(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.photo_camera, color: _gold),
          title: const Text('Symbol fotografieren',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          onTap: () => Navigator.pop(ctx, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library, color: _gold),
          title: const Text('Aus Galerie wählen',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          onTap: () => Navigator.pop(ctx, ImageSource.gallery),
        ),
        const SizedBox(height: 8),
      ]),
    ),
  );
  if (quelle == null) return;
  try {
    final datei = await ImagePicker().pickImage(source: quelle, maxWidth: 1024);
    if (datei == null) return;
    symbolFoto.value = await datei.readAsBytes();
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Das Bild ließ sich nicht laden. Bitte prüf, ob die App '
            'auf Kamera und Fotos zugreifen darf.'),
      ),
    );
  }
}

class SymbolFotoKnopf extends StatelessWidget {
  const SymbolFotoKnopf({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Eigenes Foto zum Vergleichen',
        icon: const Icon(Icons.add_a_photo),
        onPressed: () => unawaited(waehleSymbolFoto(context)),
      );
}

/// The photo above a list of symbols; nothing without a photo.
class SymbolFotoStreifen extends StatelessWidget {
  const SymbolFotoStreifen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Uint8List?>(
        valueListenable: symbolFoto,
        builder: (_, foto, __) => foto == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      foto,
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                      semanticLabel: 'Dein Foto',
                      errorBuilder: (_, __, ___) =>
                          const SizedBox.square(dimension: 110),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Dein Foto. Schau, welches Zeichen am besten passt. '
                      'Beim Antippen liegen beide nebeneinander.',
                      style: TextStyle(
                          color: Colors.white70, fontSize: 15, height: 1.4),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Foto entfernen',
                    icon:
                        const Icon(Icons.close_rounded, color: Colors.white54),
                    onPressed: () => symbolFoto.value = null,
                  ),
                ]),
              ),
      );
}
