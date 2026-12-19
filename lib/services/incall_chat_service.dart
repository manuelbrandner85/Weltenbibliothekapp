/// 💬 In-Call Text-Chat via LiveKit DataChannel
///
/// Ermöglicht Text-Nachrichten innerhalb eines laufenden LiveKit-Calls.
/// Kein Server-Backend nötig — rein P2P via DataChannel.
///
/// DataChannel-Protokoll:
///   {type: 'incall_chat', text: '...', name: '...', identity: '...'}
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import 'chat/chat_word_filter_service.dart';
import 'live_tools.dart' show clipText;

/// Longest chat line in a live room.
const maxInCallText = 500;

class InCallMessage {
  final String identity;
  final String name;
  final String text;
  final DateTime timestamp;
  final bool isLocal;

  const InCallMessage({
    required this.identity,
    required this.name,
    required this.text,
    required this.timestamp,
    required this.isLocal,
  });
}

class InCallChatService {
  InCallChatService._();
  static final InCallChatService instance = InCallChatService._();

  final StreamController<InCallMessage> _ctrl =
      StreamController<InCallMessage>.broadcast();
  Stream<InCallMessage> get messageStream => _ctrl.stream;

  // Ungelesene Nachrichten-Zähler (nur wenn Panel geschlossen)
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  final _unreadNotifier = ValueNotifier<int>(0);
  ValueNotifier<int> get unreadNotifier => _unreadNotifier;

  final List<InCallMessage> _history = [];
  List<InCallMessage> get history => List.unmodifiable(_history);

  lk.Room? _room;
  String? _localIdentity;
  String? _localName;

  void attachRoom(lk.Room room, String identity, String name) {
    _room = room;
    _localIdentity = identity;
    _localName = name;
  }

  void detachRoom() {
    _room = null;
    _localIdentity = null;
    _localName = null;
    _history.clear();
    _unreadCount = 0;
    _unreadNotifier.value = 0;
  }

  /// Wird aufgerufen wenn das Chat-Panel geöffnet wird.
  void markAllRead() {
    _unreadCount = 0;
    _unreadNotifier.value = 0;
  }

  /// Verarbeitet eingehende DataChannel-Pakete.
  void handleIncomingData(Map<dynamic, dynamic> data, lk.Participant? from) {
    try {
      // Who sent it comes from LiveKit, never from the packet.
      if (from == null || from.identity.isEmpty) return;
      final text = clipText(data['text'], maxInCallText);
      if (text.isEmpty) return;
      // Lines with blocked words are not shown (the sender's phone stops
      // them too, this catches changed apps).
      if (ChatWordFilterService.instance.firstHit(text) != null) return;
      final identity = from.identity;
      final name = from.name.isNotEmpty ? clipText(from.name, 60) : 'Mitglied';

      final msg = InCallMessage(
        identity: identity,
        name: name,
        text: text,
        timestamp: DateTime.now(),
        isLocal: false,
      );
      _history.add(msg);
      _ctrl.add(msg);
      _unreadCount++;
      _unreadNotifier.value = _unreadCount;
    } catch (e) {
      if (kDebugMode) debugPrint('incall_chat_service: silent catch -> $e');
    }
  }

  /// Sends a line to everybody. Null when it went out, else a message.
  Future<String?> sendMessage(String text) async {
    final trimmed = clipText(text, maxInCallText);
    if (trimmed.isEmpty) return null;
    final hit = ChatWordFilterService.instance.firstHit(trimmed);
    if (hit != null) {
      return 'Die Nachricht enthält ein gesperrtes Wort: "${hit.trim()}".';
    }
    final lp = _room?.localParticipant;
    if (lp == null) return 'Du bist gerade nicht im Live.';

    final msg = InCallMessage(
      identity: _localIdentity ?? 'local',
      name: _localName ?? 'Du',
      text: trimmed,
      timestamp: DateTime.now(),
      isLocal: true,
    );
    _history.add(msg);
    _ctrl.add(msg);

    try {
      await lp.publishData(
        utf8.encode(jsonEncode({
          'type': 'incall_chat',
          'text': trimmed,
          'identity': _localIdentity ?? '',
          'name': _localName ?? '',
        })),
        reliable: true,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ InCallChat send error: $e');
      return 'Die Nachricht kam nicht an. Bitte noch einmal.';
    }
    return null;
  }

  void dispose() {
    _ctrl.close();
    _unreadNotifier.dispose();
  }
}
