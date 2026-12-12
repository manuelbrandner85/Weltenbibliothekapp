// Progress shown in the app: node stand.mjs <leer|review|pruefung|korrektur|bilder>
import { setRow } from './lib.mjs';

const steps = {
  leer: { status: 'failed', progress: 100, step: null, error: 'Claude hat nichts geändert. Bitte mit Nachbessern genauer beschreiben.' },
  review: { progress: 55, step: 'Zweite Instanz prüft den Code' },
  pruefung: { status: 'checking', progress: 65, step: 'Tests, Bilder und Bau laufen' },
  korrektur: { progress: 85, step: 'Zweite Prüfung nach Korrektur' },
  bilder: { progress: 95, step: 'Vorschaubilder werden hochgeladen' },
};
const patch = steps[process.argv[2]];
if (patch) await setRow(patch);
