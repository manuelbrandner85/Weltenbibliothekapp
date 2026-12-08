// Every world has one live room.

import 'package:flutter/material.dart';

import '../screens/shared/livekit_prejoin_screen.dart';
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

/// Opens the page before the call.
Future<void> openLive(BuildContext context, String world) {
  final s = StorageService();
  final name = memberName();
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => LiveKitPreJoinScreen(
        roomName: liveRoomName(world),
        world: world,
        displayName: name.isEmpty ? 'Mitglied' : name,
        avatarUrl: s.getMaterieProfile()?.avatarUrl ??
            s.getEnergieProfile()?.avatarUrl,
      ),
    ),
  );
}
