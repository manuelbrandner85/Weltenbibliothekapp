// "Spuk-Prüfer": names possible causes, what is left over stays open.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';

/// What somebody noticed, a possible cause and how to check it.
const unseenSigns = [
  (
    'Kopfweh, Schwindel oder Übelkeit im Haus',
    'Kohlenmonoxid',
    'Das Gas riecht nicht und ist lebensgefährlich. Es kommt aus Ofen, Therme, '
        'Kamin oder Grill. Sofort Fenster auf, alle raus, 112 anrufen.',
  ),
  (
    'Wach im Bett, aber gelähmt',
    'Schlafstarre',
    'Der Körper schläft noch, der Kopf ist wach. Oft spürt man dabei jemanden '
        'im Raum. Schreib auf, ob es immer beim Aufwachen oder Einschlafen kommt.',
  ),
  (
    'Schritte oder Klopfen',
    'Holz, Rohre oder Tiere',
    'Holz und Heizung knacken, wenn es kälter wird. Marder und Mäuse laufen '
        'nachts. Notiere eine Woche lang Uhrzeit, Wetter und Heizung.',
  ),
  (
    'Stimme oder Name gerufen',
    'Halbschlaf oder Nachbarn',
    'Beim Einschlafen hören viele gesunde Menschen Stimmen. Hörst du sie auch '
        'am Tag oder machen sie Angst, sprich mit deinem Arzt.',
  ),
  (
    'Kalte Stelle',
    'Zugluft',
    'Halte einen dünnen Papierstreifen an Fenster, Tür und Steckdose. Bewegt '
        'er sich, zieht es dort.',
  ),
  (
    'Gestalt im Augenwinkel',
    'Das Auge ergänzt',
    'Am Rand sehen wir unscharf, und das Gehirn macht schnell einen Menschen '
        'daraus. Mach Licht an und sieh nach, was dort hängt oder steht.',
  ),
  (
    'Licht oder Geräte gehen von selbst an',
    'Strom oder Funk',
    'Ein loser Kontakt, ein Zeitplan oder die Fernbedienung der Nachbarn kann '
        'es sein. Flackert es im ganzen Haus, ruf einen Elektriker.',
  ),
  (
    'Dinge liegen woanders',
    'Vergessen oder Mitbewohner',
    'Mach jeden Abend ein Foto von der Stelle und vergleiche es am Morgen.',
  ),
  (
    'Einen Verstorbenen gespürt',
    'Nähe in der Trauer',
    'Sehr viele Trauernde erleben das. Es ist keine Krankheit. Wenn es dir '
        'guttut, darf es einfach sein.',
  ),
];

class UnseenCheckerScreen extends StatefulWidget {
  const UnseenCheckerScreen({super.key});

  @override
  State<UnseenCheckerScreen> createState() => _UnseenCheckerScreenState();
}

class _UnseenCheckerScreenState extends State<UnseenCheckerScreen> {
  final _chosen = <int>{};

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Spuk-Prüfer',
      children: [
        const Text('Was hast du erlebt? Du kannst mehreres wählen.',
            style: text),
        const SizedBox(height: 8),
        for (final (i, sign) in unseenSigns.indexed) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: const Color(0xFFEBBE3A),
            checkColor: Colors.black,
            value: _chosen.contains(i),
            onChanged: (on) => setState(
              () => on! ? _chosen.add(i) : _chosen.remove(i),
            ),
            title: Text(sign.$1, style: text),
          ),
          if (_chosen.contains(i))
            Padding(
              padding: const EdgeInsets.only(left: 48, bottom: 12),
              child: Text('Möglich: ${sign.$2}. ${sign.$3}', style: text),
            ),
        ],
        if (_chosen.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Passt nichts davon, auch nach dem Prüfen? Dann bleibt es offen. '
            'Niemand muss dir dein Erlebnis ausreden.',
            style: text,
          ),
        ],
      ],
    );
  }
}
