// Last step when a run fails or is cancelled: keep the app honest.
import { getRow, handy, melde, setRow } from './lib.mjs';

const row = await getRow();
if (!row || !['planning', 'building', 'checking'].includes(row.status)) process.exit(0);
if (process.env.WAS_CANCELLED === 'true') {
  await setRow({ status: 'cancelled', step: null, warte_bis: null });
} else {
  const error = 'Der Ablauf ist unterwegs abgebrochen. Was schon fertig war, ist gesichert. Tippe „Nochmal“, dann geht es dort weiter.';
  await setRow({ status: 'failed', step: null, warte_bis: null, error });
  await melde('fehler', error);
  await handy('Werkstatt: abgebrochen', row.title || 'Dein Auftrag wurde unterbrochen.');
}
