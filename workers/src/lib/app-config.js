// Checks the update settings. A wrong value here can lock everybody out of
// the app or stop all updates, so it never reaches the table.
const VERSION = /^\d{1,4}\.\d{1,4}\.\d{1,4}$/;

export function compareVersions(a, b) {
  const x = String(a).split('.').map(Number);
  const y = String(b).split('.').map(Number);
  for (let i = 0; i < 3; i++) if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) - (y[i] || 0);
  return 0;
}

/** What is wrong with the new settings, in German, or null. */
export function appConfigProblem(next, changed = next) {
  for (const [key, name] of [['latest_version', 'Neueste Version'], ['min_version', 'Mindestversion']]) {
    if (key in changed && !VERSION.test(String(changed[key] ?? ''))) {
      return `${name}: bitte genau drei Zahlen mit Punkten, zum Beispiel 5.81.0.`;
    }
  }
  if (('latest_version' in changed || 'min_version' in changed)
      && VERSION.test(String(next.latest_version ?? '')) && VERSION.test(String(next.min_version ?? ''))
      && compareVersions(next.min_version, next.latest_version) > 0) {
    return 'Die Mindestversion darf nicht neuer sein als die neueste Version. Sonst kommt niemand mehr in die App.';
  }
  if ('apk_download_url' in changed && !/^https:\/\/\S+$/.test(String(changed.apk_download_url ?? ''))) {
    return 'Die Adresse zum Herunterladen muss mit https:// beginnen.';
  }
  if (changed.release_notes_url && !/^https:\/\/\S+$/.test(String(changed.release_notes_url))) {
    return 'Die Adresse der Neuigkeiten muss mit https:// beginnen.';
  }
  return null;
}
