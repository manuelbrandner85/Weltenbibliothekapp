// Every world has one live room, every private room has its own.

import 'package:flutter/material.dart';

import '../screens/shared/livekit_prejoin_screen.dart';
import 'live_tools.dart' show isPrivateLive, privateLiveName;
import 'shared_answers.dart';
import 'storage_service.dart';

const worldNames = {
  'materie': 'Materie',
  'energie': 'Energie',
  'ursprung': 'Ursprung',
  'vorhang': 'Vorhang',
};

const _places = {
  'materie': 'Lesesaal',
  'energie': 'Stiller Raum',
  'ursprung': 'Am Feuer',
  'vorhang': 'Kleines Theater',
};

String liveRoomName(String world) => 'wb-$world-live';

/// Name of the live room as shown to members.
String liveRoomLabel(String world) => _places[world] ?? 'Live-Raum';

/// Names of private rooms whose live was opened on this phone.
final Map<String, String> _privateTitles = {};

/// Name shown for a live: the private room, or the place of the world.
String liveTitle(String? roomName, String world) => isPrivateLive(roomName)
    ? _privateTitles[roomName] ?? 'Privater Raum'
    : liveRoomLabel(world);

/// Opens the live of a private room. The server lets only its members and
/// the main admin in.
Future<void> openPrivateLive(
  BuildContext context, {
  required String roomId,
  required String title,
  required String world,
}) {
  final room = privateLiveName(roomId);
  _privateTitles[room] = title;
  return _openPreJoin(context, room, world);
}

/// Opens the page before the call.
Future<void> openLive(BuildContext context, String world) =>
    _openPreJoin(context, liveRoomName(world), world);

Future<void> _openPreJoin(BuildContext context, String roomName, String world) {
  final s = StorageService();
  final name = memberName();
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => LiveKitPreJoinScreen(
        roomName: roomName,
        world: world,
        displayName: name.isEmpty ? 'Mitglied' : name,
        avatarUrl: s.getMaterieProfile()?.avatarUrl ??
            s.getEnergieProfile()?.avatarUrl,
      ),
    ),
  );
}
