// Switches the admin sets under System > Schalter (table feature_flags,
// readable by everyone). The app acts on the known ones:
//   maintenance        notice "Wartungsarbeiten" on the start screen and in
//                      every world, text from the switch's value
//   banner_<world>     notice inside that world, text from the value
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// One notice to show, with a stable id so a closed notice stays closed
/// until its text changes.
class RemoteNotice {
  const RemoteNotice({
    required this.id,
    required this.title,
    required this.text,
    required this.maintenance,
  });
  final String id;
  final String title;
  final String text;
  final bool maintenance;
}

class RemoteSwitches extends ChangeNotifier {
  RemoteSwitches._();
  static final RemoteSwitches instance = RemoteSwitches._();

  static const Duration _maxAge = Duration(minutes: 5);
  static const String maintenanceText =
      'Wir arbeiten gerade an der Weltenbibliothek. Einiges kann kurz '
      'nicht funktionieren.';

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
  /// comes first; a world banner needs a text.
  RemoteNotice? noticeFor(String? world) {
    final m = _on('maintenance');
    if (m != null) {
      final t = (m['value'] as String?)?.trim() ?? '';
      final text = t.isEmpty ? maintenanceText : t;
      return RemoteNotice(
          id: 'maintenance|${text.hashCode}',
          title: 'Wartungsarbeiten',
          text: text,
          maintenance: true);
    }
    if (world == null) return null;
    final b = _on('banner_$world');
    final t = (b?['value'] as String?)?.trim() ?? '';
    if (b == null || t.isEmpty) return null;
    return RemoteNotice(
        id: 'banner_$world|${t.hashCode}',
        title: 'Hinweis',
        text: t,
        maintenance: false);
  }
}
