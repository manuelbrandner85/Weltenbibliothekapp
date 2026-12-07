import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../models/energie_profile.dart';
import '../../../services/storage_service.dart';
import '../../../services/spirit_calculations/gematria_engine.dart';
import '../../../services/spirit_calculations/letter_normalizer.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/profile_required_widget.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/cloudflare_api_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';

part 'gematria_calculator_screen/widgets_1.dart';
part 'gematria_calculator_screen/widgets_2.dart';
part 'gematria_calculator_screen/widgets_3.dart';

/// 🔢 GEMATRIA LEBENS-READING
/// Vollständige Lebensanalyse basierend auf der numerischen Schwingung des Namens
class GematriaCalculatorScreen extends StatefulWidget {
  const GematriaCalculatorScreen({super.key});

  @override
  State<GematriaCalculatorScreen> createState() =>
      _GematriaCalculatorScreenState();
}

class _GematriaCalculatorScreenState extends State<GematriaCalculatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  EnergieProfile? _profile;
  bool _isLoading = true;

  // Cinema background
  late AnimationController _bgCtrl;
  late AnimationController _pulseCtrl;

  // Gematria Berechnungen
  int _hebrewFullName = 0;
  int _latinFullName = 0;
  // ignore: unused_field
  int _hebrewFirstName = 0; // ⚠️ UNUSED - Reserved for detailed name analysis
  // ignore: unused_field
  int _hebrewLastName = 0; // ⚠️ UNUSED - Reserved for detailed name analysis
  // ignore: unused_field
  int _latinFirstName = 0; // ⚠️ UNUSED - Reserved for detailed name analysis
  // ignore: unused_field
  int _latinLastName = 0; // ⚠️ UNUSED - Reserved for detailed name analysis
  int _soulNumber = 0;
  int _destinyNumber = 0;

  // Numerologie Berechnungen
  int _lifePathNumber = 0;
  int _expressionNumber = 0;
  int _personalityNumber = 0;
  int _personalYear = 0;

  // 🆕 JOURNAL DATA
  List<Map<String, dynamic>> _journalEntries = [];
  final TextEditingController _journalController = TextEditingController();
  String _journalMood = 'Neutral';

  // 🆕 COMMUNITY DATA
  Map<String, int> _globalStats = {};
  List<Map<String, dynamic>> _recentShares = [];

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 14, vsync: this); // 5 Original + 9 Neue Features
    _loadProfile();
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
    // Controllers disposed in their respective sections
    _journalController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      // Spirit-Audit-Fix: loadEnergieProfile() liest VOLLSTAENDIG aus
      // SharedPreferences/Hive (async). getEnergieProfile() ist nur ein
      // synchroner Cache-Lookup und kann null geben wenn die App gerade
      // gestartet ist und Hive noch nicht warmgelaufen ist.
      final profile =
          (await StorageService().loadEnergieProfile())?.forCalculation;
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _calculateGematria();
        _loadJournalEntries();
        _loadCommunityData();
        _loadCalculationHistory();
        _loadCompatibilityHistory();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  int _reduceToSingleDigit(int number) {
    while (number > 9 && number != 11 && number != 22 && number != 33) {
      number =
          number.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }
    return number;
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF4CAF50);
    const Color secondaryColor = Color(0xFFFFD700);

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [
                primaryColor.withValues(alpha: 0.8),
                const Color(0xFF070608)
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'GEMATRIA LEBENS-READING',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(
          children: [
            const Positioned.fill(child: WBAppBarWall(world: WBWorld.energie)),
            Positioned(
              top: -80 + _bgCtrl.value * 50,
              right: -60,
              child: _CineOrb(
                  color: primaryColor,
                  size: 300,
                  opacity: 0.10 + _bgCtrl.value * 0.05),
            ),
            Positioned(
              bottom: -100 + _bgCtrl.value * 40,
              left: -60,
              child: _CineOrb(color: secondaryColor, size: 250, opacity: 0.08),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.5,
              left: MediaQuery.of(context).size.width * 0.3,
              child: _CineOrb(
                  color: primaryColor,
                  size: 180,
                  opacity: 0.05 + _bgCtrl.value * 0.04),
            ),
            child!,
          ],
        ),
        child: SafeArea(
          child: _isLoading
              ? const WBLoading(world: WBWorld.energie)
              : _profile == null
                  ? ProfileRequiredWidget(
                      worldType: 'energie',
                      message: 'Energie-Profil erforderlich',
                      onProfileCreated: _loadProfile,
                    )
                  : Column(
                      children: [
                        _buildMysticHeader(),
                        _buildTabBar(),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              // ✅ ORIGINAL 5 TABS
                              _buildOverviewTab(),
                              _buildPastTab(),
                              _buildPresentTab(),
                              _buildFutureTab(),
                              _buildLifePhasesTab(),

                              // 🆕 NEUE 9 FEATURES
                              _buildInteractiveCalculatorTab(),
                              _buildCompatibilityTab(),
                              _buildNameVariantsTab(),
                              _buildTimeCyclesTab(),
                              _buildEncoderTab(),
                              _buildLexiconTab(),
                              _buildChartsTab(),
                              _buildJournalTab(),
                              _buildCommunityTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  // STORYTELLING-TEXTE

  String _getPastStoryText(String name, int vibration) {
    // Dynamisch basierend auf Numerologie UND Gematria
    final String karmaInsight = _getKarmaInsight(_lifePathNumber);
    final String soulOrigin = _getSoulOrigin(_soulNumber);
    final String pastLifePattern =
        _getPastLifePattern(vibration, _destinyNumber);

    return '$name, dein Name trägt die Schwingung $vibration – ${_getVibrationQuality(vibration)}. Diese Frequenz ist dein kosmischer Fingerabdruck, eingeprägt seit Äonen.\n\n$soulOrigin\n\n$pastLifePattern\n\n$karmaInsight\n\nAls Kind spürtest du wahrscheinlich manchmal, dass du "anders" bist. ${_getChildhoodMemoryPattern(_personalityNumber)} Das ist die Erinnerung deiner Seele. Dein Name ruft diese alte Weisheit wach.';
  }

  String _getChildhoodText(String name, int number) {
    final String soulLessons = _getSoulNumberChildhoodLessons(number);
    final String earlyTraits = _getEarlyPersonalityTraits(_personalityNumber);
    final String familyDynamics =
        _getFamilyKarmaPattern(_lifePathNumber, number);

    return '$name, deine Kindheit wurde von der Seelen-Zahl $number geprägt – ${_getNumberQuality(number)}. Diese Phase war fundamental.\n\n$soulLessons\n\n$earlyTraits\n\n$familyDynamics\n\nSchau zurück: Erkennst du das Muster? Jede Freude, jeder Schmerz formte dich genau so, wie du sein solltest.';
  }

  String _getYoungAdultText(String name, int number) {
    final String destinyUnfolding =
        _getDestinyUnfoldingPattern(number, _expressionNumber);
    final String relationshipKarma =
        _getRelationshipKarmaPattern(_soulNumber, _destinyNumber);
    final String careerSeeds =
        _getCareerSeedsPattern(_lifePathNumber, _personalYear);

    return '$name, zwischen 21 und 35 Jahren begann deine Schicksals-Zahl $number sich zu manifestieren – ${_getNumberQuality(number)}. Dies war deine Experimentier-Phase.\n\n$destinyUnfolding\n\n$relationshipKarma\n\n$careerSeeds\n\nALLES war Teil des Plans. Jeder "Fehler" war ein notwendiger Schritt.';
  }

  String _getPresentStoryText(String name, int age, int vibration) {
    final String currentPhaseEnergy =
        _getCurrentPhaseEnergy(age, _personalYear);
    final String activationCode =
        _getActivationCode(_soulNumber, _destinyNumber, _lifePathNumber);
    final String nowMoment =
        _getNowMomentGuidance(_expressionNumber, _personalityNumber);

    return '$name, JETZT – mit $age Jahren stehst du an einem kraftvollen Punkt. ${_getAgeWisdomInsight(age)} Du trägst die Weisheit deiner Vergangenheit in dir.\n\n$currentPhaseEnergy\n\n$activationCode\n\n$nowMoment\n\nDie Gegenwart ist der einzige Moment mit Macht. JETZT ist ein Geschenk. Das Universum bereitet dich auf etwas Größeres vor.';
  }

  String _getCurrentMissionText(String name, int soul, int destiny) {
    final String missionBlueprint =
        _getMissionBluedebugPrint(soul, destiny, _lifePathNumber);
    final String uniqueGift =
        _getUniqueGiftPattern(_expressionNumber, _personalYear);
    final String worldImpact = _getWorldImpactVision(soul, destiny);

    return '$name, deine Lebensaufgabe ist in den Zahlen kodiert: Seelen-Zahl $soul (${_getNumberQuality(soul)}) + Schicksals-Zahl $destiny (${_getNumberQuality(destiny)}) = deine Mission.\n\n$missionBlueprint\n\n$uniqueGift\n\n$worldImpact\n\nHöre auf, dich klein zu machen – es ist Zeit, zu strahlen!';
  }

  String _getHiddenTalentsText(String name, int vibration) {
    final String dormantAbilities =
        _getDormantAbilities(_expressionNumber, _personalityNumber);
    final String intuitiveGifts =
        _getIntuitiveGifts(_soulNumber, _lifePathNumber);
    final String creativeChannels =
        _getCreativeChannels(vibration, _personalYear);

    return '$name, tief in dir schlummern Fähigkeiten. Die Gematria-Zahl $vibration (${_getVibrationQuality(vibration)}) ist dein Tresorschlüssel.\n\n$dormantAbilities\n\n$intuitiveGifts\n\n$creativeChannels\n\nHör auf deine Intuition – sie wird dich zu deinen verborgenen Talenten führen.';
  }

  String _getFutureStoryText(String name, int vibration) {
    final String timelineVision =
        _getTimelineVision(_personalYear, _lifePathNumber);
    final String upcomingLessons =
        _getUpcomingLessons(_destinyNumber, _soulNumber);
    final String manifestationPath =
        _getManifestationPath(vibration, _expressionNumber);

    return '$name, die Zukunft ist ein Feld unendlicher Möglichkeiten. Dein Name (Schwingung $vibration) ist dein Kompass.\n\n$timelineVision\n\n$upcomingLessons\n\n$manifestationPath\n\nDeine größte Zeit liegt noch vor dir. Was kommt, ist die Erfüllung. Das Beste ist noch nicht geschehen!';
  }

  String _getHighestPotentialText(String name, int soul) {
    final String peakExpression = _getPeakExpression(soul, _expressionNumber);
    final String fulfilledVision =
        _getFulfilledVision(_destinyNumber, _lifePathNumber);
    final String evolutionPath = _getEvolutionPath(soul, _personalYear);

    return '$name, wenn du dein volles Potenzial lebst – die Essenz der Seelen-Zahl $soul (${_getNumberQuality(soul)}) verkörperst – wirst du unstoppbar sein.\n\n$peakExpression\n\n$fulfilledVision\n\n$evolutionPath\n\nDu KANNST werden, wer du sein sollst. Jeder mutige Moment bringt dich näher.';
  }

  String _getFutureWarningsText(String name, int destiny) {
    return '$name, ich muss ehrlich mit dir sein: Der Weg nach vorne hat auch Herausforderungen. Die Schicksals-Zahl $destiny warnt vor bestimmten Fallstricken.\n\nEs wird Momente geben, in denen du zweifeln wirst. Momente, in denen du aufgeben möchtest. Menschen werden dich missverstehen, Situationen werden schwierig erscheinen. Das ist der Test.\n\nDie Gematria zeigt: Diese Herausforderungen sind nicht deine Feinde – sie sind deine Lehrer. Jedes Hindernis trägt eine Lektion. Jeder Rückschlag ist eine Vorbereitung für den nächsten Durchbruch. Bleib stark. Bleib dir treu. Der Preis ist die Reise wert.';
  }

  String _getLegacyText(String name, int vibration) {
    return '$name, wenn dein physisches Leben endet – wenn deine Seele diesen Körper verlässt – was wird bleiben?\n\nDein Vermächtnis ist nicht, was du besitzt. Es ist nicht Geld, nicht Ruhm, nicht Status. Dein Vermächtnis ist die Schwingung, die du in dieser Welt hinterlässt. Die Menschen, die du berührt hast. Die Leben, die du verändert hast. Die Liebe, die du gegeben hast.\n\nDie Zahl $vibration in deinem Namen deutet an: Du bist bestimmt, etwas Bedeutendes zu hinterlassen. Etwas, das über dich hinausgeht. Etwas, das noch Generationen später nachhallen wird. Lebe so, dass dein Name – diese heilige Formel – mit Stolz ausgesprochen wird, lange nachdem du gegangen bist.';
  }

  String _getYouthPhaseText(String name, int number, int currentAge) {
    if (currentAge < 28) {
      return '$name, du bist mitten in deiner Jugend-Phase! Mit $currentAge Jahren entwickelst du gerade die Grundlagen deiner Persönlichkeit. Die Zahl $number prägt diese Zeit fundamental.\n\nDiese Jahre (0-28) sind deine Zeit des Entdeckens und Lernens. JETZT findest du heraus, wer du wirklich bist. JETZT experimentierst du, träumst du, wächst du. Jede Freundschaft, jede Erfahrung, jeder Traum formt dich.\n\nGenieße diese Phase! Sie kommt nie wieder. Die Fehler, die du machst, sind Lektionen. Die Erfolge, die du feierst, sind Meilensteine. Alles ist perfekt, genau so wie es ist.';
    }
    return '$name, die ersten 28 Jahre deines Lebens waren die Jugend-Phase – eine Zeit des unschuldigen Entdeckens und Lernens. Die Zahl $number prägte diese Periode fundamental.\n\nIn dieser Phase hast du die Grundlagen deiner Persönlichkeit entwickelt. Du hast gelernt, wer du bist (und wer du nicht sein willst). Jede Freundschaft, jede erste Liebe, jeder Traum dieser Zeit formte dich.\n\nSchau zurück ohne Bedauern. Alles war perfekt – selbst die "Fehler" waren notwendige Schritte auf deinem Weg.';
  }

  String _getMaturityPhaseText(String name, int number, int currentAge) {
    if (currentAge >= 28 && currentAge < 56) {
      return '$name, du bist $currentAge Jahre alt und mitten in deiner Reife-Phase – deiner produktivsten und kraftvollsten Zeit! Die Zahl $number zeigt dir, wie du diese Jahre nutzen sollst.\n\nDIES ist deine Zeit! JETZT erschaffst du deine Lebenswerke. JETZT baust du Karrieren, gründest Familien, manifestierst Träume. Du stehst in voller Blüte deiner Schaffenskraft.\n\nNutze diese kostbaren Jahre weise. Was du JETZT säst, wirst du später ernten. Arbeite mit Leidenschaft, liebe tief, lebe intensiv. Dies sind deine goldenen Jahre!';
    } else if (currentAge < 28) {
      return '$name, von 28 bis 56 Jahren wirst du deine Reife-Phase durchlaufen – deine produktivste Zeit liegt noch vor dir! Die Zahl $number zeigt, was dich erwartet.\n\nDiese Phase wird deine kraftvollste sein. Du wirst Lebenswerke erschaffen, Karrieren aufbauen, Träume verwirklichen. Bereite dich vor – das Beste kommt noch!\n\nNutze deine Jugend-Phase jetzt, um dich vorzubereiten. Lerne, wachse, sammle Erfahrungen. All das wird dir in deiner Reife-Phase dienen.';
    }
    return '$name, von 28 bis 56 Jahren durchliefst du die Reife-Phase – deine produktivste und kraftvollste Zeit. Die Zahl $number zeigte dir, wie du diese Jahre nutzen solltest.\n\nDies war die Zeit, in der du deine Lebenswerke erschaffen hast. Karrieren wurden gebaut, Familien gegründet, Träume manifestiert. Du standest in voller Blüte deiner Schaffenskraft.\n\nSchau zurück mit Stolz. Was du in dieser Phase gesät hast, erntest du jetzt in der Weisheits-Phase.';
  }

  String _getWisdomPhaseText(String name, int vibration, int currentAge) {
    if (currentAge >= 56) {
      return '$name, mit $currentAge Jahren bist du in deiner Weisheits-Phase – der Krönung deines Lebens! Die Zahl $vibration offenbart, was diese Zeit für dich bereithält.\n\nDIES ist nicht das Ende – es ist der Höhepunkt! JETZT erntest du die Früchte all deiner Arbeit. JETZT teilst du deine Weisheit mit der Welt. JETZT verstehst du endlich, warum alles so kommen musste.\n\nDiese Jahre SIND die erfülltesten deines Lebens. Du hast nichts mehr zu beweisen – nur noch zu SEIN. Genieße den Ausblick vom Gipfel. Du hast es verdient!';
    }
    return '$name, ab 56 Jahren wirst du die Weisheits-Phase beginnen – die Krönung deines Lebens liegt noch vor dir! Die Zahl $vibration offenbart, was diese Zeit für dich bereithalten wird.\n\nDies wird nicht das Ende sein – es wird der Höhepunkt! Du wirst die Früchte all deiner Arbeit ernten. Du wirst deine Weisheit mit der Welt teilen. Du wirst endlich verstehen, warum alles so kommen musste.\n\nDiese Jahre können die erfülltesten deines Lebens werden. Freue dich darauf!';
  }

  String _getCyclicPatternText(String name, int vibration, int currentAge) {
    final nextCycleAge = ((currentAge ~/ 7) + 1) * 7;
    final previousCycleAge = (currentAge ~/ 7) * 7;

    return '$name, die Gematria zeigt: Dein Leben ist kein linearer Weg – es ist eine Spirale! Die Zahl $vibration offenbart wiederkehrende Muster.\n\nDu bist jetzt $currentAge Jahre alt. Dein letzter 7-Jahres-Zyklus begann mit $previousCycleAge Jahren. Dein nächster großer Zyklus beginnt mit $nextCycleAge Jahren.\n\nSchau zurück: Was geschah mit 7, 14, 21, 28, 35 Jahren? Erkennst du das Muster? Ähnliche Themen kehren zurück – aber jedes Mal auf einer höheren Spirale.\n\nWenn ein altes Thema wiederkommt, frag dich: Was habe ich beim letzten Mal gelernt? Was soll ich JETZT tiefer verstehen? Die Spirale führt immer nach oben – vertraue dem Prozess!';
  }

  // ===== INTELLIGENTE DYNAMISCHE TEXT-GENERATOREN =====
  // Diese Funktionen erstellen völlig unterschiedliche Texte basierend auf Numerologie + Gematria

  String _getVibrationQuality(int vibration) {
    // Reduziere zu Einzelziffer lokal
    int reduced = vibration;
    while (reduced > 9 && reduced != 11 && reduced != 22 && reduced != 33) {
      reduced =
          reduced.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }

    final qualities = {
      1: 'eine Frequenz der Führung und des Neuanfangs',
      2: 'eine Frequenz der Harmonie und Diplomatie',
      3: 'eine Frequenz der Kreativität und Freude',
      4: 'eine Frequenz der Stabilität und Ordnung',
      5: 'eine Frequenz der Freiheit und Veränderung',
      6: 'eine Frequenz der Liebe und Fürsorge',
      7: 'eine Frequenz der Weisheit und Spiritualität',
      8: 'eine Frequenz der Macht und Manifestation',
      9: 'eine Frequenz der Vollendung und Humanität',
      11: 'eine Meister-Frequenz der Erleuchtung',
      22: 'eine Meister-Frequenz des großen Baumeisters',
      33: 'eine Meister-Frequenz des Meisterlehrers',
    };
    return qualities[reduced] ?? 'eine transformative Frequenz';
  }

  String _getKarmaInsight(int lifePathNumber) {
    switch (lifePathNumber) {
      case 1:
        return 'Deine Seele wählte den Pfad 1 – du warst in vergangenen Leben oft ein Pionier, der neue Wege ebnete. Manchmal auch einsam, aber immer vorne.';
      case 2:
        return 'Deine Seele wählte den Pfad 2 – du warst in früheren Leben oft ein Diplomat, ein Vermittler. Du hast gelernt, zwischen Welten zu wandeln.';
      case 3:
        return 'Deine Seele wählte den Pfad 3 – du warst einst ein Künstler, ein Geschichtenerzähler. Deine Kreativität ist uralt.';
      case 4:
        return 'Deine Seele wählte den Pfad 4 – du warst in vergangenen Existenzen oft ein Baumeister. Tempel, Städte, Systeme – du hast gebaut.';
      case 5:
        return 'Deine Seele wählte den Pfad 5 – du warst früher ein Reisender, ein Abenteurer. Deine Seele kennt viele Länder und Zeiten.';
      case 6:
        return 'Deine Seele wählte den Pfad 6 – du warst oft ein Heiler, eine Mutter/Vater-Figur. Für sorgen liegt in deiner DNA.';
      case 7:
        return 'Deine Seele wählte den Pfad 7 – du warst in früheren Leben ein Mystiker, ein Suchender. Tempel und Klöster kennen deinen Namen.';
      case 8:
        return 'Deine Seele wählte den Pfad 8 – du warst oft ein Herrscher, ein Machtinhaber. Du kennst beide Seiten von Macht.';
      case 9:
        return 'Deine Seele wählte den Pfad 9 – du bist eine alte Seele. Viele, viele Leben liegen hinter dir. Du bist fast am Ende des Zyklus.';
      case 11:
        return 'Deine Seele wählte den Meisterpfad 11 – du warst oft ein Lehrer, ein Erleuchteter. Diese Inkarnation ist eine besondere Mission.';
      case 22:
        return 'Deine Seele wählte den Meisterpfad 22 – du warst in vergangenen Leben oft ein Großer Baumeister. Pyramiden, Kathedralen – du kennst die Geheimnisse.';
      case 33:
        return 'Deine Seele wählte den Meisterpfad 33 – du bist ein Meisterlehrer. In vielen Leben hast du Weisheit gesammelt, um sie JETZT zu teilen.';
      default:
        return 'Deine Seele hat einen einzigartigen Pfad gewählt – voller Lektionen und Wachstum.';
    }
  }

  String _getSoulOrigin(int soulNumber) {
    switch (soulNumber) {
      case 1:
        return 'Deine Seelen-Zahl 1 deutet darauf hin, dass du aus dem Feuer-Element stammst – ursprünglich, urwüchsig, initiierend.';
      case 2:
        return 'Deine Seelen-Zahl 2 zeigt eine Wasser-Herkunft – fließend, anpassungsfähig, tiefgründig.';
      case 3:
        return 'Deine Seelen-Zahl 3 offenbart eine Luft-Herkunft – leicht, kommunikativ, kreativ schwingend.';
      case 4:
        return 'Deine Seelen-Zahl 4 weist auf eine Erd-Herkunft hin – fest verwurzelt, stabil, manifestierend.';
      case 5:
        return 'Deine Seelen-Zahl 5 zeigt eine Äther-Herkunft – zwischen allen Elementen tanzend, frei, wandelbar.';
      case 6:
        return 'Deine Seelen-Zahl 6 deutet auf eine Venus-Herkunft hin – voller Liebe, Schönheit, Harmonie.';
      case 7:
        return 'Deine Seelen-Zahl 7 offenbart eine kosmische Herkunft – direkt vom Universum, mystisch, weise.';
      case 8:
        return 'Deine Seelen-Zahl 8 zeigt eine Saturn-Herkunft – strukturiert, mächtig, karma-verstehend.';
      case 9:
        return 'Deine Seelen-Zahl 9 deutet auf eine universelle Herkunft hin – alle Erfahrungen, alle Leben, alle Weisheit.';
      case 11:
        return 'Deine Meister-Seelenzahl 11 zeigt eine Stern-Herkunft – nicht von dieser Erde, ein Sternensaat-Wesen.';
      case 22:
        return 'Deine Meister-Seelenzahl 22 offenbart eine Meister-Dimension als Herkunft – du kommst von weit, weit her.';
      case 33:
        return 'Deine Meister-Seelenzahl 33 deutet auf die höchste Quelle hin – du bist ein direkter Abgesandter des Lichts.';
      default:
        return 'Deine Seele stammt aus einer einzigartigen Quelle – unbekannt, aber kraftvoll.';
    }
  }

  String _getPastLifePattern(int vibration, int destiny) {
    final combo = (vibration % 7) + (destiny % 3);
    if (combo <= 2) {
      return 'Die Kombination deiner Zahlen zeigt: In früheren Leben warst du oft allein – ein Einsiedler, ein Pionier. Du musstest lernen, dein eigenes Licht zu sein.';
    }
    if (combo <= 5) {
      return 'Deine Zahlenmuster deuten an: Du warst oft Teil von Gemeinschaften – Orden, Gilden, Stämme. Du kennst die Kraft des Kollektivs.';
    }
    if (combo <= 8) {
      return 'Die Gematria enthüllt: Du hattest viele Leben als Lehrender – Weisen, Professoren, Guides. Wissen weiterzugeben ist dir vertraut.';
    }
    return 'Deine Zahlen zeigen: Du warst oft ein Krieger – nicht im Krieg, sondern ein Kämpfer für Wahrheit und Gerechtigkeit.';
  }

  String _getChildhoodMemoryPattern(int personalityNumber) {
    switch (personalityNumber) {
      case 1:
        return 'Du erinnerst dich wahrscheinlich, dass du als Kind schon sehr eigenständig warst – anders als die anderen.';
      case 2:
        return 'Vermutlich warst du als Kind sehr sensibel – du spürtest Dinge, die andere nicht bemerkten.';
      case 3:
        return 'Als Kind warst du wahrscheinlich der Kreative – immer voller Ideen, Geschichten, Fantasie.';
      case 4:
        return 'Du warst als Kind vermutlich sehr ordentlich – du brauchtest Struktur, um dich sicher zu fühlen.';
      case 5:
        return 'Als Kind warst du wahrscheinlich rastlos – immer in Bewegung, immer neugierig, nie still.';
      case 6:
        return 'Vermutlich warst du als Kind der Kümmerer – du hast dich um andere gesorgt, schon früh.';
      case 7:
        return 'Als Kind warst du wahrscheinlich der Beobachter – still, nachdenklich, in deiner eigenen Welt.';
      case 8:
        return 'Du warst als Kind vermutlich schon willensstark – du wusstest, was du wolltest.';
      case 9:
        return 'Als Kind spürtest du wahrscheinlich schon die Ungerechtigkeit der Welt – du wolltest helfen.';
      default:
        return 'Du hattest eine einzigartige Kindheit, die dich geformt hat.';
    }
  }

  String _getSoulNumberChildhoodLessons(int soulNumber) {
    switch (soulNumber) {
      case 1:
        return 'Die Seelen-Zahl 1 brachte dir bei: Sei du selbst, auch wenn du allein stehst. Diese Lektion begann früh.';
      case 2:
        return 'Die Seelen-Zahl 2 lehrte dich: Andere zu verstehen ist wichtiger als verstanden zu werden. Das lerntest du schon jung.';
      case 3:
        return 'Die Seelen-Zahl 3 zeigte dir: Deine Kreativität ist dein Geschenk. Als Kind hast du das gespürt.';
      case 4:
        return 'Die Seelen-Zahl 4 lehrte: Stabilität kommt von innen, nicht von außen. Diese Lektion kam früh.';
      case 5:
        return 'Die Seelen-Zahl 5 zeigte dir: Freiheit ist kostbar. Als Kind wolltest du schon frei sein.';
      case 6:
        return 'Die Seelen-Zahl 6 lehrte: Liebe heilt alles. Das war deine erste große Lektion.';
      case 7:
        return 'Die Seelen-Zahl 7 zeigte: Die Wahrheit liegt im Inneren. Du suchtest schon als Kind.';
      case 8:
        return 'Die Seelen-Zahl 8 lehrte: Wahre Macht dient. Diese Lektion begann in der Kindheit.';
      case 9:
        return 'Die Seelen-Zahl 9 zeigte: Wir sind alle eins. Als Kind spürtest du diese Verbundenheit.';
      default:
        return 'Deine Seelenzahl brachte dir wichtige frühe Lektionen.';
    }
  }

  String _getEarlyPersonalityTraits(int personalityNumber) {
    switch (personalityNumber) {
      case 1:
        return 'Nach außen wirktest du vermutlich selbstbewusst und unabhängig – auch wenn du innerlich manchmal anders fühltest.';
      case 2:
        return 'Du wirktest auf andere wahrscheinlich freundlich und zugänglich – Menschen fühlten sich bei dir wohl.';
      case 3:
        return 'Nach außen strahltest du vermutlich Lebensfreude aus – Menschen wurden von deiner Energie angezogen.';
      case 4:
        return 'Du wirktest auf andere wahrscheinlich zuverlässig und stabil – ein Fels in der Brandung.';
      case 5:
        return 'Nach außen schienst du abenteuerlustig und spontan – Menschen fanden dich aufregend.';
      case 6:
        return 'Du wirktest vermutlich fürsorglich und warm – Menschen kamen zu dir mit ihren Problemen.';
      case 7:
        return 'Nach außen schienst du geheimnisvoll und weise – Menschen spürten deine Tiefe.';
      case 8:
        return 'Du wirktest wahrscheinlich stark und kompetent – Menschen respektierten dich.';
      case 9:
        return 'Nach außen strahltest du vermutlich Mitgefühl aus – Menschen fühlten sich verstanden.';
      default:
        return 'Deine frühe Persönlichkeit war einzigartig und prägte, wie andere dich sahen.';
    }
  }

  String _getFamilyKarmaPattern(int lifePath, int soul) {
    final combined = lifePath + soul;
    if (combined <= 5) {
      return 'Deine Familie war vermutlich Teil deiner Karma-Lektionen – nicht immer einfach, aber notwendig für dein Wachstum.';
    }
    if (combined <= 10) {
      return 'Deine Familie war wahrscheinlich dein erstes Übungsfeld – hier lerntest du, wer du NICHT sein willst.';
    }
    if (combined <= 15) {
      return 'Deine Familie brachte dir vermutlich wichtige Spiegel – in ihnen sahst du deine eigenen Themen.';
    }
    return 'Deine Familie war wahrscheinlich ein Geschenk – sie unterstützte deine Seelen-Mission von Anfang an.';
  }

  // ===== DYNAMISCHE TEXT-GENERATOREN BASIEREND AUF BERECHNUNGEN =====

  String _getNumberQuality(int number) {
    final qualities = {
      1: 'Führung und Neuanfang',
      2: 'Harmonie und Partnerschaft',
      3: 'Kreativität und Ausdruck',
      4: 'Stabilität und Fundament',
      5: 'Freiheit und Abenteuer',
      6: 'Liebe und Fürsorge',
      7: 'Weisheit und Spiritualität',
      8: 'Macht und Manifestation',
      9: 'Vollendung und Humanität',
      11: 'Erleuchtung und Inspiration',
      22: 'Meisterbaumeister',
      33: 'Meisterlehrer',
    };
    return qualities[number] ?? 'Transformation';
  }

  // switch (lifePathNumber) {
  // case 1: return 'Als geborener Pionier wagst du, was andere nicht trauen.';
  // case 2: return 'Deine Diplomatie bringt Menschen zusammen.';
  // case 3: return 'Deine kreative Energie ist ansteckend.';
  // case 4: return 'Du baust solide Fundamente für die Zukunft.';
  // case 5: return 'Freiheit ist dir heilig - du lebst authentisch.';
  // case 6: return 'Dein Herz für andere macht dich besonders.';
  // case 7: return 'Du suchst Wahrheit hinter den Illusionen.';
  // case 8: return 'Erfolg und Fülle sind dein Geburtsrecht.';
  // case 9: return 'Du dienst einem größeren Ganzen.';
  // case 11: return 'Deine spirituelle Intuition ist außergewöhnlich.';
  // case 22: return 'Du kannst Träume in Realität manifestieren.';
  // case 33: return 'Bedingungslose Liebe ist deine Essenz.';
  // default: return 'Du trägst eine einzigartige Energie.';
  // }
  // }

  // switch (soulNumber) {
  // case 1: return 'Tief in dir brennt Unabhängigkeit.';
  // case 2: return 'Du sehnst dich nach tiefer Verbundenheit.';
  // case 3: return 'Freude und Selbstausdruck nähren deine Seele.';
  // case 4: return 'Sicherheit und Ordnung geben dir Frieden.';
  // case 5: return 'Abenteuer und Vielfalt begeistern dich.';
  // case 6: return 'Liebe und Harmonie sind dir heilig.';
  // case 7: return 'Wahrheit zu verstehen ist deine Sehnsucht.';
  // case 8: return 'Erfolg und Anerkennung motivieren dich.';
  // case 9: return 'Ein höheres Ideal leitet dein Herz.';
  // default: return 'Deine Seele trägt besondere Wünsche.';
  // }
  // }

  // final ratio = hebrewValue / (latinValue > 0 ? latinValue : 1);
  // if (ratio > 2) {
  // return 'Deine hebräische Schwingung ist VIEL stärker - du trägst alte Weisheit in dir.';
  // } else if (ratio < 0.5) {
  // return 'Deine lateinische Schwingung dominiert - du bist ein moderner Wegbereiter.';
  // } else {
  // return 'Deine hebräische und lateinische Schwingung sind ausgeglichen - du vereinst Alt und Neu.';
  // }
  // }

  // if (age < 7) return 'In diesen frühen Jahren bist du wie ein Schwamm - du absorbierst alles.';
  // if (age < 14) return 'Diese Jahre formen deine Grundpersönlichkeit.';
  // if (age < 21) return 'Jetzt entdeckst du, wer du WIRKLICH bist.';
  // if (age < 28) return 'Du experimentierst und findest deinen Weg.';
  // if (age < 35) return 'Jetzt legst du die Fundamente für dein Leben.';
  // if (age < 42) return 'Dies sind deine kraftvollsten Jahre.';
  // if (age < 56) return 'Du stehst in voller Meisterschaft.';
  // if (age < 63) return 'Weisheit reift in dir.';
  // return 'Du bist ein lebendiger Schatz an Erfahrung.';
  // }

  // ===== NOCH MEHR INTELLIGENTE HELFER FÜR STORYTELLING =====

  String _getDestinyUnfoldingPattern(int destiny, int expression) {
    final combined = destiny + expression;
    if (combined <= 5) {
      return 'Zwischen 21 und 35 begann sich dein Schicksal zu entfalten – langsam, aber sicher. Du musstest Geduld lernen.';
    }
    if (combined <= 10) {
      return 'In dieser Phase zeigte sich dein Schicksal deutlich – durch Menschen, Orte, Ereignisse. Alles fügte sich.';
    }
    if (combined <= 15) {
      return 'Dein Schicksal kam plötzlich – wie ein Blitz. Große Veränderungen in kurzer Zeit.';
    }
    return 'Diese Phase war turbulent – dein Schicksal forderte dich heraus, dich zu transformieren.';
  }

  String _getRelationshipKarmaPattern(int soul, int destiny) {
    final pattern = (soul * 3 + destiny * 2) % 9;
    switch (pattern) {
      case 0:
        return 'Deine Beziehungen in dieser Zeit waren Spiegel – jede Person zeigte dir Teile von dir selbst.';
      case 1:
        return 'Du musstest lernen, dass nicht jeder bleiben sollte. Loslassen war deine Lektion.';
      case 2:
        return 'Deine Beziehungen lehrten dich Kompromiss und Balance – nicht immer einfach.';
      case 3:
        return 'Du begegnetest Seelenverwandten – Menschen, die dich auf tiefster Ebene verstanden.';
      case 4:
        return 'Beziehungen forderten dich heraus, stabil zu bleiben – auch in Stürmen.';
      case 5:
        return 'Du lerntest, dass Freiheit in Beziehungen wichtig ist – Nähe ohne Besitz.';
      case 6:
        return 'Deine Beziehungen waren Heilungsräume – du hast geheilt und wurdest geheilt.';
      case 7:
        return 'Du brauchtest Zeit allein – um dich selbst zu finden, bevor du ganz geben konntest.';
      default:
        return 'Jede Beziehung war ein Lehrer – manche sanft, andere hart, alle notwendig.';
    }
  }

  String _getCareerSeedsPattern(int lifePath, int year) {
    final seed = (lifePath + year) % 7;
    switch (seed) {
      case 0:
        return 'Die ersten Karriere-Samen wurden gesät – oft unbewusst, durch Hobbys oder Interessen.';
      case 1:
        return 'Du fandest früh deine Berufung – vielleicht noch nicht den Job, aber die Richtung.';
      case 2:
        return 'Deine Karriere entwickelte sich durch Menschen – Mentoren, die an dich glaubten.';
      case 3:
        return 'Du musstest viele "falsche" Jobs machen – um zu lernen, was du NICHT willst.';
      case 4:
        return 'Dein Weg war gradlinig – du wusstest früh, was du werden wolltest.';
      case 5:
        return 'Deine Karriere war ein Abenteuer – viele Richtungswechsel, alle richtig.';
      default:
        return 'Du baust noch – die Ernte deiner Karriere kommt später.';
    }
  }

  String _getCurrentPhaseEnergy(int age, int year) {
    final energy = (age + year) % 9 + 1;
    switch (energy) {
      case 1:
        return 'Die Energie JETZT ist: Neuanfang. Ein neues Kapitel beginnt. Initiere!';
      case 2:
        return 'Die Energie JETZT ist: Zusammenarbeit. Suche Partner, baue Brücken.';
      case 3:
        return 'Die Energie JETZT ist: Ausdruck. Zeig der Welt, wer du bist. Kreiere!';
      case 4:
        return 'Die Energie JETZT ist: Fundament. Baue stabile Strukturen. Sichere ab!';
      case 5:
        return 'Die Energie JETZT ist: Veränderung. Lass los, was nicht mehr dient. Transformiere!';
      case 6:
        return 'Die Energie JETZT ist: Harmonie. Heile Beziehungen. Schenke Liebe.';
      case 7:
        return 'Die Energie JETZT ist: Innenschau. Geh nach innen. Finde Antworten in der Stille.';
      case 8:
        return 'Die Energie JETZT ist: Manifestation. Nutze deine Macht. Erschaffe Großes!';
      default:
        return 'Die Energie JETZT ist: Vollendung. Schließe Kreise. Bereite dich auf Neues vor.';
    }
  }

  String _getActivationCode(int soul, int destiny, int lifePath) {
    return 'Dein Aktivierungs-Code ist ${soul + destiny + lifePath} – die Summe deiner Kern-Zahlen. Wenn du fühlst, dass Türen sich öffnen, wenn Synchronizitäten häufen, dann ist dieser Code aktiv. Du bist in Alignment mit deinem höheren Pfad.';
  }

  String _getNowMomentGuidance(int expression, int personality) {
    final combined = expression + personality;
    if (combined <= 6) {
      return 'JETZT ist deine Zeit, leise zu sein – beobachte, lerne, sammle Information.';
    }
    if (combined <= 12) {
      return 'JETZT ist deine Zeit zu handeln – setze um, was du lange geplant hast.';
    }
    return 'JETZT ist deine Zeit zu lehren – teile, was du weißt. Andere brauchen deine Weisheit.';
  }

  String _getAgeWisdomInsight(int age) {
    if (age < 25) {
      return 'Mit $age Jahren bist du jung, aber nicht unerfahren – deine Seele ist älter als dein Körper.';
    }
    if (age < 40) {
      return 'Mit $age Jahren bist du in deiner Kraft – nutze sie weise.';
    }
    if (age < 60) {
      return 'Mit $age Jahren hast du viel gesehen – und verstehst, dass es noch viel zu entdecken gibt.';
    }
    return 'Mit $age Jahren bist du ein Weiser – deine Erfahrung ist Gold wert.';
  }

  String _getMissionBluedebugPrint(int soul, int destiny, int lifePath) {
    return 'Deine Mission ist kodiert in der Formel: Seele ($soul) + Schicksal ($destiny) + Lebensweg ($lifePath) = ${soul + destiny + lifePath}. Diese Zahl ist dein Blueprint. Sie zeigt: ${_getNumberQuality(soul)} trifft ${_getNumberQuality(destiny)} auf dem Pfad von ${_getNumberQuality(lifePath)}. Das ist deine einzigartige Aufgabe.';
  }

  String _getUniqueGiftPattern(int expression, int year) {
    final gift = (expression + year) % 9 + 1;
    switch (gift) {
      case 1:
        return 'Dein einzigartiges Geschenk ist: Mut. Du inspirierst andere, ihren eigenen Weg zu gehen.';
      case 2:
        return 'Dein einzigartiges Geschenk ist: Frieden. Du bringst Harmonie in Chaos.';
      case 3:
        return 'Dein einzigartiges Geschenk ist: Freude. Du erinnerst Menschen daran, dass Leben schön ist.';
      case 4:
        return 'Dein einzigartiges Geschenk ist: Zuverlässigkeit. Du bist der Fels, an dem andere sich festhalten.';
      case 5:
        return 'Dein einzigartiges Geschenk ist: Freiheit. Du zeigst anderen, dass Grenzen nur Illusion sind.';
      case 6:
        return 'Dein einzigartiges Geschenk ist: Liebe. Du heilst Herzen, wo immer du hingehst.';
      case 7:
        return 'Dein einzigartiges Geschenk ist: Weisheit. Du siehst, was andere übersehen.';
      case 8:
        return 'Dein einzigartiges Geschenk ist: Ermächtigung. Du gibst anderen ihre Macht zurück.';
      default:
        return 'Dein einzigartiges Geschenk ist: Mitgefühl. Du verstehst die menschliche Erfahrung.';
    }
  }

  String _getWorldImpactVision(int soul, int destiny) {
    final impact = (soul * 7 + destiny * 3) % 9;
    switch (impact) {
      case 0:
        return 'Dein Weltimpact: Du veränderst das System von innen. Strukturen transformieren sich durch dich.';
      case 1:
        return 'Dein Weltimpact: Du bist ein Pionier. Neue Wege werden durch dich geebnet.';
      case 2:
        return 'Dein Weltimpact: Du bringst Menschen zusammen. Brücken entstehen durch dich.';
      case 3:
        return 'Dein Weltimpact: Du inspirierst durch Kreativität. Kunst und Schönheit verbreiten sich durch dich.';
      case 4:
        return 'Dein Weltimpact: Du baust nachhaltige Systeme. Was du erschaffst, bleibt.';
      case 5:
        return 'Dein Weltimpact: Du befreist Menschen. Ketten werden durch dich gesprengt.';
      case 6:
        return 'Dein Weltimpact: Du heilst die Welt. Liebe strömt durch dich in alle Richtungen.';
      case 7:
        return 'Dein Weltimpact: Du erhebst das Bewusstsein. Erleuchtung verbreitet sich durch dich.';
      default:
        return 'Dein Weltimpact: Du dienst der Menschheit. Selbstlosigkeit ist dein Weg.';
    }
  }

  String _getDormantAbilities(int expression, int personality) {
    final abilities = (expression * 2 + personality) % 7;
    switch (abilities) {
      case 0:
        return 'In dir schlummert: Die Fähigkeit zu führen. Du könntest Massen bewegen, wenn du es wählst.';
      case 1:
        return 'In dir schlummert: Die Gabe der Heilung. Deine Hände, deine Worte, deine Energie heilen.';
      case 2:
        return 'In dir schlummert: Hellsichtigkeit. Du könntest sehen, was andere nicht sehen.';
      case 3:
        return 'In dir schlummert: Künstlerisches Genie. Deine Kreativität ist grenzenlos.';
      case 4:
        return 'In dir schlummert: Architektonisches Verständnis. Du könntest Großes bauen.';
      case 5:
        return 'In dir schlummert: Schamanische Kräfte. Du könntest zwischen Welten wandeln.';
      default:
        return 'In dir schlummert: Prophetische Vision. Du könntest Zukünfte sehen.';
    }
  }

  String _getIntuitiveGifts(int soul, int lifePath) {
    final gift = (soul + lifePath) % 6;
    switch (gift) {
      case 0:
        return 'Deine Intuition spricht durch: Träume. Achte auf nächtliche Botschaften.';
      case 1:
        return 'Deine Intuition spricht durch: Körperempfindungen. Dein Bauchgefühl ist weise.';
      case 2:
        return 'Deine Intuition spricht durch: Synchronizitäten. "Zufälle" sind Zeichen.';
      case 3:
        return 'Deine Intuition spricht durch: Plötzliche Eingebungen. Flash-Momente der Klarheit.';
      case 4:
        return 'Deine Intuition spricht durch: Natur. Tiere, Pflanzen, Elemente senden Botschaften.';
      default:
        return 'Deine Intuition spricht durch: Andere Menschen. Du hörst Wahrheit zwischen den Worten.';
    }
  }

  String _getCreativeChannels(int vibration, int year) {
    final channel = (vibration + year) % 8;
    switch (channel) {
      case 0:
        return 'Dein kreativer Kanal: Schreiben. Worte fließen durch dich – nutze sie!';
      case 1:
        return 'Dein kreativer Kanal: Musik. Klänge sind deine Sprache – sing, spiele!';
      case 2:
        return 'Dein kreativer Kanal: Bildende Kunst. Farben und Formen warten auf dich.';
      case 3:
        return 'Dein kreativer Kanal: Tanz/Bewegung. Dein Körper ist dein Ausdruck.';
      case 4:
        return 'Dein kreativer Kanal: Handwerk. Deine Hände erschaffen Schönheit.';
      case 5:
        return 'Dein kreativer Kanal: Lehren. Wissen weitergeben ist deine Kunst.';
      case 6:
        return 'Dein kreativer Kanal: Kochen/Alchemie. Du transformierst Zutaten in Magie.';
      default:
        return 'Dein kreativer Kanal: Gärtnern/Erschaffen. Du lässt Dinge wachsen.';
    }
  }

  String _getTimelineVision(int year, int lifePath) {
    return 'Dein persönliches Jahr ist $year, dein Lebensweg $lifePath – zusammen zeigen sie: Die kommenden 1-3 Jahre werden ${_getTimelinePrediction(year, lifePath)}. Bereite dich vor!';
  }

  String _getTimelinePrediction(int year, int lifePath) {
    final combined = year + lifePath;
    if (combined <= 5) {
      return 'eine Zeit der Konsolidierung – sammle Kraft, bereite vor';
    }
    if (combined <= 10) {
      return 'eine Zeit des Aufbruchs – große Veränderungen kommen';
    }
    if (combined <= 15) {
      return 'eine Zeit der Ernte – du wirst ernten, was du gesät hast';
    }
    return 'eine Zeit der Transformation – nichts wird so bleiben wie es ist';
  }

  String _getUpcomingLessons(int destiny, int soul) {
    final lesson = (destiny * 2 + soul * 3) % 7;
    switch (lesson) {
      case 0:
        return 'Die kommende Lektion: Vertrauen. Das Universum wird dich lehren, loszulassen und zu vertrauen.';
      case 1:
        return 'Die kommende Lektion: Selbstliebe. Du wirst lernen, dich selbst so zu lieben wie andere.';
      case 2:
        return 'Die kommende Lektion: Grenzen. Du wirst lernen, Nein zu sagen ohne Schuld.';
      case 3:
        return 'Die kommende Lektion: Authentizität. Die Maske fällt – du wirst DU sein.';
      case 4:
        return 'Die kommende Lektion: Geduld. Nicht alles kommt sofort – der Weg IST das Ziel.';
      case 5:
        return 'Die kommende Lektion: Mut. Du wirst aufgefordert, über deinen Schatten zu springen.';
      default:
        return 'Die kommende Lektion: Loslassen. Was nicht mehr dient, muss gehen.';
    }
  }

  String _getManifestationPath(int vibration, int expression) {
    final path = (vibration % 9) + (expression % 3);
    if (path <= 3) {
      return 'Dein Manifestations-Weg: Durch Taten. Was du erschaffen willst, musst du MACHEN.';
    }
    if (path <= 6) {
      return 'Dein Manifestations-Weg: Durch Gedanken. Visualisiere, und es wird Realität.';
    }
    if (path <= 9) {
      return 'Dein Manifestations-Weg: Durch Gefühle. Fühle es bereits, und es kommt.';
    }
    return 'Dein Manifestations-Weg: Durch Hingabe. Lass das Universum arbeiten, vertraue.';
  }

  String _getPeakExpression(int soul, int expression) {
    return 'Wenn du deine Seelen-Zahl $soul (${_getNumberQuality(soul)}) vollständig durch deine Ausdrucks-Zahl $expression (${_getNumberQuality(expression)}) lebst, entsteht Magie. Du wirst zu einem Kanal für höhere Kräfte.';
  }

  String _getFulfilledVision(int destiny, int lifePath) {
    return 'Deine erfüllte Vision: Schicksals-Zahl $destiny (${_getNumberQuality(destiny)}) trifft auf Lebensweg $lifePath (${_getNumberQuality(lifePath)}) – das ist deine höchste Manifestation. In dieser Version von dir ist alles möglich.';
  }

  String _getEvolutionPath(int soul, int year) {
    final next = (soul + year) % 9 + 1;
    return 'Dein Evolutions-Pfad führt dich von Seelen-Zahl $soul zu ${_getNumberQuality(next)} – das ist deine nächste Stufe. Jedes Jahr, jede Erfahrung bringt dich dieser Version näher.';
  }

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 1: INTERAKTIVER NAME-RECHNER
  // ═══════════════════════════════════════════════════════════

  final TextEditingController _calculatorController = TextEditingController();
  String _calcName = '';
  int _calcHebrew = 0;
  int _calcLatin = 0;
  int _calcEnglish = 0;
  int _calcPythagorean = 0;
  List<Map<String, dynamic>> _calculationHistory = [];

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 2: NAMENS-KOMPATIBILITÄT
  // ═══════════════════════════════════════════════════════════

  final TextEditingController _name1Controller = TextEditingController();
  final TextEditingController _name2Controller = TextEditingController();
  int _compatibilityScore = 0;
  Map<String, dynamic>? _compatibilityDetails;
  // ignore: unused_field
  List<Map<String, dynamic>> _compatibilityHistory = [];

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 4: NAMENS-ALTERNATIVE EXPLORER
  // ═══════════════════════════════════════════════════════════

  Widget _buildNameVariantsTab() {
    if (_profile == null) {
      return const Center(
          child: Text('Profil erforderlich',
              style: TextStyle(color: Colors.white)));
    }

    // 🔥 ECHTE VARIANTEN mit echten Gematria-Berechnungen
    final firstName = _profile!.firstName;
    final lastName = _profile!.lastName;
    final fullName = '$firstName $lastName'.trim();
    final initials = [firstName.trim(), lastName.trim()]
        .where((n) => n.isNotEmpty)
        .map((n) => n[0])
        .toList();

    final variants = [
      {
        'label': 'Voller Name',
        'name': fullName,
        'hebrew': GematriaEngine.calculateHebrewGematria(fullName),
        'latin': GematriaEngine.calculateLatinGematria(fullName),
        'soul': GematriaEngine.calculateReducedGematria(fullName),
        'icon': '👤',
      },
      {
        'label': 'Nur Vorname',
        'name': firstName,
        'hebrew': GematriaEngine.calculateHebrewGematria(firstName),
        'latin': GematriaEngine.calculateLatinGematria(firstName),
        'soul': GematriaEngine.calculateReducedGematria(firstName),
        'icon': '✨',
      },
      {
        'label': 'Nur Nachname',
        'name': lastName,
        'hebrew': GematriaEngine.calculateHebrewGematria(lastName),
        'latin': GematriaEngine.calculateLatinGematria(lastName),
        'soul': GematriaEngine.calculateReducedGematria(lastName),
        'icon': '🏛️',
      },
      {
        'label': 'Umgekehrte Reihenfolge',
        'name': '$lastName $firstName',
        'hebrew':
            GematriaEngine.calculateHebrewGematria('$lastName $firstName'),
        'latin': GematriaEngine.calculateLatinGematria('$lastName $firstName'),
        'soul': GematriaEngine.calculateReducedGematria('$lastName $firstName'),
        'icon': '🔄',
      },
      {
        'label': 'Initialen',
        'name': initials.map((i) => '$i.').join(),
        'hebrew': GematriaEngine.calculateHebrewGematria(initials.join()),
        'latin': GematriaEngine.calculateLatinGematria(initials.join()),
        'soul': GematriaEngine.calculateReducedGematria(initials.join()),
        'icon': '🔤',
      },
      {
        'label': 'Ohne Vokale',
        'name': _removeVowels(fullName),
        'hebrew':
            GematriaEngine.calculateHebrewGematria(_removeVowels(fullName)),
        'latin': GematriaEngine.calculateLatinGematria(_removeVowels(fullName)),
        'soul':
            GematriaEngine.calculateReducedGematria(_removeVowels(fullName)),
        'icon': '🔇',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('🔤 NAMENS-VARIANTEN',
              'Verschiedene Schreibweisen & ihre Energie'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF1E1E1E).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
            ),
            child: const Text(
              '💡 TIPP: Verschiedene Namens-Varianten tragen verschiedene Energien. Finde heraus, welche Schreibweise am besten zu deiner aktuellen Lebensphase passt!',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...variants.map((variant) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildVariantCard(
                  variant['icon'] as String,
                  variant['label'] as String,
                  variant['name'] as String,
                  variant['hebrew'] as int,
                  variant['latin'] as int,
                  variant['soul'] as int,
                ),
              )),
        ],
      ),
    );
  }

  String _removeVowels(String text) {
    return text
        .split('')
        .where((ch) => !RegExp('^[AEIOU]').hasMatch(normalizeLetters(ch)))
        .join();
  }

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 5: ZEITBASIERTE GEMATRIA
  // ═══════════════════════════════════════════════════════════

  DateTime _selectedDate = DateTime.now();

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 6: GEHEIME BOTSCHAFTEN ENCODER
  // ═══════════════════════════════════════════════════════════

  final TextEditingController _encoderController = TextEditingController();
  String _encodedMessage = '';

  String _encodeMessage(String message) {
    if (message.isEmpty) return '';

    final words = message.split(' ');
    final encoded = words.map((word) {
      return GematriaEngine.calculateLatinGematria(word).toString();
    }).join('-');

    return encoded;
  }

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 7: ZAHLEN-BEDEUTUNGS-LEXIKON
  // ═══════════════════════════════════════════════════════════

  Widget _buildLexiconTab() {
    final importantNumbers = [
      {
        'number': 1,
        'meaning': 'Anfang, Führung, Unabhängigkeit',
        'icon': '1️⃣'
      },
      {
        'number': 2,
        'meaning': 'Balance, Partnerschaft, Diplomatie',
        'icon': '2️⃣'
      },
      {'number': 3, 'meaning': 'Kreativität, Ausdruck, Freude', 'icon': '3️⃣'},
      {'number': 4, 'meaning': 'Stabilität, Ordnung, Struktur', 'icon': '4️⃣'},
      {
        'number': 5,
        'meaning': 'Freiheit, Abenteuer, Veränderung',
        'icon': '5️⃣'
      },
      {
        'number': 6,
        'meaning': 'Harmonie, Familie, Verantwortung',
        'icon': '6️⃣'
      },
      {
        'number': 7,
        'meaning': 'Spiritualität, Weisheit, Innenschau',
        'icon': '7️⃣'
      },
      {'number': 8, 'meaning': 'Macht, Erfolg, Manifestation', 'icon': '8️⃣'},
      {
        'number': 9,
        'meaning': 'Vollendung, Humanität, Erleuchtung',
        'icon': '9️⃣'
      },
      {
        'number': 11,
        'meaning': 'Meisterzahl: Intuition, Erleuchtung',
        'icon': '🔯'
      },
      {
        'number': 22,
        'meaning': 'Meisterzahl: Meister-Baumeister',
        'icon': '🏗️'
      },
      {'number': 33, 'meaning': 'Meisterzahl: Meister-Lehrer', 'icon': '📚'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              '📖 ZAHLEN-LEXIKON', 'Bedeutungen wichtiger Zahlen'),
          const SizedBox(height: 20),
          ...importantNumbers.map((numItem) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildLexiconCard(
                  numItem['number'] as int,
                  numItem['meaning'] as String,
                  numItem['icon'] as String,
                ),
              )),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 8: NAMENS-CHARTS & STATISTIKEN
  // ═══════════════════════════════════════════════════════════

  Widget _buildChartsTab() {
    if (_profile == null) {
      return const Center(
          child: Text('Profil erforderlich',
              style: TextStyle(color: Colors.white)));
    }

    final fullName = '${_profile!.firstName} ${_profile!.lastName}';
    final letterFreq = GematriaEngine.calculateLetterFrequency(fullName);
    final sortedLetters = letterFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              '📊 NAMENS-STATISTIK', 'Analyse deiner Buchstaben'),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF673AB7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BUCHSTABEN-HÄUFIGKEIT',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...sortedLetters.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: WBBoxDecoration(
                              world: WBWorld.energie,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF673AB7), Color(0xFFE91E63)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Stack(
                              children: [
                                Container(
                                  height: 30,
                                  decoration: WBBoxDecoration(
                                    world: WBWorld.energie,
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                Container(
                                  height: 30,
                                  width: (entry.value /
                                          sortedLetters.first.value *
                                          200)
                                      .clamp(0, 200),
                                  decoration: WBBoxDecoration(
                                    world: WBWorld.energie,
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF673AB7),
                                        Color(0xFFE91E63)
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${entry.value}x',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 9: GEMATRIA TAGEBUCH (VOLLSTÄNDIG)
  // ═══════════════════════════════════════════════════════════

  void _loadJournalEntries() {
    try {
      final box = StorageService().getBoxSync('gematria_journal');
      final entries =
          box.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      entries.sort((a, b) =>
          (b['timestamp'] as String).compareTo(a['timestamp'] as String));
      setState(() {
        _journalEntries = entries;
      });
    } catch (e) {
      // Box doesn't exist yet - will be created on first save
    }
  }

  String _getMoodEmoji(String mood) {
    switch (mood) {
      case 'Glücklich':
        return '😊';
      case 'Neutral':
        return '😌';
      case 'Traurig':
        return '😔';
      case 'Wütend':
        return '😠';
      case 'Ängstlich':
        return '😰';
      case 'Liebevoll':
        return '🥰';
      default:
        return '😌';
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🆕 FEATURE 10: COMMUNITY-FEATURES (VOLLSTÄNDIG - ECHTE DATEN)
  // ═══════════════════════════════════════════════════════════

  Future<void> _loadCommunityData() async {
    try {
      // Statistik aus den Daten auf diesem Gerät (Hive)

      // 1. Gesamte Nutzer aus allen Profilen
      int totalUsers = 0;
      try {
        final energieBox = await StorageService().getBox('energie_profile');
        final materieBox = await StorageService().getBox('materie_profile');
        totalUsers = energieBox.length + materieBox.length;
      } catch (e) {
        totalUsers = 1; // Mindestens der aktuelle Nutzer
      }

      // 2. Gesamte Berechnungen aus Journal + Calculator History
      int totalCalculations = 0;
      try {
        final journalBox = await StorageService().getBox('gematria_journal');
        totalCalculations += journalBox.length;

        // Zähle auch gespeicherte Berechnungen
        final calculatorBox =
            await StorageService().getBox('gematria_calculations');
        totalCalculations += calculatorBox.length;
      } catch (e) {
        totalCalculations = _journalEntries.length;
      }

      // 3. Beliebteste Zahl aus allen Berechnungen
      int mostPopularNumber = 0; // 0 = noch keine Einträge
      try {
        final journalBox = await StorageService().getBox('gematria_journal');
        final numberFrequency = <int, int>{};

        for (final entry in journalBox.values) {
          final vibration = entry['totalVibration'] as int? ?? 0;
          final reduced = _reduceToSingleDigit(vibration);
          numberFrequency[reduced] = (numberFrequency[reduced] ?? 0) + 1;
        }

        if (numberFrequency.isNotEmpty) {
          mostPopularNumber = numberFrequency.entries
              .reduce((a, b) => a.value > b.value ? a : b)
              .key;
        }
      } catch (e) {
        // Keep default
      }

      // 4. Durchschnitts-Schwingung aus allen Einträgen
      int averageVibration = 0;
      try {
        final journalBox = await StorageService().getBox('gematria_journal');
        if (journalBox.isNotEmpty) {
          int sum = 0;
          for (final entry in journalBox.values) {
            sum += entry['totalVibration'] as int? ?? 0;
          }
          averageVibration = (sum / journalBox.length).round();
        }
      } catch (e) {
        averageVibration = 0;
      }

      // 5. Lade echte Shares aus Cloudflare API
      List<Map<String, dynamic>> realShares = [];
      try {
        // Lade Community Posts die Gematria enthalten
        final userContent = await CloudflareApiService().getUserContent(
          realm: 'energie',
          type: 'gematria',
          limit: 10,
        );

        for (final content in userContent) {
          realShares.add({
            'user': content['username'] ?? 'Anonym',
            'nameValue': content['gematria_value'] ?? 0,
            'soulNumber': content['soul_number'] ?? 0,
            'timestamp': _formatTimestamp(content['created_at']),
            'insight': content['message'] ?? '',
          });
        }
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Geteilte Beiträge nicht ladbar: $e');
      }

      if (!mounted) return;
      setState(() {
        _globalStats = {
          'totalUsers': totalUsers,
          'totalCalculations': totalCalculations,
          'mostPopularNumber': mostPopularNumber,
          'averageVibration': averageVibration,
        };
        _recentShares = realShares;
      });

      if (kDebugMode) {
        debugPrint('📊 STATISTIK AUF DIESEM GERÄT:');
        debugPrint('   Total Users: $totalUsers');
        debugPrint('   Total Calculations: $totalCalculations');
        debugPrint('   Most Popular: $mostPopularNumber');
        debugPrint('   Average Vibration: $averageVibration');
        debugPrint('   Shares: ${realShares.length}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error loading community data: $e');

      // Minimaler Fallback mit eigenen Daten
      if (!mounted) return;
      setState(() {
        _globalStats = {
          'totalUsers': 1,
          'totalCalculations': _journalEntries.length,
          'mostPopularNumber': 0,
          'averageVibration': 0,
        };
        _recentShares = [];
      });
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Kürzlich';

    try {
      final date = timestamp is String
          ? DateTime.parse(timestamp)
          : timestamp as DateTime;
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 60) return 'vor ${diff.inMinutes} Min.';
      if (diff.inHours < 24) return 'vor ${diff.inHours} Std.';
      if (diff.inDays < 7)
        return diff.inDays == 1 ? 'vor 1 Tag' : 'vor ${diff.inDays} Tagen';
      final weeks = (diff.inDays / 7).floor();
      return weeks == 1 ? 'vor 1 Woche' : 'vor $weeks Wochen';
    } catch (e) {
      return 'Kürzlich';
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔧 HELPER: CALCULATION HISTORY MANAGEMENT
  // ═══════════════════════════════════════════════════════════

  Future<void> _loadCalculationHistory() async {
    try {
      final box = await StorageService().getBox('gematria_calculations');
      final entries = box.values.toList();

      // Sort by timestamp descending and take last 10
      entries.sort((a, b) {
        final timeA = a['timestamp'] as String? ?? '';
        final timeB = b['timestamp'] as String? ?? '';
        return timeB.compareTo(timeA);
      });

      setState(() {
        _calculationHistory =
            entries.take(10).toList().cast<Map<String, dynamic>>();
      });
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error loading calculation history: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔧 HELPER: COMPATIBILITY MANAGEMENT (REAL DATA)
  // ═══════════════════════════════════════════════════════════

  Future<void> _loadCompatibilityHistory() async {
    try {
      final box = await StorageService().getBox('compatibility_analyses');
      final entries = box.values.toList();

      entries.sort((a, b) {
        final timeA = a['timestamp'] as int? ?? 0;
        final timeB = b['timestamp'] as int? ?? 0;
        return timeB.compareTo(timeA);
      });

      setState(() {
        _compatibilityHistory =
            entries.take(10).toList().cast<Map<String, dynamic>>();
      });
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error loading compatibility history: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // HELPER WIDGETS
  // ═══════════════════════════════════════════════════════════

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13,
          ),
        ),
      ],
    );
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
