//! Worlds, games, features, texture packs and launching (port of worlds.js, features.js, texturepacks.js, parts of main.js).
use crate::records::*;
use crate::worldmt::WorldMt;
use crate::install::{self, Install};
use serde_json::Value;
use std::path::{Path, PathBuf};

pub const MODES: [&str; 3] = ["creative", "survival", "hardcore"];

#[derive(Clone, Debug)]
pub struct World { pub name: String, pub path: PathBuf, pub mode: String, pub gameid: String, pub texture_pack: String, pub played: u64 }
#[derive(Clone, Debug)]
pub struct Game { pub id: String, pub title: String }
#[derive(Clone, Debug)]
pub struct Feature { pub id: String, pub name: String, pub desc: String, pub default: bool, pub locked: bool }

/// game.conf `disabled_settings = creative_mode, !enable_damage`: a listed setting is forced (false, or true with "!") and its checkbox is hidden.
pub fn disabled_settings(data: &Path, gameid: &str) -> std::collections::HashMap<String, bool> {
    let mut out = std::collections::HashMap::new();
    let conf = read_conf(&data.join("games").join(gameid).join("game.conf"));
    for v in conf.get("disabled_settings").map(|s| s.as_str()).unwrap_or("").split(',') {
        let v = v.trim();
        let (name, state) = match v.strip_prefix('!') { Some(n) => (n, true), None => (v, false) };
        if name == "creative_mode" || name == "enable_damage" { out.insert(name.to_string(), state); }
    }
    out
}

pub fn mode_of(mt: &WorldMt) -> String {
    match mt.get("game_mode") {
        Some(m) if MODES.contains(&m.as_str()) => m,
        _ => if mt.get("creative_mode").as_deref() == Some("true") { "creative".into() } else { "survival".into() },
    }
}

fn mtime_secs(p: &Path) -> u64 {
    std::fs::metadata(p).and_then(|m| m.modified()).ok()
        .and_then(|t| t.duration_since(std::time::UNIX_EPOCH).ok()).map(|d| d.as_secs()).unwrap_or(0)
}

pub fn list_worlds(data: &Path) -> Vec<World> {
    let Ok(rd) = std::fs::read_dir(data.join("worlds")) else { return vec![] };
    let mut v: Vec<World> = rd.flatten().filter(|e| e.path().join("world.mt").exists()).map(|e| {
        let p = e.path();
        let (mut mode, mut gameid, mut tp) = ("survival".to_string(), String::new(), String::new());
        if let Ok(mt) = WorldMt::read(&p) { mode = mode_of(&mt); gameid = mt.get("gameid").unwrap_or_default(); tp = mt.get("launcher_texture_pack").unwrap_or_default(); }
        let played = [p.join("map.sqlite"), p.join("world.mt")].iter().map(|f| mtime_secs(f)).find(|t| *t > 0).unwrap_or(0);
        World { name: e.file_name().to_string_lossy().to_string(), path: p, mode, gameid, texture_pack: tp, played }
    }).collect();
    v.sort_by_key(|w| w.name.to_lowercase());
    v
}

pub fn list_games(data: &Path) -> Vec<Game> {
    let Ok(rd) = std::fs::read_dir(data.join("games")) else { return vec![] };
    let mut v: Vec<Game> = rd.flatten().filter(|e| e.path().join("game.conf").exists()).map(|e| {
        let id = e.file_name().to_string_lossy().to_string();
        let title = read_conf(&e.path().join("game.conf")).get("title").cloned().unwrap_or_else(|| id.clone());
        Game { id, title }
    }).collect();
    v.sort_by(|a, b| (b.id == "destination").cmp(&(a.id == "destination")).then(a.id.cmp(&b.id)));
    v
}

pub fn current_game(games: &[Game], saved: &str) -> String {
    if games.iter().any(|g| g.id == saved) { return saved.into(); }
    games.iter().find(|g| g.id == "destination").or(games.first()).map(|g| g.id.clone()).unwrap_or_default()
}

