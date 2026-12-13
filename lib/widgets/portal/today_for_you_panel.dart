// "Heute für dich": the cards of the day on the portal.
//
// Every card names real content of the app and opens exactly that: the next
// lesson, the event, symbol, file and place of the day, moon and mantra.
// Content comes from the register of the search, so new files and places take
// part on their own. A card without an answer from the server stays away.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/symbole/symbol_lexikon.dart' show symbolDesTages;
import '../../screens/energie/energie_day_screen.dart';
import '../../screens/shared/unified_world_map_screen.dart';
import '../../screens/wissen/wissen_ort.dart' show weltAus;
import '../../services/app_suche/app_suche.dart';
import '../../services/app_suche/app_suche_quellen.dart';
import '../../services/daily_mantra_service.dart';
import '../../services/lehre_progress.dart';
import '../../services/live_room.dart';
import '../../services/moon_calculator.dart';
import '../../services/voice_session_service.dart';
import '../../services/world_today.dart';
import '../wb/wb.dart';
import '../wb/wb_emoji_icon.dart';

class TodayForYouPanel extends StatefulWidget {
  const TodayForYouPanel({super.key, this.heute});

  /// Day to show, today if missing.
  final DateTime? heute;

  @override
  State<TodayForYouPanel> createState() => _TodayForYouPanelState();
}

class _TodayForYouPanelState extends State<TodayForYouPanel> {
  static const _worldKeys = ['materie', 'energie', 'vorhang', 'ursprung'];
  static const _worlds = [
    WBWorld.materie,
    WBWorld.energie,
    WBWorld.vorhang,
    WBWorld.ursprung,
  ];
  static const _weekdays = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];
  static const _months = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];

  late final MoonSnapshot _moon = calculateMoonSnapshot(DateTime.now().toUtc());
  late final _tag = widget.heute ?? DateTime.now();
  late final _mantra = mantraOfTheDay(_tag);

  List<_Karte> _ausDerApp = const [];
  _Karte? _weiter;
  _Karte? _ereignis;
  // worldIndex -> number of people in live rooms
  final Map<int, int> _live = {};

  @override
  void initState() {
    super.initState();
    unawaited(_inhalte());
    unawaited(_geschehen());
    unawaited(_load());
  }

  /// One entry of [quelle] for this day, the same for everybody.
  SuchTreffer? _desTages(String quelle, int versatz,
      [bool Function(SuchTreffer)? nur]) {
    final q = appSuche.quelle(quelle);
    if (q is! LokaleQuelle) return null;
    final wahl = [
      for (final t in q.eintraege)
        if (nur == null || nur(t)) t,
    ];
    if (wahl.isEmpty) return null;
    final tag = DateTime.utc(_tag.year, _tag.month, _tag.day)
        .difference(DateTime.utc(2024))
        .inDays;
    return wahl[(tag * 7919 + versatz) % wahl.length];
  }

  _Karte? _karte(String kopf, IconData icon, SuchTreffer? t) => t == null
      ? null
      : _Karte(
          kopf: kopf,
          icon: icon,
          titel: t.titel,
          zusatz: t.untertitel.split(' · ').last,
          welt: t.welt,
          oeffnen: t.oeffnen,
        );

  Future<void> _inhalte() async {
    final fertig = await LehreProgress.load();
    if (!mounted) return;
    final symbol =
        await appSuche.eintrag('symbol', id: symbolDesTages(_tag).id);
    final mantra = await appSuche.eintrag('spirit', id: 'mantra/${_mantra.id}');
    if (!mounted) return;
    setState(() {
      _weiter = _naechsteLektion(fertig);
      _ausDerApp = [
        // Only single files, not the areas that hold them.
        _karte('Akte des Tages', Icons.folder_open_rounded,
            _desTages('akte', 3, (t) => t.id.contains('/'))),
        _karte('Symbol des Tages', Icons.change_history_outlined, symbol),
        _karte('Ort des Tages', Icons.place_outlined, _desTages('ort', 11)),
        _karte('Mantra des Tages', Icons.self_improvement, mantra),
      ].nonNulls.toList();
    });
  }

  /// The teaching with the most finished lessons that is not complete yet.
  _Karte? _naechsteLektion(Set<String> fertig) {
    final q = appSuche.quelle('lehre');
    if (q is! LokaleQuelle || fertig.isEmpty) return null;
    final lektionen = <String, List<SuchTreffer>>{};
    for (final t in q.eintraege) {
      final i = t.id.indexOf('/');
      if (i > 0) (lektionen[t.id.substring(0, i)] ??= []).add(t);
    }
    SuchTreffer? naechste;
    var meiste = 0;
    for (final e in lektionen.entries) {
      final n = LehreProgress.doneIn(fertig, e.key);
      if (n <= meiste || n >= e.value.length) continue;
      final i = [
        for (var i = 0; i < e.value.length; i++)
          if (!fertig.contains(LehreProgress.keyOf(e.key, i))) i,
      ].first;
      naechste = e.value[i];
      meiste = n;
    }
    return _karte('Weiterlernen', Icons.school_rounded, naechste);
  }

  Future<void> _geschehen() async {
    try {
      final alle = await loadWorldToday();
      if (!mounted || alle.isEmpty) return;
      final e = alle.first;
      setState(() => _ereignis = _Karte(
            kopf: 'Gerade auf der Erde',
            icon: Icons.public,
            titel: e.title,
            zusatz: '${dayAndTime(e.when.toLocal())}, ${e.source}',
            welt: 'materie',
            oeffnen: suchSeite(() => UnifiedWorldMapScreen(
                world: 'materie', lat: e.lat, lon: e.lon)),
          ));
    } catch (err) {
      debugPrint('Ereignis des Tages: $err');
    }
  }

  Future<void> _load() async {
    for (var i = 0; i < _worldKeys.length; i++) {
      final sessions =
          await VoiceSessionService.instance.getActiveSessions(_worldKeys[i]);
      final people = sessions.values.fold<int>(0, (a, l) => a + l.length);
      if (!mounted) return;
      if (people > 0) setState(() => _live[i] = people);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = _tag;
    final dateLabel =
        '${_weekdays[now.weekday - 1]}, ${now.day}. ${_months[now.month - 1]}';

    final liveEntries = _live.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final cards = <Widget>[
      for (final e in liveEntries)
        _TodayCard(
          world: _worlds[e.key],
          eyebrow: 'Live jetzt',
          icon: Icons.sensors_rounded,
          title: '${e.value} ${e.value == 1 ? 'Person' : 'Personen'} live',
          subtitle: 'Livestream in ${worldNames[_worldKeys[e.key]]}',
          pulse: true,
          onTap: () => openLive(context, _worldKeys[e.key]),
        ),
      for (final k in [_weiter, _ereignis, ..._ausDerApp].nonNulls)
        _TodayCard(
          world: weltAus(k.welt),
          eyebrow: k.kopf,
          icon: k.icon,
          title: k.titel,
          subtitle: k.zusatz,
          onTap: () => k.oeffnen(context),
        ),
      _TodayCard(
        world: WBWorld.energie,
        eyebrow: 'Mond',
        emoji: _moon.phaseEmoji,
        title: _moon.phaseLabel,
        subtitle: 'im ${_moon.moonSignName}, '
            '${_moon.illuminationPercent} beleuchtet',
        onTap: () => suchSeite(() => const EnergieDayScreen())(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WBSectionHeader(
          eyebrow: 'Heute für dich',
          title: dateLabel,
          padding: const EdgeInsets.fromLTRB(
            WBSpace.lg,
            WBSpace.sm,
            WBSpace.lg,
            WBSpace.sm,
          ),
        ),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: WBSpace.lg),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const SizedBox(width: WBSpace.md),
            itemBuilder: (_, i) => WBStaggerItem(index: i, child: cards[i]),
          ),
        ),
      ],
    );
  }
}

