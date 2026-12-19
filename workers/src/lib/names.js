// Names only the team may carry. The same rules live in SQL
// (public.name_skeleton / name_clean / reserved_name, migration v205);
// both use the folding table below and must stay identical.

// Folding table: Latin letters with accents, umlauts and ß, look-alike
// Cyrillic and Greek letters, digits and signs, each mapped to the Latin
// letter it shows. l, 1, |, ! all become i so "Bib1iothek" and
// "Bibliothek" compare equal. Generated; the SQL translate() uses the
// same two strings.
export const FOLD_FROM = "àáâãäåçèéêëìíîïñòóôõöùúûüýÿāăąćĉċčďēĕėęěĝğġģĥĩīĭįĵķĺļľńņňōŏőŕŗřśŝşšţťũūŭůűųŵŷźżžſơưǎǐǒǔǖǘǚǜǟǡǧǩǫǭǰǵǹǻȁȃȅȇȉȋȍȏȑȓȕȗșțȟȧȩȫȭȯȱȳßøæœđłıħŧðþŋĸƀɨаеорсухіјѕкмнтвԁӏёїгпьԛԝαοεικνρτυχβμηάέίόύήω0134578@$|!l";
export const FOLD_TO = "aaaaaaceeeeiiiinooooouuuuyyaaaccccdeeeeegggghiiiijkiiinnnooorrrssssttuuuuuuwyzzzsouaiouuuuuaagkoojgnaaaeeiioorruusthaeooooysoaodiihtdpnkbiaeopcyxijskmhtbdieirnbqwaoeikvptuxbmnaeiounwoieastbasiii";
const FOLD = new Map([...FOLD_FROM].map((c, i) => [c, [...FOLD_TO][i]]));

// Separators that may appear in names and are ignored when comparing.
const SEPARATORS = new Set([' ', '.', '_', '-']);

/** NFKC, lower case, NFKC again (same order as in SQL). */
function normal(name) {
  return String(name || '').normalize('NFKC').toLowerCase().normalize('NFKC');
}

/**
 * { skeleton, clean }: skeleton is the folded a-z form without separators;
 * clean is false when a character could not be folded (it is kept out of
 * the skeleton and makes the name unfit as a new name).
 */
export function foldName(name) {
  let skeleton = '';
  let clean = true;
  for (const ch of normal(name)) {
    if (ch >= 'a' && ch <= 'z') skeleton += FOLD.get(ch) ?? ch;
    else if (FOLD.has(ch)) skeleton += FOLD.get(ch);
    else if (!SEPARATORS.has(ch)) clean = false;
  }
  return { skeleton, clean };
}

/** Comparable form of a name: folded, a-z only. */
export function nameSkeleton(name) {
  return foldName(name).skeleton;
}

const sk = (w) => foldName(w).skeleton;
const CONTAINS = ['toolbot', 'weltenbibliothek'].map(sk);
const EDGES = ['admin', 'moderator', 'system'].map(sk);
const EXACT = ['bot'].map(sk);

function matchesTeam(s) {
  if (!s) return false;
  if (EXACT.includes(s)) return true;
  if (CONTAINS.some((w) => s.includes(w))) return true;
  return EDGES.some((w) => s.startsWith(w) || s.endsWith(w));
}

/** True when the name looks like a team or bot name (existing names). */
export function reservedName(name) {
  return matchesTeam(foldName(name).skeleton);
}

/** Team roles that keep their names (decided from the database row). */
export function isStaffRole(role) {
  return ['admin', 'root_admin'].includes(String(role || '').toLowerCase().replace(/-/g, '_'));
}

// Characters allowed in a newly chosen username.
export const NEW_USERNAME_RE = /^[A-Za-z0-9 ._\-äöüÄÖÜß]{3,32}$/;

/**
 * May a non-team member newly show this name (display name or free chat
 * name)? Only foldable characters, and no team or bot name.
 */
export function freeNameAllowed(name, role) {
  if (isStaffRole(role)) return true;
  const n = String(name || '').trim();
  if (!n || n.length > 40) return false;
  const f = foldName(n);
  return f.clean && !matchesTeam(f.skeleton);
}

/** Error text for a new username, or null when it may be used. */
export function newUsernameProblem(name, role) {
  const n = String(name || '').trim();
  if (!NEW_USERNAME_RE.test(n)) return 'Der Name darf 3 bis 32 Zeichen haben: Buchstaben, Zahlen, Leerzeichen und . _ -';
  if (!freeNameAllowed(n, role)) return 'Dieser Name ist für das Team reserviert. Bitte wähle einen anderen.';
  return null;
}
