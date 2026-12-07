import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/energie_profile.dart';
import '../../../services/achievement_service.dart';
import '../../../services/activity_log_service.dart';
import '../../../services/numerology_pdf_service.dart';
import '../../../services/spirit_calculations/cross_system_engine.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/micro_interactions.dart';
import '../../../widgets/profile_required_widget.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

part 'numerology_calculator_screen/widgets_1.dart';
part 'numerology_calculator_screen/widgets_2.dart';
part 'numerology_calculator_screen/widgets_3.dart';
part 'numerology_calculator_screen/widgets_4.dart';

/// 🔢 NUMEROLOGIE-RECHNER
/// Vollständige numerologische Analyse basierend auf Nutzerprofil
class NumerologyCalculatorScreen extends StatefulWidget {
  const NumerologyCalculatorScreen({super.key});

  @override
  State<NumerologyCalculatorScreen> createState() =>
      _NumerologyCalculatorScreenState();
}

class _NumerologyCalculatorScreenState extends State<NumerologyCalculatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  EnergieProfile? _profile;
  EnergieProfile? _partnerProfile; // 🆕 Partner-Profil

  // System-Toggle (Verbesserung 1): false = pythagoraeisch, true = chaldaeisch
  bool _chaldeanMode = false;

  // Cinema background
  late AnimationController _bgCtrl;
  late AnimationController _pulseCtrl;

  // Berechnete Werte
  int? _lifePath;
  int? _soul;
  int? _expression;
  int? _personality;
  int? _personalYear;
  int? _personalMonth;
  int? _personalDay;
  double? _coreFrequency;
  List<Map<String, dynamic>>? _lifeCycles;
  List<Map<String, dynamic>>? _pinnacles;
  List<Map<String, dynamic>>? _challenges;
  List<int>? _masterNumbers;
  List<int>? _karmaNumbers;

  // 🆕 Partner-Kompatibilität
  int? _partnerLifePath;
  int? _partnerSoul;
  int? _partnerExpression;
  int? _compatibilityScore;
  List<String>? _harmonicAspects;
  List<String>? _challengingAspects;

  // 🚀 PERSONAL YEAR JOURNEY MAP (v44.1.0)
  Map<String, dynamic>? _currentYearJourney;
  List<Map<String, dynamic>> _journalEntries = [];
  List<Map<String, dynamic>> _milestones = [];
  bool _isLoadingJourney = false;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 7, vsync: this); // 🚀 7 Tabs inkl. KOSMOS
    _loadProfileAndCalculate();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _pulseCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileAndCalculate() async {
    // 🛡️ FIX grauer Screen: async-Load wartet, bis die Hive-Box offen ist.
    // Der sync-Getter konnte auf langsamen Geräten `null` liefern, obwohl
    // ein Profil vorhanden war → ProfileRequiredWidget erschien fälschlich.
    EnergieProfile? profile;
    try {
      profile = (await StorageService().loadEnergieProfile())?.forCalculation;
    } catch (e) {
      debugPrint('⚠️ Numerologie: Profil-Load fehlgeschlagen: $e');
      profile = null;
    }
    if (!mounted) return;
    if (profile != null) {
      setState(() => _profile = profile);
      _calculateAll();
      await _loadPersonalYearJourney();
    } else {
      setState(() => _profile = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF9C27B0);
    const secondaryColor = Color(0xFFFFD700);
    const accentCyan = Color(0xFF40C4FF);

    return WBScaffold(
      world: WBWorld.energie,
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF080609),
      floatingActionButton: _profile != null
          ? FloatingActionButton.extended(
              onPressed: _shareSoulPortrait,
              backgroundColor: const Color(0xFF7C4DFF),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
              label: const Text('Seelenportraet',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, letterSpacing: 0.4)),
            )
          : null,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        titleWidget: ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            colors: [secondaryColor, primaryColor, accentCyan],
            stops: [0.0, 0.55, 1.0],
          ).createShader(rect),
          child: Text(
            'NUMEROLOGIE',
            style: GoogleFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w300,
              letterSpacing: 6.0,
              color: Colors.white,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: const Color(0xFF080609).withValues(alpha: 0.55),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: secondaryColor,
                  indicatorWeight: 2.5,
                  labelColor: secondaryColor,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                  tabs: const [
                    Tab(text: 'KERN'),
                    Tab(text: 'ZEIT'),
                    Tab(text: 'REISE'),
                    Tab(text: 'ZYKLEN'),
                    Tab(text: 'SPEZIAL'),
                    Tab(text: 'PARTNER'),
                    Tab(text: 'KOSMOS'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(
          children: [
            // ── 1. Tiefster Layer: Nebula-Gradient ─────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: RadialGradient(
                    center: Alignment(
                      -0.4 + _bgCtrl.value * 0.8,
                      -0.6 + _bgCtrl.value * 0.4,
                    ),
                    radius: 1.4,
                    colors: [
                      primaryColor.withValues(alpha: 0.22),
                      accentCyan.withValues(alpha: 0.10),
                      const Color(0xFF080609),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),

            // ── 2. Hyperrealistische glühende Orbs ─────────────────
            Positioned(
              top: -120 + _bgCtrl.value * 60,
              right: -80 + _bgCtrl.value * 20,
              child: _CineOrb(
                color: primaryColor,
                size: 380,
                opacity: 0.18 + _bgCtrl.value * 0.08,
              ),
            ),
            Positioned(
              bottom: -130 + _bgCtrl.value * 50,
              left: -70 + _bgCtrl.value * 18,
              child: _CineOrb(
                color: secondaryColor,
                size: 320,
                opacity: 0.14 + (1 - _bgCtrl.value) * 0.05,
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.45,
              left: MediaQuery.of(context).size.width * 0.25,
              child: _CineOrb(
                color: accentCyan,
                size: 240,
                opacity: 0.10 + _bgCtrl.value * 0.05,
              ),
            ),

            // ── 3. Ambient-Particles (Phase 6 cinematic) ──────────
            const Positioned.fill(
              child: IgnorePointer(
                child: WBAmbientParticles(
                  world: WBWorld.energie,
                  count: 42,
                ),
              ),
            ),

            // ── 4. Subtle horizontaler Light-Beam Sweep ────────────
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.22,
                  child: Align(
                    alignment: Alignment(0, -0.6 + _bgCtrl.value * 1.2),
                    child: Container(
                      height: 1.2,
                      width: double.infinity,
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            secondaryColor.withValues(alpha: 0.5),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── 5. Vignette (oberster atmosphärischer Layer) ──────
            const Positioned.fill(
              child: IgnorePointer(child: WBVignette()),
            ),

            // ── 6. Content ────────────────────────────────────────
            child!,
          ],
        ),
        child: _profile == null
            ? ProfileRequiredWidget(
                worldType: 'energie',
                message: 'Energie-Profil erforderlich',
                onProfileCreated: _loadProfileAndCalculate,
              )
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildCoreNumbersTab(),
                  _buildTimeNumbersTab(),
                  _buildPersonalYearJourneyTab(),
                  _buildCyclesTab(),
                  _buildSpecialNumbersTab(),
                  _buildPartnerCompatibilityTab(),
                  _buildKosmosTab(),
                ],
              ),
      ),
    );
  }

  // Top-Inset fuer alle Tabs: Status-Bar + AppBar (56) + TabBar (46) + Puffer.
  // Wird gebraucht weil extendBodyBehindAppBar=true den Body hinter die
  // AppBar rendert -- ohne dieses Padding ist der obere Teil unsichtbar.
  double _topInset(BuildContext context) =>
      MediaQuery.of(context).padding.top + kToolbarHeight + 46 + 8;

  // Bottom-Inset fuer Tabs mit FAB darauf, damit Inhalt nicht verdeckt wird.
  double _bottomInset() => 100;

  // Erweitert eine pythagoräisch-basierte Beschreibung um System-spezifischen
  // Kontext, sodass Toggle Pyth/Chald sichtbar unterschiedliche Texte liefert
  // -- selbst wenn beide Systeme zufaellig dieselbe Zahl ausspucken.
  // System-Prefix VOR den persoenlichen Text setzen. Wirkt JETZT auch fuer
  // Lebenszahl (User wollte sichtbaren Unterschied). Numerische Identitaet
  // wird transparent kommuniziert.
  String _systemPrefixedDescription(
    String base, {
    required String kind,
    required int number,
  }) {
    final firstName =
        _profile?.firstName.isNotEmpty == true ? _profile!.firstName : 'Du';
    if (_chaldeanMode) {
      final lens = _chaldeanLens(kind, number, firstName);
      return 'CHALDAEISCHE AUSLEGUNG (Klangschwingung, ca. 4000 v. Chr.)\n'
          '——————————————————————\n'
          '$lens\n\n'
          'KLASSISCHE DEUTUNG DER ZAHL $number\n'
          '——————————————————————\n'
          '$base';
    }
    final lens = _pythagoreanLens(kind, number, firstName);
    return 'PYTHAGORAEISCHE AUSLEGUNG (Buchstaben-Reihenfolge)\n'
        '——————————————————————\n'
        '$lens\n\n'
        'KLASSISCHE DEUTUNG DER ZAHL $number\n'
        '——————————————————————\n'
        '$base';
  }

  String _pythagoreanLens(String kind, int n, String name) {
    switch (kind) {
      case 'life':
        return '$name, die pythagoraeische Lebenszahl $n wird aus der '
            'Quersumme deines Geburtsdatums gebildet. Pythagoras sah Zahlen '
            'als Urprinzipien der Welt -- deine $n traegt die Resonanz von '
            'Tag, Monat und Jahr deiner Geburt im westlichen Verstaendnis.';
      case 'soul':
        return '$name, im pythagoraeischen System bilden die Vokale deines '
            'Namens die Seelenzahl $n. Jeder Vokal traegt seinen Wert aus '
            'der alphabetischen Reihenfolge (A=1, E=5, I=9, O=6, U=3). '
            'Deine innersten Wuensche resonieren in diesem System mit $n.';
      case 'expression':
        return '$name, alle Buchstaben deines Namens ergeben '
            'pythagoraeisch die Ausdruckszahl $n. Jeder Buchstabe traegt '
            'den Wert seiner Position im Alphabet (1-9, dann Wiederholung) '
            '-- ein systematisches Verfahren, das Pythagoras ca. 500 v.Chr. '
            'auf Buchstaben uebertrug.';
      case 'personality':
        return '$name, die Konsonanten ergeben pythagoraeisch die Zahl $n. '
            'Sie zeigen, wie andere dich beim ersten Eindruck erleben -- '
            'deine aeussere Maske im westlichen Ordnungssystem.';
      default:
        return 'Pythagoraeische Berechnung der Zahl $n.';
    }
  }

  String _chaldeanLens(String kind, int n, String name) {
    switch (kind) {
      case 'life':
        return '$name, die Lebenszahl bleibt im Chaldaeischen System '
            'numerisch identisch ($n) -- sie wird aus deinem Geburtsdatum '
            'gebildet, nicht aus dem Namen. Aber die chaldaeische Lesart '
            'sieht $n nicht als Buchstabe-Position, sondern als '
            'Klangschwingung. Es ist dieselbe Zahl, aber die Babylonier '
            'verstanden sie als heilige Frequenz, die ueber 6000 Jahre '
            'zurueckreicht.';
      case 'soul':
        return '$name, im chaldaeischen System (4000 v.Chr., Babylonien) '
            'ergibt deine Vokal-Schwingung die Seelenzahl $n. Anders als '
            'bei Pythagoras zaehlt hier nicht die Buchstaben-Position '
            'sondern der Urklang. Die 9 ist heilig und keinem Buchstaben '
            'zugeordnet. Deine Seele resoniert auf einer archaischen, '
            'vorsemitischen Ebene mit $n.';
      case 'expression':
        return '$name, dein vollstaendiger Name ergibt chaldaeisch die '
            'Schwingung $n. Dieses aeltere Verfahren betrachtet jeden '
            'Buchstaben als individuellen Klangtraeger -- die Resonanz ist '
            'oft spezifischer und ueberraschender als beim pythagoraeischen '
            'Pendant, weil sich nicht alle Buchstaben gleich verteilen.';
      case 'personality':
        return '$name, deine Konsonanten ergeben chaldaeisch die Zahl $n. '
            'Hier zeigt sich, wie deine Stimme klingt, wenn andere dich '
            'erstmals wahrnehmen -- archaische Klangresonanz statt '
            'systematischer Werteberechnung.';
      default:
        return 'Chaldaeische Berechnung -- Klangschwingung, 9 ist heilig.';
    }
  }

  String _getPersonalizedNumberText(String type, int number) {
    final firstName = _profile?.firstName ?? 'Du';

    if (type.contains('Lebenszahl')) {
      return _getLifePathText(firstName, number);
    } else if (type.contains('Seelenzahl')) {
      return _getSoulNumberText(firstName, number);
    } else if (type.contains('Ausdruckszahl')) {
      return _getExpressionNumberText(firstName, number);
    } else if (type.contains('Persönlichkeitszahl')) {
      return _getPersonalityNumberText(firstName, number);
    } else if (type.contains('Persönliches Jahr')) {
      return _getPersonalYearText(firstName, number);
    } else if (type.contains('Persönlicher Monat')) {
      return _getPersonalMonthText(firstName, number);
    } else if (type.contains('Persönlicher Tag')) {
      return _getPersonalDayText(firstName, number);
    }
    return '';
  }

  String _getLifePathText(String name, int number) {
    switch (number) {
      case 1:
        return '$name, deine Lebenszahl 1 zeigt, dass du als geborener Anführer und Pionier mit einer kraftvollen Mission auf die Welt gekommen bist! Du trägst eine außergewöhnliche Pionierenergie in dir - mutig, absolut unabhängig, selbstbestimmt und voller ungebändigtem Tatendrang und initiative Kraft. Dein Lebensweg fordert dich nachdrücklich auf, mutiges Neuland zu betreten, eigene, unkonventionelle Wege zu gehen und dabei als leuchtendes Vorbild voranzuschreiten. Menschen mit der Lebenszahl 1 sind hier, um radikale Originalität zu verkörpern, neue Ideen und Projekte zu initiieren und andere durch ihr mutiges Beispiel zu inspirieren und zu ermächtigen. Du bist ein Wegbereiter, ein Innovator und ein Trendsetter - jemand, der nicht folgt, sondern führt. Deine größte Herausforderung ist es, Selbstvertrauen zu entwickeln ohne arrogant zu werden, und Führung zu übernehmen ohne dominant zu sein. Wenn du deine 1-Energie meisterst, wirst du ein inspirierender Anführer, der andere ermächtigt, ebenfalls ihre Einzigartigkeit zu leben!';
      case 2:
        return '$name, mit der Lebenszahl 2 bist du als natürlicher Vermittler, sensibler Diplomat und Brückenbauer zwischen Welten geboren worden! Deine größte, wertvollste Stärke liegt in deiner außergewöhnlichen Sensibilität, deinem feinen Gespür für zwischenmenschliche Dynamiken und deinem herausragenden diplomatischen Geschick. Du verstehst es meisterhaft, emotionale Brücken zwischen Menschen zu bauen, Konflikte sanft zu lösen und tiefgreifende Harmonie zu schaffen, wo vorher Dissonanz herrschte. Dein Lebensweg dreht sich zentral um Partnerschaft, authentische Kooperation, feinfühlige Balance zwischen Geben und Nehmen und das Meistern von Beziehungsdynamiken. Du bist hier, um zu zeigen, dass wahre Stärke nicht in Dominanz liegt, sondern in Empathie, Geduld und der Fähigkeit, zuzuhören und zu verstehen. Deine größte Herausforderung ist es, deine eigenen Bedürfnisse nicht zu vernachlässigen, während du für andere da bist, und klare Grenzen zu setzen ohne deine liebevolle Natur zu verlieren!';
      case 3:
        return '$name, deine Lebenszahl 3 offenbart dich als hochkreativen Kommunikator und künstlerischen Selbstausdrücker mit einer leuchtenden Seele! Du trägst eine außergewöhnlich künstlerische, verspielte Seele in dir, die sich unbedingt durch Worte, visuelle Kunst, Musik, Performance oder jede andere kreative Form ausdrücken möchte und muss. Freude, unbeschwerter Optimismus, authentischer Selbstausdruck und das Teilen deiner inneren Welt sind deine zentralen Lebensthemen und deine größte Gabe. Menschen mit der Lebenszahl 3 sind hier, um Schönheit, Farbe, Lebendigkeit und Freude in eine oft zu ernste Welt zu bringen und andere durch ihre kreative Energie zu inspirieren und zu berühren. Du bist ein geborener Entertainer, Künstler und Geschichtenerzähler - jemand, der durch seinen Ausdruck andere zum Lachen, Weinen und Fühlen bringt. Deine größte Herausforderung ist es, Disziplin zu entwickeln und deine vielfältigen Talente zu fokussieren, statt dich in zu vielen Projekten zu verzetteln!';
      case 4:
        return '$name, die Lebenszahl 4 macht dich zum soliden, zuverlässigen Fundament-Erbauer und Meister der materiellen Welt! Du bist außergewöhnlich praktisch veranlagt, hochgradig diszipliniert, organisiert und schätzt klare Strukturen, Ordnung und Vorhersehbarkeit zutiefst. Dein Lebensweg erfordert große Geduld, konsequente harte Arbeit, Ausdauer und das bewusste Schaffen von langfristiger Stabilität und Sicherheit - sowohl für dich selbst als auch für andere, die auf dich zählen. Du bist der zuverlässige Fels in der Brandung, auf den sich Menschen absolut verlassen können, wenn alles andere wackelt. Menschen mit der 4 sind hier, um zu zeigen, dass erfolgreiche Manifestation Schritt-für-Schritt-Arbeit erfordert und dass wahrer Erfolg auf soliden Fundamenten gebaut wird, nicht auf luftigen Träumen. Deine größte Herausforderung ist es, Flexibilität zu entwickeln und auch mal loszulassen, ohne deine wertvolle Struktur-Gabe zu verlieren. Wenn du deine 4-Energie meisterst, kannst du buchstäblich Imperien aufbauen!';
      case 5:
        return '$name, mit der Lebenszahl 5 verkörperst du absolute Freiheit, ungezügelte Abenteuerlust und den unstillbaren Drang nach vielfältigen Erfahrungen! Du bist ein geborener, rastloser Entdecker und Freigeist, der Vielfalt, Abwechslung und Stimulation liebt und sich extrem ungern einengen, begrenzen oder festlegen lässt. Dein spannender Lebensweg führt dich durch viele verschiedene, abwechslungsreiche Erfahrungen, Orte, Beziehungen und Lebensphasen - jede einzelne davon erweitert deinen Horizont, vertieft dein Verständnis und macht dich zu einem weltgewandten, weisen Menschen. Veränderung ist nicht dein Feind oder eine Bedrohung, sondern dein treuer, geliebter Begleiter und Lehrer. Menschen mit der 5 sind hier, um zu zeigen, dass wahre Freiheit von innen kommt, dass Anpassungsfähigkeit eine Superkraft ist und dass das Leben ein großes Abenteuer sein soll, nicht eine langweilige Routine. Deine größte Herausforderung ist es, Disziplin und Commitment zu entwickeln, ohne deine kostbare Freiheit zu opfern!';
      case 6:
        return '$name, deine Lebenszahl 6 zeigt dein außergewöhnlich großes, liebevolles Herz für andere Menschen und deine tiefe Fürsorge-Natur! Du bist der natürliche, selbstlose Kümmerer, Heiler, Ernährer und Beschützer, dem das Wohl von Familie, Freunden und der gesamten Gemeinschaft zutiefst am Herzen liegt. Verantwortung trägst du nicht als Last, sondern mit echter Liebe, Hingabe und Freude, und deine bedingungslose Fürsorge kennt kaum Grenzen oder Einschränkungen. Dein bedeutungsvoller Lebensweg dreht sich zentral um bedingungslose Liebe, harmonische Beziehungen, nährende Fürsorge und den selbstlosen Dienst am Nächsten und am größeren Ganzen. Menschen mit der 6 sind hier, um zu zeigen, dass wahre Stärke in Mitgefühl liegt, dass Geben seliger ist als Nehmen und dass Liebe die mächtigste Kraft im Universum ist. Deine größte Herausforderung ist es, auch gut für dich selbst zu sorgen, klare Grenzen zu setzen und nicht in Co-Abhängigkeit zu verfallen. Du bist ein Engel auf Erden!';
      case 7:
        return '$name, die Lebenszahl 7 macht dich zum tiefsinnigen spirituellen Sucher, Wahrheitsforscher und Mysterien-Erkunder! Du bist ein außergewöhnlich tiefer, analytischer Denker und Philosoph, der unermüdlich nach ultimativer Wahrheit, tiefer Weisheit und spirituellem Verständnis strebt und sucht. Innere Einkehr, meditative Stille, sorgfältige Analyse und kontemplative Rückzugszeiten sind deine wichtigsten Werkzeuge und Methoden, um die großen Mysterien des Lebens, des Bewusstseins und der Existenz zu verstehen und zu durchdringen. Dein faszinierender Weg führt dich bewusst von äußerem Lärm, oberflächlichem Geschwätz und materieller Ablenkung weg - hinein in die tiefe Stille, Klarheit und Weisheit deines eigenen erwachten Bewusstseins. Menschen mit der 7 sind hier, um zu zeigen, dass wahre Antworten im Inneren liegen, dass Einsamkeit keine Strafe sondern ein Geschenk ist und dass spirituelle Entwicklung der wahre Lebenszweck ist. Deine größte Herausforderung ist es, auch menschliche Verbindungen zu pflegen und dein Wissen zu teilen, statt dich völlig zurückzuziehen!';
      case 8:
        return '$name, mit der kraftvollen Lebenszahl 8 trägst du intensive Meisterschafts-Energie, manifestierende Macht und Führungskraft in dir! Du bist prädestiniert, bestimmt und ausgestattet für bedeutenden materiellen Erfolg, einflussreiche Machtpositionen und finanziellen Überfluss auf höchstem Niveau. Dein anspruchsvoller, herausfordernder Lebensweg erfordert das Meistern einer subtilen, aber entscheidenden Balance zwischen materieller und spiritueller Welt, zwischen Macht und Demut, zwischen Nehmen und Geben. Du lernst durch direkte Erfahrung, echten Überfluss zu manifestieren, Wohlstand zu erschaffen und gleichzeitig absolute Integrität, ethische Werte und spirituelle Prinzipien zu wahren und zu leben. Erfolg, Wohlstand und Einfluss sind tatsächlich dein göttliches Geburtsrecht - aber nur, wenn du sie weise, verantwortungsvoll und zum Wohle aller nutzt, nicht nur für dich selbst. Menschen mit der 8 sind hier, um zu demonstrieren, dass spiritueller Wohlstand und materieller Erfolg sich nicht widersprechen müssen. Deine Herausforderung: Macht ohne Arroganz, Erfolg ohne Gier!';
      case 9:
        return '$name, deine Lebenszahl 9 zeigt den vollendeten, reifen Weltenbürger und universellen Humanisten mit einem Herzen für die gesamte Menschheit! Du trägst tiefes, allumfassendes Mitgefühl für alle Menschen, Kulturen und Lebewesen in dir - unabhängig von Herkunft, Religion oder sozialem Status. Dein bedeutungsvoller, transformativer Lebensweg dreht sich zentral um Selbstlosigkeit, universelle Liebe, gelebte Weisheit und den aufopfernden Dienst an einem viel größeren Ganzen als nur deinem eigenen kleinen Ego. Du bist hier auf der Erde, um alte, überholte Zyklen bewusst abzuschließen, karmische Lektionen zu vollenden und andere Menschen durch tiefgreifende Transformation, Heilung und spirituelles Erwachen zu führen und zu begleiten. Menschen mit der 9 sind hier, um zu zeigen, dass wahre Erfüllung nicht im Nehmen, sondern im bedingungslosen Geben liegt, dass alle Menschen verbunden sind und dass Loslassen oft wichtiger ist als Festhalten. Deine größte Herausforderung: Gesunde Grenzen setzen und auch an dich selbst denken!';
      case 11:
        return '$name, die heilige Meisterzahl 11 macht dich zum spirituellen Botschafter, Lichtträger und inspirierten Visionär mit einer besonderen Mission! Du trägst eine außergewöhnlich intensive, fast elektrische, hochschwingende Energie in dir - hochsensibel, extrem intuitiv, hellfühlig und visionär begabt auf mehreren Ebenen. Dein herausfordernder, aber bedeutungsvoller Lebensweg erfordert nachdrücklich, dass du deine außergewöhnlichen spirituellen Gaben bewusst entwickelst, kultivierst, meisterst und sie dann selbstlos zum Wohl der gesamten Menschheit einsetzt, nicht nur für persönlichen Gewinn. Du bist ein wahrer Lichtbringer, spiritueller Lehrer und Inspirationsquelle - jemand, der anderen den Weg zeigt, ihr eigenes Licht zu erkennen und zu entfachen. Menschen mit der 11 haben häufig paranormale Fähigkeiten, prophetische Träume und tiefe spirituelle Einsichten. Deine größte Herausforderung ist es, mit deiner intensiven Sensibilität und hohen Schwingung in dieser dichten, materiellen Welt zurechtzukommen, ohne überwältigt zu werden oder dich zurückzuziehen!';
      case 22:
        return '$name, mit der mächtigen Meisterzahl 22 bist du der legendäre Meisterbaumeister - jemand, der Träume in greifbare Realität verwandeln kann! Du vereinst auf einzigartige, seltene Weise spirituelle Vision, höheres Bewusstsein und mystische Einsicht mit außergewöhnlicher praktischer Umsetzungskraft, organisatorischem Talent und manifestierender Macht. Dein großartiger, anspruchsvoller Lebensweg fordert dich nachdrücklich auf, wirklich Großes zu erschaffen - bedeutende Projekte, Organisationen, Systeme oder Bewegungen, die die Welt nachhaltig verändern, verbessern und für Generationen Bestand haben. Du hast das außergewöhnliche, seltene Potenzial, kühne Träume und visionelle Konzepte in greifbare, funktionierende Realität zu verwandeln und damit die physische Welt zu transformieren. Menschen mit der 22 sind hier, um zu zeigen, dass spirituelle Ideale auf der Erde manifestiert werden können und dass ein einzelner Mensch buchstäblich die Welt verändern kann. Deine Herausforderung: Diese immense Kraft weise und verantwortungsvoll einzusetzen!';
      case 33:
        return '$name, die Meisterzahl 33 macht dich zum Meisterlehrer der Liebe. Du verkörperst bedingungslose Liebe und Hingabe. Dein Lebensweg dreht sich um Heilung, Lehren und die Erhebung der Menschheit. Du bist hier, um durch dein Beispiel zu zeigen, was wahre Liebe bedeutet.';
      default:
        return '$name, deine Lebenszahl $number trägt eine einzigartige Schwingung, die deinen individuellen Weg prägt.';
    }
  }

  String _getSoulNumberText(String name, int number) {
    switch (number) {
      case 1:
        return '$name, tief in deiner unsterblichen Seele brennt kraftvoll und unauslöschlich der intensive Wunsch nach vollkommener Unabhängigkeit, Autonomie und Selbstbestimmung! Du sehnst dich aus tiefstem Herzen danach, dein absolut eigenes Ding zu machen, deinen einzigartigen Weg zu gehen und niemals im Schatten anderer zu stehen oder deren Erwartungen zu erfüllen. Deine innere, authentische Stimme ruft ständig und unaufhörlich nach Führung, nach Selbstbestimmung, nach der Freiheit, deine eigenen Entscheidungen zu treffen - ohne Einmischung, ohne Kontrolle, ohne fremde Beeinflussung. Du fühlst dich am lebendigsten, erfülltesten und glaubst am meisten an dich selbst, wenn du autonom handelst, eigene Pfade beschreitest und als Pionier vorangehst. Deine Seele schreit förmlich nach Originalität, nach dem Mut, anders zu sein, nach der Kraft, deiner inneren Wahrheit zu folgen - koste es, was es wolle. Abhängigkeit von anderen, Konformität und das Befolgen fremder Regeln fühlen sich für dich wie ein seelisches Gefängnis an, das deine wahre Natur erstickt!';
      case 2:
        return '$name, deine ewige Seele sehnt sich aus tiefstem Herzen nach tiefer, authentischer Verbundenheit und wahrer emotionaler Intimität mit anderen Menschen! Du wünschst dir von ganzem Herzen Harmonie, echte Partnerschaft auf Augenhöhe und das unbeschreiblich schöne Gefühl, wirklich und vollständig verstanden, gesehen und wertgeschätzt zu werden - nicht nur oberflächlich, sondern in deiner ganzen Tiefe. Frieden in Beziehungen, emotionale Sicherheit und harmonische Verbindungen sind dir wichtiger und wertvoller als materieller Erfolg, äußere Anerkennung oder alles andere in dieser Welt. Du fühlst dich am lebendigsten, erfülltesten und am meisten bei dir selbst, wenn du in liebevollen, ausgewogenen Beziehungen lebst, in denen du geben und empfangen kannst. Deine sensible Seele sehnt sich nach tiefer emotionaler Verbindung, nach dem Gefühl, ein Teil von etwas Größerem zu sein, nach der Gewissheit, dass du nicht allein auf dieser Welt bist. Einsamkeit, Isolation und zwischenmenschliche Konflikte schmerzen dich tiefer als jeden anderen!';
      case 3:
        return '$name, in deinem tiefsten Innersten, im Kern deiner unsterblichen Seele, lebt kraftvoll und unauslöschlich der brennende Wunsch nach freiem, authentischem, künstlerischem Selbstausdruck! Deine Seele möchte sich unbedingt zeigen, sich mitteilen, kommunizieren, erschaffen und echte, ansteckende Freude in die Welt verbreiten - durch Worte, durch Kunst, durch Musik, durch jede Form kreativen Ausdrucks. Du fühlst dich am lebendigsten, erfülltesten und am meisten bei dir selbst, wenn du dich künstlerisch, kreativ oder kommunikativ ausdrücken kannst und darfst, wenn du deine innere Welt nach außen bringen kannst. Deine Seele schreit förmlich danach, gesehen, gehört und wertgeschätzt zu werden - nicht für das, was du tust oder leistest, sondern für das, was du bist und ausdrückst. Verstecken, unterdrücken und dich nicht zeigen dürfen fühlt sich für dich wie ein langsamer seelischer Tod an. Du brauchst kreative Freiheit wie andere Luft zum Atmen!';
      case 4:
        return '$name, deine unsterbliche Seele sehnt sich aus tiefstem Herzen nach absoluter Sicherheit, beständiger Ordnung und einem unerschütterlichen Fundament im Leben! Du wünschst dir von ganzem Herzen ein solides, zuverlässiges Fundament, auf dem du fest und sicher bauen kannst - emotional, finanziell, strukturell. Stabilität, Vorhersehbarkeit, Zuverlässigkeit und klare Strukturen geben deiner sensiblen Seele das tiefe, beruhigende Gefühl von innerem Frieden, Sicherheit und Geborgenheit, das du so dringend brauchst. Du fühlst dich am wohlsten, erfülltesten und am meisten bei dir selbst, wenn dein Leben geordnet, strukturiert und vorhersehbar ist, wenn du weißt, woran du bist. Deine Seele schreit geradezu nach Sicherheit - nicht aus Angst, sondern aus dem tiefen Bedürfnis nach einem stabilen Hafen in den Stürmen des Lebens. Chaos, Unordnung, Unvorhersehbarkeit und Instabilität verursachen dir tiefen seelischen Stress und Unbehagen. Du bist der geborene Fundament-Bauer!';
      case 5:
        return '$name, tief in deiner wilden, rastlosen Seele lodert kraftvoll und unauslöschlich die brennende, unstillbare Sehnsucht nach absoluter Freiheit, aufregendem Abenteuer und vielfältigen, stimulierenden Erfahrungen! Deine ungezähmte Seele möchte unbedingt Grenzen sprengen, alte Mauern einreißen, die weite Welt erkunden, neue Horizonte entdecken und möglichst vielfältige, bereichernde Erfahrungen sammeln - je mehr, desto besser! Routine, Vorhersehbarkeit, starre Strukturen und langweilige Gleichförmigkeit sind wie tödliches Gift für dein inneres, loderndes Freiheitsfeuer - sie ersticken deine Lebendigkeit und lassen deine Seele vertrocknen. Du fühlst dich am lebendigsten, erfülltesten und am meisten du selbst, wenn du frei bist - frei zu reisen, frei zu erforschen, frei zu experimentieren, frei, spontane Entscheidungen zu treffen. Deine Seele schreit förmlich nach Bewegung, Veränderung, Abwechslung und neuen, aufregenden Erfahrungen. Stillstand fühlt sich für dich wie lebendig begraben sein an!';
      case 6:
        return '$name, deine unendlich liebevolle, fürsorgliche Seele wird kraftvoll und nachhaltig genährt von bedingungsloser Liebe, echter Fürsorge und dem schönen Gefühl, gebraucht und wertvoll zu sein! Du sehnst dich aus tiefstem Herzen danach, für andere da zu sein, sie zu umsorgen, zu beschützen, zu nähren und tiefgreifende Harmonie in deinem Umfeld zu schaffen - in deiner Familie, in Beziehungen, in deiner Gemeinschaft. Das erfüllende Gefühl, wirklich gebraucht zu werden, einen positiven Unterschied zu machen und anderen zu helfen, erfüllt dein großes, offenes Herz mit tiefer Freude, Zufriedenheit und Sinn. Du fühlst dich am lebendigsten, erfülltesten und am meisten bei dir selbst, wenn du liebevoll für andere sorgen kannst, wenn du geben, nähren und heilen darfst. Deine Seele blüht auf durch Liebe, Verbindung und das Wissen, dass du das Leben anderer besser machst. Egoismus, Kälte und emotionale Distanz fühlen sich für dich völlig falsch und unerträglich an!';
      case 7:
        return '$name, in deiner tiefsinnigen, forschenden Seele lebt kraftvoll und unauslöschlich die intensive, niemals endende Suche nach ultimativer Wahrheit, tiefer Weisheit und spirituellem Verständnis! Du sehnst dich aus tiefstem Herzen nach tiefem, durchdringendem Verstehen, nach klaren, befriedigenden Antworten auf die großen, existenziellen Fragen des Lebens - Wer bin ich? Warum bin ich hier? Was ist der Sinn? Oberflächlichkeit, seichtes Geschwätz und triviale Unterhaltungen befriedigen deine tiefe, forschende Seele nicht - sie langweilen und frustrieren dich eher. Du fühlst dich am lebendigsten, erfülltesten und am meisten bei dir selbst, wenn du in die Tiefe gehen kannst - beim Studieren, beim Meditieren, beim philosophischen Nachdenken, beim Erforschen von Mysterien. Deine Seele dürstet nach Erkenntnis, nach Wahrheit, nach Weisheit wie andere nach Wasser. Unwissenheit und Oberflächlichkeit sind für dich unerträglich. Du bist ein geborener Wahrheitssucher!';
      case 8:
        return '$name, deine kraftvolle, ambitionierte Seele strebt unaufhaltsam und zielstrebig nach bedeutendem Erfolg, wohlverdientem Einfluss und aufrichtiger Anerkennung für deine Leistungen! Du möchtest aus tiefstem Herzen etwas wirklich Bedeutsames erschaffen, einen bleibenden, positiven Eindruck hinterlassen und deine natürliche Macht, deine Fähigkeiten zum Guten, zum Wohle aller einsetzen - nicht aus Ego, sondern aus dem tiefen Wunsch, einen Unterschied zu machen. Einfluss, materielle Fülle, finanzieller Überfluss und gesellschaftlicher Status sind integraler Teil deiner inneren Vision und deines Lebenstraums - nicht als Selbstzweck, sondern als Mittel, um Großes zu bewirken. Du fühlst dich am lebendigsten, erfülltesten und am meisten bei dir selbst, wenn du an ambitionierten Zielen arbeitest, wenn du Erfolge feierst und wenn du deine manifestierende Kraft einsetzt. Deine Seele schreit nach Meisterschaft, nach dem Erreichen von Exzellenz, nach dem Gefühl, wirklich etwas erreicht zu haben!';
      case 9:
        return '$name, tief in deiner altruistischen, weisen Seele lebst du kraftvoll und kompromisslos für ein höheres, universelles Ideal, das über dein kleines Ego hinausgeht! Du sehnst dich aus tiefstem Herzen danach, der gesamten Menschheit zu dienen, einen positiven Unterschied zu machen und wirklich, nachhaltig etwas Bedeutsames zu bewirken - nicht für persönlichen Ruhm, sondern aus echter Liebe zur Menschheit. Dein großes, mitfühlendes Herz schlägt kraftvoll und rhythmisch für das große Ganze, für universelle Liebe, für globale Gerechtigkeit, für die Heilung der Welt - nicht nur für deine kleine, persönliche Welt. Du fühlst dich am lebendigsten, erfülltesten und am meisten bei dir selbst, wenn du anderen selbstlos dienst, wenn du gibst ohne zu nehmen, wenn du die Welt ein bisschen besser machst. Deine reife Seele versteht, dass wahre Erfüllung nicht im Nehmen liegt, sondern im bedingungslosen Geben. Egoismus und Kleingeistigkeit sind dir fremd!';
      case 11:
        return '$name, deine Seelenzahl 11 steht für den Wunsch nach Sinn und Inspiration. Du nimmst Stimmungen fein wahr und möchtest andere ermutigen. Zeiten der Stille tun dir gut, damit aus vielen Eindrücken Klarheit wird. Als Grundzahl wirkt die 2: Nähe und Harmonie sind dir wichtig.';
      case 22:
        return '$name, deine Seelenzahl 22 steht für den Wunsch, etwas Bleibendes zu schaffen, das vielen nützt. Dich erfüllt es, wenn aus einer Vision ein fertiges Werk wird. Als Grundzahl wirkt die 4: Verlässlichkeit und ein klarer Plan geben dir Halt.';
      case 33:
        return '$name, deine Seelenzahl 33 steht für den Wunsch, zu heilen, zu lehren und Geborgenheit zu geben. Du bist erfüllt, wenn es anderen durch dich besser geht. Als Grundzahl wirkt die 6: Vergiss über der Fürsorge für andere nicht dich selbst.';
      default:
        return '$name, deine Seelenzahl $number offenbart deine tiefsten inneren Wünsche und was dein Herz wirklich zum Singen bringt.';
    }
  }

  String _getExpressionNumberText(String name, int number) {
    switch (number) {
      case 1:
        return '$name, du bist mit außergewöhnlichen, natürlichen Führungsqualitäten, Pioniergeist und initiierender Kraft reichlich gesegnet! Deine besonderen Talente und Stärken liegen eindeutig in mutiger Innovation, entschlossenem Mut, kreativer Originalität und der bemerkenswerten Fähigkeit, Dinge ins Rollen zu bringen, Projekte zu starten und als Erster neue Wege zu gehen. Menschen folgen ganz natürlich, instinktiv und bereitwillig deiner kraftvollen Energie, deiner klaren Vision und deinem inspirierenden Beispiel, wenn du authentisch, integer und selbstsicher vorangehst und den Weg zeigst. Du hast die seltene Gabe, andere zu ermächtigen, ebenfalls mutiger zu werden und ihre eigene Führungskraft zu entdecken. Deine natürliche Autorität kommt nicht von Außen, sondern von deiner inneren Stärke und Klarheit. Du bist geboren, um zu initiieren, zu erneuern und voranzugehen - nicht zu folgen!';
      case 2:
        return '$name, deine größten, wertvollsten Talente und natürlichen Gaben liegen eindeutig in subtiler Diplomatie, tiefem Einfühlungsvermögen und sensitiver Wahrnehmung zwischenmenschlicher Dynamiken! Du kannst meisterhaft zwischen verschiedenen Menschen, Gruppen und Standpunkten vermitteln, Brücken bauen wo vorher Gräben waren und verstehst es intuitiv, unterschiedliche, oft widersprüchliche Perspektiven zu vereinen, zu integrieren und in Harmonie zu bringen. Deine außergewöhnliche Sensibilität, deine Fähigkeit, feinste emotionale Nuancen wahrzunehmen und dein natürliches Gespür für Stimmungen sind nicht Schwäche, sondern deine größte Superkraft und dein wertvollstes Geschenk! Du bist ein geborener Friedensstifter, Mediator und Brückenbauer. Die Welt braucht deine einzigartige Fähigkeit, Herzen zu verbinden!';
      case 3:
        return '$name, du bist ein wahrlich geborener, hochtalentierter Kommunikator, begabter Künstler und kreativer Selbstausdrücker mit vielfältigen Talenten! Worte, Farben, Musik, Bewegung, Design - du kannst dich auf zahlreiche, vielfältige kreative Weisen ausdrücken, kommunizieren und anderen Freude bereiten. Deine natürliche Kreativität, dein ansteckender Optimismus, deine spielerische Leichtigkeit und deine Fähigkeit, Schönheit und Inspiration zu erschaffen, sind absolut ansteckend und inspirierend für alle um dich herum! Du hast die seltene Gabe, komplexe Ideen einfach und unterhaltsam zu vermitteln, Menschen durch deine Worte oder Kunst zu berühren und Räume mit Lebendigkeit, Farbe und Freude zu füllen. Deine Ausdruckskraft ist dein größtes Geschenk - nutze sie weise und großzügig!';
      case 4:
        return '$name, deine besonderen, wertvollen Talente und natürlichen Stärken liegen eindeutig im präzisen Organisieren, systematischen Planen, strukturierten Aufbauen und praktischen Manifestieren greifbarer Ergebnisse! Du kannst meisterhaft aus verwirrendem Chaos klare Ordnung schaffen, aus vagen Ideen konkrete Pläne entwickeln und diese Pläne dann Schritt für Schritt methodisch in greifbare, materielle Realität umsetzen und manifestieren. Deine außergewöhnliche praktische Intelligenz, dein scharfer Verstand für Details, deine Ausdauer und deine Fähigkeit, langfristig zu denken und zu planen sind absolut beeindruckend und machen dich unentbehrlich! Du bist der geborene Fundament-Bauer, Projekt-Manager und zuverlässige Umsetzer, auf den sich alle verlassen können. Ohne Menschen wie dich würde keine Vision jemals Realität werden!';
      case 5:
        return '$name, du bist außergewöhnlich vielseitig begabt, hochgradig anpassungsfähig und kannst dich erstaunlich schnell, mühelos an völlig neue Situationen, Menschen und Umstände anpassen! Deine besonderen Talente und natürlichen Stärken liegen eindeutig in lebendiger, mitreißender Kommunikation, überzeugender Verkäuferkraft, dem natürlichen, charismatischen Umgang mit unterschiedlichsten Menschen und der Fähigkeit, Verbindungen herzustellen. Flexibilität, Anpassungsfähigkeit, natürliches Charisma und deine Fähigkeit, Menschen für Ideen zu begeistern sind deine größten, wertvollsten Stärken! Du kannst in fast jeder Situation glänzen, dich in verschiedenste Rollen einfühlen und Menschen aus allen Lebensbereichen erreichen. Deine Vielseitigkeit ist deine Superkraft - nutze sie weise!';
      case 6:
        return '$name, du hast ein tiefes, natürliches, angeborenes Talent für Heilung, nährende Fürsorge, liebevolle Unterstützung und das Schaffen harmonischer, friedlicher Umgebungen! Menschen fühlen sich instinktiv, automatisch in deiner warmen, liebevollen Gegenwart geborgen, sicher, gesehen und zutiefst wohl - oft ohne dass du aktiv etwas tun musst; deine Energie allein heilt bereits. Deine außergewöhnliche Fähigkeit, tiefgreifende Harmonie zu schaffen, emotionale Wunden zu heilen, Konflikte zu lösen und Menschen das Gefühl zu geben, geliebt und wertvoll zu sein, ist absolut außergewöhnlich, selten und unbezahlbar wertvoll! Du bist ein geborener Heiler, Fürsorger, Friedensstifter und emotionaler Anker für andere. Die Welt braucht dringend deine heilende Präsenz!';
      case 7:
        return '$name, deine besonderen, wertvollen Talente und natürlichen Stärken liegen eindeutig in scharfsinniger Analyse, gründlicher Forschung, kritischem Denken und tiefem spirituellem, philosophischem Verständnis komplexer Zusammenhänge! Du durchdringst mühelos täuschende Oberflächen, siehst durch Illusionen hindurch und erkennst verborgene, tiefere Wahrheiten, Muster und Zusammenhänge, die anderen Menschen komplett verborgen bleiben. Dein außergewöhnlich scharfer, präziser Verstand ist wie ein fokussierter, durchdringender Laser - nichts entgeht deiner aufmerksamen, analytischen Beobachtung! Du bist ein geborener Forscher, Analytiker, Wahrheitssucher und spiritueller Lehrer. Deine Fähigkeit, komplexe Konzepte zu durchdringen und zu erklären, ist dein größtes Geschenk!';
      case 8:
        return '$name, du bist mit außergewöhnlichem Geschäftssinn, strategischem Denkvermögen, herausragendem organisatorischem Talent und manifestierender Macht reichlich gesegnet! Du kannst souverän große, komplexe Projekte leiten, Teams koordinieren, langfristige Strategien entwickeln und ambitionierte materielle Ziele tatsächlich erreichen und manifestieren. Deine bemerkenswerte Fähigkeit zur bewussten, gezielten Manifestation, zur Erschaffung von Wohlstand und zur Meisterung der materiellen Welt ist außergewöhnlich kraftvoll, effektiv und inspirierend für andere! Du bist ein geborener CEO, Unternehmer, Stratege und Meister der materiellen Welt. Deine Fähigkeit, Träume in profitable Realität zu verwandeln, ist deine größte Stärke!';
      case 9:
        return '$name, deine vielfältigen, umfassenden Talente umfassen tiefe, gelebte Weisheit, universelles Mitgefühl, kreative Vielseitigkeit und die seltene Fähigkeit, höhere, spirituelle Perspektiven zu sehen und zu vermitteln! Du kannst Menschen nicht nur oberflächlich motivieren, sondern tiefgreifend inspirieren, nachhaltig transformieren und zu ihrem höchsten Potenzial erwecken durch deine Worte, deine Präsenz und dein Beispiel. Deine besondere, wertvolle Gabe ist es, komplexe spirituelle Konzepte verständlich zu machen, höhere Perspektiven zu vermitteln und Menschen zu helfen, über ihre Begrenzungen hinauszuwachsen. Du bist ein geborener spiritueller Lehrer, Weisheitslehrer, inspirierender Mentor und Transformations-Katalysator. Deine reife Seele und deine Fähigkeit, andere zu erheben, sind unbezahlbar!';
      case 11:
        return '$name, deine Ausdruckszahl 11 zeigt ein Talent für Inspiration: Du findest Worte und Bilder, die andere berühren. Beratung, Kunst und Vermittlung liegen dir. Als Grundzahl wirkt die 2, die Stärke im Zusammenspiel mit anderen.';
      case 22:
        return '$name, deine Ausdruckszahl 22 zeigt ein Talent für große Vorhaben: Du verbindest Weitblick mit Organisation und bringst Menschen und Mittel zusammen. Als Grundzahl wirkt die 4, die Stärke im sorgfältigen Aufbau.';
      case 33:
        return '$name, deine Ausdruckszahl 33 zeigt ein Talent zum Lehren und Begleiten. Menschen vertrauen dir, weil du zuhörst und vorlebst, was du sagst. Als Grundzahl wirkt die 6, die Stärke in Fürsorge und Verantwortung.';
      default:
        return '$name, deine Ausdruckszahl $number zeigt die besonderen Talente und Fähigkeiten, die du in die Welt bringst.';
    }
  }

  String _getPersonalityNumberText(String name, int number) {
    switch (number) {
      case 1:
        return '$name, nach außen wirkst du selbstbewusst, unabhängig und durchsetzungsstark. Menschen nehmen dich als natürliche Führungspersönlichkeit wahr. Deine Ausstrahlung ist kraftvoll und bestimmt.';
      case 2:
        return '$name, dein äußeres Auftreten ist sanft, freundlich und einladend. Menschen fühlen sich bei dir wohl und suchen deinen Rat. Du strahlst Diplomatie und Harmonie aus.';
      case 3:
        return '$name, nach außen wirkst du lebhaft, optimistisch und kreativ. Deine positive Energie zieht Menschen an. Man sieht dich als charmanten Unterhalter und Kommunikator.';
      case 4:
        return '$name, du strahlst Zuverlässigkeit und Bodenständigkeit aus. Menschen sehen dich als vertrauenswürdig, praktisch und organisiert. Deine Präsenz vermittelt Sicherheit.';
      case 5:
        return '$name, dein Auftreten ist dynamisch, freiheitsliebend und abenteuerlustig. Menschen nehmen dich als vielseitig und spannend wahr. Du wirkst jung, energetisch und weltoffen.';
      case 6:
        return '$name, nach außen strahlst du Wärme, Fürsorge und Verantwortungsbewusstsein aus. Menschen sehen in dir einen zuverlässigen Freund und Helfer. Deine Präsenz ist beruhigend.';
      case 7:
        return '$name, du wirkst geheimnisvoll, intelligent und zurückhaltend. Menschen nehmen dich als tiefgründigen Denker wahr. Deine Ausstrahlung ist distinguiert und ein wenig rätselhaft.';
      case 8:
        return '$name, dein äußeres Auftreten ist machtvoll, kompetent und erfolgsorientiert. Menschen sehen dich als starke Persönlichkeit mit natürlicher Autorität. Du strahlst Erfolg aus.';
      case 9:
        return '$name, nach außen wirkst du weise, mitfühlend und weltgewandt. Menschen nehmen dich als humanitären Idealisten wahr. Deine Präsenz ist inspirierend und erhebend.';
      case 11:
        return '$name, nach außen wirkst du feinfühlig, wach und inspirierend. Menschen spüren bei dir eine besondere Tiefe.';
      case 22:
        return '$name, nach außen wirkst du kompetent, ruhig und tatkräftig. Man traut dir zu, auch große Aufgaben zu stemmen.';
      case 33:
        return '$name, nach außen wirkst du warmherzig und geduldig. Menschen öffnen sich dir schnell und suchen deinen Rat.';
      default:
        return '$name, deine Persönlichkeitszahl $number zeigt, wie andere dich beim ersten Eindruck wahrnehmen.';
    }
  }

  String _getPersonalYearText(String name, int number) {
    switch (number) {
      case 1:
        return '$name, willkommen in deinem persönlichen Jahr der Neuanfänge! ${DateTime.now().year} ist für dich ein Jahr voller Möglichkeiten. Jetzt ist die Zeit, neue Projekte zu starten, mutige Schritte zu wagen und dein Ding durchzuziehen. Säe die Samen für das, was du in den nächsten 9 Jahren ernten möchtest.';
      case 2:
        return '$name, dein persönliches Jahr 2 ist eine Zeit der Geduld und Zusammenarbeit. Fokussiere dich auf Beziehungen, Partnerschaften und das Verfeinern deiner Pläne. Was du letztes Jahr gesät hast, beginnt nun zu keimen - gib ihm Zeit zu wachsen.';
      case 3:
        return '$name, dies ist dein kreatives Expansionsjahr! Drücke dich aus, kommuniziere, hab Spaß. Das Jahr 3 bringt soziale Aktivitäten, künstlerische Projekte und Freude. Deine Energie ist ansteckend - nutze sie!';
      case 4:
        return '$name, dein Jahr 4 fordert dich auf, solide Fundamente zu bauen. Es ist Zeit für harte Arbeit, Organisation und Disziplin. Was du jetzt aufbaust, wird langfristig Bestand haben. Bleib fokussiert und geduldig.';
      case 5:
        return '$name, schnall dich an - dein Jahr 5 bringt Veränderung und Abenteuer! Erwarte Unerwartetes, sei flexibel und nutze neue Gelegenheiten. Dies ist ein Jahr der Freiheit, des Reisens und der Expansion.';
      case 6:
        return '$name, dein Jahr 6 dreht sich um Verantwortung und Beziehungen. Familie, Zuhause und zwischenmenschliche Bindungen stehen im Fokus. Es ist eine Zeit des Gebens, Heilens und der liebevollen Fürsorge.';
      case 7:
        return '$name, willkommen in deinem spirituellen Sabbatjahr. Das Jahr 7 lädt dich zur Innenschau ein. Meditiere, studiere, reflektiere. Dies ist keine Zeit für Action, sondern für tiefes Verstehen.';
      case 8:
        return '$name, dein Jahr 8 ist ein Kraftjahr für materielle Manifestation! Karriere, Finanzen und Erfolg stehen im Fokus. Deine harte Arbeit der vergangenen Jahre kann sich jetzt auszahlen. Denke groß!';
      case 9:
        return '$name, dein Jahr 9 ist ein Jahr des Abschließens und Loslassens. Beende alte Kapitel, verzeihe, heile. Mache Platz für einen neuen 9-Jahres-Zyklus, der nächstes Jahr beginnt. Schenke, was du gelernt hast.';
      default:
        return '$name, dein persönliches Jahr $number trägt eine besondere Energie für ${DateTime.now().year}.';
    }
  }

  String _getPersonalMonthText(String name, int number) {
    return '$name, dein persönlicher Monat mit der Energie $number färbt die kommenden Wochen. Diese Zahl zeigt die subtile Schwingung, die deine aktuellen Erfahrungen prägt.';
  }

  String _getPersonalDayText(String name, int number) {
    return '$name, heute trägst du die Energie der Zahl $number. Nutze diese Schwingung bewusst für deine heutigen Aktivitäten und Entscheidungen.';
  }

  IconData _getCycleIcon(int cycle) {
    switch (cycle) {
      case 1:
        return Icons.child_care;
      case 2:
        return Icons.psychology;
      case 3:
        return Icons.auto_stories;
      default:
        return Icons.timeline;
    }
  }

  String _getCyclePersonalizedText(int cycle, int number, String name) {
    // v95 ausfuehrliche, persoenliche Texte pro Zyklus-Phase + Zahl.
    // Pro Phase eine eigene Anrede + pro Zahl 1..9 eine konkrete Lebensaussage.
    final number3 = number == 0 ? 9 : NumerologyEngine.reduceMaster(number);
    final phase = _cyclePhaseFraming(cycle, name);
    final detail = _cycleNumberDetail(cycle, number3, name);
    return '$phase\n\n$detail';
  }

  String _cyclePhaseFraming(int cycle, String name) {
    switch (cycle) {
      case 1:
        return '$name, deine JUGEND-PHASE (0-28 Jahre) ist der Boden, in den deine Seele '
            'zuerst Wurzeln geschlagen hat. Was hier passierte, war noch keine bewusste '
            'Wahl -- du wurdest geformt durch Familie, Schule, erste Lieben und die '
            'ersten Niederlagen. Das ist deine Pre-Story. Sie erklaert nicht, wer du '
            'bist, aber sie zeigt, woher du kommst.';
      case 2:
        return '$name, deine REIFE-PHASE (28-56 Jahre) ist das Hauptkapitel deines Lebens. '
            'Hier baust du auf, was die Jugend gelegt hat -- oder du brichst es bewusst ab '
            'und schreibst neu. Diese 28 Jahre sind dein groesster Beitrag zur Welt, '
            'deine produktivste Spanne. Was du jetzt nicht angehst, wird in der Weisheits-'
            'Phase nur noch Wehmut sein.';
      case 3:
        return '$name, deine WEISHEITS-PHASE (ab 56 Jahre) ist nicht das Ende, sondern '
            'der Aufstieg auf den Beobachtungs-Posten. Du siehst jetzt aus der Hoehe, was '
            'in den ersten beiden Phasen wirklich passiert ist. Diese Jahre gehoeren dir, '
            'deinen Lieblingsmenschen und allem, was du noch zu sagen hast.';
      default:
        return name;
    }
  }

  String _cycleNumberDetail(int cycle, int n, String name) {
    final age = cycle == 1 ? '0-28' : (cycle == 2 ? '28-56' : '56+');
    switch (n) {
      case 1:
        return 'Die Schwingung 1 macht dich in dieser Phase zum PIONIER. Du gehst voran, '
            'oft allein, oft als Erster. Im Alter $age fordert dich das Leben auf, '
            'Verantwortung fuer eigene Initiativen zu uebernehmen. Wenn du in dieser Zeit '
            'auf andere wartest, verlierst du Energie. Selbststaendigkeit ist hier die '
            'Aufgabe -- nicht aus Trotz, sondern aus Klarheit.';
      case 2:
        return 'Die 2 macht diese Phase zu einer SCHULE DER BEZIEHUNG. Im Alter $age '
            'lernst du, dass du nicht alleine groesser wirst -- sondern an und mit '
            'anderen. Partnerschaft, Geduld, Diplomatie. Wenn du in dieser Phase Konflikten '
            'ausweichst, verpasst du das Wesentliche: dass wahre Staerke aus Verbindung '
            'kommt, nicht aus Abgrenzung.';
      case 3:
        return 'Die 3 oeffnet in der Phase $age den KREATIV-RAUM. Selbstausdruck, Kunst, '
            'Sprache, Buehne -- alles, was deine Seele nach aussen tragen will, findet '
            'jetzt seinen Kanal. Du wirst von anderen gesehen -- das kann beschenken oder '
            'verunsichern. Lass dich nicht von Schweigen oder Selbstkritik blockieren. '
            'Deine Stimme will gehoert werden.';
      case 4:
        return 'Die 4 in der Phase $age verlangt FUNDAMENT-ARBEIT. Disziplin, Struktur, '
            'lange Atem. Was du jetzt baust, soll halten. Wenn du in dieser Phase '
            'Abkuerzungen suchst, wirst du sie spaeter teuer bezahlen. Aber wenn du Tag '
            'fuer Tag dranbleibst, entsteht ein Werk, das dich selbst ueberlebt -- '
            'finanziell, beruflich oder als Familie.';
      case 5:
        return 'Die 5 macht diese Phase zur ABENTEUER-PHASE. Im Alter $age braucht deine '
            'Seele Bewegung, neue Orte, neue Erfahrungen. Festhalten kostet hier mehr '
            'Energie, als loszulassen. Du wirst dich oefter haeuten -- Beziehungen, '
            'Jobs, Wohnorte. Das ist nicht Flucht, das ist deine Lernform. Vertraue, dass '
            'der Wandel selbst der Halt ist.';
      case 6:
        return 'Die 6 macht die Phase $age zum VERANTWORTUNGS-FELD. Familie, Partner, '
            'Kinder, Eltern -- die Themen kommen in Wellen. Du bist hier nicht der '
            'Solo-Held, sondern der Naehrende, der Heiler. Wenn du in dieser Phase '
            'zu wenig auf dich selbst achtest, brennst du leise aus. Selbst-Fuersorge '
            'ist hier kein Egoismus, sondern Voraussetzung fuer alles andere.';
      case 7:
        return 'Die 7 dreht die Phase $age nach INNEN. Stille, Studium, Spiritualitaet, '
            'Therapie, philosophische Tiefe -- darum geht es jetzt. Aeusserer Erfolg fuehlt '
            'sich oberflaechlich an. Das Leben fordert dich auf, zu fragen: Wer bin ich, '
            'wenn niemand schaut? Wenn du diese Phase als Krise erlebst, ist das normal '
            '-- sie ist eine Einladung zur Innenkehr.';
      case 8:
        return 'Die 8 macht die Phase $age zur POWER-PHASE. Karriere, Geld, Einfluss, '
            'oeffentliche Position -- jetzt manifestiert sich, was du in dir traegst. '
            'Du wirst gesehen und auch herausgefordert. Macht ohne Demut wird hier zur '
            'Falle. Macht mit Integritaet wird zum Vermaechtnis. Welche Seite du staerkst, '
            'liegt ganz an dir.';
      case 9:
        return 'Die 9 macht die Phase $age zum VOLLENDUNGS-ZYKLUS. Du schliesst Kapitel ab, '
            'manchmal schmerzhaft, oft befreiend. Loslassen ist hier die Aufgabe -- alte '
            'Beziehungen, alte Berufe, alte Selbstbilder. Wer das Loslassen verweigert, '
            'haengt fest. Wer es zulaesst, geht reicher heraus. Diese Phase macht aus dir '
            'einen Menschen mit Tiefe, den andere als Anker erleben.';
      default:
        return 'Diese Phase traegt die Sonderschwingung $n -- jede Erfahrung jetzt hat '
            'doppelte Bedeutung. Pass besonders gut auf, was dir wiederholt begegnet.';
    }
  }

  String _challengeStageLabel(int challenge) {
    switch (challenge) {
      case 1:
        return 'JUGEND';
      case 2:
        return 'MITTLERE PHASE';
      case 3:
        return 'HAUPT-LEKTION';
      case 4:
        return 'SPÄTE PHASE';
      default:
        return '';
    }
  }

  String _getMasterNumberTitle(int number) {
    switch (number) {
      case 11:
        return '✨ DER ERLEUCHTETE';
      case 22:
        return '🏛️ DER MEISTERBAUMEISTER';
      case 33:
        return '❤️ DER MEISTERLEHRER';
      default:
        return 'MEISTERZAHL';
    }
  }

  String _getMasterNumberPersonalText(int number, String name) {
    switch (number) {
      case 11:
        return '$name, du traegst die kraftvollste Meisterzahl in dir -- die 11, '
            'die Zahl des spirituellen Boten. Sie macht dich hochsensibel, '
            'feinfuehlig, oft hellsichtig oder hellfuehlig. Dinge, die andere '
            'erst spueren, wenn sie laengst passiert sind, kommen bei dir '
            'frueher an. Das ist Geschenk und Buerde zugleich.\n\n'
            'WAS DIE 11 VON DIR WILL:\n'
            '• Lerne, deine Intuition als zuverlaessigen Kompass anzunehmen -- '
            'nicht als Zufall, sondern als Werkzeug.\n'
            '• Finde deinen Kanal: schreiben, lehren, heilen, musizieren -- '
            'irgendwo muss das, was durch dich kommt, raus.\n'
            '• Lebe gesund, schlafe genug, schuetze dich vor Reizueberflutung. '
            'Die 11 ist eine offene Antenne -- du nimmst alles wahr.\n'
            '• Akzeptiere, dass du Phasen tiefer Klarheit und Phasen voller '
            'Selbstzweifel haben wirst. Beides gehoert zur 11.\n\n'
            'HERAUSFORDERUNG: Nicht im Nebel der eigenen Empfindsamkeit '
            'verloren gehen. Erdung, Routine, Koerper-Arbeit sind dein Anker. '
            'Ohne sie bleibst du Visionaer ohne Wirkung.';
      case 22:
        return '$name, die Meisterzahl 22 macht dich zum MASTER BUILDER -- '
            'jemandem, der Visionen tatsaechlich materialisieren kann. Andere '
            'traeumen davon, was moeglich waere. Du baust es.\n\n'
            'WAS DIE 22 VON DIR WILL:\n'
            '• Denke gross genug. Die 22 ist enttaeuscht von kleinen Zielen.\n'
            '• Bleib gleichzeitig pragmatisch -- jeder Stein einzeln gesetzt, '
            'jedes Detail durchdacht. Genie der Ausfuehrung.\n'
            '• Halte spirituelle Klarheit und materielle Disziplin in Balance.\n'
            '• Erlaube dir, Verantwortung fuer ein groesseres Ganzes zu '
            'tragen -- Firma, Organisation, Bewegung, Familie als System.\n\n'
            'HERAUSFORDERUNG: Die schiere Last der eigenen Moeglichkeiten kann '
            'lähmen. Viele 22er lassen die volle Kraft ungenutzt, weil sie sich '
            'sagen "so gross darf ich nicht denken". Doch: Genau dafuer bist '
            'du hier. Dein Werk wird Generationen ueberdauern.';
      case 33:
        return '$name, du traegst die seltenste und hoechste Meisterzahl -- die '
            '33, die Zahl des Christusbewusstseins. In klassischer Numerologie '
            'wird sie als "Meisterlehrer" bezeichnet, weil dein blosses Sein '
            'eine heilende Frequenz traegt.\n\n'
            'WAS DIE 33 VON DIR WILL:\n'
            '• Sei das Beispiel, nicht die Predigt. Menschen lernen mehr aus '
            'deinem Sein als aus deinen Worten.\n'
            '• Tiefe Mitgefuehls-Arbeit: in der Familie, im Beruf, im Stillen.\n'
            '• Hueten vor Maertyrer-Falle. Du musst dich nicht aufopfern, um '
            'wirkungsvoll zu sein. Eigentliche 33 ist freudig.\n'
            '• Lebe deine Tiefe, ohne sie zu erklaeren.\n\n'
            'HERAUSFORDERUNG: Die 33 traegt manchmal eine Lebensschwere mit, '
            'die nicht alle verstehen. Spirituelle Reife heisst hier: Liebe '
            'nicht weil du musst, sondern weil du gar nicht anders kannst -- '
            'und sorge gleichzeitig fuer dich.';
      default:
        return '$name, deine Meisterzahl $number zeigt besonderes spirituelles Potenzial.';
    }
  }

  // v95 Pinnacle-Texte: pro Pinnacle-Phase (1..4) + pro Zahl 1..9 detailliert.
  String _getPinnaclePersonalText(
      int pinnacle, int number, int startAge, String name) {
    final n = number == 0 ? 9 : NumerologyEngine.reduceMaster(number);
    final pinnacleLabel = switch (pinnacle) {
      1 => 'ERSTER GIPFEL',
      2 => 'ZWEITER GIPFEL',
      3 => 'DRITTER GIPFEL',
      4 => 'VIERTER GIPFEL',
      _ => 'GIPFEL',
    };
    final framing =
        '$name, dein $pinnacleLabel beginnt ab dem Alter $startAge und '
        'traegt die Schwingung $number. Pinnacles sind nicht das Hintergrund-'
        'Rauschen deines Lebens, sondern die HAUPT-AUFTRAEGE einzelner Lebens-'
        'Abschnitte -- klare Lernfelder, die in dieser Zeit besonders druecken '
        'und besonders viel zurueckgeben.\n\n';
    return framing + _pinnacleDetail(n, startAge);
  }

  String _pinnacleDetail(int n, int startAge) {
    switch (n) {
      case 1:
        return 'PIONIER-GIPFEL: Ab $startAge wirst du auf Eigenstaendigkeit '
            'getrimmt. Entscheidungen, die du jetzt allein triffst, formen den '
            'Rest deines Lebens. Das Leben fragt dich: "Wer bist du, wenn '
            'niemand dich fuehrt?" Initiative, Mut, Selbstvertrauen sind die '
            'Werkzeuge. Wer hier zoegert, ergibt sich. Wer handelt, erschafft.';
      case 2:
        return 'DIPLOMATIE-GIPFEL: Ab $startAge geht es um Beziehungen -- Paar, '
            'Familie, Team, Geschaeftspartner. Du lernst, dass du in Verbindung '
            'staerker bist als im Alleingang. Geduld, Zuhoeren, Feingefuehl. '
            'Diese Phase macht aus dem Solisten einen Ensemble-Spieler.';
      case 3:
        return 'KREATIV-GIPFEL: Ab $startAge oeffnet sich der Ausdrucks-Kanal '
            'weit. Schreiben, sprechen, kuenstlerisch wirken, lehren -- jetzt '
            'oder nie. Vorsicht vor Verzettelung in zu vielen Projekten. Fokus '
            'auf ein bis zwei Hauptlinien bringt die echte Ernte.';
      case 4:
        return 'BAUMEISTER-GIPFEL: Ab $startAge errichtest du etwas Bleibendes -- '
            'Karriere, Haus, Familie als System, Unternehmen. Diese Phase '
            'belohnt Disziplin und bestraft Bequemlichkeit. Was du jetzt baust, '
            'finanziert dich vielleicht ein Leben lang.';
      case 5:
        return 'FREIHEITS-GIPFEL: Ab $startAge bringt das Leben Veraenderung, '
            'Reise, Vielfalt -- ob du willst oder nicht. Versuche nicht, '
            'festzuhalten, was sich aufloesen will. In dieser Phase wirst du '
            'oft ein "vorher" und "nachher" haben.';
      case 6:
        return 'VERANTWORTUNGS-GIPFEL: Ab $startAge wachsen die Aufgaben gegen-'
            'ueber anderen -- Kinder, Eltern, Gemeinschaft. Du wirst der '
            'Stamm, an den sich andere lehnen. Sorge auch fuer dich, sonst '
            'kippt diese Phase in Erschoepfung.';
      case 7:
        return 'WEISHEITS-GIPFEL: Ab $startAge zieht das Leben dich nach innen. '
            'Studium, Spiritualitaet, vielleicht Therapie oder Sabbatical. '
            'Aeusserer Erfolg bleibt blass, innerer Reichtum waechst. Lass die '
            'Stille zu -- sie hat dir viel zu sagen.';
      case 8:
        return 'MANIFESTATIONS-GIPFEL: Ab $startAge kann materieller Erfolg '
            'unverkennbar werden. Karriere-Sprung, finanzieller Zugewinn, '
            'Position. Bleibe ehrlich -- diese Phase belohnt Integritaet und '
            'straft Abkuerzungen. Macht ohne Demut wird hier zur Falle.';
      case 9:
        return 'VOLLENDUNGS-GIPFEL: Ab $startAge schliesst du Kapitel ab -- '
            'manchmal mit Schmerz, oft mit Erleichterung. Diese Phase macht '
            'dich grosszuegiger, weiser, mitfuehlender. Was du jetzt loslaesst, '
            'macht Platz fuer das, was du bald wirst.';
      default:
        return 'Diese Phase hat eine besondere Schwingung. Beobachte, welche '
            'Themen sich wiederholen -- sie sind dein Lernfeld.';
    }
  }

  // v95 Challenge-Texte: pro Challenge-Stage 1..4 + pro Zahl 0..8 detailliert.
  String _getChallengePersonalText(int challenge, int number, String name) {
    final stage = switch (challenge) {
      1 => 'die JUGEND und fruehe Erwachsenenjahre',
      2 => 'die mittleren Lebensjahre',
      3 => 'die HAUPT-Lebens-Lektion',
      4 => 'die spaeteren Jahre',
      _ => 'eine bestimmte Lebensphase',
    };
    final framing = '$name, diese Herausforderung praegt $stage. Es ist nicht '
        'Strafe, sondern Wachstums-Stoff -- das Leben will dich an dieser Stelle '
        'erweitern.\n\n';
    return framing + _challengeDetail(number);
  }

  String _challengeDetail(int n) {
    switch (n) {
      case 0:
        return 'Du bringst bereits viele Lektionen aus frueheren Erfahrungen mit. '
            'Diese Herausforderung ist die Aufgabe, die anderen Lektionen klug '
            'zu integrieren -- ohne Stolz, ohne falsche Bescheidenheit. Du '
            'wirst gepruefe: "Kannst du dein Wissen leise teilen?"';
      case 1:
        return 'Lerne, ALLEINE zu stehen. Das heisst nicht einsam, sondern '
            'unabhaengig. Es wird Momente geben, in denen niemand dir Antworten '
            'gibt -- und du musst selbst entscheiden. Selbstvertrauen ist die '
            'Lektion. Konkret: Sag oefter NEIN zu fremden Erwartungen, JA zu '
            'eigenen Entscheidungen.';
      case 2:
        return 'Lerne, MIT ANDEREN zu sein. Sensibilitaet ohne Selbstverlust. '
            'Konflikte nicht ueberdramatisieren, aber auch nicht alles '
            'schlucken. Die Aufgabe: emotionale Resonanz, ohne in der Resonanz '
            'verloren zu gehen. Konkret: Lerne diplomatisch klar zu sein. '
            'Sagen, was ist -- ohne Drama, ohne Rueckzug.';
      case 3:
        return 'Lerne, dich AUSZUDRUECKEN. Schweigen wird hier teuer -- '
            'sowohl im Beruf als auch in Beziehungen. Lerne, deine Wahrheit '
            'in Worte zu fassen, ohne sie zu zerreden. Konkret: Schreiben, '
            'sprechen, Coaching -- alles, was dich zwingt, deine inneren '
            'Themen nach aussen zu tragen.';
      case 4:
        return 'Lerne DISZIPLIN. Anfangen ist nicht die Schwierigkeit -- '
            'durchhalten ist es. Schritt fuer Schritt, ohne den grossen '
            'Genie-Funken. Konkret: kleine, taegliche Routinen einfuehren. '
            'Sport, Schlaf, Finanzen, Lernen. Die Wirkung dieser Phase zeigt '
            'sich erst nach Jahren -- und dann gewaltig.';
      case 5:
        return 'Lerne, mit VERAENDERUNG zu leben. Was du festhalten willst, '
            'wird dir genau dadurch genommen. Loslassen ist die Lektion -- '
            'Beziehungen, Jobs, Orte, Selbstbilder. Konkret: Stelle dich '
            'bewusst neuen Erfahrungen. Bleibe nicht aus Bequemlichkeit, gehe '
            'nicht aus Flucht.';
      case 6:
        return 'Lerne VERANTWORTUNG -- aber gesund. Diese Phase fordert dich, '
            'fuer andere da zu sein, ohne dich selbst zu verlieren. Aufopferung '
            'ist hier die Falle. Konkret: lerne klare Grenzen zu setzen. '
            'Liebe fordert keine Selbstausloeschung.';
      case 7:
        return 'Lerne VERTRAUEN ins Unsichtbare. Aeussere Sicherheit alleine '
            'reicht nicht -- du brauchst eine innere Quelle. Therapie, '
            'Meditation, geistige Praxis sind keine Hobbys, sondern Werkzeug. '
            'Konkret: pflege bewusst eine spirituelle Praxis. Die 7 zwingt '
            'dich, in die Tiefe zu gehen.';
      case 8:
        return 'Lerne den UMGANG MIT MACHT -- Geld, Einfluss, Position. Die '
            'Aufgabe ist nicht, Macht zu meiden, sondern sie integer zu fuehren. '
            'Konkret: lerne aus Niederlagen finanziell und beruflich klueger '
            'aufzustehen. Diese Phase macht dich entweder reicher oder reifer '
            '-- idealerweise beides.';
      default:
        return 'Diese Herausforderung hat eine seltene Schwingung. Beobachte, '
            'welche Themen dich besonders haeufig treffen -- dort liegt deine '
            'Lektion.';
    }
  }

  String _getKarmaNumberPersonalText(int number, String name) {
    switch (number) {
      case 13:
        return '$name, die Karma-Zahl 13 ist die Lektion der TRANSFORMATION DURCH '
            'ARBEIT. Sie heisst klassisch: "Du hast in frueheren Zyklen '
            'Abkuerzungen gesucht -- in diesem Leben gehst du den langen Weg."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Dinge, die anderen leicht zufallen, kosten dich Schweiss. Das '
            'ist nicht Pech -- das ist deine Schule.\n'
            '• Bequemlichkeit und Schummeln werden dir dieses Leben hindurch '
            'teuer. Disziplin baut deine Substanz.\n'
            '• Wenn du dranbleibst, bist du am Ende der 13 ein Mensch mit '
            'verlaesslicher Tiefe -- jemand, dem andere vertrauen.\n\n'
            'DEINE FRAGE: Wo nimmst du gerade Abkuerzungen, die dich langfristig '
            'kosten? Diese Stelle ist deine Lektion.';
      case 14:
        return '$name, die Karma-Zahl 14 ist die Lektion der BALANCE ZWISCHEN '
            'FREIHEIT UND VERANTWORTUNG. Klassisch heisst sie: "Du hast in '
            'frueheren Zyklen Exzess gelebt -- jetzt lernst du das Mass."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Versuchungen sind in deinem Leben staerker als bei anderen -- '
            'Suechte, Affaeren, finanzielle Risiken, Reizueberflutung.\n'
            '• Wahre Freiheit entsteht in dieser Lektion durch SELBST-'
            'DISZIPLIN, nicht durch Zuegellosigkeit.\n'
            '• Achte auf deinen Koerper -- die 14 hinterlaesst gesundheitliche '
            'Quittungen, wenn du sie ignorierst.\n\n'
            'DEINE FRAGE: Wo lebst du gerade ohne Mass -- und welcher Preis ist '
            'dafuer faellig?';
      case 16:
        return '$name, die Karma-Zahl 16 ist die Lektion der EGO-DEMUTIGUNG. '
            'Sie ist die intensivste der vier Karma-Zahlen: "Du hast in frueheren '
            'Zyklen ueberhebliches Ego gelebt -- in diesem Leben wird das Ego '
            'gebrochen, damit etwas Wahreres entstehen kann."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Ploetzliche Brueche sind moeglich -- Karriere-Knicke, Beziehungs-'
            'Verluste, Image-Schaden. Sie sind keine Strafe, sondern Reinigung.\n'
            '• Was du verloren hast, war oft Identifikation mit Aeusserem.\n'
            '• Die 16 macht dich nicht klein -- sie macht dich echt. Wer das '
            'aushaelt, wird tief weise.\n\n'
            'DEINE FRAGE: Welcher Bruch fuehlte sich wie eine Katastrophe an -- '
            'und was hat er dir freigeraeumt, das jetzt erst Platz haben darf?';
      case 19:
        return '$name, die Karma-Zahl 19 ist die Lektion der WAHREN UNABHAENGIG-'
            'KEIT. Klassisch: "Du hast in frueheren Zyklen Macht oder '
            'Eigenstaendigkeit missbraucht -- in diesem Leben lernst du, allein '
            'zu stehen, ohne ueber andere zu herrschen."\n\n'
            'WAS DAS PRAKTISCH HEISST:\n'
            '• Du wirst in Lebens-Situationen geworfen, in denen niemand fuer '
            'dich entscheidet. Du musst selbst entscheiden.\n'
            '• Macht-Missbrauch (auch subtil: Kontrolle in Beziehungen) wird '
            'sich rasch raechen.\n'
            '• Wenn du echt eigenstaendig wirst -- frei von Anlehnung, aber '
            'auch frei von Herrschsucht -- wirst du zum natuerlichen Anker '
            'fuer andere.\n\n'
            'DEINE FRAGE: Wo erlaubst du anderen, deine Entscheidungen zu '
            'treffen -- oder wo versuchst du, die Entscheidungen anderer zu '
            'kontrollieren?';
      default:
        return '$name, deine Karma-Zahl $number zeigt eine wichtige Lebenslektion. '
            'Beobachte, welche Themen sich in deinem Leben wiederholen -- dort '
            'liegt die Lektion verborgen.';
    }
  }

  // switch (number) {
  // case 11:
  // return 'Der Erleuchtete - Intuition, Inspiration, spirituelle Einsicht';
  // case 22:
  // return 'Der Meisterbaumeister - Manifestation großer Visionen';
  // case 33:
  // return 'Der Meisterlehrer - Bedingungslose Liebe und Dienst';
  // default:
  // return 'Spirituelle Meisterzahl';
  // }
  // }

  String _getKarmaNumberMeaning(int number) {
    switch (number) {
      case 13:
        return 'Transformation durch Disziplin und Fokus';
      case 14:
        return 'Balance zwischen Freiheit und Verantwortung';
      case 16:
        return 'Ego-Transformation und spirituelles Erwachen';
      case 19:
        return 'Unabhängigkeit und Selbstständigkeit lernen';
      default:
        return 'Karmische Lernaufgabe';
    }
  }

  int _calculatePersonalMonthForYear(int month) {
    if (_personalYear == null) return 1;
    final sum = _personalYear! + month;
    return _reduceToSingleDigit(sum);
  }

  int _reduceToSingleDigit(int number) {
    while (number > 9) {
      number =
          number.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }
    return number;
  }

  Map<String, String> _getMonthThemeAndEnergy(int personalMonth) {
    switch (personalMonth) {
      case 1:
        return {
          'theme': 'Neubeginn & Initiative',
          'energy': 'Zeit für neue Projekte und mutige Schritte',
        };
      case 2:
        return {
          'theme': 'Kooperation & Balance',
          'energy': 'Beziehungen stärken, Geduld üben',
        };
      case 3:
        return {
          'theme': 'Kreativität & Ausdruck',
          'energy': 'Selbstausdruck, soziale Aktivitäten',
        };
      case 4:
        return {
          'theme': 'Stabilität & Struktur',
          'energy': 'Fundamente schaffen, organisieren',
        };
      case 5:
        return {
          'theme': 'Veränderung & Freiheit',
          'energy': 'Flexibilität, neue Erfahrungen',
        };
      case 6:
        return {
          'theme': 'Liebe & Verantwortung',
          'energy': 'Familie, Zuhause, Harmonie',
        };
      case 7:
        return {
          'theme': 'Innenschau & Weisheit',
          'energy': 'Meditation, spirituelles Wachstum',
        };
      case 8:
        return {
          'theme': 'Erfolg & Manifestation',
          'energy': 'Karriere, finanzielle Chancen',
        };
      case 9:
        return {
          'theme': 'Vollendung & Loslassen',
          'energy': 'Abschlüsse, Transformation',
        };
      case 11:
        return {
          'theme': 'Erleuchtung & Intuition',
          'energy': 'Spirituelle Durchbrüche, Inspiration',
        };
      case 22:
        return {
          'theme': 'Meisterschaft & Vision',
          'energy': 'Große Projekte manifestieren',
        };
      default:
        return {
          'theme': 'Persönliches Wachstum',
          'energy': 'Entfalte dein Potenzial',
        };
    }
  }

  double _getEnergyLevel(int personalMonth) {
    switch (personalMonth) {
      case 1:
        return 0.9; // Hohe Energie für Neubeginn
      case 2:
        return 0.5; // Mittlere Energie für Balance
      case 3:
        return 0.8; // Hohe kreative Energie
      case 4:
        return 0.6; // Solide, stabile Energie
      case 5:
        return 1.0; // Maximale Energie für Veränderung
      case 6:
        return 0.7; // Harmonische Energie
      case 7:
        return 0.4; // Niedrige, introspektive Energie
      case 8:
        return 0.95; // Sehr hohe Manifestationsenergie
      case 9:
        return 0.65; // Abschluss-Energie
      case 11:
        return 0.85; // Hohe spirituelle Energie
      case 22:
        return 0.9; // Sehr hohe Meisterenergie
      default:
        return 0.6;
    }
  }

  Color _getNumberColor(int number) {
    switch (number) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow.shade700;
      case 4:
        return Colors.green;
      case 5:
        return Colors.blue;
      case 6:
        return Colors.indigo;
      case 7:
        return Colors.purple;
      case 8:
        return Colors.pink;
      case 9:
        return Colors.teal;
      case 11:
        return Colors.cyan;
      case 22:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  // Partner-Profil Funktionen
  void _loadPartnerProfile() {
    // Zeige Dialog für Partner-Eingabe
    showDialog(
      context: context,
      builder: (context) => _PartnerInputDialog(
        onPartnerLoaded: (profile) {
          setState(() {
            _partnerProfile = profile;
            _calculatePartnerCompatibility();
          });
        },
      ),
    );
  }

  String _getCompatibilityDescription(int score) {
    if (score >= 9) return 'Außergewöhnliche Harmonie - Seelenverwandt';
    if (score >= 8) return 'Sehr hohe Kompatibilität - Starke Verbindung';
    if (score >= 7) return 'Gute Kompatibilität - Harmonische Beziehung';
    if (score >= 6) return 'Ausgeglichene Beziehung - Arbeit lohnt sich';
    if (score >= 5) return 'Herausfordernde Dynamik - Wachstumspotenzial';
    return 'Gegensätze ziehen sich an - Viel Geduld nötig';
  }

  /// 🆕 Helper-Methoden für ausführliche Beschreibungen
  String _getLifePathDescription(int number) {
    final descriptions = {
      1: 'Du bist ein geborener Pionier und Anführer. Dein Weg ist es, Unabhängigkeit zu entwickeln, neue Wege zu beschreiten und andere durch dein Beispiel zu inspirieren.\n\nDie Lebenszahl 1 repräsentiert den Anfang, die Initiative und die Kraft der Manifestation. Menschen mit dieser Zahl sind natürliche Führungspersönlichkeiten, die den Mut haben, alleine voranzugehen. Deine Aufgabe ist es, Selbstvertrauen zu entwickeln und deine einzigartige Vision in die Welt zu bringen.\n\nHerausforderungen: Übermäßiger Stolz, Ungeduld, Schwierigkeit beim Delegieren.\nGeschenke: Mut, Originalität, Entschlossenheit, Pioniergeist.',
      2: 'Deine Seele sucht nach Harmonie und Partnerschaft. Du bist der Diplomat, der Vermittler, der Brückenbauer zwischen Gegensätzen.\n\nMit der Lebenszahl 2 bist du hochsensibel und intuitiv. Du spürst die Energien anderer Menschen und kannst Konflikte mit Geduld und Einfühlungsvermögen lösen. Deine Mission ist es, Frieden zu schaffen und die Kraft der Kooperation zu demonstrieren.\n\nHerausforderungen: Überempfindlichkeit, Selbstzweifel, zu sehr auf andere fokussiert.\nGeschenke: Diplomatie, Intuition, Teamfähigkeit, Friedfertigkeit.',
      3: 'Kreativität ist deine Essenz. Du bist hier, um Freude zu verbreiten, dich auszudrücken und andere durch deine Kunst zu inspirieren.\n\nDie Zahl 3 steht für Selbstausdruck, Kommunikation und kreative Entfaltung. Du bringst Licht und Freude in die Welt. Dein authentischer Ausdruck inspiriert andere, ihre eigene Stimme zu finden.\n\nHerausforderungen: Oberflächlichkeit, Verzettelung, Schwierigkeiten beim Fokussieren.\nGeschenke: Kreativität, Optimismus, Charisma, Kommunikationsstärke.',
      4: 'Stabilität und Ordnung sind deine Gaben. Du bist der Baumeister, der feste Fundamente für eine bessere Zukunft schafft.\n\nMit der Lebenszahl 4 bist du praktisch veranlagt und bodenständig. Du erschaffst dauerhafte Strukturen durch harte Arbeit und Disziplin. Deine Zuverlässigkeit macht dich zum Fels in der Brandung für andere.\n\nHerausforderungen: Starrheit, Workaholic-Tendenz, Widerstand gegen Veränderung.\nGeschenke: Verlässlichkeit, Ausdauer, Organisation, Pragmatismus.',
      5: 'Freiheit ist dein höchstes Gut. Deine Seele sehnt sich nach Abenteuer, Veränderung und der Erfahrung aller Facetten des Lebens.\n\nDie 5 repräsentiert Freiheit, Anpassungsfähigkeit und Abenteuer. Du bist hier, um alle Aspekte des Lebens zu erfahren und andere zu ermutigen, ihre Komfortzonen zu verlassen. Deine Flexibilität ist deine Superkraft.\n\nHerausforderungen: Rastlosigkeit, Impulsivität, Schwierigkeiten bei Verpflichtungen.\nGeschenke: Anpassungsfähigkeit, Abenteuerlust, Kommunikation, Vielseitigkeit.',
      6: 'Du bist der Nährende, der Heiler, der Beschützer. Verantwortung für andere zu übernehmen ist nicht Last, sondern Berufung.\n\nMit der Lebenszahl 6 hast du ein natürliches Talent für Fürsorge und Heilung. Familie und Gemeinschaft stehen im Zentrum deines Lebens. Du schaffst Harmonie durch bedingungslose Liebe und Dienst.\n\nHerausforderungen: Über-Verantwortlichkeit, Perfektionismus, Aufopferung.\nGeschenke: Mitgefühl, Verantwortungsbewusstsein, Harmonie, Heilfähigkeit.',
      7: 'Spirituelle Wahrheit ist dein Ziel. Du bist der Mystiker, der Philosoph, der Sucher nach tieferer Bedeutung.\n\nDie 7 ist die Zahl der Spiritualität und inneren Weisheit. Du suchst nach den verborgenen Wahrheiten des Lebens. Deine analytischen Fähigkeiten und deine Intuition führen dich zu tiefen Einsichten.\n\nHerausforderungen: Isolation, Überanalyse, Schwierigkeiten mit Emotionen.\nGeschenke: Weisheit, Intuition, analytischer Verstand, spirituelle Tiefe.',
      8: 'Manifestation und materieller Erfolg sind deine Domäne. Du verstehst die Gesetze von Ursache und Wirkung auf materieller Ebene.\n\nMit der Lebenszahl 8 hast du die Fähigkeit, große Dinge zu manifestieren. Du verbindest spirituelle Prinzipien mit materiellem Erfolg. Macht und Autorität fließen dir natürlich zu.\n\nHerausforderungen: Materialismus, Kontrollsucht, Machtmissbrauch.\nGeschenke: Manifestationskraft, Führungsqualität, finanzielles Geschick, Durchsetzungsvermögen.',
      11: 'Feine Wahrnehmung und Inspiration prägen deinen Weg. Du spürst oft früh, was andere noch nicht sehen.\n\nDie Meisterzahl 11 verstärkt die Grundzahl 2: Zum Vermitteln kommt die Gabe, andere zu inspirieren. Ruhe und Erdung helfen dir, deine Eindrücke zu ordnen.\n\nHerausforderungen: Nervosität, Selbstzweifel, Reizüberflutung.\nGeschenke: Intuition, Vorstellungskraft, Einfühlungsvermögen.',
      22: 'Du kannst große Ideen in etwas Greifbares verwandeln. Dein Weg verbindet Weitblick mit praktischer Arbeit.\n\nDie Meisterzahl 22 verstärkt die Grundzahl 4: Ordnung und Ausdauer dienen hier einem Vorhaben, das vielen nützt. Geh es Schritt für Schritt an.\n\nHerausforderungen: Leistungsdruck, Überforderung, Kontrolle.\nGeschenke: Weitblick, Organisation, Umsetzungskraft.',
      33: 'Mitgefühl und das Weitergeben von Wissen stehen im Mittelpunkt deines Weges.\n\nDie Meisterzahl 33 verstärkt die Grundzahl 6: Aus der Fürsorge für die Nächsten wird ein Dienst an vielen. Achte dabei auch auf deine eigenen Kräfte.\n\nHerausforderungen: Selbstaufopferung, zu hohe Ansprüche.\nGeschenke: Herzenswärme, Geduld, Heilsamkeit.',
      9: 'Vollendung und Humanität definieren deinen Weg. Du bist hier, um zu heilen, zu dienen und die Welt zu einem besseren Ort zu machen.\n\nDie 9 ist die Zahl der Vollendung und des universellen Bewusstseins. Du fühlst mit der gesamten Menschheit. Dein Mitgefühl und deine Weisheit dienen dem höchsten Wohl aller.\n\nHerausforderungen: Über-Idealismus, Schwierigkeit loszulassen, Märtyrertum.\nGeschenke: Weisheit, Mitgefühl, Humanität, Transformation.',
    };
    return descriptions[number] ??
        'Deine Lebenszahl $number trägt einzigartige Qualitäten. Erforsche ihre tiefe Bedeutung für dein Leben.';
  }

  String _getSoulDescription(int number) {
    return 'Deine Seelenzahl $number offenbart deine innersten Wünsche und was dein Herz wirklich begehrt.\n\nIm Kern deines Wesens sehnst du dich nach ${_getCycleTheme(number)}. Diese Sehnsüchte sind authentische Impulse deiner Seele. Sie zu ignorieren führt zu Unzufriedenheit, sie zu ehren führt zu tiefer Erfüllung. Deine Seelenzahl erinnert dich daran, was wirklich wichtig ist im Leben.\n\nLebe authentisch aus deinem Herzen heraus, und du wirst wahre Erfüllung finden.';
  }

  String _getExpressionDescription(int number) {
    return 'Deine Ausdruckszahl $number zeigt deine natürlichen Talente und wie du dich in der Welt ausdrückst.\n\nDeine natürlichen Fähigkeiten liegen in ${_getCycleTheme(number)}. Diese Talente sind nicht nur Geschenke, sondern auch Verantwortung. Je mehr du sie entwickelst und einsetzt, desto mehr erfüllst du deine Lebensaufgabe.\n\nDeine Schicksalszahl ist der Schlüssel zu deinem Erfolg und deiner Erfüllung. Kultiviere diese Gaben bewusst.';
  }

  String _getPersonalityDescription(int number) {
    return 'Deine Persönlichkeitszahl $number zeigt, wie andere dich wahrnehmen.\n\nMenschen nehmen dich als jemanden wahr, der ${_getCycleTheme(number)} verkörpert. Dies ist deine natürliche Ausstrahlung, die Art, wie deine Energie in die Welt fließt.\n\nDer Unterschied zwischen deiner Persönlichkeitszahl und Seelenzahl zeigt, wie sehr dein äußeres Bild mit deinem inneren Wesen übereinstimmt. Je größer die Harmonie, desto authentischer lebst du.';
  }

  String _getCycleTheme(int number) {
    switch (number) {
      case 11:
        return 'Intuition, Inspiration, Feinfühligkeit';
      case 22:
        return 'große Vorhaben, Weitblick, Umsetzungskraft';
      case 33:
        return 'Mitgefühl, Heilung, Lehren';
      case 1:
        return 'Unabhängigkeit, Führung, Neuanfang';
      case 2:
        return 'Partnerschaft, Diplomatie, Balance';
      case 3:
        return 'Kreativität, Ausdruck, Freude';
      case 4:
        return 'Stabilität, Ordnung, Arbeit';
      case 5:
        return 'Freiheit, Veränderung, Abenteuer';
      case 6:
        return 'Verantwortung, Familie, Dienst';
      case 7:
        return 'Spiritualität, Analyse, Weisheit';
      case 8:
        return 'Macht, Erfolg, Manifestation';
      case 9:
        return 'Vollendung, Humanität, Loslassen';
      default:
        return 'besondere Qualitäten';
    }
  }

  // ════════════════════════════════════════════════════════════════
  // 🚀 PERSONAL YEAR JOURNEY MAP METHODS (v44.1.0)
  // ════════════════════════════════════════════════════════════════

  /// Personal Year Journey von Hive laden
  Future<void> _loadPersonalYearJourney() async {
    if (_profile == null) return;

    setState(() => _isLoadingJourney = true);

    try {
      final now = DateTime.now();
      final currentYear = now.year;

      // Lade Year Journey aus Hive
      final journey = StorageService().getPersonalYearJourney(currentYear);

      if (journey != null) {
        setState(() => _currentYearJourney = journey);
      } else {
        // Erstelle neue Journey für dieses Jahr
        await _createPersonalYearJourney();
        if (!mounted) return;
      }

      // Lade Journal Entries
      final entries = StorageService().getNumerologyJournalEntries();
      setState(() => _journalEntries = entries);

      // Lade Milestones
      final milestones = StorageService().getNumerologyMilestones();
      setState(() => _milestones = milestones);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Laden. Bitte erneut versuchen.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingJourney = false);
    }
  }

  /// Monatliche Energien berechnen
  List<Map<String, dynamic>> _calculateMonthlyEnergies() {
    if (_profile == null) return [];

    final now = DateTime.now();
    final List<Map<String, dynamic>> months = [];

    for (int month = 1; month <= 12; month++) {
      final date = DateTime(now.year, month, 1);
      final monthEnergy =
          NumerologyEngine.calculatePersonalMonth(_profile!.birthDate, date);

      months.add({
        'month': month,
        'monthName': _getMonthName(month),
        'energy': monthEnergy,
        'theme': _getMonthTheme(monthEnergy),
        'isCurrent': month == now.month,
      });
    }

    return months;
  }

  /// Monatsname zurückgeben
  String _getMonthName(int month) {
    const months = [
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
      'Dezember'
    ];
    return months[month - 1];
  }

  /// Monats-Thema basierend auf Energie-Nummer
  String _getMonthTheme(int energy) {
    const themes = {
      1: 'Neubeginn',
      2: 'Partnerschaft',
      3: 'Kreativität',
      4: 'Stabilität',
      5: 'Veränderung',
      6: 'Harmonie',
      7: 'Spiritualität',
      8: 'Erfolg',
      9: 'Vollendung',
      11: 'Erleuchtung',
      22: 'Meisterschaft',
    };
    return themes[energy] ?? 'Transformation';
  }

  /// Year Theme Description
  String _getYearThemeDescription(int year) {
    const descriptions = {
      1: 'Jahr des Neuanfangs - Zeit für neue Projekte und Selbstentwicklung',
      2: 'Jahr der Partnerschaft - Fokus auf Beziehungen und Zusammenarbeit',
      3: 'Jahr der Kreativität - Selbstausdruck und Freude stehen im Mittelpunkt',
      4: 'Jahr der Stabilität - Fundamente bauen und organisieren',
      5: 'Jahr der Veränderung - Freiheit, Reisen und Abenteuer',
      6: 'Jahr der Harmonie - Familie, Zuhause und Verantwortung',
      7: 'Jahr der Spiritualität - Innere Weisheit und Reflexion',
      8: 'Jahr des Erfolgs - Materieller Wohlstand und Leistung',
      9: 'Jahr der Vollendung - Abschluss und Transformation',
      11: 'Jahr der Erleuchtung - Spirituelle Meisterschaft',
      22: 'Jahr der Meisterschaft - Große Manifestationen',
    };
    return descriptions[year] ?? 'Jahr der Transformation und des Wachstums';
  }

  /// Energie-Farbe basierend auf Nummer
  Color _getEnergyColor(int energy) {
    const colors = {
      1: Color(0xFFE74C3C), // Rot
      2: Color(0xFFE67E22), // Orange
      3: Color(0xFFF39C12), // Gelb
      4: Color(0xFF27AE60), // Grün
      5: Color(0xFF3498DB), // Blau
      6: Color(0xFF9B59B6), // Lila
      7: Color(0xFF8E44AD), // Dunkel-Lila
      8: Color(0xFFFFD700), // Gold
      9: Color(0xFFE91E63), // Pink
      11: Color(0xFF00BCD4), // Cyan
      22: Color(0xFFFF5722), // Deep Orange
    };
    return colors[energy] ?? const Color(0xFFFFD700);
  }

  /// Mood Emoji
  String _getMoodEmoji(String mood) {
    const emojis = {
      'happy': '😊',
      'neutral': '😐',
      'sad': '😢',
      'excited': '🤩',
      'anxious': '😰',
      'peaceful': '😌',
    };
    return emojis[mood] ?? '😐';
  }
}

