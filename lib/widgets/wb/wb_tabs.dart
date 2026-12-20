import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import 'wb_box_decoration.dart';

/// Row of tabs that scrolls sideways when the names need more room.
class WBTabs extends StatefulWidget {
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
  State<WBTabs> createState() => _WBTabsState();
}

class _WBTabsState extends State<WBTabs> {
  late var _keys = _newKeys();

  List<GlobalKey> _newKeys() => [for (final _ in widget.labels) GlobalKey()];

  @override
  void initState() {
    super.initState();
    _showSelected(Duration.zero);
  }

  @override
  void didUpdateWidget(WBTabs old) {
    super.didUpdateWidget(old);
    if (_keys.length != widget.labels.length) _keys = _newKeys();
    if (old.selected != widget.selected) {
      _showSelected(const Duration(milliseconds: 220));
    }
  }

  /// Brings the chosen name fully into view when the row is too wide.
  void _showSelected(Duration time) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final i = widget.selected;
        final c = i >= 0 && i < _keys.length
            ? _keys[i].currentContext
            : null;
        if (c == null) return;
        Scrollable.maybeOf(c)?.position.ensureVisible(
              c.findRenderObject()!,
              alignment: 0.5,
              duration: time,
              curve: Curves.easeOut,
            );
      });

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(widget.world).primary;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < widget.labels.length; i++)
            Semantics(
              key: _keys[i],
              button: true,
              selected: i == widget.selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onSelected(i);
                },
                child: Container(
                  height: 44,
                  margin: const EdgeInsets.only(right: 22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color:
                            i == widget.selected ? accent : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    widget.labels[i],
                    style: TextStyle(
                      color:
                          i == widget.selected ? Colors.white : Colors.white60,
                      fontSize: 16,
                      fontWeight: i == widget.selected
                          ? FontWeight.w600
                          : FontWeight.w400,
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
