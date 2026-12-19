// ⏳ TIME-CAPSULE - Nachricht an dich selbst in 1/3/6/12 Monaten
//
// Lokal in SharedPreferences. Bei jedem App-Start checkt der UpdateGate (zukuenftig)
// ob heute eine Capsule "reift" - dann erscheint sie als Popup.
// MVP: nur Liste der ausstehenden + gereiften Capsules.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_ambient_particles.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

class TimeCapsuleScreen extends StatefulWidget {
  const TimeCapsuleScreen({super.key});
  @override
  State<TimeCapsuleScreen> createState() => _TimeCapsuleScreenState();
}

class _TimeCapsuleScreenState extends State<TimeCapsuleScreen> {
  static const _kKey = TimeCapsuleScreenKeys.kapseln;
  static const Color _bgDark = Color(0xFF0E0C0B);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF42A5F5);
  static const Color _gold = Color(0xFFFFD700);

  List<_Capsule> _capsules = [];
  bool _loading = true;
  final _msgCtrl = TextEditingController();
  int _months = 3;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _capsules = (prefs.getStringList(_kKey) ?? const [])
        .map((s) {
          try {
            return _Capsule.fromJson(jsonDecode(s) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        })
        .whereType<_Capsule>()
        .toList()
      ..sort((a, b) => a.openAt.compareTo(b.openAt));
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _create() async {
    if (_msgCtrl.text.trim().isEmpty) return;
    HapticFeedback.mediumImpact();
    final now = DateTime.now();
    _capsules.add(_Capsule(
      id: '${now.millisecondsSinceEpoch}',
      message: _msgCtrl.text.trim(),
      sealedAt: now,
      openAt: DateTime(now.year, now.month + _months, now.day, now.hour),
      opened: false,
    ));
    _capsules.sort((a, b) => a.openAt.compareTo(b.openAt));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _kKey, _capsules.map((c) => jsonEncode(c.toJson())).toList());
    _msgCtrl.clear();
    setState(() {});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text('Versiegelt. Öffnet sich am ${_fmt(_capsules.last.openAt)}'),
      backgroundColor: _primary,
    ));
  }

  Future<void> _open(_Capsule c) async {
    if (DateTime.now().isBefore(c.openAt)) return;
    HapticFeedback.heavyImpact();
    final idx = _capsules.indexWhere((x) => x.id == c.id);
    if (idx < 0) return;
    _capsules[idx] = _Capsule(
      id: c.id,
      message: c.message,
      sealedAt: c.sealedAt,
      openAt: c.openAt,
      opened: true,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _kKey, _capsules.map((x) => jsonEncode(x.toJson())).toList());
    setState(() {});
    if (!mounted) return;
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFF1F1B18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Row(children: [
                Icon(Icons.mark_email_read_rounded, color: _gold),
                SizedBox(width: 8),
                Text('Nachricht von früher',
                    style: TextStyle(
                        color: _gold, fontSize: 14, letterSpacing: 2)),
              ]),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Versiegelt am ${_fmt(c.sealedAt)} (${_tage(DateTime.now().difference(c.sealedAt).inDays, 'vor', 'heute')})',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14)),
                    const SizedBox(height: 14),
                    PlainText(c.message,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16, height: 1.6)),
                  ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Schließen',
                        style: TextStyle(color: _primary)))
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return WBScaffold(backgroundColor: _bg(context), body: const WBLoading());
    }
    final ripe = _capsules
        .where((c) => !c.opened && DateTime.now().isAfter(c.openAt))
        .toList();
    final pending = _capsules
        .where((c) => !c.opened && DateTime.now().isBefore(c.openAt))
        .toList();
    final opened = _capsules.where((c) => c.opened).toList();
    return WBScaffold(
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.neutral,
        title: 'Zeitkapsel',
      ),
      body: Stack(fit: StackFit.expand, children: [
        Container(
            decoration: const WBBoxDecoration(
                gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.5,
                    colors: [Color(0x550549B4), Color(0x33082E5C), _bgDark]))),
        const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.neutral, count: 40)),
        SafeArea(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
                children: [
              // Composer
              ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: WBBoxDecoration(
                        color: _primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: _primary.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Nachricht an dich selbst',
                                style: TextStyle(
                                    color: _gold,
                                    fontSize: 12,
                                    letterSpacing: 2,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _msgCtrl,
                              maxLines: 4,
                              maxLength: 1000,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                              decoration: InputDecoration(
                                hintText:
                                    'Was möchtest du dir selbst in der Zukunft sagen?',
                                hintStyle:
                                    const TextStyle(color: Colors.white60),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.04),
                                counterStyle: const TextStyle(
                                    color: Colors.white60, fontSize: 12),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                              ),
                            ),
                            Row(children: [
                              const Text('Öffnen in:',
                                  style: TextStyle(
                                      color: Colors.white60, fontSize: 14)),
                              const SizedBox(width: 8),
                              ...[1, 3, 6, 12].map((m) {
                                final sel = m == _months;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      setState(() => _months = m);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: WBBoxDecoration(
                                        color: sel
                                            ? _primary.withValues(alpha: 0.3)
                                            : Colors.white
                                                .withValues(alpha: 0.05),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: sel
                                                ? _primary
                                                : Colors.transparent),
                                      ),
                                      child: Text('${m}M',
                                          style: TextStyle(
                                              color: sel
                                                  ? Colors.white
                                                  : Colors.white60,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                );
                              }),
                            ]),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _create,
                                icon: const Icon(Icons.lock_clock_rounded,
                                    size: 16),
                                label: const Text('Versiegeln',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.5)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primary,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                          ]),
                    ),
                  )),
              if (ripe.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Bereit zum Öffnen',
                    style: TextStyle(
                        color: _gold,
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                ...ripe.map((c) => _capsuleCard(c, ripe: true)),
              ],
              if (pending.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Versiegelt (${pending.length})',
                    style: TextStyle(
                        color: _primary.withValues(alpha: 0.8),
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                ...pending.map((c) => _capsuleCard(c, ripe: false)),
              ],
              if (opened.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Geöffnet (${opened.length})',
                    style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                ...opened
                    .map((c) => _capsuleCard(c, ripe: false, opened: true)),
              ],
            ])),
        const IgnorePointer(child: WBVignette()),
      ]),
    );
  }

  Widget _capsuleCard(_Capsule c, {required bool ripe, bool opened = false}) {
    final daysLeft = c.openAt.difference(DateTime.now()).inDays;
    final col = ripe ? _gold : (opened ? Colors.white24 : _primary);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: ripe ? () => _open(c) : null,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: col.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                Icon(
                    ripe
                        ? Icons.mark_email_unread_rounded
                        : (opened ? Icons.drafts_rounded : Icons.lock_rounded),
                    color: col,
                    size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            opened
                                ? c.message
                                : (ripe
                                    ? 'Bereit. Tippe zum Öffnen.'
                                    : 'Versiegelte Nachricht'),
                            style: TextStyle(
                                color: opened ? Colors.white60 : col,
                                fontSize: 14,
                                fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(
                            ripe
                                ? 'fällig: ${_fmt(c.openAt)}'
                                : opened
                                    ? 'geöffnet am ${_fmt(c.openAt)}'
                                    : 'öffnet ${_tage(daysLeft, 'in', 'bald')} (${_fmt(c.openAt)})',
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12)),
                      ]),
                ),
              ]),
            ),
          )),
    );
  }

  /// "vor 3 Tagen", "in einem Tag" or [heute] for today.
  static String _tage(int tage, String wort, String heute) => tage <= 0
      ? heute
      : tage == 1
          ? '$wort einem Tag'
          : '$wort $tage Tagen';

  String _fmt(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
}

