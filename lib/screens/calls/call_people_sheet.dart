import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_favourites.dart';
import '../../services/livestream_invite_service.dart';
import 'call_screen.dart' show CallAvatar;

/// Lets the person pick who to call (or add to a call). Online people come
/// first; typing searches all members by name. Returns null when closed.
Future<List<CallMember>?> showCallPeopleSheet(
  BuildContext context, {
  required String title,
  Set<String> exclude = const {},
  bool multiple = true,
  LivestreamInviteService? people,
  CallFavourites? favourites,
}) =>
    showModalBottomSheet<List<CallMember>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15111D),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => CallPeopleSheet(
        title: title,
        exclude: exclude,
        multiple: multiple,
        people: people ?? LivestreamInviteService.instance,
        favourites: favourites ?? CallFavourites.instance,
      ),
    );

class CallPeopleSheet extends StatefulWidget {
  const CallPeopleSheet({
    super.key,
    required this.title,
    required this.exclude,
    required this.multiple,
    required this.people,
    required this.favourites,
  });
  final String title;
  final Set<String> exclude;
  final bool multiple;
  final LivestreamInviteService people;

  /// Starred people, shown on top with a star to change it.
  final CallFavourites favourites;

  @override
  State<CallPeopleSheet> createState() => _CallPeopleSheetState();
}

class _CallPeopleSheetState extends State<CallPeopleSheet> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<InviteUser> _list = const [];
  final Map<String, InviteUser> _picked = {};
  bool _loading = true;
  bool _failed = false;
  int _ask = 0;

  @override
  void initState() {
    super.initState();
    widget.favourites.people.addListener(_onFavs);
    widget.favourites.loadLocal().then((_) => _onFavs());
    _load('');
  }

  void _onFavs() {
    if (mounted) setState(() {});
  }

  Future<void> _star(InviteUser u) async {
    try {
      await widget.favourites.toggle(
          FavouritePerson(id: u.userId, name: u.username, avatar: u.avatarUrl));
    } on CallError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  void dispose() {
    widget.favourites.people.removeListener(_onFavs);
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onType(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _load(q));
  }

  /// The list could not be loaded at all.
  bool _broken = false;

  Future<void> _load(String q) async {
    final ask = ++_ask;
    setState(() {
      _loading = true;
      _failed = false;
    });
    var found = const <InviteUser>[];
    var broken = false;
    try {
      found = q.trim().isEmpty
          ? await widget.people.getOnlineUsers()
          : await widget.people.searchUsers(q);
    } catch (_) {
      broken = true;
    }
    if (!mounted || ask != _ask) return;
    setState(() {
      _loading = false;
      _list = found.where((u) => !widget.exclude.contains(u.userId)).toList();
      _failed = found.isEmpty && q.trim().isEmpty;
      _broken = broken;
    });
  }

  void _done(List<InviteUser> users) => Navigator.of(context).pop(users
      .map((u) => CallMember(
          id: u.userId,
          name: u.username,
          avatar: u.avatarUrl,
          state: 'ringing'))
      .toList());

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final searching = _query.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    tooltip: 'Schließen',
                    onPressed: () => Navigator.of(context).pop(),
                    icon:
                        const Icon(Icons.close_rounded, color: Colors.white70),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _query,
                onChanged: (q) {
                  setState(() {});
                  _onType(q);
                },
                style: const TextStyle(color: Colors.white),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Name suchen',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0x14FFFFFF),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _body(searching)),
            if (widget.multiple && _picked.isNotEmpty)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE8C98A),
                          foregroundColor: const Color(0xFF0E0B16)),
                      onPressed: () => _done(_picked.values.toList()),
                      icon: const Icon(Icons.phone_in_talk_rounded),
                      label: Text(_picked.length == 1
                          ? '${_picked.values.first.username} anrufen'
                          : '${_picked.length} Personen anrufen'),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Starred people first (when not searching), then the online list.
  List<InviteUser> _favourites() => widget.favourites.people.value
      .where((f) => !widget.exclude.contains(f.id))
      .map((f) => InviteUser(
          userId: f.id,
          username: f.name,
          avatarUrl: f.avatar,
          isOnline: _list.any((u) => u.userId == f.id && u.isOnline)))
      .toList();

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        child: Text(text,
            style: const TextStyle(
                color: Color(0x80F4EFE6),
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      );

  Widget _body(bool searching) {
    final favs = searching ? const <InviteUser>[] : _favourites();
    final favIds = favs.map((f) => f.userId).toSet();
    final rest = _list.where((u) => !favIds.contains(u.userId)).toList();
    if (_loading && favs.isEmpty) {
      return const WBListLoading();
    }
    final empty = rest.isEmpty && !_loading
        ? Padding(
            padding: const EdgeInsets.all(28),
            child: Text(
              _broken
                  ? 'Die Liste lädt gerade nicht. Prüfe dein Internet und tippe den Namen noch einmal.'
                  : searching
                      ? 'Niemand mit diesem Namen gefunden.'
                      : _failed
                          ? 'Gerade ist niemand online. Suche oben nach einem Namen. Angerufen werden kann jeder, auch wenn die App zu ist.'
                          : 'Niemand gefunden.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
          )
        : null;
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        if (favs.isNotEmpty) ...[
          _label('Favoriten'),
          for (final u in favs) _person(u, true),
        ],
        _label(searching ? 'Suchergebnis' : 'Gerade in der App'),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
                child: CircularProgressIndicator(color: Color(0xFFE8C98A))),
          )
        else if (empty != null)
          empty
        else
          for (final u in rest)
            _person(u, widget.favourites.isFavourite(u.userId)),
      ],
    );
  }

  Widget _person(InviteUser u, bool favourite) {
    final picked = _picked.containsKey(u.userId);
    return ListTile(
      leading: Stack(
        children: [
          CallAvatar(name: u.username, url: u.avatarUrl, size: 44),
          if (u.isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF3DDC84),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF15111D), width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(u.username,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w500)),
      subtitle: Text(
          u.isOnline ? 'Gerade online' : 'Bekommt den Anruf aufs Handy',
          style: const TextStyle(color: Colors.white54, fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip:
                favourite ? 'Aus den Favoriten nehmen' : 'Zu den Favoriten',
            onPressed: () => _star(u),
            icon: Icon(
                favourite ? Icons.star_rounded : Icons.star_border_rounded,
                size: 22,
                color: favourite
                    ? const Color(0xFFE8C98A)
                    : const Color(0x80F4EFE6)),
          ),
          if (widget.multiple)
            Checkbox(
              value: picked,
              activeColor: const Color(0xFFE8C98A),
              checkColor: const Color(0xFF0E0B16),
              onChanged: (_) => _toggle(u),
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child:
                  Icon(Icons.phone_in_talk_rounded, color: Color(0xFFE8C98A)),
            ),
        ],
      ),
      onTap: () => widget.multiple ? _toggle(u) : _done([u]),
    );
  }

  void _toggle(InviteUser u) => setState(() {
        if (_picked.remove(u.userId) == null) {
          if (_picked.length < 7) _picked[u.userId] = u;
        }
      });
}
