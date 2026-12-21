// Cases to solve: guided questions, each answer proven by an entry of the
// Tresor, points at the end through the points of the app.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/points_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

String _geloestKey(String id) => 'tresor_fall_geloest_$id';

/// Gives the points of a solved case. The server counts each case once.
typedef TresorPunkteGeben = void Function(TresorFall fall, int punkte);

void _punkteGeben(TresorFall fall, int punkte) =>
    unawaited(PointsService.instance
        .add('once', 'tresor_fall_${fall.id}', punkte, world: fall.welt)
        .catchError((Object _) {}));

class TresorFaelleScreen extends StatefulWidget {
  const TresorFaelleScreen(
      {super.key, this.faelle, this.akten, this.service, this.geloest});
  final List<TresorFall>? faelle;
  final List<TresorAkte>? akten;
  final TresorService? service;

  /// Solved cases for preview pictures.
  final Set<String>? geloest;

  @override
  State<TresorFaelleScreen> createState() => _TresorFaelleScreenState();
}

class _TresorFaelleScreenState extends State<TresorFaelleScreen> {
  TresorService get _service => widget.service ?? TresorService.instance;
  List<TresorFall>? _faelle;
  List<TresorAkte> _akten = const [];
  Set<String> _geloest = {};
  String? _fehler;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final faelle = widget.faelle ?? await _service.faelle();
      final akten = widget.akten ?? await _service.eintraege();
      var geloest = widget.geloest;
      if (geloest == null) {
        final prefs = await SharedPreferences.getInstance();
        geloest = {
          for (final f in faelle)
            if (prefs.getBool(_geloestKey(f.id)) ?? false) f.id,
        };
        // Cases solved before the ranks existed count as well.
        for (final id in geloest) {
          unawaited(_service.fallGeloest(id));
        }
        geloest = {...geloest, ..._service.fortschritt.value.geloest};
      }
      if (!mounted) return;
      setState(() {
        _faelle = faelle;
        _akten = akten;
        _geloest = geloest!;
      });
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final faelle = _faelle;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Fälle lösen',
      grund: tresorGrund,
      children: [
        if (_fehler != null)
          Text(_fehler!, style: verborgenText)
        else if (faelle == null)
          tresorLaden
        else ...[
          const Text(
              'Jeder Fall führt in Fragen durch echte Akten. Jede Antwort ist '
              'belegt. Wer ohne Fehler löst, bekommt alle Punkte.',
              style: verborgenSub),
          for (final w in tresorWelten.keys)
            if (faelle.any((f) => f.welt == w)) ...[
              TresorTitel(tresorWelten[w]!),
              for (final f in faelle.where((f) => f.welt == w))
                VerborgenZeile(
                  titel: _geloest.contains(f.id) ? '✓ ${f.titel}' : f.titel,
                  satz: _geloest.contains(f.id)
                      ? 'Gelöst · ${f.schritte.length} Fragen'
                      : '${f.schritte.length} Fragen · bis zu ${f.punkte} Punkte',
                  onTap: () async {
                    await Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                            builder: (_) => TresorFallScreen(f,
                                akten: _akten, service: widget.service)));
                    if (widget.geloest == null) unawaited(_laden());
                  },
                ),
            ],
        ],
      ],
    );
  }
}

class TresorFallScreen extends StatefulWidget {
  const TresorFallScreen(this.fall,
      {super.key,
      this.akten = const [],
      this.service,
      this.punkteGeben,
      this.antworten = const []});
  final TresorFall fall;
  final List<TresorAkte> akten;
  final TresorService? service;
  final TresorPunkteGeben? punkteGeben;

  /// Answers given at the start, for preview pictures.
  final List<int> antworten;

  @override
  State<TresorFallScreen> createState() => _TresorFallScreenState();
}

class _TresorFallScreenState extends State<TresorFallScreen> {
  late final TresorFallLauf _lauf = TresorFallLauf(widget.fall);
  bool _belohnt = false;

  @override
  void initState() {
    super.initState();
    for (final a in widget.antworten) {
      if (_lauf.schrittGeloest) _lauf.weiter();
      _lauf.antworten(a);
    }
  }

  TresorAkte? _akte(String id) {
    for (final a in widget.akten) {
      if (a.id == id) return a;
    }
    return null;
  }

  void _antwort(int i) {
    setState(() => _lauf.antworten(i));
  }

  void _weiter() {
    setState(_lauf.weiter);
    if (_lauf.fertig && !_belohnt) {
      _belohnt = true;
      (widget.punkteGeben ?? _punkteGeben)(widget.fall, _lauf.punkte);
      unawaited(SharedPreferences.getInstance()
          .then((p) => p.setBool(_geloestKey(widget.fall.id), true)));
      unawaited((widget.service ?? TresorService.instance)
          .fallGeloest(widget.fall.id));
    }
  }

