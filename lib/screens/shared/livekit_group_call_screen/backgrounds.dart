part of '../livekit_group_call_screen.dart';

/// Photo behind a live room, chosen by the user.
class _RoomBackground extends StatelessWidget {
  const _RoomBackground({required this.world, required this.theme});

  final String world;
  final RoomTheme theme;

  @override
  Widget build(BuildContext context) => theme == RoomTheme.standard
      ? LivePicture.room(world)
      : LivePicture('assets/live/style_${theme.name}.webp');
}
