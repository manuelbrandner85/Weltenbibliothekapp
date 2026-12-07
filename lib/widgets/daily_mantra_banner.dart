// The mantra of the day.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../services/daily_mantra_service.dart';
import '../utils/wb_toast.dart';
import 'wb/wb_panel.dart';

class DailyMantraBanner extends StatelessWidget {
  const DailyMantraBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final m = mantraOfTheDay();
    const soft = TextStyle(color: Colors.white60, fontSize: 14, height: 1.45);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.fromLTRB(18, 14, 8, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Mantra des Tages', style: soft)),
                IconButton(
                  tooltip: 'Mantra kopieren',
                  icon: Icon(
                    Icons.copy_rounded,
                    color: context.wb.palette(WBWorld.energie).primary,
                    size: 20,
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: m.translit));
                    WBToast.success(context, 'Mantra kopiert');
                  },
                ),
              ],
            ),
            Text(
              m.translit,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              m.simpleTranslation.replaceAll('--', '–'),
              style: const TextStyle(
                  color: Colors.white70, fontSize: 16, height: 1.45),
            ),
            const SizedBox(height: 6),
            Text('Sprich es so: ${m.pronunciation}', style: soft),
          ],
        ),
      ),
    );
  }
}
