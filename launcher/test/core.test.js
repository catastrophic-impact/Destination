'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { WorldMT, listMods } = require('../src/worlds');
const sync = require('../src/sync');
const { detect: detectEngine, running: runningEngines } = require('../src/install');

const tmp = () => fs.mkdtempSync(path.join(os.tmpdir(), 'll-'));

test('world.mt round trip changes only load_mod lines', () => {
  const d = tmp();
  fs.writeFileSync(path.join(d, 'world.mt'), 'gameid = mineclonia\nload_mod_a = true\nload_mod_b = false\nbackend = sqlite3\n');
  const w = WorldMT.read(d);
  assert.ok(w.modEnabled('a')); assert.ok(!w.modEnabled('b')); assert.ok(!w.modEnabled('zzz'));
  w.set('load_mod_b', 'true'); w.set('load_mod_c', 'true'); w.save();
  assert.strictEqual(fs.readFileSync(path.join(d, 'world.mt'), 'utf8'), 'gameid = mineclonia\nload_mod_a = true\nload_mod_b = true\nbackend = sqlite3\nload_mod_c = true\n');
});

test('syncMods is idempotent, mirrors, and only removes its own mods', () => {
  const src = tmp(); const data = tmp();
  fs.mkdirSync(path.join(src, 'm1')); fs.writeFileSync(path.join(src, 'm1', 'init.lua'), '-- x');
  fs.mkdirSync(path.join(data, 'mods', 'foreign'), { recursive: true }); fs.writeFileSync(path.join(data, 'mods', 'foreign', 'init.lua'), '');
  assert.match(sync.syncMods(data, { modsSource: src }), /1 mods synced \(1 files changed, 0 removed\)/);
  assert.match(sync.syncMods(data, { modsSource: src }), /0 files changed/);
  fs.rmSync(path.join(src, 'm1'), { recursive: true });
  assert.match(sync.syncMods(data, { modsSource: src }), /1 removed/);
  assert.ok(fs.existsSync(path.join(data, 'mods', 'foreign')));
  assert.deepStrictEqual(listMods(data), ['foreign']);
});

test('addFiles filters by extension and accepts folders', () => {
  const src = tmp(); const world = tmp();
  fs.writeFileSync(path.join(src, 'a.ogg'), 'x'); fs.writeFileSync(path.join(src, 'b.txt'), 'x');
  const f = sync.FOLDERS.find((x) => x.id === 'skins');
  fs.writeFileSync(path.join(src, 'a.png'), 'x');
  assert.deepStrictEqual(sync.addFiles(world, f, [src]), { copied: 1, skipped: 2 });
  assert.deepStrictEqual(sync.listFolder(world, f), ['a.png']);
  assert.deepStrictEqual(sync.addFiles(world, f, [path.join(src, 'b.txt')]), { copied: 0, skipped: 1 });
  assert.throws(() => sync.removeFile(world, f, '../x'));
});

test('the bundled engine is found next to the launcher, other installs are ignored', () => {
  const dir = tmp();
  assert.strictEqual(detectEngine(dir, {}), null);                       // nothing there: not found (no flatpak/system fallback)
  fs.mkdirSync(path.join(dir, 'luanti', 'bin'), { recursive: true });
  fs.writeFileSync(path.join(dir, 'luanti', 'bin', 'luanti'), '#!/bin/sh\n', { mode: 0o755 });
  const inst = detectEngine(dir, {});
  assert.strictEqual(inst.kind, 'bundled'); assert.strictEqual(inst.dataDir, path.join(dir, 'luanti')); assert.deepStrictEqual(inst.cmd, [path.join(dir, 'luanti', 'bin', 'luanti')]);
  const other = tmp(); fs.mkdirSync(path.join(other, 'bin'));
  fs.writeFileSync(path.join(other, 'bin', 'luanti'), '#!/bin/sh\n', { mode: 0o755 });
  assert.strictEqual(detectEngine(tmp(), { LAUNCHER_ENGINE: other }).dataDir, other);   // dev override
  assert.deepStrictEqual(runningEngines(null), []);
  assert.deepStrictEqual(runningEngines(inst), []);                       // nothing of ours is running
});

