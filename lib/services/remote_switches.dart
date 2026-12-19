// Switches the admin sets under System > Schalter (table feature_flags,
// readable by everyone). The app acts on the known ones:
//   maintenance        notice "Wartungsarbeiten" on the start screen and in
//                      every world, text from the switch's value
//   banner_<world>     notice inside that world, text from the value
//
// Value format (see [NoticeValue]): the human text comes first, optional
// settings follow in a trailer line, so plain-text values written by older
// admin versions keep working and older apps still show the text first.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Kinds of a world notice. Maintenance has its own look.
class NoticeKind {
  static const String info = 'info';
  static const String warn = 'warn';
  static const String good = 'good';
  static const String maintenance = 'maintenance';

  static const List<String> worldKinds = [info, warn, good];

  static String normalize(String? k) => (k == warn || k == good) ? k! : info;

  /// German label shown to the admin.
  static String label(String k) {
    switch (k) {
      case warn:
        return 'Achtung';
      case good:
        return 'Gute Nachricht';
      case maintenance:
        return 'Wartung';
      default:
        return 'Info';
    }
  }

  /// Card title shown to users.
  static String title(String k) {
    switch (k) {
      case warn:
        return 'Achtung';
      case good:
        return 'Gute Nachricht';
      case maintenance:
        return 'Wartungsarbeiten';
      default:
        return 'Hinweis';
    }
  }
}

/// The parsed value of a notice switch: text plus optional kind, automatic
/// end ([until]) and, for maintenance, the expected end ([end]).
class NoticeValue {
  const NoticeValue({
    this.text = '',
    this.kind = NoticeKind.info,
    this.until,
    this.end,
  });

  final String text;
  final String kind;
  final DateTime? until;
  final DateTime? end;

  /// Marks the settings trailer: newline, invisible separator U+2063, "wb:".
  static const String metaMark = '\n⁣wb:';

  /// Longest text the admin can enter (the server allows more for settings).
  static const int maxText = 300;

