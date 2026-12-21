// Chooses when the phone asks "awake or dreaming?".

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/klartraum_erinnerung.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../settings/push_preferences_screen.dart';
import 'fruehere_leben_teile_screen.dart';

class KlartraumErinnerungScreen extends StatefulWidget {
  const KlartraumErinnerungScreen({super.key});

  @override
  State<KlartraumErinnerungScreen> createState() =>
      _KlartraumErinnerungScreenState();
}

class _KlartraumErinnerungScreenState extends State<KlartraumErinnerungScreen> {
  bool _an = false;
  bool _blockiert = false;
  bool _plant = false;
  List<int> _zeiten = KlartraumErinnerung.vorgabe;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    try {
      final an = await KlartraumErinnerung.an();
      final z = await KlartraumErinnerung.zeiten();
      final ok = await KlartraumErinnerung.plane();
      if (!mounted) return;
      setState(() {
        _an = an;
        _zeiten = z;
        _blockiert = an && !ok;
      });
    } catch (e) {
      debugPrint('lucid reminders not loaded: $e');
    }
  }

  Future<void> _tu(Future<bool> Function() was) async {
    if (_plant) return;
    setState(() => _plant = true);
    var ok = false;
    try {
      ok = await was();
    } catch (e) {
      debugPrint('lucid reminders not changed: $e');
    }
    if (!mounted) return;
    setState(() {
      _plant = false;
      _blockiert = _an && !ok;
    });
  }

  void _schalte(bool an) {
    setState(() => _an = an);
    unawaited(_tu(() => KlartraumErinnerung.setze(an)));
  }

  Future<void> _waehle([int? alt]) async {
    final start = alt ?? 12 * 60;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      helpText: 'Wann soll dein Handy fragen?',
      cancelText: 'Abbrechen',
      confirmText: 'Übernehmen',
    );
    if (t == null || !mounted) return;
    _setze([
      for (final z in _zeiten)
        if (z != alt) z,
      t.hour * 60 + t.minute,
    ]);
  }

  void _setze(List<int> zeiten) {
    final neu = KlartraumErinnerung.ordne(zeiten);
    if (neu.isEmpty) return;
    setState(() => _zeiten = neu);
    unawaited(_tu(() => KlartraumErinnerung.setzeZeiten(neu)));
  }

  static String _uhr(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:'
      '${(m % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Wach oder Traum?',
          children: [
            const Text(
                'Dein Handy stellt dir zu deinen Zeiten eine kurze Frage. Prüf '
                'dann ehrlich, ob du wach bist. Was du am Tag übst, kann dir im '
                'Traum wieder einfallen.',
                style: geburtText),
            const SizedBox(height: 14),
            MergeSemantics(
              child: Row(children: [
                const Expanded(child: Text('Erinnern', style: teilTitel)),
                Switch(
                  value: _an,
                  activeThumbColor: geburtAkzent,
                  onChanged: _plant ? null : _schalte,
                ),
              ]),
            ),
            if (_an) ...[
              for (final z in _zeiten)
                Row(children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: teilLeise,
                        onPressed: _plant ? null : () => _waehle(z),
                        icon: const Icon(Icons.schedule, size: 20),
                        label: Text('${_uhr(z)} Uhr',
                            style: const TextStyle(fontSize: 17)),
                      ),
                    ),
                  ),
                  if (_zeiten.length > 1)
                    IconButton(
                      tooltip: '${_uhr(z)} Uhr entfernen',
                      constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
                      color: Colors.white70,
                      onPressed: _plant
                          ? null
                          : () => _setze([
                                for (final x in _zeiten)
                                  if (x != z) x,
                              ]),
                      icon: const Icon(Icons.close),
                    ),
                ]),
              if (_zeiten.length < KlartraumErinnerung.hoechstens)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: teilLeise,
                    onPressed: _plant ? null : _waehle,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Uhrzeit hinzufügen'),
                  ),
                ),
              if (_blockiert) ...[
                const SizedBox(height: 8),
                const OffenHinweis(
                    'Im Moment kann keine Erinnerung kommen, weil '
                    'Benachrichtigungen ausgeschaltet oder auf dem Handy nicht '
                    'erlaubt sind.'),
                TextButton.icon(
                  style: teilLeise,
                  onPressed: () async {
                    await oeffneTeil<void>(
                        context, const PushPreferencesScreen());
                    await _lade();
                  },
                  icon: const Icon(Icons.notifications_active, size: 20),
                  label: const Text('Benachrichtigungen öffnen'),
                ),
              ],
              const SizedBox(height: 10),
              const Text(
                  'Die Erinnerungen reichen für vierzehn Tage. Immer wenn du die '
                  'Klartraum-Schule öffnest, geht es wieder vierzehn Tage '
                  'weiter. Eine Meldung kann ein paar Minuten später kommen, '
                  'damit der Akku geschont wird.',
                  style: geburtKlein),
            ],
          ],
        ),
      );
}
