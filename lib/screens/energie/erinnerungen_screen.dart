// "Erinnerungen": every Spirit reminder on its own switch. Moon, transit,
// a good day for a plan, biorhythm, sigils, bind rune, mantra, pilgrim way,
// morning and evening. The new moon switch is the one of the new moon
// wishes, so nothing rings twice.

import 'dart:async';

import '../../services/guter_tag.dart' show vorhaben;
import '../../services/spirit_erinnerung_plan.dart';
import '../../services/spirit_erinnerungen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../settings/push_preferences_screen.dart';

class ErinnerungenScreen extends StatefulWidget {
  const ErinnerungenScreen({super.key});

  @override
  State<ErinnerungenScreen> createState() => _ErinnerungenScreenState();
}

class _ErinnerungenScreenState extends State<ErinnerungenScreen> {
  Set<ErinnerungsArt> _an = {};
  Map<ErinnerungsArt, int> _zeiten = {};
  final Map<ErinnerungsArt, String?> _gesperrt = {};
  final Map<ErinnerungsArt, ErinnerungsTermin?> _naechste = {};
  String _vorhaben = vorhaben.first.name;
  String? _hinweis;
  bool _geladen = false;
  bool _fehler = false;
  final Set<ErinnerungsArt> _arbeitet = {};

  @override
  void initState() {
    super.initState();
    unawaited(_lade(planen: true));
  }

  Future<void> _lade({bool planen = false}) async {
    try {
      final hinweis = planen ? await SpiritErinnerungPlan.planeAlle() : _hinweis;
      final an = await SpiritErinnerungPlan.gewaehlt();
      final zeiten = await SpiritErinnerungPlan.zeiten();
      final vorhabenName = await SpiritErinnerungPlan.vorhabenName();
      final now = DateTime.now();
      final gesperrt = <ErinnerungsArt, String?>{};
      final naechste = <ErinnerungsArt, ErinnerungsTermin?>{};
      for (final a in ErinnerungsArt.values) {
        gesperrt[a] = await SpiritErinnerungPlan.gesperrt(a);
        try {
          final t = await SpiritErinnerungPlan.termine(a, now);
          naechste[a] = t.isEmpty ? null : t.first;
        } catch (e) {
          debugPrint('Erinnerungen $a: $e');
          naechste[a] = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _hinweis = hinweis;
        _an = an;
        _zeiten = zeiten;
        _vorhaben = vorhabenName;
        _gesperrt
          ..clear()
          ..addAll(gesperrt);
        _naechste
          ..clear()
          ..addAll(naechste);
        _geladen = true;
        _fehler = false;
      });
    } catch (e) {
      debugPrint('Erinnerungen: $e');
      if (mounted) setState(() => _fehler = true);
    }
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _schalte(ErinnerungsArt a, bool an) async {
    setState(() {
      _arbeitet.add(a);
      an ? _an.add(a) : _an.remove(a);
    });
    try {
      await SpiritErinnerungPlan.setze(a, an);
      if (an && _naechste[a] == null && mounted) {
        _sag('Eingeschaltet. Gerade steht nichts an, die Erinnerung kommt, '
            'sobald es so weit ist.');
      }
    } on SpiritErinnerungFehler catch (e) {
      if (mounted) _sag(e.meldung);
    } catch (e) {
      debugPrint('Erinnerung $a: $e');
      if (mounted) {
        _sag('Das hat nicht geklappt. Bitte versuch es noch einmal.');
      }
    }
    _arbeitet.remove(a);
    await _lade();
  }

  Future<void> _uhrzeit(ErinnerungsArt a) async {
    final start = _zeiten[a] ?? a.vorgabeMinuten;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      helpText: 'Wann soll die Erinnerung kommen?',
      cancelText: 'Abbrechen',
      confirmText: 'Übernehmen',
    );
    if (t == null || !mounted) return;
    await SpiritErinnerungPlan.setzeZeit(a, t.hour * 60 + t.minute);
    if (_an.contains(a)) {
      await _schalte(a, true);
    } else {
      await _lade();
    }
  }

  Future<void> _waehleVorhaben(String name) async {
    setState(() => _vorhaben = name);
    await SpiritErinnerungPlan.setzeVorhaben(name);
    if (_an.contains(ErinnerungsArt.guterTag)) {
      await _schalte(ErinnerungsArt.guterTag, true);
    } else {
      await _lade();
    }
  }