test('music folder: shared mod, folders become groups, Sync never removes it, safe removal', () => {
  const src = tmp(); const data = tmp(); const mods = tmp();
  const f = sync.FOLDERS.find((x) => x.id === 'music');
  fs.mkdirSync(path.join(src, 'Rock')); fs.writeFileSync(path.join(src, 'Rock', 'a.ogg'), 'x'); fs.writeFileSync(path.join(src, 'Rock', 'b.mp3'), 'x');
  fs.writeFileSync(path.join(src, 'solo.ogg'), 'x');
  const r = sync.addFiles(data, f, [path.join(src, 'Rock'), path.join(src, 'solo.ogg')]);
  assert.deepStrictEqual(r, { copied: 2, skipped: 1 });
  assert.deepStrictEqual(sync.listFolder(data, f), ['Rock/a.ogg', 'solo.ogg']);
  assert.ok(fs.existsSync(path.join(data, 'mods', 'wm_music', 'mod.conf')) && fs.existsSync(path.join(data, 'mods', 'wm_music', 'init.lua')));
  assert.deepStrictEqual(listMods(data), ['wm_music']);
  fs.mkdirSync(path.join(mods, 'm1')); fs.writeFileSync(path.join(mods, 'm1', 'init.lua'), '');
  sync.syncMods(data, { modsSource: mods }); sync.syncMods(data, { modsSource: mods });
  assert.deepStrictEqual(sync.listFolder(data, f), ['Rock/a.ogg', 'solo.ogg']); // Sync leaves it alone
  assert.throws(() => sync.removeFile(data, f, '../x.ogg'));
  assert.throws(() => sync.removeFile(data, f, '../../etc/passwd'));
  sync.removeFile(data, f, 'Rock/a.ogg');
  assert.ok(!fs.existsSync(path.join(data, 'mods', 'wm_music', 'Rock'))); // empty group folder removed
  assert.deepStrictEqual(sync.listFolder(data, f), ['solo.ogg']);
});

test('mod metadata, dependency resolution and dependents', () => {
  const data = tmp();
  const mk = (n, conf) => { const d = path.join(data, 'mods', n); fs.mkdirSync(d, { recursive: true }); fs.writeFileSync(path.join(d, 'mod.conf'), conf); fs.writeFileSync(path.join(d, 'init.lua'), ''); };
  mk('a', 'name = a\ndescription = The A mod\ndepends = b, game_mod, ghost, opt?\n');
  mk('b', 'name = b\ndepends = c\noptional_depends = a, zzz\n');
  mk('c', 'name = c\n');
  fs.mkdirSync(path.join(data, 'games', 'g', 'mods', 'game_mod'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'g', 'mods', 'game_mod', 'init.lua'), '');
  const w = require('../src/worlds');
  const infos = w.listModsInfo(data);
  const a = infos.find((m) => m.name === 'a');
  assert.deepStrictEqual([a.description, a.depends, a.optional], ['The A mod', ['b', 'game_mod', 'ghost'], ['opt']]);
  const game = w.gameModNames(data, 'g');
  assert.ok(game.has('game_mod'));
  const r = w.resolveEnable(infos, 'a', game);
  assert.deepStrictEqual(r.enable.sort(), ['a', 'b', 'c']);
  assert.deepStrictEqual(r.missing, [{ mod: 'a', dep: 'ghost' }]); // game_mod is provided by the game, ghost is nowhere
  const on = new Set(['a', 'b', 'c']);
  assert.deepStrictEqual(w.dependentsOf(infos, 'c', (n) => on.has(n)).sort(), ['a', 'b']);
  assert.deepStrictEqual(w.dependentsOf(infos, 'a', (n) => on.has(n)), []);
});

