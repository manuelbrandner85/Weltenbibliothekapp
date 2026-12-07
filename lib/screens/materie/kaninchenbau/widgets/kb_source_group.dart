import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../widgets/wb/wb_box_decoration.dart';
import '../../../../widgets/wb/wb_tabs.dart';
import '../services/kb_result.dart';

/// One source of a dossier. Without [items] it is always shown.
class KbSource {
  const KbSource(this.label, this.child, {this.items, this.loading = false});

  final String label;
  final Widget child;
  final List<Object?>? items;
  final bool loading;

  /// The source gives no open data, only links to its own search.
  bool get linksOnly {
    final r = items;
    return r is KbResult && r.linksOnly;
  }

  bool get isEmpty {
    final r = items;
    if (r == null || r.isNotEmpty) return false;
    return r is! KbResult || (!r.failed && r.links.isEmpty);
  }
}

/// Sources of one kind behind tabs. Sources without a hit are only named.
class KbSourceGroup extends StatefulWidget {
  const KbSourceGroup({super.key, required this.title, required this.sources});

  final String title;
  final List<KbSource> sources;

  @override
  State<KbSourceGroup> createState() => _KbSourceGroupState();
}

class _KbSourceGroupState extends State<KbSourceGroup> {
  String? _selected;
  final _seen = <String>{};

  static const _note =
      TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);

  @override
  Widget build(BuildContext context) {
    final open = [
      for (final s in widget.sources)
        if (!s.loading && !s.linksOnly && !s.isEmpty) s,
    ];
    final empty = [
      for (final s in widget.sources)
        if (!s.loading && !s.linksOnly && s.isEmpty) s.label,
    ];
    final loading = widget.sources.any((s) => s.loading);
    if (open.isEmpty && empty.isEmpty && !loading) {
      return const SizedBox.shrink();
    }
    if (open.isNotEmpty && !open.any((s) => s.label == _selected)) {
      _selected = open.first.label;
    }
    if (_selected != null) _seen.add(_selected!);

    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (open.length > 1) ...[
            WBTabs(
              world: WBWorld.materie,
              labels: [for (final s in open) s.label],
              selected: open.indexWhere((s) => s.label == _selected),
              onSelected: (i) => setState(() => _selected = open[i].label),
            ),
            const SizedBox(height: 12),
          ],
          for (final s in open)
            if (_seen.contains(s.label))
              Offstage(
                key: ValueKey(s.label),
                offstage: s.label != _selected,
                child: TickerMode(
                  enabled: s.label == _selected,
                  child: s.child,
                ),
              ),
          if (loading)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text('Weitere Quellen antworten noch …', style: _note),
            ),
          if (empty.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Ohne Treffer: ${empty.join(', ')}', style: _note),
            ),
        ],
      ),
    );
  }
}
