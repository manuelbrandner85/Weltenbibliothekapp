// APK DOWNLOAD SERVICE - loads a new APK into the app cache, checks it and
// opens the Android installer. No external browser needed.
//
// Safety rules (Weltenbibliothek 7.0, item 24):
//   - Only HTTPS links from trusted hosts are loaded.
//   - Data goes into a separate part file. The finished APK only appears
//     after it was checked (size, ZIP header, SHA-256 when known).
//   - A download is only continued on a real HTTP 206 whose Content-Range
//     starts exactly at the bytes we already have. A full HTTP 200 answer
//     replaces the part file and is never appended to it.
//   - If-Range with the stored ETag: if the file on the server changed, the
//     server answers 200 and we start over instead of mixing two files.
//   - A broken file is deleted, the next try starts clean.

import 'dart:async';
import 'dart:io' if (dart.library.html) '../stubs/dart_io_stub.dart';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart'
    if (dart.library.html) '../stubs/open_filex_stub.dart';
import 'package:path_provider/path_provider.dart';

/// Progress info for the download callback.
class ApkDownloadProgress {
  final int receivedBytes;
  final int totalBytes;
  final double percent;
  final double speedBytesPerSec;

  const ApkDownloadProgress({
    required this.receivedBytes,
    required this.totalBytes,
    required this.percent,
    required this.speedBytesPerSec,
  });
}

/// The downloaded file did not pass the checks. [message] is for the user.
class ApkVerificationException implements Exception {
  final String message;
  const ApkVerificationException(this.message);
  @override
  String toString() => 'ApkVerificationException: $message';
}

class ApkDownloadService {
  ApkDownloadService._({Dio? dio, Future<Directory> Function()? cacheDir})
      : _dioOverride = dio,
        _cacheDir = cacheDir ?? _appCacheDir;

  static final instance = ApkDownloadService._();

  static Future<Directory> _appCacheDir() async =>
      Directory((await getApplicationCacheDirectory()).path);

  /// For tests: fake network and folder.
  @visibleForTesting
  factory ApkDownloadService.forTest({
    required Dio dio,
    required Future<Directory> Function() cacheDir,
  }) =>
      ApkDownloadService._(dio: dio, cacheDir: cacheDir);

  final Dio? _dioOverride;
  final Future<Directory> Function() _cacheDir;
  CancelToken? _cancelToken;
  Future<File>? _running;

  /// Hosts an update may come from. GitHub serves release files from its
  /// own storage after a redirect.
  static const trustedHosts = <String>{
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
    'weltenbibliothek-api.brandy13062.workers.dev',
  };

  /// True when [url] is HTTPS and points to a trusted host.
  static bool isTrustedUrl(String url) {
    final u = Uri.tryParse(url);
    return u != null &&
        u.scheme == 'https' &&
        trustedHosts.contains(u.host.toLowerCase());
  }

