// Voices, rods and shared memories: riddles of perception, shown in
// "Übernatürliches".

import 'akten_modell.dart';
import 'bewusstsein.dart';

const sinneBereich = AktenBereich(
  id: 'raetsel_sinne',
  titel: 'Rätsel der Wahrnehmung',
  kurz: 'Stimmen auf Tonband, Wünschelrute und falsche Erinnerungen',
  einleitung:
      'Manche hören Stimmen im Rauschen, andere spüren Wasser unter der Erde, und viele erinnern sich an etwas, das es so nie gab. Du liest, was erzählt wird, und kannst einiges selbst ausprobieren.',
  foto: 'assets/ghosts/irrlicht.webp',
  hinweis:
      'Die Versuche sind harmlos. Wenn dir dabei unwohl wird, hör einfach auf. Bei seelischer Belastung ist die Telefonseelsorge rund um die Uhr kostenfrei da: 0800 1110111.',
  themen: [akteTonband, akteWuenschelrute, akteMandela],
);
