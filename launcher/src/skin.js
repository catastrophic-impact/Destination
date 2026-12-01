'use strict';
// Skins and capes for the in-game Skindependence screen (mods/skindependence + clientmods/skindependence).
// The player drops PNGs into <engine>/skindependence/skins and /capes (the Folders tab manages them). The launcher converts each one to a
// plain 8-bit RGBA PNG of the right size and writes ALL of them into the client mod's data file (skin_data.lua). The in-game screen lists them,
// the choice is sent to the server when the player presses Apply. (Client mods cannot read folders, which is why the launcher does this.)
const fs = require('fs');
const path = require('path');

const MOD = 'skindependence';
const MAX_PNG = 28000; // bytes per image (the server refuses messages over 40000 base64 characters)

// Width and height from a PNG header, or null.
function pngSize(buf) {
  if (!Buffer.isBuffer(buf) || buf.length < 33 || buf.toString('latin1', 1, 4) !== 'PNG') return null;
  return { w: buf.readUInt32BE(16), h: buf.readUInt32BE(20) };
}

// Final size for a skin/cape image: the size it is stored at, or null when not accepted.
//  skin: 64x64 or 64x32 as they are; square HD skins (128x128, 256x256...) are reduced to 64x64; 128x64 old HD -> 64x32
//  cape: 64x32; HD capes (multiples of 64x32) are reduced to 64x32
function targetSize(kind, w, h) {
  if (kind === 'skin') {
    if (w === 64 && (h === 64 || h === 32)) return { w, h };
    if (w === h && w > 64 && w % 64 === 0) return { w: 64, h: 64 };
    if (w === 2 * h && w > 64 && w % 64 === 0) return { w: 64, h: 32 };
    return null;
  }
  if (w === 2 * h && w >= 64 && w % 64 === 0) return { w: 64, h: 32 };
  return null;
}

// Does this (64x64) skin have slim arms? A slim arm leaves the last column of the arm texture transparent.
// rgba = raw RGBA bytes of the 64x64 image.
function slimFromRGBA(rgba, w, h) {
  if (w !== 64 || h !== 64) return false;
  const alpha = (x, y) => rgba[(y * w + x) * 4 + 3];
  let opaque = 0;
  for (const y of [20, 21, 22, 23, 24, 25]) opaque += alpha(55, y) > 0 ? 1 : 0; // right arm, outer column (wide arms are painted here)
  let seen = 0;
  for (const y of [20, 21, 22, 23, 24, 25]) seen += alpha(54, y) > 0 ? 1 : 0;  // the column next to it (painted in both models)
  return seen > 0 && opaque === 0;
}

// An old 64x32 skin as a 64x64 one: the left arm and leg (the model has its own area for them now) are the right ones mirrored, face by face
// (top, bottom, front and back are flipped in place; the left and right faces swap places). rgba or bgra buffer of 64x32 -> 64x64 buffer.
const LIMBS = [{ from: [40, 16], to: [32, 48] }, { from: [0, 16], to: [16, 48] }]   // right arm -> left arm, right leg -> left leg
const FACES = [{ s: [4, 0], d: [4, 0], w: 4, h: 4 }, { s: [8, 0], d: [8, 0], w: 4, h: 4 }, { s: [4, 4], d: [4, 4], w: 4, h: 12 },
  { s: [12, 4], d: [12, 4], w: 4, h: 12 }, { s: [8, 4], d: [0, 4], w: 4, h: 12 }, { s: [0, 4], d: [8, 4], w: 4, h: 12 }]
function legacyTo64(src) {
  const dst = Buffer.alloc(64 * 64 * 4);
  src.copy(dst, 0, 0, 64 * 32 * 4);
  for (const l of LIMBS) for (const f of FACES) for (let y = 0; y < f.h; y++) for (let x = 0; x < f.w; x++) {
    const si = ((l.from[1] + f.s[1] + y) * 64 + l.from[0] + f.s[0] + (f.w - 1 - x)) * 4;
    const di = ((l.to[1] + f.d[1] + y) * 64 + l.to[0] + f.d[0] + x) * 4;
    src.copy(dst, di, si, si + 4);
  }
  return dst;
}

function dataLua(skins, capes) {
  const esc = (s) => JSON.stringify(s);
  const list = (arr, fn) => '{\n' + arr.map((x) => '    ' + fn(x) + ',').join('\n') + '\n  }';
  return `-- written by the launcher: the skins and capes the in-game screen offers\nreturn {\n  skins = ${list(skins, (s) => `{ name = ${esc(s.name)}, model = ${esc(s.slim ? 'slim' : 'wide')}, h = ${s.h}, png = ${esc(s.png.toString('base64'))} }`)},\n  capes = ${list(capes, (c) => `{ name = ${esc(c.name)}, png = ${esc(c.png.toString('base64'))} }`)},\n}\n`;
}

// Settings in the engine's minetest.conf: set or add key = value lines, leave everything else as it is.
function setConf(file, pairs) {
  let lines = [];
  try { lines = fs.readFileSync(file, 'utf8').split(/\r?\n/); } catch { /* new file */ }
  if (lines.length && lines[lines.length - 1] === '') lines.pop();
  for (const [k, v] of Object.entries(pairs)) {
    const i = lines.findIndex((l) => l.split('=')[0].trim() === k);
    if (i >= 0) lines[i] = `${k} = ${v}`; else lines.push(`${k} = ${v}`);
  }
  fs.writeFileSync(file, lines.join('\n') + '\n');
}

function modDir(engineDir) { return path.join(engineDir, 'clientmods', MOD); }
function hasClientMod(engineDir) { return fs.existsSync(path.join(modDir(engineDir), 'init.lua')); }
const skinsDir = (engineDir) => path.join(engineDir, 'skindependence', 'skins');
const capesDir = (engineDir) => path.join(engineDir, 'skindependence', 'capes');

// Write the data file and make sure the client mod is on and the engine settings are set. skins/capes = [{name, png: Buffer, h, slim}].
function install(engineDir, skins, capes) {
  if (!hasClientMod(engineDir)) throw new Error('This Luanti build has no skin support (the clientmods/skindependence folder is missing).');
  fs.writeFileSync(path.join(modDir(engineDir), 'skin_data.lua'), dataLua(skins, capes));
  const conf = path.join(engineDir, 'clientmods', 'mods.conf');
  let lines = [];
  try { lines = fs.readFileSync(conf, 'utf8').split(/\r?\n/).filter(Boolean); } catch { /* new */ }
  if (!lines.some((l) => l.split('=')[0].trim() === `load_mod_${MOD}`)) lines.push(`load_mod_${MOD} = true`);
  fs.writeFileSync(conf, lines.join('\n') + '\n');
  setConf(path.join(engineDir, 'minetest.conf'), { enable_client_modding: 'true', enable_mod_channels: 'true' });
}

// Names of the PNG files in a folder (sorted), unique display names = file name without .png.
function listPngs(dir) {
  try { return fs.readdirSync(dir).filter((n) => /\.png$/i.test(n)).sort((a, b) => a.localeCompare(b)); } catch { return []; }
}

module.exports = { legacyTo64, pngSize, targetSize, slimFromRGBA, dataLua, setConf, install, listPngs, hasClientMod, skinsDir, capesDir, MAX_PNG };
