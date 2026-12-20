import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import 'wb_box_decoration.dart';

/// Row of tabs that scrolls sideways when the names need more room.
class WBTabs extends StatelessWidget {
  const WBTabs({
    super.key,
    required this.world,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final WBWorld world;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(world).primary;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(i);
                },
                child: Container(
                  height: 44,
                  margin: const EdgeInsets.only(right: 22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: i == selected ? accent : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      color: i == selected ? Colors.white : Colors.white60,
                      fontSize: 16,
                      fontWeight:
                          i == selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pages behind [WBTabs]; a page is built at its first visit and then kept.
class WBTabbedView extends StatefulWidget {
  const WBTabbedView({
    super.key,
    required this.world,
    required this.labels,
    required this.pages,
    this.start = 0,
  });

  final WBWorld world;
  final List<String> labels;
  final List<Widget> pages;

  /// Page shown first.
  final int start;

  @override
  State<WBTabbedView> createState() => _WBTabbedViewState();
}

class _WBTabbedViewState extends State<WBTabbedView> {
  late int _index = widget.start;
  late final _seen = {widget.start};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: WBTabs(
            world: widget.world,
            labels: widget.labels,
            selected: _index,
            onSelected: (i) => setState(() {
              _index = i;
              _seen.add(i);
            }),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _index,
            sizing: StackFit.expand,
            children: [
              for (var i = 0; i < widget.pages.length; i++)
                _seen.contains(i)
                    ? TickerMode(enabled: i == _index, child: widget.pages[i])
                    : const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }
}
