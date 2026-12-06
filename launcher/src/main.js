'use strict';
const { app, BrowserWindow, ipcMain, dialog, Menu, shell, nativeImage } = require('electron');
const path = require('path');
const fs = require('fs');
const { spawn } = require('child_process');
const portable = require('./portable');
const config = require('./config');
const { detect, running } = require('./install');
const worlds = require('./worlds');
const { listWorlds, WorldMT, listMods } = worlds;
const features = require('./features');
const mcimport = require('./mcimport');
const skin = require('./skin');
const sync = require('./sync');
const game = require('./game');
const texturepacks = require('./texturepacks');
const contentdb = require('./contentdb');
const categories = require('./categories');
const net = require('./net');

let dataDir; // launcher-data folder (portable)
let win;

try {
  dataDir = portable.setup(app);
} catch (e) {
  app.whenReady().then(() => { dialog.showErrorBox('Luanti Launcher', e.message); app.quit(); });
}

function state() {
  const cfg = config.load(dataDir);
  const inst = detect(portable.launcherDir(app));
  if (inst) { try { game.migrateLegacy(inst.dataDir); } catch (e) { console.error('game id migration failed:', e.message); } }
  const games = inst ? worlds.listGames(inst.dataDir) : [];
  return {
    cfg,
    install: inst,
    configDir: dataDir,
    worlds: inst ? listWorlds(inst.dataDir) : [],
    folders: sync.FOLDERS,
    modsSource: config.resolveModsSource(cfg, portable.launcherDir(app)),
    games,
    game: inst ? worlds.currentGame(games, cfg.game) : '',   // the game picked in the header; worlds and mods shown are the ones of this game
    cats: inst ? categories.overview(inst.dataDir, []).categories : [],
  };
}

// The renderer only ever names a world by path; check it is one of the real worlds.
function worldByPath(p) {
  const st = state();
  const w = st.worlds.find((x) => x.path === p);
  if (!w) throw new Error('Unknown world');
  return w;
}
function folderById(id) {
  const f = sync.FOLDERS.find((x) => x.id === id);
  if (!f) throw new Error('Unknown folder');
  return f;
}

const handle = (name, fn) => ipcMain.handle(name, async (_e, ...args) => {
  try { return { ok: true, value: await fn(...args) }; } catch (e) { return { ok: false, error: e.message || String(e) }; }
});

handle('state', () => state());
// Which worlds are running right now (processes of our engine, also ones started before the launcher was reopened).
handle('running', () => running(state().install));
// Hardcore worlds whose player chose "Delete world" after dying: removed here, after Luanti has closed them (the renderer asks every few seconds and at start).
handle('purgeDead', () => {
  const st = state();
  if (!st.install || !st.install.dataDir) return [];
  const run = running(st.install);
  return worlds.purgeDeadWorlds(st.install.dataDir, (p) => run.some((r) => r.world === p));
});