test('create and delete worlds, with safety checks', () => {
  const data = tmp();
  fs.mkdirSync(path.join(data, 'games', 'mineclonia'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'mineclonia', 'game.conf'), 'title = Mineclonia\n');
  const w = require('../src/worlds');
  assert.deepStrictEqual(w.listGames(data).map((g) => [g.id, g.title]), [['mineclonia', 'Mineclonia']]);
  const r = w.createWorld(data, { name: 'Alpha', gameid: 'mineclonia', mode: 'creative', flat: true, mods: ['a', 'b'] });
  const mt = WorldMT.read(r.path);
  assert.strictEqual(mt.get('gameid'), 'mineclonia'); assert.strictEqual(mt.get('creative_mode'), 'true'); assert.strictEqual(mt.get('game_mode'), 'creative'); assert.ok(mt.modEnabled('a') && mt.modEnabled('b'));
  const meta = fs.readFileSync(path.join(r.path, 'map_meta.txt'), 'utf8');
  assert.match(meta, /mg_name = flat/); assert.match(meta, /^seed = \d+$/m); assert.match(meta, /\[end_of_params\]/);
  assert.strictEqual(w.listWorlds(data).length, 1);
  for (const bad of ['', '  ', '../x', 'a/b', '.hidden', 'x'.repeat(65), 'a:b']) assert.throws(() => w.createWorld(data, { name: bad, gameid: 'mineclonia' }), /name/i);
  assert.throws(() => w.createWorld(data, { name: 'Alpha', gameid: 'mineclonia' }), /already exists/);
  assert.throws(() => w.createWorld(data, { name: 'Beta', gameid: 'nope' }), /Unknown game/);
  // delete: only real worlds directly inside worlds/
  assert.throws(() => w.deleteWorld(data, data), /refusing/);
  assert.throws(() => w.deleteWorld(data, path.join(data, 'worlds')), /refusing/);
  assert.throws(() => w.deleteWorld(data, path.join(data, 'worlds', 'Alpha', '..', '..')), /refusing/);
  fs.mkdirSync(path.join(data, 'worlds', 'notaworld')); // no world.mt
  assert.throws(() => w.deleteWorld(data, path.join(data, 'worlds', 'notaworld')), /refusing/);
  w.deleteWorld(data, r.path);
  assert.ok(!fs.existsSync(r.path));
  assert.ok(fs.existsSync(path.join(data, 'games')));
});

test('mods source: configured wins, else a mods folder next to the launcher', () => {
  const base = tmp();
  const config = require('../src/config');
  assert.deepStrictEqual(config.resolveModsSource({ modsSource: '' }, base), { path: '', auto: false });
  fs.mkdirSync(path.join(base, 'mods'));
  assert.deepStrictEqual(config.resolveModsSource({ modsSource: '' }, base), { path: path.join(base, 'mods'), auto: true });
  assert.deepStrictEqual(config.resolveModsSource({ modsSource: '/x' }, base), { path: '/x', auto: false });
});

test('filter: blocks by whole word, not by substring', () => {
  const { blockedBy } = require('../src/filter');
  assert.ok(blockedBy({ name: 'pride_flags', title: 'Pride Flags' }));
  assert.ok(blockedBy({ name: 'x', description: 'A NSFW pack' }));
  assert.ok(blockedBy({ name: 'x', tags: ['LGBTQ'] }));
  assert.strictEqual(blockedBy({ name: 'sussex_castles', title: 'Transport and transforms', description: 'Proud of essex' }), '');
});

test('categories: built-in groups, assign, rename, delete', () => {
  const categories = require('../src/categories');
  const data = fs.mkdtempSync(path.join(os.tmpdir(), 'll-cat-'));
  fs.mkdirSync(path.join(data, 'mods'));
  let o = categories.overview(data, ['ours', 'theirs']);
  assert.deepStrictEqual(o.categories, [categories.OTHER]);
  assert.deepStrictEqual([o.of.ours, o.of.theirs], [categories.OTHER, categories.OTHER]);
  categories.add(data, 'Survival');
  assert.throws(() => categories.add(data, 'Survival'), /exists/);
  assert.throws(() => categories.add(data, categories.OTHER), /built-in/);
  categories.assign(data, 'theirs', 'Survival');
  assert.strictEqual(categories.overview(data, ['theirs']).of.theirs, 'Survival');
  categories.rename(data, 'Survival', 'Hard');
  assert.strictEqual(categories.overview(data, ['theirs']).of.theirs, 'Hard');
  categories.remove(data, 'Hard');
  assert.strictEqual(categories.overview(data, ['theirs']).of.theirs, categories.OTHER);
});

