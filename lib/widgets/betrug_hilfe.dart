// Shown when a text looks like fraud: what to do right now, with the
// numbers and pages of police, banks and consumer advice.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import 'welten/wissen_bausteine.dart';

const betrugSchritte = [
  'Überweise nichts, klick nichts an und nenn keine Zahlen. Bei einem Anruf: '
      'leg auf. Das ist nicht unhöflich.',
  'Ruf selbst an, unter der Nummer, die du schon kennst. Nimm nicht die '
      'Nummer aus der Nachricht und drück nicht auf Rückruf.',
  'Hast du schon Daten eingegeben? Lass Karte und Konto sperren, Telefon '
      '116 116, rund um die Uhr, aus dem Ausland +49 116 116. In Österreich '
      'und der Schweiz ruf direkt deine Bank an.',
  'Hast du schon überwiesen? Ruf sofort deine Bank an. Manchmal lässt sich '
      'das Geld noch aufhalten.',
  'Sag der Polizei Bescheid, Telefon 110, in Österreich 133, in der Schweiz '
      '117. Heb die Nachricht und alle Belege auf.',
];

class BetrugHilfe extends StatelessWidget {
  const BetrugHilfe({super.key});

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Das könnte Betrug sein. So gehst du vor:',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        for (var i = 0; i < betrugSchritte.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('${i + 1}. ${betrugSchritte[i]}', style: text),
          ),
        const SizedBox(height: 10),
        const QuelleLink('Polizei, Enkeltrick und Schockanrufe',
            'https://www.polizei-beratung.de/themen-und-tipps/betrug/enkeltrick/'),
        const QuelleLink('Polizei, Liebesbetrug im Internet',
            'https://www.polizei-beratung.de/themen-und-tipps/betrug/scamming/'),
        const QuelleLink(
            'Sperr-Notruf 116 116', 'https://www.sperr-notruf.de/'),
        const QuelleLink('Verbraucherzentrale, aktuelle Warnungen',
            'https://www.verbraucherzentrale.de/wissen/digitale-welt/phishingradar/phishingradar-aktuelle-warnungen-6059'),
        const QuelleLink('BaFin, Warnungen vor unerlaubten Geldanlagen',
            'https://www.bafin.de/DE/Verbraucher/Finanzbetrug/finanzbetrug_node.html'),
      ],
    );
  }
}
