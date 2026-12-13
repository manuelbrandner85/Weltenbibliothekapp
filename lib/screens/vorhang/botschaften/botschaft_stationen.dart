// What happened when, as dated lines. The pictures next to them are real ones.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/versteckte_botschaften/faelle.dart';
import '../../../data/versteckte_botschaften/modelle.dart';

class BotschaftStationen extends StatelessWidget {
  const BotschaftStationen(this.ablauf, {super.key});
  final BotschaftAblauf ablauf;

  @override
  Widget build(BuildContext context) {
    final titel = switch (ablauf) {
      BotschaftAblauf.rueckruf => 'Vom Kinostart bis zum Rückruf',
      BotschaftAblauf.geruecht => 'So wanderte die Geschichte durchs Land',
      BotschaftAblauf.reise => 'Die Stationen der Reise',
    };
    final stationen = switch (ablauf) {
      BotschaftAblauf.rueckruf => rueckrufStationen,
      BotschaftAblauf.geruecht => geruechtStationen,
      BotschaftAblauf.reise => reiseStationen,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(titel,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        for (final s in stationen)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.wann,
                    style: const TextStyle(
                        color: Color(0xFFEBBE3A), fontSize: 14)),
                const SizedBox(height: 2),
                Text(s.text,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.45)),
              ],
            ),
          ),
      ]),
    );
  }
}