fn is_mod(d: &Path) -> bool { d.join("mod.conf").exists() || d.join("init.lua").exists() }
fn mod_name(d: &Path) -> String {
    read_conf(&d.join("mod.conf")).get("name").cloned().filter(|n| !n.is_empty()).unwrap_or_else(|| d.file_name().unwrap().to_string_lossy().to_string())
}
/// Names of the mods a game ships.
pub fn game_mod_names(data: &Path, gameid: &str) -> std::collections::HashSet<String> {
    let mut out = std::collections::HashSet::new();
    fn scan(dir: &Path, depth: u32, out: &mut std::collections::HashSet<String>) {
        let Ok(rd) = std::fs::read_dir(dir) else { return };
        for e in rd.flatten() {
            let p = e.path();
            if !p.is_dir() || e.file_name().to_string_lossy().starts_with('.') { continue; }
            if is_mod(&p) { out.insert(mod_name(&p)); } else if depth < 3 { scan(&p, depth + 1, out); }
        }
    }
    if !gameid.is_empty() { scan(&data.join("games").join(gameid).join("mods"), 0, &mut out); }
    out
}

/// The game's feature list (mods/luanti_fixes/features.json inside the game); [] when it has none.
pub fn features(data: &Path, gameid: &str) -> Vec<Feature> {
    fn find(dir: &Path, depth: u32) -> Option<PathBuf> {
        for e in std::fs::read_dir(dir).ok()?.flatten() {
            let p = e.path();
            if !p.is_dir() || e.file_name().to_string_lossy().starts_with('.') { continue; }
            if e.file_name() == "luanti_fixes" && p.join("features.json").exists() { return Some(p.join("features.json")); }
            if depth < 2 { if let Some(f) = find(&p, depth + 1) { return Some(f); } }
        }
        None
    }
    if gameid.is_empty() { return vec![]; }
    let Some(f) = find(&data.join("games").join(gameid).join("mods"), 0) else { return vec![] };
    let Some(j) = std::fs::read_to_string(f).ok().and_then(|t| serde_json::from_str::<Value>(&t).ok()) else { return vec![] };
    j["features"].as_array().cloned().unwrap_or_default().iter().filter_map(|f| {
        let id = f["id"].as_str()?;
        if id.is_empty() || !id.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_') { return None; }
        if !matches!(f["type"].as_str(), Some("free" | "locked")) { return None; }
        Some(Feature { id: id.into(), name: f["name"].as_str().unwrap_or(id).into(), desc: f["description"].as_str().unwrap_or("").into(), default: f["default"].as_bool().unwrap_or(true), locked: f["type"] == "locked" })
    }).collect()
}

/// The manifest with a world's current values (no line = the default).
pub fn world_features(list: &[Feature], mt: &WorldMt) -> Vec<(Feature, bool)> {
    list.iter().map(|f| { let on = match mt.get(&format!("mc_feature_{}", f.id)) { None => f.default, Some(v) => !(v == "false" || v == "0") }; (f.clone(), on) }).collect()
}
/// Changes a world's features. A locked one can never change: asking for a different value is an error.
pub fn apply_features(list: &[Feature], mt: &mut WorldMt, values: &[(String, bool)]) -> Result<(), String> {
    for (f, cur) in world_features(list, mt) {
        let Some((_, want)) = values.iter().find(|(id, _)| *id == f.id) else { continue };
        if *want == cur { continue; }
        if f.locked { return Err(format!("\"{}\" is fixed when the world is created and cannot be changed.", f.name)); }
        mt.set(&format!("mc_feature_{}", f.id), if *want { "true" } else { "false" });
    }
    mt.save().map_err(|e| e.to_string())
}

fn name_ok(s: &str) -> bool {
    let bad = |c: char| "\\/:*?\"<>|".contains(c) || (c as u32) < 32;
    let n = s.chars().count();
    (1..=64).contains(&n) && !s.starts_with('.') && !s.chars().any(bad)
}
fn pack_name_ok(s: &str) -> bool { (1..=80).contains(&s.len()) && s.chars().all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-') }

fn random_seed() -> u64 {
    use std::hash::{BuildHasher, Hasher};
    let mut h = std::collections::hash_map::RandomState::new().build_hasher();
    h.write_u64(std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_nanos() as u64).unwrap_or(1));
    (h.finish() % (1u64 << 48)).max(1)
}