  static const _tage = ['Mo.', 'Di.', 'Mi.', 'Do.', 'Fr.', 'Sa.', 'So.'];
  static const _monate = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', //
    'August', 'September', 'Oktober', 'November', 'Dezember',
  ];

  static String _uhr(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:'
      '${(m % 60).toString().padLeft(2, '0')}';

  static String _wann(DateTime d) =>
      '${_tage[d.weekday - 1]} ${d.day}. ${_monate[d.month - 1]}, '
      '${_uhr(d.hour * 60 + d.minute)} Uhr';

  /// Why nothing is coming although it is possible.
  static String _nichts(ErinnerungsArt a) => switch (a) {
        ErinnerungsArt.sigillen => 'Gerade ruht keine Sigille.',
        ErinnerungsArt.binderune =>
          'Gerade trägst du keine Binderune für eine Woche.',
        ErinnerungsArt.mantra =>
          'Du hast noch kein Mantra für 21 Tage begonnen.',
        ErinnerungsArt.pilgerweg => 'Du gehst gerade keinen Pilgerweg.',
        ErinnerungsArt.vollmond =>
          'Die Neumond-Wünsche erinnern dich bei offenen Wünschen schon am '
              'Vollmond.',
        _ => 'Gerade steht nichts an.',
      };

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _seite(context),
      );

  Widget _seite(BuildContext context) {
    final an = _an.length;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Erinnerungen',
      children: [
        const Text(
            'Such dir aus, woran dich die App erinnern soll. Jede Erinnerung '
            'hat ihren eigenen Schalter. Alles bleibt auf diesem Handy.',
            style: geburtText),
        const SizedBox(height: 12),
        if (_hinweis != null) ...[
          OffenHinweis(_hinweis!),
          TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const PushPreferencesScreen())),
            child: const Text('Einstellungen für Mitteilungen öffnen'),
          ),
          const SizedBox(height: 8),
        ],
        if (_fehler)
          WissenFehler('Deine Erinnerungen ließen sich nicht laden.',
              onRetry: () => unawaited(_lade(planen: true)))
        else if (!_geladen)
          const WissenLaden('Ich schaue nach deinen Erinnerungen …')
        else ...[
          const WissenTitel('Mond und Himmel'),
          for (final a in const [
            ErinnerungsArt.neumond,
            ErinnerungsArt.vollmond,
            ErinnerungsArt.transit,
            ErinnerungsArt.guterTag,
            ErinnerungsArt.biorhythmus,
          ])
            _zeile(a),
          const WissenTitel('Deine Rituale'),
          for (final a in const [
            ErinnerungsArt.sigillen,
            ErinnerungsArt.binderune,
            ErinnerungsArt.mantra,
            ErinnerungsArt.pilgerweg,
          ])
            _zeile(a),
          const WissenTitel('Dein Tag'),
          for (final a in const [ErinnerungsArt.morgen, ErinnerungsArt.abend])
            _zeile(a),
          const SizedBox(height: 10),
          const OffenHinweis(
              'Mond, Transit und guter Tag folgen alten Regeln der Astrologie. '
              'Sie sind eine Einladung zum Innehalten, kein Beweis.'),
          const SizedBox(height: 16),
          SpiritForYou(
            meaning: an == 0
                ? 'Noch ist keine Erinnerung an. Eine oder zwei reichen, damit '
                    'deine Rituale nicht im Alltag untergehen.'
                : an == 1
                    ? 'Eine Erinnerung ist an. So vergisst du nicht, was dir '
                        'wichtig ist.'
                    : '$an Erinnerungen sind an. Wenn es zu viele werden, '
                        'schalte lieber eine ab, als alle zu überhören.',
            today: 'Schalte heute die eine Erinnerung ein, die dir am meisten '
                'hilft, und schau nach einer Woche, ob sie passt.',
          ),
        ],
      ],
    );
  }

  Widget _zeile(ErinnerungsArt a) {
    final gesperrt = _gesperrt[a];
    final an = _an.contains(a) && gesperrt == null;
    final naechste = _naechste[a];
    final arbeitet = _arbeitet.contains(a);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
        child: Opacity(
          opacity: gesperrt == null ? 1 : .55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                value: an,
                onChanged: gesperrt != null || arbeitet
                    ? null
                    : (v) => unawaited(_schalte(a, v)),
                title: Text(a.titel,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                subtitle: Text(a.wann, style: geburtKlein),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (gesperrt != null)
                      Text(gesperrt, style: geburtKlein)
                    else if (naechste != null)
                      Text(
                          an
                              ? 'Nächste: ${_wann(naechste.wann)}'
                              : 'Wäre als Nächstes: ${_wann(naechste.wann)}',
                          style: geburtKlein.copyWith(color: geburtAkzent))
                    else
                      Text(_nichts(a), style: geburtKlein),
                    if (a.mitUhrzeit)
                      TextButton.icon(
                        onPressed: arbeitet
                            ? null
                            : () => unawaited(_uhrzeit(a)),
                        icon: const Icon(Icons.schedule, size: 18),
                        label: Text('Uhrzeit: '
                            '${_uhr(_zeiten[a] ?? a.vorgabeMinuten)} Uhr'),
                      ),
                    if (a == ErinnerungsArt.guterTag) ...[
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 4, children: [
                        for (final v in vorhaben)
                          ChoiceChip(
                            label: Text(v.name),
                            selected: v.name == _vorhaben,
                            onSelected: arbeitet
                                ? null
                                : (_) => unawaited(_waehleVorhaben(v.name)),
                          ),
                      ]),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