class _Karte {
  const _Karte({
    required this.kopf,
    required this.icon,
    required this.titel,
    required this.zusatz,
    required this.welt,
    required this.oeffnen,
  });

  final String kopf;
  final IconData icon;
  final String titel;
  final String zusatz;
  final String welt;
  final SuchOeffner oeffnen;
}

/// Small entrance animation for horizontally listed cards.
class WBStaggerItem extends StatelessWidget {
  const WBStaggerItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + 70 * index.clamp(0, 6)),
      curve: WBMotion.enterCurve,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(18 * (1 - t), 0), child: c),
      ),
      child: child,
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.world,
    required this.eyebrow,
    this.emoji = '',
    this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.pulse = false,
  });

  final WBWorld world;
  final String eyebrow;

  /// Shown when there is no [icon], for example the phase of the moon.
  final String emoji;
  final IconData? icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final wb = context.wb;
    final p = wb.palette(world);
    return Semantics(
      button: true,
      label: '$eyebrow: $title${subtitle == null ? '' : ', $subtitle'}',
      excludeSemantics: true,
      child: WbTapScale(
        onTap: onTap,
        child: Container(
          width: 216,
          padding: const EdgeInsets.all(WBSpace.md),
          decoration: WBBoxDecoration(
            borderRadius: BorderRadius.circular(WBRadius.lg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.primary.withValues(alpha: 0.22), wb.glassBase],
            ),
            border: Border.all(color: p.primary.withValues(alpha: 0.4)),
            boxShadow: WBElevation.glow(p.primary, intensity: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  icon == null
                      ? WBEmojiIcon(emoji, size: 18)
                      : Icon(icon, size: 18, color: p.label),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                        color: pulse ? WBSemantic.error : p.label,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Flexible: a long mantra shortens instead of overflowing.
              Flexible(
                flex: 4,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: context.onBg,
                  ),
                ),
              ),
              const Spacer(),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: context.onBgSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
