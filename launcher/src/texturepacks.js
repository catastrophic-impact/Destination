'use strict';
// Texture packs. Luanti has one global setting (texture_path), so each world remembers its pack as `launcher_texture_pack = <name>` in
// world.mt (no line = the game's own textures) and the launcher writes texture_path into <data>/minetest.conf at every start.
// Packs shipped with the release live in <launcher folder>/textures/<name> and are copied into <data>/textures/<name> on first use.
const fs = require('fs');
const path = require('path');
const { loadRecords, saveRecords, hashDir, readConf } = require('./records');
const { syncTree } = require('./sync');

const KEY = 'launcher_texture_pack';
const nameOk = (s) => /^[A-Za-z0-9_-]{1,80}$/.test(s);
const hasConf = (dir) => fs.existsSync(path.join(dir, 'texture_pack.conf'));

function scan(root) {
  let ents = [];
  try { ents = fs.readdirSync(root, { withFileTypes: true }); } catch { return []; }
  return ents.filter((e) => e.isDirectory() && nameOk(e.name) && hasConf(path.join(root, e.name))).map((e) => {
    const c = readConf(path.join(root, e.name, 'texture_pack.conf'));
    return { name: e.name, title: c.title || e.name, description: c.description || '', author: c.author || '' };
  });
}

// Packs that ship with the release (<launcher folder>/textures) and packs in the Luanti data folder.
const bundled = (baseDir) => scan(path.join(baseDir, 'textures'));
const installed = (dataDir) => scan(path.join(dataDir, 'textures'));

// Make sure a bundled pack is in <data>/textures. A copy changed by hand (or not put there by the launcher) is left alone.
// Returns the pack folder, or '' when the pack is not installed and not bundled.
function ensure(baseDir, dataDir, name) {
  if (!nameOk(name)) return '';
  const dst = path.join(dataDir, 'textures', name);
  const src = path.join(baseDir, 'textures', name);
  if (!hasConf(src)) return hasConf(dst) ? dst : '';
  const key = 'textures/' + name;
  const have = hashDir(dst);
  const rec = loadRecords(dataDir);
  const mine = rec[key] && rec[key].source === 'release';
  if (have && !mine) return dst;                       // installed some other way (ContentDB, by hand)
  if (have && rec[key].hash !== have) return dst;      // changed by hand since the launcher copied it
  const want = hashDir(src);
  if (have === want) return dst;
  fs.mkdirSync(path.join(dataDir, 'textures'), { recursive: true });
  syncTree(src, dst);
  rec[key] = { source: 'release', hash: hashDir(dst), time: new Date().toISOString() };
  saveRecords(dataDir, rec);
  return dst;
}

// The pack a world wants ('' = none).
const forWorld = (mt) => { const v = mt.get(KEY); return v && nameOk(v) ? v : ''; };

// Change a world's pack (name '' = the game's own textures). The pack must be installed or bundled.
function setForWorld(baseDir, dataDir, mt, name) {
  if (name) {
    if (!nameOk(name) || !ensure(baseDir, dataDir, name)) throw new Error('Unknown texture pack: ' + name);
    mt.set(KEY, name);
  } else mt.set(KEY, '');
  mt.save();
}

// Before Luanti starts: point texture_path at the world's pack (or clear it). Other lines of minetest.conf are kept.
function applyToConf(baseDir, dataDir, mt) {
  const { WorldMT } = require('./worlds');
  const name = forWorld(mt);
  const dir = name ? ensure(baseDir, dataDir, name) : '';
  const file = path.join(dataDir, 'minetest.conf');
  let lines = [];
  try { lines = fs.readFileSync(file, 'utf8').split(/\r?\n/).filter((l, i, a) => !(i === a.length - 1 && l === '')); } catch { /* new file */ }
  const conf = new WorldMT(file, lines);
  if ((conf.get('texture_path') || '') === dir) return dir;
  conf.set('texture_path', dir);
  conf.save();
  return dir;
}

module.exports = { KEY, bundled, installed, ensure, forWorld, setForWorld, applyToConf };