test('game modes: chosen at creation, old worlds map from creative_mode', () => {
  const data = tmp();
  fs.mkdirSync(path.join(data, 'games', 'mineclonia'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'mineclonia', 'game.conf'), 'title = Mineclonia\n');
  const w = require('../src/worlds');
  assert.throws(() => w.createWorld(data, { name: 'NoMode', gameid: 'mineclonia' }), /game mode/i);
  assert.throws(() => w.createWorld(data, { name: 'Bad', gameid: 'mineclonia', mode: 'peaceful' }), /game mode/i);
  for (const mode of ['creative', 'survival', 'hardcore']) {
    const r = w.createWorld(data, { name: mode, gameid: 'mineclonia', mode });
    const mt = WorldMT.read(r.path);
    assert.strictEqual(mt.get('game_mode'), mode); assert.strictEqual(mt.get('creative_mode'), mode === 'creative' ? 'true' : 'false'); assert.strictEqual(mt.get('enable_damage'), 'true');
  }
  const old = path.join(data, 'worlds', 'old'); fs.mkdirSync(old, { recursive: true });
  fs.writeFileSync(path.join(old, 'world.mt'), 'gameid = mineclonia\ncreative_mode = true\n');
  const old2 = path.join(data, 'worlds', 'old2'); fs.mkdirSync(old2, { recursive: true });
  fs.writeFileSync(path.join(old2, 'world.mt'), 'gameid = mineclonia\ncreative_mode = false\n');
  const by = Object.fromEntries(w.listWorlds(data).map((x) => [x.name, x.mode]));
  assert.deepStrictEqual(by, { creative: 'creative', survival: 'survival', hardcore: 'hardcore', old: 'creative', old2: 'survival' });
});

test('hardcore worlds marked for deletion are removed once Luanti has closed them', () => {
  const data = tmp();
  fs.mkdirSync(path.join(data, 'games', 'mineclonia'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'mineclonia', 'game.conf'), 'title = Mineclonia\n');
  const w = require('../src/worlds');
  const mk = (name, mode) => { const r = w.createWorld(data, { name, gameid: 'mineclonia', mode }); fs.writeFileSync(path.join(r.path, w.DELETE_MARKER), ''); return r.path; };
  const hc = mk('HC', 'hardcore'), busy = mk('Busy', 'hardcore'), sv = mk('SV', 'survival'), cr = mk('CR', 'creative');
  const clean = w.createWorld(data, { name: 'Clean', gameid: 'mineclonia', mode: 'hardcore' });
  assert.deepStrictEqual(w.purgeDeadWorlds(data, (p) => p === busy), ['HC']);
  assert.ok(!fs.existsSync(hc)); assert.ok(fs.existsSync(busy) && fs.existsSync(sv) && fs.existsSync(cr) && fs.existsSync(clean.path)); // running, other modes and unmarked worlds stay
  assert.deepStrictEqual(w.purgeDeadWorlds(data, () => false), ['Busy']); // closed now
  assert.deepStrictEqual(w.purgeDeadWorlds(data, () => false), []);
});

test('starting a world copies its creative_mode and enable_damage into minetest.conf (the menu is skipped)', () => {
  const data = tmp();
  fs.mkdirSync(path.join(data, 'games', 'mineclonia'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'mineclonia', 'game.conf'), 'title = Mineclonia\n');
  const w = require('../src/worlds');
  const r = w.createWorld(data, { name: 'Beta', gameid: 'mineclonia', mode: 'survival' });
  fs.writeFileSync(path.join(data, 'minetest.conf'), 'enable_damage = false\ncreative_mode = true\nname = tester\n');
  w.applyWorldSettings(data, r.path);
  const conf = fs.readFileSync(path.join(data, 'minetest.conf'), 'utf8');
  assert.match(conf, /^creative_mode = false$/m); assert.match(conf, /^enable_damage = true$/m); assert.match(conf, /^name = tester$/m);
});

test('currentGame: saved choice, else Destination, else the first game', () => {
  const { currentGame } = require('../src/worlds');
  const games = [{ id: 'mineclonia' }, { id: 'destination' }, { id: 'zzz' }];
  assert.strictEqual(currentGame(games, 'zzz'), 'zzz');
  assert.strictEqual(currentGame(games, 'gone'), 'destination');
  assert.strictEqual(currentGame([{ id: 'a' }, { id: 'b' }], ''), 'a');
  assert.strictEqual(currentGame([], 'x'), '');
});

