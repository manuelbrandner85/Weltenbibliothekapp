// "Blick in deine Seele": the long personal reading of the Spirit tools.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../data/soul_reading.dart';
import '../models/energie_profile.dart';
import '../services/spirit_people.dart';
import '../services/storage_service.dart';
import 'text_sections.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';

class SoulReadingCard extends StatefulWidget {
  const SoulReadingCard({super.key, this.person});

  /// Somebody from "Meine Menschen"; null means the user.
  final SpiritPerson? person;

  @override
  State<SoulReadingCard> createState() => _SoulReadingCardState();
}

class _SoulReadingCardState extends State<SoulReadingCard> {
  EnergieProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Null without a real date of birth.
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (mounted) setState(() => _profile = p);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person?.alsProfil ?? _profile;
    if (p == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WBPanel(
        world: WBWorld.energie,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Blick in deine Seele',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              // The same reading shows in several tools: only the first part
              // stays open, the rest folds, so it is no wall of text.
              Builder(builder: (context) {
                final teile = soulReading(
                  firstName: p.firstName,
                  lastName: p.lastName,
                  birthDate: p.birthDate,
                );
                if (teile.length < 2) return TextSections(teile);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextSections(teile.sublist(0, 1)),
                    Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        iconColor: Colors.white70,
                        collapsedIconColor: Colors.white70,
                        title: Text(
                          'Weiterlesen (${teile.length - 1} Abschnitte)',
                          style: const TextStyle(
                              color: Color(0xFFBB85FF), fontSize: 16),
                        ),
                        children: [TextSections(teile.sublist(1))],
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 14),
              const Text(
                'Gedeutet aus Name und Geburtsdatum. Diesen Text gibt es in '
                'mehreren Werkzeugen gleich. Behalte, was sich für dich wahr '
                'anfühlt.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
