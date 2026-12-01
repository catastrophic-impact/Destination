'use strict';
// The project's own game (Destination) ships in the portable release folder: <launcher folder>/games/destination.
// The Updates tab installs it into <data>/games/destination and updates it when a newer release folder sits beside the launcher. No network.
const fs = require('fs');
const path = require('path');
const { loadRecords, saveRecords, hashDir, readConf } = require('./records');
const { syncTree } = require('./sync');

const ID = 'destination';
const KEY = 'games/' + ID;

const sourceDir = (baseDir) => path.join(baseDir, 'games', ID);
const hasSource = (baseDir) => fs.existsSync(path.join(sourceDir(baseDir), 'game.conf'));

// { available, title, description, state: new | current | update | modified, why, installed }
function status(baseDir, dataDir) {
  if (!hasSource(baseDir)) return { available: false, source: sourceDir(baseDir), state: 'new', installed: false };
  const src = sourceDir(baseDir);
  const conf = readConf(path.join(src, 'game.conf'));
  const out = { available: true, source: src, title: conf.title || 'Destination', description: conf.description || '', state: 'new', installed: false, why: '' };
  if (!dataDir) return out;
  const dst = path.join(dataDir, 'games', ID);
  const have = hashDir(dst);
  if (!have) return out;
  out.installed = true;
  const rec = loadRecords(dataDir)[KEY];
  if (have === hashDir(src)) out.state = 'current';
  else if (rec && rec.hash === have) out.state = 'update';
  else { out.state = 'modified'; out.why = rec ? 'changed on disk since the launcher installed it' : 'not installed by the launcher'; }
  return out;
}

// Installs or updates the game. A copy that was changed by hand is only replaced with force.
function install(baseDir, dataDir, force) {
  const st = status(baseDir, dataDir);
  if (!st.available) throw new Error(`No game found next to the launcher (expected ${st.source}).`);
  if (st.state === 'current') return { state: 'current' };
  if (st.state === 'modified' && !force) throw new Error(`Destination: ${st.why}; not overwritten.`);
  const dst = path.join(dataDir, 'games', ID);
  fs.mkdirSync(path.join(dataDir, 'games'), { recursive: true });
  syncTree(sourceDir(baseDir), dst);
  const rec = loadRecords(dataDir);
  rec[KEY] = { source: 'release', hash: hashDir(dst), time: new Date().toISOString() };
  saveRecords(dataDir, rec);
  return { state: 'installed' };
}

// One-time migration from the old game id "minecloned" (before the rename to Destination): the installed game folder, its install
// record and the gameid line of every world move to the new id. Does nothing when there is no old folder or the new one exists.
function migrateLegacy(dataDir) {
  const OLD = 'minecloned';
  const oldDir = path.join(dataDir, 'games', OLD);
  const newDir = path.join(dataDir, 'games', ID);
  if (!fs.existsSync(oldDir) || fs.existsSync(newDir)) return false;
  fs.renameSync(oldDir, newDir);
  const rec = loadRecords(dataDir);
  if (rec['games/' + OLD]) { rec[KEY] = rec['games/' + OLD]; delete rec['games/' + OLD]; saveRecords(dataDir, rec); }
  const wd = path.join(dataDir, 'worlds');
  for (const w of fs.existsSync(wd) ? fs.readdirSync(wd) : []) {
    const f = path.join(wd, w, 'world.mt');
    try {
      const t = fs.readFileSync(f, 'utf8');
      const n = t.replace(/^gameid\s*=\s*minecloned\s*$/m, 'gameid = ' + ID);
      if (n !== t) fs.writeFileSync(f, n);
    } catch { /* not a world */ }
  }
  return true;
}

module.exports = { ID, status, install, sourceDir, migrateLegacy };
