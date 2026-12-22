import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../services/manifestation_service.dart'; // 🌀 J4 Tracker
import '../../../services/storage_service.dart';
import '../../../services/eigene_worte.dart';
import '../../../widgets/loeschen.dart';
import '../../../widgets/spirit_for_you.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb_empty_text.dart';

/// Realitäts-Architekt: put a goal into words in six steps.
///
/// Schritte:
///   1. Kategorie wählen
///   2. Ziel formulieren
///   3. Gegenwarts-Form
///   4. Sinnliche Eindrücke (sehen/hören/fühlen/riechen/schmecken)
///   5. Emotion + Intensität
///   6. Ziel-Datum
/// Speichert in `ursprung_patterns`.
class RealityArchitectScreen extends StatefulWidget {
  const RealityArchitectScreen({super.key});

  @override
  State<RealityArchitectScreen> createState() => _RealityArchitectScreenState();
}

class _RealityArchitectScreenState extends State<RealityArchitectScreen> {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);

  int _step = 0;
  final _categories = const [
    'Gesundheit',
    'Beziehung',
    'Karriere',
    'Wohlstand',
    'Spirituell',
    'Kreativität',
  ];
  String _category = 'Gesundheit';
  final _goalCtrl = TextEditingController();
  final _presentCtrl = TextEditingController();
  final _seeCtrl = TextEditingController();
  final _hearCtrl = TextEditingController();
  final _feelCtrl = TextEditingController();
  final _smellCtrl = TextEditingController();
  final _tasteCtrl = TextEditingController();
  String _emotion = 'Freude';
  int _intensity = 7;
  DateTime _targetDate = DateTime.now().add(const Duration(days: 90));
  bool _saving = false;

  final _emotions = const [
    'Freude',
    'Dankbarkeit',
    'Liebe',
    'Frieden',
    'Begeisterung',
    'Stolz',
    'Vertrauen',
  ];

  @override
  void dispose() {
    _goalCtrl.dispose();
    _presentCtrl.dispose();
    _seeCtrl.dispose();
    _hearCtrl.dispose();
    _feelCtrl.dispose();
    _smellCtrl.dispose();
    _tasteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Bitte melde dich an, um dein Ziel zu speichern.')),
        );
        return;
      }
      await Supabase.instance.client.from('ursprung_patterns').insert({
        'user_id': user.id,
        'category': _category,
        'goal_text': _goalCtrl.text.trim(),
        'present_tense': _presentCtrl.text.trim(),
        'senses': {
          'see': _seeCtrl.text.trim(),
          'hear': _hearCtrl.text.trim(),
          'feel': _feelCtrl.text.trim(),
          'smell': _smellCtrl.text.trim(),
          'taste': _tasteCtrl.text.trim(),
        },
        'emotion': _emotion,
        'emotion_intensity': _intensity,
        'target_date':
            '${_targetDate.year.toString().padLeft(4, '0')}-${_targetDate.month.toString().padLeft(2, '0')}-${_targetDate.day.toString().padLeft(2, '0')}',
        'status': 'active',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _cyan.withValues(alpha: 0.9),
          content: const Text('Dein Ziel ist gespeichert. In vier Wochen '
              'kannst du unter „Meine Ziele“ zurückblicken.'),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: Text('Realitäts-Architekt (${_step + 1}/6)',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          // 🌀 J4: Eigene Manifestationen tracken (Liste + Add)
          IconButton(
            tooltip: 'Meine Ziele',
            icon: const Icon(Icons.track_changes_rounded, color: _cyan),
            onPressed: _openManifestationsTracker,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_step + 1) / 6,
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                valueColor: const AlwaysStoppedAnimation(_cyan),
              ),
              const SizedBox(height: 20),
              Expanded(child: SingleChildScrollView(child: _buildStep())),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: _cyan.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Text(
                          'Zurück',
                          style: TextStyle(color: _cyan),
                        ),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saving
                          ? null
                          : () {
                              if (_step < 5) {
                                setState(() => _step++);
                              } else {
                                _save();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _cyan,
                        foregroundColor: _bgDeep,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: WBSlabShape(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _saving
                            ? 'Speichert …'
                            : (_step < 5 ? 'Weiter' : 'Speichern'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _stepWrap(
          title: 'Wähle eine Kategorie',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((c) {
              final isSel = c == _category;
              return GestureDetector(
                onTap: () => setState(() => _category = c),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: isSel
                        ? _cyan.withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSel ? _cyan : Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Text(
                    c,
                    style: TextStyle(
                      color: isSel ? _cyan : Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      case 1:
        return _stepWrap(
          title: 'Formuliere dein Ziel',
          subtitle: 'Klar, konkret, in der Ich-Form',
          child: _input(_goalCtrl, 'Was möchtest du erreichen?', 3),
        );
      case 2:
        return _stepWrap(
          title: 'In der Gegenwart',
          subtitle:
              'Schreib den Satz so, als wäre es schon so weit: Ich bin oder '
              'ich habe',
          child: _input(_presentCtrl, 'Ich bin …', 3),
        );
      case 3:
        return _stepWrap(
          title: 'Mit allen Sinnen',
          subtitle: 'Beschreib, wie es ist, wenn du dein Ziel erreicht hast',
          child: Column(
            children: [
              _input(_seeCtrl, 'Was siehst du?', 2),
              const SizedBox(height: 10),
              _input(_hearCtrl, 'Was hörst du?', 2),
              const SizedBox(height: 10),
              _input(_feelCtrl, 'Was fühlst du?', 2),
              const SizedBox(height: 10),
              _input(_smellCtrl, 'Was riechst du? (freiwillig)', 1),
              const SizedBox(height: 10),
              _input(_tasteCtrl, 'Was schmeckst du? (freiwillig)', 1),
            ],
          ),
        );
      case 4:
        return _stepWrap(
          title: 'Gefühl und Stärke',
          subtitle: 'Welches Gefühl trägt dieses Bild?',
          child: Column(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _emotions.map((e) {
                  final isSel = e == _emotion;
                  return GestureDetector(
                    onTap: () => setState(() => _emotion = e),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: isSel
                            ? _cyan.withValues(alpha: 0.20)
                            : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSel
                              ? _cyan
                              : Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Text(
                        e,
                        style: TextStyle(
                          color: isSel ? _cyan : Colors.white70,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'Stärke: $_intensity von 10',
                style: const TextStyle(color: Colors.white70),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: _cyan,
                  inactiveTrackColor: _cyan.withValues(alpha: 0.15),
                  thumbColor: _cyan,
                ),
                child: Slider(
                  value: _intensity.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (v) => setState(() => _intensity = v.round()),
                ),
              ),
            ],
          ),
        );
      case 5:
        return _stepWrap(
          title: 'Dein Zeitpunkt',
          subtitle: 'Bis wann möchtest du es geschafft haben?',
          child: Column(
            children: [
              Text(
                '${_targetDate.day}.${_targetDate.month}.${_targetDate.year}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w200,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _targetDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                  );
                  if (picked != null) setState(() => _targetDate = picked);
                },
                icon: const Icon(Icons.calendar_today, color: _cyan),
                label:
                    const Text('Datum wählen', style: TextStyle(color: _cyan)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  side: BorderSide(color: _cyan.withValues(alpha: 0.4)),
                ),
              ),
              const SizedBox(height: 24),
              _fuerDich(),
            ],
          ),
        );
    }
    return const SizedBox.shrink();
  }

  /// Built from what was written in the steps before.
  Widget _fuerDich() {
    final satz = kuerzeZitat(_presentCtrl.text, max: 140);
    final ziel = kuerzeZitat(_goalCtrl.text, max: 120);
    final tage = _targetDate.difference(DateTime.now()).inDays + 1;
    final sinn = [_seeCtrl, _hearCtrl, _feelCtrl]
        .map((c) => c.text.trim())
        .firstWhere((t) => t.isNotEmpty, orElse: () => '');
    return SpiritForYou(
      meaning: ziel.isEmpty
          ? 'Ein Ziel wirkt, wenn du es klar sagen kannst. Geh noch einmal '
              'zurück und schreib es in einem Satz auf.'
          : 'Dein Ziel: „$ziel“. Du gibst dir dafür $tage Tage und verbindest '
              'es mit $_emotion, Stärke $_intensity von 10.',
      today: satz.isNotEmpty
          ? 'Sag dir heute morgens und abends deinen Satz: „$satz“'
              '${sinn.isEmpty ? '' : ' Stell dir dabei vor: ${kuerzeZitat(sinn, max: 80)}'}'
          : 'Schreib deinen Satz in der Gegenwart auf und sag ihn dir heute '
              'morgens und abends einmal vor.',
      question: 'Was ist der kleinste Schritt, den du diese Woche dafür tun '
          'kannst?',
      source: 'Realitäts-Architekt',
    );
  }

  Widget _stepWrap({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w300,
            letterSpacing: 0,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 14,
            ),
          ),
        ],
        const SizedBox(height: 20),
        child,
      ],
    );
  }

  Widget _input(TextEditingController c, String hint, int maxLines) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        border: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cyan.withValues(alpha: 0.15)),
        ),
        enabledBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cyan.withValues(alpha: 0.15)),
        ),
        focusedBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _cyan.withValues(alpha: 0.6)),
        ),
      ),
    );
  }
}

