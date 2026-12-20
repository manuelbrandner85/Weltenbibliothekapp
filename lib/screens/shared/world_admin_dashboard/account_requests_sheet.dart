// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
// No logic changes -- structural extraction only.
part of '../world_admin_dashboard.dart';

// ═════════════════════════════════════════════════════════════════════════════
// v117: ACCOUNT-REQUESTS-SHEET -- Antraege + Loesch-Blacklist verwalten
// ═════════════════════════════════════════════════════════════════════════════
class _AccountRequestsSheet extends StatefulWidget {
  final Color accent, accentBright;
  const _AccountRequestsSheet(
      {required this.accent, required this.accentBright});

  @override
  State<_AccountRequestsSheet> createState() => _AccountRequestsSheetState();
}

class _AccountRequestsSheetState extends State<_AccountRequestsSheet> {
  List<Map<String, dynamic>> _requests = [];
  List<Map<String, dynamic>> _blacklist = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  int _tab = 0; // 0 = requests, 1 = locked names

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final lists = await Future.wait([
        AdminDashboardApi.accountRequests(),
        AdminDashboardApi.lockedNames(),
      ]);
      if (!mounted) return;
      setState(() {
        _requests = lists[0];
        _blacklist = lists[1];
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = _adminErr(e, what: 'Das Laden der Anträge'));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resolve(Map<String, dynamic> req, bool approve) async {
    final id = req['id'] as String?;
    if (id == null) return;
    final name = '${req['username'] ?? 'diese Person'}';
    if (approve && req['type'] == 'self_deletion') {
      final sure = await _askAdmin(context,
          title: 'Konto von $name löschen?',
          text: '$name möchte das eigene Konto löschen lassen. Profil, '
              'Nachrichten und Punkte sind danach für immer weg.',
          action: 'Konto löschen');
      if (!sure || !mounted) return;
    } else if (!approve) {
      final sure = await _askAdmin(context,
          title: 'Antrag ablehnen?',
          text: 'Der Antrag von $name ist damit erledigt.',
          action: 'Ablehnen');
      if (!sure || !mounted) return;
    }
    setState(() => _busy = true);
    final ok = await WorldAdminServiceV162.resolveAccountRequest(
        requestId: id, approve: approve);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _toast(approve ? 'Angenommen.' : 'Abgelehnt.');
      await _load();
    } else {
      _toast('Das hat nicht geklappt: ${_lastAdminError()}');
    }
  }

  Future<void> _freeBlacklist(Map<String, dynamic> row) async {
    final id = row['id'] as String?;
    if (id == null) return;
    final sure = await _askAdmin(context,
        title: 'Namen freigeben?',
        text: '„${row['username_lower'] ?? ''}“ kann sich danach wieder '
            'anmelden. Das gelöschte Konto kommt dadurch nicht zurück.',
        action: 'Freigeben',
        danger: false);
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    final ok = await WorldAdminServiceV162.removeDeletedIdentity(id);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _toast('Freigegeben.');
      await _load();
    } else {
      _toast('Das hat nicht geklappt: ${_lastAdminError()}');
    }
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), duration: const Duration(seconds: 2)));
  }

  String _typeLabel(String? t) => switch (t) {
        'reactivation' => 'Möchte wieder mitmachen',
        'appeal' => 'Einspruch gegen eine Sperre',
        'self_deletion' => 'Möchte das Konto löschen',
        'profile_link' => '🔗 Konto verknüpfen',
        _ => 'Antrag',
      };

  static String _scopeName(Object? scope) =>
      const {
        'all': 'die ganze App',
        'chat': 'Chat',
        'live': 'Livestream',
        'direct_messages': 'Private Räume und Anrufe',
        'create_articles': 'Beiträge schreiben',
        'create_pins': 'Orte eintragen',
        'comment': 'Kommentieren',
        'earn_xp': 'Punkte sammeln',
        'spirit_tools': 'Spirit-Werkzeuge',
        'research_tools': 'Recherche',
        'livestream': 'Livestream',
        'voice': 'Livestream',
        'calls': 'Anrufe',
        'community': 'Gemeinschaft',
        'posts': 'Beiträge',
        'comments': 'Kommentare',
        'shadow_mute': 'Beiträge sind unsichtbar',
      }['$scope'] ??
      '$scope';

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scroll) => Container(
        decoration: const WBBoxDecoration(
          color: Color(0xFF0C0A09),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: WBBoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _tabChip('Anträge (${_requests.length})', 0),
                const SizedBox(width: 8),
                _tabChip('Gesperrte Namen (${_blacklist.length})', 1),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const WBListLoading()
                  : _error != null
                      ? _AdminLoadError(message: _error!, onRetry: _load)
                      : _tab == 0
                          ? _buildRequests(scroll)
                          : _buildBlacklist(scroll),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(String label, int idx) => ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: _tab == idx,
        onSelected: (_) => setState(() => _tab = idx),
        selectedColor: widget.accent.withValues(alpha: 0.4),
        backgroundColor: const Color(0xFF161311),
        labelStyle:
            TextStyle(color: _tab == idx ? Colors.white : Colors.white54),
      );

  Widget _buildRequests(ScrollController scroll) {
    if (_requests.isEmpty) {
      return const Center(
        child: Text('Keine offenen Anträge.',
            style: TextStyle(color: Colors.white60)),
      );
    }
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
      itemCount: _requests.length,
      itemBuilder: (ctx, i) {
        final r = _requests[i];
        final msg = (r['message'] as String?) ?? '';
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            color: const Color(0xFF14110F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(_typeLabel(r['type'] as String?),
                      style: TextStyle(
                          color: widget.accentBright,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                ),
                const SizedBox(width: 8),
                Text('@${r['username'] ?? r['user_id'] ?? '?'}',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12)),
              ]),
              if (r['restriction_scope'] != null) ...[
                const SizedBox(height: 3),
                Text('Gesperrt: ${_scopeName(r['restriction_scope'])}',
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
              if (msg.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(msg,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _resolve(r, false),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Ablehnen'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _busy ? null : () => _resolve(r, true),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Annehmen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBlacklist(ScrollController scroll) {
    if (_blacklist.isEmpty) {
      return const Center(
        child: Text('Kein Name ist gesperrt.',
            style: TextStyle(color: Colors.white60)),
      );
    }
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
      itemCount: _blacklist.length,
      itemBuilder: (ctx, i) {
        final b = _blacklist[i];
        final status = (b['reactivation_status'] as String?) ?? 'blocked';
        final statusColor = status == 'requested'
            ? Colors.orangeAccent
            : status == 'approved'
                ? Colors.greenAccent
                : Colors.white38;
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            color: const Color(0xFF14110F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('@${b['username_lower'] ?? '?'}',
                      style:
                          const TextStyle(color: Colors.white, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                      '${const {
                            'requested': 'Möchte wieder mitmachen',
                            'approved': 'Freigegeben',
                            'rejected': 'Abgelehnt',
                            'blocked':
                                'Gesperrt, weil das Konto gelöscht wurde',
                          }[status] ?? 'Gesperrt'}',
                      style: TextStyle(color: statusColor, fontSize: 12)),
                  if (b['reason'] != null)
                    Text('Grund: ${b['reason']}',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),
            TextButton(
              onPressed: _busy ? null : () => _freeBlacklist(b),
              child: const Text('Freigeben',
                  style: TextStyle(color: Colors.tealAccent, fontSize: 12)),
            ),
          ]),
        );
      },
    );
  }
}
