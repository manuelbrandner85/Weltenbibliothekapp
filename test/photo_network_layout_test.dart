// Names in a photo network must not lie on each other.

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/macht_netz.dart';
import 'package:weltenbibliothek/widgets/visualisierung/wb_photo_network.dart';

void main() {
  for (final art in MachtArt.values) {
    test('no name covers another one: ${art.name}', () {
      final byId = {for (final o in machtOrte) o.id: o};
      final links = [
        for (final l in machtLinks)
          if (byId[l.von]!.art == art || byId[l.zu]!.art == art) l,
      ];
      final ids = {
        for (final l in links) ...[l.von, l.zu],
      }.toList();
      if (ids.isEmpty) return;
      final canvas = wbNetworkCanvas(ids.length);
      final pos = wbNetworkLayout(
        ids,
        [for (final l in links) WBNetEdge(l.von, l.zu)],
        width: canvas.width,
        height: canvas.height,
      );
      for (final a in ids) {
        for (final b in ids) {
          if (a.compareTo(b) >= 0) continue;
          final d = pos[a]! - pos[b]!;
          expect(
              d.dx.abs() > wbNetNodeRoom.width - 4 ||
                  d.dy.abs() > wbNetNodeRoom.height - 4,
              isTrue,
              reason: '$a and $b: $d, ${ids.length} nodes');
        }
      }
    });
  }
}
