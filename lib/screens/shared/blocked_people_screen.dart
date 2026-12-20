// Everybody this person has blocked, with a button to undo it.
import 'package:flutter/material.dart';

import '../../services/chat/user_block_service.dart';
import '../../utils/wb_toast.dart';

class BlockedPeopleScreen extends StatefulWidget {
  const BlockedPeopleScreen({super.key, this.service});

  final UserBlockService? service;

  @override
  State<BlockedPeopleScreen> createState() => _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends State<BlockedPeopleScreen> {
  UserBlockService get _svc => widget.service ?? UserBlockService.instance;
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _svc.load(force: true);
  }

  Future<void> _free(BlockedPerson p) async {
    setState(() => _busy.add(p.id));
    final problem = await _svc.unblock(id: p.id, name: p.name);
    if (!mounted) return;
    setState(() => _busy.remove(p.id));
    if (problem == null) {
      WBToast.success(context, '${p.name} ist nicht mehr blockiert.');
    } else {
      WBToast.error(context, problem);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0D0B0A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D0B0A),
          foregroundColor: Colors.white,
          title: const Text('Blockierte Personen'),
        ),
        body: ListenableBuilder(
          listenable: _svc,
          builder: (context, _) {
            final list = _svc.people;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: [
                Text(
                  list.isEmpty
                      ? 'Du hast niemanden blockiert. Blockieren kannst du '
                          'im Profil einer Person, wenn du im Chat auf ihr '
                          'Bild tippst.'
                      : 'Von diesen Personen siehst du nichts, und sie '
                          'können dich nicht anrufen oder einladen. Sie '
                          'wissen nichts davon.',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 15, height: 1.4),
                ),
                const SizedBox(height: 12),
                for (final p in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.white12,
                      foregroundImage: (p.avatar ?? '').startsWith('http')
                          ? NetworkImage(p.avatar!)
                          : null,
                      child: Text(
                          p.name.isEmpty
                              ? '?'
                              : p.name.characters.first.toUpperCase(),
                          style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text(p.name,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                    trailing: OutlinedButton(
                      onPressed: _busy.contains(p.id) ? null : () => _free(p),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white38)),
                      child: const Text('Aufheben'),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
