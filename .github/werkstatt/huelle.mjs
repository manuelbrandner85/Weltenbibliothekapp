// A closed room for everything that runs code of an order: the AI session, the
// checks and the preview pictures. Inside there are no other processes to look
// at, no way to root, no docker, and neither this workflow's scripts nor git's
// settings can be changed. Made with bubblewrap; the workflow installs it.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

/** The command in front, [] for local tests, null when there is no room. */
export function baueHuelle(cwd, hier, env = process.env) {
  if (env.WERKSTATT_CLAUDE) return [];
  const da = (p) => p && fs.existsSync(p);
  const fest = [hier, path.join(cwd, '.git/config'), path.join(cwd, '.git/hooks')].filter(da);
  const temp = env.RUNNER_TEMP ? path.join(env.RUNNER_TEMP, '_runner_file_commands') : '';
  const h = [
    'bwrap', '--die-with-parent', '--unshare-user', '--unshare-pid', '--dev-bind', '/', '/', '--proc', '/proc',
    ...fest.flatMap((p) => ['--ro-bind', p, p]),
    ...(da(temp) ? ['--tmpfs', temp] : []),
    ...(da('/run/docker.sock') ? ['--ro-bind', '/dev/null', '/run/docker.sock'] : []),
    '--chdir', cwd, '--',
  ];
  try {
    execFileSync(h[0], [...h.slice(1), 'true'], { timeout: 20_000, stdio: 'ignore' });
    return h;
  } catch (_) {
    return null;
  }
}
