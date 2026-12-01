'use strict';
// Finds OUR Luanti: the engine built by tools/build_luanti.sh and shipped in the folder next to the launcher (<launcher folder>/luanti).
// It is a run-in-place build, so its own folder is also the data folder (worlds, games, mods, config, cache). Other Luanti installs
// (flatpak, system packages) are deliberately not used: the game relies on our engine.
const fs = require('fs');
const path = require('path');

const isExe = (p) => { try { fs.accessSync(p, fs.constants.X_OK); return fs.statSync(p).isFile(); } catch { return false; } };

// launcherDir = folder of the launcher (AppImage folder). LAUNCHER_ENGINE overrides it (development, tests).
function detect(launcherDir, env = process.env) {
  const dir = env.LAUNCHER_ENGINE || path.join(launcherDir, 'luanti');
  const bin = path.join(dir, 'bin', 'luanti');
  if (!isExe(bin)) return null;
  return { kind: 'bundled', cmd: [bin], dataDir: dir, cwd: dir };
}

// Luanti processes of this engine that are running right now: [{pid, world}] (world = '' for the main menu). Linux only (reads /proc).
function running(inst) {
  const out = [];
  if (!inst) return out;
  let pids = [];
  try { pids = fs.readdirSync('/proc').filter((n) => /^\d+$/.test(n)); } catch { return out; }
  for (const pid of pids) {
    let args;
    try { args = fs.readFileSync(`/proc/${pid}/cmdline`, 'utf8').split('\0'); } catch { continue; }
    if (args[0] !== inst.cmd[0]) continue;
    const i = args.indexOf('--world');
    out.push({ pid: Number(pid), world: i >= 0 ? args[i + 1] : '' });
  }
  return out;
}

module.exports = { detect, running };
