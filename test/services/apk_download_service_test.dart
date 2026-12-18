import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/apk_download_service.dart';

/// A fake APK: ZIP header plus filler bytes.
Uint8List apk(int n) {
  final b = Uint8List(n);
  b.setAll(0, [0x50, 0x4b, 0x03, 0x04]);
  for (var i = 4; i < n; i++) {
    b[i] = i % 251;
  }
  return b;
}

/// Answers every request with [handler]; records the request headers.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);
  final ResponseBody Function(RequestOptions o) handler;
  final requests = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body,
      Future<void>? cancel) async {
    requests.add(Map.of(o.headers));
    return handler(o);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody antwort(int status, List<int> data,
        {Map<String, List<String>> headers = const {}}) =>
    ResponseBody(Stream.value(Uint8List.fromList(data)), status, headers: {
      'content-length': ['${data.length}'],
      ...headers,
    });

const url =
    'https://github.com/manuelbrandner85/Weltenbibliothekapp/releases/download/v9.9.9/a.apk';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('apk_test'));
  tearDown(() async => dir.delete(recursive: true));

  ApkDownloadService svc(FakeAdapter a) => ApkDownloadService.forTest(
      dio: Dio()..httpClientAdapter = a, cacheDir: () async => dir);

  File part() => File('${dir.path}/weltenbibliothek-v9.9.9-geprueft.apk.part');

  test('fresh download is checked and renamed', () async {
    final data = apk(5000);
    final a = FakeAdapter((_) => antwort(200, data));
    final f = await svc(a).downloadApk(
        url: url,
        version: '9.9.9',
        sha256: sha256.convert(data).toString(),
        expectedSize: data.length,
        onProgress: (_) {});
    expect(await f.readAsBytes(), data);
    expect(f.path.endsWith('-geprueft.apk'), isTrue);
    expect(await part().exists(), isFalse);
  });

  test('resume appends only on a matching 206', () async {
    final data = apk(6000);
    await part().writeAsBytes(data.sublist(0, 2500));
    final a = FakeAdapter((o) {
      expect(o.headers['Range'], 'bytes=2500-');
      return antwort(206, data.sublist(2500), headers: {
        'content-range': ['bytes 2500-5999/6000'],
      });
    });
    final f = await svc(a).downloadApk(
        url: url,
        version: '9.9.9',
        sha256: sha256.convert(data).toString(),
        onProgress: (_) {});
    expect(await f.readAsBytes(), data);
  });

  test('a full 200 answer to a range request replaces the part file',
      () async {
    final data = apk(6000);
    await part().writeAsBytes(data.sublist(0, 2500));
    final a = FakeAdapter((_) => antwort(200, data));
    final f = await svc(a).downloadApk(
        url: url,
        version: '9.9.9',
        sha256: sha256.convert(data).toString(),
        onProgress: (_) {});
    // Never 2500 + 6000 bytes.
    expect(await f.length(), 6000);
    expect(await f.readAsBytes(), data);
  });

  test('206 starting at the wrong byte is refused', () async {
    final data = apk(6000);
    await part().writeAsBytes(data.sublist(0, 2500));
    final a = FakeAdapter((_) => antwort(206, data.sublist(2000), headers: {
          'content-range': ['bytes 2000-5999/6000'],
        }));
    await expectLater(
        svc(a).downloadApk(url: url, version: '9.9.9', onProgress: (_) {}),
        throwsA(isA<ApkVerificationException>()));
  });

  test('wrong checksum deletes the file', () async {
    final data = apk(3000);
    final a = FakeAdapter((_) => antwort(200, data));
    await expectLater(
        svc(a).downloadApk(
            url: url,
            version: '9.9.9',
            sha256: 'a' * 64,
            onProgress: (_) {}),
        throwsA(isA<ApkVerificationException>()));
    expect(await part().exists(), isFalse);
    expect(
        await File('${dir.path}/weltenbibliothek-v9.9.9-geprueft.apk').exists(),
        isFalse);
  });

  test('a file that is not an APK is refused', () async {
    final a = FakeAdapter((_) => antwort(200, List.filled(800, 60)));
    await expectLater(
        svc(a).downloadApk(url: url, version: '9.9.9', onProgress: (_) {}),
        throwsA(isA<ApkVerificationException>()));
  });

  test('untrusted or plain http links are refused before loading', () async {
    final a = FakeAdapter((_) => antwort(200, apk(100)));
    for (final u in [
      'http://github.com/x.apk',
      'https://example.invalid/x.apk',
      'https://github.com.evil.invalid/x.apk',
    ]) {
      await expectLater(
          svc(a).downloadApk(url: u, version: '9.9.9', onProgress: (_) {}),
          throwsA(isA<ApkVerificationException>()));
    }
    expect(a.requests, isEmpty);
  });

  test('a broken connection keeps the part file for later', () async {
    final data = apk(4000);
    final a = FakeAdapter((_) => ResponseBody(
            Stream.value(Uint8List.fromList(data.sublist(0, 1500))), 200,
            headers: {
              'content-length': ['4000'],
            }));
    await expectLater(
        svc(a).downloadApk(url: url, version: '9.9.9', onProgress: (_) {}),
        throwsA(isA<DioException>()));
    expect(await part().length(), 1500);
  });

  test('cancel stops the download and keeps the part file', () async {
    final data = apk(4000);
    final ctrl = StreamController<Uint8List>();
    final s = svc(FakeAdapter((_) => ResponseBody(ctrl.stream, 200, headers: {
          'content-length': ['4000'],
        })));
    final f = s.downloadApk(url: url, version: '9.9.9', onProgress: (_) {});
    ctrl.add(Uint8List.fromList(data.sublist(0, 1000)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    s.cancel();
    ctrl.add(Uint8List.fromList(data.sublist(1000, 2000)));
    await ctrl.close();
    await expectLater(f, throwsA(isA<DioException>()));
    expect(await part().exists(), isTrue);
  });

  test('old files of other versions are cleaned up', () async {
    final alt = File('${dir.path}/weltenbibliothek-v1.0.0.apk');
    await alt.writeAsBytes([1, 2, 3]);
    final data = apk(1000);
    await svc(FakeAdapter((_) => antwort(200, data)))
        .downloadApk(url: url, version: '9.9.9', onProgress: (_) {});
    expect(await alt.exists(), isFalse);
  });
}
