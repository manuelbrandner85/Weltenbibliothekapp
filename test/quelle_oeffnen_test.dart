import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/welten/wissen_bausteine.dart';

void main() {
  test('sources open inside the app, files and videos in their own app', () {
    LaunchMode mode(String url) => quellenModus(Uri.parse(url));
    expect(mode('https://vault.fbi.gov/nikola-tesla'),
        LaunchMode.inAppBrowserView);
    expect(mode('https://notyoutube.com/x'), LaunchMode.inAppBrowserView);
    expect(
        mode('https://example.org/akte.PDF'), LaunchMode.externalApplication);
    expect(mode('https://www.youtube.com/watch?v=x'),
        LaunchMode.externalApplication);
    expect(mode('https://t.me/kanal'), LaunchMode.externalApplication);
  });
}
