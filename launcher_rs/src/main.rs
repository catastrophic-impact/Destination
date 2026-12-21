mod archive; mod categories; mod config; mod contentdb; mod filter; mod folders; mod game; mod install; mod mcimport; mod mods; mod net; mod paths; mod records; mod wikiserve; mod skin; mod worldmt; mod worlds;

use slint::{Image, Model, ModelRc, Rgba8Pixel, SharedPixelBuffer, SharedString, VecModel};
use std::cell::RefCell;
use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::rc::Rc;
use std::time::Instant;

slint::include_modules!();

enum MRow { Head(String), Mod { name: String, enabled: bool } }

#[derive(Default)]
struct Ctx {
    base: PathBuf, data: PathBuf, inst: Option<install::Install>,
    games: Vec<worlds::Game>, game: String, other: bool,
    all_worlds: Vec<worlds::World>, worlds: Vec<worlds::World>, packs: Vec<worlds::Pack>,
    mrows: Vec<MRow>, mcats: Vec<String>, mmods: Vec<(String, String)>,
    online: bool, results: Vec<contentdb::Item>, installed: Vec<contentdb::Inst>, checks: HashMap<String, Result<(String, bool), String>>, missing: Vec<String>, gen: u64,
    feat_list: Vec<worlds::Feature>, feat_vals: Vec<bool>, ws_world: usize,
    confirm: Option<Box<dyn FnOnce(&App)>>, prompt: Option<Box<dyn FnOnce(&App, String)>>,
    game_action: Option<(game::State, String)>,
    mc_found: Vec<PathBuf>, mc_assets: Option<PathBuf>, mc_ids: Vec<(String, bool)>,
}

static GEN: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);
thread_local! { static CTX: RefCell<Option<Rc<RefCell<Ctx>>>> = RefCell::new(None); }
fn cx() -> Rc<RefCell<Ctx>> { CTX.with(|c| c.borrow().clone().expect("context")) }

fn say(ui: &App, m: impl Into<SharedString>) { ui.set_status(m.into()); }
fn vm<T: Clone + 'static>(v: Vec<T>) -> ModelRc<T> { Rc::new(VecModel::from(v)).into() }
fn strs(v: Vec<String>) -> ModelRc<SharedString> { vm(v.into_iter().map(SharedString::from).collect()) }
fn cap(s: &str) -> String { let mut c = s.chars(); c.next().map(|f| f.to_uppercase().collect::<String>() + c.as_str()).unwrap_or_default() }
fn ago(t: u64) -> String {
    if t == 0 { return "never played".into(); }
    let d = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs()).unwrap_or(0).saturating_sub(t);
    match d { 0..=59 => "just now".into(), 60..=3599 => format!("{} min ago", d / 60), 3600..=86399 => format!("{} h ago", d / 3600), _ => format!("{} days ago", d / 86400) }
}
fn open_path(p: &Path) { let _ = std::process::Command::new("xdg-open").arg(p).stdin(std::process::Stdio::null()).stdout(std::process::Stdio::null()).stderr(std::process::Stdio::null()).spawn(); }
fn open_url(u: &str) { let _ = std::process::Command::new("xdg-open").arg(u).stdin(std::process::Stdio::null()).stdout(std::process::Stdio::null()).stderr(std::process::Stdio::null()).spawn(); }
fn mb(b: u64) -> String { if b >= 10_000_000 { format!("{} MB", b / 1_000_000) } else { format!("{:.1} MB", b as f64 / 1e6) } }

macro_rules! hook {
    ($ui:expr, $setter:ident, |$u:ident $(, $a:ident)*| $body:block) => {{ let w = $ui.as_weak(); $ui.$setter(move |$($a),*| { let $u = w.upgrade().unwrap(); $body }); }};
}

// ---------------------------------------------------------------------------------------------------------------- refresh
fn refresh_all(ui: &App) { refresh_core(ui); refresh_mods(ui); if ui.get_tab() == 4 { refresh_settings(ui); } refresh_cdb(ui); refresh_banner(ui); }

fn refresh_core(ui: &App) {
    let c = cx(); let mut c = c.borrow_mut();
    let cfg = config::Config::load(&c.data);
    c.inst = install::detect(&c.base);
    let Some(inst) = c.inst.clone() else {
        ui.set_engine_info("Luanti was not found: the \"luanti\" folder must be next to the launcher.".into());
        c.games.clear(); c.worlds.clear(); ui.set_worlds(ModelRc::default()); ui.set_games(ModelRc::default());
        return;
    };
    game::migrate_legacy(&inst.data_dir);
    c.games = worlds::list_games(&inst.data_dir);
    c.game = worlds::current_game(&c.games, &cfg.get("game"));
    c.all_worlds = worlds::list_worlds(&inst.data_dir);
    let orphans = c.all_worlds.iter().any(|w| !c.games.iter().any(|g| g.id == w.gameid));
    if !orphans { c.other = false; }
    let mut titles: Vec<String> = c.games.iter().map(|g| g.title.clone()).collect();
    if orphans { titles.push("Other saves".into()); }
    ui.set_game_index(if c.other { c.games.len() as i32 } else { c.games.iter().position(|g| g.id == c.game).unwrap_or(0) as i32 });
    ui.set_games(strs(titles));
    ui.set_other_saves(c.other);
    ui.set_engine_info(format!("Luanti ready: {}", inst.data_dir.display()).into());
    c.packs = worlds::texture_packs(&c.base, &inst.data_dir);
    drop(c);
    refresh_worlds(ui);
}

