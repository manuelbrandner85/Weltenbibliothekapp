import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/gamification_service.dart';
import '../../services/wb_gender_store.dart';
import '../../widgets/live/wb_call_avatar.dart';
import '../../widgets/wb/wb_remote_picture.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
// ═══════════════════════════════════════════════════════════════════════════
// AVATAR SCREEN — AUFGABE 8A
// Zeigt die eigene Statue, die mit jeder der 5 Stufen heller wird,
// Weltbalance-Balken, ausgerüstete Artefakte und bearbeitbaren Titel.
// ═══════════════════════════════════════════════════════════════════════════

// ── WELTFARBEN ───────────────────────────────────────────────────────────

const Color _kMaterie = Color(0xFFE53935);
const Color _kEnergie = Color(0xFF7C4DFF);
const Color _kVorhang = Color(0xFFEBBE3A);
const Color _kUrsprung = Color(0xFF00E9BB);
const Color _kBg = Color(0xFF100E0C);
const Color _kSurface = Color(0xFF201B18);
const Color _kTextMuted = Color(0xFF9CA3AF);

// ── EVOLUTIONSSTUFE ──────────────────────────────────────────────────────

/// Berechnet die Evolutionsstufe aus Gesamt-XP über alle Welten.
int _stageFromXp(int totalXp) {
  if (totalXp < 500) return 1;
  if (totalXp < 1500) return 2;
  if (totalXp < 3000) return 3;
  if (totalXp < 5000) return 4;
  return 5;
}