handle('mods', (worldPath) => {
  const st = state();
  const w = worldByPath(worldPath);
  const mt = WorldMT.read(w.path);
  const game = worlds.gameModNames(st.install.dataDir, mt.get('gameid'));
  // mods the game already contains (Destination has ours built in) are not offered a second time
  const infos = worlds.listModsInfo(st.install.dataDir).filter((m) => !game.has(m.name) && m.name !== 'wm_music'); // wm_music is Wave Matrix's music folder, managed in the Folders tab
  const names = new Set(infos.map((m) => m.name));
  const cats = categories.overview(st.install.dataDir, infos.map((m) => m.name));
  return { categories: cats.categories, builtin: cats.builtin, mods: infos.map((m) => ({
    name: m.name, description: m.description, depends: m.depends, optional: m.optional,
    category: cats.of[m.name],
    enabled: mt.modEnabled(m.name),
    missing: m.depends.filter((d) => !names.has(d) && !game.has(d)),
  })) };
});
// Enabling a mod also enables the mods it requires; disabling one also disables the enabled mods that require it.
handle('setMod', (worldPath, name, enabled) => {
  const st = state();
  const mt = WorldMT.read(worldByPath(worldPath).path);
  const infos = worlds.listModsInfo(st.install.dataDir);
  const game = worlds.gameModNames(st.install.dataDir, mt.get('gameid'));
  let changed = [], missing = [];
  if (enabled) {
    const r = worlds.resolveEnable(infos, name, game);
    for (const n of r.enable) { if (n !== name && !mt.modEnabled(n)) changed.push(n); mt.set('load_mod_' + n, 'true'); }
    mt.set('load_mod_' + name, 'true');
    missing = r.missing;
  } else {
    changed = worlds.dependentsOf(infos, name, (n) => mt.modEnabled(n));
    for (const n of changed) mt.set('load_mod_' + n, 'false');
    mt.set('load_mod_' + name, 'false');
  }
  mt.save();
  return { changed, missing };
});
// Switch a whole category (or every mod when cat is empty) on or off; switching on pulls in what the mods need.
handle('setAllMods', (worldPath, enabled, cat) => {
  const st = state();
  const mt = WorldMT.read(worldByPath(worldPath).path);
  const infos = worlds.listModsInfo(st.install.dataDir);
  const of = categories.overview(st.install.dataDir, infos.map((m) => m.name)).of;
  const game = worlds.gameModNames(st.install.dataDir, mt.get('gameid'));
  const pick = infos.filter((m) => !cat || of[m.name] === cat).map((m) => m.name);
  const missing = [];
  const pulled = new Set();
  for (const n of pick) {
    if (enabled) {
      const r = worlds.resolveEnable(infos, n, game);
      for (const x of r.enable) { mt.set('load_mod_' + x, 'true'); if (!pick.includes(x)) pulled.add(x); }
      missing.push(...r.missing);
    } else mt.set('load_mod_' + n, 'false');
  }
  if (!enabled) { // mods outside the group that need a switched-off mod would break: switch them off too
    for (const n of pick) for (const d of worlds.dependentsOf(infos, n, (x) => mt.modEnabled(x))) mt.set('load_mod_' + d, 'false');
  }
  mt.save();
  return { pulled: [...pulled], missing };
});
handle('catAdd', (name) => categories.add(needInstall(), name));
handle('catRemove', (name) => categories.remove(needInstall(), name));
handle('catRename', (name, to) => categories.rename(needInstall(), name, to));
handle('catAssign', (mod, cat) => categories.assign(needInstall(), mod, cat));
handle('openModsFolder', async () => {
  const p = path.join(needInstall(), 'mods');
  fs.mkdirSync(p, { recursive: true });
  const err = await shell.openPath(p);
  if (err) throw new Error(err);
});
handle('openGamesFolder', async () => {
  const p = path.join(needInstall(), 'games');
  fs.mkdirSync(p, { recursive: true });
  const err = await shell.openPath(p);
  if (err) throw new Error(err);
});
// ---- wiki: a static HTML folder next to the launcher (wiki/), shown in its own window; development falls back to the repo ----
function wikiDir() {
  const here = portable.launcherDir(app);
  const cands = [path.join(here, 'wiki'), path.join(here, '..', 'wiki'), path.join(__dirname, '..', '..', 'wiki'), path.join(__dirname, '..', '..', 'wiki_site', 'mockup')];
  return cands.find((d) => fs.existsSync(path.join(d, 'index.html'))) || null;
}
let wikiWin = null;
handle('wikiStatus', () => ({ dir: wikiDir() }));
handle('wikiOpen', () => {
  const dir = wikiDir();
  if (!dir) throw new Error('The wiki folder was not found (it must be named "wiki" and sit next to the launcher).');
  if (wikiWin && !wikiWin.isDestroyed()) { wikiWin.webContents.reloadIgnoringCache(); wikiWin.focus(); return; }
  wikiWin = new BrowserWindow({
    width: 1280, height: 860, minWidth: 700, minHeight: 500, title: 'Wiki', backgroundColor: '#12161a', autoHideMenuBar: true,
    icon: path.join(__dirname, '..', 'assets', 'icon.png'),
    webPreferences: { contextIsolation: true, nodeIntegration: false, sandbox: true },
  });
  wikiWin.setMenuBarVisibility(false);
  wikiWin.loadFile(path.join(dir, 'index.html'));
  wikiWin.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  wikiWin.webContents.on('will-navigate', (e, url) => { if (!url.startsWith('file://')) e.preventDefault(); });
  wikiWin.on('closed', () => { wikiWin = null; });
});
handle('cdbReachable', () => contentdb.reachable(net));

