// The thought of the day in Vorhang and Ursprung; the same for everyone and
// new every midnight.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../data/ursprung_gedanken.dart';
import '../data/vorhang/vorhang_gedanken.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';
import 'welten/wissen_bausteine.dart';

// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class Principle {
  final String title;
  final String body;

  /// Page with the details, if the text states a fact.
  final String? quelle;
  const Principle({required this.title, required this.body, this.quelle});
}

class DailyRevelationCard extends StatelessWidget {
  final WBWorld world;
  final Principle principle;

  const DailyRevelationCard({
    super.key,
    required this.world,
    required this.principle,
  });

  static Principle today(List<Principle> set) {
    final now = DateTime.now();
    return set[now.difference(DateTime(now.year)).inDays % set.length];
  }

  static const List<Principle> ursprungInsights = ursprungGedanken;

  static const List<Principle> vorhangPrinciples = vorhangGedanken;

  @override
  Widget build(BuildContext context) {
    return WBPanel(
      world: world,
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Gedanke des Tages',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
              ),
              IconButton(
                tooltip: 'Text kopieren',
                icon: Icon(
                  Icons.copy_rounded,
                  color: context.wb.palette(world).primary,
                  size: 20,
                ),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${principle.title}\n\n${principle.body}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Text kopiert')),
                  );
                },
              ),
            ],
          ),
          Text(
            principle.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(
              principle.body,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
          if (principle.quelle != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => oeffneQuelle(context, principle.quelle!),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                  foregroundColor: context.wb.palette(world).primary,
                ),
                child: const Text('Mehr dazu lesen'),
              ),
            ),
        ],
      ),
    );
  }
}
