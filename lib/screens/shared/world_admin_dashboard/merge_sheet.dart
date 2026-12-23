part of '../world_admin_dashboard.dart';

/// Asks the server to put [oldId] into [newId]; only a preview without commit.
typedef MergeCall = Future<Map<String, dynamic>> Function(
    {required String oldId, required String newId, required bool commit});

String _mergeId(WorldUser u) => u.profileId.isNotEmpty ? u.profileId : u.userId;

/// The account that should stay: the one used last, else the newer one.
@visibleForTesting
bool staysOver(WorldUser a, WorldUser b) {
  DateTime? at(String? s) => DateTime.tryParse(s ?? '');
  final never = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  final seenA = at(a.lastSeenAt) ?? never, seenB = at(b.lastSeenAt) ?? never;
  if (seenA != seenB) return seenA.isAfter(seenB);
  return (at(a.createdAt) ?? never).isAfter(at(b.createdAt) ?? never);
}

/// Accounts to choose from: without a search the ones with the same name,
/// with a search everyone it finds. Never [user] itself.
@visibleForTesting
List<WorldUser> mergeChoices(WorldUser user, List<WorldUser> all, String q) {
  String name(WorldUser u) =>
      (u.displayName ?? u.username).trim().toLowerCase();
  final others = all.where((u) => _mergeId(u) != _mergeId(user));
  final query = q.trim().toLowerCase();
  if (query.isEmpty) {
    return others.where((u) => name(u) == name(user)).take(20).toList();
  }
  return others
      .where((u) => sucheTrifft(query, [u.username, u.displayName]))
      .take(20)
      .toList();
}

/// Two accounts of one person become one: choose, compare, confirm.
class _MergeSheet extends StatefulWidget {
  final WorldUser user;
  final List<WorldUser> all;
  final Color accent;
  final MergeCall call;
  const _MergeSheet({
    required this.user,
    required this.all,
    required this.accent,
    required this.call,
  });

  @override
  State<_MergeSheet> createState() => _MergeSheetState();
}

class _MergeSheetState extends State<_MergeSheet> {
  final _searchCtrl = TextEditingController();
  WorldUser? _old, _new;
  Map<String, dynamic>? _preview;
  String? _error;
  bool _loading = false;
  bool _merging = false;
  bool _sure = false;
  int _asked = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _choose(WorldUser other) {
    final keepOther = staysOver(other, widget.user);
    _compare(keepOther ? widget.user : other, keepOther ? other : widget.user);
  }

  Future<void> _compare(WorldUser from, WorldUser into) async {
    final mine = ++_asked;
    setState(() {
      _old = from;
      _new = into;
      _preview = null;
      _error = null;
      _sure = false;
      _loading = true;
    });
    Map<String, dynamic>? data;
    String? error;
    try {
      data = await widget.call(
          oldId: _mergeId(from), newId: _mergeId(into), commit: false);
    } catch (e) {
      error = _reason(e);
    }
    // Swapped or closed in the meantime: this answer is out of date.
    if (!mounted || mine != _asked) return;
    setState(() {
      _preview = data;
      _error = error;
      _loading = false;
    });
  }

