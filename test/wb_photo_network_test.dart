import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/visualisierung/wb_photo_network.dart';

void main() {
  final ids = [for (var i = 0; i < 40; i++) 'Q$i'];
  final edges = [
    for (var i = 1; i < 40; i++) WBNetEdge('Q${i ~/ 3}', 'Q$i'),
  ];

  test('every node stays inside the canvas with its padding', () {
    final pos = wbNetworkLayout(ids, edges, width: 1200, height: 900);
    expect(pos.length, ids.length);
    for (final p in pos.values) {
      expect(p.dx, inInclusiveRange(90, 1110));
      expect(p.dy, inInclusiveRange(90, 810));
    }
  });

  test('same data gives the same picture, so nothing jumps', () {
    final a = wbNetworkLayout(ids, edges, width: 1200, height: 900);
    final b = wbNetworkLayout(ids, edges, width: 1200, height: 900);
    for (final id in ids) {
      expect(a[id], b[id]);
    }
  });

  test('nodes do not sit on top of each other', () {
    final pos = wbNetworkLayout(ids, edges, width: 1200, height: 900);
    final list = pos.values.toList();
    for (var i = 0; i < list.length; i++) {
      for (var j = i + 1; j < list.length; j++) {
        expect((list[i] - list[j]).distance, greaterThan(20));
      }
    }
  });

  test('one node sits in the middle, none gives an empty map', () {
    expect(wbNetworkLayout([], [], width: 900, height: 700), isEmpty);
    final one = wbNetworkLayout(['Q1'], [], width: 900, height: 700);
    expect(one['Q1']!.dx, 450);
  });
}
