// What a life path needs, and how the numbers of everyday life fit to it.

import 'spirit_calculations/numerology_engine.dart';

/// Need, step for today and question for the life paths 1 to 9.
const _paths = [
  (
    'eigene Entscheidungen',
    'Entscheide heute eine kleine Sache ganz allein, ohne zu fragen.',
    'Wo wartest du auf eine Erlaubnis, die du gar nicht brauchst?',
  ),
  (
    'Nähe und ein gutes Miteinander',
    'Sag heute einmal offen, was du selbst möchtest, bevor du nachgibst.',
    'Wo gibst du nach, obwohl du etwas anderes willst?',
  ),
  (
    'Ausdruck und leichte Momente',
    'Erzähl heute jemandem eine Idee, die du sonst für dich behältst.',
    'Was würdest du gern zeigen, traust dich aber nicht?',
  ),
  (
    'Ordnung und Verlässlichkeit',
    'Schreib drei Aufgaben auf und mach heute nur die erste fertig.',
    'Welche Regel in deinem Alltag hilft dir nicht mehr?',
  ),
  (
    'Abwechslung und Bewegung',
    'Probier heute eine Kleinigkeit aus, die du noch nie gemacht hast.',
    'Was soll in deinem Leben bleiben, auch wenn sich vieles ändert?',
  ),
  (
    'ein Zuhause und Menschen, für die du da sein kannst',
    'Tu heute zuerst etwas für dich und erst dann etwas für andere.',
    'Wer kümmert sich eigentlich um dich?',
  ),
  (
    'Stille und Zeit zum Nachdenken',
    'Nimm dir heute eine Viertelstunde, in der niemand etwas von dir will.',
    'Mit wem könntest du teilen, was du herausgefunden hast?',
  ),
  (
    'Ziele und sichtbare Ergebnisse',
    'Schreib auf, was diese Woche für dich ein gutes Ergebnis wäre.',
    'Woran merkst du, dass du genug geschafft hast?',
  ),
  (
    'einen Sinn und Menschen, denen du helfen kannst',
    'Gib heute etwas weg oder bring etwas Altes zu Ende.',
    'Was trägst du noch mit dir, obwohl es vorbei ist?',
  ),
];

/// Need, step and question of a life path. Master numbers count as their base
/// number. Null for 0.
(String, String, String)? lifePathTexts(int lifePath) {
  final n = NumerologyEngine.reduceMaster(lifePath);
  return n >= 1 && n <= 9 ? _paths[n - 1] : null;
}

enum EverydayThing {
  home('Deine Adresse'),
  phone('Deine Telefonnummer'),
  plate('Dein Kennzeichen');

  const EverydayThing(this.label);
  final String label;
}

const _everydayThemes = [
  'Eigenständigkeit',
  'Miteinander',
  'Kreativität',
  'Ordnung',
  'Veränderung',
  'Familie',
  'Stille',
  'Erfolg',
  'Abschließen und Weitergeben',
];

const _tips = {
  EverydayThing.home: [
    'Such dir zu Hause einen Platz aus, über den nur du bestimmst.',
    'Stell zwei Stühle so hin, dass man sich beim Reden ansieht.',
    'Häng etwas auf, das du selbst gemacht oder fotografiert hast.',
    'Gib einem Ding, das du ständig suchst, einen festen Platz.',
    'Stell ein Möbelstück oder eine Pflanze an einen neuen Ort.',
    'Deck heute den Tisch schön, auch wenn du allein isst.',
    'Richte eine Ecke ohne Handy und Fernseher ein.',
    'Räum deinen Arbeitsplatz frei, bis nur noch eine Aufgabe daliegt.',
    'Nimm drei Dinge aus einem Schrank und gib sie weiter.',
  ],
  EverydayThing.phone: [
    'Ruf heute selbst an, statt auf einen Anruf zu warten.',
    'Schreib einem Menschen, der dir guttut, eine ehrliche Zeile.',
    'Schick jemandem eine Sprachnachricht, die ihn zum Lachen bringt.',
    'Lösche zehn Nachrichten oder Apps, die du nicht mehr brauchst.',
    'Melde dich bei jemandem, von dem du lange nichts gehört hast.',
    'Ruf heute jemanden aus deiner Familie oder einen alten Freund an.',
    'Schalte dein Handy heute eine Stunde lang stumm.',
    'Erledige den einen Anruf, den du vor dir herschiebst.',
    'Bedank dich heute mit einer Nachricht bei jemandem.',
  ],
  EverydayThing.plate: [
    'Fahr bald allein an einen Ort, den nur du aussuchst.',
    'Nimm bei der nächsten Fahrt jemanden mit.',
    'Such für die nächste Fahrt Musik aus, bei der du mitsingst.',
    'Räum das Auto auf und prüf, ob Warnweste und Verbandskasten da sind.',
    'Nimm bei der nächsten Fahrt eine Strecke, die du nicht kennst.',
    'Plan einen kleinen Ausflug mit Menschen, die du magst.',
    'Fahr die nächste Strecke ohne Radio.',
    'Verbinde die nächste Fahrt mit einer Sache, die du erledigen willst.',
    'Nimm bei der nächsten Fahrt etwas mit, das du abgeben kannst.',
  ],
};

/// Compares an everyday number with the life path: meaning and one tip. The tip
/// gives the life path what it needs. Without a life path it follows [number].
/// Null if [number] is not 1 to 9.
(String, String)? everydayTexts(
    EverydayThing thing, int number, int? lifePath) {
  if (number < 1 || number > 9) return null;
  final start = '${thing.label} hat die Zahl $number und steht für '
      '${_everydayThemes[number - 1]}.';
  final path = lifePath == null ? null : lifePathTexts(lifePath);
  if (path == null) {
    return (
      '$start Trag dein Geburtsdatum im Profil ein, dann siehst du hier auch, '
          'wie das zu deiner Lebenszahl passt.',
      _tips[thing]![number - 1],
    );
  }
  final own = NumerologyEngine.reduceMaster(lifePath!);
  return (
    own == number
        ? '$start Das ist auch die Zahl deines Lebenswegs. Du brauchst '
            '${path.$1}, und das passt gut zusammen.'
        : '$start Mit der Lebenszahl $lifePath brauchst du vor allem '
            '${path.$1}. Das kannst du dir selbst dazuholen.',
    _tips[thing]![own - 1],
  );
}
