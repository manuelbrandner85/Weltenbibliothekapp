// Birthstone-Matcher: Kristall-Empfehlungen aus Geburtsmonat,
// Sternzeichen UND Lebenszahl. Bereich K4.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/crystal_library.dart';
import '../../../models/energie_profile.dart';
import '../../../services/crystal_match.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/spirit_people.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/crystal_widgets.dart';
import '../../../widgets/energie/fuer_wen.dart';
import 'crystal_ritual_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';

class BirthstoneMatcherScreen extends StatefulWidget {
  const BirthstoneMatcherScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Kristalle": without its own title bar.
  final bool eingebettet;

  @override
  State<BirthstoneMatcherScreen> createState() =>
      _BirthstoneMatcherScreenState();
}

class _BirthstoneMatcherScreenState extends State<BirthstoneMatcherScreen> {
  EnergieProfile? _profile;

  /// Somebody from "Meine Menschen"; null means the user.
  SpiritPerson? _person;

  bool _loading = true;
  static const _accent = Color(0xFF9E38FF);

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('birthstone_matcher');
    _load();
  }

  void _choose(SpiritPerson? p) {
    setState(() => _person = p);
    _load();
  }

  Future<void> _load() async {
    final person = _person;
    final p = person?.alsProfil ??
        (await StorageService().loadEnergieProfile())?.forCalculation;
    if (!mounted || person != _person) return;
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

  /// What the stone shares with the birth date, at most three things.
  List<String> _matchesOf(CrystalEntry c) {
    final birth = _profile!.birthDate;
    return [
      if (c.birthMonths.contains(birth.month)) 'Geburtsmonat',
      if (c.zodiac.contains(_zodiacFor(birth))) 'Sternzeichen',
      if (c.lifePathNumber == _lifePathDigit(birth)) 'Lebenszahl',
    ];
  }

  /// Most matches first, then stones of the birth month.
  List<CrystalEntry> _best() {
    int points(CrystalEntry c) {
      final m = _matchesOf(c);
      return m.length * 2 + (m.contains('Geburtsmonat') ? 1 : 0);
    }

    final fitting = [
      for (final c in crystals)
        if (points(c) > 0) c,
    ]..sort((a, b) {
        final byPoints = points(b).compareTo(points(a));
        return byPoints != 0 ? byPoints : a.name.compareTo(b.name);
      });
    return fitting.take(5).toList();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: !widget.eingebettet,
      appBar: widget.eingebettet
          ? null
          : const WBGlassAppBar(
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
              padding:
                  EdgeInsets.fromLTRB(20, widget.eingebettet ? 12 : 60, 20, 24),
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
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.diamond_outlined,
                size: 56, color: Color(0xFFEBBE3A)),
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
                backgroundColor: const Color(0xFFEBBE3A),
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            FuerWen(person: _person, onGewaehlt: _choose),
          ],
        ),
      ),
    );
  }

  Widget _matches() {
    final bd = _profile!.birthDate;
    final zodiac = _zodiacFor(bd);
    final lp = NumerologyEngine.calculateLifePath(bd);
    final best = _best();
    final first = best.first;
    return ListView(
      children: [
        FuerWen(person: _person, onGewaehlt: _choose),
        const SizedBox(height: 8),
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
        _crystalCard(first, 1),
        const SizedBox(height: 10),
        SpiritForYou(
          meaning: '${first.name} passt zu deinem Geburtsdatum in '
              '${_matchesOf(first).length} von 3 Punkten: '
              '${_matchesOf(first).join(', ')}. Er steht für '
              '${crystalTraits(first).take(2).join(' und ')}.',
          today: 'Such dir etwas in der Farbe dieses Steins und trag es heute '
              'bei dir. Denk bei jedem Blick darauf an eine Stärke von dir.',
          question: 'Welche Stärke hast du, seit du denken kannst?',
          source: 'Geburtsstein',
          tool: 'Meine Kristalle',
        ),
        for (var i = 1; i < best.length; i++) ...[
          const SizedBox(height: 10),
          _crystalCard(best[i], i + 1),
        ],
      ],
    );
  }

  Widget _crystalCard(CrystalEntry c, int rank) {
    final matches = _matchesOf(c);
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
                    decoration: WBCoinDecoration(_accent),
                    child: Text('$rank',
                        style: const TextStyle(
                            color: WBCoinDecoration.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 10),
                  CrystalPicture(c, size: 44),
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
                    child: Text('${matches.length} von 3',
                        style: const TextStyle(
                            color: Color(0xFFBB85FF),
                            fontSize: 14,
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
                    for (final m in matches) _matchPill(m),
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
        child: Text(label,
            style: const TextStyle(
                color: Color(0xFF81C784),
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      );
}
