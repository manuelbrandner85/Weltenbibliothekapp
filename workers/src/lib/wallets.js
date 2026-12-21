// Balance and last transactions of a public Bitcoin or Ethereum address.
// Every coin has more than one free source without a key: some of them refuse
// requests from servers, then the next one answers.
import { USER_AGENT } from './research.js';

const day = (seconds) => (seconds ? new Date(seconds * 1000).toISOString().split('T')[0] : null);
const short = (hash) => `${String(hash || '').slice(0, 16)}…`;

async function getJson(target, init = {}) {
  const r = await fetch(target, {
    ...init,
    headers: { 'User-Agent': USER_AGENT, Accept: 'application/json', ...init.headers },
    signal: AbortSignal.timeout(7000),
  });
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return r.json();
}

async function firstAnswer(sources, message) {
  for (const load of sources) {
    try {
      return await load();
    } catch (e) {
      console.warn('wallet source:', e.message);
    }
  }
  throw new Error(message);
}

/** Address answer of an Esplora server (mempool.space, blockstream.info). */
export function parseEsplora(address, info, list) {
  const sum = (key) => (info.chain_stats?.[key] || 0) + (info.mempool_stats?.[key] || 0);
  const transactions = (Array.isArray(list) ? list : []).slice(0, 10).map((tx) => {
    const plus = (tx.vout || []).filter((o) => o.scriptpubkey_address === address).reduce((s, o) => s + o.value, 0);
    const minus = (tx.vin || []).filter((i) => i.prevout?.scriptpubkey_address === address).reduce((s, i) => s + i.prevout.value, 0);
    const net = (plus - minus) / 1e8;
    return { hash: short(tx.txid), amount: `${net >= 0 ? '+' : ''}${net.toFixed(8)} BTC`, date: day(tx.status?.block_time) };
  });
  return {
    coin: 'Bitcoin (BTC)',
    balance: `${((sum('funded_txo_sum') - sum('spent_txo_sum')) / 1e8).toFixed(8)} BTC`,
    balanceUsd: null,
    txCount: sum('tx_count'),
    firstSeen: null,
    lastSeen: null,
    transactions,
  };
}

export function loadBtc(address) {
  const esplora = (base) => async () => {
    const [info, list] = await Promise.all([
      getJson(`${base}/address/${address}`),
      getJson(`${base}/address/${address}/txs`).catch(() => []),
    ]);
    return parseEsplora(address, info, list);
  };
  return firstAnswer(
    [esplora('https://mempool.space/api'), esplora('https://blockstream.info/api')],
    'BTC-API nicht erreichbar',
  );
}

const ethResult = (wei, txCount, transactions) => ({
  coin: 'Ethereum (ETH)',
  balance: `${(Number(wei) / 1e18).toFixed(6)} ETH`,
  balanceUsd: null,
  txCount,
  firstSeen: null,
  lastSeen: null,
  transactions,
});

/** Answers of Ethplorer, whose public demo key is called "freekey". */
export function parseEthplorer(address, info, list) {
  const own = address.toLowerCase();
  return ethResult(
    info.ETH?.rawBalance || '0',
    info.countTxs ?? null,
    (Array.isArray(list) ? list : []).slice(0, 5).map((tx) => ({
      hash: short(tx.hash),
      amount: `${String(tx.from || '').toLowerCase() === own ? '-' : '+'}${Number(tx.value || 0).toFixed(6)} ETH`,
      date: day(tx.timestamp),
    })),
  );
}

export function loadEth(address) {
  return firstAnswer([
    async () => {
      const base = 'https://api.ethplorer.io';
      const [info, list] = await Promise.all([
        getJson(`${base}/getAddressInfo/${address}?apiKey=freekey`),
        getJson(`${base}/getAddressTransactions/${address}?apiKey=freekey&limit=5`).catch(() => []),
      ]);
      return parseEthplorer(address, info, list);
    },
    // An Ethereum node knows the balance, but no list of transactions.
    async () => {
      const d = await getJson('https://ethereum-rpc.publicnode.com', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(['eth_getBalance', 'eth_getTransactionCount'].map((method, id) => (
          { jsonrpc: '2.0', id, method, params: [address, 'latest'] }))),
      });
      const by = new Map((Array.isArray(d) ? d : []).map((x) => [x.id, x.result]));
      if (!by.get(0)) throw new Error('no balance');
      return ethResult(BigInt(by.get(0)), Number(by.get(1) || 0), []);
    },
  ], 'ETH-API nicht erreichbar');
}