pub struct NewWorld { pub name: String, pub gameid: String, pub mode: String, pub flat: bool, pub texture_pack: String, pub features: Vec<(String, bool)>, pub creative: bool, pub damage: bool }

pub fn create_world(data: &Path, o: &NewWorld) -> Result<PathBuf, String> {
    let name = o.name.trim();
    if !name_ok(name) { return Err("Pick a world name: up to 64 characters, no slashes or special characters, not starting with a dot.".into()); }
    if !list_games(data).iter().any(|g| g.id == o.gameid) { return Err(format!("Unknown game: {}", o.gameid)); }
    let own = o.gameid == crate::game::ID;
    if own && !MODES.contains(&o.mode.as_str()) { return Err("Pick a game mode: Creative, Survival or Hardcore.".into()); }
    let dir = data.join("worlds").join(name);
    if dir.exists() {
        let g = WorldMt::read(&dir).ok().and_then(|m| m.get("gameid")).map(|g| format!(" (game: {g})")).unwrap_or_default();
        return Err(format!("A world called \"{name}\" already exists{g}."));
    }
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let mut l: Vec<String> = vec![
        format!("gameid = {}", o.gameid), "backend = sqlite3".into(), "player_backend = sqlite3".into(), "auth_backend = sqlite3".into(), "mod_storage_backend = sqlite3".into(),
        format!("world_name = {name}"), "server_announce = false".into(),
    ];
    if own { // Destination: the mode is chosen once and fixed (Creative / Survival / Hardcore)
        l.push(format!("game_mode = {}", o.mode)); l.push(format!("creative_mode = {}", o.mode == "creative")); l.push("enable_damage = true".into());
    } else { // any other game works like Luanti's own menu: two checkboxes, a game.conf may force them
        let d = disabled_settings(data, &o.gameid);
        l.push(format!("creative_mode = {}", d.get("creative_mode").copied().unwrap_or(o.creative)));
        l.push(format!("enable_damage = {}", d.get("enable_damage").copied().unwrap_or(o.damage)));
    }
    if pack_name_ok(&o.texture_pack) { l.push(format!("launcher_texture_pack = {}", o.texture_pack)); }
    for f in features(data, &o.gameid) { let v = o.features.iter().find(|(id, _)| *id == f.id).map(|x| x.1).unwrap_or(f.default); l.push(format!("mc_feature_{} = {}", f.id, v)); }
    std::fs::write(dir.join("world.mt"), l.join("\n") + "\n").map_err(|e| e.to_string())?;
    if o.flat {
        // own seed (without one Mineclonia fails to start) and the flat generator's settings (the engine has no defaults for them)
        let t = format!("mg_name = flat\nseed = {}\nwater_level = 1\nmgflat_spflags = nolakes,nohills\nmgflat_ground_level = 8\nmgflat_lake_threshold = 0\nmgflat_lake_steepness = 48\nmgflat_hill_threshold = 0.45\nmgflat_hill_steepness = 64\n[end_of_params]\n", random_seed());
        std::fs::write(dir.join("map_meta.txt"), t).map_err(|e| e.to_string())?;
    }
    Ok(dir)
}

/// Only a folder directly inside <data>/worlds that holds a world.mt is ever removed.
pub fn delete_world(data: &Path, world: &Path) -> Result<(), String> {
    let root = std::fs::canonicalize(data.join("worlds")).map_err(|e| e.to_string())?;
    let dir = std::fs::canonicalize(world).map_err(|e| e.to_string())?;
    if dir.parent() != Some(root.as_path()) || !dir.join("world.mt").exists() { return Err("Not a world folder: refusing to delete it.".into()); }
    std::fs::remove_dir_all(dir).map_err(|e| e.to_string())
}

