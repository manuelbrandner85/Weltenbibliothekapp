// Jumps to a message in a long chat list and lets it light up briefly.
//
// The list builds items lazily, so a message far away has no widget yet. The
// controller first scrolls close to the estimated position, then, once the
// item is built, centres it exactly with Scrollable.ensureVisible.

import 'dart:async';

import 'package:flutter/widgets.dart';

class ChatJumpController extends ChangeNotifier {
  final Map<String, GlobalKey> _keys = {};
  String? _highlighted;
  Timer? _timer;

  /// Id of the message that is lit up right now, or null.
  String? get highlighted => _highlighted;

  static String idOf(Map<String, dynamic> m) =>
      (m['message_id'] ?? m['id'] ?? m['timestamp'] ?? '').toString();

  /// Stable key for the widget of message [id].
  GlobalKey keyFor(String id) => _keys.putIfAbsent(id, GlobalKey.new);

  /// Forgets keys of messages that are gone (6 h cleanup, deletions).
  void keepOnly(Iterable<String> ids) {
    final keep = ids.toSet();
    _keys.removeWhere((k, _) => !keep.contains(k));
  }

  /// Offset to try first when the item is not built: the same share of the
  /// scroll range as the item's share of the list.
  static double estimate(int index, int total, double maxExtent) {
    if (total <= 1 || maxExtent <= 0) return 0;
    final f = (index / (total - 1)).clamp(0.0, 1.0);
    return f * maxExtent;
  }

  /// Scrolls to the message and lights it up. [index] and [total] are the
  /// position in the visible list (for the first estimate).
  Future<bool> jump(
    ScrollController scroll,
    String id, {
    required int index,
    required int total,
  }) async {
    if (id.isEmpty || !scroll.hasClients) return false;
    var ctx = _keys[id]?.currentContext;
    if (ctx == null) {
      final pos = scroll.position;
      scroll.jumpTo(estimate(index, total, pos.maxScrollExtent));
      await WidgetsBinding.instance.endOfFrame;
      ctx = _keys[id]?.currentContext;
    }
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(
        ctx,
        alignment: 0.4,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
    _light(id);
    return ctx != null;
  }

  void _light(String id) {
    _timer?.cancel();
    _highlighted = id;
    notifyListeners();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      _highlighted = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
