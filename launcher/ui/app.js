'use strict';
const $ = (s, el = document) => el.querySelector(s);
const view = $('#view');
const S = { tab: 'play', st: null, world: null };

function h(tag, attrs = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (k === 'class') el.className = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (v === true) el.setAttribute(k, '');
    else if (v !== false && v != null) el.setAttribute(k, v);
  }
  for (const kid of kids.flat()) if (kid != null && kid !== false) el.append(kid.nodeType ? kid : document.createTextNode(kid));
  return el;
}

let toastTimer;
function toast(msg, err = false) {
  const t = $('#toast');
  t.textContent = msg; t.className = 'toast' + (err ? ' err' : ''); t.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { t.hidden = true; }, err ? 7000 : 3500);
}
async function run(fn, okMsg) {
  try { const r = await fn(); if (okMsg) toast(typeof okMsg === 'function' ? okMsg(r) : okMsg); return r; }
  catch (e) { toast(e.message, true); return undefined; }
}

async function refresh() {
  S.st = await api.state();
  const inst = S.st.install;
  const pill = $('#install');
  pill.className = 'pill' + (inst ? '' : ' bad');
  pill.title = inst ? inst.dataDir : '';
  pill.textContent = inst ? 'Luanti ready' : 'Luanti not found: the "luanti" folder must be next to the launcher';
  // Like Luanti's main menu: pick the game first, then only that game's worlds are shown.
  const gp = $('#gamepick'), gs = $('#gamesel');
  gp.hidden = !S.st.games.length;
  if (!orphanWorlds().length) S.other = false;
  gs.replaceChildren(...S.st.games.map((g) => h('option', { value: g.id, selected: !S.other && g.id === S.st.game }, g.title)),
    ...(orphanWorlds().length ? [h('option', { value: OTHER, selected: !!S.other }, 'Other saves')] : []));
  const cw = curWorlds();
  if (!cw.find((w) => w.path === S.world)) S.world = cw[0]?.path || null;
}
// "Other saves": worlds whose game is not installed (otherwise they are invisible yet still block their name)
const OTHER = '__other';
const orphanWorlds = () => S.st.worlds.filter((w) => !S.st.games.some((g) => g.id === w.gameid));
const curWorlds = () => (S.other ? orphanWorlds() : S.st.worlds.filter((w) => w.gameid === S.st.game));
$('#gamesel').addEventListener('change', async (e) => {
  if (e.target.value === OTHER) { S.other = true; S.world = null; await refresh(); return show(S.tab); }
  S.other = false;
  const r = await run(() => api.setGame(e.target.value));
  if (r) { S.st = r; S.world = null; await show(S.tab); }
});

function worldSelect(onchange) {
  const sel = h('select', { onchange: (e) => { S.world = e.target.value; onchange(); } },
    curWorlds().map((w) => h('option', { value: w.path, selected: w.path === S.world }, w.name)));
  return h('div', { class: 'row' }, h('span', { class: 'sub', style: 'margin:0' }, 'World'), sel);
}

// ---- tabs -------------------------------------------------------------------------------------

const ago2 = (ms) => {
  const m = Math.floor((Date.now() - ms) / 60000);
  if (m < 2) return 'just now'; if (m < 60) return m + ' minutes ago';
  const hr = Math.floor(m / 60); if (hr < 24) return hr + (hr === 1 ? ' hour ago' : ' hours ago');
  const d = Math.floor(hr / 24); if (d < 60) return d + (d === 1 ? ' day ago' : ' days ago');
  return new Date(ms).toLocaleDateString();
};
async function renderPlay() {
  const st = S.st;
  S.packs = await api.texturePacks().catch(() => S.packs || []); // for the titles in the world list
  const runningNow = new Set((await run(() => api.running()) || []).map((r) => r.world)); // worlds Luanti has open right now
  const list = h('div', { class: 'list' });
  for (const w of curWorlds()) {
    list.append(h('div', { class: 'world' + (w.path === S.world ? ' sel' : ''), ondblclick: S.other ? null : () => launch(w.path), onclick: () => { S.world = w.path; renderPlay(); } },
      h('div', { class: 'ic' }), h('div', {}, h('div', { class: 't' }, w.name, ' ', h('span', { class: 'tag' }, MODE_LABEL[w.mode] || w.mode), w.texturePack ? h('span', { class: 'tag' }, 'Textures: ' + packTitle(w.texturePack)) : null), h('div', { class: 'd', title: w.path }, w.played ? 'Last played ' + ago2(w.played) : 'Never played'))));
  }
  const cur = curWorlds().find((w) => w.path === S.world);
  const curRunning = !!(cur && runningNow.has(cur.path));
  const gs = st.install ? await api.gameStatus().catch(() => null) : null;
  const banner = gs && gs.available && (gs.state === 'new' || gs.state === 'update')
    ? h('div', { class: 'card', style: 'margin-bottom:14px' }, h('div', { class: 'row' }, h('div', {}, h('b', {}, gs.state === 'new' ? `${gs.title} is not installed yet` : `A newer ${gs.title} came with the launcher`),
      h('div', { class: 'hint' }, 'It is the game your worlds are built on.')), h('span', { class: 'spacer' }),
      h('button', { class: 'btn primary', onclick: async () => { const r = await run(() => api.gameInstall(false), `${gs.title} ${gs.state === 'new' ? 'installed' : 'updated'}`); if (r) { await refresh(); renderPlay(); } } }, gs.state === 'new' ? 'Install' : 'Update')))
    : null;
  view.replaceChildren(
    banner || '',
    h('h2', {}, 'Your worlds'),
    h('p', { class: 'sub' }, S.other ? 'These worlds belong to a game that is not installed, so they cannot be played. You can only delete them.' : 'Pick a world and press Play. Double-click a world to start it right away.'),
    curWorlds().length ? list : h('div', { class: 'empty' }, st.install ? 'No worlds for this game yet. Press "New world" to create one.' : 'Luanti was not found: the "luanti" folder must be next to the launcher.'),
    h('div', { class: 'row actions' },
      h('button', { class: 'btn primary big', disabled: !cur || S.other || curRunning, title: curRunning ? 'This world is running' : '', onclick: () => launch(cur.path) }, curRunning ? 'RUNNING' : cur ? `►  PLAY  ${cur.name}` : '►  PLAY'),
      h('button', { class: 'btn', disabled: !st.install || S.other, onclick: () => launch(null) }, 'Open Luanti menu'),
      h('span', { class: 'spacer' }),
      h('button', { class: 'btn', disabled: !st.install || !st.games.length || S.other, onclick: newWorldDialog }, '+ New world'),
      h('button', { class: 'btn', disabled: !cur || S.other || curRunning, title: curRunning ? 'Close the world in Luanti first' : '', onclick: () => worldSettingsDialog(cur) }, 'World settings'),
      h('button', { class: 'btn danger', disabled: !cur || curRunning, title: curRunning ? 'Close the world in Luanti first' : '', onclick: () => deleteWorldDialog(cur) }, 'Delete world')));
}
const MODE_LABEL = { creative: 'Creative', survival: 'Survival', hardcore: 'Hardcore' };
async function launch(worldPath) {
  await run(() => api.launch(worldPath), 'Luanti is starting...');
}

