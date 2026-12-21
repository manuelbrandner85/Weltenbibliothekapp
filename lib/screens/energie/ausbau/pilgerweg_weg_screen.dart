// One pilgrim way: where the person stands, the map, the passport with the
// stamps, all stations and what was walked so far.

import 'dart:async';

import '../../../data/energie/pilgerweg_modell.dart';
import '../../../services/energie/pilgerweg_stand.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'kraftort_heute_teile_screen.dart';
import 'pilgerweg_eintragen_screen.dart';
import 'pilgerweg_gehen_screen.dart';
import 'pilgerweg_karte_screen.dart';
import 'pilgerweg_station_screen.dart';

class PilgerWegScreen extends StatefulWidget {
  const PilgerWegScreen({super.key, required this.weg, required this.stand});

  final PilgerWeg weg;
  final PilgerStand stand;

  @override
  State<PilgerWegScreen> createState() => _PilgerWegScreenState();
}

class _PilgerWegScreenState extends State<PilgerWegScreen> {
  PilgerWeg get _weg => widget.weg;
  PilgerStand get _stand => widget.stand;
  bool get _meiner => _stand.aktiv == _weg.id;
  double get _km => _stand.km(_weg.id);

  Future<void> _sichern() async {
    if (mounted) setState(() {});
    try {
      await _stand.sichern();
    } catch (e) {
      debugPrint('Pilgerweg: $e');
      if (mounted) {
        WBToast.error(context, 'Das Speichern hat nicht geklappt.');
      }
    }
  }

  /// Shows the last station reached with the new kilometres.
  void _begruessen(double vorher) {
    if (!mounted) return;
    final neu = [
      for (final s in _weg.stationen)
        if (_km > 0 && s.km <= _km && (s.km > vorher || vorher == 0)) s,
    ];
    if (neu.isEmpty) return;
    WBToast.success(
        context,
        neu.last == _weg.stationen.last
            ? 'Du bist am Ziel: ${neu.last.name}!'
            : 'Neuer Stempel: ${neu.last.name}');
    unawaited(_station(neu.last));
  }

