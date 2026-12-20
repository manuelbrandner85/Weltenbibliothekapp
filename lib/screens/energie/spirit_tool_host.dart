// Frame around an opened Spirit tool: tabs for related tools and "So geht's".

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/modul_intros.dart';
import '../../widgets/wb/wb_material_surface.dart';
import '../../widgets/wb/wb_modul_intro.dart';
import '../../services/spirit_share.dart';
import '../../widgets/energie/herkunft_karte.dart';
import 'spirit_diary_screen.dart';
import 'spirit_tool_info.dart';
import '../../widgets/restriction_gate.dart';

const _ink = Color(0xFFF3ECE0);

class SpiritToolHost extends StatefulWidget {
  const SpiritToolHost({
    super.key,
    required this.title,
    required this.screenOf,
    this.onOpened,
  });

  final String title;
  final Widget Function(String title) screenOf;

  /// Called for every tool that is opened through a tab.
  final ValueChanged<String>? onOpened;

  @override
  State<SpiritToolHost> createState() => _SpiritToolHostState();
}

class _SpiritToolHostState extends State<SpiritToolHost> {
  late String _title = widget.title;
  late Widget _screen = widget.screenOf(widget.title);
  late final _tools = spiritToolGroup(widget.title);
  final _picture = GlobalKey();

  String get _name => kSpiritToolInfo[_title]?.name ?? _title;

  @override
  void initState() {
    super.initState();
    WbModulIntro.showAfterFrame(
        context, modulIntroSpiritId(spiritToolLeader(widget.title)));
  }

  void _select(String title) {
    if (title == _title) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _title = title;
      _screen = widget.screenOf(title);
    });
    widget.onOpened?.call(title);
  }

  Future<void> _remember() async {
    final saved = await showSpiritNoteSheet(
      context,
      title: 'Ins Spirit-Tagebuch',
      tool: _name,
      result: visibleSpiritText(_picture.currentContext!),
    );
    if (saved && mounted) _say('Steht jetzt in deinem Spirit-Tagebuch.');
  }

  Future<void> _share() async {
    try {
      await shareSpiritImage(_picture, _name);
    } catch (e) {
      debugPrint('Spirit-Bild: $e');
      if (mounted) _say('Das Bild konnte nicht geteilt werden.');
    }
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _showHelp() {
    final info = kSpiritToolInfo[_title];
    if (info == null) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF16121C),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.name ?? _title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                info.help,
                style: const TextStyle(color: _ink, fontSize: 16, height: 1.5),
              ),
              if (werkzeugHerkunft[_title] case final key?) HerkunftKarte(key),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    // With the keyboard open the tool needs the whole height.
    final bar = MediaQuery.viewInsetsOf(context).bottom == 0;
    return Material(
      color: const Color(0xFF0C0A10),
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: bar,
              child: RepaintBoundary(
                key: _picture,
                child: KeyedSubtree(key: ValueKey(_title), child: _screen),
              ),
            ),
          ),
          if (bar)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_tools.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final t in _tools) ...[
                                _chip(
                                  kSpiritToolInfo[t]?.tab ?? t,
                                  selected: t == _title,
                                  onTap: () => _select(t),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        _action(Icons.bookmark_add, 'Merken', _remember),
                        _action(Icons.ios_share, 'Teilen', _share),
                        _action(Icons.help_outline, "So geht's", _showHelp),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) => Expanded(
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: _ink,
            minimumSize: const Size(0, 44),
            padding: EdgeInsets.zero,
          ),
          onPressed: onTap,
          icon: Icon(icon, size: 19),
          label: Text(label, maxLines: 1, overflow: TextOverflow.fade),
        ),
      );

  Widget _chip(String label, {bool? selected, required VoidCallback onTap}) {
    return WBPressable(
      selected: selected,
      onTap: onTap,
      child: WBMaterialSurface(
        selected == true ? WBMaterial.amethystChip : WBMaterial.slateChip,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: selected == true ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
