import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/podcast_service.dart';

void main() {
  test('length text', () {
    expect(podcastLength(null), '');
    expect(podcastLength(20), '1 Min.');
    expect(podcastLength(734), '12 Min.');
    expect(podcastLength(3900), '1 Std. 5 Min.');
  });

  test('episode from row keeps script, sources and speakers', () {
    final e = PodcastEpisode.fromJson({
      'id': 'x',
      'world': 'ursprung',
      'topic': 'Nazca',
      'episode_no': 2,
      'title': '',
      'speakers': ['Lena', 'Paul'],
      'script': [
        {'sprecher': 'Lena', 'text': 'Hallo'},
        {'sprecher': '', 'text': 'kaputt'},
      ],
      'sources': [
        {'art': 'link', 'wert': 'https://a.b/c', 'titel': 'A'},
      ],
    });
    expect(e.displayTitle, 'Nazca');
    expect(e.episodeNo, 2);
    expect(e.script.length, 1);
    expect(e.sources.single.isLink, isTrue);
    expect(e.speakers, ['Lena', 'Paul']);
    expect(e.script.first.toJson(), {'sprecher': 'Lena', 'text': 'Hallo'});
  });
}
