import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/youtube_embed_origin.dart';

void main() {
  test('embedded players name our address (else YouTube error 153)', () {
    expect(ytEmbedOrigin, startsWith('https://'));
    final u = Uri.parse(ytEmbedUrl('dQw4w9WgXcQ'));
    expect(u.host, 'www.youtube.com');
    expect(u.path, '/embed/dQw4w9WgXcQ');
    expect(u.queryParameters['origin'], ytEmbedOrigin);
    expect(u.queryParameters['widget_referrer'], ytEmbedOrigin);
    expect(u.queryParameters['playsinline'], '1');
    expect(ytReferrerMeta, contains('strict-origin-when-cross-origin'));
  });

  test('only real video ids reach the player page', () {
    expect(isYoutubeId('dQw4w9WgXcQ'), isTrue);
    expect(isYoutubeId("x';alert(1)//"), isFalse);
    expect(isYoutubeId('dQw4w9WgXcQ<'), isFalse);
    expect(isYoutubeId(null), isFalse);
    expect(safeYoutubeId('<script>'), '');
    expect(ytEmbedUrl("'><b>"), startsWith('https://www.youtube.com/embed/?'));
  });

  test('player pages open only exact hosts', () {
    expect(
        ytPlayerMayOpen('https://www.youtube.com/watch?v=dQw4w9WgXcQ'), isTrue);
    expect(
        ytPlayerMayOpen('https://m.youtube.com/watch?v=dQw4w9WgXcQ'), isTrue);
    expect(ytPlayerMayOpen('$ytEmbedOrigin/x'), isTrue);
    expect(ytPlayerMayOpen('about:blank'), isTrue);
    expect(ytPlayerMayOpen('${ytEmbedOrigin}.evil.example/x'), isFalse);
    expect(ytPlayerMayOpen('https://evil.example/?youtube.com'), isFalse);
    expect(ytPlayerMayOpen('https://www.youtube.com@evil.example/'), isFalse);
    expect(ytPlayerMayOpen('http://www.youtube.com/'), isFalse);
  });
}
