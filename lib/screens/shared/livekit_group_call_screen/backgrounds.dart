part of '../livekit_group_call_screen.dart';

/// Photo behind a live room: every world has its own fixed picture.
class _RoomBackground extends StatelessWidget {
  const _RoomBackground({required this.world});

  final String world;

  @override
  Widget build(BuildContext context) => LivePicture.room(world);
}
