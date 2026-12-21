// The questionnaire, one question after the other. Every answer is kept at
// once, so it can be continued later.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/ayurveda_fragen.dart';
import '../../../services/energie/ayurveda_ablage.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../jahreslauf/jahreslauf_teile.dart';
import 'reiki_sitzung_screen.dart';

class AyurvedaFragenScreen extends StatefulWidget {
  const AyurvedaFragenScreen({super.key});

  @override
  State<AyurvedaFragenScreen> createState() => _AyurvedaFragenScreenState();
}

class _AyurvedaFragenScreenState extends State<AyurvedaFragenScreen> {
  Map<String, Dosha> _antworten = {};
  int _nr = 0;
  bool _bereit = false;
  bool _speichert = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final offen = await AyurvedaAblage.offen();
    if (!mounted) return;
    final erste = doshaFragen.indexWhere((f) => !offen.containsKey(f.id));
    setState(() {
      _antworten = {...offen};
      _nr = erste < 0 ? doshaFragen.length - 1 : erste;
      _bereit = true;
    });
  }

  Future<void> _antworte(Dosha d) async {
    setState(() {
      _antworten[doshaFragen[_nr].id] = d;
      if (_nr < doshaFragen.length - 1) _nr++;
    });
    final ok = await AyurvedaAblage.setOffen({..._antworten});
    if (!ok && mounted) {
      WBToast.error(context, 'Deine Antwort konnte nicht gespeichert werden.');
    }
  }

  Future<void> _fertig() async {
    setState(() => _speichert = true);
    final ok = await AyurvedaAblage.merke(
        AyurvedaEintrag(DateTime.now(), {..._antworten}));
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      return;
    }
    setState(() => _speichert = false);
    WBToast.error(context,
        'Dein Ergebnis konnte nicht gespeichert werden. Versuch es noch einmal.');
  }

  @override
  Widget build(BuildContext context) {
    final f = doshaFragen[_nr];
    final gewaehlt = _antworten[f.id];
    final alle = _antworten.length == doshaFragen.length;
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Ayurveda-Fragen',
      children: !_bereit
          ? const [Center(child: CircularProgressIndicator(color: jlGold))]
          : [
              const Text(
                'Antworte so, wie du die meiste Zeit deines Lebens warst, '
                'nicht nur diese Woche.',
                style: jlSub,
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: _antworten.length / doshaFragen.length,
                color: jlGold,
                backgroundColor: Colors.white12,
              ),
              const SizedBox(height: 8),
              Text(
                'Frage ${_nr + 1} von ${doshaFragen.length}, ${f.teil}',
                style: jlSub,
              ),
              const SizedBox(height: 14),
              Text(
                f.frage,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              for (final d in Dosha.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    button: true,
                    selected: d == gewaehlt,
                    child: JlKarte(
                      onTap: () => unawaited(_antworte(d)),
                      children: [
                        Row(children: [
                          Icon(
                            d == gewaehlt
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: d == gewaehlt ? jlGold : Colors.white54,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(f.antwort(d), style: jlText)),
                        ]),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              if (alle)
                UebungsKnopf(
                  'Ergebnis ansehen',
                  icon: Icons.check_circle_outline,
                  onTap: _speichert ? null : () => unawaited(_fertig()),
                ),
              Row(children: [
                if (_nr > 0)
                  TextButton(
                    style: TextButton.styleFrom(
                        foregroundColor: Colors.white70,
                        minimumSize: const Size(0, 48)),
                    onPressed: () => setState(() => _nr--),
                    child: const Text('Zurück'),
                  ),
                const Spacer(),
                if (gewaehlt != null && _nr < doshaFragen.length - 1)
                  TextButton(
                    style: TextButton.styleFrom(
                        foregroundColor: jlGold,
                        minimumSize: const Size(0, 48)),
                    onPressed: () => setState(() => _nr++),
                    child: const Text('Weiter'),
                  ),
              ]),
            ],
    );
  }
}
