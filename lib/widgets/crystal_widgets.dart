// Parts shared by the crystal tools.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../data/crystal_library.dart';
import '../data/kristall_bilder.dart';
import '../screens/shared/akten/akten_screen.dart';
import '../services/crystal_match.dart';
import 'wb/wb_bild_kachel.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_emoji_icon.dart';
import 'wb/wb_panel.dart';
import 'welten/wissen_bausteine.dart';
import '../utils/suche.dart';

/// Photo of the stone, or its render while the photo is missing.
class CrystalPicture extends StatelessWidget {
  const CrystalPicture(this.crystal, {super.key, this.size = 48});

  final CrystalEntry crystal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = WBEmojiIcon(crystal.emoji, size: size * .6, art: crystal.art);
    final photo = kristallBilder[crystal.name];
    return SizedBox.square(
      dimension: size,
      child: photo == null
          ? Center(child: icon)
          : WBBildKachel(photo.datei,
              breite: size, hoehe: size, fallback: icon),
    );
  }
}

/// Photo, hardness, places and copies of a stone.
class CrystalFacts extends StatelessWidget {
  const CrystalFacts(this.crystal, {super.key});

  final CrystalEntry crystal;

  static const _text =
      TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

  @override
  Widget build(BuildContext context) {
    final photo = kristallBilder[crystal.name];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (photo != null) ...[
          const WissenTitel('So sieht er aus'),
          AktenBildKarte(WBWorld.energie, photo),
        ],
        const WissenTitel('Der Stein in Zahlen'),
        Text(
          'Härte nach Mohs: ${crystal.hardness} von 10\n'
          'Besteht aus: ${crystal.formula}\n'
          'Fundorte: ${crystal.origins.join(', ')}',
          style: _text,
        ),
        const WissenTitel('Echt oder nachgemacht?'),
        Text(crystal.fakes, style: _text),
        QuelleLink('Wikipedia: ${crystal.wiki}',
            'https://de.wikipedia.org/wiki/${Uri.encodeComponent(crystal.wiki.replaceAll(' ', '_'))}'),
      ],
    );
  }
}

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
            CrystalPicture(crystal),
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
        if (c == other || sucheTrifft(q, [c.name, c.nameEn])) c,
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
                        leading: CrystalPicture(hits[i], size: 40),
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