// ---- dialogs ----------------------------------------------------------------------------------

function modal(title, body, buttons) {
  const back = h('div', { class: 'modal-back' });
  const close = () => back.remove();
  back.addEventListener('mousedown', (e) => { if (e.target === back) close(); });
  const card = h('div', { class: 'modal' }, h('h2', {}, title), body, h('div', { class: 'row end' }, buttons(close)));
  back.append(card);
  document.body.append(back);
  return { close, card };
}

// ---- texture packs ----------------------------------------------------------------------------
const packTitle = (name) => ((S.packs || []).find((p) => p.name === name) || {}).title || name;
// A drop-down: the game's own textures (the default) or one of the packs. `current` = pack name of the world ('' = default).
function packPicker(packs, current) {
  const sel = h('select', {}, h('option', { value: '' }, 'Default textures (the game\'s own)'),
    packs.map((p) => h('option', { value: p.name }, p.title + (p.bundled ? ' (comes with the launcher)' : ''))));
  sel.value = packs.some((p) => p.name === current) ? current : '';
  const note = h('div', { class: 'sub', style: 'margin:4px 0 0' });
  const upd = () => { const p = packs.find((x) => x.name === sel.value); note.textContent = p ? `${p.description}${p.author ? ' By ' + p.author + '.' : ''}` : 'The textures the game ships with.'; };
  sel.addEventListener('change', upd); upd();
  return { el: h('div', {}, sel, note), value: () => sel.value };
}

// One switch per game feature. Locked ones are greyed out when `fixed` (an existing world): they were chosen at creation.
function featureList(list, fixed) {
  const boxes = {};
  const el = h('div', { class: 'feats' }, list.map((f) => {
    const cb = h('input', { type: 'checkbox' });
    cb.checked = f.enabled;
    const lock = fixed && f.type === 'locked';
    cb.disabled = lock;
    boxes[f.id] = cb;
    return h('label', { class: 'feat' + (lock ? ' fixed' : ''), title: lock ? 'Chosen when the world was created; it cannot be changed later.' : '' }, cb,
      h('span', {}, h('b', {}, f.name), f.type === 'locked' && !fixed ? h('span', { class: 'tag' }, 'cannot be changed later') : lock ? h('span', { class: 'tag' }, 'fixed') : null, h('div', { class: 'md' }, f.description)));
  }));
  return { el, values: () => Object.fromEntries(Object.entries(boxes).filter(([, cb]) => !cb.disabled).map(([id, cb]) => [id, cb.checked])) };
}

async function worldSettingsDialog(w) {
  const list = await run(() => api.features(w.gameid, w.path));
  if (!list) return;
  const fl = featureList(list, true);
  const packs = await api.texturePacks().catch(() => []);
  const tp = packPicker(packs, w.texturePack || '');
  modal('World settings: ' + w.name, h('div', {},
    h('p', { class: 'sub' }, 'Close Luanti before changing these. Greyed-out features were chosen when the world was created.'),
    packs.length ? h('div', { class: 'field' }, h('label', {}, 'Textures (applied the next time you press Play)'), tp.el) : null,
    list.length ? fl.el : null),
  (close) => [
    h('button', { class: 'btn', onclick: close }, 'Cancel'),
    h('button', { class: 'btn primary', onclick: async () => {
      const r = await run(async () => { if (packs.length && tp.value() !== (w.texturePack || '')) await api.setTexturePack(w.path, tp.value()); return list.length ? api.setFeatures(w.path, fl.values()) : true; }, 'Saved');
      if (r) { close(); await refresh(); renderPlay(); } } }, 'Save')]);
}