/// Hardcore worlds whose player picked "Delete world" (the game writes <world>/hardcore_delete): removed once Luanti has closed them.
pub fn purge_dead_worlds(data: &Path, running: &[(u32, String)]) -> Vec<String> {
    let mut gone = vec![];
    for w in list_worlds(data) {
        if !w.path.join("hardcore_delete").exists() || w.mode != "hardcore" { continue; }
        if running.iter().any(|(_, r)| Path::new(r) == w.path) { continue; }
        if delete_world(data, &w.path).is_ok() { gone.push(w.name); }
    }
    gone
}

// ---- texture packs ----
pub struct Pack { pub name: String, pub title: String }
fn scan_packs(root: &Path) -> Vec<Pack> {
    let Ok(rd) = std::fs::read_dir(root) else { return vec![] };
    let mut v: Vec<Pack> = rd.flatten().filter(|e| pack_name_ok(&e.file_name().to_string_lossy()) && e.path().join("texture_pack.conf").exists()).map(|e| {
        let name = e.file_name().to_string_lossy().to_string();
        let title = read_conf(&e.path().join("texture_pack.conf")).get("title").cloned().unwrap_or_else(|| name.clone());
        Pack { name, title }
    }).collect();
    v.sort_by(|a, b| a.name.cmp(&b.name));
    v
}
/// Bundled (<launcher folder>/textures) plus installed packs, bundled first, no duplicates.
pub fn texture_packs(base: &Path, data: &Path) -> Vec<Pack> {
    let mut v = scan_packs(&base.join("textures"));
    for p in scan_packs(&data.join("textures")) { if !v.iter().any(|x| x.name == p.name) { v.push(p); } }
    v
}
/// Makes sure a bundled pack is in <data>/textures (a copy changed by hand is left alone). Returns its folder, or None.
fn ensure_pack(base: &Path, data: &Path, name: &str) -> Option<PathBuf> {
    if !pack_name_ok(name) { return None; }
    let dst = data.join("textures").join(name);
    let src = base.join("textures").join(name);
    if !src.join("texture_pack.conf").exists() { return dst.join("texture_pack.conf").exists().then_some(dst); }
    let key = format!("textures/{name}");
    let have = hash_dir(&dst);
    let mut rec = load_records(data);
    let mine = rec.get(&key).map(|r| r["source"] == "release").unwrap_or(false);
    if !have.is_empty() && (!mine || rec[&key]["hash"].as_str() != Some(&have)) { return Some(dst); }
    if have == hash_dir(&src) { return Some(dst); }
    std::fs::create_dir_all(data.join("textures")).ok()?;
    sync_tree(&src, &dst).ok()?;
    rec.insert(key, serde_json::json!({ "source": "release", "hash": hash_dir(&dst), "time": now_iso() }));
    save_records(data, &rec).ok()?;
    Some(dst)
}
pub fn now_iso() -> String { format!("{}", std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs()).unwrap_or(0)) }

pub fn set_world_pack(base: &Path, data: &Path, world: &Path, name: &str) -> Result<(), String> {
    let mut mt = WorldMt::read(world).map_err(|e| e.to_string())?;
    if !name.is_empty() && (!pack_name_ok(name) || ensure_pack(base, data, name).is_none()) { return Err(format!("Unknown texture pack: {name}")); }
    mt.set("launcher_texture_pack", name);
    mt.save().map_err(|e| e.to_string())
}

// ---- launching ----
/// What Luanti's main menu does before it starts a world: copy creative_mode and enable_damage into minetest.conf (--go skips the menu).
fn apply_world_settings(data: &Path, mt: &WorldMt) {
    let mut conf = WorldMt::read_or_new(&data.join("minetest.conf"));
    let mut changed = false;
    for k in ["creative_mode", "enable_damage"] {
        if let Some(v) = mt.get(k) { if conf.get(k).as_deref() != Some(v.as_str()) { conf.set(k, &v); changed = true; } }
    }
    if changed { let _ = conf.save(); }
}
fn apply_pack_to_conf(base: &Path, data: &Path, mt: &WorldMt) {
    let name = mt.get("launcher_texture_pack").filter(|n| pack_name_ok(n)).unwrap_or_default();
    let dir = if name.is_empty() { String::new() } else { ensure_pack(base, data, &name).map(|p| p.to_string_lossy().to_string()).unwrap_or_default() };
    let mut conf = WorldMt::read_or_new(&data.join("minetest.conf"));
    if conf.get("texture_path").unwrap_or_default() == dir { return; }
    conf.set("texture_path", &dir);
    let _ = conf.save();
}

