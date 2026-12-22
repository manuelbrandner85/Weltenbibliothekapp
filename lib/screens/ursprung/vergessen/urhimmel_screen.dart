// Himmelswissen der Alten: the sky over five old places between 10,000 BC
// and today, with a slider for the year.

import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/vergessen/urhimmel_orte.dart';
import '../../../data/ursprung/vergessen/urhimmel_rechnung.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fund_teile.dart';
import 'urhimmel_maler.dart';

class UrhimmelScreen extends StatefulWidget {
  const UrhimmelScreen({super.key, this.ort = 'stonehenge', this.kuppel});

  /// Place to start with, an id from [urOrte].
  final String ort;

  /// Opens with the whole sky instead of the first moment of the place.
  final bool? kuppel;

  @override
  State<UrhimmelScreen> createState() => _UrhimmelScreenState();
}

class _UrhimmelScreenState extends State<UrhimmelScreen> {
  late UrOrt _ort;
  UrAugenblick? _moment;
  double _jahr = 0;
  double _sternzeit = 0;
  double _blick = 180;
  bool _kuppel = false;
  bool _bilder = true;
  UrSonne _sonne = UrSonne.keine;

  /// Photographed ground for the view to the horizon (generated picture).
  ui.Image? _land;

  @override
  void initState() {
    super.initState();
    WBRemoteAsset.image('pages:vergessen/urhimmel_land.webp').then((b) {
      if (mounted) {
        setState(() => _land = b);
      } else {
        b.dispose();
      }
    }).catchError((Object _) {
      // Plain dark ground stays.
    });
    _ort = urOrte.firstWhere((o) => o.id == widget.ort,
        orElse: () => urOrte.first);
    _setze(_ort.augenblicke.first);
    if (widget.kuppel ?? false) _kuppel = true;
  }

  @override
  void dispose() {
    _land?.dispose();
    super.dispose();
  }

  void _setze(UrAugenblick a) {
    _moment = a;
    _jahr = a.jahr.toDouble();
    _kuppel = a.kuppel;
    _blick = a.blick;
    _sonne = a.sonne;
    _sternzeit = sternzeitFuer(a.sonne, _jahr, _ort.breite) ?? a.sternzeit;
  }

  void _neuesJahr(double j) => setState(() {
        _jahr = j.clamp(-9999, 2026);
        _moment = null;
        _sternzeit = sternzeitFuer(_sonne, _jahr, _ort.breite) ?? _sternzeit;
      });

  void _ziehe(DragUpdateDetails d, double breite) => setState(() {
        _moment = null;
        if (_kuppel) {
          _sonne = UrSonne.keine;
          _sternzeit = (_sternzeit + d.delta.dx * 0.35) % 360;
        } else {
          _blick = (_blick - d.delta.dx * UrhimmelMaler.weite / breite) % 360;
        }
      });