fn refresh_worlds(ui: &App) {
    let c = cx(); let mut c = c.borrow_mut();
    let Some(inst) = c.inst.clone() else { return };
    let run = install::running(&inst);
    let (games, cur, other) = (c.games.clone(), c.game.clone(), c.other);
    c.all_worlds = worlds::list_worlds(&inst.data_dir);
    c.worlds = c.all_worlds.iter().filter(|w| if other { !games.iter().any(|g| g.id == w.gameid) } else { w.gameid == cur }).cloned().collect();
    let rows: Vec<WorldRow> = c.worlds.iter().map(|w| WorldRow {
        name: w.name.clone().into(), mode: cap(&w.mode).into(),
        pack: c.packs.iter().find(|p| p.name == w.texture_pack).map(|p| p.title.clone()).unwrap_or(w.texture_pack.clone()).into(),
        played: ago(w.played).into(), running: run.iter().any(|(_, r)| Path::new(r) == w.path) }).collect();
    ui.set_worlds(vm(rows));
    let mut names: Vec<String> = vec!["Default textures".into()];
    names.extend(c.packs.iter().map(|p| p.title.clone()));
    ui.set_packs(strs(names));
}

/// The game install/update banner: hashing the game folder takes a moment, so it runs in the background.
fn refresh_banner(ui: &App) {
    let c = cx(); let c = c.borrow();
    let Some(inst) = c.inst.clone() else { ui.set_banner_text("".into()); return };
    let (base, data, w) = (c.base.clone(), inst.data_dir, ui.as_weak());
    std::thread::spawn(move || {
        let st = game::status(&base, &data);
        let _ = w.upgrade_in_event_loop(move |ui| {
            let (t, b) = match (st.available, &st.state) {
                (true, game::State::New) => (format!("{} is not installed yet. It is the game your worlds are built on.", st.title), "Install"),
                (true, game::State::Update) => (format!("A newer {} came with the launcher.", st.title), "Update"),
                _ => (String::new(), ""),
            };
            ui.set_banner_text(t.into()); ui.set_banner_button(b.into());
        });
    });
}

fn refresh_mods(ui: &App) {
    let c = cx(); let mut c = c.borrow_mut();
    let Some(inst) = c.inst.clone() else { return };
    let names: Vec<String> = if c.other { vec![] } else { c.worlds.iter().map(|w| w.name.clone()).collect() };
    ui.set_mods_worlds(strs(names.clone()));
    if names.is_empty() { ui.set_mod_rows(ModelRc::default()); return; }
    let wi = (ui.get_mods_world().max(0) as usize).min(names.len() - 1);
    ui.set_mods_world(wi as i32);
    let data = inst.data_dir.clone();
    let Ok(mt) = worldmt::WorldMt::read(&c.worlds[wi].path) else { return };
    let game_mods = worlds::game_mod_names(&data, &mt.get("gameid").unwrap_or_default());
    let infos: Vec<mods::ModInfo> = mods::list_mods_info(&data).into_iter().filter(|m| !game_mods.contains(&m.name) && m.name != "wm_music").collect();
    let installed_names: std::collections::HashSet<&str> = infos.iter().map(|m| m.name.as_str()).collect();
    let cats = categories::all(&data);
    let cc = categories::load(&data);
    let filter = ui.get_mods_filter().to_lowercase();
    c.mmods = infos.iter().map(|m| (m.name.clone(), categories::of(&cc, &m.name))).collect();
    let (mut rows, mut mrows) = (vec![], vec![]);
    for (ci, cat) in cats.iter().enumerate() {
        let all: Vec<&mods::ModInfo> = infos.iter().filter(|m| &categories::of(&cc, &m.name) == cat).collect();
        let shown: Vec<&&mods::ModInfo> = all.iter().filter(|m| m.name.to_lowercase().contains(&filter) || m.description.to_lowercase().contains(&filter)).collect();
        let own = cat != categories::OTHER;
        if all.is_empty() && !own { continue; }
        if !filter.is_empty() && shown.is_empty() { continue; }
        let on = all.iter().filter(|m| mt.mod_enabled(&m.name)).count();
        rows.push(ModRow { header: true, name: cat.as_str().into(), desc: "".into(), tags: "".into(), bad: false, enabled: false, cat: ci as i32, own, hint: format!("{on} of {} on", all.len()).into() });
        mrows.push(MRow::Head(cat.clone()));
        for m in shown {
            let mut tags = vec![];
            if !m.depends.is_empty() { tags.push(format!("needs {}", m.depends.join(", "))); }
            let missing: Vec<&String> = m.depends.iter().filter(|d| !installed_names.contains(d.as_str()) && !game_mods.contains(*d)).collect();
            if !missing.is_empty() { tags.push(format!("missing: {}", missing.iter().map(|s| s.as_str()).collect::<Vec<_>>().join(", "))); }
            let enabled = mt.mod_enabled(&m.name);
            rows.push(ModRow { header: false, name: m.name.as_str().into(), desc: m.description.as_str().into(), tags: tags.join("  -  ").into(), bad: !missing.is_empty(), enabled, cat: ci as i32, own, hint: "".into() });
            mrows.push(MRow::Mod { name: m.name.clone(), enabled });
        }
    }
    ui.set_mods_count(format!("{} of {} enabled", infos.iter().filter(|m| mt.mod_enabled(&m.name)).count(), infos.len()).into());
    ui.set_cat_names(strs(cats.clone()));
    ui.set_mod_rows(vm(rows));
    c.mrows = mrows; c.mcats = cats;
}

