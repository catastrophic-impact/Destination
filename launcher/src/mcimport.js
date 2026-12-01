'use strict';
// Import music from a Minecraft the player owns (their own computer, on their request) into the Wave Matrix music folder.
// Nothing from Minecraft is ever shipped or downloaded: this only COPIES files from the player's installed assets folder
// (<assets>/indexes/<n>.json maps sound names to <assets>/objects/<hh>/<hash>) into <wm_music>/<group>/<name>.ogg.
const fs = require('fs');
const os = require('os');
const path = require('path');

const GROUPS = [
  { id: 'nether', label: 'Minecraft - Nether', match: (k) => k.startsWith('minecraft/sounds/music/game/nether/') },
  { id: 'end', label: 'Minecraft - End', match: (k) => k.startsWith('minecraft/sounds/music/game/end/') },
  { id: 'overworld', label: 'Minecraft - Overworld', match: (k) => k.startsWith('minecraft/sounds/music/game/') },
  { id: 'menu', label: 'Minecraft - Menu', match: (k) => k.startsWith('minecraft/sounds/music/menu/') },
  { id: 'discs', label: 'Minecraft - Discs', match: (k) => k.startsWith('minecraft/sounds/records/') },
];
const DEFAULT_ON = new Set(['nether', 'end', 'overworld', 'menu']);
const HASH_RE = /^[0-9a-f]{40}$/;

const isAssets = (d) => { try { return fs.statSync(path.join(d, 'indexes')).isDirectory() && fs.statSync(path.join(d, 'objects')).isDirectory(); } catch { return false; } };

// The assets folder for a path the player picked: the assets folder itself, a Minecraft/launcher folder that contains it, or ''.
function resolveAssets(dir) {
  if (!dir) return '';
  for (const c of [dir, path.join(dir, 'assets')]) if (isAssets(c)) return c;
  return '';
}

// Places where a Minecraft launcher keeps its assets on Linux (the official one, Prism/MultiMC/PolyMC, their flatpaks).
function findAssets(home = os.homedir()) {
  const cands = [
    '.minecraft/assets', '.local/share/PrismLauncher/assets', '.local/share/PolyMC/assets', '.local/share/multimc/assets',
    '.var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/assets', '.var/app/org.polymc.PolyMC/data/PolyMC/assets',
    '.var/app/com.mojang.Minecraft/.minecraft/assets', '.local/share/ATLauncher/assets',
  ].map((r) => path.join(home, r));
  return cands.filter(isAssets);
}

// The index that has the most music entries (a launcher keeps one per Minecraft version).
function readIndex(assetsDir) {
  let best = null;
  for (const n of fs.readdirSync(path.join(assetsDir, 'indexes'))) {
    if (!n.endsWith('.json')) continue;
    try {
      const j = JSON.parse(fs.readFileSync(path.join(assetsDir, 'indexes', n), 'utf8'));
      const objs = j && j.objects;
      if (!objs || typeof objs !== 'object') continue;
      const score = Object.keys(objs).filter((k) => k.startsWith('minecraft/sounds/music/') || k.startsWith('minecraft/sounds/records/')).length;
      if (!best || score > best.score) best = { score, objs };
    } catch { /* not an index */ }
  }
  return best && best.score ? best.objs : null;
}

// Group the music files that really exist on disk: [{id, label, on, files:[{name, src, size}], bytes}]
function plan(assetsDir) {
  const objs = readIndex(assetsDir);
  if (!objs) return [];
  const groups = GROUPS.map((g) => ({ id: g.id, label: g.label, on: DEFAULT_ON.has(g.id), files: [], bytes: 0 }));
  for (const key of Object.keys(objs).sort()) {
    if (!key.endsWith('.ogg') || key.includes('..')) continue;
    const gi = GROUPS.findIndex((g) => g.match(key));
    if (gi < 0) continue;
    const o = objs[key];
    if (!o || !HASH_RE.test(o.hash)) continue;
    const src = path.join(assetsDir, 'objects', o.hash.slice(0, 2), o.hash);
    if (!fs.existsSync(src)) continue;
    groups[gi].files.push({ name: path.basename(key), src, size: o.size || 0 });
    groups[gi].bytes += o.size || 0;
  }
  // names must be unique inside a group (e.g. the same title in two sub folders): later ones get a number
  for (const g of groups) {
    const seen = new Map();
    for (const f of g.files) {
      const n = seen.get(f.name) || 0; seen.set(f.name, n + 1);
      if (n) f.name = f.name.replace(/\.ogg$/, ` (${n + 1}).ogg`);
    }
  }
  return groups.filter((g) => g.files.length).map((g) => ({ ...g, count: g.files.length }));
}

const isOgg = (file) => { try { const fd = fs.openSync(file, 'r'); const b = Buffer.alloc(4); fs.readSync(fd, b, 0, 4, 0); fs.closeSync(fd); return b.toString('latin1') === 'OggS'; } catch { return false; } };

// Copy the chosen groups into destDir (the wm_music folder). Existing files of the same size are kept. Returns counts.
async function importGroups(assetsDir, destDir, ids) {
  const want = new Set(ids);
  const r = { copied: 0, skipped: 0, bad: 0, groups: 0 };
  for (const g of plan(assetsDir)) {
    if (!want.has(g.id)) continue;
    const dir = path.join(destDir, g.label);
    await fs.promises.mkdir(dir, { recursive: true });
    r.groups++;
    for (const f of g.files) {
      const dst = path.join(dir, f.name);
      if (!isOgg(f.src)) { r.bad++; continue; }
      let same = false;
      try { same = fs.statSync(dst).size === fs.statSync(f.src).size; } catch { /* new file */ }
      if (same) { r.skipped++; continue; }
      await fs.promises.copyFile(f.src, dst);
      r.copied++;
    }
  }
  return r;
}

module.exports = { GROUPS, findAssets, resolveAssets, readIndex, plan, importGroups, isAssets };
