// Free, legal sources (Weltenbibliothek 7.0, items 1-3, 6-9): parsers with
// shortened real answers and the combined search.

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/frei/frei_quellen.dart';

const _gutenberg = '''<?xml version="1.0" encoding="utf-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
<entry><id>https://www.gutenberg.org/ebooks/search.opds/?query=faust&amp;sort_order=downloads</id><title>Sorted by popularity</title></entry>
<entry><id>https://www.gutenberg.org/ebooks/2229.opds</id><title>Faust: Der Tragödie erster Teil</title><content type="text">Johann Wolfgang von Goethe</content></entry>
<entry><id>https://www.gutenberg.org/ebooks/author/586</id><title>Goethe, Johann Wolfgang von</title></entry>
<entry><id>https://www.gutenberg.org/ebooks/14591.opds</id><title>Faust</title><content type="text">1234 downloads</content></entry>
</feed>''';

const _openLibrary = '''{"docs":[
{"key":"/works/OL1W","title":"Frei","author_name":["A","B","C"],"first_publish_year":1900,"ebook_access":"public","ia":["frei00"]},
{"key":"/works/OL2W","title":"Leihbar","ebook_access":"borrowable","ia":["leih00"]},
{"key":"/works/OL3W","title":"Gesperrt","ebook_access":"no_ebook"},
{"key":"/works/OL4W","title":"Druck","ebook_access":"printdisabled","ia":["druck00"]}
]}''';

const _openAlex = '''{"results":[
{"title":"Open Study","publication_year":2021,"doi":"https://doi.org/10.1/x",
 "open_access":{"is_oa":true,"oa_status":"gold","oa_url":"https://j.org/a"},
 "best_oa_location":{"pdf_url":"https://j.org/a.pdf","landing_page_url":"https://j.org/a"},
 "authorships":[{"author":{"display_name":"Ada"}}]},
{"title":"","doi":"https://doi.org/10.1/y"}
]}''';

const _doaj =
    '''{"results":[{"bibjson":{"title":"Offener Artikel","year":"2020",
 "journal":{"title":"Zeitschrift"},
 "author":[{"name":"Bea"}],
 "link":[{"url":"https://z.org/a","type":"fulltext","content_type":"HTML"},{"url":"https://z.org/a.pdf","type":"fulltext","content_type":"PDF"}],
 "identifier":[{"type":"doi","id":"10.2/z"}]}},
 {"bibjson":{"title":"Nur DOI","identifier":[{"type":"doi","id":"10.2/q"}]}}]}''';

const _arxiv = '''<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
<entry><id>http://arxiv.org/abs/2101.00001v2</id><published>2021-01-01T00:00:00Z</published>
<title>A  Preprint
 Title</title><author><name>Cleo</name></author></entry>
</feed>''';

const _archive = '''{"response":{"docs":[
{"identifier":"film1","title":"Nosferatu","mediatype":"movies","year":"1922"},
{"identifier":"ton1","title":"Rede","mediatype":"audio","date":"1963-08-28T00:00:00Z"},
{"identifier":"","title":"ohne id"}]}}''';

