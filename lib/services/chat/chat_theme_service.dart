// Personal look of the live chat, saved on the device for each world.
//
// The person picks the photo behind the chat, the text size, how dark the
// photo is and whether the light in the room moves. Nothing is sent to the
// server.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One photo the chat can show behind the messages.
class ChatBackdrop {
  const ChatBackdrop(this.key, this.label, this.asset);
  final String key;
  final String label;

  /// Null: the live room of the world.
  final String? asset;
}

class ChatPersonalTheme {
  const ChatPersonalTheme({
    this.backdrop = 'welt',
    this.textScale = 1.0,
    this.dim = 0.70,
    this.motion = true,
    this.compact = false,
  });

  /// Key of a [ChatBackdrop].
  final String backdrop;

  /// 0.9 small, 1.0 normal, 1.15 large, 1.3 very large.
  final double textScale;

  /// Darkness over the photo, 0.5 to 0.9.
  final double dim;

  /// Floating light in the room. Off when the phone asks for less motion.
  final bool motion;

  /// Less space between messages.
  final bool compact;

  static const List<ChatBackdrop> backdrops = <ChatBackdrop>[
    ChatBackdrop('welt', 'Raum der Welt', null),
    ChatBackdrop('bibliothek', 'Bibliothek', 'assets/live/library.webp'),
    ChatBackdrop('bergsee', 'Bergsee', 'assets/live/nature_bergsee.webp'),
    ChatBackdrop('wald', 'Wald', 'assets/live/nature_wald.webp'),
    ChatBackdrop('meer', 'Meer', 'assets/live/nature_meer.webp'),
    ChatBackdrop('regen', 'Regen am Fenster', 'assets/live/nature_regen.webp'),
  ];

  static const List<double> textScales = <double>[0.9, 1.0, 1.15, 1.3];

  /// Photo for [roomAsset] (the world room) or the chosen backdrop.
  String assetFor(String roomAsset) {
    for (final b in backdrops) {
      if (b.key == backdrop) return b.asset ?? roomAsset;
    }
    return roomAsset;
  }

  ChatPersonalTheme copyWith({
    String? backdrop,
    double? textScale,
    double? dim,
    bool? motion,
    bool? compact,
  }) =>
      ChatPersonalTheme(
        backdrop: backdrop ?? this.backdrop,
        textScale: textScale ?? this.textScale,
        dim: dim ?? this.dim,
        motion: motion ?? this.motion,
        compact: compact ?? this.compact,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'backdrop': backdrop,
        'text_scale': textScale,
        'dim': dim,
        'motion': motion,
        'compact': compact,
      };

  /// Reads saved values; unknown or broken values fall back to defaults.
  factory ChatPersonalTheme.fromJson(Map<String, dynamic> j) {
    const d = ChatPersonalTheme();
    final b = j['backdrop'];
    final known = backdrops.any((x) => x.key == b);
    final ts = (j['text_scale'] as num?)?.toDouble();
    final dim = (j['dim'] as num?)?.toDouble();
    return ChatPersonalTheme(
      backdrop: known ? b as String : d.backdrop,
      textScale: ts != null && textScales.contains(ts) ? ts : d.textScale,
      dim: dim != null && dim >= 0.5 && dim <= 0.9 ? dim : d.dim,
      motion: j['motion'] is bool ? j['motion'] as bool : d.motion,
      compact: j['compact'] is bool ? j['compact'] as bool : d.compact,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ChatPersonalTheme &&
      other.backdrop == backdrop &&
      other.textScale == textScale &&
      other.dim == dim &&
      other.motion == motion &&
      other.compact == compact;

  @override
  int get hashCode => Object.hash(backdrop, textScale, dim, motion, compact);
}

class ChatThemeService extends ChangeNotifier {
  ChatThemeService._();
  static final ChatThemeService instance = ChatThemeService._();

  final Map<String, ChatPersonalTheme> _themes = <String, ChatPersonalTheme>{};
  final Set<String> _loaded = <String>{};

  static String _key(String world) => 'chat_theme_v1_$world';

  /// Current look for [world] (defaults until [load] finished).
  ChatPersonalTheme of(String world) =>
      _themes[world] ?? const ChatPersonalTheme();

  Future<void> load(String world) async {
    if (_loaded.contains(world)) return;
    _loaded.add(world);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(world));
      if (raw == null) return;
      final j = json.decode(raw);
      if (j is Map) {
        _themes[world] =
            ChatPersonalTheme.fromJson(Map<String, dynamic>.from(j));
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[ChatTheme] load failed: $e');
    }
  }

  Future<void> save(String world, ChatPersonalTheme theme) async {
    _themes[world] = theme;
    _loaded.add(world);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(world), json.encode(theme.toJson()));
    } catch (e) {
      if (kDebugMode) debugPrint('[ChatTheme] save failed: $e');
    }
  }

  @visibleForTesting
  void resetForTest() {
    _themes.clear();
    _loaded.clear();
  }
}
