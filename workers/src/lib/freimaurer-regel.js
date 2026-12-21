// Owner rule (18.12.2026): anything the AI says about Freemasons must stay
// factual. Conspiracy claims are only reported as claims, together with the
// counter-evidence. Applies to Freemasons only, not to other topics.

const TREFFER = /freimaur|freemason|\blogen?\b|grossloge|großloge|33\.\s*grad|winkel und zirkel/i;

export const FREIMAURER_REGEL =
  'Regel zu Freimaurern: Sage über Freimaurer nur belegte Fakten. Stelle keine ' +
  'Behauptungen über geheime Komplotte als wahr dar (Weltherrschaft, geheime Steuerung von ' +
  'Politik oder Kriegen, Satanismus, Zahlen oder Symbole als Beweis). Wenn solche ' +
  'Behauptungen vorkommen, nenne sie als Behauptung und gib die Gegenbelege: ' +
  'Logen sind eingetragene Vereine mit den Zielen Menschlichkeit, Toleranz und ' +
  'Wohltätigkeit; der 33. Grad ist ein Ehrengrad ohne Befehlsgewalt; der ' +
  'Teufelskult-Mythos stammt von Léo Taxil, der ihn 1897 selbst als Schwindel ' +
  'zugab; Barruel (1797) und gefälschte Schriften wie die Protokolle verbreiteten ' +
  'die Mythen; Freimaurer wurden unter Nationalsozialismus, Franco, Mussolini und ' +
  'in der Sowjetunion verfolgt.';

/** Adds the rule as an extra system message when the talk touches Freemasons. */
export function mitFreimaurerRegel(messages) {
  if (!Array.isArray(messages)) return messages;
  const beruehrt = messages.some((m) => TREFFER.test(typeof m?.content === 'string' ? m.content : ''));
  return beruehrt ? [...messages, { role: 'system', content: FREIMAURER_REGEL }] : messages;
}
