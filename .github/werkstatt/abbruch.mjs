// Last step when a run fails or is cancelled: keep the app honest.
import { getRow, setRow } from './lib.mjs';

const row = await getRow();
if (!row || ['cancelled', 'ready', 'merged', 'awaiting_answers', 'reverted'].includes(row.status)) process.exit(0);
if (process.env.WAS_CANCELLED === 'true') {
  await setRow({ status: 'cancelled', step: null });
} else {
  await setRow({ status: 'failed', step: null, error: 'Der Ablauf ist unterwegs abgebrochen. Mit Nachbessern erneut starten.' });
}