  Dio _dio() =>
      _dioOverride ??
      Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(minutes: 2),
        followRedirects: true,
        maxRedirects: 8,
      ));

  /// Downloads and checks the APK. [sha256] and [expectedSize] come from the
  /// update info; without them the size from the server is the only check.
  /// Only one download runs at a time: a second call gets the same result.
  Future<File> downloadApk({
    required String url,
    required String version,
    required void Function(ApkDownloadProgress) onProgress,
    String? sha256,
    int? expectedSize,
  }) {
    if (kIsWeb) {
      throw UnsupportedError('APK-Download auf Web nicht verfügbar');
    }
    final laufend = _running;
    if (laufend != null) return laufend;
    final f = _download(url, version, onProgress, sha256, expectedSize)
        .whenComplete(() => _running = null);
    _running = f;
    return f;
  }

  Future<File> _download(
    String url,
    String version,
    void Function(ApkDownloadProgress) onProgress,
    String? sha256,
    int? expectedSize,
  ) async {
    if (!isTrustedUrl(url)) {
      throw const ApkVerificationException(
          'Die Update-Adresse ist nicht vertrauenswürdig. '
          'Das Update wurde nicht geladen.');
    }
    final soll = sha256?.trim().toLowerCase();
    final dir = await _cacheDir();
    final safe = version.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
    // New name: files from the old loader may be incomplete and are ignored.
    final file = File('${dir.path}/weltenbibliothek-v$safe-geprueft.apk');
    await _aufraeumen(dir, keep: file.path);
    final part = File('${file.path}.part');
    final etagFile = File('${file.path}.etag');

    // Already there and checked before?
    if (await file.exists()) {
      try {
        await _verify(file, soll, expectedSize);
        final n = await file.length();
        onProgress(ApkDownloadProgress(
            receivedBytes: n,
            totalBytes: n,
            percent: 100,
            speedBytesPerSec: 0));
        return file;
      } on ApkVerificationException {
        await file.delete();
      }
    }

    final token = CancelToken();
    _cancelToken = token;
    final dio = _dio();
    var start = await part.exists() ? await part.length() : 0;
    final etag = start > 0 && await etagFile.exists()
        ? (await etagFile.readAsString()).trim()
        : '';
    if (start > 0 && expectedSize != null && start >= expectedSize) {
      // Too much or complete without a check: check it below by starting over.
      await part.delete();
      start = 0;
    }

    final resp = await dio.get<ResponseBody>(
      url,
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          if (start > 0) 'Range': 'bytes=$start-',
          if (start > 0 && etag.isNotEmpty) 'If-Range': etag,
        },
        validateStatus: (s) => s != null && (s == 200 || s == 206 || s == 416),
      ),
      cancelToken: token,
    );

    final status = resp.statusCode ?? 0;
    final realHost = resp.realUri.host.toLowerCase();
    if (resp.realUri.scheme != 'https' || !trustedHosts.contains(realHost)) {
      throw const ApkVerificationException(
          'Das Update wurde auf eine unbekannte Adresse umgeleitet. '
          'Es wurde nicht geladen.');
    }
    if (status == 416) {
      // The server has nothing after our bytes: the part file does not fit.
      await part.delete();
      await etagFile.delete().catchError((_) => etagFile);
      throw const ApkVerificationException(
          'Der begonnene Download passte nicht zur Datei auf dem Server. '
          'Bitte noch einmal tippen, er startet neu.');
    }

    var append = false;
    var total = 0;
    if (status == 206 && start > 0) {
      final cr = _contentRange(resp.headers.value('content-range'));
      if (cr == null || cr.$1 != start) {
        throw const ApkVerificationException(
            'Der Server hat einen falschen Teil der Datei geschickt. '
            'Bitte noch einmal tippen.');
      }
      append = true;
      total = cr.$2 ?? 0;
    } else if (status == 206) {
      // 206 without asking for a range: only fine when it starts at 0.
      final cr = _contentRange(resp.headers.value('content-range'));
      if (cr == null || cr.$1 != 0) {
        throw const ApkVerificationException(
            'Der Server hat einen falschen Teil der Datei geschickt. '
            'Bitte noch einmal tippen.');
      }
      total = cr.$2 ?? 0;
    } else {
      // Full answer: never append it to what we have.
      final cl = int.tryParse(resp.headers.value('content-length') ?? '');
      total = cl ?? 0;
    }
    if (total == 0 && expectedSize != null) total = expectedSize;
    if (expectedSize != null && total != 0 && total != expectedSize) {
      throw const ApkVerificationException(
          'Die Datei auf dem Server hat nicht die erwartete Größe. '
          'Das Update wurde nicht geladen.');
    }
    final neueEtag = resp.headers.value('etag') ?? '';
    if (neueEtag.isNotEmpty) {
      await etagFile.writeAsString(neueEtag, flush: true);
    }

    final sink =
        part.openWrite(mode: append ? FileMode.append : FileMode.write);
    var received = append ? start : 0;
    final sw = Stopwatch()..start();
    var lastBytes = received;
    var speed = 0.0;
    try {
      await for (final chunk in resp.data!.stream) {
        if (token.isCancelled) break;
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && received > total) {
          throw const ApkVerificationException(
              'Der Server hat mehr Daten geschickt als angekündigt.');
        }
        final ms = sw.elapsedMilliseconds;
        if (ms >= 300) {
          speed = (received - lastBytes) * 1000 / ms;
          sw.reset();
          lastBytes = received;
        }
        onProgress(ApkDownloadProgress(
          receivedBytes: received,
          totalBytes: total,
          percent: total > 0 ? received / total * 100 : 0,
          speedBytesPerSec: speed,
        ));
      }
    } on ApkVerificationException {
      await sink.close();
      await part.delete();
      rethrow;
    } finally {
      await sink.close().catchError((_) {});
    }
    if (token.isCancelled) {
      throw DioException(
          requestOptions: resp.requestOptions, type: DioExceptionType.cancel);
    }
    if (total > 0 && received < total) {
      // Connection ended early: keep the part file for the next try.
      throw DioException(
        requestOptions: resp.requestOptions,
        type: DioExceptionType.connectionError,
        message: 'Download unvollständig ($received von $total Bytes)',
      );
    }

    try {
      await _verify(part, soll, expectedSize ?? (total > 0 ? total : null));
    } on ApkVerificationException {
      await part.delete();
      await etagFile.delete().catchError((_) => etagFile);
      rethrow;
    }
    if (await file.exists()) await file.delete();
    final fertig = await part.rename(file.path);
    await etagFile.delete().catchError((_) => etagFile);
    return fertig;
  }

  /// Removes APKs and part files of other versions and the old unchecked
  /// file of this version, so the cache does not fill up.
  static Future<void> _aufraeumen(Directory dir, {required String keep}) async {
    try {
      await for (final e in dir.list()) {
        final name = e.path.split(RegExp(r'[\\/]')).last;
        if (!name.startsWith('weltenbibliothek-v')) continue;
        if (e.path == keep || e.path.startsWith('$keep.')) continue;
        if (e is File) await File(e.path).delete();
      }
    } catch (_) {
      // Cleanup is best effort; the download itself does not depend on it.
    }
  }

  /// "bytes 100-199/1234" -> (100, 1234); total may be "*" -> null.
  static (int, int?)? _contentRange(String? v) {
    final m =
        RegExp(r'^bytes\s+(\d+)-(\d+)/(\d+|\*)$').firstMatch((v ?? '').trim());
    if (m == null) return null;
    return (int.parse(m.group(1)!), int.tryParse(m.group(3)!));
  }

  /// Checks size, ZIP header and SHA-256. Throws [ApkVerificationException].
  static Future<void> _verify(File f, String? sha, int? size) async {
    final n = await f.length();
    if (size != null && n != size) {
      throw ApkVerificationException(
          'Die geladene Datei ist unvollständig ($n von $size Bytes).');
    }
    final kopf = await f
        .openRead(0, 4)
        .fold<List<int>>(<int>[], (alle, teil) => alle..addAll(teil));
    if (kopf.length < 4 ||
        kopf[0] != 0x50 ||
        kopf[1] != 0x4b ||
        kopf[2] != 0x03 ||
        kopf[3] != 0x04) {
      throw const ApkVerificationException(
          'Die geladene Datei ist keine App-Datei. '
          'Das Update wurde nicht installiert.');
    }
    if (sha != null && sha.isNotEmpty) {
      final ist = (await sha256.bind(f.openRead()).first).toString();
      if (ist != sha) {
        throw const ApkVerificationException(
            'Die geladene Datei ist beschädigt oder verändert '
            '(Prüfsumme passt nicht). Sie wurde gelöscht.');
      }
    }
  }

  /// Size of the APK for the button label.
  Future<int?> getApkFileSize(String url) async {
    if (!isTrustedUrl(url)) return null;
    try {
      final resp = await _dio().head<void>(url);
      final cl = resp.headers.value(Headers.contentLengthHeader);
      return cl != null ? int.tryParse(cl) : null;
    } catch (_) {
      return null;
    }
  }

  /// Cancels the running download, the part file stays for later.
  void cancel() {
    _cancelToken?.cancel('user-cancelled');
    _cancelToken = null;
  }

  /// Opens the APK in the system installer. Returns false if not possible.
  Future<bool> installApk(File file) async {
    if (kIsWeb) return false;
    try {
      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );
      if (kDebugMode) {
        debugPrint('[ApkInstall] type=${result.type} msg=${result.message}');
      }
      return result.type == ResultType.done;
    } catch (e) {
      if (kDebugMode) debugPrint('[ApkInstall] Fehler: $e');
      return false;
    }
  }
}
