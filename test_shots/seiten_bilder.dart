// The survey has no network. Pictures the app loads from its own pages address
// come from pages_extra/ instead, so the shots show the real ones.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

class SeitenBilderClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Anfrage(url);
}

class _Anfrage extends Fake implements HttpClientRequest {
  _Anfrage(this.url);
  final Uri url;

  @override
  Future<HttpClientResponse> close() async {
    final datei = File('pages_extra${url.path}');
    final da = url.host == 'weltenbibliothek-web.pages.dev' &&
        !url.path.contains('..') &&
        datei.existsSync();
    return _Antwort(da ? datei.readAsBytesSync() : const [], da ? 200 : 404);
  }
}

class _Antwort extends StreamView<List<int>> implements HttpClientResponse {
  _Antwort(List<int> bytes, this.statusCode)
      : contentLength = bytes.length,
        super(Stream.value(bytes));

  @override
  final int statusCode;
  @override
  final int contentLength;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
