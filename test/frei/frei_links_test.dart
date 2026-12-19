// Link checks of the free tools: third-party links are only web links, and
// only known sources open inside the app.

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/frei/film_finder.dart';
import 'package:weltenbibliothek/services/frei/frei_links.dart';
import 'package:weltenbibliothek/services/frei/frei_quellen.dart';

void main() {
  test('sichereUrl keeps web links and refuses other schemes', () {
    expect(sichereUrl('https://archive.org/x'), 'https://archive.org/x');
    expect(sichereUrl('http://arxiv.org/abs/1'), 'https://arxiv.org/abs/1');
    for (final b in [
      'javascript:alert(1)',
      'file:///etc/passwd',
      'intent://scan#Intent;end',
      'data:text/html,<b>x</b>',
      'ftp://example.org/a',
      'https://user:pw@archive.org/',
      '//archive.org/x',
      '',
      null,
    ]) {
      expect(sichereUrl(b), isNull, reason: '$b');
    }
  });

  test('hostErlaubt: only https pages of the known sources', () {
    expect(hostErlaubt('https://archive.org/details/x'), isTrue);
    expect(hostErlaubt('https://www.gutenberg.org/ebooks/1'), isTrue);
    expect(hostErlaubt('https://www.zdf.de/doku'), isTrue);
    expect(hostErlaubt('http://archive.org/details/x'), isFalse);
    expect(hostErlaubt('https://evilarchive.org/'), isFalse);
    expect(hostErlaubt('https://archive.org.evil.com/'), isFalse);
    expect(hostErlaubt('https://example.com/'), isFalse);
    expect(hostErlaubt('javascript:alert(1)'), isFalse);
    expect(hostErlaubt('https://a@archive.org/'), isFalse);
  });

  test('externErlaubt: only http and https', () {
    expect(externErlaubt('https://example.org'), isTrue);
    expect(externErlaubt('http://example.org'), isTrue);
    expect(externErlaubt('javascript:alert(1)'), isFalse);
    expect(externErlaubt('intent://x#Intent;end'), isFalse);
    expect(externErlaubt('tel:123'), isFalse);
  });

  test('parsers drop or upgrade unsafe links', () {
    final doaj = parseDoaj('{"results":[{"bibjson":{"title":"A","link":['
        '{"url":"javascript:alert(1)"},{"url":"http://z.org/a.pdf","content_type":"PDF"}]}},'
        '{"bibjson":{"title":"B","link":[{"url":"file:///x"}]}}]}');
    expect(doaj, hasLength(1));
    expect(doaj.single.link, 'https://z.org/a.pdf');

    final lv = parseLibrivox(
        '{"books":[{"title":"X","url_librivox":"javascript:x"}]}');
    expect(lv, isEmpty);

    final f = parseUnpaywall('{"is_oa":true,"best_oa_location":'
        '{"url_for_pdf":"data:application/pdf,x","url_for_landing_page":"javascript:x"}}');
    expect(f.pdf, isNull);
    expect(f.link, isNull);

    final ia = parseArchive(
        '{"response":{"docs":[{"identifier":"../evil","title":"x"},'
        '{"identifier":"gut_1","title":"y"}]}}');
    expect(ia.map((t) => t.link), ['https://archive.org/details/gut_1']);

    final ol = parseOpenLibrary('{"docs":[{"key":"/works/OL1W","title":"a",'
        '"ebook_access":"public","ia":["../x"]},{"key":"javascript:x","title":"b",'
        '"ebook_access":"public"}]}');
    expect(ol, hasLength(1));
    expect(ol.single.pdf, isNull);

    final m = parseMediathek('{"result":{"results":[{"channel":"X","title":"t",'
        '"url_website":"javascript:alert(1)"}]}}');
    expect(m, isEmpty);

    final s = parseStreamLinks(
        '{"entities":{"Q1":{"claims":{"P6067":['
            '{"mainsnak":{"datavalue":{"value":"../../evil"}}}]}}}}',
        'Q1');
    expect(s, isEmpty);
  });
}