// Folders live in a world (skins, capes) or in the Luanti data folder (shared music mod).
function baseFor(f, worldPath) {
  if (f.scope === 'data') {
    const st = state();
    if (!st.install) throw new Error('No Luanti install found (Settings).');
    return st.install.dataDir;
  }
  return worldByPath(worldPath).path;
}
function enableMusicMod(dataDir) { for (const w of listWorlds(dataDir)) worlds.enableMusicForWorld(dataDir, w.path); }
// Import music from the player's own Minecraft (see src/mcimport.js).
handle('mcFind', () => mcimport.findAssets());
handle('mcPlan', (dir) => {
  const assets = mcimport.resolveAssets(dir);
  if (!assets) throw new Error('That is not a Minecraft assets folder (it needs the folders "indexes" and "objects"; try the .minecraft folder or your launcher\'s assets folder).');
  const groups = mcimport.plan(assets);
  if (!groups.length) throw new Error('No music found in that Minecraft (start the game once so it downloads its sounds).');
  return { assets, groups: groups.map((g) => ({ id: g.id, label: g.label, on: g.on, count: g.count, bytes: g.bytes })) };
});
handle('mcImport', async (assets, ids) => {
  const a = mcimport.resolveAssets(assets);
  if (!a) throw new Error('Minecraft assets folder not found.');
  const f = folderById('music');
  const base = baseFor(f, null);
  sync.ensureFolder(base, f);
  const r = await mcimport.importGroups(a, sync.folderPath(base, f), ids);
  enableMusicMod(base);
  return r;
});
// Skins and capes (see src/skin.js): convert every PNG of the two folders and write them into the client mod's data file.
function rebuildSkins() {
  const st = state();
  if (!st.install || !skin.hasClientMod(st.install.dataDir)) return { skins: 0, capes: 0, skipped: [] };
  const eng = st.install.dataDir;
  const skipped = [];
  let total = 0;
  const convert = (dir, name, kind) => {
    const img = nativeImage.createFromPath(path.join(dir, name));
    if (img.isEmpty()) { skipped.push(`${name}: not an image the launcher can read`); return null; }
    const { width, height } = img.getSize();
    const t = skin.targetSize(kind, width, height);
    if (!t) { skipped.push(`${name}: ${width}x${height} is not a ${kind === 'skin' ? 'skin size (64x64 or 64x32)' : 'cape size (64x32)'}`); return null; }
    let out = (t.w === width && t.h === height) ? img : img.resize({ width: t.w, height: t.h, quality: 'best' });
    // an old 64x32 skin becomes 64x64 (own left arm and leg for the new player model)
    if (kind === 'skin' && t.h === 32) { out = nativeImage.createFromBitmap(skin.legacyTo64(out.toBitmap()), { width: 64, height: 64 }); t.h = 64; }
    const png = out.toPNG(); // always plain 8-bit RGBA
    if (png.length > skin.MAX_PNG) { skipped.push(`${name}: file too large`); return null; }
    if (total + png.length > 4000000) { skipped.push(`${name}: too many skins and capes together`); return null; }
    total += png.length;
    return { name: name.replace(/\.png$/i, ''), png, h: t.h, slim: kind === 'skin' && skin.slimFromRGBA(out.toBitmap(), t.w, t.h) };
  };
  const skins = skin.listPngs(skin.skinsDir(eng)).map((n) => convert(skin.skinsDir(eng), n, 'skin')).filter(Boolean);
  const capes = skin.listPngs(skin.capesDir(eng)).map((n) => convert(skin.capesDir(eng), n, 'cape')).filter(Boolean);
  skin.install(eng, skins, capes);
  return { skins: skins.length, capes: capes.length, skipped };
}
handle('skinsRebuild', () => rebuildSkins());
handle('folder', (worldPath, id) => { const f = folderById(id); return sync.listFolder(baseFor(f, worldPath), f); });
handle('addFiles', (worldPath, id, paths) => {
  const f = folderById(id);
  const base = baseFor(f, worldPath);
  const r = sync.addFiles(base, f, paths);
  if (id === 'music') enableMusicMod(base);
  if (id === 'skins' || id === 'capes') r.rebuilt = rebuildSkins();
  return r;
});
handle('removeFile', (worldPath, id, name) => {
  const f = folderById(id);
  const r = sync.removeFile(baseFor(f, worldPath), f, name);
  if (id === 'skins' || id === 'capes') rebuildSkins();
  return r;
});
handle('pickFiles', async (id) => {
  const f = folderById(id);
  const r = await dialog.showOpenDialog(win, {
    title: `Add ${f.label}`,
    properties: ['openFile', 'multiSelections', 'openDirectory'],
    filters: [{ name: f.hint, extensions: f.exts.map((e) => e.slice(1)) }, { name: 'All files', extensions: ['*'] }],
  });
  return r.canceled ? [] : r.filePaths;
});
handle('pickFolder', async (title) => {
  const r = await dialog.showOpenDialog(win, { title, properties: ['openDirectory'] });
  return r.canceled ? '' : r.filePaths[0];
});
handle('openFolder', async (worldPath, id) => {
  const f = folderById(id);
  const p = sync.ensureFolder(baseFor(f, worldPath), f);
  const err = await shell.openPath(p);
  if (err) throw new Error(err);
});