void main() {
  test('doiAus finds DOIs in links and text', () {
    expect(
        doiAus('https://doi.org/10.1038/nature12373'), '10.1038/nature12373');
    expect(doiAus('Siehe 10.1000/xyz123.'), '10.1000/xyz123');
    expect(doiAus('https://example.org/artikel'), isNull);
  });

  test('Gutenberg: only book entries, no download counts as author', () {
    final t = parseGutenbergOpds(_gutenberg);
    expect(t, hasLength(2));
    expect(t.first.titel, 'Faust: Der Tragödie erster Teil');
    expect(t.first.autor, 'Johann Wolfgang von Goethe');
    expect(t.first.lesen, 'https://www.gutenberg.org/ebooks/2229.html.images');
    expect(t.last.autor, '');
    expect(
        () => parseGutenbergOpds('<kaputt'), throwsA(isA<FreiQuelleFehler>()));
  });

  test('Open Library: only free or borrowable books', () {
    final t = parseOpenLibrary(_openLibrary);
    expect(t.map((x) => x.titel), ['Frei', 'Leihbar']);
    expect(t.first.pdf, 'https://archive.org/download/frei00/frei00.pdf');
    expect(t.first.autor, 'A, B');
    expect(t.last.pdf, isNull);
    expect(t.last.link, 'https://openlibrary.org/works/OL2W');
  });

  test('OpenAlex, DOAJ and arXiv', () {
    final oa = parseOpenAlexOa(_openAlex);
    expect(oa, hasLength(1));
    expect(oa.single.pdf, 'https://j.org/a.pdf');
    expect(oa.single.hinweis, contains('gold'));

    final d = parseDoaj(_doaj);
    expect(d, hasLength(2));
    expect(d.first.pdf, 'https://z.org/a.pdf');
    expect(d.first.quelle, 'DOAJ · Zeitschrift');
    expect(d.last.link, 'https://doi.org/10.2/q');

    final a = parseArxiv(_arxiv);
    expect(a.single.titel, 'A Preprint Title');
    expect(a.single.pdf, 'https://arxiv.org/pdf/2101.00001v2');
    expect(a.single.jahr, '2021');
  });

  test('Internet Archive and LibriVox', () {
    final ia = parseArchive(_archive);
    expect(ia, hasLength(2));
    expect(ia.first.art, FreiArt.film);
    expect(ia.last.jahr, '1963');
    expect(parseLibrivox('{"error":"Audiobooks could not be found"}'), isEmpty);
    final lv = parseLibrivox('{"books":[{"title":"Der Schimmelreiter",'
        '"url_librivox":"https://librivox.org/x","language":"German",'
        '"authors":[{"first_name":"Theodor","last_name":"Storm"}]}]}');
    expect(lv.single.autor, 'Theodor Storm');
    expect(lv.single.art, FreiArt.hoerbuch);
  });

  test('Unpaywall and Wayback', () {
    final f = parseUnpaywall('{"is_oa":true,"title":"T","best_oa_location":'
        '{"host_type":"repository","version":"acceptedVersion",'
        '"url_for_pdf":"https://r.org/p.pdf","url_for_landing_page":"https://r.org/p",'
        '"license":"cc-by"}}');
    expect(f.frei, isTrue);
    expect(f.pdf, 'https://r.org/p.pdf');
    expect(f.ort, 'in einer öffentlichen Sammlung');
    expect(f.fassung, startsWith('Angenommene'));
    expect(parseUnpaywall('{"is_oa":false,"best_oa_location":null}').frei,
        isFalse);

    final k = parseWayback('{"archived_snapshots":{"closest":{"available":true,'
        '"url":"http://web.archive.org/web/20200102030405/https://x.org",'
        '"timestamp":"20200102030405"}}}');
    expect(k!.url, startsWith('https://web.archive.org'));
    expect(k.zeit, DateTime(2020, 1, 2));
    expect(parseWayback('{"archived_snapshots":{}}'), isNull);
  });

  test('an unknown DOI at Unpaywall means "no free version", not an error',
      () async {
    final s = FreiQuellenService(
        client: MockClient((_) async => http.Response('{}', 404)));
    final f = await s.unpaywall('10.9/unbekannt');
    expect(f.frei, isFalse);
  });

  test('combined search keeps working when one source fails', () async {
    final s = FreiQuellenService(
        client: MockClient((_) async => http.Response('', 500)));
    const a = FreiTreffer(
        titel: 'A1', quelle: 'A', link: 'https://a/1', art: FreiArt.buch);
    const a2 = FreiTreffer(
        titel: 'A2', quelle: 'A', link: 'https://a/2', art: FreiArt.buch);
    const b = FreiTreffer(
        titel: 'B1', quelle: 'B', link: 'https://b/1', art: FreiArt.buch);
    final r = await s.zusammen({
      'A': () async => [a, a2],
      'Kaputt': () => s.doaj('x'),
      'B': () async => [b],
    });
    expect(r.treffer.map((t) => t.titel), ['A1', 'B1', 'A2']);
    expect(r.ausgefallen, ['Kaputt']);
  });
}
