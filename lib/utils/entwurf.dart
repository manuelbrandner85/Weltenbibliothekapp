import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Text field content that survives leaving the page: what was typed is kept
/// on the phone under [schluessel] until the field is emptied (sent, saved)
/// or [fertig] is called. Call [laden] once to bring it back.
class EntwurfController extends TextEditingController {
  EntwurfController(String schluessel, {super.text})
      : _key = 'entwurf_$schluessel' {
    addListener(_geaendert);
  }

  final String _key;
  Timer? _timer;
  String? _gemerkt;
  bool _zu = false;

  /// Puts the kept text into the field, unless something is in it already.
  /// True when there was one.
  Future<bool> laden() async {
    final p = await SharedPreferences.getInstance();
    final alt = p.getString(_key) ?? '';
    _gemerkt = alt;
    if (_zu || alt.isEmpty || text.isNotEmpty) return false;
    value = TextEditingValue(
        text: alt, selection: TextSelection.collapsed(offset: alt.length));
    return true;
  }

  void _geaendert() {
    if (text == _gemerkt) return;
    _timer?.cancel();
    // An emptied field is stored at once, so a sent text never comes back.
    if (text.isEmpty) {
      _merke();
    } else {
      _timer = Timer(const Duration(milliseconds: 400), _merke);
    }
  }

  void _merke() {
    _timer?.cancel();
    final t = text;
    if (t == _gemerkt) return;
    _gemerkt = t;
    unawaited(_schreibe(_key, t));
  }

  static Future<void> _schreibe(String key, String t) async {
    final p = await SharedPreferences.getInstance();
    if (t.trim().isEmpty) {
      await p.remove(key);
    } else {
      await p.setString(key, t);
    }
  }

  /// The text has been saved: nothing is left to bring back.
  Future<void> fertig() async {
    _timer?.cancel();
    removeListener(_geaendert);
    _gemerkt = '';
    await _schreibe(_key, '');
  }

  /// The text is stored elsewhere now. Unlike after [fertig] the page stays
  /// open: what is typed next is kept again.
  Future<void> gesichert() async {
    _timer?.cancel();
    _gemerkt = text;
    await _schreibe(_key, '');
  }

  @override
  void dispose() {
    _zu = true;
    if (_timer?.isActive ?? false) _merke();
    _timer?.cancel();
    super.dispose();
  }
}