fn refresh_settings(ui: &App) {
    let c = cx(); let mut c = c.borrow_mut();
    ui.set_launcher_path(c.data.display().to_string().into());
    let Some(inst) = c.inst.clone() else { ui.set_luanti_path("Luanti was not found: the \"luanti\" folder must be next to the launcher.".into()); return };
    ui.set_luanti_path(inst.data_dir.display().to_string().into());
    let counts: HashMap<String, usize> = c.all_worlds.iter().fold(HashMap::new(), |mut m, w| { *m.entry(w.gameid.clone()).or_default() += 1; m });
    let uses = |id: &str| { let n = counts.get(id).copied().unwrap_or(0); if n == 0 { String::new() } else { format!("{n} world{}", if n == 1 { "" } else { "s" }) } };
    let cur_game = c.game.clone();
    let st = game::status(&c.base, &inst.data_dir);
    let mut rows = vec![];
    let tag = |parts: Vec<String>| parts.into_iter().filter(|p| !p.is_empty()).collect::<Vec<_>>().join("  -  ");
    c.game_action = None;
    if st.available {
        let (state_t, btn, danger) = match st.state { game::State::New => ("not installed", "Install", false), game::State::Current => ("up to date", "", false), game::State::Update => ("update available", "Update", false), game::State::Modified => ("modified locally", "Overwrite...", true) };
        let mods_n = worlds::game_mod_names(&inst.data_dir, game::ID).len();
        rows.push(GameRow { title: st.title.clone().into(), desc: st.description.clone().into(), button: btn.into(), danger,
            tags: tag(vec![state_t.into(), if mods_n > 0 { format!("{mods_n} mods built in") } else { String::new() }, uses(game::ID), if cur_game == game::ID { "current game".into() } else { String::new() }, st.why.clone()]).into() });
        c.game_action = Some((st.state.clone(), st.title.clone()));
    }
    for g in c.games.clone() {
        if g.id == game::ID && st.available { continue; }
        rows.push(GameRow { title: g.title.as_str().into(), desc: g.id.as_str().into(), button: "".into(), danger: false,
            tags: tag(vec![format!("{} mods built in", worlds::game_mod_names(&inst.data_dir, &g.id).len()), uses(&g.id), if cur_game == g.id { "current game".into() } else { String::new() }]).into() });
    }
    ui.set_game_rows(vm(rows));
    ui.set_music_files(strs(folders::list(&inst.data_dir, &folders::FOLDERS[0])));
    ui.set_skin_files(strs(folders::list(&inst.data_dir, &folders::FOLDERS[1])));
    ui.set_cape_files(strs(folders::list(&inst.data_dir, &folders::FOLDERS[2])));
    let wiki = wiki_dir(&c.base);
    ui.set_wiki_info(match wiki { Some(d) => format!("Showing {}", d.display()), None => "The \"wiki\" folder was not found next to the launcher.".into() }.into());
}

fn wiki_dir(base: &Path) -> Option<PathBuf> { [base.join("wiki"), base.join("../wiki")].into_iter().find(|d| d.join("index.html").exists()) }

fn card_state(c: &Ctx, it: &contentdb::Item) -> i32 {
    if c.installed.iter().any(|p| p.name == it.name && p.kind == it.kind) { 1 }
    else if it.kind == "txp" && worlds::texture_packs(&c.base, &PathBuf::new()).iter().any(|p| p.name == it.name) { 2 } else { 0 }
}
fn refresh_cdb(ui: &App) {
    let c = cx(); let mut c = c.borrow_mut();
    let Some(inst) = c.inst.clone() else { return };
    c.installed = contentdb::installed(&inst.data_dir);
    let rows: Vec<InstRow> = c.installed.iter().map(|p| {
        let chk = c.checks.get(&format!("{}/{}", p.kind, p.name));
        let mut tags = vec![];
        if p.modified { tags.push("modified locally".to_string()); }
        let mut update = false;
        match chk { Some(Ok((l, u))) => { tags.push(if *u { format!("update: {l}") } else { "up to date".into() }); update = *u; } Some(Err(e)) => tags.push(e.clone()), None => {} }
        InstRow { name: p.name.as_str().into(), by: format!("{} - {}", p.author, p.version).into(), tags: tags.join(", ").into(), update }
    }).collect();
    ui.set_inst_rows(vm(rows));
    let cards = ui.get_cards();
    if let Some(m) = cards.as_any().downcast_ref::<VecModel<Card>>() {
        for (i, it) in c.results.iter().enumerate() { if let Some(mut r) = m.row_data(i) { r.state = card_state(&c, it); m.set_row_data(i, r); } }
    }
}

// ---------------------------------------------------------------------------------------------------------------- dialogs
fn confirm(ui: &App, title: &str, text: &str, ok: &str, danger: bool, f: impl FnOnce(&App) + 'static) {
    ui.set_dialog_title(title.into()); ui.set_confirm_text(text.into()); ui.set_confirm_ok(ok.into()); ui.set_confirm_danger(danger);
    cx().borrow_mut().confirm = Some(Box::new(f)); ui.set_dialog(3);
}
fn prompt(ui: &App, title: &str, initial: &str, f: impl FnOnce(&App, String) + 'static) {
    ui.set_dialog_title(title.into()); ui.set_prompt_value(initial.into());
    cx().borrow_mut().prompt = Some(Box::new(f)); ui.set_dialog(4);
}
fn feat_rows(c: &Ctx) -> Vec<FeatRow> { c.feat_list.iter().zip(&c.feat_vals).map(|(f, on)| FeatRow { name: f.name.as_str().into(), desc: f.desc.as_str().into(), on: *on, locked: f.locked }).collect() }

fn pack_index(c: &Ctx, name: &str) -> i32 { c.packs.iter().position(|p| p.name == name).map(|i| i as i32 + 1).unwrap_or(0) }

