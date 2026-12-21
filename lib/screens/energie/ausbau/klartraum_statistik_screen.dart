// What the mornings add up to: recall, lucid nights, weeks, techniques.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/klartraum_techniken.dart';
import '../../../services/energie/klartraum_kurs.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';

class KlartraumStatistikScreen extends StatelessWidget {
  const KlartraumStatistikScreen(this.stat, {super.key});
  final KlartraumStatistik stat;

  static const _wann = [
    'Vor drei Wochen',
    'Vor zwei Wochen',
    'Letzte Woche',
    'Die letzten sieben Tage',
  ];

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Deine Statistik',
          children: stat.gesamt == 0
              ? const [
                  Text(
                      'Noch ist hier nichts. Trag morgens unter „Wie war deine '
                      'Nacht?“ ein, ob du dich an einen Traum erinnerst. Auch '
                      'ein Traum aus deinem Traumtagebuch zählt mit.',
                      style: geburtText),
                ]
              : [
                  TeilKarte(children: [
                    ZeichenZeile('Eingetragene Nächte', '${stat.gesamt}'),
                    ZeichenZeile('Erinnert',
                        '${stat.erinnert} (${stat.prozentErinnert} %)'),
                    ZeichenZeile('Davon klar', '${stat.klar}'),
                    ZeichenZeile('Morgen in Folge', '${stat.serie}'),
                  ]),
                  const WissenTitel('Vier Wochen im Vergleich'),
                  for (final (i, w) in stat.wochen.indexed)
                    _woche(_wann[i], w),
                  const Text(
                      'Der Balken zeigt die erinnerten von sieben Nächten.',
                      style: geburtKlein),
                  const WissenTitel('Nach Technik'),
                  for (final e in stat.proTechnik.entries)
                    ZeichenZeile(klartraumTechnikName(e.key),
                        '${e.value[1]} klar von ${e.value[0]}'),
                  const WissenTitel('Das heißt für dich'),
                  Text(_bedeutet(), style: geburtText),
                  const WissenTitel('Das kannst du heute tun'),
                  Text(
                      stat.prozentErinnert < 50
                          ? 'Bleib morgen nach dem Aufwachen zwei Minuten still '
                              'liegen und frag dich: Wo war ich eben?'
                          : 'Lies heute Abend deinen letzten Traum und such die '
                              'Stelle, an der du es hättest merken können.',
                      style: geburtText),
                ],
        ),
      );

  String _bedeutet() {
    if (stat.gesamt < 7) {
      return 'Nach einer Woche wird das Bild klarer. Bis dahin zählt nur, dass '
          'du dranbleibst.';
    }
    if (stat.klar > 0) {
      final wie =
          stat.klar == 1 ? 'eine klare Nacht' : '${stat.klar} klare Nächte';
      return 'Du hattest schon $wie. Schau nach, was dir dabei geholfen hat. '
          'Bei wenigen Nächten sagt der Vergleich der Techniken noch nicht '
          'viel.';
    }
    return stat.prozentErinnert < 50
        ? 'Dein nächster Schritt ist das Erinnern. Klarträume fallen leichter, '
            'wenn Träume überhaupt bleiben.'
        : 'Du erinnerst dich gut. Das ist die beste Grundlage. Der erste '
            'Klartraum kann noch auf sich warten lassen.';
  }

  static Widget _woche(String name, List<int> w) => Semantics(
        label: '$name: ${w[1]} von ${w[0]} eingetragenen Nächten erinnert, '
            '${w[2]} klar',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: geburtText),
              Text(
                  w[0] == 0
                      ? 'kein Eintrag'
                      : '${w[1]} von ${w[0]} erinnert, ${w[2]} klar',
                  style: geburtKlein),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: w[1] / 7,
                  minHeight: 8,
                  backgroundColor: Colors.white12,
                  color: geburtAkzent,
                ),
              ),
            ],
          ),
        ),
      );
}
