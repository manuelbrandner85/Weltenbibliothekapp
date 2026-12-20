// Released files about the remote viewing tests, read directly in the app.

import 'modell.dart';

class RvAkte {
  const RvAkte(this.titel, this.unter, this.fund, this.erklaerungen);

  final String titel;
  final String unter;
  final Fund fund;

  /// Page of the scan to an explanation in plain German.
  final Map<int, String> erklaerungen;
}

const _cia = 'CIA, Freedom of Information Act, Kopie im Internet Archive';

const rvAkten = <RvAkte>[
  RvAkte(
    'Die Anleitung von 1978',
    'So sollten die Versuche ablaufen',
    Fund('CIA-RDP96-00787R000500400001-4', 1,
        'Standard Remote-Viewing Protocol, SRI International, November 1978',
        herkunft: _cia),
    {
      1: 'Die Ziele sollen sich klar unterscheiden, zum Beispiel Brücken, '
          'Türme, Brunnen und Gärten. Jedes Ziel kommt in einen nummerierten '
          'Umschlag, und die Umschläge liegen im Tresor.',
      2: 'Die Versuchsperson soll sagen, was sie wahrnimmt, und nicht raten, '
          'was es ist. Ein rundes Stück blaues Metall ist erst einmal nur '
          'das.',
      3: 'Ein Zufallszahlen-Taschenrechner wählt den Umschlag. Der wird erst '
          'unterwegs geöffnet.',
      5: 'Am Ende muss jemand blind zuordnen, welche Beschreibung zu welchem '
          'Ziel gehört. Ohne diesen Schritt kann man in jede Beschreibung '
          'etwas hineinlesen.',
    },
  ),
  RvAkte(
    'Der Bericht von 1974',
    'Neun Versuche mit Pat Price',
    Fund('CIA-RDP96-00787R000500410001-3', 4,
        'Remote Viewing of Natural Targets, SRI, August 1974',
        herkunft: _cia),
    {
      4: 'Zwölf Orte rund um das Institut standen auf einer geheimen Liste. '
          'Ein Team fuhr hin, die Versuchsperson blieb im Labor.',
      5: 'Fünf Prüfer bekamen die Niederschriften ohne Namen und gemischt. '
          'Sie sollten sie den neun Orten zuordnen.',
      6: 'Sechs der neun Beschreibungen wurden richtig zugeordnet. Die '
          'Forscher errechneten dafür eine Zufallswahrscheinlichkeit von '
          'etwa 6 zu 10.000.',
    },
  ),
  RvAkte(
    'Das Urteil von 1995',
    'Warum das Programm endete',
    Fund('CIA-RDP96-00791R000200180006-4', 6,
        'An Evaluation of Remote Viewing, American Institutes for Research, 1995',
        herkunft: _cia),
    {
      6: 'Die Prüfer fanden im Labor mehr Treffer, als der Zufall erwarten '
          'lässt. Sie schreiben aber auch: Ob das an einer besonderen Gabe '
          'liegt oder an der Versuchsweise, ist unklar.',
      7: 'Für die Geheimdienste war es nutzlos. Kein einziges Mal wurde eine '
          'Aktion auf diese Angaben gestützt.',
      8: 'Das Fazit: Der Einsatz wird nicht weiter empfohlen.',
    },
  ),
];