  Future<void> _gehen() async {
    final vorher = _km;
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PilgerGehenScreen(weg: _weg, stand: _stand)));
    if (!mounted) return;
    setState(() {});
    _begruessen(vorher);
  }

  Future<void> _eintragen() async {
    final vorher = _km;
    final meter = await pilgerEintragen(context, _stand);
    if (meter == null || !mounted) return;
    _stand.dazu(_weg.id, PilgerEintrag(DateTime.now(), meter, PilgerArt.hand));
    await _sichern();
    _begruessen(vorher);
  }

  Future<void> _station(PilgerStation s) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => PilgerStationScreen(
              weg: _weg,
              station: s,
              erreicht: _stand.erreicht(_weg.id, s))));

  void _karteGross() =>
      unawaited(Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => PilgerKarteScreen(
              weg: _weg,
              km: _km,
              gehtMit: _meiner || _km > 0,
              onStation: (s) => unawaited(_station(s))))));

  @override
  Widget build(BuildContext context) {
    final km = _km;
    final eintraege = _stand.wege[_weg.id] ?? const <PilgerEintrag>[];
    final stempel = <PilgerStation, DateTime>{
      for (final s in _weg.stationen)
        if (_stand.erreicht(_weg.id, s) case final DateTime tag) s: tag,
    };
    return AusbauSeite(
      titel: _weg.name,
      children: [
        Semantics(
          button: true,
          label: 'Karte des Weges groß öffnen',
          child: GestureDetector(
            onTap: _karteGross,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 240,
                child: IgnorePointer(
                  child: PilgerKarte(
                      weg: _weg, km: km, gehtMit: _meiner || km > 0),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const PilgerKartenNachweis(),
        const SizedBox(height: 14),
        ..._stelle(km),
        const SizedBox(height: 20),
        const Text('Der Weg', style: ausbauStark),
        const SizedBox(height: 6),
        Text('${_weg.land}, ${_weg.km.round()} Kilometer', style: geburtKlein),
        const SizedBox(height: 6),
        Text(_weg.geschichte, style: geburtText),
        const SizedBox(height: 8),
        for (final q in _weg.quellen)
          if (q.split(' | ') case [final String name, final String url])
            QuelleLink(name, url),
        if (_meiner || stempel.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Text('Dein Pilgerpass', style: ausbauStark),
          const SizedBox(height: 8),
          if (stempel.isEmpty)
            const Text(
                'Noch leer. Den ersten Stempel bekommst du mit deinen ersten '
                'Schritten.',
                style: geburtText)
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final e in stempel.entries)
                  GestureDetector(
                    onTap: () => unawaited(_station(e.key)),
                    child: PilgerStempel(
                        name: e.key.name, tag: e.value, groesse: 104),
                  ),
              ],
            ),
        ],
        const SizedBox(height: 22),
        const Text('Stationen', style: ausbauStark),
        const SizedBox(height: 8),
        for (final s in _weg.stationen)
          _zeile(s, erreicht: stempel.containsKey(s)),
        if (eintraege.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('Was du gegangen bist', style: ausbauStark),
          for (final e in eintraege.reversed) _eintrag(e),
        ],
        const AusbauHinweis(
            'Strecke, Orte und Entfernungen sind echt. Die gegangenen '
            'Kilometer rechnet die App aus deinen Schritten oder deinem '
            'Standort. Alles bleibt auf deinem Handy.'),
      ],
    );
  }

  /// Where the person stands, with the buttons to go on.
  List<Widget> _stelle(double km) {
    if (!_meiner) {
      return [
        FilledButton.icon(
          style: ausbauKnopf,
          onPressed: () {
            _stand.aktiv = _weg.id;
            unawaited(_sichern());
          },
          icon: const Icon(Icons.flag, size: 20),
          label: Text(km > 0 ? 'Hier weitergehen' : 'Diesen Weg gehen'),
        ),
      ];
    }
    final naechste = _weg.naechste(km);
    return [
      PilgerFortschritt(km: km, ganz: _weg.km),
      const SizedBox(height: 10),
      if (naechste == null) ...[
        Text(
            'Du bist am Ziel. ${_weg.km.round()} Kilometer, Schritt für '
            'Schritt.',
            style: ausbauStark),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: ausbauKnopf,
          onPressed: () {
            _stand.neueRunde(_weg.id, DateTime.now());
            unawaited(_sichern());
          },
          icon: const Icon(Icons.refresh, size: 20),
          label: const Text('Den Weg noch einmal beginnen'),
        ),
      ] else ...[
        Text('Noch ${pilgerStrecke(naechste.km - km)} bis ${naechste.name}.',
            style: ausbauStark),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: ausbauKnopf,
          onPressed: () => unawaited(_gehen()),
          icon: const Icon(Icons.play_arrow, size: 20),
          label: const Text('Jetzt losgehen'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: ausbauLeise,
          onPressed: () => unawaited(_eintragen()),
          icon: const Icon(Icons.edit, size: 20),
          label: const Text('Schritte von heute eintragen'),
        ),
      ],
    ];
  }

  Widget _zeile(PilgerStation s, {required bool erreicht}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () => unawaited(_station(s)),
          child: Row(
            children: [
              Icon(erreicht ? Icons.check : Icons.place,
                  size: 20, color: erreicht ? geburtAkzent : Colors.white54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: geburtText),
                    Text(s.km <= 0 ? 'Start' : pilgerStrecke(s.km),
                        style: geburtKlein),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.white54),
            ],
          ),
        ),
      );

  Widget _eintrag(PilgerEintrag e) => Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pilgerStrecke(e.meter / 1000), style: geburtText),
                  Text('${datumLang(e.zeit)}, ${e.art.text}',
                      style: geburtKlein),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Eintrag vom ${datumLang(e.zeit)} löschen',
            onPressed: () {
              _stand.weg(_weg.id, e);
              unawaited(_sichern());
            },
            icon: const Icon(Icons.close, color: Colors.white60),
          ),
        ],
      );
}
