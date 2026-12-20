// Beziehungs-Numerologie: Lebenszahl, Seelenzahl und Ausdruckszahl von zwei
// Menschen, je mit einer Frage an beide.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/screens/energie/spirit_people_screen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/spirit_pair.dart';
import '../../../services/spirit_people.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';

class RelationshipNumerologyScreen extends StatefulWidget {
  const RelationshipNumerologyScreen({super.key, this.other});

  /// Fills person B; person A is the profile.
  final SpiritPerson? other;

  @override
  State<RelationshipNumerologyScreen> createState() =>
      _RelationshipNumerologyScreenState();
}

class _RelationshipNumerologyScreenState
    extends State<RelationshipNumerologyScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);
  static const _accent = Color(0xFF9E38FF);

  // Person A
  final _aFirst = TextEditingController();
  final _aLast = TextEditingController();
  DateTime? _aBirth;
  // Person B
  final _bFirst = TextEditingController();
  final _bLast = TextEditingController();
  DateTime? _bBirth;

  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final b = widget.other;
    if (b != null) {
      _bFirst.text = b.firstName;
      _bLast.text = b.lastName;
      _bBirth = b.birthDate;
    }
    _prefill();
  }

  Future<void> _prefill() async {
    final me = spiritMe(await StorageService().loadEnergieProfile());
    if (me == null || !mounted || _aBirth != null || _aFirst.text.isNotEmpty) {
      return;
    }
    setState(() {
      _aFirst.text = me.firstName;
      _aLast.text = me.lastName;
      _aBirth = me.birthDate;
      _submitted = widget.other != null && _canSubmit;
    });
  }

  Future<void> _pickDate(bool a) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990, 1, 1),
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
      setState(() {
        if (a) {
          _aBirth = picked;
        } else {
          _bBirth = picked;
        }
      });
    }
  }

  bool get _canSubmit =>
      _aFirst.text.trim().isNotEmpty &&
      _aBirth != null &&
      _bFirst.text.trim().isNotEmpty &&
      _bBirth != null;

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
        title: const Text('Beziehungs-Numerologie'),
      ),
      body: _submitted ? _buildResult() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return ListView(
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
            'Vergleicht Lebenszahl, Seelenzahl und Ausdruckszahl von zwei '
            'Menschen. Nötig sind Vorname und Geburtsdatum. Mit dem Nachnamen '
            'wird es genauer.',
            style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 18),
        _personBlock('Person A', _aFirst, _aLast, _aBirth,
            () => _pickDate(true), (d) => _aBirth = d),
        const SizedBox(height: 18),
        _personBlock('Person B', _bFirst, _bLast, _bBirth,
            () => _pickDate(false), (d) => _bBirth = d),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed:
                _canSubmit ? () => setState(() => _submitted = true) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.white12,
              shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Vergleichen',
                style:
                    TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0)),
          ),
        ),
      ],
    );
  }

  Widget _personBlock(
      String title,
      TextEditingController firstCtrl,
      TextEditingController lastCtrl,
      DateTime? birth,
      VoidCallback pickDate,
      ValueChanged<DateTime> setBirth) {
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
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0)),
          SpiritPersonButton(onPicked: (p) {
            setState(() {
              firstCtrl.text = p.firstName;
              lastCtrl.text = p.lastName;
              setBirth(p.birthDate);
            });
          }),
          TextField(
            controller: firstCtrl,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration('Vorname'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: lastCtrl,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration('Nachname (freiwillig)'),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(children: [
                const Icon(Icons.calendar_today,
                    color: Color(0xFFEE5488), size: 18),
                const SizedBox(width: 10),
                Text(
                  birth == null
                      ? 'Geburtsdatum wählen'
                      : '${birth.day}.${birth.month}.${birth.year}',
                  style: TextStyle(
                    color: birth == null ? Colors.white54 : Colors.white,
                    fontSize: 14,
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.3),
        border: WBInsetBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      );

  Widget _buildResult() {
    final aLife = NumerologyEngine.calculateLifePath(_aBirth!);
    final bLife = NumerologyEngine.calculateLifePath(_bBirth!);
    final aSoul =
        NumerologyEngine.calculateSoulNumber(_aFirst.text, _aLast.text);
    final bSoul =
        NumerologyEngine.calculateSoulNumber(_bFirst.text, _bLast.text);
    final aExpr =
        NumerologyEngine.calculateExpressionNumber(_aFirst.text, _aLast.text);
    final bExpr =
        NumerologyEngine.calculateExpressionNumber(_bFirst.text, _bLast.text);

    final life = pairNumberTexts(aLife, bLife)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        PlainText(
          '${_aFirst.text} und ${_bFirst.text}',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        _axisCard(
            'Lebenszahl', 'Grundthema, aus dem Geburtsdatum', aLife, bLife,
            ask: false),
        const SizedBox(height: 10),
        SpiritForYou(
          meaning: life.$1,
          today: 'Stellt euch diese Frage heute gegenseitig. Jeder antwortet '
              'zwei Minuten, der andere hört nur zu.',
          question: life.$2,
          source: 'Beziehungs-Numerologie',
        ),
        const SizedBox(height: 18),
        _axisCard('Seelenzahl', 'Innere Wünsche, aus den Vokalen des Namens',
            aSoul, bSoul),
        const SizedBox(height: 10),
        _axisCard(
            'Ausdruckszahl', 'Talente, aus dem ganzen Namen', aExpr, bExpr),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _submitted = false),
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text('Neuer Vergleich',
                style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _axisCard(String title, String desc, int a, int b, {bool ask = true}) {
    final question = ask ? pairNumberTexts(a, b)?.$2 : null;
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
          Text(desc,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _numberChip(a, _aFirst.text)),
            const SizedBox(width: 12),
            Expanded(child: _numberChip(b, _bFirst.text)),
          ]),
          const SizedBox(height: 10),
          Text(NumerologyEngine.getCompatibilityDescription(a, b),
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.45)),
          if (question != null) ...[
            const SizedBox(height: 10),
            const Text('Frage an euch',
                style: TextStyle(
                    color: Color(0xFFBB85FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(question,
                style: const TextStyle(
                    color: Colors.white, fontSize: 16, height: 1.45)),
          ],
        ],
      ),
    );
  }

  Widget _numberChip(int n, String name) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: WBCoinDecoration(_accent),
          child: Text('$n',
              style: const TextStyle(
                  color: WBCoinDecoration.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 2),
        PlainText(name,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }

  @override
  void dispose() {
    _aFirst.dispose();
    _aLast.dispose();
    _bFirst.dispose();
    _bLast.dispose();
    super.dispose();
  }
}
