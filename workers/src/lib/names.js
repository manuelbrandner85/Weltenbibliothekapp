// Names only the team may carry. The same rules live in SQL
// (public.name_skeleton / public.reserved_name, migration v205); keep both
// in step.

// Look-alike letters (Cyrillic, Greek), digits and signs mapped to the
// Latin letter they imitate. l, 1, |, ! all become i so "Bib1iothek" and
// "Bibliothek" compare equal.
const CONFUSABLES = {
  'а': 'a', 'е': 'e', 'о': 'o', 'р': 'p', 'с': 'c', 'у': 'y', 'х': 'x', 'і': 'i', 'ј': 'j',
  'ѕ': 's', 'к': 'k', 'м': 'm', 'н': 'h', 'т': 't', 'в': 'b', 'ԁ': 'd', 'ӏ': 'i',
  'α': 'a', 'ο': 'o', 'ε': 'e', 'ι': 'i', 'κ': 'k', 'ν': 'v', 'ρ': 'p', 'τ': 't', 'υ': 'u',
  'χ': 'x', 'β': 'b', 'μ': 'm', 'η': 'n',
  'ä': 'a', 'ö': 'o', 'ü': 'u', 'ß': 's', 'ø': 'o',
  '0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '7': 't', '8': 'b', '@': 'a', '$': 's',
  'l': 'i', '|': 'i', '!': 'i',
};

/** Comparable form of a name: lower case, look-alikes folded, a-z only. */
export function nameSkeleton(name) {
  const lower = String(name || '').toLowerCase().normalize('NFKC');
  let out = '';
  for (const ch of lower) {
    const mapped = CONFUSABLES[ch] ?? ch.normalize('NFKD').replace(/[̀-ͯ]/g, '');
    out += mapped;
  }
  return out.replace(/[^a-z]/g, '');
}

const CONTAINS = ['toolbot', 'weltenbibliothek'].map(nameSkeleton);
const EDGES = ['admin', 'moderator', 'system'].map(nameSkeleton);
const EXACT = ['bot'].map(nameSkeleton);

/** True when the name looks like a team or bot name. */
export function reservedName(name) {
  const s = nameSkeleton(name);
  if (!s) return false;
  if (EXACT.includes(s)) return true;
  if (CONTAINS.some((w) => s.includes(w))) return true;
  return EDGES.some((w) => s.startsWith(w) || s.endsWith(w));
}

/** Team roles that keep their names (decided from the database row). */
export function isStaffRole(role) {
  return ['admin', 'root_admin'].includes(String(role || '').toLowerCase().replace(/-/g, '_'));
}

// Characters allowed in a newly chosen username.
export const NEW_USERNAME_RE = /^[A-Za-z0-9 ._\-äöüÄÖÜß]{3,32}$/;

/** Error text for a new username, or null when it may be used. */
export function newUsernameProblem(name, role) {
  const n = String(name || '').trim();
  if (!NEW_USERNAME_RE.test(n)) return 'Der Name darf 3 bis 32 Zeichen haben: Buchstaben, Zahlen, Leerzeichen und . _ -';
  if (!isStaffRole(role) && reservedName(n)) return 'Dieser Name ist für das Team reserviert. Bitte wähle einen anderen.';
  return null;
}