String _stageName(int stage) {
  switch (stage) {
    case 1:
      return 'Suchender';
    case 2:
      return 'Erwachender';
    case 3:
      return 'Wissender';
    case 4:
      return 'Meister';
    default:
      return 'Erleuchteter';
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AVATAR SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class AvatarScreen extends StatefulWidget {
  const AvatarScreen({super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen>
    with SingleTickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────────
  late final AnimationController _animController;
  final GamificationService _gamification = GamificationService();

  bool _loading = true;
  int _totalXp = 0;
  Map<String, double> _worldBalances = {
    'materie': 0,
    'energie': 0,
    'vorhang': 0,
    'ursprung': 0,
  };
  List<String> _equippedArtifacts = [];
  String _customTitle = '';
  final TextEditingController _titleController = TextEditingController();
  bool _editingTitle = false;
  WbGender _gender = WbGender.none;
  String _userKey = '';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animController.stop();
    } else if (!_animController.isAnimating) {
      _animController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  // ── Daten laden ─────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    try {
      // XP aus GamificationService (synchron aus Cache)
      final int matXp = _gamification.getProgress('materie').totalXp;
      final int engXp = _gamification.getProgress('energie').totalXp;
      final int noirXp = _gamification.getProgress('noir').totalXp;
      final int genesisXp = _gamification.getProgress('genesis').totalXp;
      final int total = matXp + engXp + noirXp + genesisXp;

      // Normierte Weltbalance (Anteil 0.0–1.0 relativ zum Maximum)
      final int maxWorld =
          [matXp, engXp, noirXp, genesisXp].fold(1, (a, b) => a > b ? a : b);
      final Map<String, double> balances = {
        'materie': matXp / maxWorld,
        'energie': engXp / maxWorld,
        'vorhang': noirXp / maxWorld,
        'ursprung': genesisXp / maxWorld,
      };

      // Artefakte aus GamificationService
      final List<UserArtifact> artifacts =
          await _gamification.getUserArtifacts();
      final List<String> equipped = artifacts
          .where((a) => a.isEquipped)
          .map((a) => '${a.artifact.iconEmoji} ${a.artifact.nameDe}')
          .toList();

      final gender = await WbGenderStore.load();
      String userKey = '';

      // user_avatar aus Supabase
      String customTitle = '';
      try {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId != null) {
          userKey = userId;
          final row = await Supabase.instance.client
              .from('user_avatar')
              .select('custom_title')
              .eq('user_id', userId)
              .maybeSingle();
          if (row != null) {
            customTitle = (row['custom_title'] as String?) ?? '';
          }
        }
      } catch (_) {
        // Tabelle existiert ggf. noch nicht — graceful degradation
      }

      if (!mounted) return;
      setState(() {
        _totalXp = total;
        _worldBalances = balances;
        _equippedArtifacts = equipped;
        _gender = gender;
        _userKey = userKey;
        _customTitle = customTitle;
        _titleController.text = customTitle;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  // ── Titel speichern ──────────────────────────────────────────────────────

  Future<void> _saveTitle(String newTitle) async {
    setState(() {
      _customTitle = newTitle;
      _editingTitle = false;
    });
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await Supabase.instance.client.from('user_avatar').upsert({
        'user_id': userId,
        'custom_title': newTitle,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
    } catch (_) {
      // Silent — lokaler State ist bereits aktualisiert
    }
  }

  // ── UI ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final int stage = _stageFromXp(_totalXp);
    return WBScaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: _kBg,
        foregroundColor: Colors.white,
        title: const Text(
          'Mein Avatar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: _loading
          ? const WBLoading()
          : RefreshIndicator(
              onRefresh: _loadData,
              color: _kEnergie,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    // ── Avatar Widget ──────────────────────────────────────
                    _AvatarDisplay(
                      stage: stage,
                      animController: _animController,
                      world: _strongestWorld(_worldBalances),
                      gender: _gender,
                      userKey: _userKey,
                    ),
                    const SizedBox(height: 16),

                    // ── Evolutionsstufe ────────────────────────────────────
                    _StageIndicator(stage: stage, totalXp: _totalXp),
                    const SizedBox(height: 20),

                    // ── Benutzerdefinierter Titel ──────────────────────────
                    _CustomTitleField(
                      customTitle: _customTitle,
                      editing: _editingTitle,
                      controller: _titleController,
                      onEdit: () => setState(() => _editingTitle = true),
                      onSave: _saveTitle,
                      onCancel: () {
                        _titleController.text = _customTitle;
                        setState(() => _editingTitle = false);
                      },
                    ),
                    const SizedBox(height: 20),

                    // ── Weltbalance-Balken ─────────────────────────────────
                    _WorldBalanceBars(balances: _worldBalances),
                    const SizedBox(height: 20),

                    // ── Ausgerüstete Artefakte ─────────────────────────────
                    _EquippedArtifacts(artifacts: _equippedArtifacts),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AVATAR DISPLAY: photographed statue of the strongest world
// ═══════════════════════════════════════════════════════════════════════════

/// World with the most XP, Materie while there is none yet.
String _strongestWorld(Map<String, double> balances) {
  var best = 'materie';
  for (final e in balances.entries) {
    if (e.value > (balances[best] ?? 0)) best = e.key;
  }
  return best;
}

class _AvatarDisplay extends StatelessWidget {
  const _AvatarDisplay({
    required this.stage,
    required this.animController,
    required this.world,
    required this.gender,
    required this.userKey,
  });

  final int stage;
  final AnimationController animController;
  final String world;
  final WbGender gender;
  final String userKey;

  @override
  Widget build(BuildContext context) {
    final accent = _stageAccentColor(stage);
    // Every stage puts more light on the statue.
    final light = const [0.5, 0.64, 0.78, 0.9, 1.0][stage - 1];
    return Container(
      width: double.infinity,
      height: 300,
      clipBehavior: Clip.antiAlias,
      decoration: WBBoxDecoration(
        // The statues are photographed in front of black.
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withAlpha(77), width: 1.5),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Color.lerp(Colors.black, Colors.white, light)!,
                BlendMode.modulate,
              ),
              child: WBRemotePicture(
                wbCallAvatarAsset(world, userKey, gender),
                width: 300,
                height: 300,
                semanticLabel: 'Deine Statue, Stufe $stage, '
                    '${_stageName(stage)}',
                fallback: const SizedBox.square(dimension: 300),
              ),
            ),
          ),
          // Warm light from above that breathes, stronger with each stage.
          IgnorePointer(
            child: FadeTransition(
              opacity: Tween(begin: 0.55, end: 1.0).animate(animController),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -1.1),
                    radius: 1.1,
                    colors: [
                      accent.withValues(alpha: 0.06 * stage),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _stageAccentColor(int stage) {
    switch (stage) {
      case 1:
        return Colors.grey;
      case 2:
        return _kMaterie;
      case 3:
        return _kEnergie;
      case 4:
        return _kVorhang;
      default:
        return _kUrsprung;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// STUFEN-INDIKATOR
// ═══════════════════════════════════════════════════════════════════════════

class _StageIndicator extends StatelessWidget {
  const _StageIndicator({required this.stage, required this.totalXp});

  final int stage;
  final int totalXp;

  @override
  Widget build(BuildContext context) {
    const List<int> stageBoundaries = [0, 500, 1500, 3000, 5000];
    final int nextThreshold =
        stage < 5 ? stageBoundaries[stage] : totalXp; // Stufe 5 = max
    final int prevThreshold = stageBoundaries[stage - 1];
    final double stageProgress = stage < 5
        ? ((totalXp - prevThreshold) / (nextThreshold - prevThreshold))
            .clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: WBBoxDecoration(
                  color: _stageColor(stage).withAlpha(40),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _stageColor(stage).withAlpha(120)),
                ),
                child: Text(
                  '$stage',
                  style: TextStyle(
                    color: _stageColor(stage),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stufe $stage — ${_stageName(stage)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '$totalXp XP gesamt',
                    style: TextStyle(
                      color: const Color(0xFF8F949E),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Fortschrittsbalken zur nächsten Stufe
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: stageProgress,
              minHeight: 6,
              backgroundColor: Colors.white.withAlpha(20),
              valueColor: AlwaysStoppedAnimation<Color>(_stageColor(stage)),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stage < 5
                    ? 'Nächste Stufe: ${stageBoundaries[stage]} XP'
                    : 'Höchste Stufe erreicht',
                style: TextStyle(color: const Color(0xFF8F949E), fontSize: 14),
              ),
              if (stage < 5)
                Text(
                  '${nextThreshold - totalXp} XP fehlen',
                  style:
                      TextStyle(color: const Color(0xFF8F949E), fontSize: 14),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static Color _stageColor(int stage) {
    switch (stage) {
      case 1:
        return Colors.grey;
      case 2:
        return _kMaterie;
      case 3:
        return _kEnergie;
      case 4:
        return _kVorhang;
      default:
        return _kUrsprung;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// BENUTZERDEFINIERTER TITEL
// ═══════════════════════════════════════════════════════════════════════════

class _CustomTitleField extends StatelessWidget {
  const _CustomTitleField({
    required this.customTitle,
    required this.editing,
    required this.controller,
    required this.onEdit,
    required this.onSave,
    required this.onCancel,
  });

  final String customTitle;
  final bool editing;
  final TextEditingController controller;
  final VoidCallback onEdit;
  final ValueChanged<String> onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Persönlicher Titel',
            style: TextStyle(
                color: const Color(0xFF8F949E),
                fontSize: 14,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          if (editing)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Dein persönlicher Titel…',
                      hintStyle: TextStyle(
                          color: const Color(0xFF8F949E), fontSize: 14),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      filled: true,
                      fillColor: Colors.white.withAlpha(10),
                      border: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: _kEnergie.withAlpha(120)),
                      ),
                      focusedBorder: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _kEnergie),
                      ),
                    ),
                    onSubmitted: onSave,
                    maxLength: 40,
                    buildCounter: (_,
                            {required currentLength,
                            required isFocused,
                            maxLength}) =>
                        Text(
                      '$currentLength/$maxLength',
                      style: TextStyle(
                          color: const Color(0xFF8F949E), fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => onSave(controller.text.trim()),
                  icon: const Icon(Icons.check_rounded, color: _kUrsprung),
                  tooltip: 'Speichern',
                ),
                IconButton(
                  onPressed: onCancel,
                  icon:
                      Icon(Icons.close_rounded, color: const Color(0xFF8F949E)),
                  tooltip: 'Abbrechen',
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: Text(
                    customTitle.isEmpty ? 'Kein Titel gesetzt' : customTitle,
                    style: TextStyle(
                      color: customTitle.isEmpty ? _kTextMuted : Colors.white,
                      fontSize: 16,
                      fontStyle: customTitle.isEmpty
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: WBBoxDecoration(
                      color: _kEnergie.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kEnergie.withAlpha(80)),
                    ),
                    child: const Text(
                      'Bearbeiten',
                      style: TextStyle(
                          color: const Color(0xFF9B78FF), fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// WELTBALANCE-BALKEN
// ═══════════════════════════════════════════════════════════════════════════

class _WorldBalanceBars extends StatelessWidget {
  const _WorldBalanceBars({
    required this.balances,
  });

  final Map<String, double> balances;

  @override
  Widget build(BuildContext context) {
    const List<MapEntry<String, Color>> worlds = [
      MapEntry('materie', _kMaterie),
      MapEntry('energie', _kEnergie),
      MapEntry('vorhang', _kVorhang),
      MapEntry('ursprung', _kUrsprung),
    ];
    const Map<String, String> labels = {
      'materie': 'Materie',
      'energie': 'Energie',
      'vorhang': 'Vorhang',
      'ursprung': 'Ursprung',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weltbalance',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'XP-Verteilung über alle Welten',
            style: TextStyle(color: const Color(0xFF8F949E), fontSize: 14),
          ),
          const SizedBox(height: 14),
          ...worlds.map((entry) {
            final double value = (balances[entry.key] ?? 0.0).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        labels[entry.key] ?? entry.key,
                        style: TextStyle(
                          color: entry.value,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${(value * 100).round()}%',
                        style: TextStyle(
                            color: const Color(0xFF8F949E), fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: Colors.white.withAlpha(15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                          entry.value.withAlpha(220)),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AUSGERÜSTETE ARTEFAKTE
// ═══════════════════════════════════════════════════════════════════════════

class _EquippedArtifacts extends StatelessWidget {
  const _EquippedArtifacts({required this.artifacts});

  final List<String> artifacts;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ausgerüstete Artefakte',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          if (artifacts.isEmpty)
            Text(
              'Keine Artefakte ausgerüstet',
              style: TextStyle(
                  color: const Color(0xFF8F949E),
                  fontSize: 14,
                  fontStyle: FontStyle.italic),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: artifacts
                  .map(
                    (name) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: WBBoxDecoration(
                        color: _kVorhang.withAlpha(25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _kVorhang.withAlpha(80)),
                      ),
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}
