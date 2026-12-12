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
}
