// Parts shared by the crystal tools.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../data/crystal_library.dart';
import '../services/crystal_match.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_emoji_icon.dart';
import 'wb/wb_panel.dart';

/// Stone with name, a line of text and its use.
class CrystalPanel extends StatelessWidget {
  const CrystalPanel({
    super.key,
    required this.crystal,
    required this.text,
    this.onTap,
    this.trailing,
  });

  final CrystalEntry crystal;
  final String text;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WBEmojiIcon(crystal.emoji, size: 40, art: crystal.art),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    crystal.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

/// Why [c] fits [goal], or what it stands for instead.
String crystalWhy(CrystalEntry c, CrystalGoal goal) {
  final reasons = crystalReasons(c, goal);
  return reasons.isEmpty
      ? '${c.name} steht sonst eher für ${crystalTraits(c).take(2).join(' und ')}.'
      : 'In der Steinkunde steht ${c.name} für ${reasons.join(', ')}.';
}

/// Lets the user search and pick one stone.
Future<CrystalEntry?> pickCrystal(BuildContext context, String title) =>
    showModalBottomSheet<CrystalEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF16121C),
      builder: (_) => _Picker(title),
    );

class _Picker extends StatefulWidget {
  const _Picker(this.title);
  final String title;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final other = q.isEmpty ? null : findCrystal(q);
    final hits = [
      for (final c in crystals)
        if (c == other || '${c.name} ${c.nameEn}'.toLowerCase().contains(q)) c,
    ]..sort((a, b) => a.name.compareTo(b.name));
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  labelText: widget.title,
                  hintText: 'Name des Steins',
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: hits.isEmpty
                  ? const Center(
                      child: Text(
                        'Diesen Stein kennen wir noch nicht.',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: hits.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: WBEmojiIcon(hits[i].emoji,
                            size: 32, art: hits[i].art),
                        title: Text(hits[i].name,
                            style: const TextStyle(color: Colors.white)),
                        onTap: () => Navigator.pop(context, hits[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
