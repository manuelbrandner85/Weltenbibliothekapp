// Biorhythmus zu zweit: die drei Wellen von zwei Menschen heute.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/spirit_pair.dart';
import '../../../services/spirit_people.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';

class BiorhythmCompatibilityScreen extends StatefulWidget {
  const BiorhythmCompatibilityScreen({super.key, this.other});

  /// Fills person B; person A is the profile.
  final SpiritPerson? other;

  @override
  State<BiorhythmCompatibilityScreen> createState() =>
      _BiorhythmCompatibilityScreenState();
}

class _BiorhythmCompatibilityScreenState
    extends State<BiorhythmCompatibilityScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);
  static const _accent = Color(0xFF9E38FF);

  DateTime? _birthA;
  late DateTime? _birthB = widget.other?.birthDate;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final me = spiritMe(await StorageService().loadEnergieProfile());
    if (me == null || !mounted || _birthA != null) return;
    setState(() => _birthA = me.birthDate);
  }

  Future<void> _pick(bool a) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (a ? _birthA : _birthB) ?? DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: _accent, surface: _surface),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => a ? _birthA = picked : _birthB = picked);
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
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent,
        title: const Text('Biorhythmus zu zweit'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                  colors: [_accent.withValues(alpha: 0.4), _surface]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'So stehen eure Wellen heute: Körper (23 Tage), Gefühl (28 Tage) '
              'und Geist (33 Tage).',
              style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
            ),
          ),
          const SizedBox(height: 18),
          _personPicker('Person A', _birthA, () => _pick(true)),
          SpiritPersonButton(
              onPicked: (p) => setState(() => _birthA = p.birthDate)),
          const SizedBox(height: 12),
          _personPicker('Person B', _birthB, () => _pick(false)),
          SpiritPersonButton(
              onPicked: (p) => setState(() => _birthB = p.birthDate)),
          const SizedBox(height: 24),
          if (_birthA != null && _birthB != null) _buildResult(),
        ],
      ),
    );
  }

  Widget _personPicker(String title, DateTime? d, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accent.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          const Icon(Icons.calendar_today, color: Color(0xFF299C90)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                Text(
                  d == null
                      ? 'Geburtsdatum wählen'
                      : '${d.day}.${d.month}.${d.year}',
                  style: TextStyle(
                      color: d == null ? Colors.white54 : Colors.white,
                      fontSize: 14),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white54),
        ]),
      ),
    );
  }

  Widget _buildResult() {
    final day = pairDayTexts[pairDay(_birthA!, _birthB!, DateTime.now())]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cycleCard('Körper', 23, const [
          'Ihr habt beide eher viel Kraft. Gut, um etwas zu unternehmen.',
          'Ihr seid beide eher müde. Plant heute wenig.',
          'Einer hat mehr Kraft als der andere. Sprecht euer Tempo ab.',
        ]),
        const SizedBox(height: 10),
        _cycleCard('Gefühl', 28, const [
          'Ihr seid beide eher offen und zugewandt.',
          'Ihr seid beide eher empfindlich. Seid heute besonders freundlich.',
          'Eure Stimmungen sind verschieden. Nehmt es nicht persönlich.',
        ]),
        const SizedBox(height: 10),
        _cycleCard('Geist', 33, const [
          'Ihr könnt beide eher klar denken. Gut, um etwas zu planen.',
          'Kopfarbeit fällt euch beiden eher schwer. Große Fragen haben Zeit.',
          'Einer ist heute wacher im Kopf. Erklärt euch Dinge in Ruhe.',
        ]),
        const SizedBox(height: 18),
        SpiritForYou(
          meaning: day.$2,
          today: day.$3,
          question: day.$4,
          source: 'Biorhythmus zu zweit',
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Text(
            'Die Idee stammt von Wilhelm Fließ, um 1900. Wissenschaftlich '
            'belegt ist sie nicht. Nimm sie als Anlass, auf euch zu achten.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
        ),
      ],
    );
  }

  /// [texts]: both up, both down, one up and one down.
  Widget _cycleCard(String title, int period, List<String> texts) {
    final now = DateTime.now();
    final a = biorhythmWave(_birthA!, period, now);
    final b = biorhythmWave(_birthB!, period, now);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(texts[(a > 0) != (b > 0) ? 2 : (a > 0 ? 0 : 1)],
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, height: 1.4)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _waveBar('A', a)),
            const SizedBox(width: 12),
            Expanded(child: _waveBar('B', b)),
          ]),
        ],
      ),
    );
  }

  Widget _waveBar(String label, double value) {
    // value range -1..1, map to 0..1 for display
    final normalized = (value + 1) / 2;
    final color = value > 0.5
        ? const Color(0xFF66BB6A)
        : value > 0
            ? const Color(0xFFFFB300)
            : value > -0.5
                ? const Color(0xFFFB8C00)
                : const Color(0xFFE53935);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${biorhythmWord(value)}',
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