  static DateTime? _date(Object? v) {
    if (v is! String || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  static NoticeValue _fromMap(String text, Map m) => NoticeValue(
        text: text.trim(),
        kind: NoticeKind.normalize(
            m['type'] is String ? m['type'] as String : null),
        until: _date(m['until']),
        end: _date(m['end']),
      );

  /// Reads plain text, "text + trailer" and a whole JSON object
  /// `{"text":..., "type":..., "until":..., "end":...}`.
  static NoticeValue parse(String? raw) {
    final s = raw ?? '';
    final at = s.lastIndexOf(metaMark);
    if (at >= 0) {
      try {
        final m = jsonDecode(s.substring(at + metaMark.length));
        if (m is Map) return _fromMap(s.substring(0, at), m);
      } catch (_) {/* broken trailer: treat everything as text */}
    }
    final t = s.trim();
    if (t.startsWith('{') && t.endsWith('}')) {
      try {
        final m = jsonDecode(t);
        if (m is Map && m['text'] is String) {
          return _fromMap(m['text'] as String, m);
        }
      } catch (_) {/* not JSON after all */}
    }
    return NoticeValue(text: t);
  }

  /// Text first; settings only when something differs from the default, so
  /// a plain info notice without end stays plain text.
  String encode() {
    final meta = <String, String>{
      if (kind != NoticeKind.info) 'type': kind,
      if (until != null) 'until': until!.toUtc().toIso8601String(),
      if (end != null) 'end': end!.toUtc().toIso8601String(),
    };
    final t = text.trim();
    if (meta.isEmpty) return t;
    return '$t$metaMark${jsonEncode(meta)}';
  }

  bool expiredAt(DateTime now) => until != null && !now.isBefore(until!);

  /// "22:00 Uhr" for today, "morgen 0:00 Uhr", otherwise "20.12. 22:00 Uhr"
  /// (local time).
  static String timeLabel(DateTime t, DateTime now) {
    final l = t.toLocal();
    final n = now.toLocal();
    final hm = '${l.hour}:${l.minute.toString().padLeft(2, '0')} Uhr';
    final day = DateTime.utc(l.year, l.month, l.day);
    final today = DateTime.utc(n.year, n.month, n.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return hm;
    if (diff == 1) return 'morgen $hm';
    return '${l.day}.${l.month}. $hm';
  }

  NoticeValue copyWith({String? text, String? kind}) => NoticeValue(
      text: text ?? this.text, kind: kind ?? this.kind, until: until, end: end);
}

/// One notice to show, with a stable id so a closed notice stays closed
/// until the admin changes it.
class RemoteNotice {
  const RemoteNotice({
    required this.id,
    required this.title,
    required this.text,
    required this.maintenance,
    this.kind = NoticeKind.info,
    this.until,
    this.end,
  });
  final String id;
  final String title;
  final String text;
  final bool maintenance;

  /// One of [NoticeKind]; maintenance notices use [NoticeKind.maintenance].
  final String kind;

  /// The notice disappears by itself at this time.
  final DateTime? until;

  /// Maintenance only: expected end, shown as "voraussichtlich bis ...".
  final DateTime? end;

  /// Builds the notice users see for [key] with [raw] value, or null when
  /// there is nothing to show (no text for a world notice, or expired).
  static RemoteNotice? fromValue(String key, String? raw, {DateTime? now}) {
    final v = NoticeValue.parse(raw);
    if (v.expiredAt(now ?? DateTime.now())) return null;
    final id = '$key|${(raw ?? '').hashCode}';
    if (key == 'maintenance') {
      return RemoteNotice(
        id: id,
        title: NoticeKind.title(NoticeKind.maintenance),
        text: v.text.isEmpty ? RemoteSwitches.maintenanceText : v.text,
        maintenance: true,
        kind: NoticeKind.maintenance,
        until: v.until,
        end: v.end,
      );
    }
    if (v.text.isEmpty) return null;
    return RemoteNotice(
      id: id,
      title: NoticeKind.title(v.kind),
      text: v.text,
      maintenance: false,
      kind: v.kind,
      until: v.until,
    );
  }
}

class RemoteSwitches extends ChangeNotifier {
  RemoteSwitches._();
  static final RemoteSwitches instance = RemoteSwitches._();

  static const Duration _maxAge = Duration(minutes: 5);
  static const String maintenanceText =
      'Wir arbeiten gerade an der Weltenbibliothek. Einiges kann kurz '
      'nicht funktionieren.';

  /// Every key an app feature reads. The admin page shows only these.
  static const List<String> worlds = [
    'energie',
    'materie',
    'ursprung',
    'vorhang'
  ];
  static const List<String> knownKeys = [
    'maintenance',
    'banner_energie',
    'banner_materie',
    'banner_ursprung',
    'banner_vorhang',
  ];

  List<Map<String, dynamic>> _rows = const [];
  DateTime? _loadedAt;
  bool _loading = false;

  /// Reads the switches again when the last read is older than five minutes.
  Future<void> refresh({bool force = false}) async {
    final at = _loadedAt;
    if (_loading) return;
    if (!force && at != null && DateTime.now().difference(at) < _maxAge) {
      return;
    }
    _loading = true;
    try {
      final rows = await Supabase.instance.client
          .from('feature_flags')
          .select('key,enabled,world,value');
      _rows = (rows as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
      _loadedAt = DateTime.now();
      notifyListeners();
    } catch (e) {
      // Offline or not reachable: keep what we had, try again next time.
      if (kDebugMode) debugPrint('RemoteSwitches: $e');
    } finally {
      _loading = false;
    }
  }

  /// For tests and previews.
  @visibleForTesting
  void debugSetRows(List<Map<String, dynamic>> rows) {
    _rows = rows;
    _loadedAt = DateTime.now();
    notifyListeners();
  }

  Map<String, dynamic>? _on(String key) {
    for (final r in _rows) {
      if (r['key'] == key && r['enabled'] == true) return r;
    }
    return null;
  }

  /// The notice for the start screen ([world] null) or a world. Maintenance
  /// comes first; a world notice needs a text. Expired notices are skipped.
  RemoteNotice? noticeFor(String? world, {DateTime? now}) {
    final m = _on('maintenance');
    if (m != null) {
      final n = RemoteNotice.fromValue('maintenance', m['value'] as String?,
          now: now);
      if (n != null) return n;
    }
    if (world == null) return null;
    final key = 'banner_$world';
    final b = _on(key);
    if (b == null) return null;
    return RemoteNotice.fromValue(key, b['value'] as String?, now: now);
  }
}