  void _zurAkte(String id) {
    final a = _akte(id);
    if (a != null) {
      verborgenGeh(context, TresorAkteScreen(a, service: widget.service));
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fall;
    final s = _lauf.aktuell;
    return WBSubPage(
      world: WBWorld.materie,
      title: f.titel,
      grund: tresorGrund,
      children: [
        Text(f.einleitung, style: verborgenText),
        const SizedBox(height: 14),
        Semantics(
          label: 'Fortschritt',
          value: '${_lauf.schritt} von ${f.schritte.length}',
          child: LinearProgressIndicator(
            value: f.schritte.isEmpty ? 1 : _lauf.schritt / f.schritte.length,
            minHeight: 6,
            color: verborgenGold,
            backgroundColor: const Color(0x22FFFFFF),
          ),
        ),
        const SizedBox(height: 16),
        if (s == null) _ende(f) else _frage(s),
      ],
    );
  }

  Widget _frage(TresorFallSchritt s) {
    final geloest = _lauf.schrittGeloest;
    final akte = _akte(s.akte);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Frage ${_lauf.schritt + 1} von ${widget.fall.schritte.length}',
          style: verborgenSub),
      const SizedBox(height: 4),
      Text(s.frage, style: verborgenName.copyWith(fontSize: 20, height: 1.3)),
      const SizedBox(height: 14),
      for (var i = 0; i < s.antworten.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _antwortKnopf(s, i, geloest),
        ),
      if (_lauf.falsch.isNotEmpty && !geloest)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
              akte == null
                  ? 'Nicht ganz. Versuch es noch einmal.'
                  : 'Nicht ganz. Tipp: Lies nach in „${akte.titel}“.',
              style: verborgenText.copyWith(color: tresorRot)),
        ),
      if (!geloest && akte != null)
        TextButton.icon(
          onPressed: () => _zurAkte(akte.id),
          icon: const Icon(Icons.description_rounded, size: 18),
          label: const Text('In der Akte nachlesen'),
        ),
      if (geloest) ...[
        VerborgenSeite('Richtig', s.erklaerung),
        Wrap(spacing: 10, runSpacing: 8, children: [
          FilledButton(
            onPressed: _weiter,
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(_lauf.schritt + 1 == widget.fall.schritte.length
                ? 'Zur Lösung'
                : 'Nächste Frage'),
          ),
          if (akte != null)
            OutlinedButton.icon(
              onPressed: () => _zurAkte(akte.id),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.description_rounded, size: 18),
              label: const Text('Beleg ansehen'),
            ),
        ]),
      ],
    ]);
  }

  Widget _antwortKnopf(TresorFallSchritt s, int i, bool geloest) {
    final falsch = _lauf.falsch.contains(i);
    final richtig = geloest && i == s.richtig;
    final farbe = richtig
        ? tresorGruen
        : falsch
            ? tresorRot
            : Colors.white24;
    return Semantics(
      button: true,
      label: richtig
          ? 'Richtig: ${s.antworten[i]}'
          : falsch
              ? 'Falsch: ${s.antworten[i]}'
              : s.antworten[i],
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: geloest || falsch ? null : () => _antwort(i),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: farbe.withValues(alpha: richtig || falsch ? 0.14 : 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: farbe),
          ),
          child: Row(children: [
            Expanded(child: Text(s.antworten[i], style: verborgenText)),
            if (richtig)
              const Icon(Icons.check_circle_rounded, color: tresorGruen),
            if (falsch) const Icon(Icons.cancel_rounded, color: tresorRot),
          ]),
        ),
      ),
    );
  }

  Widget _ende(TresorFall f) {
    final beleg = _akte(f.beleg);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      WBPanel(
        world: WBWorld.materie,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.emoji_events_rounded, color: verborgenGold),
              const SizedBox(width: 8),
              Text('Fall gelöst · ${_lauf.punkte} Punkte',
                  style: verborgenName.copyWith(color: verborgenGold)),
            ]),
            const SizedBox(height: 6),
            Text(
                _lauf.fehler == 0
                    ? 'Ohne einen Fehler.'
                    : _lauf.fehler == 1
                        ? 'Mit einem Fehler.'
                        : 'Mit ${_lauf.fehler} Fehlern.',
                style: verborgenSub),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      VerborgenSeite('Die Lösung', f.loesung),
      if (beleg != null)
        FilledButton.icon(
          onPressed: () => _zurAkte(beleg.id),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.description_rounded, size: 18),
          label: const Text('Der Beleg im Tresor'),
        ),
    ]);
  }
}
