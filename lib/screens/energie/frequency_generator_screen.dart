import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../data/spirit_practice.dart';
import '../../models/frequency_preset.dart';
import '../../services/haptic_service.dart';
import '../../services/practice_audio.dart';
import '../../services/spirit_praxis.dart';
import '../../services/tone_wav.dart';
import '../../utils/wb_toast.dart';
import '../../widgets/spirit_for_you.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/restriction_gate.dart';

/// 🎵 FREQUENCY GENERATOR - Heilende Klänge & Frequenzen
class FrequencyGeneratorScreen extends StatefulWidget {
  /// Optional: vorauswahl ueber Hz (z.B. aus Chakra-Scan kommend).
  final int? initialHz;
  const FrequencyGeneratorScreen({super.key, this.initialHz});

  @override
  State<FrequencyGeneratorScreen> createState() =>
      _FrequencyGeneratorScreenState();
}

class _FrequencyGeneratorScreenState extends State<FrequencyGeneratorScreen>
    with SingleTickerProviderStateMixin {
  String _selectedCategory = 'solfeggio';
  FrequencyPreset? _activePreset;
  bool _isPlaying = false;
  late AnimationController _pulseController;
  final TextEditingController _searchController = TextEditingController();
  List<FrequencyPreset> _filteredPresets = [];

  // Real audio player for Solfeggio frequencies
  final AudioPlayer _audioPlayer = AudioPlayer();
  static const double _volume = 0.7;
  final PracticeAudio _awake = PracticeAudio();
  int _request = 0;

  /// Minutes until the tone fades out by itself.
  static const _stops = [0, 5, 10, 20, 30];
  int _stopAfter = 0;
  PracticeClock? _clock;
  Timer? _ticker;

  /// Listening time for "Deine Praxis", saved when the page closes.
  DateTime? _hoerSeit;
  int _gehoertSekunden = 0;

  void _hoerZaehlen() {
    final seit = _hoerSeit;
    if (seit == null) return;
    _gehoertSekunden += DateTime.now().difference(seit).inSeconds;
    _hoerSeit = null;
  }

  @override
  void initState() {
    super.initState();
    _filteredPresets = FrequencyPreset.getByCategory(_selectedCategory);

    // v95: Wenn initialHz uebergeben wurde (z.B. aus Chakra-Scan),
    // suche ein passendes Preset und waehle es aus.
    final initHz = widget.initialHz;
    if (initHz != null) {
      final all = FrequencyPreset.getByCategory(_selectedCategory);
      final match = all.where((p) => p.frequency.round() == initHz);
      if (match.isNotEmpty) {
        _activePreset = match.first;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _playPreset(match.first);
        });
      }
    }

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _hoerZaehlen();
    if (_gehoertSekunden >= 60) {
      SpiritPraxis.eintragen(
        werkzeug: 'Frequenzen',
        minuten: (_gehoertSekunden / 60).round(),
      ).ignore();
    }
    _request++;
    _ticker?.cancel();
    _pulseController.dispose();
    _searchController.dispose();
    _audioPlayer.dispose();
    _awake.dispose();
    super.dispose();
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _searchController.clear();
      _filteredPresets = FrequencyPreset.getByCategory(category);
    });
    HapticService.selectionClick();
  }

  void _searchPresets(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredPresets = FrequencyPreset.getByCategory(_selectedCategory);
      } else {
        _filteredPresets = FrequencyPreset.searchByKeyword(query);
      }
    });
  }

  void _chooseGoal(FrequencyGoal goal) {
    final preset = FrequencyPreset.getById(goal.presetId)!;
    _selectCategory(preset.category);
    if (_activePreset?.id != preset.id || !_isPlaying) _playPreset(preset);
  }

  Source _sourceOf(FrequencyPreset preset) => switch (preset.category) {
        'binaural' =>
          BytesSource(binauralWav(preset.frequency), mimeType: 'audio/wav'),
        'planetary' =>
          AssetSource('audio/frequency_${preset.id.replaceAll('planet_', '')}_'
              '${(preset.frequency * 100).round()}.mp3'),
        _ => AssetSource('audio/frequency_${preset.frequency.round()}hz.mp3'),
      };

  Future<void> _playPreset(FrequencyPreset preset) async {
    if (_activePreset?.id == preset.id && _isPlaying) {
      await _pausePlayback();
      return;
    }
    _hoerZaehlen();
    final request = ++_request;
    setState(() {
      _activePreset = preset;
      _isPlaying = false;
    });
    HapticService.mediumImpact();
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      if (request != _request) return;
      await _audioPlayer.play(_sourceOf(preset));
      if (request != _request) return;
      _awake.begin();
      _hoerSeit = DateTime.now();
      setState(() => _isPlaying = true);
      _setStop(_stopAfter);
    } catch (_) {
      if (request != _request) return;
      _awake.hush();
      setState(() => _activePreset = null);
      WBToast.error(
          context, 'Der Ton konnte nicht geladen werden. Versuch es noch mal.');
    }
  }

  /// Starts the countdown anew.
  void _setStop(int minutes) {
    _ticker?.cancel();
    _audioPlayer.setVolume(_volume).ignore();
    setState(() {
      _stopAfter = minutes;
      _clock = minutes == 0 ? null : PracticeClock(Duration(minutes: minutes));
    });
    if (_isPlaying) _runClock();
  }

  void _runClock() {
    final clock = _clock;
    if (clock == null) return;
    clock.start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final left = clock.secondsLeft();
      if (left == 0) {
        _pausePlayback();
        _setStop(_stopAfter);
        return;
      }
      _audioPlayer.setVolume(fadedVolume(_volume, left)).ignore();
      setState(() {});
    });
  }

  Future<void> _pausePlayback() async {
    _hoerZaehlen();
    _request++;
    _ticker?.cancel();
    _awake.hush();
    setState(() {
      _clock?.pause();
      _isPlaying = false;
    });
    HapticService.lightImpact();
    await _audioPlayer.pause();
  }

  Future<void> _resumePlayback() async {
    _awake.begin();
    _hoerSeit = DateTime.now();
    setState(() => _isPlaying = true);
    _runClock();
    HapticService.lightImpact();
    await _audioPlayer.resume();
  }

  Future<void> _stopPlayback() async {
    _hoerZaehlen();
    _request++;
    _ticker?.cancel();
    _awake.hush();
    setState(() {
      _activePreset = null;
      _isPlaying = false;
      _clock = null;
    });
    HapticService.lightImpact();
    await _audioPlayer.stop();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'solfeggio':
        return const Color(0xFFAD22C5);
      case 'chakra':
        return const Color(0xFFE91E63);
      case 'planetary':
        return const Color(0xFF3F54CB);
      case 'binaural':
        return const Color(0xFF00D3ED);
      default:
        return const Color(0xFFAD22C5);
    }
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
      backgroundColor: const Color(0xFF0A0A0A),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _getCategoryColor(_selectedCategory).withValues(alpha: 0.2),
              const Color(0xFF0A0A0A),
              const Color(0xFF000000),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    _buildGoals(),
                    if (_activePreset != null) ...[
                      _buildActivePreset(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: _forYou(_activePreset!),
                      ),
                    ],
                    _buildSearchBar(),
                    const SizedBox(height: 12),
                    _buildCategoryTabs(),
                    const SizedBox(height: 16),
                    ..._buildPresets(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoals() {
    final active =
        frequencyGoals.indexWhere((g) => g.presetId == _activePreset?.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Wofür möchtest du etwas hören?',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          WBTabs(
            world: WBWorld.energie,
            labels: [for (final g in frequencyGoals) g.label],
            selected: active,
            onSelected: (i) => _chooseGoal(frequencyGoals[i]),
          ),
        ],
      ),
    );
  }

  Widget _forYou(FrequencyPreset preset) {
    final goals = frequencyGoals.where((g) => g.presetId == preset.id);
    final goal = goals.isEmpty ? null : goals.first;
    return SpiritForYou(
      meaning: '${goal?.habit ?? 'Du hörst gerade ${preset.name}.'} Ob dir der '
          'Ton guttut, merkst du am besten selbst. Ist er dir unangenehm, '
          'nimm einen anderen.',
      today: goal?.today ??
          'Hör fünf Minuten zu und achte darauf, wie sich dein Atem verändert.',
      question: 'Wie ging es dir vorher und wie geht es dir danach?',
      source: 'Frequenzen',
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Frequenz Generator',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Heilende Klänge & Frequenzen',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: 48,
                height: 48,
                decoration: WBCoinDecoration(Color(0xFF8552CB)),
                child: Center(
                  child: Icon(
                    _isPlaying ? Icons.music_note : Icons.music_off,
                    color: _isPlaying
                        ? _getCategoryColor(_selectedCategory)
                        : Colors.white54,
                    size: 24,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        onChanged: _searchPresets,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Suche nach Frequenz, Nutzen oder Keyword...',
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Leeren',
                  icon: const Icon(Icons.clear, color: Colors.white54),
                  onPressed: () {
                    _searchController.clear();
                    _searchPresets('');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.1),
          border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final categories = [
      {'id': 'solfeggio', 'label': 'Solfeggio', 'icon': '🎵'},
      {'id': 'chakra', 'label': 'Chakren', 'icon': '🧘'},
      {'id': 'planetary', 'label': 'Planeten', 'icon': '🪐'},
      {'id': 'binaural', 'label': 'Binaural', 'icon': '🎧'},
    ];

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isActive = _selectedCategory == category['id'];

          return GestureDetector(
            onTap: () => _selectCategory(category['id']!),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: isActive
                    ? LinearGradient(
                        colors: [
                          _getCategoryColor(category['id']!),
                          _getCategoryColor(category['id']!)
                              .withValues(alpha: 0.6),
                        ],
                      )
                    : null,
                color: isActive ? null : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isActive
                      ? _getCategoryColor(category['id']!)
                      : Colors.white.withValues(alpha: 0.1),
                  width: isActive ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  WBEmojiIcon(category['icon']!, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    category['label']!,
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.white54,
                      fontWeight:
                          isActive ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActivePreset() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            _getCategoryColor(_selectedCategory).withValues(alpha: 0.3),
            _getCategoryColor(_selectedCategory).withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getCategoryColor(_selectedCategory),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _getCategoryColor(_selectedCategory).withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: WBCoinDecoration(Color(0xFF8552CB)),
                child: Center(
                  child: WBEmojiIcon(_activePreset!.icon, size: 30),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _activePreset!.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_activePreset!.frequency.toStringAsFixed(2)} Hz',
                      style: TextStyle(
                        color: wbReadable(_getCategoryColor(_selectedCategory)),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle : Icons.play_circle,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: () {
                      if (_isPlaying) {
                        _pausePlayback();
                      } else if (_activePreset != null) {
                        _resumePlayback();
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Stopp',
                    icon: const Icon(
                      Icons.stop_circle,
                      color: Colors.red,
                      size: 40,
                    ),
                    onPressed: _stopPlayback,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _activePreset!.benefit,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          if (_activePreset!.category == 'binaural') ...[
            const SizedBox(height: 12),
            const Text(
              'Bitte mit Kopfhörern hören. Jedes Ohr bekommt einen eigenen '
              'Ton.',
              style: TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          Text(
            _clock == null
                ? 'Von selbst ausgehen'
                : 'Geht in ${clockText(_clock!.secondsLeft())} leise aus',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          WBTabs(
            world: WBWorld.energie,
            labels: [for (final m in _stops) m == 0 ? 'Nie' : '$m Min'],
            selected: _stops.indexOf(_stopAfter),
            onSelected: (i) => _setStop(_stops[i]),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPresets() {
    if (_filteredPresets.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nichts gefunden. Versuch es mit einem anderen Wort.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      ];
    }

    return [for (final preset in _filteredPresets) _presetTile(preset)];
  }

  Widget _presetTile(FrequencyPreset preset) {
    final isActive = _activePreset?.id == preset.id;

    return GestureDetector(
      onTap: () => _playPreset(preset),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: isActive
              ? LinearGradient(
                  colors: [
                    _getCategoryColor(preset.category).withValues(alpha: 0.2),
                    _getCategoryColor(preset.category).withValues(alpha: 0.1),
                  ],
                )
              : null,
          color: isActive ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? _getCategoryColor(preset.category)
                : Colors.white.withValues(alpha: 0.1),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: WBCoinDecoration(Color(0xFF8552CB)),
              child: Center(
                child: WBEmojiIcon(preset.icon, size: 24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preset.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preset.description,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
                  ),
                  if (preset.chakra case final chakra?) ...[
                    const SizedBox(height: 4),
                    Text(
                      chakra,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    preset.benefit,
                    style: TextStyle(
                      color: wbReadable(_getCategoryColor(preset.category))
                          .withValues(alpha: 0.8),
                      fontSize: 14,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                Text(
                  '${preset.frequency.toStringAsFixed(preset.frequency < 100 ? 1 : 0)} Hz',
                  style: TextStyle(
                    color: wbReadable(_getCategoryColor(preset.category)),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isActive && _isPlaying)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getCategoryColor(preset.category),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
