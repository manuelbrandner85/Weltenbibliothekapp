import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/animations/world_transition_video.dart';

void main() {
  const worlds = ['materie', 'energie', 'vorhang', 'ursprung'];

  test('every world change has its clip and still', () {
    for (final from in ['portal', ...worlds]) {
      expect(File(WorldTransitionVideo.still(from)).existsSync(), isTrue,
          reason: from);
      for (final to in worlds) {
        if (to == from) continue;
        final clip = WorldTransitionVideo.clip(from, to);
        expect(File(clip).existsSync(), isTrue, reason: clip);
      }
    }
  });

  test('every world has its loading loop', () {
    for (final w in worlds) {
      final loop = WorldTransitionVideo.clip('load', w);
      expect(File(loop).existsSync(), isTrue, reason: loop);
    }
  });
}