test('world features: manifest from the game, written at creation, locked ones never change', () => {
  const data = tmp();
  const game = path.join(data, 'games', 'destination');
  fs.mkdirSync(path.join(game, 'mods', 'DESTINATION', 'luanti_fixes'), { recursive: true });
  fs.writeFileSync(path.join(game, 'game.conf'), 'title = Destination\n');
  fs.mkdirSync(path.join(data, 'games', 'mineclonia'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'mineclonia', 'game.conf'), 'title = Mineclonia\n');
  fs.copyFileSync(path.join(__dirname, '..', '..', 'mods', 'luanti_fixes', 'features.json'), path.join(game, 'mods', 'DESTINATION', 'luanti_fixes', 'features.json'));
  const f = require('../src/features');
  const w = require('../src/worlds');
  const list = f.manifest(data, 'destination');
  assert.ok(list.length >= 8);
  assert.ok(list.some((x) => x.id === 'nosleep' && x.type === 'free') && list.some((x) => x.id === 'dungeoneer' && x.type === 'locked'));
  assert.deepStrictEqual(f.manifest(data, 'mineclonia'), []); // a game without a manifest has no features
  const r = w.createWorld(data, { name: 'Feat', gameid: 'destination', mode: 'survival', features: { nosleep: false, dungeoneer: false } });
  const mt = WorldMT.read(r.path);
  assert.strictEqual(mt.get('mc_feature_nosleep'), 'false'); assert.strictEqual(mt.get('mc_feature_dungeoneer'), 'false'); assert.strictEqual(mt.get('mc_feature_effects'), 'true');
  // free: changeable; locked: refused, and nothing is written when it is refused
  f.applyToWorld(list, mt, { nosleep: true, mobcrate: false });
  let again = WorldMT.read(r.path);
  assert.strictEqual(again.get('mc_feature_nosleep'), 'true'); assert.strictEqual(again.get('mc_feature_mobcrate'), 'false');
  assert.throws(() => f.applyToWorld(list, again, { dungeoneer: true, effects: false }), /cannot be changed/);
  again = WorldMT.read(r.path);
  assert.strictEqual(again.get('mc_feature_dungeoneer'), 'false'); assert.strictEqual(again.get('mc_feature_effects'), 'true');
  // the same value for a locked feature is not a change
  f.applyToWorld(list, again, { dungeoneer: false });
  // a world without lines (made before features existed) reads as defaults (on)
  const old = w.createWorld(data, { name: 'Old', gameid: 'mineclonia', mode: 'survival' });
  assert.ok(f.worldFeatures(list, WorldMT.read(old.path)).every((x) => x.enabled));
});

test('the shared music mod is switched on for worlds whose game has Wave Matrix built in', () => {
  const data = tmp();
  const w = require('../src/worlds');
  const mk = (id, withWm) => {
    const g = path.join(data, 'games', id);
    fs.mkdirSync(path.join(g, 'mods', 'DESTINATION', 'wavematrix'), { recursive: true });
    fs.writeFileSync(path.join(g, 'game.conf'), `title = ${id}\n`);
    fs.writeFileSync(path.join(g, 'mods', 'DESTINATION', 'wavematrix', 'mod.conf'), withWm ? 'name = wavematrix\n' : 'name = other\n');
  };
  mk('destination', true); mk('plain', false);
  const wm = path.join(data, 'mods', 'wm_music'); fs.mkdirSync(wm, { recursive: true });
  const a = w.createWorld(data, { name: 'A', gameid: 'destination', mode: 'survival' });
  const b = w.createWorld(data, { name: 'B', gameid: 'plain', mode: 'survival' });
  assert.strictEqual(w.enableMusicForWorld(data, a.path), false);           // no wm_music mod installed yet: nothing to do
  fs.writeFileSync(path.join(wm, 'mod.conf'), 'name = wm_music\n');
  assert.strictEqual(w.enableMusicForWorld(data, a.path), true);            // Destination has Wave Matrix: switched on
  assert.ok(WorldMT.read(a.path).modEnabled('wm_music'));
  assert.strictEqual(w.enableMusicForWorld(data, a.path), false);           // already on
  assert.strictEqual(w.enableMusicForWorld(data, b.path), false);           // a game without Wave Matrix: left alone
  assert.ok(!WorldMT.read(b.path).modEnabled('wm_music'));
});