class _Capsule {
  final String id, message;
  final DateTime sealedAt, openAt;
  final bool opened;
  const _Capsule(
      {required this.id,
      required this.message,
      required this.sealedAt,
      required this.openAt,
      required this.opened});
  Map<String, dynamic> toJson() => {
        'id': id,
        'msg': message,
        'sealed': sealedAt.toIso8601String(),
        'open': openAt.toIso8601String(),
        'opened': opened
      };
  factory _Capsule.fromJson(Map<String, dynamic> j) => _Capsule(
        id: j['id'] as String? ?? '',
        message: j['msg'] as String? ?? '',
        sealedAt:
            DateTime.tryParse(j['sealed'] as String? ?? '') ?? DateTime.now(),
        openAt: DateTime.tryParse(j['open'] as String? ?? '') ?? DateTime.now(),
        opened: (j['opened'] as bool?) ?? false,
      );
}

const _kGemeldet = 'time_capsules_announced_v1';

/// Ids of capsules whose day has come and that are not opened yet.
List<String> reifeKapseln(List<String> stored, DateTime now) => [
      for (final s in stored)
        () {
          try {
            final c = _Capsule.fromJson(jsonDecode(s) as Map<String, dynamic>);
            return !c.opened && !now.isBefore(c.openAt) ? c.id : null;
          } catch (_) {
            return null;
          }
        }(),
    ].whereType<String>().toList();

/// Number of ripe capsules not announced yet; marks them as announced, so
/// the start of the app tells about each capsule once.
Future<int> neueReifeKapseln() async {
  final prefs = await SharedPreferences.getInstance();
  final ripe = reifeKapseln(
      prefs.getStringList(TimeCapsuleScreenKeys.kapseln) ?? const [],
      DateTime.now());
  final told = (prefs.getStringList(_kGemeldet) ?? const []).toSet();
  final neu = ripe.where((id) => !told.contains(id)).toList();
  if (neu.isEmpty) return 0;
  await prefs.setStringList(_kGemeldet, [...told, ...neu]);
  return neu.length;
}

class TimeCapsuleScreenKeys {
  static const kapseln = 'time_capsules_v1';
}
