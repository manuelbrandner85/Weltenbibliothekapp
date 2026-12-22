// Parts at the top of the friends area: the search field, the row of
// favourites, who is online now, and the short introduction at the first
// visit.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/calls/call_favourites.dart';
import '../../services/chat/friend_service.dart';
import '../calls/call_sheets.dart' show CallInk;
import 'freunde_teile.dart';

/// One field for friends, chats and calls.
class FriendsSearchField extends StatelessWidget {
  const FriendsSearchField(
      {super.key,
      required this.controller,
      required this.onChanged,
      required this.onClear});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: CallInk.text, fontSize: 16),
          cursorColor: CallInk.gold,
          decoration: InputDecoration(
            hintText: 'Freunde, Chats und Anrufe durchsuchen',
            hintStyle: const TextStyle(color: CallInk.text3, fontSize: 15),
            filled: true,
            fillColor: CallInk.raised,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            prefixIcon: const Icon(Icons.search_rounded, color: CallInk.text3),
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Suche leeren',
                    onPressed: onClear,
                    icon: const Icon(Icons.close_rounded,
                        color: CallInk.text3)),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: CallInk.gold)),
          ),
        ),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble(
      {required this.label,
      required this.child,
      required this.onTap,
      this.onLongPress,
      this.semantics});
  final String label;
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? semantics;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: semantics ?? label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            width: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                child,
                const SizedBox(height: 6),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: CallInk.text2, fontSize: 12.5)),
              ]),
            ),
          ),
        ),
      );
}

String _first(String name) {
  final t = name.trim();
  final i = t.indexOf(' ');
  return i > 0 ? t.substring(0, i) : t;
}

/// The favourites: a tap calls, a long press offers more.
class FavouritesBar extends StatelessWidget {
  const FavouritesBar({
    super.key,
    required this.favourites,
    required this.online,
    required this.onCall,
    required this.onMore,
    required this.onAdd,
  });
  final CallFavourites favourites;

  /// Ids of friends who are online now.
  final Set<String> online;
  final void Function(FavouritePerson p) onCall;
  final void Function(FavouritePerson p) onMore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<List<FavouritePerson>>(
        valueListenable: favourites.people,
        builder: (_, people, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _RowLabel('Favoriten',
                hint: 'Tippen ruft an, gedrückt halten zeigt mehr'),
            SizedBox(
              height: 92,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (final p in people)
                    _Bubble(
                      label: _first(p.name),
                      semantics: '${p.name} anrufen',
                      onTap: () => onCall(p),
                      onLongPress: () => onMore(p),
                      child: FriendAvatar(
                          name: p.name,
                          url: p.avatar,
                          online: online.contains(p.id),
                          size: 56),
                    ),
                  _Bubble(
                    label: people.isEmpty ? 'Hinzufügen' : 'Mehr',
                    semantics: 'Favoriten hinzufügen',
                    onTap: onAdd,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: CallInk.line, width: 1.5),
                        color: CallInk.raised,
                      ),
                      child: const Icon(Icons.star_outline_rounded,
                          color: CallInk.gold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Friends who are in the app right now.
class OnlineRow extends StatelessWidget {
  const OnlineRow({super.key, required this.people, required this.onOpen});
  final List<FriendPerson> people;
  final void Function(FriendPerson p) onOpen;

  @override
  Widget build(BuildContext context) {
    if (people.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RowLabel('Jetzt online (${people.length})'),
        SizedBox(
          height: 92,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              for (final p in people)
                _Bubble(
                  label: _first(p.name),
                  semantics: '${p.name} ist online',
                  onTap: () => onOpen(p),
                  child: FriendAvatar(
                      name: p.name, url: p.avatar, online: true, size: 56),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel(this.text, {this.hint});
  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
        child: Row(children: [
          Text(text,
              style: const TextStyle(
                  color: CallInk.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          if (hint != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(hint!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: CallInk.text3, fontSize: 12)),
            ),
          ],
        ]),
      );
}

/// A heading inside a list.
class FriendsSection extends StatelessWidget {
  const FriendsSection(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
        child: Semantics(
          header: true,
          child: Text(text,
              style: const TextStyle(
                  color: CallInk.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ),
      );
}

/// Shown once: where requests, calls and chats are now.
class FreundeIntro {
  FreundeIntro._();
  static const key = 'freunde_intro_v1';

  static Future<bool> needed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return !(prefs.getBool(key) ?? false);
    } catch (_) {
      return false;
    }
  }

  static Future<void> done() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, true);
    } catch (_) {/* shown again next time, nothing else happens */}
  }
}

class _IntroPage {
  const _IntroPage(this.icon, this.title, this.text);
  final IconData icon;
  final String title;
  final String text;
}

const _introPages = [
  _IntroPage(
      Icons.people_alt_rounded,
      'Alles an einem Ort',
      'Chats, Anrufe, Freunde und Anfragen findest du jetzt hier, unten in '
          'den vier Reitern. Die Zahlen zeigen, wo etwas Neues wartet.'),
  _IntroPage(
      Icons.how_to_reg_rounded,
      'Anfragen',
      'Wer dein Freund sein möchte, steht unter „Anfragen“. Dort nimmst du '
          'an oder lehnst ab und siehst, wen du selbst gefragt hast.'),
  _IntroPage(
      Icons.add_rounded,
      'Ein Knopf für alles',
      'Mit dem goldenen Plus startest du einen Chat, einen Anruf oder eine '
          'Gruppe und findest neue Freunde. Oben suchst du in allem zugleich.'),
];

/// The three pages of the introduction above the area.
class FreundeIntroOverlay extends StatefulWidget {
  const FreundeIntroOverlay({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<FreundeIntroOverlay> createState() => _FreundeIntroOverlayState();
}

class _FreundeIntroOverlayState extends State<FreundeIntroOverlay> {
  final _pages = PageController();
  int _at = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_at >= _introPages.length - 1) {
      widget.onDone();
      return;
    }
    _pages.nextPage(
        duration: const Duration(milliseconds: 320), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final last = _at == _introPages.length - 1;
    return Material(
      color: const Color(0xE60E0B16),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              decoration: BoxDecoration(
                color: CallInk.sheet,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0x40E8C98A)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                  height: 250,
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _at = i),
                    children: [
                      for (final p in _introPages)
                        Column(children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: const BoxDecoration(
                                color: CallInk.goldSoft,
                                shape: BoxShape.circle),
                            child: Icon(p.icon, color: CallInk.gold, size: 40),
                          ),
                          const SizedBox(height: 20),
                          Text(p.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: CallInk.text,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 10),
                          Text(p.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: CallInk.text2,
                                  fontSize: 15,
                                  height: 1.5)),
                        ]),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < _introPages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _at ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _at ? CallInk.gold : CallInk.raisedHi,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  if (!last)
                    TextButton(
                        style: TextButton.styleFrom(
                            foregroundColor: CallInk.text2,
                            minimumSize: const Size(48, 48)),
                        onPressed: widget.onDone,
                        child: const Text('Überspringen')),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: CallInk.gold,
                        foregroundColor: CallInk.page,
                        minimumSize: const Size(120, 48)),
                    onPressed: _next,
                    child: Text(last ? 'Los geht’s' : 'Weiter'),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
