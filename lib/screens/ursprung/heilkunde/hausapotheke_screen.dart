// Checklist for the medicine cabinet. Everything stays on the phone.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/alltag.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import '../../shared/akten/akten_screen.dart';
import 'heilkunde_teile.dart';

String heilDatum(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}'
    '.${t.year}';

class HausapothekeScreen extends StatefulWidget {
  const HausapothekeScreen({super.key});

  @override
  State<HausapothekeScreen> createState() => _HausapothekeScreenState();
}

class _HausapothekeScreenState extends State<HausapothekeScreen> {
  static const _keyDa = 'heilkunde_apotheke';
  static const _keyNummer = 'heilkunde_giftnotruf';
  static const _keyDurchsicht = 'heilkunde_apotheke_durchsicht';

  final _nummer = TextEditingController();
  Set<String> _da = {};
  String _durchsicht = '';

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  @override
  void dispose() {
    _nummer.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _da = {...?p.getStringList(_keyDa)};
        _nummer.text = p.getString(_keyNummer) ?? '';
        _durchsicht = p.getString(_keyDurchsicht) ?? '';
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

  Future<void> _sichern(Future<bool> Function(SharedPreferences p) wie) async {
    try {
      if (!await wie(await SharedPreferences.getInstance())) _melde();
    } catch (_) {
      _melde();
    }
  }

  void _umschalten(String name) {
    setState(() => _da.contains(name) ? _da.remove(name) : _da.add(name));
    unawaited(_sichern((p) => p.setStringList(_keyDa, _da.toList())));
  }

  @override
  Widget build(BuildContext context) {
    final alle = [for (final g in hausapotheke) ...g.dinge];
    final vorhanden = alle.where((d) => _da.contains(d.name)).length;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Hausapotheke',
      children: [
        const AktenBildKarte(WBWorld.ursprung, apothekeBild),
        Text(
          '$vorhanden von ${alle.length} Dingen hast du im Haus. Tipp an, was '
          'schon da ist.',
          style: jlText,
        ),
        for (final g in hausapotheke) ...[
          WissenTitel(g.name),
          for (final d in g.dinge)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _da.contains(d.name),
              onChanged: (_) => _umschalten(d.name),
              title: Text(d.name, style: jlText),
              subtitle: Text('${d.wozu} ${d.hinweis}', style: jlSub),
            ),
        ],
        const WissenTitel('Dein Giftnotruf'),
        const Text(
          'Such die Nummer für dein Bundesland heraus und schreib sie hier '
          'auf. Sie bleibt auf diesem Handy.',
          style: jlText,
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nummer,
          keyboardType: TextInputType.phone,
          style: jlText,
          decoration: const InputDecoration(labelText: 'Telefonnummer'),
          onChanged: (t) =>
              unawaited(_sichern((p) => p.setString(_keyNummer, t.trim()))),
        ),
        const WissenTitel('So bleibt alles in Ordnung'),
        for (final r in apothekeRegeln)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(r, style: jlText),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            final heute = heilDatum(DateTime.now());
            setState(() => _durchsicht = heute);
            unawaited(_sichern((p) => p.setString(_keyDurchsicht, heute)));
          },
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Heute durchgesehen'),
        ),
        if (_durchsicht.isNotEmpty)
          Text('Zuletzt durchgesehen am $_durchsicht', style: jlSub),
        const HeilHinweis(),
      ],
    );
  }
}