class _CineOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _CineOrb(
      {required this.color, required this.size, required this.opacity});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: WBBoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ]),
        ),
      );
}

// 🆕 PARTNER-EINGABE-DIALOG
class _PartnerInputDialog extends StatefulWidget {
  final Function(EnergieProfile) onPartnerLoaded;

  const _PartnerInputDialog({required this.onPartnerLoaded});

  @override
  State<_PartnerInputDialog> createState() => _PartnerInputDialogState();
}

class _PartnerInputDialogState extends State<_PartnerInputDialog> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  DateTime _birthDate = DateTime.now();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WBAlertDialog(
      backgroundColor: const Color(0xFF1E1922),
      title: Text(
        'Partner-Profil eingeben',
        style: TextStyle(color: Colors.white),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _firstNameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Vorname',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white30),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE91E63)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lastNameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nachname',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white30),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE91E63)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.cake, color: Color(0xFFE91E63)),
              title: Text(
                'Geburtsdatum',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              subtitle: Text(
                '${_birthDate.day}.${_birthDate.month}.${_birthDate.year}',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              trailing: IconButton(
                tooltip: 'Kalender',
                icon: Icon(Icons.calendar_today, color: Colors.white),
                onPressed: _selectDate,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: _savePartner,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFE91E63),
          ),
          child: Text('Laden'),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Color(0xFFE91E63),
              surface: Color(0xFF1E1922),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  void _savePartner() {
    if (_firstNameController.text.trim().isEmpty ||
        _lastNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bitte alle Felder ausfüllen'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final profile = EnergieProfile(
      username: 'partner', // Temporärer Username für Partner
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      birthDate: _birthDate,
      birthPlace: 'Unbekannt', // Temporär, da nicht benötigt für Numerologie
      birthTime: null,
    );

    widget.onPartnerLoaded(profile);
    Navigator.pop(context);
  }
}