extension _ManifestationsLauncher on _RealityArchitectScreenState {
  void _openManifestationsTracker() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MeineZieleScreen()),
    );
  }
}

/// "Meine Ziele": look back, change and delete the own goals.
class MeineZieleScreen extends StatefulWidget {
  const MeineZieleScreen({super.key, this.dienst});

  /// Only set in tests.
  final ManifestationService? dienst;

  @override
  State<MeineZieleScreen> createState() => _MeineZieleScreenState();
}

class _MeineZieleScreenState extends State<MeineZieleScreen> {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);
  List<ManifestationGoal> _goals = const [];
  bool _loading = true;
  bool _fehler = false;

  ManifestationService get _dienst =>
      widget.dienst ?? ManifestationService.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _dienst.alle();
      if (!mounted) return;
      setState(() {
        _goals = list;
        _loading = false;
        _fehler = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _fehler = true;
      });
    }
  }

  void _meldung(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _delete(ManifestationGoal g) async {
    final ja = await fragLoeschen(
      context,
      titel: 'Ziel löschen?',
      text: '„${g.title}“ wird für immer gelöscht.',
    );
    if (!ja || !mounted) return;
    final ok = await _dienst.loesche(g);
    if (ok && mounted) {
      setState(() => _goals = [
            for (final z in _goals)
              if (z.id != g.id) z
          ]);
    }
    _meldung(ok
        ? 'Ziel gelöscht.'
        : 'Das ließ sich nicht löschen. Prüfe dein Internet und versuch es '
            'nochmal.');
    await _load();
  }

  /// Sheet for a new goal, or to change [alt].
  Future<void> _zielBlatt([ManifestationGoal? alt]) async {
    final titleCtrl = TextEditingController(text: alt?.title);
    final descCtrl = TextEditingController(text: alt?.description);
    DateTime? targetDate = alt?.targetDate;
    var speichert = false;
    var fehler = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bgDeep,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
              child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(alt == null ? 'Neues Ziel' : 'Ziel bearbeiten',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                autofocus: alt == null,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Was möchtest du erreichen?',
                  labelStyle:
                      TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: alt?.ausSchritten == true
                      ? 'In der Gegenwart, als wäre es schon so'
                      : 'Genauer (freiwillig)',
                  labelStyle:
                      TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final heute = DateTime.now();
                  final alter = targetDate;
                  final spaet = heute.add(const Duration(days: 365 * 5));
                  // A date that has passed or lies far off stays selectable.
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: alter ?? heute.add(const Duration(days: 30)),
                    firstDate:
                        alter != null && alter.isBefore(heute) ? alter : heute,
                    lastDate:
                        alter != null && alter.isAfter(spaet) ? alter : spaet,
                  );
                  if (picked != null) setSheet(() => targetDate = picked);
                },
                icon: const Icon(Icons.event, color: _cyan),
                label: Text(
                  targetDate == null
                      ? 'Zieltermin (freiwillig)'
                      : '${targetDate!.day}.${targetDate!.month}.${targetDate!.year}',
                  style: const TextStyle(color: _cyan),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: _cyan.withValues(alpha: 0.4)),
                ),
              ),
              if (targetDate != null)
                TextButton(
                  onPressed: () => setSheet(() => targetDate = null),
                  child: const Text('Ohne Termin',
                      style: TextStyle(color: Colors.white70)),
                ),
              const SizedBox(height: 14),
              if (fehler)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Das ließ sich nicht speichern. Prüfe dein Internet und '
                    'versuch es nochmal.',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ElevatedButton(
                onPressed: () async {
                  if (speichert || titleCtrl.text.trim().isEmpty) return;
                  speichert = true;
                  final titel = titleCtrl.text.trim();
                  final mehr = descCtrl.text.trim();
                  final ok = alt == null
                      ? await _neu(
                          titel, mehr.isEmpty ? null : mehr, targetDate)
                      : await _dienst.aendern(
                          alt,
                          title: titel,
                          description: mehr.isEmpty ? null : mehr,
                          targetDate: targetDate,
                        );
                  speichert = false;
                  if (!ctx.mounted) return;
                  if (!ok) {
                    setSheet(() => fehler = true);
                  } else {
                    Navigator.pop(ctx, true);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Speichern',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          )),
        ),
      ),
    );
    if (saved == true) _load();
  }

  Future<bool> _neu(String titel, String? mehr, DateTime? termin) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return false;
    final storage = StorageService();
    final ziel = await _dienst.create(
      userId: userId,
      username: storage.getMaterieProfile()?.username ??
          storage.getEnergieProfile()?.username,
      title: titel,
      description: mehr,
      targetDate: termin,
    );
    return ziel != null;
  }

  Future<void> _review(ManifestationGoal g, bool manifested) async {
    final ok = g.ausSchritten
        ? await _dienst.musterRueckblick(g.id, erreicht: manifested)
        : await _dienst.review(goalId: g.id, manifested: manifested);
    if (!ok) _meldung('Das ließ sich nicht speichern. Versuch es nochmal.');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: const Text('Meine Ziele',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _zielBlatt(),
        backgroundColor: _cyan,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Neues Ziel'),
      ),
      body: _loading
          ? const WBLoading(world: WBWorld.energie)
          : _fehler && _goals.isEmpty
              ? WBErrorState(
                  world: WBWorld.energie,
                  title: 'Deine Ziele konnten nicht geladen werden',
                  onRetry: () {
                    setState(() => _loading = true);
                    _load();
                  },
                )
              : _goals.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            WBEmptyText(
                              'Noch keine Ziele.\nTippe unten auf „Neues Ziel“, um zu beginnen.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _goals.length,
                      itemBuilder: (_, i) => _goalCard(_goals[i]),
                    ),
    );
  }

  Widget _goalCard(ManifestationGoal g) {
    final reviewed = g.reviewedAt != null;
    final manifestedYes = g.manifested == true;
    final days = DateTime.now().difference(g.createdAt).inDays;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF0E0A08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: reviewed
              ? (manifestedYes ? _cyan : Colors.white.withValues(alpha: 0.1))
              : _cyan.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (reviewed)
                Icon(
                    manifestedYes
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    color: manifestedYes ? _cyan : Colors.white54,
                    size: 20),
              if (reviewed) const SizedBox(width: 8),
              Expanded(
                child: Text(g.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: 'Ziel bearbeiten',
                icon: const Icon(Icons.edit_rounded,
                    color: Colors.white70, size: 20),
                onPressed: () => _zielBlatt(g),
              ),
              IconButton(
                tooltip: 'Ziel löschen',
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white70, size: 20),
                onPressed: () => _delete(g),
              ),
            ],
          ),
          if (g.description?.isNotEmpty ?? false) ...[
            const SizedBox(height: 6),
            Text(g.description!,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65), fontSize: 14)),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.event_outlined,
                  color: _cyan.withValues(alpha: 0.7), size: 14),
              Text(
                days == 0
                    ? 'heute'
                    : days == 1
                        ? 'gestern'
                        : 'vor $days Tagen',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55), fontSize: 14),
              ),
              if (g.targetDate != null) ...[
                const SizedBox(width: 4),
                const Icon(Icons.flag_outlined, color: _cyan, size: 14),
                Text(
                  '${g.targetDate!.day}.${g.targetDate!.month}.${g.targetDate!.year}',
                  style: TextStyle(
                      color: _cyan.withValues(alpha: 0.85), fontSize: 14),
                ),
              ],
            ],
          ),
          if (!reviewed && days >= 28) ...[
            const SizedBox(height: 12),
            const Text(
              'Vier Wochen sind vorbei. Wie ist es gelaufen?',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _review(g, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _cyan,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Geschafft'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _review(g, false),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3)),
                      foregroundColor: Colors.white70,
                    ),
                    child: const Text('Noch nicht'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
