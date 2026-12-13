// The two lunar nodes in a birth chart.

import 'akten/akten_modell.dart';

const mondknotenErklaerung =
    'Die Mondknoten sind keine Himmelskörper. Es sind die zwei Punkte, an denen '
    'die Bahn des Mondes die Bahn der Sonne kreuzt. Nur in ihrer Nähe gibt es '
    'Finsternisse. Deshalb hießen sie früher Drachenkopf und Drachenschwanz: '
    'Ein Drache, so sagte man, verschlingt dort die Sonne. Die Knoten wandern '
    'rückwärts durch den Tierkreis und brauchen für eine Runde etwa 18,6 '
    'Jahre.';

const mondknotenQuelle = 'https://de.wikipedia.org/wiki/Mondknoten';

const mondknotenBild = AktenBild(
  datei: 'raunaechte/mondfinsternis.webp',
  breite: 1216,
  hoehe: 806,
  text: 'Der Mond im Schatten der Erde, gesehen in Kanada 2019. Das geschieht '
      'nur nahe an einem Knoten.',
  herkunft: 'Jakub Fryš, CC BY-SA 4.0, Wikimedia Commons',
  url:
      'https://commons.wikimedia.org/wiki/File:Total_Lunar_Eclipse_2019_-_Banff.jpg',
);

/// Widder to Fische, used for both nodes.
const mondknotenThemen = [
  'mutig den ersten Schritt gehen und für dich selbst einstehen',
  'zur Ruhe kommen, genießen und auf das Eigene vertrauen',
  'neugierig fragen, zuhören und beide Seiten sehen',
  'Gefühle zeigen, für andere sorgen und ein Zuhause schaffen',
  'dich zeigen, spielen und aus dem Herzen handeln',
  'Ordnung in das Kleine bringen und anderen praktisch helfen',
  'den anderen mitdenken, teilen und Frieden schließen',
  'tief gehen, loslassen und jemandem ganz vertrauen',
  'weiter schauen, einen Sinn suchen und ehrlich sagen, was du glaubst',
  'Verantwortung tragen, dranbleiben und etwas aufbauen',
  'frei denken und dich für eine Gemeinschaft einsetzen',
  'dich treiben lassen, mitfühlen und an etwas Größeres glauben',
];

String _zeichen(List<int> signs) =>
    signs.map((s) => mondknotenThemen[s]).join(', oder ');

/// [signs] holds two entries if the day of birth lies on a change of sign.
String nordknotenText(List<int> signs) =>
    'Astrologen lesen aus ihm, was du im Leben lernen möchtest: '
    '${_zeichen(signs)}. Das fühlt sich oft erst ungewohnt an.';

String suedknotenText(List<int> signs) =>
    'Er liegt genau gegenüber und steht für das, was du schon gut kannst: '
    '${_zeichen(signs)}. Darauf greifst du zurück, wenn es schwierig wird.';

/// Signs the point at [longitude] can stand in, the date alone being known
/// when [exact] is false. The mean node moves 0.053 degrees a day.
List<int> knotenZeichen(double longitude, {required bool exact}) {
  int sign(double l) => (l % 360) ~/ 30;
  if (exact) return [sign(longitude)];
  return {sign(longitude + 0.027), sign(longitude - 0.027)}.toList();
}