async function newWorldDialog() {
  const featList = await run(() => api.features(S.st.game)) || [];
  const packs = await api.texturePacks().catch(() => []);
  const tp = packPicker(packs, '');
  const st = S.st;
  const name = h('input', { type: 'text', placeholder: 'My world', maxlength: '64' });
  const gameTitle = (st.games.find((g) => g.id === st.game) || {}).title || st.game;
  const mode = h('select', {}, h('option', { value: 'survival' }, 'Survival'), h('option', { value: 'creative' }, 'Creative'), h('option', { value: 'hardcore' }, 'Hardcore'));
  const modeNote = h('div', { class: 'sub', style: 'margin:4px 0 0' });
  const MODE_NOTE = { survival: 'Normal survival. The mode cannot be changed later and Creative is never available.',
    creative: 'Creative, and you can switch between Creative and Survival in the game. The mode of the world cannot be changed later.',
    hardcore: 'Survival with permanent death: when you die you become a spectator. The mode cannot be changed later and Creative is never available.' };
  mode.addEventListener('change', () => { modeNote.textContent = MODE_NOTE[mode.value]; });
  modeNote.textContent = MODE_NOTE[mode.value];
  const type = h('select', {}, h('option', { value: 'default' }, 'Default'), h('option', { value: 'flat' }, 'Flat (for testing and building)'));
  const fs_ = featureList(featList, false);
  const field = (label, el) => h('div', { class: 'field' }, h('label', {}, label), el);
  const check = (el, text) => h('label', { class: 'check' }, el, ' ', text);
  const m = modal('New world', h('div', {},
    field('Name', name), field('Game mode (cannot be changed after the world is made)', h('div', {}, mode, modeNote)), field('Game', h('div', { class: 'sub', style: 'margin:0' }, gameTitle + ' (change it in the Game box at the top)')), field('World type', type),
    packs.length ? field('Textures (you can change this later in World settings)', tp.el) : null,
    featList.length ? field('Game features (switch them on or off for this world)', fs_.el) : null),
  (close) => [
    h('button', { class: 'btn', onclick: close }, 'Cancel'),
    h('button', { class: 'btn primary', onclick: async () => {
      const r = await run(() => api.createWorld({ name: name.value, gameid: st.game, mode: mode.value, flat: type.value === 'flat', features: fs_.values(), texturePack: tp.value() }), (w) => `Created "${w.name}"`);
      if (r) { close(); await refresh(); S.world = r.path; renderPlay(); }
    } }, 'Create')]);
  name.focus();
  name.addEventListener('keydown', (e) => { if (e.key === 'Enter') m.card.querySelector('.btn.primary').click(); });
}

function deleteWorldDialog(w) {
  const confirm = h('input', { type: 'text', placeholder: w.name });
  const m = modal('Delete world', h('div', {},
    h('p', { class: 'sub' }, 'This permanently deletes the world and everything built in it. It cannot be undone.'),
    h('div', { class: 'paths', style: 'margin-bottom:12px' }, w.path),
    h('div', { class: 'field' }, h('label', {}, `Type the world name to confirm: ${w.name}`), confirm)),
  (close) => [
    h('button', { class: 'btn', onclick: close }, 'Cancel'),
    h('button', { class: 'btn danger', id: 'del-go', disabled: true, onclick: async () => {
      const r = await run(() => api.deleteWorld(w.path), (n) => `Deleted "${n}"`);
      if (r !== undefined) { close(); S.world = null; await refresh(); renderPlay(); }
    } }, 'Delete forever')]);
  const go = m.card.querySelector('#del-go');
  confirm.addEventListener('input', () => { go.disabled = confirm.value !== w.name; });
  confirm.focus();
}