// ---------------------------------------------------------------------------------------------------------------- ContentDB
fn do_search(ui: &App) {
    let (kind, q) = (["mod", "game", "txp"][ui.get_cdb_type().clamp(0, 2) as usize], ui.get_cdb_query().to_string());
    let gen = { let c = cx(); let mut c = c.borrow_mut(); c.gen += 1; c.missing.clear(); GEN.store(c.gen, std::sync::atomic::Ordering::SeqCst); c.gen };
    ui.set_missing_deps(ModelRc::default());
    ui.set_cdb_status("Searching...".into());
    let w = ui.as_weak();
    std::thread::spawn(move || {
        let r = contentdb::search(&q, kind);
        let items = match r { Ok(i) => i, Err(e) => { let _ = w.upgrade_in_event_loop(move |ui| ui.set_cdb_status(format!("Search failed: {e}").into())); return; } };
        let list = items.clone();
        let _ = w.upgrade_in_event_loop(move |ui| {
            let c = cx(); let mut c = c.borrow_mut();
            if c.gen != gen { return; }
            let cards: Vec<Card> = items.iter().map(|it| Card { title: it.title.as_str().into(), by: format!("{}/{}", it.author, it.name).into(), desc: it.description.as_str().into(), thumb: Image::default(), has_thumb: false, state: card_state(&c, it) }).collect();
            ui.set_cdb_status(if cards.is_empty() { "Nothing found.".to_string() } else { format!("{} packages", cards.len()) }.into());
            ui.set_cards(vm(cards));
            c.results = items;
        });
        // pictures: a few at a time (ContentDB answers "too many requests" when 40 are asked for at once); a newer search stops this one
        let want: Vec<(usize, String)> = list.into_iter().enumerate().filter(|(_, it)| !it.thumb_url.is_empty()).map(|(i, it)| (i, it.thumb_url)).collect();
        let w2 = w.clone();
        contentdb::fetch_thumbs(want, std::sync::Arc::new(move || GEN.load(std::sync::atomic::Ordering::SeqCst) == gen), std::sync::Arc::new(move |i, pw, ph, raw| {
            let px = SharedPixelBuffer::<Rgba8Pixel>::clone_from_slice(&raw, pw, ph);
            let _ = w2.upgrade_in_event_loop(move |ui| {
                if cx().borrow().gen != gen { return; }
                let cards = ui.get_cards();
                if let Some(m) = cards.as_any().downcast_ref::<VecModel<Card>>() { if let Some(mut r) = m.row_data(i) { r.thumb = Image::from_rgba8(px); r.has_thumb = true; m.set_row_data(i, r); } }
            });
        }));
    });
}

fn do_install(ui: &App, author: String, name: String, kind: String, force: bool) {
    let Some(data) = cx().borrow().inst.as_ref().map(|i| i.data_dir.clone()) else { return say(ui, "No Luanti install found.") };
    say(ui, format!("Installing {name}..."));
    let w = ui.as_weak();
    std::thread::spawn(move || {
        let r = contentdb::install(&data, &author, &name, &kind, force);
        let _ = w.upgrade_in_event_loop(move |ui| {
            match r {
                Ok(i) => {
                    let hint = match kind.as_str() { "mod" => "Switch it on in the Mods tab.", "game" => "Pick it in the game box at the top.", _ => "Choose it in a world's Settings (Play tab)." };
                    say(&ui, format!("Installed {} {}. {hint}", i.name, i.version));
                    cx().borrow_mut().checks.remove(&format!("{kind}/{name}"));
                    ui.set_missing_text(if i.missing.is_empty() { String::new() } else { format!("{} needs mods that are not installed. Search for each one:", i.name) }.into());
                    ui.set_missing_deps(strs(i.missing.clone())); cx().borrow_mut().missing = i.missing;
                }
                Err(e) => say(&ui, e),
            }
            refresh_all(&ui);
        });
    });
}

fn pick_in_thread(ui: &App, dir: bool, multi: bool, then: impl FnOnce(&App, Vec<PathBuf>) + Send + 'static) {
    let w = ui.as_weak();
    std::thread::spawn(move || {
        let v: Vec<PathBuf> = if dir { rfd::FileDialog::new().pick_folder().into_iter().collect() } else if multi { rfd::FileDialog::new().pick_files().unwrap_or_default() } else { rfd::FileDialog::new().pick_file().into_iter().collect() };
        let _ = w.upgrade_in_event_loop(move |ui| { if v.is_empty() { say(&ui, "Nothing chosen (or the file dialog is not available on this system)."); } else { then(&ui, v); } });
    });
}

