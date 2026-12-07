// "Heute fuer dich" - personal daily dashboard on the portal.
//
// Horizontally scrolling row of compact cards: moon phase, daily impulse,
// today's world highlight and live voice rooms. Each card opens the
// matching world through [onOpenWorld] (0 materie, 1 energie, 2 vorhang,
// 3 ursprung). All data sources fail soft: a card hides or shows a calm
// fallback instead of an error.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/daily_mantra_service.dart';
import '../../services/moon_calculator.dart';
import '../../services/voice_session_service.dart';
import '../wb/wb.dart';
import '../wb/wb_emoji_icon.dart';

class TodayForYouPanel extends StatefulWidget {
  const TodayForYouPanel({super.key, required this.onOpenWorld});

  final void Function(int worldIndex) onOpenWorld;

  @override
  State<TodayForYouPanel> createState() => _TodayForYouPanelState();
}

class _TodayForYouPanelState extends State<TodayForYouPanel> {
  static const _worldKeys = ['materie', 'energie', 'vorhang', 'ursprung'];
  static const _worldNames = ['Materie', 'Energie', 'Vorhang', 'Ursprung'];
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

  // Rotating daily highlight (one world per day).
  static const _featureTitles = [
    'OSINT-Recherche',
    'Chakra-Balance',
    'Symbol-Decoder',
    'Bewusstseins-Atlas',
  ];
  static const _featureSubtitles = [
    'Quellen hinter den Nachrichten',
    'Energiezentren erkennen und aktivieren',
    'Geheime Bedeutungen entschlüsseln',
    'CIA-Dokumente und Quantenbewusstsein',
  ];
  static const _featureEmojis = ['🔎', '🌈', '🔣', '🧠'];

  late final MoonSnapshot _moon = calculateMoonSnapshot(DateTime.now().toUtc());
  Mantra? _mantra;
  // worldIndex -> number of people in live rooms
  final Map<int, int> _live = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final m = await DailyMantraService.instance.today();
      if (mounted && m != null && m.text.trim().isNotEmpty) {
        setState(() => _mantra = m);
      }
    } catch (_) {
      // Soft fail: mantra card shows its fallback text.
    }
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
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final featureIdx = dayOfYear % _featureTitles.length;
    final dateLabel =
        '${_weekdays[now.weekday - 1]}, ${now.day}. ${_months[now.month - 1]}';

    final liveEntries = _live.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final cards = <Widget>[
      for (final e in liveEntries)
        _TodayCard(
          world: _worlds[e.key],
          eyebrow: 'Live jetzt',
          emoji: '🔴',
          title: '${e.value} ${e.value == 1 ? 'Person' : 'Personen'} live',
          subtitle: 'Sprachraum in ${_worldNames[e.key]}',
          pulse: true,
          onTap: () => widget.onOpenWorld(e.key),
        ),
      _TodayCard(
        world: _worlds[featureIdx],
        eyebrow: 'Heute in ${_worldNames[featureIdx]}',
        emoji: _featureEmojis[featureIdx],
        title: _featureTitles[featureIdx],
        subtitle: _featureSubtitles[featureIdx],
        onTap: () => widget.onOpenWorld(featureIdx),
      ),
      _TodayCard(
        world: WBWorld.energie,
        eyebrow: 'Mond',
        emoji: _moon.phaseEmoji,
        title: _moon.phaseLabel,
        subtitle:
            'im ${_moon.moonSignName} ${_moon.moonSignSymbol} · ${_moon.illuminationPercent} beleuchtet',
        onTap: () => widget.onOpenWorld(1),
      ),
      _TodayCard(
        world: WBWorld.ursprung,
        eyebrow: 'Impuls des Tages',
        emoji: '✨',
        title: _mantra?.text ?? 'Atme tief ein. Du bist genau hier richtig.',
        subtitle: _mantra?.author ?? _mantra?.tradition,
        titleMaxLines: 3,
        onTap: () => widget.onOpenWorld(1),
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
    required this.emoji,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.pulse = false,
    this.titleMaxLines = 2,
  });

  final WBWorld world;
  final String eyebrow;
  final String emoji;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool pulse;
  final int titleMaxLines;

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
                  WBEmojiIcon(emoji, size: 18),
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
              Text(
                title,
                maxLines: titleMaxLines,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: context.onBg,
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