// ---- game updates (from the release folder beside the launcher, no network) and ContentDB (network only when the user presses a button) ----
const needInstall = () => { const st = state(); if (!st.install) throw new Error('No Luanti install found (Settings).'); return st.install.dataDir; };
handle('gameStatus', () => game.status(portable.launcherDir(app), state().install ? state().install.dataDir : null));
handle('gameInstall', (force) => game.install(portable.launcherDir(app), needInstall(), !!force));
handle('cdbSearch', (q, type) => contentdb.search(net, String(q || ''), String(type || 'mod')));
handle('cdbInstalled', () => contentdb.installed(needInstall()));
handle('cdbCheck', () => contentdb.checkUpdates(net, needInstall()));
handle('uninstall', (key, force) => require('./records').uninstall(needInstall(), key, !!force));
handle('dependents', (name) => {
  const infos = worlds.listModsInfo(needInstall());
  return worlds.dependentsOf(infos, name, () => true);
});
handle('cdbInstall', (pkg, force) => contentdb.install(net, needInstall(), pkg, !!force));

handle('createWorld', (opts) => {
  const st = state();
  if (!st.install) throw new Error('No Luanti install found (Settings).');
  // No mods by default; a chosen category switches on its mods plus what they need.
  let mods = [];
  if (opts.category) {
    const infos = worlds.listModsInfo(st.install.dataDir);
    const of = categories.overview(st.install.dataDir, infos.map((m) => m.name)).of;
    const game = worlds.gameModNames(st.install.dataDir, opts.gameid);
    const on = new Set();
    for (const m of infos) if (of[m.name] === opts.category) for (const x of worlds.resolveEnable(infos, m.name, game).enable) on.add(x);
    mods = [...on];
  }
  return worlds.createWorld(st.install.dataDir, { name: opts.name, gameid: opts.gameid, mode: opts.mode, flat: !!opts.flat, mods, features: opts.features, texturePack: opts.texturePack || '' });
});
// Texture packs: bundled with the release (copied on first use) and installed ones; one pack per world, applied at every start.
handle('texturePacks', () => {
  const st = state();
  const baseDir = portable.launcherDir(app);
  const have = st.install ? texturepacks.installed(st.install.dataDir) : [];
  const out = new Map();
  for (const p of texturepacks.bundled(baseDir)) out.set(p.name, { ...p, bundled: true });
  for (const p of have) if (!out.has(p.name)) out.set(p.name, { ...p, bundled: false });
  return [...out.values()];
});
handle('setTexturePack', (worldPath, name) => {
  const st = state();
  const w = worldByPath(worldPath);
  if (running(st.install).some((r) => r.world === w.path)) throw new Error('Close this world first; the pack is applied when it starts.');
  texturepacks.setForWorld(portable.launcherDir(app), st.install.dataDir, WorldMT.read(w.path), String(name || ''));
  return name || '';
});
// World features: the game's list, with a world's values when a world path is given (else the defaults for a new world).
handle('features', (gameid, worldPath) => {
  const st = state();
  if (!st.install) return [];
  const list = features.manifest(st.install.dataDir, gameid);
  return worldPath ? features.worldFeatures(list, WorldMT.read(worldByPath(worldPath).path)) : list.map((f) => ({ ...f, enabled: f.default }));
});
handle('setFeatures', (worldPath, values) => {
  const st = state();
  const w = worldByPath(worldPath);
  const mt = WorldMT.read(w.path);
  features.applyToWorld(features.manifest(st.install.dataDir, mt.get('gameid')), mt, values || {});
  return features.worldFeatures(features.manifest(st.install.dataDir, mt.get('gameid')), mt);
});
handle('deleteWorld', (worldPath) => {
  const st = state();
  const w = worldByPath(worldPath);
  worlds.deleteWorld(st.install.dataDir, w.path);
  return w.name;
});

