import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../services/account_service.dart';
import '../../services/live_room.dart' show worldNames;
import '../../services/nachrichten/mitteilung.dart';
import '../../services/nachrichten/neues_im_bestand.dart';
import '../../services/supabase_service.dart' show mergeNotifications;
import '../../services/unified_profile_service.dart';

// ═══════════════════════════════════════════════════════════════════════════
// The one list of notifications for all four worlds: messages of the server
// (Supabase notifications, live) and what is new in the library (this phone).
// ═══════════════════════════════════════════════════════════════════════════

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key, this.laden});

  /// Replaces the server in tests.
  final Future<List<Map<String, dynamic>>> Function()? laden;

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  SupabaseClient get _supabase => Supabase.instance.client;
  List<Map<String, dynamic>> _notifs = [];
  bool _loading = true;
  String? _error;
  RealtimeChannel? _channel;

  static const _accent = Color(0xFFEBBE3A);
  static const _accentLight = Color(0xFFF2D27A);
  static const _card = Color(0xFF120F0D);

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    if (widget.laden == null) _subscribeRealtime();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  // ── Data ─────────────────────────────────────────────────────────────────

  /// Loest die wirksame Identitaet auf. InvisibleAuth-User haben KEINE
  /// Supabase-UUID (auth.currentUser == null), nutzen aber eine
  /// legacy_user_id ('user_<ts>_<rand>') aus dem UnifiedProfileService.
  /// Returnt (spaltenname, wert) -- entweder ('user_id', uuid) oder
  /// ('legacy_user_id', legacyId). Returnt null wenn keine Identitaet da ist.
  (String, String)? _identity() {
    final authUid = _supabase.auth.currentUser?.id;
    if (authUid != null && authUid.isNotEmpty) return ('user_id', authUid);
    final unified = UnifiedProfileService.instance.userId;
    if (unified == null || unified.isEmpty) return null;
    // InvisibleAuth-IDs beginnen mit 'user_'. Eine UUID nicht.
    if (unified.startsWith('user_')) return ('legacy_user_id', unified);
    return ('user_id', unified);
  }

  /// Set if the saved profile has its own id next to the device session.
  String? get _otherId => UnifiedProfileService.instance
      .otherIdThan(_supabase.auth.currentUser?.id ?? _identity()?.$2);

  bool get _isLegacy => _identity()?.$1 == 'legacy_user_id';

  Future<void> _loadNotifications() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final neues = await NeuesImBestand.instance.liste();
    List<Map<String, dynamic>> vomServer = const [];
    String? fehler;
    try {
      vomServer = await (widget.laden ?? _vomServer)();
    } catch (e) {
      debugPrint('Benachrichtigungen laden: $e');
      fehler = 'Deine Nachrichten konnten gerade nicht geladen werden.';
    }
    if (!mounted) return;
    setState(() {
      _notifs = mergeNotifications(vomServer, neues);
      _error = fehler;
      _loading = false;
    });
  }

  Future<List<Map<String, dynamic>>> _vomServer() async {
    final id = _identity();
    if (id == null) return const [];
    if (id.$1 == 'legacy_user_id') {
      // InvisibleAuth: RLS blockiert Direktzugriff -> ueber Worker laden.
      return AccountService.instance
          .getNotifications(userId: id.$2, throwErrors: true);
    }
    final raw = await _supabase
        .from('notifications')
        .select('*')
        .eq(id.$1, id.$2)
        .order('created_at', ascending: false)
        .limit(100);
    final result = List<Map<String, dynamic>>.from(raw);
    final other = _otherId;
    if (other == null) return result;
    return mergeNotifications(
        result,
        await AccountService.instance
            .getNotifications(userId: other, throwErrors: true));
  }

  void _subscribeRealtime() {
    if (!mounted) return;
    final id = _identity();
    if (id == null) return;
    // InvisibleAuth: Supabase-Realtime ist durch RLS (auth.uid()=user_id)
    // blockiert -> keine Live-Subscription moeglich. Die 30s-Polling-Schicht
    // im PushNotificationManager + Reload beim Oeffnen decken das ab.
    if (id.$1 == 'legacy_user_id') return;
    // Prevent duplicate channels if called more than once
    _channel?.unsubscribe();

    _channel = _supabase.channel('notif_center')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: id.$1,
          value: id.$2,
        ),
        callback: (payload) {
          if (!mounted) return;
          final newRow = payload.newRecord;
          if (newRow.isEmpty) return;
          // Realtime can redeliver a row that a reload already fetched.
          final newId = newRow['id'];
          if (newId != null && _notifs.any((n) => n['id'] == newId)) return;
          setState(() => _notifs.insert(0, newRow));
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: id.$1,
          value: id.$2,
        ),
        callback: (payload) {
          if (!mounted) return;
          final updated = payload.newRecord;
          if (updated.isEmpty) return;
          setState(() {
            final idx = _notifs.indexWhere((n) => n['id'] == updated['id']);
            if (idx >= 0) _notifs[idx] = updated;
          });
        },
      )
      ..subscribe();
  }

  Future<void> _markAsRead(String id) async {
    if (id.startsWith(NeuesImBestand.vorsilbe)) {
      await NeuesImBestand.instance.alsGelesen(id);
      _setRead(id);
      return;
    }
    _setRead(id);
    if (widget.laden != null) return;
    try {
      if (_isLegacy) {
        final me = _identity();
        if (me == null) return;
        await AccountService.instance
            .markNotificationsRead(userId: me.$2, id: id);
        return;
      }
      final other = _otherId;
      if (other != null) {
        await AccountService.instance
            .markNotificationsRead(userId: other, id: id);
      }
      // Beide Spalten setzen -- die App nutzt an verschiedenen Stellen
      // read_at (dieser Screen) UND is_read (Badge-Button). Sonst springt
      // der Gelesen-Status.
      await _supabase.from('notifications').update({
        'read_at': DateTime.now().toIso8601String(),
        'is_read': true,
      }).eq('id', id);
      // Realtime UPDATE event aktualisiert die Liste automatisch
    } catch (e) {
      if (kDebugMode)
        debugPrint('notification_center_screen: silent catch -> $e');
    }
  }

  void _setRead(String id) {
    if (!mounted) return;
    final idx = _notifs.indexWhere((n) => n['id'] == id);
    if (idx < 0) return;
    setState(() => _notifs[idx] = {..._notifs[idx], 'is_read': true});
  }

  Future<void> _open(Mitteilung m) async {
    final bote = ScaffoldMessenger.of(context);
    if (!m.gelesen && m.id.isNotEmpty) unawaited(_markAsRead(m.id));
    final offen = await oeffneMitteilung(context, {'type': m.art, ...m.data});
    if (!offen && m.hatZiel) {
      bote.showSnackBar(const SnackBar(
          content: Text('Das lässt sich gerade nicht öffnen. Vielleicht gibt '
              'es den Inhalt nicht mehr.')));
    }
  }

  /// Loescht eine Notification ueber den Worker (InvisibleAuth-tauglich).
  /// Gibt true zurueck wenn die Kachel weggewischt werden darf.
  Future<bool> _deleteNotification(String id) async {
    if (id.startsWith(NeuesImBestand.vorsilbe)) {
      await NeuesImBestand.instance.loesche(id);
      if (mounted) setState(() => _notifs.removeWhere((n) => n['id'] == id));
      return true;
    }
    final uid =
        _supabase.auth.currentUser?.id ?? UnifiedProfileService.instance.userId;
    if (uid == null) return false;
    final other = _otherId;
    final ok =
        await AccountService.instance.deleteNotification(id: id, userId: uid) &&
            (other == null ||
                await AccountService.instance
                    .deleteNotification(id: id, userId: other));
    if (ok && mounted) {
      setState(() => _notifs.removeWhere((n) => n['id'] == id));
    } else if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Löschen fehlgeschlagen.')),
      );
    }
    return ok;
  }

  /// Loescht ALLE Notifications des Users.
  Future<void> _deleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: _card,
        title:
            const Text('Alle löschen?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Alle Benachrichtigungen aus allen Welten werden entfernt. '
          'Das lässt sich nicht rückgängig machen.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await NeuesImBestand.instance.loesche();
    if (mounted) {
      setState(() => _notifs.removeWhere(
          (n) => '${n['id']}'.startsWith(NeuesImBestand.vorsilbe)));
    }
    final uid =
        _supabase.auth.currentUser?.id ?? UnifiedProfileService.instance.userId;
    if (uid == null) return;
    final other = _otherId;
    final ok =
        await AccountService.instance.deleteAllNotifications(userId: uid) &&
            (other == null ||
                await AccountService.instance
                    .deleteAllNotifications(userId: other));
    if (ok && mounted) {
      setState(() => _notifs = []);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Löschen fehlgeschlagen.')),
      );
    }
  }

  Future<void> _markAllRead() async {
    if (_notifs.where((n) => !_isRead(n)).isEmpty) return;
    await NeuesImBestand.instance.alsGelesen();
    if (mounted) {
      final now = DateTime.now().toIso8601String();
      setState(() => _notifs = [
            for (final n in _notifs)
              _isRead(n) ? n : {...n, 'read_at': now, 'is_read': true},
          ]);
    }
    if (widget.laden != null) return;
    final id = _identity();
    if (id == null) return;
    try {
      if (id.$1 == 'legacy_user_id') {
        await AccountService.instance.markNotificationsRead(userId: id.$2);
      } else {
        await _supabase
            .from('notifications')
            .update({
              'read_at': DateTime.now().toIso8601String(),
              'is_read': true,
            })
            .eq(id.$1, id.$2)
            .isFilter('read_at', null);
        final other = _otherId;
        if (other != null) {
          await AccountService.instance.markNotificationsRead(userId: other);
        }
      }
    } catch (e) {
      if (kDebugMode)
        debugPrint('notification_center_screen: silent catch -> $e');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  // Liest BEIDE moeglichen Gelesen-Spalten (read_at-Timestamp ODER
  // is_read-Boolean), damit der Status konsistent ist egal welche der
  // Worker/Client-Pfade die Notification als gelesen markiert hat.
  bool _isRead(Map<String, dynamic> n) =>
      n['read_at'] != null || n['is_read'] == true;

  int get _unreadCount => _notifs.where((n) => !_isRead(n)).length;

  String _relativeTime(DateTime? dt) {
    if (dt == null) return '';
    try {
      final diff = DateTime.now().difference(dt);
      if (diff.inSeconds < 60) return 'Gerade eben';
      if (diff.inMinutes < 60) return 'vor ${diff.inMinutes} Min.';
      if (diff.inHours < 24) return 'vor ${diff.inHours} Std.';
      if (diff.inDays == 1) return 'Gestern';
      if (diff.inDays < 7) return 'vor ${diff.inDays} Tagen';
      return DateFormat('dd.MM.yyyy').format(dt);
    } catch (_) {
      return '';
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: WBGlassAppBar(
        world: WBWorld.neutral,
        titleWidget: Row(
          children: [
            Flexible(
              child: Text(
                'Nachrichten',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: WBBoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$_unreadCount',
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            IconButton(
              tooltip: 'Alle als gelesen markieren',
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all, color: _accentLight, size: 20),
            ),
          if (_notifs.isNotEmpty)
            IconButton(
              tooltip: 'Alle löschen',
              onPressed: _deleteAll,
              icon: const Icon(Icons.delete_sweep_outlined,
                  color: _accentLight, size: 20),
            ),
          IconButton(
            tooltip: 'Einstellen, was das Handy meldet',
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
            icon: const Icon(Icons.tune_rounded, color: _accentLight, size: 20),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: WBBoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0E0C0B),
                    Color(0xFF080706),
                    Color(0xFF000004)
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: WBVignette())),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return _buildSkeleton();
    if (_error != null && _notifs.isEmpty) return _buildError();
    if (_notifs.isEmpty) return _buildEmpty();
    final oben = _error == null ? 0 : 1;

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      color: _accent,
      backgroundColor: _card,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifs.length + oben,
        itemBuilder: (ctx, i) => i < oben
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$_error Unten siehst du nur, was neu in der '
                        'Bibliothek ist.',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadNotifications,
                      child: const Text('Noch einmal'),
                    ),
                  ],
                ),
              )
            : _buildNotifTile(_notifs[i - oben]),
      ),
    );
  }

  Widget _buildNotifTile(Map<String, dynamic> n) {
    final m = Mitteilung(n);
    final read = _isRead(n);
    final icon = m.icon;
    final color = m.welt.isEmpty
        ? _accent
        : context.wb.palette(WBWorld.values.byName(m.welt)).primary;
    final title = m.titel;
    final body = m.text;
    final time = _relativeTime(m.wann);
    final id = n['id'] as String?;
    final herkunft =
        [worldNames[m.welt] ?? 'Ganze Bibliothek', m.artName].join(' · ');

    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.shade800,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        if (id == null) return false;
        return _deleteNotification(id);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _open(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: WBBoxDecoration(
            color: read ? _card : _card.withValues(alpha: 1.0),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: read
                  ? Colors.white.withValues(alpha: 0.06)
                  : color.withValues(alpha: 0.35),
              width: read ? 1.0 : 1.5,
            ),
            boxShadow: read
                ? []
                : [
                    BoxShadow(
                        color: color.withValues(alpha: 0.12), blurRadius: 10)
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type icon circle
                Container(
                  width: 44,
                  height: 44,
                  decoration: WBCoinDecoration(color),
                  child: Icon(icon, color: WBCoinDecoration.ink, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                color: read ? Colors.white60 : Colors.white,
                                fontSize: 14,
                                fontWeight:
                                    read ? FontWeight.w500 : FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (body.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          body,
                          style: TextStyle(
                            color: Colors.white
                                .withValues(alpha: read ? 0.55 : 0.75),
                            fontSize: 14,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              time.isEmpty ? herkunft : '$herkunft · $time',
                              style: TextStyle(color: color, fontSize: 14),
                            ),
                          ),
                          if (!read)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color: color, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: 6,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Container(
          height: 86,
          decoration: WBBoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const SizedBox(width: 14),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      height: 12,
                      width: 160,
                      decoration: WBBoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                      )),
                  const SizedBox(height: 8),
                  Container(
                      height: 10,
                      width: 220,
                      decoration: WBBoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(6),
                      )),
                ],
              ),
            ),
            const SizedBox(width: 14),
          ]),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none,
              color: Colors.white.withValues(alpha: 0.2), size: 72),
          const SizedBox(height: 20),
          Text(
            'Keine Nachrichten',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hier steht, was in allen vier Welten für dich ankommt.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off,
              color: Colors.white.withValues(alpha: 0.25), size: 60),
          const SizedBox(height: 16),
          Text(
            _error ?? 'Fehler beim Laden',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadNotifications,
            icon: const Icon(Icons.refresh),
            label: const Text('Erneut versuchen'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
