// "Unterdrückte Heilmethoden": nine cases, compared by the same five
// questions.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/heilmethoden.dart';
import '../../../data/energie/heilmethoden_modell.dart';
import '../../../services/energie/heilmethoden_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../verborgene_lehren/lehr_bausteine.dart';
import 'heilmethoden_fall_screen.dart';
import 'reiki_sitzung_screen.dart' show UebungsBild;

class HeilmethodenScreen extends StatefulWidget {
  const HeilmethodenScreen({super.key});

  @override
  State<HeilmethodenScreen> createState() => _HeilmethodenScreenState();
}

class _HeilmethodenScreenState extends State<HeilmethodenScreen> {
  Map<String, HeilStand> _stand = const {};
  int _frage = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final stand = await HeilSpeicher.lade();
    if (mounted) setState(() => _stand = stand);
  }

  Future<void> _oeffne(HeilFall f) async {
    await Navigator.push<void>(context,
        MaterialPageRoute<void>(builder: (_) => HeilFallScreen(fall: f)));
    if (mounted) await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final beurteilt = _stand.values.where((s) => s.urteil != null).length;
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.ursprung,
        title: 'Unterdrückte Heilmethoden',
        children: [
          const UebungsBild('energie/heilmethoden/kopf.webp',
              label: 'Alte Akten und ein Messgerät auf einem Holztisch'),
          const SizedBox(height: 14),
          const Text(
            'Neun Menschen, neun Versprechen auf Heilung. Manche wurden '
            'verfolgt, manche schadeten anderen, manche beides. Hier liegen '
            'die Papiere, und beide Versionen stehen nebeneinander.',
            style: lehrText,
          ),
          const SizedBox(height: 14),
          const HeilArztKasten(),
          const WissenTitel('Die neun Akten'),
          for (final f in heilFaelle)
            BildZeile(
              oben: _stand[f.id]?.urteil == null
                  ? f.wann
                  : '${f.wann} · ${_stand[f.id]!.urteil!.label}',
              titel: f.name,
              unter: f.titel,
              bild: f.bild?.datei,
              onTap: () => _oeffne(f),
            ),
          const WissenTitel('Alle neun im Vergleich'),
          const Text(
              'Tippe auf eine Frage und sieh, wie die Quellen sie bei '
              'jedem beantworten.',
              style: lehrText),
          const SizedBox(height: 6),
          for (var i = 0; i < heilFragen.length; i++) _fragenZeile(i),
          const SizedBox(height: 10),
          Text(heilFragen[_frage].warum, style: lehrSoft),
          const SizedBox(height: 10),
          _vergleich(),
          const WissenTitel('Dein Stand'),
          Text(
            beurteilt == 0
                ? 'Du hast noch keinen Fall beurteilt. Öffne eine Akte, '
                    'beantworte die fünf Fragen und bilde dir dein Urteil.'
                : 'Du hast $beurteilt von ${heilFaelle.length} Fällen '
                    'beurteilt.'
                    '${_urteile()}',
            style: lehrText,
          ),
        ],
      ),
    );
  }

  String _urteile() => [
        for (final u in HeilUrteil.values)
          if (_stand.values.any((s) => s.urteil == u))
            '\n${u.label}: ${_stand.values.where((s) => s.urteil == u).length}',
      ].join();

  Widget _fragenZeile(int i) => Semantics(
        button: true,
        selected: i == _frage,
        child: InkWell(
          onTap: () => setState(() => _frage = i),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                    width: 3, color: i == _frage ? lehrGold : Colors.white12),
              ),
            ),
            alignment: Alignment.centerLeft,
            child: Text(heilFragen[i].text,
                style: TextStyle(
                    color: i == _frage ? Colors.white : Colors.white70,
                    fontSize: 16)),
          ),
        ),
      );

  Widget _vergleich() => WBPanel(
        world: WBWorld.ursprung,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final a in HeilAntwort.values)
              if (heilZahl(_frage, a) > 0) ...[
                Text(
                    '${a.label}: ${heilZahl(_frage, a)} von '
                    '${heilFaelle.length}',
                    style: const TextStyle(
                        color: lehrGold,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                    [
                      for (final f in heilFaelle)
                        if (f.befunde[_frage].antwort == a) f.name,
                    ].join(', '),
                    style: lehrText),
                const SizedBox(height: 12),
              ],
          ],
        ),
      );
}

/// The one line about the doctor, with the free help line.
class HeilArztKasten extends StatelessWidget {
  const HeilArztKasten({super.key});

  @override
  Widget build(BuildContext context) => LehrKasten(
        titel: 'Wichtig',
        text: heilArztSatz,
        unten: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: LehrKnopf(
            'Krebsinformationsdienst öffnen',
            onTap: () => oeffneQuelle(
                context, 'https://www.krebsinformationsdienst.de/'),
          ),
        ),
      );
}
