import 'dart:async';

import 'package:http/http.dart' as http;

import 'letzter_stand.dart';

/// Remembers whether our own servers (Supabase, Cloudflare Workers) answer.
/// Many services turn a failed request into an empty list; with this an empty
/// list can tell "nothing there" from "server not reachable".
class ServerStatus {
  ServerStatus._();

  static bool _lastFailed = false;
  static DateTime _failedAt = DateTime(2000);

  /// The last answer was a failure, or one came in a moment ago (screens load
  /// several things at once).
  static bool get failing =>
      _lastFailed ||
      DateTime.now().difference(_failedAt) < const Duration(seconds: 3);

  static void report({required bool ok}) {
    _lastFailed = !ok;
    if (!ok) _failedAt = DateTime.now();
  }

  static void reset() {
    _lastFailed = false;
    _failedAt = DateTime(2000);
  }
}

/// Passes every request through unchanged and only watches the answers.
/// Installed for the whole app with [http.runWithClient] in main.dart.
class ServerStatusClient extends http.BaseClient {
  ServerStatusClient(this._inner);

  final http.Client _inner;

  static bool _watched(http.BaseRequest r) =>
      r.method == 'GET' &&
      (r.url.host.endsWith('.supabase.co') ||
          r.url.host.endsWith('.workers.dev'));

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!_watched(request)) return _inner.send(request);
    final merken = LetzterStand.passt(request);
    if (LetzterStand.nurGespeichert) {
      final alt = merken ? await LetzterStand.lies(request) : null;
      if (alt != null) return alt;
      throw http.ClientException('not kept on the phone', request.url);
    }
    // Callers give up after a few seconds without telling the client.
    final slow =
        Timer(const Duration(seconds: 5), () => ServerStatus.report(ok: false));
    try {
      final response = await _inner.send(request);
      final code = response.statusCode;
      final ok = code < 500 && code != 429;
      ServerStatus.report(ok: ok);
      if (!merken) return response;
      if (!ok) return await LetzterStand.lies(request) ?? response;
      if (code != 200) return response;
      final bytes = await response.stream.toBytes();
      unawaited(LetzterStand.merke(request, bytes));
      return http.StreamedResponse(Stream.value(bytes), code,
          contentLength: bytes.length,
          request: response.request,
          headers: response.headers,
          isRedirect: response.isRedirect,
          persistentConnection: response.persistentConnection,
          reasonPhrase: response.reasonPhrase);
    } catch (_) {
      ServerStatus.report(ok: false);
      final alt = merken ? await LetzterStand.lies(request) : null;
      if (alt != null) return alt;
      rethrow;
    } finally {
      slow.cancel();
    }
  }

  @override
  void close() => _inner.close();
}
