// Small parts shared by the three guild pages.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../utils/wb_network_image.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_world_home.dart';

const guildSoft = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);
const guildText = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const guildHeading = TextStyle(
  color: Colors.white,
  fontSize: 20,
  fontWeight: FontWeight.w600,
);

/// Signs a guild can choose, with their name for screen readers.
const Map<String, String> guildIconNames = {
  'shield': 'Schild',
  'star': 'Stern',
  'eco': 'Blatt',
  'water_drop': 'Tropfen',
  'wb_sunny': 'Sonne',
  'nightlight_round': 'Mond',
  'local_fire_department': 'Flamme',
  'diamond': 'Edelstein',
  'explore': 'Kompass',
  'search': 'Lupe',
  'favorite': 'Herz',
  'public': 'Erde',
};

/// Calm colours, readable on the dark surface.
const Map<String, String> guildColorNames = {
  '#C9A24B': 'Gold',
  '#8FAF7A': 'Grün',
  '#6FA3B5': 'Blau',
  '#B5746A': 'Rot',
  '#B89478': 'Braun',
  '#A9A29A': 'Grau',
};

// Names without "Icons."; older guilds may carry one that is no longer offered.
const Map<String, IconData> _icons = {
  'shield': Icons.shield,
  'star': Icons.star,
  'flash_on': Icons.flash_on,
  'local_fire_department': Icons.local_fire_department,
  'bolt': Icons.bolt,
  'auto_awesome': Icons.auto_awesome,
  'diamond': Icons.diamond,
  'water_drop': Icons.water_drop,
  'wb_sunny': Icons.wb_sunny,
  'nightlight_round': Icons.nightlight_round,
  'eco': Icons.eco,
  'psychology': Icons.psychology,
  'science': Icons.science,
  'biotech': Icons.biotech,
  'public': Icons.public,
  'search': Icons.search,
  'explore': Icons.explore,
  'visibility': Icons.visibility,
  'lock': Icons.lock,
  'favorite': Icons.favorite,
  'group': Icons.group,
  'people': Icons.people,
  'emoji_events': Icons.emoji_events,
  'military_tech': Icons.military_tech,
  'all_inclusive': Icons.all_inclusive,
  'verified': Icons.verified,
};

IconData guildIcon(String name) => _icons[name] ?? Icons.shield;

Color guildColor(String hex) {
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return v == null || hex.length != 7
      ? const Color(0xFFC9A24B)
      : Color(0xFF000000 | v);
}

const Map<String, IconData> guildTaskIcons = {
  'silence': Icons.volume_off,
  'manifestation': Icons.auto_awesome,
  'quiz': Icons.quiz,
  'shadow': Icons.psychology,
  'frequency': Icons.waves,
  'remote_viewing': Icons.visibility,
};

class GuildEmblem extends StatelessWidget {
  const GuildEmblem(
      {super.key, required this.icon, required this.color, this.size = 48});

  final String icon;
  final String color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = guildColor(color);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(size / 4),
        ),
        child: Icon(guildIcon(icon), color: c, size: size * 0.5),
      ),
    );
  }
}

/// Picture of a person, or the first letter of the name.
class GuildAvatar extends StatelessWidget {
  const GuildAvatar({super.key, required this.name, this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final picture = (url ?? '').startsWith('http') ? url : null;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 20,
        backgroundColor: const Color(0xFF26272C),
        foregroundImage: picture == null ? null : wbNetworkImage(picture),
        onForegroundImageError: picture == null ? null : (_, __) {},
        child: PlainText(
          name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ),
    );
  }
}

/// A sentence in the middle, with an optional button below.
class GuildNote extends StatelessWidget {
  const GuildNote(this.text,
      {super.key, required this.accent, this.action, this.onTap});

  final String text;
  final Color accent;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(children: [
          Text(text, textAlign: TextAlign.center, style: guildText),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                  foregroundColor: accent, minimumSize: const Size(48, 48)),
              child: Text(action!),
            ),
        ]),
      );
}

InputDecoration guildField(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white54),
      counterStyle: const TextStyle(color: Colors.white60, fontSize: 12),
      filled: true,
      fillColor: const Color(0x66000000),
      border: WBInsetBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );

/// A form or a menu from below; moves up with the keyboard.
Future<T?> showGuildSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFF15161A),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            kWBMargin, 20, kWBMargin, MediaQuery.viewInsetsOf(ctx).bottom + 24),
        child: child,
      ),
    );

/// Asks before something that cannot be taken back.
Future<bool> askGuild(BuildContext context,
        {required String title,
        required String text,
        required String action}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// One choice among several in a form.
class GuildChoice extends StatelessWidget {
  const GuildChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: onTap == null ? null : (_) => onTap!(),
        backgroundColor: const Color(0xFF1E1F24),
        selectedColor: accent.withValues(alpha: 0.26),
        side: BorderSide(color: selected ? accent : Colors.white24),
        labelStyle: TextStyle(
            color: selected ? Colors.white : Colors.white70, fontSize: 14.5),
      );
}

/// Small line above a group of choices.
class GuildLabel extends StatelessWidget {
  const GuildLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text, style: guildSoft.copyWith(color: Colors.white70)),
      );
}

/// What went wrong, right where somebody is looking.
class GuildProblem extends StatelessWidget {
  const GuildProblem(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Semantics(
          liveRegion: true,
          child: Text(text,
              style: guildText.copyWith(color: const Color(0xFFFF9E8F))),
        ),
      );
}

/// The one main button of a form or card.
class GuildButton extends StatelessWidget {
  const GuildButton(this.label,
      {super.key, required this.accent, required this.onTap});

  final String label;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(50),
        ),
        child: Text(label),
      );
}