async function renderMods() {
  const st = S.st;
  if (S.other) return view.replaceChildren(h('div', { class: 'empty' }, 'Other saves belong to a game that is not installed: there is nothing to set up for them.'));
  if (!curWorlds().length) return view.replaceChildren(h('div', { class: 'empty' }, 'No worlds for this game yet (Play tab, New world).'));
  const data = await run(() => api.mods(S.world)) || { categories: [], builtin: [], mods: [] };
  const mods = data.mods;
  const feats = await api.features(S.st.game).catch(() => []);
  let filter = '';
  const body = h('div', {});
  const count = h('span', { class: 'sub', style: 'margin:0' });
  const reload = async () => { const top = view.scrollTop; await renderMods(); view.scrollTop = top; };
  const setAll = (on, cat) => async () => {
    const r = await run(() => api.setAllMods(S.world, on, cat || ''));
    if (r && r.pulled.length) toast('Also switched on (needed): ' + r.pulled.join(', '));
    if (r && r.missing.length) toast('Missing mods: ' + r.missing.map((x) => `${x.dep} (needed by ${x.mod})`).join(', '), true);
    reload();
  };
  const modRow = (m) => {
    const info = h('div', { class: 'mi' }, h('span', { class: 'mn' }, m.name));
    if (m.description) info.append(h('div', { class: 'md' }, m.description));
    const tags = h('div', { class: 'tags' });
    if (m.name === 'wm_music') tags.append(h('span', { class: 'tag data' }, 'music folder (shared)'));
    if (m.depends.length) tags.append(h('span', { class: 'tag' }, 'needs ' + m.depends.join(', ')));
    if (m.missing.length) tags.append(h('span', { class: 'tag bad' }, 'missing: ' + m.missing.join(', ')));
    if (tags.childNodes.length) info.append(tags);
    const move = h('select', { class: 'catsel', title: 'Move to category', onclick: (e) => e.stopPropagation(), onchange: async (e) => { e.stopPropagation(); await run(() => api.catAssign(m.name, e.target.value)); reload(); } },
      data.categories.map((c) => h('option', { value: c, selected: c === m.category }, c)));
    info.append(move);
    const el = h('div', { class: 'mod' + (m.enabled ? ' on' : '') + (m.missing.length ? ' warn' : '') }, h('div', { class: 'sw' }), info);
    el.addEventListener('click', async () => {
      const want = !m.enabled;
      const r = await run(() => api.setMod(S.world, m.name, want));
      if (!r) return;
      if (r.changed.length) toast(`${want ? 'Also switched on' : 'Also switched off'}: ${r.changed.join(', ')}`);
      if (r.missing.length) toast('Missing mods: ' + r.missing.map((x) => `${x.dep} (needed by ${x.mod})`).join(', '), true);
      reload();
    });
    return el;
  };
  const draw = () => {
    body.replaceChildren();
    const shown = mods.filter((x) => x.name.toLowerCase().includes(filter) || (x.description || '').toLowerCase().includes(filter));
    for (const c of data.categories) {
      const all = mods.filter((m) => m.category === c);
      const list = shown.filter((m) => m.category === c);
      if (!all.length && data.builtin.includes(c)) continue; // empty built-in groups stay hidden
      if (filter && !list.length) continue;
      const own = !data.builtin.includes(c);
      const on = all.filter((m) => m.enabled).length;
      const grid = h('div', { class: 'grid' }, list.map(modRow));
      body.append(h('div', { class: 'cat' },
        h('div', { class: 'row cathead' }, h('h3', {}, c), h('span', { class: 'hint' }, `${on} of ${all.length} on`), h('span', { class: 'spacer' }),
          own ? h('button', { class: 'btn small', onclick: () => renameCatDialog(c, reload) }, 'Rename') : null,
          own ? h('button', { class: 'btn small', onclick: async () => { await run(() => api.catRemove(c)); reload(); } }, 'Delete') : null,
          h('button', { class: 'btn small', disabled: !all.length, onclick: setAll(false, c) }, 'Disable all'),
          h('button', { class: 'btn small primary', disabled: !all.length, onclick: setAll(true, c) }, 'Enable all')),
        all.length ? grid : h('div', { class: 'hint', style: 'margin:4px 0 10px' }, 'Empty. Use the menu on any mod to move it here.')));
    }
    count.textContent = `${mods.filter((x) => x.enabled).length} of ${mods.length} enabled`;
  };
  draw();
  view.replaceChildren(
    h('h2', {}, 'Mods in this world'),
    h('p', { class: 'sub' }, 'The list shows what is switched on for the selected world (new worlds start with nothing on). Group mods into categories, e.g. "Survival", and switch a whole category on with one button. Changes are saved straight away.'),
    feats.length ? h('p', { class: 'sub' }, 'This is for extra mods you add. The parts of the game itself (Wave Matrix, Red Alert, ...) are switched on and off in World settings on the Play tab.') : '',
    h('div', { class: 'row' }, worldSelect(renderMods), h('input', { type: 'text', placeholder: 'Search mods...', oninput: (e) => { filter = e.target.value.toLowerCase(); draw(); } }),
      h('span', { class: 'spacer' }), count),
    h('div', { class: 'row', style: 'margin-bottom:6px' },
      h('button', { class: 'btn small', onclick: () => newCatDialog(reload) }, '+ New category'),
      h('button', { class: 'btn small', onclick: () => run(() => api.openModsFolder()) }, 'Open mods folder'),
      h('span', { class: 'spacer' })),
    mods.length ? body : h('div', { class: 'empty', style: 'margin-top:14px' }, 'No mods installed yet. The mods of Destination are part of the game itself. Open the mods folder to add your own, or find some in Get more.'));
}

function newCatDialog(after) {
  const name = h('input', { type: 'text', placeholder: 'Survival', maxlength: '40' });
  const m = modal('New category', h('div', { class: 'field' }, h('label', {}, 'Name'), name),
    (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'),
      h('button', { class: 'btn primary', onclick: async () => { const r = await run(() => api.catAdd(name.value)); if (r) { close(); after(); } } }, 'Create')]);
  name.focus();
  name.addEventListener('keydown', (e) => { if (e.key === 'Enter') m.card.querySelector('.btn.primary').click(); });
}
function renameCatDialog(old, after) {
  const name = h('input', { type: 'text', value: old, maxlength: '40' });
  const m = modal('Rename category', h('div', { class: 'field' }, h('label', {}, 'Name'), name),
    (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'),
      h('button', { class: 'btn primary', onclick: async () => { const r = await run(() => api.catRename(old, name.value)); if (r !== undefined) { close(); after(); } } }, 'Rename')]);
  name.focus();
  name.addEventListener('keydown', (e) => { if (e.key === 'Enter') m.card.querySelector('.btn.primary').click(); });
}

