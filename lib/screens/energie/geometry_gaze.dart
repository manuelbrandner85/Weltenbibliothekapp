// What both geometry tools do with a shape: look at it for two minutes while
// breathing, or share it as a picture.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/spirit_practice.dart';
import '../../services/spirit_share.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/spirit_for_you.dart';
import 'practice_screen.dart';

SpiritForYou shapeForYou(String shape, String source) {
  final words = shapeWords[shape]!;
  return SpiritForYou(
    meaning: words.meaning,
    today: words.today,
    question: words.question,
    source: source,
  );
}

/// [shape] is a key of [shapeWords].
void openShapeGaze(
  BuildContext context, {
  required String shape,
  required String title,
  required String source,
  required Widget picture,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SpiritPracticeScreen(
        title: title,
        breath: true,
        picture: Center(child: picture),
        steps: const [
          PracticeStep(
            'Ankommen',
            'Setz dich bequem hin. Lass die Schultern sinken. Atme ruhig ein '
                'und etwas länger aus.',
            20,
          ),
          PracticeStep(
            'Schauen',
            'Lass den Blick weich auf der Mitte der Form ruhen. Du musst '
                'nichts erkennen. Wenn die Gedanken wandern, komm zur Mitte '
                'zurück.',
            70,
          ),
          PracticeStep(
            'Nachspüren',
            'Schließ die Augen. Schau, was von der Form noch da ist. Spür '
                'deinen Atem.',
            30,
          ),
        ],
        closing: shapeForYou(shape, source),
      ),
    ),
  );
}

Future<void> shareShape(
    BuildContext context, GlobalKey boundary, String name) async {
  try {
    await shareSpiritImage(boundary, name);
  } catch (e) {
    debugPrint('Share shape: $e');
    if (!context.mounted) return;
    WBToast.error(
        context,
        'Das Bild konnte nicht geteilt werden. Versuch es '
        'noch einmal.');
  }
}
