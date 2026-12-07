// Birthstone-Matcher: Kristall-Empfehlungen aus Geburtsmonat,
// Sternzeichen UND Lebenszahl. Bereich K4.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/crystal_library.dart';
import '../../../models/energie_profile.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import 'crystal_ritual_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';

class BirthstoneMatcherScreen extends StatefulWidget {
  const BirthstoneMatcherScreen({super.key});

  @override
  State<BirthstoneMatcherScreen> createState() =>
      _BirthstoneMatcherScreenState();
}

class _BirthstoneMatcherScreenState extends State<BirthstoneMatcherScreen> {
  EnergieProfile? _profile;
  bool _loading = true;
  static const _accent = Color(0xFFA855F7);

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('birthstone_matcher');
    _load();
  }

  Future<void> _load() async {
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (!mounted) return;
    setState(() {
      _profile = p;
      _loading = false;
    });
  }

  String _zodiacFor(DateTime d) {
    final m = d.month;
    final day = d.day;
    if ((m == 3 && day >= 21) || (m == 4 && day <= 19)) return 'Widder';
    if ((m == 4 && day >= 20) || (m == 5 && day <= 20)) return 'Stier';
    if ((m == 5 && day >= 21) || (m == 6 && day <= 20)) return 'Zwillinge';
    if ((m == 6 && day >= 21) || (m == 7 && day <= 22)) return 'Krebs';
    if ((m == 7 && day >= 23) || (m == 8 && day <= 22)) return 'Löwe';
    if ((m == 8 && day >= 23) || (m == 9 && day <= 22)) return 'Jungfrau';
    if ((m == 9 && day >= 23) || (m == 10 && day <= 22)) return 'Waage';
    if ((m == 10 && day >= 23) || (m == 11 && day <= 21)) return 'Skorpion';
    if ((m == 11 && day >= 22) || (m == 12 && day <= 21)) return 'Schütze';
    if ((m == 12 && day >= 22) || (m == 1 && day <= 19)) return 'Steinbock';
    if ((m == 1 && day >= 20) || (m == 2 && day <= 18)) return 'Wassermann';
    return 'Fische';
  }

  /// Lebenszahl 1-9. Die Steine kennen keine Meisterzahlen, deshalb zählt 11
  /// als 2, 22 als 4 und 33 als 6.
  int _lifePathDigit(DateTime birth) =>
      NumerologyEngine.reduceMaster(NumerologyEngine.calculateLifePath(birth));

  /// Scoring: pro Treffer 1 Punkt. Sortiert nach Score, dann Name.
  List<(CrystalEntry, int)> _scored() {
    if (_profile == null) return [];
    final bd = _profile!.birthDate;
    final month = bd.month;
    final zodiac = _zodiacFor(bd);
    final lifePath = _lifePathDigit(bd);

    final scored = <(CrystalEntry, int)>[];
    for (final c in crystalLibrary) {
      int s = 0;
      if (c.birthMonths.contains(month)) s += 3;
      if (c.zodiac.contains(zodiac)) s += 2;
      if (c.lifePathNumber == lifePath) s += 2;
      if (s > 0) scored.add((c, s));
    }
    scored.sort((a, b) {
      if (a.$2 != b.$2) return b.$2.compareTo(a.$2);
      return a.$1.name.compareTo(b.$1.name);
    });
    return scored.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: true,
      appBar: const WBGlassAppBar(
        title: 'Geburtsstein-Matcher',
        world: WBWorld.energie,
      ),
      body: Stack(
        children: [
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 24)),
          const WBVignette(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
              child: _loading
                  ? const WBLoading(world: WBWorld.energie)
                  : _profile == null
                      ? _noProfile()
                      : _matches(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _noProfile() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.diamond_outlined,
                size: 56, color: Color(0xFFC9A84C)),
            const SizedBox(height: 16),
            const Text(
              'Profil mit Geburtsdatum benötigt',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Damit dir die passenden Kristalle zugeordnet werden können,\n'
              'brauchen wir dein Geburtsdatum aus dem Profil.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/profile_settings'),
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Profil bearbeiten'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC9A84C),
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _matches() {
    final bd = _profile!.birthDate;
    final zodiac = _zodiacFor(bd);
    final lp = NumerologyEngine.calculateLifePath(bd);
    final scored = _scored();
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _accent.withValues(alpha: 0.4)),
          ),
          child: Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: _accent, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      _profile!.firstName.isEmpty
                          ? 'Deine Kristalle'
                          : '${_profile!.firstName}s Kristalle',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                  Text(
                    '${bd.day}.${bd.month}.${bd.year} · $zodiac · Lebenszahl $lp',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        if (scored.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('Keine perfekte Übereinstimmung gefunden.',
                  style: TextStyle(color: Colors.white60)),
            ),
          )
        else
          ...scored.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _crystalCard(e.value.$1, e.value.$2, e.key + 1),
              )),
      ],
    );
  }

  Widget _crystalCard(CrystalEntry c, int score, int rank) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CrystalRitualScreen(crystal: c)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  c.displayColor.withValues(alpha: 0.22),
                  Colors.white.withValues(alpha: 0.04),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.displayColor.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accent.withValues(alpha: 0.6),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 1.2),
                    ),
                    child: Text('$rank',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 10),
                  WBEmojiIcon(c.emoji, size: 26, art: c.art),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800)),
                        Text(
                          [c.chakra, c.element]
                              .where((e) => e != null)
                              .join(' · '),
                          style: TextStyle(
                              color: wbReadable(c.displayColor),
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: _accent.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$score Treffer',
                        style: const TextStyle(
                            color: _accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ),
                ]),
                const SizedBox(height: 10),
                Text(c.spiritualEffect,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.5)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (c.birthMonths.contains(_profile!.birthDate.month))
                      _matchPill('Geburtsmonat'),
                    if (c.zodiac.contains(_zodiacFor(_profile!.birthDate)))
                      _matchPill('Sternzeichen'),
                    if (c.lifePathNumber == _lifePathDigit(_profile!.birthDate))
                      _matchPill('Lebenszahl'),
                  ],
                ),
                if (c.howToUse.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded,
                            color: _accent, size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(c.howToUse,
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _matchPill(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: const Color(0xFF66BB6A).withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: const Color(0xFF66BB6A).withValues(alpha: 0.5)),
        ),
        child: Text('$label',
            style: const TextStyle(
                color: Color(0xFF81C784),
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      );
}
