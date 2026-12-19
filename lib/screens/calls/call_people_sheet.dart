import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/calls/call_api.dart';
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
      ),
    );

class CallPeopleSheet extends StatefulWidget {
  const CallPeopleSheet({
    super.key,
    required this.title,
    required this.exclude,
    required this.multiple,
    required this.people,
  });
  final String title;
  final Set<String> exclude;
  final bool multiple;
  final LivestreamInviteService people;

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
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onType(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _load(q));
  }

  Future<void> _load(String q) async {
    final ask = ++_ask;
    setState(() {
      _loading = true;
      _failed = false;
    });
    final found = q.trim().isEmpty
        ? await widget.people.getOnlineUsers()
        : await widget.people.searchUsers(q);
    if (!mounted || ask != _ask) return;
    setState(() {
      _loading = false;
      _list = found.where((u) => !widget.exclude.contains(u.userId)).toList();
      _failed = found.isEmpty && q.trim().isEmpty;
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  searching ? 'Suchergebnis' : 'Gerade in der App',
                  style: const TextStyle(
                      color: Color(0xFFE8C98A),
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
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
                          backgroundColor: const Color(0xFF3DDC84),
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

  Widget _body(bool searching) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFE8C98A)));
    }
    if (_list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            searching
                ? 'Niemand mit diesem Namen gefunden.'
                : _failed
                    ? 'Gerade ist niemand online. Suche oben nach einem Namen – angerufen werden kann jeder, auch wenn die App zu ist.'
                    : 'Niemand gefunden.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: _list.length,
      itemBuilder: (_, i) {
        final u = _list[i];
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
                      border:
                          Border.all(color: const Color(0xFF15111D), width: 2),
                    ),
                  ),
                ),
            ],
          ),
          title: Text(u.username,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
          subtitle: Text(
              u.isOnline ? 'Gerade online' : 'Bekommt den Anruf aufs Handy',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
          trailing: widget.multiple
              ? Checkbox(
                  value: picked,
                  activeColor: const Color(0xFF3DDC84),
                  onChanged: (_) => _toggle(u),
                )
              : const Icon(Icons.phone_in_talk_rounded,
                  color: Color(0xFF3DDC84)),
          onTap: () => widget.multiple ? _toggle(u) : _done([u]),
        );
      },
    );
  }

  void _toggle(InviteUser u) => setState(() {
        if (_picked.remove(u.userId) == null) {
          if (_picked.length < 7) _picked[u.userId] = u;
        }
      });
}
