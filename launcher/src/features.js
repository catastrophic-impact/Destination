'use strict';
// World features: the toggleable parts of the Destination game. The game ships the list (mods/luanti_fixes/features.json) and each
// world stores its choices as `mc_feature_<id> = true|false` lines in world.mt (the mods read them while loading; no line = on).
// Types: free = may change any time the world is not running; locked = chosen when the world is made, never changed later.
const fs = require('fs');
const path = require('path');

const KEY = (id) => 'mc_feature_' + id;
const TYPES = new Set(['free', 'locked']);

// The manifest of an installed game ([] when the game has none, e.g. Mineclonia).
function manifest(dataDir, gameid) {
  if (!gameid) return [];
  let found = null;
  const scan = (dir, depth) => {
    let ents = [];
    try { ents = fs.readdirSync(dir, { withFileTypes: true }); } catch { return; }
    for (const e of ents) {
      if (found || !e.isDirectory() || e.name.startsWith('.')) continue;
      const p = path.join(dir, e.name);
      if (e.name === 'luanti_fixes' && fs.existsSync(path.join(p, 'features.json'))) { found = path.join(p, 'features.json'); return; }
      if (depth < 2) scan(p, depth + 1);
    }
  };
  scan(path.join(dataDir, 'games', gameid, 'mods'), 0);
  if (!found) return [];
  try {
    const j = JSON.parse(fs.readFileSync(found, 'utf8'));
    return (j.features || []).filter((f) => f && /^[a-z0-9_]+$/.test(f.id) && TYPES.has(f.type))
      .map((f) => ({ id: f.id, name: String(f.name || f.id), description: String(f.description || ''), default: f.default !== false, type: f.type }));
  } catch { return []; }
}

// The manifest with this world's current values.
function worldFeatures(manifestList, mt) {
  return manifestList.map((f) => {
    const v = mt.get(KEY(f.id));
    return { ...f, enabled: v === undefined ? f.default : !(v === 'false' || v === '0') };
  });
}

// Values for a new world: {id: bool}; features not named get their default.
function initialLines(manifestList, values) {
  return manifestList.map((f) => `${KEY(f.id)} = ${values && f.id in values ? !!values[f.id] : f.default}`);
}

// Change a world's features. Locked ones can never change: asking for a different value is an error.
function applyToWorld(manifestList, mt, values) {
  const cur = worldFeatures(manifestList, mt);
  for (const f of cur) {
    if (!(f.id in values)) continue;
    const want = !!values[f.id];
    if (want === f.enabled) continue;
    if (f.type === 'locked') throw new Error(`"${f.name}" is fixed when the world is created and cannot be changed.`);
    mt.set(KEY(f.id), want ? 'true' : 'false');
  }
  mt.save();
}

module.exports = { manifest, worldFeatures, initialLines, applyToWorld, KEY };