  Future<void> _merge() async {
    final from = _old, into = _new;
    if (from == null || into == null || _merging) return;
    setState(() {
      _merging = true;
      _error = null;
    });
    try {
      await widget.call(
          oldId: _mergeId(from), newId: _mergeId(into), commit: true);
      if (mounted) Navigator.pop(context, into);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _merging = false;
        _sure = false;
        _error = _reason(e);
      });
    }
  }

  static String _reason(Object e) => e is AdminApiException
      ? e.grund
      : 'Das hat nicht geklappt. Bitte gleich nochmal versuchen.';

  static String _date(String? iso) {
    final d = DateTime.tryParse(iso ?? '')?.toLocal();
    if (d == null) return 'nie';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year}';
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_merging,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: _old == null ? _choosing() : _comparing(),
              ),
            ),
          ),
        ),
      );

  Widget _title(String text) => Semantics(
        header: true,
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700)),
      );

  static const _body =
      TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);

  List<Widget> _choosing() {
    final found = mergeChoices(widget.user, widget.all, _searchCtrl.text);
    final searching = _searchCtrl.text.trim().isNotEmpty;
    return [
      _title('Welches Konto gehört noch dazu?'),
      const SizedBox(height: 6),
      Text(
          'Such das zweite Konto von @${widget.user.username}. '
          'Der Name darf anders sein.',
          style: _body),
      const SizedBox(height: 14),
      TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Name oder Benutzername',
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white60),
          filled: true,
          fillColor: const Color(0x66000000),
          border: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white24),
          ),
        ),
      ),
      const SizedBox(height: 10),
      if (found.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
              searching
                  ? 'Kein Konto gefunden.'
                  : 'Kein anderes Konto mit demselben Namen. Such oben danach.',
              style: _body),
        )
      else ...[
        if (!searching)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text('Gleicher Name', style: _body),
          ),
        for (final u in found)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            minTileHeight: 56,
            title: Text(u.displayName ?? u.username,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: Text(
                '@${u.username}, erstellt ${_date(u.createdAt)}, '
                'zuletzt aktiv ${_date(u.lastSeenAt)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
            trailing:
                const Icon(Icons.chevron_right_rounded, color: Colors.white60),
            onTap: () => _choose(u),
          ),
      ],
    ];
  }

  Widget _account(WorldUser u, {required bool stays}) {
    final color = stays ? const Color(0xFF7FD1A5) : const Color(0xFFFF9A8A);
    final points = (_preview?[stays ? 'new' : 'old'] as Map?)?['points'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: WBBoxDecoration(
        color: const Color(0xFF1C1816),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(stays ? 'Bleibt' : 'Wird entfernt',
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('@${u.username}',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
            '${u.displayName ?? u.username}, erstellt ${_date(u.createdAt)}\n'
            'Zuletzt aktiv ${_date(u.lastSeenAt)}'
            '${points == null ? '' : ', $points Punkte'}',
            style: _body),
      ]),
    );
  }

  List<Widget> _comparing() {
    final from = _old!, into = _new!;
    final data = _preview;
    final groups = (data?['groups'] as List?)?.whereType<Map>().toList() ?? [];
    return [
      _title('Konten zusammenführen'),
      const SizedBox(height: 14),
      _account(from, stays: false),
      Align(
        alignment: Alignment.center,
        child: TextButton.icon(
          onPressed: _merging ? null : () => _compare(into, from),
          style: TextButton.styleFrom(
              foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.swap_vert_rounded, size: 20),
          label: const Text('Tauschen'),
        ),
      ),
      _account(into, stays: true),
      const SizedBox(height: 18),
      if (_loading)
        const Row(children: [
          SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Expanded(
              child:
                  Text('Ich sehe nach, was übernommen wird …', style: _body)),
        ]),
      if (_error != null)
        Semantics(
          liveRegion: true,
          child: Text(_error!,
              style: const TextStyle(
                  color: Color(0xFFFFB4A8), fontSize: 14, height: 1.4)),
        ),
      if (data != null) ...[
        Text('Das kommt mit zu @${into.username}',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (groups.isEmpty)
          const Text('Im alten Konto liegen keine eigenen Einträge.',
              style: _body),
        for (final g in groups)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(children: [
              Expanded(child: Text('${g['label']}', style: _body)),
              Text('${g['count']}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ]),
          ),
        const Divider(color: Colors.white12, height: 20),
        Row(children: [
          const Expanded(child: Text('Punkte danach', style: _body)),
          Text('${data['points_total'] ?? 0}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        const Text(
            'Was beide Konten schon hatten, zählt nur einmal. Das alte Konto '
            'und seine Anmeldung sind danach weg.',
            style: _body),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: widget.accent,
          checkColor: Colors.black,
          value: _sure,
          onChanged:
              _merging ? null : (v) => setState(() => _sure = v ?? false),
          title: const Text(
              'Beide Konten gehören derselben Person. Das lässt sich nicht rückgängig machen.',
              style: TextStyle(color: Colors.white, fontSize: 14)),
        ),
      ],
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
          child: TextButton(
            onPressed: _merging
                ? null
                : () => setState(() {
                      _asked++;
                      _old = _new = _preview = null;
                      _error = null;
                      _loading = false;
                    }),
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(48, 50)),
            child: const Text('Anderes Konto'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: data != null && _sure && !_merging ? _merge : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.accent,
              foregroundColor: Colors.black,
              disabledBackgroundColor: Colors.white12,
              disabledForegroundColor: Colors.white60,
              minimumSize: const Size(48, 50),
            ),
            child: Text(_merging ? 'Läuft …' : 'Zusammenführen',
                textAlign: TextAlign.center),
          ),
        ),
      ]),
    ];
  }
}

/// The sheet with made-up accounts, for tests and the preview picture.
@visibleForTesting
Widget adminMergePreview(MergeCall call) {
  WorldUser user(String id, String handle, String created, String seen,
          [String name = 'Lena']) =>
      WorldUser(
          profileId: id,
          userId: id,
          username: handle,
          role: 'user',
          displayName: name,
          createdAt: created,
          lastSeenAt: seen);
  final old =
      user('1', 'lena_licht', '2026-06-02T10:00:00Z', '2026-12-01T18:00:00Z');
  return Scaffold(
    backgroundColor: const Color(0xFF14141C),
    body: _MergeSheet(
      user: old,
      all: [
        old,
        user(
            '2', 'sternenlena', '2026-12-02T10:00:00Z', '2026-12-22T18:00:00Z'),
        user('3', 'tom_r', '2026-11-02T10:00:00Z', '2026-12-20T18:00:00Z',
            'Tom'),
      ],
      accent: const Color(0xFFD4AF37),
      call: call,
    ),
  );
}
