// Tests have no network: every request is answered with 400. Map tiles that
// fail after their map is gone end the whole run, so they get an empty tile.
import 'dart:async';
import 'dart:io';

import 'package:flutter_map/flutter_map.dart' show TileProvider;

const _kachelHosts = {'tiles.maps.eox.at', 'tile.openstreetmap.org'};

/// Call after the test binding is there; all other requests stay as they are.
void kartenOhneNetz() {
  final vorher = HttpOverrides.current;
  if (vorher is _Kartennetz) return;
  HttpOverrides.global = _Kartennetz(vorher);
}

class _Kartennetz extends HttpOverrides {
  _Kartennetz(this.vorher);
  final HttpOverrides? vorher;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(
      vorher?.createHttpClient(context) ?? super.createHttpClient(context));
}

class _Client implements HttpClient {
  _Client(this.sonst);
  final HttpClient sonst;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      _kachelHosts.contains(url.host)
          ? Future.value(_Anfrage())
          : sonst.openUrl(method, url);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);
  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);
  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);
  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);
  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);
  @override
  Future<HttpClientRequest> headUrl(Uri url) => openUrl('HEAD', url);
  @override
  void close({bool force = false}) => sonst.close(force: force);

  // Settings such as timeouts do not matter here.
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Anfrage implements HttpClientRequest {
  @override
  final HttpHeaders headers = _Kopf();
  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();
  @override
  Future<HttpClientResponse> close() async => _Antwort();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Kopf implements HttpHeaders {
  @override
  void forEach(void Function(String name, List<String> values) action) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Antwort extends StreamView<List<int>> implements HttpClientResponse {
  _Antwort() : super(Stream.value(TileProvider.transparentImage));

  @override
  int get statusCode => 200;
  @override
  int get contentLength => TileProvider.transparentImage.length;
  @override
  String get reasonPhrase => 'OK';
  @override
  bool get isRedirect => false;
  @override
  bool get persistentConnection => false;
  @override
  List<RedirectInfo> get redirects => const [];
  @override
  final HttpHeaders headers = _Kopf();
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