// ---- Updates (our repo) -----------------------------------------------------------------------

const STATE_TEXT = { new: 'not installed', current: 'up to date', update: 'update available', modified: 'modified locally' };
const ago = (iso) => (iso ? new Date(iso).toLocaleString() : 'never');

function overwriteDialog(i, go) {
  modal(`Overwrite ${i.name}?`, h('p', { class: 'sub' }, `${i.name} was changed on this computer (${i.why}). Overwriting replaces your copy with the one that came with the launcher. This cannot be undone.`),
    (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn danger', onclick: () => { close(); go(); } }, 'Overwrite')]);
}

// Removal of something the launcher installed; lists installed mods that need it.
async function removeDialog(key, name, modified, after) {
  const deps = key.startsWith('mods/') ? (await run(() => api.dependents(name))) || [] : [];
  modal(`Remove ${name}?`, h('div', {},
    h('p', { class: 'sub' }, `This deletes the ${name} folder from Luanti. Worlds that use it will no longer find it.`),
    modified ? h('p', { class: 'sub', style: 'color:var(--red)' }, 'It was changed on this computer since it was installed; those changes are lost.') : null,
    deps.length ? h('p', { class: 'sub', style: 'color:var(--red)' }, 'Installed mods that need it: ' + deps.join(', ')) : null),
  (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'),
    h('button', { class: 'btn danger', onclick: async () => { close(); const r = await run(() => api.uninstall(key, modified), `Removed ${name}`); if (r !== undefined) after(); } }, 'Remove')]);
}

// ---- ContentDB --------------------------------------------------------------------------------

const CDB = { q: '', type: 'mod', results: null, installed: [], checks: {}, missing: null };
const TYPE_DIR = { mod: 'mods', game: 'games', txp: 'textures' };
const TYPE_LABEL = { mod: 'Mods', game: 'Games', txp: 'Texture packs' };

async function renderContentDB() {
  const st = S.st;
  CDB.installed = st.install ? (await run(() => api.cdbInstalled())) || [] : [];
  const key = (p) => `${p.type}/${p.name}`;
  const withLauncher = new Set(((await api.texturePacks().catch(() => [])) || []).filter((p) => p.bundled).map((p) => p.name));
  const have = new Map(CDB.installed.map((p) => [key(p), p]));
  const doInstall = async (p, force) => {
    const r = await run(() => api.cdbInstall({ author: p.author, name: p.name, type: p.type }, force), (x) => `Installed ${x.name} ${x.version}. ` + ({ mod: 'Switch it on in the Mods tab.', game: 'Pick it in the Game box at the top.', txp: 'Choose it in a world\'s World settings (Play tab).' })[p.type]);
    if (r) { delete CDB.checks[key(p)]; CDB.missing = r.missing.length ? { name: r.name, deps: r.missing } : null; renderContentDB(); }
  };
  const results = h('div', { class: 'grid wide' });
  for (const p of CDB.results || []) {
    const mine = have.get(key(p));
    results.append(h('div', { class: 'mod pkg' }, p.thumb ? h('img', { class: 'thumb', src: p.thumb, alt: '' }) : h('div', { class: 'thumb none' }),
      h('div', { class: 'mi' }, h('div', { class: 'mn' }, p.title), h('div', { class: 'by' }, `${p.author}/${p.name}`), p.description ? h('div', { class: 'md' }, p.description) : null),
      mine ? h('span', { class: 'tag data' }, 'installed') : p.type === 'txp' && withLauncher.has(p.name) ? h('span', { class: 'tag data' }, 'comes with the launcher') : h('button', { class: 'btn small primary', disabled: !st.install, onclick: () => doInstall(p, false) }, 'Install')));
  }
  const inst = h('div', { class: 'grid wide' });
  for (const p of CDB.installed) {
    const c = CDB.checks[key(p)];
    inst.append(h('div', { class: 'mod' }, h('div', { class: 'mi' }, h('div', { class: 'mn' }, p.name), h('div', { class: 'by' }, `${p.author} · ${p.version}`),
      h('div', { class: 'tags' }, p.modified ? h('span', { class: 'tag bad' }, 'modified locally') : null,
        c ? (c.error ? h('span', { class: 'tag bad' }, c.error) : h('span', { class: 'tag ' + (c.update ? '' : 'data') }, c.update ? `update: ${c.latest}` : 'up to date')) : null)),
      c && c.update ? (p.modified ? h('button', { class: 'btn small danger', onclick: () => overwriteDialog({ name: p.name, why: 'changed on disk since the launcher installed it' }, () => doInstall(p, true)) }, 'Overwrite...')
        : h('button', { class: 'btn small primary', onclick: () => doInstall(p, false) }, 'Update')) : null,
      h('button', { class: 'btn small', onclick: () => removeDialog(`${TYPE_DIR[p.type]}/${p.name}`, p.name, p.modified, renderContentDB) }, 'Remove')));
  }
  const q = h('input', { type: 'text', placeholder: 'Search ContentDB...', value: CDB.q, oninput: (e) => { CDB.q = e.target.value; } });
  const doSearch = async () => { toast('Searching...'); const r = await run(() => api.cdbSearch(CDB.q, CDB.type)); if (r) { CDB.results = r; renderContentDB(); } };
  q.addEventListener('keydown', (e) => { if (e.key === 'Enter') doSearch(); });
  const type = h('div', { class: 'seg' }, Object.entries(TYPE_LABEL).map(([v, t]) => h('button', { class: 'segbtn' + (v === CDB.type ? ' on' : ''), disabled: CDB.online === false, onclick: () => { CDB.type = v; CDB.results = null; doSearch(); } }, t)));
  const offline = CDB.online === false ? h('div', { class: 'card', style: 'margin-bottom:12px' }, h('div', { class: 'row' }, h('div', {}, h('b', {}, 'content.luanti.org cannot be reached'), h('div', { class: 'hint' }, 'Check the internet connection. What you installed earlier still works.')), h('span', { class: 'spacer' }),
    h('button', { class: 'btn', onclick: async () => { CDB.online = await api.cdbReachable().catch(() => false); renderContentDB(); } }, 'Try again'))) : null;
  view.replaceChildren(
    h('h2', {}, 'Get more'),
    h('p', { class: 'sub' }, 'Mods, games and texture packs from ContentDB (content.luanti.org). The launcher only goes online when you press one of the buttons here. A mod\'s needed mods are not installed automatically: after an install the launcher lists what is missing and lets you search for each one.'),
    offline || '', type,
    h('div', { class: 'row', style: 'margin-top:10px' }, q, h('button', { class: 'btn primary', disabled: !st.install || CDB.online === false, onclick: doSearch }, 'Search')),
    CDB.missing ? h('div', { class: 'card', style: 'margin-top:12px' }, h('div', { class: 'hint' }, `${CDB.missing.name} needs mods that are not installed. Search for each one:`),
      h('div', { class: 'row', style: 'margin-top:8px' }, CDB.missing.deps.map((d) => h('button', { class: 'btn small', onclick: () => { CDB.q = d; CDB.type = 'mod'; doSearch(); } }, d)))) : '',
    CDB.results ? (CDB.results.length ? results : h('div', { class: 'empty' }, 'Nothing found.')) : h('span'),
    h('h3', { style: 'margin:22px 0 8px' }, 'Installed from ContentDB (all kinds)'),
    h('div', { class: 'row' }, h('button', { class: 'btn small', disabled: !CDB.installed.length, onclick: async () => {
      toast('Checking...'); const r = await run(() => api.cdbCheck(), 'Check finished');
      if (r) { CDB.checks = Object.fromEntries(r.map((x) => [key(x), x])); renderContentDB(); } } }, 'Check for updates')),
    CDB.installed.length ? inst : h('div', { class: 'empty', style: 'margin-top:10px' }, 'Nothing installed from ContentDB yet.'));
}

async function gamesSection() {
  const st = S.st;
  if (!st.install) return h('div', {});
  const uses = {};
  for (const w of st.worlds) uses[w.gameid] = (uses[w.gameid] || 0) + 1;
  const g = await run(() => api.gameStatus()) || { available: false, state: 'new' };   // Destination: the copy that came with the launcher vs the installed one
  const doInstall = async (force) => {
    const r = await run(() => api.gameInstall(force), (x) => (x.state === 'current' ? 'Already up to date' : 'Destination installed'));
    if (r) { await refresh(); renderSettings(); }
  };
  const currentTag = (id) => (id === st.game ? h('span', { class: 'tag data' }, 'current game') : null);
  const worldsTag = (id) => (uses[id] ? h('span', { class: 'tag' }, `${uses[id]} world${uses[id] === 1 ? '' : 's'}`) : null);
  const cards = [];
  const installed = Object.fromEntries(st.games.map((x) => [x.id, x]));
  if (g.available) {
    let btn = null;
    if (g.state === 'new') btn = h('button', { class: 'btn small primary', onclick: () => doInstall(false) }, 'Install');
    else if (g.state === 'update') btn = h('button', { class: 'btn small primary', onclick: () => doInstall(false) }, 'Update');
    else if (g.state === 'modified') btn = h('button', { class: 'btn small danger', onclick: () => overwriteDialog({ name: g.title, why: g.why }, () => doInstall(true)) }, 'Overwrite...');
    cards.push(h('div', { class: 'mod' },
      h('div', { class: 'mi' }, h('div', { class: 'mn' }, g.title), h('div', { class: 'by' }, g.description || 'destination'),
        h('div', { class: 'tags' }, h('span', { class: 'tag ' + (g.state === 'current' ? 'data' : g.state === 'modified' ? 'bad' : '') }, STATE_TEXT[g.state]),
          installed.destination ? h('span', { class: 'tag data' }, `${installed.destination.mods} mods built in`) : null, worldsTag('destination'), currentTag('destination'),
          g.why ? h('span', { class: 'tag bad' }, g.why) : null)),
      h('div', { class: 'btns' }, btn)));
  }
  for (const x of st.games) {
    if (x.id === 'destination' && g.available) continue;
    cards.push(h('div', { class: 'mod' }, h('div', { class: 'mi' }, h('div', { class: 'mn' }, x.title), h('div', { class: 'by' }, x.description || x.id),
      h('div', { class: 'tags' }, h('span', { class: 'tag data' }, `${x.mods} mods built in`), worldsTag(x.id), currentTag(x.id)))));
  }
  return h('div', { class: 'section' },
    h('h3', {}, 'Games'),
    h('p', { class: 'sub' }, 'A game is the set of mods a world is built on. Destination, the project\'s own game, comes with the launcher and is updated here when a newer release sits beside it. A copy you changed yourself is never overwritten without asking. Pick the game to play in the Game box at the top.'),
    cards.length ? h('div', { class: 'list' }, cards) : h('div', { class: 'empty' }, 'No games installed yet.'),
    h('div', { class: 'row', style: 'margin-top:12px' },
      h('button', { class: 'btn small', onclick: () => run(() => api.openGamesFolder()) }, 'Open games folder'),
      h('button', { class: 'btn small', onclick: () => { CDB.type = 'game'; CDB.results = null; document.querySelector('[data-tab="contentdb"]').click(); } }, 'Find more games')));
}

const fmtMB = (b) => (b / 1e6 >= 10 ? Math.round(b / 1e6) : (b / 1e6).toFixed(1)) + ' MB';

// Import music from the player's own Minecraft into the Wave Matrix folder (copies from their computer; nothing is shipped).
async function mcImportDialog() {
  const found = await run(() => api.mcFind()) || [];
  const body = h('div', {});
  const pathBox = h('input', { type: 'text', placeholder: 'Minecraft or launcher assets folder' });
  const listBox = h('div', {});
  let current = null;
  const checks = {};
  const show = async (dir) => {
    listBox.replaceChildren();
    const r = await run(() => api.mcPlan(dir));
    if (!r) { current = null; return; }
    current = r.assets; pathBox.value = r.assets;
    for (const g of r.groups) {
      const cb = h('input', { type: 'checkbox' }); cb.checked = g.on; checks[g.id] = cb;
      listBox.append(h('label', { class: 'feat' }, cb, h('span', {}, h('b', {}, g.label), h('div', { class: 'md' }, `${g.count} tracks, ${fmtMB(g.bytes)}`))));
    }
  };
  body.append(
    h('p', { class: 'sub' }, 'Copies the music from a Minecraft you own, from this computer, into your Wave Matrix folder (shared by all worlds). Nothing is uploaded or shared, and it is only for your own use.'),
    found.length ? h('div', { class: 'field' }, h('label', {}, 'Found on this computer'), h('select', { onchange: (e) => e.target.value && show(e.target.value) },
      h('option', { value: '' }, 'Choose...'), found.map((d) => h('option', { value: d }, d)))) : h('p', { class: 'hint' }, 'No Minecraft found automatically. Pick its folder below.'),
    h('div', { class: 'field' }, h('label', {}, 'Folder'), h('div', { class: 'row' }, pathBox,
      h('button', { class: 'btn small', onclick: async () => { const p = await run(() => api.pickFolder('Minecraft folder')); if (p) show(p); } }, 'Browse...'))),
    listBox);
  modal('Import music from Minecraft', body, (close) => [
    h('button', { class: 'btn', onclick: close }, 'Cancel'),
    h('button', { class: 'btn primary', onclick: async () => {
      if (!current) { toast('Choose your Minecraft folder first.', true); return; }
      const ids = Object.entries(checks).filter(([, cb]) => cb.checked).map(([id]) => id);
      if (!ids.length) { toast('Tick at least one group.', true); return; }
      const r = await run(() => api.mcImport(current, ids), (x) => `${x.copied} tracks copied${x.skipped ? `, ${x.skipped} already there` : ''}${x.bad ? `, ${x.bad} unreadable` : ''}`);
      if (r) { close(); renderSettings(); }
    } }, 'Import')]);
}

async function foldersSection() {
  const st = S.st;
  if (!st.install) return h('div', {});
  const cards = [];
  for (const f of st.folders) {
    if (f.scope === 'world' && !S.world) continue; // folders that belong to a world: nothing to show before the first one exists // skins and capes belong to a world: nothing to show before the first one exists
    const files = await run(() => api.folder(S.world, f.id)) || [];
    const chips = h('div', { class: 'files' }, files.length ? files.map((n) => h('div', { class: 'chip' }, n,
      h('button', { title: 'Remove', onclick: async () => { await run(() => api.removeFile(S.world, f.id, n)); renderSettings(); } }, '×'))) : h('span', { class: 'hint' }, 'Empty'));
    const add = async (paths) => {
      if (!paths.length) return;
      await run(() => api.addFiles(S.world, f.id, paths), (r) => `${r.copied} file(s) added${r.skipped ? `, ${r.skipped} skipped (wrong type${f.id === 'music' ? '; Wave Matrix plays .ogg only, convert MP3s first' : ''})` : ''}${r.rebuilt && r.rebuilt.skipped.length ? '. Not usable: ' + r.rebuilt.skipped.slice(0, 2).join('; ') : ''}`);
      renderSettings();
    };
    const drop = h('div', { class: 'drop' }, `Drop ${f.hint} here`);
    drop.addEventListener('dragover', (e) => { e.preventDefault(); drop.classList.add('over'); });
    drop.addEventListener('dragleave', () => drop.classList.remove('over'));
    drop.addEventListener('drop', (e) => { e.preventDefault(); drop.classList.remove('over'); add([...e.dataTransfer.files].map((x) => api.pathOf(x))); });
    cards.push(h('div', { class: 'card' },
      h('div', { class: 'row' }, h('div', {}, h('h3', {}, f.label), h('div', { class: 'hint' }, `${files.length} file(s) · ${f.hint}`)), h('span', { class: 'spacer' }),
        f.id === 'music' ? h('button', { class: 'btn small', onclick: mcImportDialog }, 'Import from Minecraft...') : null,
        h('button', { class: 'btn small', onclick: () => run(() => api.openFolder(S.world, f.id)) }, 'Open folder'),
        h('button', { class: 'btn small', onclick: async () => add(await run(() => api.pickFiles(f.id)) || []) }, 'Add files...')),
      drop, chips));
  }
  return h('div', { class: 'section' }, h('h3', {}, 'Skins, capes and music'),
    h('p', { class: 'sub' }, 'Skins and capes (pick them in the game with /skindependence) and the music for Wave Matrix: shared by all worlds. Drag files in, or use Add files.'),
    S.world ? worldSelect(renderSettings) : null, h('div', { style: 'height:10px' }), ...cards);
}

async function renderSettings() {
  const st = S.st;
  const inst = st.install;
  const top = view.scrollTop;
  const games = await gamesSection(), folders = await foldersSection();
  view.replaceChildren(h('h2', {}, 'Settings'),
    h('div', { class: 'section' }, h('h3', {}, 'Luanti'),
      h('p', { class: 'sub' }, inst ? 'Luanti runs from its own folder next to the launcher. Worlds, games, mods, texture packs and music live there too.' : 'Luanti was not found: the "luanti" folder must be next to the launcher.'),
      inst ? h('div', { class: 'paths' }, inst.dataDir) : null,
      h('div', { class: 'row', style: 'margin:10px 0 6px' }, h('button', { class: 'btn small', disabled: !inst, onclick: () => run(() => api.openModsFolder()) }, 'Open mods folder')),
      h('span', { class: 'hint' }, 'The launcher keeps its own files in ', h('span', { class: 'paths' }, st.configDir), ' (next to the launcher; nothing is written anywhere else).')),
    games, folders);
  view.scrollTop = top;
}

async function renderWiki() {
  const w = await api.wikiStatus();
  view.replaceChildren(h('h2', {}, 'Wiki'),
    h('p', { class: 'sub' }, 'Every mod, item, setting and command with pictures. It opens in its own window and works without internet.'),
    h('div', { class: 'row', style: 'margin-bottom:14px' }, h('button', { class: 'btn', disabled: !w.dir, onclick: () => run(() => api.wikiOpen()) }, 'Open wiki')),
    w.dir ? h('span', { class: 'hint' }, 'Showing ', h('span', { class: 'paths' }, w.dir), '. Pressing the button again reloads it.') : h('span', { class: 'hint' }, 'The "wiki" folder was not found next to the launcher.'));
}

// A Hardcore world whose player chose "Delete world" is removed by the launcher once Luanti has closed it (also after the launcher was closed meanwhile).
async function purgeDead() {
  let gone;
  try { gone = await api.purgeDead(); } catch { return; }
  if (!gone || !gone.length) return;
  toast(`Hardcore world${gone.length > 1 ? 's' : ''} deleted: ${gone.join(', ')}`);
  if (S.world && !curWorlds().some((w) => w.path === S.world)) S.world = null;
  await refresh();
  if (S.tab === 'play') await renderPlay();
}
const RENDER = { wiki: renderWiki, play: renderPlay, mods: renderMods, contentdb: renderContentDB, settings: renderSettings };
async function show(tab) {
  S.tab = tab;
  for (const b of document.querySelectorAll('.tab')) b.classList.toggle('active', b.dataset.tab === tab);
  await refresh();
  await RENDER[tab]();
}
$('#tabs').addEventListener('click', (e) => { const b = e.target.closest('.tab'); if (b) show(b.dataset.tab); });
// First start: the game that comes with the launcher is installed by itself (a fresh engine has no game, so there would be nothing to choose).
(async () => {
  try {
    const st = await api.state();
    if (st.install && !st.games.length) {
      const gs = await api.gameStatus();
      if (gs && gs.available) await run(() => api.gameInstall(false), 'Destination installed');
    }
  } catch { /* the Games tab still offers the install button */ }
  await purgeDead();
  show('play');
  setInterval(purgeDead, 5000);
})();
// "Hello, are you there?": one tiny request at start, so the Get more tab can say plainly when it is offline.
api.cdbReachable().then((ok) => { CDB.online = !!ok; }).catch(() => { CDB.online = false; });