handle('setGame', (id) => {
  const st = state();
  if (!st.games.some((g) => g.id === id)) throw new Error('Unknown game');
  config.save(dataDir, { ...st.cfg, game: id });
  return state();
});
handle('saveSettings', (cfg) => {
  const clean = {};
  const old = state().cfg;
  for (const k of Object.keys(config.DEFAULTS)) clean[k] = k in cfg ? (typeof cfg[k] === 'string' ? cfg[k].trim() : '') : old[k];  // keys the form does not send (the picked game) stay
  config.save(dataDir, clean);
  return state();
});

// Launch Luanti detached (it keeps running if the launcher closes).
handle('launch', (worldPath) => {
  const st = state();
  if (!st.install) throw new Error('Luanti was not found: the "luanti" folder must be next to the launcher.');
  const args = [...st.install.cmd.slice(1)];
  try { rebuildSkins(); } catch { /* skins are optional: never stop a world from starting */ } // picks up files dropped into the folders by hand
  if (worldPath) {
    const w = worldByPath(worldPath);
    if (running(st.install).some((r) => r.world === w.path)) throw new Error('This world is already running.');
    // The game mode is fixed for the life of a world. An older world gets its mode written down on its first start here,
    // and creative_mode follows it (the engine reads that one).
    { const mt = WorldMT.read(w.path); const mode = worlds.modeOf(mt); const cm = mode === 'creative' ? 'true' : 'false';
      if (mt.get('game_mode') !== mode || mt.get('creative_mode') !== cm) { mt.set('game_mode', mode); mt.set('creative_mode', cm); mt.save(); } }
    if (st.install.dataDir) worlds.applyWorldSettings(st.install.dataDir, w.path);
    if (st.install.dataDir) texturepacks.applyToConf(portable.launcherDir(app), st.install.dataDir, WorldMT.read(w.path));
    if (st.install.dataDir) worlds.enableMusicForWorld(st.install.dataDir, w.path);
    // luanti_fixes ships textures upstream Mineclonia lacks (red "Could not load image" errors): always on when installed,
    // because new worlds start with no mods. Never switch this off or drop it from here.
    const gameHasFixes = worlds.gameModNames(st.install.dataDir, WorldMT.read(w.path).get('gameid')).has('luanti_fixes');
    if (!gameHasFixes && st.install.dataDir && fs.existsSync(path.join(st.install.dataDir, 'mods', 'luanti_fixes', 'mod.conf'))) {
      const mt = WorldMT.read(w.path);
      if (!mt.modEnabled('luanti_fixes')) { mt.set('load_mod_luanti_fixes', 'true'); mt.save(); }
    }
    args.push('--go', '--world', w.path);
    const gid = WorldMT.read(w.path).get('gameid');
    if (gid) args.push('--gameid', gid);
  }
  const child = spawn(st.install.cmd[0], args, { cwd: st.install.cwd, detached: true, stdio: 'ignore' });
  return new Promise((resolve, reject) => {
    child.once('error', (e) => reject(new Error('Could not start Luanti: ' + e.message)));
    child.once('spawn', () => { child.unref(); resolve(true); });
  });
});

