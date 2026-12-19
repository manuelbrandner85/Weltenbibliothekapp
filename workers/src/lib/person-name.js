// Names that people see. Accounts get an automatic name ("user_" plus a
// long number or code) until the person picks one; such a name is never
// shown. Order: chosen display name, then a real username, then "Mitglied".
const AUTO_NAME = /^user_[0-9a-f_]{8,}$/i;

/// True for an automatic account name nobody chose.
export function isAutoName(name) {
  return AUTO_NAME.test(String(name || '').trim());
}

/// The name to show for a profile row.
export function personLabel(username, displayName) {
  for (const v of [displayName, username]) {
    const s = String(v || '').trim();
    if (s && !isAutoName(s)) return s;
  }
  return 'Mitglied';
}

/// False for accounts that never got a name of their own: they are left out
/// of lists of people to pick, where they only look like doubles.
export function hasOwnName(username, displayName) {
  return personLabel(username, displayName) !== 'Mitglied';
}