test('Minecraft music import: finds music in an assets folder, copies only real ogg files, keeps what is there', async () => {
  const mc = require('../src/mcimport');
  const home = tmp();
  const assets = path.join(home, '.minecraft', 'assets');
  fs.mkdirSync(path.join(assets, 'indexes'), { recursive: true });
  fs.mkdirSync(path.join(assets, 'objects'), { recursive: true });
  const objects = {};
  const add = (key, data, hashChar) => {
    const hash = hashChar.repeat(40);
    fs.mkdirSync(path.join(assets, 'objects', hash.slice(0, 2)), { recursive: true });
    fs.writeFileSync(path.join(assets, 'objects', hash.slice(0, 2), hash), data);
    objects[key] = { hash, size: data.length };
  };
  add('minecraft/sounds/music/game/calm1.ogg', Buffer.from('OggS-fake-one'), 'a');
  add('minecraft/sounds/music/game/nether/rubedo.ogg', Buffer.from('OggS-fake-two'), 'b');
  add('minecraft/sounds/music/game/end/boss.ogg', Buffer.from('OggS-fake-three'), 'c');
  add('minecraft/sounds/music/menu/menu1.ogg', Buffer.from('OggS-menu'), 'd');
  add('minecraft/sounds/records/cat.ogg', Buffer.from('OggS-disc'), 'e');
  add('minecraft/sounds/music/game/notogg.ogg', Buffer.from('RIFF-not-ogg'), 'f');
  add('minecraft/sounds/mob/cow/say1.ogg', Buffer.from('OggS-cow'), '1');                    // not music
  objects['minecraft/sounds/music/game/missing.ogg'] = { hash: '9'.repeat(40), size: 5 };     // listed but not on disk
  objects['minecraft/sounds/music/game/../evil.ogg'] = { hash: 'a'.repeat(40), size: 5 };     // path trick
  fs.writeFileSync(path.join(assets, 'indexes', '12.json'), JSON.stringify({ objects: { 'minecraft/sounds/mob/cow/say1.ogg': objects['minecraft/sounds/mob/cow/say1.ogg'] } }));
  fs.writeFileSync(path.join(assets, 'indexes', '34.json'), JSON.stringify({ objects }));
  assert.deepStrictEqual(mc.findAssets(home), [assets]);
  assert.strictEqual(mc.resolveAssets(path.join(home, '.minecraft')), assets);     // the Minecraft folder works too
  assert.strictEqual(mc.resolveAssets(home), '');
  const groups = mc.plan(assets);
  const names = (id) => groups.find((g) => g.id === id).files.map((f) => f.name);
  assert.deepStrictEqual(names('overworld').sort(), ['calm1.ogg', 'notogg.ogg']);  // missing/evil entries are not offered
  assert.deepStrictEqual(names('nether'), ['rubedo.ogg']); assert.deepStrictEqual(names('end'), ['boss.ogg']);
  assert.ok(groups.find((g) => g.id === 'discs') && !groups.find((g) => g.id === 'discs').on);  // discs are off by default
  const dest = path.join(tmp(), 'wm_music');
  const r = await mc.importGroups(assets, dest, ['overworld', 'nether', 'menu']);
  assert.deepStrictEqual([r.copied, r.skipped, r.bad], [3, 0, 1]);                 // notogg.ogg is not an Ogg file
  assert.ok(fs.existsSync(path.join(dest, 'Minecraft - Overworld', 'calm1.ogg')));
  assert.ok(fs.existsSync(path.join(dest, 'Minecraft - Nether', 'rubedo.ogg')));
  assert.ok(!fs.existsSync(path.join(dest, 'Minecraft - End')) && !fs.existsSync(path.join(dest, 'Minecraft - Discs')));  // unticked groups are not touched
  assert.ok(!fs.existsSync(path.join(dest, 'Minecraft - Overworld', 'notogg.ogg')));
  const r2 = await mc.importGroups(assets, dest, ['overworld', 'nether', 'menu']);
  assert.deepStrictEqual([r2.copied, r2.skipped], [0, 3]);                         // a second import changes nothing
});

