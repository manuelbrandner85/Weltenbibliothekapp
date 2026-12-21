// Everything about the calls with one person (or one group): call, write,
// how often and how long we talked, and every single call.

import 'package:flutter/material.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_favourites.dart';
import '../../services/calls/call_log_groups.dart';
import 'anrufe_screen.dart' show callLine, callWhen;
import 'call_list_parts.dart';
import 'call_screen.dart' show CallAvatar, callBackdrop;
import 'call_sheets.dart';

/// What the page wants done; the call list does it.
enum CallDetailAction { call, video, message, remind, removeAll }

class CallDetailScreen extends StatelessWidget {
  const CallDetailScreen({
    super.key,
    required this.calls,
    required this.now,
    required this.favourites,
    required this.onFavourite,
  });

  /// Every call with these people, newest first. Never empty.
  final List<CallLogEntry> calls;
  final DateTime now;
  final CallFavourites favourites;
  final ValueChanged<CallMember> onFavourite;

  @override
  Widget build(BuildContext context) {
    final newest = calls.first;
    final people = newest.others.where((m) => m.id.isNotEmpty).toList();
    final one = people.length == 1 ? people.first : null;
    void done(CallDetailAction a) => Navigator.pop(context, a);
    return Scaffold(
      backgroundColor: CallInk.page,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: CallInk.page,
            surfaceTintColor: Colors.transparent,
            foregroundColor: CallInk.text,
            expandedHeight: 264,
            actions: [
              if (one != null)
                ValueListenableBuilder<List<FavouritePerson>>(
                  valueListenable: favourites.people,
                  builder: (_, __, ___) {
                    final fav = favourites.isFavourite(one.id);
                    return IconButton(
                      tooltip:
                          fav ? 'Aus den Favoriten nehmen' : 'Zu den Favoriten',
                      onPressed: () => onFavourite(one),
                      icon: Icon(
                          fav ? Icons.star_rounded : Icons.star_border_rounded,
                          color: fav ? CallInk.gold : CallInk.text2),
                    );
                  },
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(callBackdrop,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x800E0B16), CallInk.page],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CallAvatar(
                              name: callTitle(newest),
                              url: one?.avatar,
                              size: 104),
                          const SizedBox(height: 14),
                          Text(callTitle(newest),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: CallInk.text,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                              'Zuletzt ${callWhen(newest.when, now).replaceFirst('Heute', 'heute').replaceFirst('Gestern', 'gestern')} Uhr',
                              style: const TextStyle(
                                  color: CallInk.text2, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (people.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Action(Icons.phone_rounded, 'Anrufen',
                        () => done(CallDetailAction.call),
                        strong: true),
                    _Action(Icons.videocam_rounded, 'Video',
                        () => done(CallDetailAction.video)),
                    if (one != null) ...[
                      _Action(Icons.chat_bubble_outline_rounded, 'Nachricht',
                          () => done(CallDetailAction.message)),
                      _Action(Icons.notifications_active_rounded, 'Erinnern',
                          () => done(CallDetailAction.remind)),
                    ],
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: CallSumsCard(
                title: 'In deiner Anrufliste', sums: CallSums(calls)),
          ),
          if (newest.others.length > 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Text(
                    'Dabei: ${newest.others.map((m) => m.name).join(', ')}',
                    style: const TextStyle(
                        color: CallInk.text2, fontSize: 14, height: 1.45)),
              ),
            ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text('Alle Anrufe',
                  style: TextStyle(color: CallInk.text3, fontSize: 13)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: DecoratedSliver(
              decoration: callCard(),
              sliver: SliverList.separated(
                itemCount: calls.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 50, color: CallInk.line),
                itemBuilder: (_, i) => _OneCall(calls[i], now),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                    foregroundColor: CallInk.missed,
                    minimumSize: const Size(0, 48)),
                onPressed: () => done(CallDetailAction.removeAll),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                label: Text(calls.length == 1
                    ? 'Aus der Liste entfernen'
                    : 'Alle ${calls.length} Anrufe entfernen'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap, {this.strong = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: strong ? CallInk.gold : CallInk.goldSoft,
                    ),
                    child: Icon(icon,
                        size: 22, color: strong ? CallInk.page : CallInk.gold),
                  ),
                  const SizedBox(height: 8),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: CallInk.text2, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _OneCall extends StatelessWidget {
  const _OneCall(this.e, this.now);
  final CallLogEntry e;
  final DateTime now;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Icon(
                e.outgoing
                    ? Icons.north_east_rounded
                    : Icons.south_west_rounded,
                size: 18,
                color: e.missed ? CallInk.missed : CallInk.gold),
            const SizedBox(width: 16),
            Expanded(
              child: Text(callLine(e),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: e.missed ? CallInk.missed : CallInk.text,
                      fontSize: 15)),
            ),
            const SizedBox(width: 12),
            Text(callWhen(e.when, now),
                style: const TextStyle(
                    color: CallInk.text3,
                    fontSize: 13,
                    fontFeatures: [FontFeature.tabularFigures()])),
          ],
        ),
      );
}