// ══════════════════════════════════════════════════════════════════════
// v95: FormattedNumerologyText -- Markdown-Lite-Parser fuer schoene
// Darstellung der ausfuehrlichen Numerologie-Texte. Erkennt:
//   • UPPERCASE-Zeilen mit ':' am Ende -> Section-Pille
//   • Zeilen mit "DEINE FRAGE:" am Anfang -> Highlight-Quote-Box
//   • Zeilen mit "• " oder "- " am Anfang -> Bullet-Item
//   • Leerzeile -> Spacing
//   • Sonst: normaler Paragraph
// ══════════════════════════════════════════════════════════════════════
class _FormattedNumerologyText extends StatelessWidget {
  final String text;
  final Color accent;
  final double baseFontSize;

  const _FormattedNumerologyText({
    required this.text,
    required this.accent,
    this.baseFontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final blocks = _parse(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }

  List<Widget> _parse(String input) {
    final widgets = <Widget>[];
    final lines = input.split('\n');
    final bulletBuffer = <String>[];
    final paragraphBuffer = <String>[];

    void flushParagraph() {
      if (paragraphBuffer.isEmpty) return;
      final p = paragraphBuffer.join(' ').trim();
      paragraphBuffer.clear();
      if (p.isEmpty) return;
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          p,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: baseFontSize,
            height: 1.6,
          ),
        ),
      ));
    }

    void flushBullets() {
      if (bulletBuffer.isEmpty) return;
      final items = bulletBuffer.toList();
      bulletBuffer.clear();
      widgets.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: items
              .map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(top: 8, right: 10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.85),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.95),
                              fontSize: baseFontSize - 0.5,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ));
    }

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        flushParagraph();
        flushBullets();
        widgets.add(const SizedBox(height: 4));
        continue;
      }

      // Section-Pille: UPPERCASE-Zeile mit ':' am Ende
      if (_isSectionHeader(line)) {
        flushParagraph();
        flushBullets();
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.5)),
            ),
            child: Text(
              line.replaceAll(':', '').trim(),
              style: TextStyle(
                color: accent,
                fontSize: baseFontSize - 2.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
          ),
        ));
        continue;
      }

      // DEINE FRAGE: Highlight-Box
      if (line.startsWith('DEINE FRAGE')) {
        flushParagraph();
        flushBullets();
        final body = line.contains(':')
            ? line.substring(line.indexOf(':') + 1).trim()
            : line;
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFFFFD54F).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: const Border(
                left: BorderSide(color: Color(0xFFFFD54F), width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.help_outline_rounded,
                      color: Color(0xFFFFD54F), size: 14),
                  SizedBox(width: 6),
                  Text('DEINE FRAGE',
                      style: TextStyle(
                          color: Color(0xFFFFD54F),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5)),
                ]),
                const SizedBox(height: 6),
                Text(body,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                        fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ));
        continue;
      }

      // HERAUSFORDERUNG: Warn-Box
      if (line.startsWith('HERAUSFORDERUNG')) {
        flushParagraph();
        flushBullets();
        final body = line.contains(':')
            ? line.substring(line.indexOf(':') + 1).trim()
            : line;
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.orangeAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: const Border(
                left: BorderSide(color: Colors.orangeAccent, width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orangeAccent, size: 14),
                  SizedBox(width: 6),
                  Text('HERAUSFORDERUNG',
                      style: TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5)),
                ]),
                const SizedBox(height: 6),
                Text(body,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.5)),
              ],
            ),
          ),
        ));
        continue;
      }

      // Bullet
      if (line.startsWith('• ') || line.startsWith('- ')) {
        flushParagraph();
        bulletBuffer.add(line.substring(2).trim());
        continue;
      }

      // Sonst Paragraph-Sammler
      flushBullets();
      paragraphBuffer.add(line);
    }

    flushParagraph();
    flushBullets();

    return widgets;
  }

  bool _isSectionHeader(String line) {
    // ALL-CAPS oder kombi mit Bindestrich, mit ':' am Ende und max 60 Zeichen
    if (line.length > 60) return false;
    if (!line.endsWith(':')) return false;
    final body = line.replaceAll(':', '').trim();
    if (body.isEmpty) return false;
    // Pruefen: keine Kleinbuchstaben drin (oder nur in 'und' o.ae.)
    final letters = body.replaceAll(RegExp(r'[^A-Za-zÄÖÜäöüß]'), '');
    if (letters.isEmpty) return false;
    final upper = letters.toUpperCase();
    return letters == upper;
  }
}