/// Wave Matrix (its own mod, or built into the game) needs the shared music mod wm_music switched on in the world.
pub fn enable_music_everywhere(data: &Path) {
    if !data.join("mods/wm_music/mod.conf").exists() { return; }
    for w in list_worlds(data) {
        let Ok(mut mt) = WorldMt::read(&w.path) else { continue };
        if (mt.mod_enabled("wavematrix") || game_mod_names(data, &w.gameid).contains("wavematrix")) && !mt.mod_enabled("wm_music") { mt.set("load_mod_wm_music", "true"); let _ = mt.save(); }
    }
}

/// Starts a world (or the main menu when world is None) detached.
pub fn launch(base: &Path, inst: &Install, world: Option<&Path>) -> Result<(), String> {
    let _ = crate::skin::rebuild(&inst.data_dir); // picks up files dropped into the folders by hand; never stops a world from starting
    let mut cmd = std::process::Command::new(&inst.bin);
    cmd.current_dir(&inst.data_dir);
    if let Some(w) = world {
        if install::running(inst).iter().any(|(_, r)| Path::new(r) == w) { return Err("This world is already running.".into()); }
        let mut mt = WorldMt::read(w).map_err(|e| e.to_string())?;
        // the mode is fixed for the life of a world; an older world gets it written down on its first start here
        // (only Destination has fixed modes; in other games Creative Mode and Enable Damage stay what the player ticked, as in Luanti's menu)
        if mt.get("gameid").as_deref() == Some(crate::game::ID) {
            let mode = mode_of(&mt);
            let cm = if mode == "creative" { "true" } else { "false" };
            if mt.get("game_mode").as_deref() != Some(&mode) || mt.get("creative_mode").as_deref() != Some(cm) { mt.set("game_mode", &mode); mt.set("creative_mode", cm); let _ = mt.save(); }
        } else {
            for (k, v) in disabled_settings(&inst.data_dir, &mt.get("gameid").unwrap_or_default()) { mt.set(k.as_str(), if v { "true" } else { "false" }); let _ = mt.save(); }
        }
        apply_world_settings(&inst.data_dir, &mt);
        apply_pack_to_conf(base, &inst.data_dir, &mt);
        // Wave Matrix needs the shared music mod when it is installed
        let gid = mt.get("gameid").unwrap_or_default();
        if inst.data_dir.join("mods/wm_music/mod.conf").exists() && (mt.mod_enabled("wavematrix") || game_mod_names(&inst.data_dir, &gid).contains("wavematrix")) && !mt.mod_enabled("wm_music") {
            mt.set("load_mod_wm_music", "true"); let _ = mt.save();
        }
        // luanti_fixes ships textures upstream Mineclonia lacks: always on when installed and not part of the game. Never drop this.
        if !game_mod_names(&inst.data_dir, &gid).contains("luanti_fixes") && inst.data_dir.join("mods/luanti_fixes/mod.conf").exists() && !mt.mod_enabled("luanti_fixes") {
            mt.set("load_mod_luanti_fixes", "true"); let _ = mt.save();
        }
        cmd.arg("--go").arg("--world").arg(w);
        if !gid.is_empty() { cmd.arg("--gameid").arg(gid); }
    }
    use std::os::unix::process::CommandExt;
    cmd.stdin(std::process::Stdio::null()).stdout(std::process::Stdio::null()).stderr(std::process::Stdio::null()).process_group(0);
    cmd.spawn().map(|_| ()).map_err(|e| format!("Could not start Luanti: {e}"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::os::unix::fs::PermissionsExt;

    fn scratch(name: &str) -> PathBuf {
        let d = std::env::temp_dir().join("destlauncher_tests").join(name);
        let _ = std::fs::remove_dir_all(&d);
        std::fs::create_dir_all(&d).unwrap();
        d
    }
    fn engine(root: &Path) -> Install {
        let data = root.join("luanti");
        std::fs::create_dir_all(data.join("bin")).unwrap();
        std::fs::create_dir_all(data.join("games/destination/mods/luanti_fixes")).unwrap();
        std::fs::write(data.join("games/destination/game.conf"), "title = Destination\n").unwrap();
        std::fs::write(data.join("games/destination/mods/luanti_fixes/features.json"),
            r#"{"features":[{"id":"bots","name":"Bots","type":"free","default":false},{"id":"x","name":"X","type":"locked"}]}"#).unwrap();
        let bin = data.join("bin/luanti");
        std::fs::write(&bin, "#!/bin/sh\necho \"$@\" > \"$(dirname \"$0\")/../args.txt\"\n").unwrap();
        std::fs::set_permissions(&bin, std::fs::Permissions::from_mode(0o755)).unwrap();
        install::detect(root).expect("engine detected")
    }

    #[test]
    fn create_list_launch_delete() {
        let root = scratch("flow");
        let inst = engine(&root);
        let d = &inst.data_dir;
        let mk = |n: &str, mode: &str| NewWorld { name: n.into(), gameid: "destination".into(), mode: mode.into(), flat: true, texture_pack: String::new(), features: vec![], creative: false, damage: true };
        assert!(create_world(d, &mk("../evil", "survival")).is_err());
        assert!(create_world(d, &mk(".hidden", "survival")).is_err());
        assert!(create_world(d, &mk("w1", "peaceful")).is_err());
        let p = create_world(d, &mk("w1", "creative")).unwrap();
        assert!(create_world(d, &mk("w1", "creative")).unwrap_err().contains("already exists"));
        let mt = WorldMt::read(&p).unwrap();
        assert_eq!(mt.get("creative_mode").as_deref(), Some("true"));
        assert_eq!(mt.get("mc_feature_bots").as_deref(), Some("false"));
        assert_eq!(mt.get("mc_feature_x").as_deref(), Some("true"));
        assert!(std::fs::read_to_string(p.join("map_meta.txt")).unwrap().contains("mg_name = flat"));
        let ws = list_worlds(d);
        assert_eq!(ws.len(), 1);
        assert_eq!((ws[0].mode.as_str(), ws[0].gameid.as_str()), ("creative", "destination"));

        // launch: world.mt keeps its lines, minetest.conf gets creative_mode, args are --go --world <w> --gameid destination
        launch(&root, &inst, Some(&p)).unwrap();
        for _ in 0..50 { if d.join("args.txt").exists() { break; } std::thread::sleep(std::time::Duration::from_millis(100)); }
        let args = std::fs::read_to_string(d.join("args.txt")).unwrap();
        assert_eq!(args.trim(), format!("--go --world {} --gameid destination", p.display()));
        let conf = WorldMt::read_file(&d.join("minetest.conf")).unwrap();
        assert_eq!(conf.get("creative_mode").as_deref(), Some("true"));
        assert_eq!(conf.get("texture_path").unwrap_or_default(), "");

        // texture pack: bundled pack is copied in and texture_path points at it; clearing the pack clears the path
        std::fs::create_dir_all(root.join("textures/refi")).unwrap();
        std::fs::write(root.join("textures/refi/texture_pack.conf"), "title = REFI\n").unwrap();
        std::fs::write(root.join("textures/refi/a.png"), b"x").unwrap();
        assert_eq!(texture_packs(&root, d)[0].title, "REFI");
        set_world_pack(&root, d, &p, "refi").unwrap();
        assert!(set_world_pack(&root, d, &p, "nope").is_err());
        let mt = WorldMt::read(&p).unwrap();
        apply_pack_to_conf(&root, d, &mt);
        assert_eq!(WorldMt::read_file(&d.join("minetest.conf")).unwrap().get("texture_path"), Some(d.join("textures/refi").to_string_lossy().to_string()));
        assert!(d.join("textures/refi/a.png").exists());
        set_world_pack(&root, d, &p, "").unwrap();
        apply_pack_to_conf(&root, d, &WorldMt::read(&p).unwrap());
        assert_eq!(WorldMt::read_file(&d.join("minetest.conf")).unwrap().get("texture_path").as_deref(), Some(""));

        // delete: refuses anything that is not a world directly inside worlds/
        assert!(delete_world(d, d).is_err());
        assert!(delete_world(d, &d.join("worlds")).is_err());
        delete_world(d, &p).unwrap();
        assert!(list_worlds(d).is_empty());
    }

    #[test]
    fn other_games_use_luantis_two_checkboxes() {
        let root = scratch("othergame");
        let inst = engine(&root);
        let d = &inst.data_dir;
        std::fs::create_dir_all(d.join("games/mtg")).unwrap();
        std::fs::write(d.join("games/mtg/game.conf"), "title = MTG\ndisabled_settings = !creative_mode\n").unwrap();
        std::fs::create_dir_all(d.join("games/plain")).unwrap();
        std::fs::write(d.join("games/plain/game.conf"), "title = Plain\n").unwrap();
        let mk = |g: &str, n: &str, cr: bool, dm: bool| create_world(d, &NewWorld { name: n.into(), gameid: g.into(), mode: "bogus".into(), flat: false, texture_pack: String::new(), features: vec![], creative: cr, damage: dm }).unwrap();
        let p = mk("plain", "p", true, false);
        let mt = WorldMt::read(&p).unwrap();
        assert_eq!((mt.get("creative_mode").as_deref(), mt.get("enable_damage").as_deref(), mt.get("game_mode")), (Some("true"), Some("false"), None));
        let f = mk("mtg", "f", false, true); // game.conf forces creative on, the checkbox value is ignored
        assert_eq!(WorldMt::read(&f).unwrap().get("creative_mode").as_deref(), Some("true"));
        // launching keeps the player's choice (no mode normalising outside Destination) and passes it on to minetest.conf
        launch(&root, &inst, Some(&p)).unwrap();
        let mt = WorldMt::read(&p).unwrap();
        assert_eq!((mt.get("creative_mode").as_deref(), mt.get("enable_damage").as_deref(), mt.get("game_mode")), (Some("true"), Some("false"), None));
        let conf = WorldMt::read_file(&d.join("minetest.conf")).unwrap();
        assert_eq!((conf.get("creative_mode").as_deref(), conf.get("enable_damage").as_deref()), (Some("true"), Some("false")));
        // Destination still insists on a real mode
        assert!(create_world(d, &NewWorld { name: "x".into(), gameid: "destination".into(), mode: "bogus".into(), flat: false, texture_pack: String::new(), features: vec![], creative: false, damage: true }).is_err());
    }

    #[test]
    fn hardcore_purge_only_when_not_running() {
        let root = scratch("hardcore");
        let inst = engine(&root);
        let d = &inst.data_dir;
        let mk = |n: &str, mode: &str| create_world(d, &NewWorld { name: n.into(), gameid: "destination".into(), mode: mode.into(), flat: false, texture_pack: String::new(), features: vec![], creative: false, damage: true }).unwrap();
        let hc = mk("hc", "hardcore"); let sv = mk("sv", "survival");
        std::fs::write(hc.join("hardcore_delete"), "").unwrap();
        std::fs::write(sv.join("hardcore_delete"), "").unwrap();
        assert!(purge_dead_worlds(d, &[(1, hc.to_string_lossy().to_string())]).is_empty());
        assert_eq!(purge_dead_worlds(d, &[]), vec!["hc".to_string()]);
        assert!(sv.exists());
    }

    #[test]
    fn hash_matches_electron_recipe() {
        // sha256 of "a.txt\0" + "3\0" + "abc" (what hashDir in records.js produces for one file)
        let d = scratch("hash");
        std::fs::write(d.join("a.txt"), "abc").unwrap();
        use sha2::{Digest, Sha256};
        let mut h = Sha256::new(); h.update(b"a.txt\x003\x00"); h.update(b"abc");
        let want: String = h.finalize().iter().map(|b| format!("{b:02x}")).collect();
        assert_eq!(hash_dir(&d), want);
    }
}