function createWindow() {
  win = new BrowserWindow({
    width: 1120, height: 740, minWidth: 820, minHeight: 560,
    title: 'Luanti Launcher', backgroundColor: '#0b1220', show: false, icon: path.join(__dirname, '..', 'assets', 'icon.png'),
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false, sandbox: true },
  });
  Menu.setApplicationMenu(null);
  win.loadFile(path.join(__dirname, '..', 'ui', 'index.html'));
  win.once('ready-to-show', () => win.show());
  win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  win.webContents.on('will-navigate', (e) => e.preventDefault());
}

// Dev/test helper: LAUNCHER_SHOTS=<dir> saves a PNG of every tab, then quits.
async function shots(dir) {
  fs.mkdirSync(dir, { recursive: true });
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  await wait(1200);
  for (const tab of ['play', 'mods', 'contentdb', 'wiki', 'settings']) {
    await win.webContents.executeJavaScript(`document.querySelector('[data-tab="${tab}"]').click()`);
    await wait(1500);
    fs.writeFileSync(path.join(dir, tab + '.png'), (await win.webContents.capturePage()).toPNG());
  }
  app.quit();
}

// Dev/test helper: LAUNCHER_SCRIPT=<file.js> runs that script inside the page (it can use window.api and the DOM),
// writes its return value to <LAUNCHER_SCRIPT_OUT>/result.json and a final PNG, then quits.
async function runScript(file, out) {
  fs.mkdirSync(out, { recursive: true });
  await new Promise((r) => setTimeout(r, 1200));
  let res;
  try { res = { ok: true, value: await win.webContents.executeJavaScript('(async()=>{' + fs.readFileSync(file, 'utf8') + '})()') }; }
  catch (e) { res = { ok: false, error: String(e) }; }
  fs.writeFileSync(path.join(out, 'result.json'), JSON.stringify(res, null, 2));
  fs.writeFileSync(path.join(out, 'final.png'), (await win.webContents.capturePage()).toPNG());
  app.quit();
}

if (dataDir) {
  app.whenReady().then(() => {
    createWindow();
    if (process.env.LAUNCHER_SCRIPT) win.webContents.once('did-finish-load', () => runScript(process.env.LAUNCHER_SCRIPT, process.env.LAUNCHER_SCRIPT_OUT));
    if (process.env.LAUNCHER_SHOTS) win.webContents.once('did-finish-load', () => shots(process.env.LAUNCHER_SHOTS));
  });
  app.on('window-all-closed', () => app.quit());
}