// ---------------------------------------------------------------------------------------------------------------- main
fn main() {
    let t0 = Instant::now();
    let base = paths::launcher_dir();
    let data = match paths::data_dir(&base) { Ok(d) => d, Err(m) => { eprintln!("{m}"); std::process::exit(1); } };
    let ui = App::new().unwrap();
    CTX.with(|c| *c.borrow_mut() = Some(Rc::new(RefCell::new(Ctx { base: base.clone(), data, online: true, ..Default::default() }))));

    // First start: the game that comes with the launcher installs itself (a fresh engine has no game, so there would be nothing to choose).
    if let Some(inst) = install::detect(&base) {
        if worlds::list_games(&inst.data_dir).is_empty() && game::status(&base, &inst.data_dir).available { let _ = game::install(&base, &inst.data_dir, false); }
        let gone = worlds::purge_dead_worlds(&inst.data_dir, &install::running(&inst));
        if !gone.is_empty() { say(&ui, format!("Deleted hardcore world: {}", gone.join(", "))); }
    }
    refresh_all(&ui);

    // Keep the Running flags current and remove Hardcore worlds that asked to be deleted.
    let timer = slint::Timer::default();
    { let w = ui.as_weak();
      timer.start(slint::TimerMode::Repeated, std::time::Duration::from_secs(3), move || {
        let Some(ui) = w.upgrade() else { return };
        let inst = cx().borrow().inst.clone();
        if let Some(inst) = inst { let g = worlds::purge_dead_worlds(&inst.data_dir, &install::running(&inst)); if !g.is_empty() { say(&ui, format!("Hardcore world deleted: {}", g.join(", "))); } }
        refresh_worlds(&ui);
      }); }

    // "Hello, are you there?": one tiny request at start, so Get more can say plainly when it is offline.
    { let w = ui.as_weak(); std::thread::spawn(move || { let ok = contentdb::reachable(); let _ = w.upgrade_in_event_loop(move |ui| { cx().borrow_mut().online = ok; ui.set_cdb_online(ok); }); }); }
    ui.set_cards(ModelRc::default());

    hook!(ui, on_tab_changed, |ui, t| { match t { 0 => refresh_worlds(&ui), 1 => refresh_mods(&ui), 2 => refresh_cdb(&ui), 4 => refresh_settings(&ui), _ => {} } });

    // ---- header + Play
    hook!(ui, on_game_changed, |ui, i| {
        { let c = cx(); let mut c = c.borrow_mut();
          if i as usize >= c.games.len() { c.other = true; }
          else { c.other = false; let id = c.games[i as usize].id.clone(); let mut cfg = config::Config::load(&c.data); cfg.set("game", &id); let _ = cfg.save(&c.data); } }
        refresh_core(&ui); refresh_mods(&ui); refresh_settings(&ui);
    });
    hook!(ui, on_banner_click, |ui| {
        let (base, data) = { let c = cx(); let c = c.borrow(); (c.base.clone(), c.inst.as_ref().map(|i| i.data_dir.clone())) };
        let Some(data) = data else { return };
        say(&ui, "Installing the game...");
        let w = ui.as_weak();
        std::thread::spawn(move || { let r = game::install(&base, &data, false); let _ = w.upgrade_in_event_loop(move |ui| { say(&ui, match r { Ok(_) => "Game installed".to_string(), Err(e) => e }); refresh_all(&ui); }); });
    });
    hook!(ui, on_play, |ui, i| {
        let c = cx(); let c = c.borrow();
        let (Some(inst), Some(wd)) = (&c.inst, c.worlds.get(i as usize)) else { return };
        say(&ui, match worlds::launch(&c.base, inst, Some(&wd.path)) { Ok(()) => format!("Started {}", wd.name), Err(e) => e });
    });
    hook!(ui, on_open_menu, |ui| {
        let c = cx(); let c = c.borrow();
        let Some(inst) = &c.inst else { return };
        say(&ui, match worlds::launch(&c.base, inst, None) { Ok(()) => "Started Luanti".to_string(), Err(e) => e });
    });
    hook!(ui, on_delete_world, |ui, i| {
        let Some(wd) = cx().borrow().worlds.get(i as usize).cloned() else { return };
        confirm(&ui, "Delete world", &format!("This permanently deletes the world \"{}\" and everything built in it. It cannot be undone.", wd.name), "Delete forever", true, move |ui| {
            let r = { let c = cx(); let c = c.borrow(); c.inst.as_ref().map(|i| worlds::delete_world(&i.data_dir, &wd.path)).unwrap_or(Err("No Luanti install found.".into())) };
            say(ui, match r { Ok(()) => format!("Deleted \"{}\"", wd.name), Err(e) => e });
            refresh_worlds(ui); refresh_mods(ui); refresh_settings(ui);
        });
    });
    hook!(ui, on_new_world_open, |ui| {
        let c = cx(); let mut c = c.borrow_mut();
        let Some(inst) = c.inst.clone() else { return };
        c.feat_list = worlds::features(&inst.data_dir, &c.game);
        c.feat_vals = c.feat_list.iter().map(|f| f.default).collect();
        let d = worlds::disabled_settings(&inst.data_dir, &c.game);
        ui.set_is_destination(c.game == game::ID);
        ui.set_creative_hidden(d.contains_key("creative_mode")); ui.set_damage_hidden(d.contains_key("enable_damage"));
        ui.set_new_creative(d.get("creative_mode").copied().unwrap_or(false)); ui.set_new_damage(d.get("enable_damage").copied().unwrap_or(true));
        ui.set_feats(vm(feat_rows(&c))); ui.set_dialog(1);
    });
    hook!(ui, on_feat_toggled, |_ui, i, on| { let c = cx(); let mut c = c.borrow_mut(); if let Some(v) = c.feat_vals.get_mut(i as usize) { *v = on; } });
    hook!(ui, on_create_world, |ui, name, mode, pack, flat| {
        let r = { let c = cx(); let c = c.borrow(); match &c.inst {
            Some(inst) => worlds::create_world(&inst.data_dir, &worlds::NewWorld {
                name: name.to_string(), gameid: c.game.clone(), mode: ["survival", "creative", "hardcore"][mode.clamp(0, 2) as usize].into(), flat,
                texture_pack: if pack > 0 { c.packs.get(pack as usize - 1).map(|p| p.name.clone()).unwrap_or_default() } else { String::new() },
                features: c.feat_list.iter().zip(&c.feat_vals).map(|(f, v)| (f.id.clone(), *v)).collect(),
                creative: ui.get_new_creative(), damage: ui.get_new_damage() }).map(|_| format!("Created \"{}\"", name.trim())),
            None => Err("No Luanti install found.".into()) } };
        match r { Ok(m) => { ui.set_dialog(0); say(&ui, m); } Err(e) => say(&ui, e) }
        refresh_worlds(&ui); refresh_mods(&ui); refresh_settings(&ui);
    });
    hook!(ui, on_world_settings, |ui, i| {
        let c = cx(); let mut c = c.borrow_mut();
        let (Some(inst), Some(wd)) = (c.inst.clone(), c.worlds.get(i as usize).cloned()) else { return };
        let Ok(mt) = worldmt::WorldMt::read(&wd.path) else { return };
        c.feat_list = worlds::features(&inst.data_dir, &wd.gameid);
        c.feat_vals = worlds::world_features(&c.feat_list, &mt).into_iter().map(|(_, on)| on).collect();
        c.ws_world = i as usize;
        ui.set_dialog_title(format!("World settings: {}", wd.name).into());
        ui.set_ws_pack(pack_index(&c, &wd.texture_pack));
        let d = worlds::disabled_settings(&inst.data_dir, &wd.gameid);
        ui.set_is_destination(wd.gameid == game::ID);
        ui.set_creative_hidden(d.contains_key("creative_mode")); ui.set_damage_hidden(d.contains_key("enable_damage"));
        ui.set_new_creative(mt.get("creative_mode").as_deref() == Some("true")); ui.set_new_damage(mt.get("enable_damage").as_deref() == Some("true"));
        ui.set_feats(vm(feat_rows(&c))); ui.set_dialog(2);
    });
    hook!(ui, on_ws_save, |ui, pack| {
        let r = { let c = cx(); let c = c.borrow();
            let (Some(inst), Some(wd)) = (c.inst.clone(), c.worlds.get(c.ws_world).cloned()) else { return };
            let want = if pack > 0 { c.packs.get(pack as usize - 1).map(|p| p.name.clone()).unwrap_or_default() } else { String::new() };
            let mut res = Ok(());
            if want != wd.texture_pack { res = worlds::set_world_pack(&c.base, &inst.data_dir, &wd.path, &want); }
            res.and_then(|_| { let mut mt = worldmt::WorldMt::read(&wd.path).map_err(|e| e.to_string())?;
                if wd.gameid != game::ID { // Luanti's own two checkboxes (launch copies them into minetest.conf, like the menu does)
                    let d = worlds::disabled_settings(&inst.data_dir, &wd.gameid);
                    if !d.contains_key("creative_mode") { mt.set("creative_mode", if ui.get_new_creative() { "true" } else { "false" }); }
                    if !d.contains_key("enable_damage") { mt.set("enable_damage", if ui.get_new_damage() { "true" } else { "false" }); }
                } worlds::apply_features(&c.feat_list, &mut mt, &c.feat_list.iter().zip(&c.feat_vals).map(|(f, v)| (f.id.clone(), *v)).collect::<Vec<_>>()) }) };
        match r { Ok(()) => { ui.set_dialog(0); say(&ui, "Saved"); } Err(e) => say(&ui, e) }
        refresh_worlds(&ui);
    });
    hook!(ui, on_confirm_accept, |ui| { let f = cx().borrow_mut().confirm.take(); if let Some(f) = f { f(&ui); } });
    hook!(ui, on_prompt_accept, |ui, v| { let f = cx().borrow_mut().prompt.take(); if let Some(f) = f { f(&ui, v.to_string()); } });

    // ---- Mods
    hook!(ui, on_mods_reload, |ui| { refresh_mods(&ui); });
    hook!(ui, on_mod_toggled, |ui, i| {
        let (data, wpath, name, want) = { let c = cx(); let c = c.borrow();
            let Some(MRow::Mod { name, enabled }) = c.mrows.get(i as usize) else { return };
            let wi = (ui.get_mods_world().max(0) as usize).min(c.worlds.len().saturating_sub(1));
            (c.inst.as_ref().map(|x| x.data_dir.clone()), c.worlds.get(wi).map(|w| w.path.clone()), name.clone(), !*enabled) };
        let (Some(data), Some(wpath)) = (data, wpath) else { return };
        let Ok(mut mt) = worldmt::WorldMt::read(&wpath) else { return };
        let (changed, missing) = mods::set_mod(&data, &mut mt, &name, want);
        let mut m = String::new();
        if !changed.is_empty() { m += &format!("{}: {}. ", if want { "Also switched on" } else { "Also switched off" }, changed.join(", ")); }
        if !missing.is_empty() { m += &format!("Missing mods: {}", missing.iter().map(|(a, d)| format!("{d} (needed by {a})")).collect::<Vec<_>>().join(", ")); }
        say(&ui, m); refresh_mods(&ui);
    });
    hook!(ui, on_cat_move, |ui, i, ci| {
        let r = { let c = cx(); let c = c.borrow();
            match (c.mrows.get(i as usize), c.mcats.get(ci as usize), &c.inst) { (Some(MRow::Mod { name, .. }), Some(cat), Some(inst)) => categories::assign(&inst.data_dir, name, cat), _ => return } };
        if let Err(e) = r { say(&ui, e); } refresh_mods(&ui);
    });
    hook!(ui, on_cat_all, |ui, i, on| {
        let (data, wpath, pick) = { let c = cx(); let c = c.borrow();
            let Some(MRow::Head(cat)) = c.mrows.get(i as usize) else { return };
            let wi = (ui.get_mods_world().max(0) as usize).min(c.worlds.len().saturating_sub(1));
            (c.inst.as_ref().map(|x| x.data_dir.clone()), c.worlds.get(wi).map(|w| w.path.clone()), c.mmods.iter().filter(|(_, mc)| mc == cat).map(|(n, _)| n.clone()).collect::<Vec<_>>()) };
        let (Some(data), Some(wpath)) = (data, wpath) else { return };
        let Ok(mut mt) = worldmt::WorldMt::read(&wpath) else { return };
        let (pulled, missing) = mods::set_many(&data, &mut mt, &pick, on);
        let mut m = String::new();
        if !pulled.is_empty() { m += &format!("Also switched on (needed): {}. ", pulled.join(", ")); }
        if !missing.is_empty() { m += &format!("Missing mods: {}", missing.iter().map(|(a, d)| format!("{d} (needed by {a})")).collect::<Vec<_>>().join(", ")); }
        say(&ui, m); refresh_mods(&ui);
    });
    hook!(ui, on_cat_new, |ui| { prompt(&ui, "New category", "", |ui, n| {
        let r = cx().borrow().inst.as_ref().map(|i| categories::add(&i.data_dir, &n)).unwrap_or(Ok(()));
        if let Err(e) = r { say(ui, e); } refresh_mods(ui); }); });
    hook!(ui, on_cat_rename, |ui, i| {
        let Some(MRow::Head(old)) = cx().borrow().mrows.get(i as usize).map(|r| match r { MRow::Head(h) => MRow::Head(h.clone()), MRow::Mod { name, enabled } => MRow::Mod { name: name.clone(), enabled: *enabled } }) else { return };
        let o = old.clone();
        prompt(&ui, "Rename category", &old, move |ui, n| {
            let r = cx().borrow().inst.as_ref().map(|i| categories::rename(&i.data_dir, &o, &n)).unwrap_or(Ok(()));
            if let Err(e) = r { say(ui, e); } refresh_mods(ui); });
    });
    hook!(ui, on_cat_delete, |ui, i| {
        let r = { let c = cx(); let c = c.borrow(); match (c.mrows.get(i as usize), &c.inst) { (Some(MRow::Head(cat)), Some(inst)) => categories::remove(&inst.data_dir, cat), _ => return } };
        if let Err(e) = r { say(&ui, e); } refresh_mods(&ui);
    });
    hook!(ui, on_open_mods_folder, |_ui| { if let Some(i) = cx().borrow().inst.clone() { let p = i.data_dir.join("mods"); let _ = std::fs::create_dir_all(&p); open_path(&p); } });
    hook!(ui, on_open_games_folder, |_ui| { if let Some(i) = cx().borrow().inst.clone() { let p = i.data_dir.join("games"); let _ = std::fs::create_dir_all(&p); open_path(&p); } });

    // ---- Get more
    hook!(ui, on_search, |ui| { do_search(&ui); });
    hook!(ui, on_retry_online, |ui| {
        let w = ui.as_weak();
        std::thread::spawn(move || { let ok = contentdb::reachable(); let _ = w.upgrade_in_event_loop(move |ui| { cx().borrow_mut().online = ok; ui.set_cdb_online(ok); }); });
    });
    hook!(ui, on_install, |ui, i| {
        let Some(it) = cx().borrow().results.get(i as usize).cloned() else { return };
        do_install(&ui, it.author, it.name, it.kind, false);
    });
    hook!(ui, on_search_dep, |ui, i| {
        let Some(d) = cx().borrow().missing.get(i as usize).cloned() else { return };
        ui.set_cdb_query(d.into()); ui.set_cdb_type(0); do_search(&ui);
    });
    hook!(ui, on_check_updates, |ui| {
        let Some(data) = cx().borrow().inst.as_ref().map(|i| i.data_dir.clone()) else { return };
        say(&ui, "Checking...");
        let w = ui.as_weak();
        std::thread::spawn(move || { let r = contentdb::check_updates(&data); let _ = w.upgrade_in_event_loop(move |ui| {
            { let c = cx(); let mut c = c.borrow_mut(); c.checks = r.into_iter().map(|(n, k, res)| (format!("{k}/{n}"), res)).collect(); }
            say(&ui, "Check finished"); refresh_cdb(&ui); }); });
    });
    hook!(ui, on_inst_update, |ui, i| {
        let Some(p) = cx().borrow().installed.get(i as usize).cloned() else { return };
        if p.modified {
            confirm(&ui, &format!("Overwrite {}?", p.name), &format!("{} was changed on this computer since the launcher installed it. Updating replaces your copy. This cannot be undone.", p.name), "Overwrite", true,
                move |ui| do_install(ui, p.author, p.name, p.kind, true));
        } else { do_install(&ui, p.author, p.name, p.kind, false); }
    });
    hook!(ui, on_inst_remove, |ui, i| {
        let (p, deps) = { let c = cx(); let c = c.borrow();
            let Some(p) = c.installed.get(i as usize).cloned() else { return };
            let deps = match (&c.inst, p.kind.as_str()) { (Some(inst), "mod") => { let infos = mods::list_mods_info(&inst.data_dir); mods::dependents_of(&infos, &p.name, &|_| true) } _ => vec![] };
            (p, deps) };
        let mut text = format!("This deletes the {} folder from Luanti. Worlds that use it will no longer find it.", p.name);
        if p.modified { text += " It was changed on this computer since it was installed; those changes are lost."; }
        if !deps.is_empty() { text += &format!(" Installed mods that need it: {}.", deps.join(", ")); }
        confirm(&ui, &format!("Remove {}?", p.name), &text, "Remove", true, move |ui| {
            let r = cx().borrow().inst.as_ref().map(|inst| contentdb::uninstall(&inst.data_dir, &format!("{}/{}", contentdb::type_dir(&p.kind).unwrap_or("mods"), p.name), p.modified)).unwrap_or(Err("No Luanti install found.".into()));
            say(ui, match r { Ok(n) => format!("Removed {n}"), Err(e) => e }); refresh_all(ui);
        });
    });
    hook!(ui, on_find_games, |ui| { ui.set_cdb_type(1); ui.set_tab(2); do_search(&ui); });

    // ---- Wiki + Settings
    hook!(ui, on_open_wiki, |ui| {
        match wiki_dir(&cx().borrow().base) {
            // served on this computer only, by this launcher (a Flatpak browser cannot read the folder itself); the server ends with the launcher
            Some(d) => match wikiserve::port(&d) { Some(p) => open_url(&format!("http://127.0.0.1:{p}/")), None => open_path(&d.join("index.html")) },
            None => say(&ui, "The wiki folder was not found next to the launcher.") }
    });
    hook!(ui, on_game_action, |ui, _i| {
        let (act, base, data) = { let c = cx(); let c = c.borrow(); (c.game_action.clone(), c.base.clone(), c.inst.as_ref().map(|i| i.data_dir.clone())) };
        let (Some((state, title)), Some(data)) = (act, data) else { return };
        let go = move |ui: &App, force: bool| {
            let (base, data, w) = (base.clone(), data.clone(), ui.as_weak());
            std::thread::spawn(move || { let r = game::install(&base, &data, force); let _ = w.upgrade_in_event_loop(move |ui| { say(&ui, match r { Ok(_) => "Game installed".to_string(), Err(e) => e }); refresh_all(&ui); }); });
        };
        if state == game::State::Modified {
            confirm(&ui, &format!("Overwrite {title}?"), &format!("{title} was changed on this computer. Overwriting replaces your copy with the one that came with the launcher. This cannot be undone."), "Overwrite", true, move |ui| go(ui, true));
        } else { say(&ui, "Installing the game..."); go(&ui, false); }
    });
    hook!(ui, on_open_folder, |_ui, k| { if let Some(i) = cx().borrow().inst.clone() { let f = &folders::FOLDERS[k as usize]; open_path(&folders::ensure(&i.data_dir, f)); } });
    hook!(ui, on_remove_file, |ui, k, j| {
        let Some(data) = cx().borrow().inst.as_ref().map(|i| i.data_dir.clone()) else { return };
        let f = &folders::FOLDERS[k as usize];
        let files = folders::list(&data, f);
        if let Some(n) = files.get(j as usize) { if let Err(e) = folders::remove(&data, f, n) { say(&ui, e); } }
        if k > 0 { let _ = skin::rebuild(&data); }
        refresh_settings(&ui);
    });
    fn add_paths(ui: &App, k: i32, paths: Vec<PathBuf>) {
        let Some(data) = cx().borrow().inst.as_ref().map(|i| i.data_dir.clone()) else { return };
        let f = &folders::FOLDERS[k as usize];
        let (copied, skipped) = folders::add(&data, f, &paths);
        let mut m = format!("{copied} file(s) added");
        if skipped > 0 { m += &format!(", {skipped} skipped (wrong type{})", if k == 0 { "; Wave Matrix plays .ogg only, convert MP3s first" } else { "" }); }
        if k == 0 { worlds::enable_music_everywhere(&data); }
        else if let Ok((_, _, skipped)) = skin::rebuild(&data) { if !skipped.is_empty() { m += &format!(". Not usable: {}", skipped.iter().take(2).cloned().collect::<Vec<_>>().join("; ")); } }
        say(ui, m); refresh_settings(ui);
    }
    hook!(ui, on_add_files, |ui, k| { pick_in_thread(&ui, false, true, move |ui, p| add_paths(ui, k, p)); });
    hook!(ui, on_add_folder, |ui, k| { pick_in_thread(&ui, true, false, move |ui, p| add_paths(ui, k, p)); });

    // ---- music import from the player's own Minecraft
    fn mc_scan(ui: &App, dir: &Path) {
        let c = cx(); let mut c = c.borrow_mut();
        let Some(assets) = mcimport::resolve_assets(dir) else { return say(ui, "That is not a Minecraft assets folder (it needs the folders \"indexes\" and \"objects\"; try the .minecraft folder or your launcher's assets folder)."); };
        let groups = mcimport::plan(&assets);
        if groups.is_empty() { return say(ui, "No music found in that Minecraft (start the game once so it downloads its sounds)."); }
        ui.set_mc_path(assets.display().to_string().into());
        c.mc_ids = groups.iter().map(|g| (g.id.to_string(), g.on)).collect();
        ui.set_mc_groups(vm(groups.iter().map(|g| FeatRow { name: g.label.into(), desc: format!("{} tracks, {}", g.files.len(), mb(g.bytes)).into(), on: g.on, locked: false }).collect()));
        c.mc_assets = Some(assets);
    }
    hook!(ui, on_import_music, |ui| {
        let found = mcimport::find_assets();
        ui.set_mc_found(strs(found.iter().map(|p| p.display().to_string()).collect())); ui.set_mc_found_index(-1);
        ui.set_mc_groups(ModelRc::default()); ui.set_mc_path("".into());
        { let c = cx(); let mut c = c.borrow_mut(); c.mc_found = found; c.mc_assets = None; c.mc_ids.clear(); }
        ui.set_dialog(5);
    });
    hook!(ui, on_mc_pick, |ui, i| { let p = cx().borrow().mc_found.get(i as usize).cloned(); if let Some(p) = p { mc_scan(&ui, &p); } });
    hook!(ui, on_mc_scan, |ui, p| { mc_scan(&ui, Path::new(p.as_str())); });
    hook!(ui, on_mc_browse, |ui| { pick_in_thread(&ui, true, false, |ui, p| mc_scan(ui, &p[0])); });
    hook!(ui, on_mc_toggled, |_ui, i, on| { let c = cx(); let mut c = c.borrow_mut(); if let Some(x) = c.mc_ids.get_mut(i as usize) { x.1 = on; } });
    hook!(ui, on_mc_go, |ui| {
        let (assets, ids, data) = { let c = cx(); let c = c.borrow(); (c.mc_assets.clone(), c.mc_ids.iter().filter(|x| x.1).map(|x| x.0.clone()).collect::<Vec<_>>(), c.inst.as_ref().map(|i| i.data_dir.clone())) };
        let Some(assets) = assets else { return say(&ui, "Choose your Minecraft folder first.") };
        if ids.is_empty() { return say(&ui, "Tick at least one group."); }
        let Some(data) = data else { return };
        ui.set_dialog(0); say(&ui, "Importing music...");
        let w = ui.as_weak();
        std::thread::spawn(move || {
            let dest = folders::ensure(&data, &folders::FOLDERS[0]);
            let (c, s, b) = mcimport::import(&assets, &dest, &ids);
            worlds::enable_music_everywhere(&data);
            let _ = w.upgrade_in_event_loop(move |ui| { say(&ui, format!("{c} tracks copied{}{}", if s > 0 { format!(", {s} already there") } else { String::new() }, if b > 0 { format!(", {b} unreadable") } else { String::new() })); refresh_settings(&ui); });
        });
    });

    if std::env::var("LAUNCHER_TIMING").is_ok() { eprintln!("ready after {} ms", t0.elapsed().as_millis()); }

    // dev hook: LAUNCHER_SHOT=<png> [LAUNCHER_TAB=n] [LAUNCHER_DIALOG=1..5] saves a picture of the window and quits
    if let Ok(out) = std::env::var("LAUNCHER_SHOT") {
        if let Some(t) = std::env::var("LAUNCHER_TAB").ok().and_then(|t| t.parse::<i32>().ok()) { ui.set_tab(t); }
        if let Some(d) = std::env::var("LAUNCHER_DIALOG").ok().and_then(|t| t.parse::<i32>().ok()) { match d { 1 => ui.invoke_new_world_open(), 2 => ui.invoke_world_settings(0), 5 => ui.invoke_import_music(), _ => ui.set_dialog(d) } }
        if std::env::var("LAUNCHER_SEARCH").is_ok() { ui.invoke_search(); }
        let w = ui.as_weak();
        let wait = if std::env::var("LAUNCHER_SEARCH").is_ok() { 16000 } else { 700 };
        slint::Timer::single_shot(std::time::Duration::from_millis(wait), move || {
            if let Some(ui) = w.upgrade() { if let Ok(b) = ui.window().take_snapshot() { let _ = image::save_buffer(&out, b.as_bytes(), b.width(), b.height(), image::ColorType::Rgba8); } }
            let _ = slint::quit_event_loop();
        });
    }
    ui.run().unwrap();
}