test('skins and capes: accepted sizes, slim arms guess, data file, engine settings', () => {
  const sk = require('../src/skin');
  // sizes
  assert.deepStrictEqual(sk.targetSize('skin', 64, 64), { w: 64, h: 64 }); assert.deepStrictEqual(sk.targetSize('skin', 64, 32), { w: 64, h: 32 });
  assert.deepStrictEqual(sk.targetSize('skin', 128, 128), { w: 64, h: 64 }); assert.deepStrictEqual(sk.targetSize('skin', 256, 256), { w: 64, h: 64 });
  assert.deepStrictEqual(sk.targetSize('skin', 128, 64), { w: 64, h: 32 });
  assert.strictEqual(sk.targetSize('skin', 32, 32), null); assert.strictEqual(sk.targetSize('skin', 100, 100), null); assert.strictEqual(sk.targetSize('skin', 64, 48), null);
  assert.deepStrictEqual(sk.targetSize('cape', 64, 32), { w: 64, h: 32 }); assert.deepStrictEqual(sk.targetSize('cape', 128, 64), { w: 64, h: 32 });
  assert.strictEqual(sk.targetSize('cape', 64, 64), null); assert.strictEqual(sk.targetSize('cape', 22, 17), null);
  // an old 64x32 skin becomes 64x64: top half unchanged, left arm/leg = the right ones mirrored face by face
  {
    const src = Buffer.alloc(64 * 32 * 4); for (let i = 0; i < src.length; i++) src[i] = (i * 7 + (i >> 8)) % 251;
    const out = sk.legacyTo64(src), px = (b, x, y) => b.subarray((y * 64 + x) * 4, (y * 64 + x) * 4 + 4).toString('hex');
    assert.strictEqual(out.length, 64 * 64 * 4); assert.ok(out.subarray(0, src.length).equals(src));
    assert.strictEqual(px(out, 36, 52), px(src, 47, 20)); assert.strictEqual(px(out, 39, 63), px(src, 44, 31));   // arm front, flipped
    assert.strictEqual(px(out, 32, 52), px(src, 51, 20)); assert.strictEqual(px(out, 40, 52), px(src, 43, 20));   // arm side faces swap
    assert.strictEqual(px(out, 20, 52), px(src, 7, 20)); assert.strictEqual(px(out, 23, 63), px(src, 4, 31));     // leg front, flipped
  }
  // slim arms: the outer arm column (x 55) is empty in slim skins
  const rgba = (paint) => { const b = Buffer.alloc(64 * 64 * 4); for (const [x, y] of paint) b[(y * 64 + x) * 4 + 3] = 255; return b; };
  const arm = []; for (let y = 20; y < 26; y++) for (let x = 44; x < 55; x++) arm.push([x, y]);
  assert.strictEqual(sk.slimFromRGBA(rgba(arm), 64, 64), true);                                   // columns up to 54 only: slim
  assert.strictEqual(sk.slimFromRGBA(rgba(arm.concat([[55, 22], [55, 23]])), 64, 64), false);     // column 55 painted: wide
  assert.strictEqual(sk.slimFromRGBA(rgba([]), 64, 64), false);                                    // empty image: not guessed slim
  assert.strictEqual(sk.slimFromRGBA(Buffer.alloc(64 * 32 * 4), 64, 32), false);                   // old 64x32 skins are always wide
  // data file + engine settings
  const eng = tmp();
  assert.throws(() => sk.install(eng, [], []), /no skin support/);
  fs.mkdirSync(path.join(eng, 'clientmods', 'skindependence'), { recursive: true });
  fs.writeFileSync(path.join(eng, 'clientmods', 'skindependence', 'init.lua'), '-- client mod\n');
  fs.writeFileSync(path.join(eng, 'minetest.conf'), 'name = probe\nenable_client_modding = false\n');
  sk.install(eng, [{ name: 'Steve "blue"', png: Buffer.from('abc'), h: 64, slim: false }, { name: 'Alex', png: Buffer.from('xyz'), h: 32, slim: true }], [{ name: 'red cape', png: Buffer.from('cape') }]);
  const lua = fs.readFileSync(path.join(eng, 'clientmods', 'skindependence', 'skin_data.lua'), 'utf8');
  assert.match(lua, /skins = \{/); assert.match(lua, /name = "Steve \\"blue\\"", model = "wide", h = 64, png = "YWJj"/); assert.match(lua, /name = "Alex", model = "slim", h = 32/);
  assert.match(lua, /capes = \{\n    \{ name = "red cape", png = "Y2FwZQ==" \}/);
  assert.match(fs.readFileSync(path.join(eng, 'clientmods', 'mods.conf'), 'utf8'), /^load_mod_skindependence = true$/m);
  const conf = fs.readFileSync(path.join(eng, 'minetest.conf'), 'utf8');
  assert.match(conf, /^name = probe$/m); assert.match(conf, /^enable_client_modding = true$/m); assert.match(conf, /^enable_mod_channels = true$/m);
  sk.install(eng, [], []);                                                                           // again: no duplicate lines
  assert.strictEqual(fs.readFileSync(path.join(eng, 'clientmods', 'mods.conf'), 'utf8').match(/load_mod_skindependence/g).length, 1);
  assert.strictEqual(fs.readFileSync(path.join(eng, 'minetest.conf'), 'utf8').match(/enable_client_modding/g).length, 1);
  // folder listing
  fs.mkdirSync(sk.skinsDir(eng), { recursive: true });
  for (const n of ['b.png', 'A.PNG', 'c.txt']) fs.writeFileSync(path.join(sk.skinsDir(eng), n), 'x');
  assert.deepStrictEqual(sk.listPngs(sk.skinsDir(eng)), ['A.PNG', 'b.png']);
  assert.deepStrictEqual(sk.listPngs(path.join(eng, 'nothing')), []);
});

test('texture packs: bundled pack is copied on first use, per world choice becomes texture_path, default clears it', () => {
  const base = tmp(), data = tmp();
  const pack = path.join(base, 'textures', 'refi_textures');
  fs.mkdirSync(path.join(pack, 'textures'), { recursive: true });
  fs.writeFileSync(path.join(pack, 'texture_pack.conf'), 'title = REFI\nname = refi_textures\n');
  fs.writeFileSync(path.join(pack, 'textures', 'a.png'), 'x');
  fs.mkdirSync(path.join(data, 'games', 'mineclonia'), { recursive: true });
  fs.writeFileSync(path.join(data, 'games', 'mineclonia', 'game.conf'), 'title = Mineclonia\n');
  const w = require('../src/worlds'), tp = require('../src/texturepacks');
  assert.deepStrictEqual(tp.bundled(base).map((p) => p.name), ['refi_textures']);
  const plain = w.createWorld(data, { name: 'Plain', gameid: 'mineclonia', mode: 'survival' });
  const fancy = w.createWorld(data, { name: 'Fancy', gameid: 'mineclonia', mode: 'survival', texturePack: 'refi_textures' });
  assert.strictEqual(w.listWorlds(data).find((x) => x.name === 'Fancy').texturePack, 'refi_textures');
  fs.writeFileSync(path.join(data, 'minetest.conf'), 'name = tester\n');
  tp.applyToConf(base, data, w.WorldMT.read(fancy.path));
  let conf = fs.readFileSync(path.join(data, 'minetest.conf'), 'utf8');
  assert.match(conf, new RegExp('^texture_path = ' + path.join(data, 'textures', 'refi_textures').replace(/[\\/.]/g, '\\$&') + '$', 'm'));
  assert.match(conf, /^name = tester$/m);
  assert.ok(fs.existsSync(path.join(data, 'textures', 'refi_textures', 'textures', 'a.png')));
  tp.applyToConf(base, data, w.WorldMT.read(plain.path));
  assert.match(fs.readFileSync(path.join(data, 'minetest.conf'), 'utf8'), /^texture_path = $/m);
  // changing a world's pack later; a copy changed by hand is never overwritten
  const mt = w.WorldMT.read(plain.path); tp.setForWorld(base, data, mt, 'refi_textures');
  assert.strictEqual(tp.forWorld(w.WorldMT.read(plain.path)), 'refi_textures');
  assert.throws(() => tp.setForWorld(base, data, mt, 'nope'), /Unknown texture pack/);
  fs.writeFileSync(path.join(data, 'textures', 'refi_textures', 'textures', 'a.png'), 'mine');
  fs.writeFileSync(path.join(pack, 'textures', 'a.png'), 'newer');
  tp.ensure(base, data, 'refi_textures');
  assert.strictEqual(fs.readFileSync(path.join(data, 'textures', 'refi_textures', 'textures', 'a.png'), 'utf8'), 'mine');
});
