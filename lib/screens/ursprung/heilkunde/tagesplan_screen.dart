// Small healthy habits: choose some, tick them off every day. The plan and
// the ticks stay on the phone.

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/alltag.dart';
import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import '../../shared/akten/akten_screen.dart';
import 'hausapotheke_screen.dart' show heilDatum;
import 'heilkunde_teile.dart';

class TagesplanScreen extends StatefulWidget {
  const TagesplanScreen({super.key, this.heute});

  /// For tests.
  final DateTime? heute;

  @override
  State<TagesplanScreen> createState() => _TagesplanScreenState();
}

class _TagesplanScreenState extends State<TagesplanScreen> {
  static const _keyPlan = 'heilkunde_plan';
  static const _keyGetan = 'heilkunde_getan';

  Set<String> _plan = {};

  /// Date to ticked habits, kept for the last seven days.
  Map<String, List<String>> _getan = {};

  DateTime get _tag => widget.heute ?? DateTime.now();
  List<String> get _woche => [
        for (var i = 6; i >= 0; i--)
          heilDatum(DateTime(_tag.year, _tag.month, _tag.day - i)),
      ];
  List<String> get _heute => _getan[heilDatum(_tag)] ?? const [];

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final p = await SharedPreferences.getInstance();
      final roh = p.getString(_keyGetan);
      final getan = <String, List<String>>{
        if (roh != null)
          for (final e in (jsonDecode(roh) as Map<String, dynamic>).entries)
            e.key: [for (final n in e.value as List) '$n'],
      };
      if (!mounted) return;
      setState(() {
        _plan = {...?p.getStringList(_keyPlan)};
        _getan = getan;
      });
    } catch (_) {
      _melde();
    }
  }

  void _melde() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Das Speichern auf dem Handy hat nicht geklappt. '
            'Bitte versuch es noch einmal.')));
  }

  Future<void> _sichern() async {
    try {
      final p = await SharedPreferences.getInstance();
      final woche = _woche.toSet();
      final ok = await p.setStringList(_keyPlan, _plan.toList()) &&
          await p.setString(
            _keyGetan,
            jsonEncode({
              for (final e in _getan.entries)
                if (woche.contains(e.key)) e.key: e.value,
            }),
          );
      if (!ok) _melde();
    } catch (_) {
      _melde();
    }
  }

  void _waehle(Gewohnheit g) {
    setState(() =>
        _plan.contains(g.name) ? _plan.remove(g.name) : _plan.add(g.name));
    unawaited(_sichern());
  }

  void _hake(Gewohnheit g) {
    setState(() {
      final liste = [..._heute];
      liste.contains(g.name) ? liste.remove(g.name) : liste.add(g.name);
      _getan[heilDatum(_tag)] = liste;
    });
    unawaited(_sichern());
  }

  @override
  Widget build(BuildContext context) {
    final meine = [
      for (final g in gewohnheiten)
        if (_plan.contains(g.name)) g,
    ];
    final fertig = meine.where((g) => _heute.contains(g.name)).length;
    final tage = _woche.where((t) => (_getan[t] ?? const []).isNotEmpty).length;
    final zeiten = {for (final g in gewohnheiten) g.zeit};
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Mein Tagesplan',
      children: [
        const AktenBildKarte(WBWorld.ursprung, tagesplanBild),
        if (meine.isEmpty)
          const Text(
            'Such dir unten zwei oder drei kleine Gewohnheiten aus. Sie '
            'stehen dann hier, und du hakst sie jeden Tag ab.',
            style: jlText,
          )
        else ...[
          const WissenTitel('Heute'),
          Text(
            '$fertig von ${meine.length} geschafft. In den letzten sieben '
            'Tagen warst du an $tage ${tage == 1 ? 'Tag' : 'Tagen'} dabei.',
            style: jlText,
          ),
          for (final g in meine)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _heute.contains(g.name),
              onChanged: (_) => _hake(g),
              title: Text(g.name, style: jlText),
              subtitle: Text('${g.zeit}, ${g.minuten} Minuten', style: jlSub),
            ),
        ],
        for (final z in zeiten) ...[
          WissenTitel(z),
          for (final g in gewohnheiten)
            if (g.zeit == z) _Karte(g, _plan.contains(g.name), _waehle),
        ],
        const SizedBox(height: 8),
        const Text(
          'Deine Auswahl und deine Haken bleiben auf diesem Handy.',
          style: jlSub,
        ),
        const HeilHinweis(),
      ],
    );
  }
}

class _Karte extends StatelessWidget {
  const _Karte(this.g, this.drin, this.onWahl);
  final Gewohnheit g;
  final bool drin;
  final ValueChanged<Gewohnheit> onWahl;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${g.name}, ${g.minuten} Min.',
              style: jlText.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(g.text, style: jlText),
            TextButton.icon(
              onPressed: () => onWahl(g),
              icon: Icon(drin ? Icons.check_circle : Icons.circle_outlined),
              label: Text(drin ? 'Steht in deinem Plan' : 'In meinen Plan'),
            ),
          ],
        ),
      );
}