  @override
  Widget build(BuildContext context) {
    final akzent = context.wb.palette(WBWorld.ursprung).primary;
    final stern = naechsterPolstern(_jahr);
    final abstand = polAbstand(stern.nr, _jahr);
    final name = urSternNamen[stern.nr];
    final grad = abstand.toStringAsFixed(1).replaceAll('.', ',');
    final polText = abstand < 6 && name != null
        ? '$name steht $grad Grad neben dem Himmelspol.'
        : abstand < 6
            ? 'Ein Stern ohne eigenen Namen steht $grad Grad neben dem '
                'Himmelspol.'
            : 'Am Himmelspol steht kein heller Stern.';
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Himmelswissen der Alten',
      children: [
        const Text(
            'Die Erdachse taumelt in rund 26.000 Jahren einmal im Kreis. '
            'Stell ein Jahr ein und sieh, was die Menschen damals sahen.',
            style: fundText),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final o in urOrte)
            ChoiceChip(
              label: Text(o.name),
              selected: o.id == _ort.id,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onSelected: (_) => setState(() {
                _ort = o;
                _setze(o.augenblicke.first);
              }),
            ),
        ]),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, c) {
          final hoehe = _kuppel ? c.maxWidth.clamp(280.0, 560.0) : 300.0;
          return Semantics(
            image: true,
            label: _kuppel
                ? 'Ganzer Himmel über ${_ort.name}, ${jahrText(_jahr)}. '
                    '$polText'
                : 'Blick zum Horizont in ${_ort.name}, ${jahrText(_jahr)}. '
                    '$polText',
            child: GestureDetector(
              onHorizontalDragUpdate: (d) => _ziehe(d, c.maxWidth),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: hoehe,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: UrhimmelMaler(
                      jahr: _jahr,
                      breite: _ort.breite,
                      sternzeit: _sternzeit,
                      kuppel: _kuppel,
                      blick: _blick,
                      sonne: _sonne,
                      bilder: _bilder,
                      akzent: akzent,
                      schrift: DefaultTextStyle.of(context).style.fontFamily,
                      land: _land,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(jahrText(_jahr),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600)),
        ),
        Row(children: [
          IconButton(
            tooltip: '100 Jahre zurück',
            onPressed: () => _neuesJahr(_jahr - 100),
            icon: const Icon(Icons.remove, size: 19),
          ),
          Expanded(
            child: Slider(
              min: -9999,
              max: 2026,
              value: _jahr.clamp(-9999, 2026),
              semanticFormatterCallback: jahrText,
              onChanged: _neuesJahr,
            ),
          ),
          IconButton(
            tooltip: '100 Jahre vor',
            onPressed: () => _neuesJahr(_jahr + 100),
            icon: const Icon(Icons.add, size: 19),
          ),
        ]),
        Text(polText, style: fundText),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: [
          ChoiceChip(
            label: const Text('Zum Horizont'),
            selected: !_kuppel,
            onSelected: (_) => setState(() => _kuppel = false),
          ),
          ChoiceChip(
            label: const Text('Ganzer Himmel'),
            selected: _kuppel,
            onSelected: (_) => setState(() => _kuppel = true),
          ),
          FilterChip(
            label: const Text('Bilder und Namen'),
            selected: _bilder,
            onSelected: (v) => setState(() => _bilder = v),
          ),
        ]),
        const SizedBox(height: 4),
        const Text('Himmel drehen', style: fundLeise),
        Slider(
          max: 360,
          value: _sternzeit % 360,
          semanticFormatterCallback: (v) =>
              'Himmel um ${v.round()} Grad gedreht',
          onChanged: (v) => setState(() {
            _moment = null;
            _sonne = UrSonne.keine;
            _sternzeit = v;
          }),
        ),
        WissenTitel('${_ort.name}, ${_ort.land}'),
        Text(_ort.satz, style: fundText),
        const SizedBox(height: 6),
        for (final a in _ort.augenblicke)
          _AugenblickZeile(
            a,
            offen: a == _moment,
            akzent: akzent,
            onTap: () => setState(() => _setze(a)),
          ),
        for (final w in _ort.originale) FundOriginalZeile(w),
        const WissenTitel('So ist gerechnet'),
        const Text(
            'Gezeigt sind rund 1000 Sterne mit ihrer Eigenbewegung. Die '
            'Wanderung der Achse folgt der Langzeitformel von Vondrák, '
            'Capitaine und Wallace. Der Horizont ist eben gedacht, ohne Berge '
            'und ohne Dunst. Die Sternbilder sind unsere heutigen, die alten '
            'Völker sahen andere. Die goldene Linie im ganzen Himmel ist der '
            'Weg des Pols seit 10.000 v. Chr.',
            style: fundText),
        const SizedBox(height: 8),
        for (final q in [..._ort.quellen, ...urHimmelQuellen])
          QuelleLink(q.name, q.url),
      ],
    );
  }
}

class _AugenblickZeile extends StatelessWidget {
  const _AugenblickZeile(this.a,
      {required this.offen, required this.akzent, required this.onTap});
  final UrAugenblick a;
  final bool offen;
  final Color akzent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stand = switch (a.stand) {
      UrStand.belegt => 'Messungen liegen vor',
      UrStand.umstritten => 'Mehrere Versionen',
      UrStand.widerlegt => 'Offiziell bestritten',
    };
    return Semantics(
      button: true,
      selected: offen,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.visibility_outlined,
                size: 19, color: offen ? akzent : Colors.white54),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.titel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text('${jahrText(a.jahr)}. Quellenlage: $stand',
                        style: TextStyle(color: akzent, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(a.text, style: fundText),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }
}
