//! Installed mods, their metadata and dependencies; switching mods on and off in a world (port of the mod parts of worlds.js).
use crate::records::read_conf;
use crate::worldmt::WorldMt;
use std::collections::{HashMap, HashSet};
use std::path::Path;

#[derive(Clone, Debug, Default)]
pub struct ModInfo { pub name: String, pub description: String, pub depends: Vec<String>, pub optional: Vec<String> }

fn is_mod(d: &Path) -> bool { d.join("mod.conf").exists() || d.join("init.lua").exists() }

pub fn parse_mod_conf(dir: &Path) -> ModInfo {
    let mut out = ModInfo { name: dir.file_name().unwrap().to_string_lossy().to_string(), ..Default::default() };
    let Ok(t) = std::fs::read_to_string(dir.join("mod.conf")) else { return out };
    let list = |v: &str| v.split(',').map(|x| x.trim().to_string()).filter(|x| !x.is_empty()).collect::<Vec<_>>();
    for l in t.lines() {
        if l.trim_start().starts_with('#') { continue; }
        let Some((k, v)) = l.split_once('=') else { continue };
        let (k, v) = (k.trim(), v.trim());
        match k {
            "name" if !v.is_empty() => out.name = v.into(),
            "description" => out.description = v.into(),
            "depends" => for d in list(v) { if let Some(d) = d.strip_suffix('?') { out.optional.push(d.into()) } else { out.depends.push(d) } },
            "optional_depends" => out.optional.extend(list(v)),
            _ => {}
        }
    }
    out
}

/// All installed mods (modpacks included) in <data>/mods.
pub fn list_mods_info(data: &Path) -> Vec<ModInfo> {
    let mut found: HashMap<String, ModInfo> = HashMap::new();
    fn scan(dir: &Path, depth: u32, found: &mut HashMap<String, ModInfo>) {
        let Ok(rd) = std::fs::read_dir(dir) else { return };
        for e in rd.flatten() {
            let p = e.path();
            if !p.is_dir() || e.file_name().to_string_lossy().starts_with('.') { continue; }
            if is_mod(&p) { let m = parse_mod_conf(&p); found.insert(m.name.clone(), m); }
            else if depth < 2 && p.join("modpack.conf").exists() { scan(&p, depth + 1, found); }
        }
    }
    scan(&data.join("mods"), 0, &mut found);
    let mut v: Vec<ModInfo> = found.into_values().collect();
    v.sort_by_key(|m| m.name.to_lowercase());
    v
}

pub struct Enable { pub enable: Vec<String>, pub missing: Vec<(String, String)> }

/// Enabling `name` needs its required installed dependencies enabled too; `missing` = (mod, dep) neither installed nor in the game.
pub fn resolve_enable(infos: &[ModInfo], name: &str, game_mods: &HashSet<String>) -> Enable {
    let by: HashMap<&str, &ModInfo> = infos.iter().map(|m| (m.name.as_str(), m)).collect();
    let (mut enable, mut missing, mut seen) = (vec![], vec![], HashSet::new());
    fn walk(n: &str, by: &HashMap<&str, &ModInfo>, game: &HashSet<String>, enable: &mut Vec<String>, missing: &mut Vec<(String, String)>, seen: &mut HashSet<String>) {
        if !seen.insert(n.to_string()) { return; }
        let Some(m) = by.get(n) else { return };
        enable.push(n.to_string());
        for d in &m.depends {
            if by.contains_key(d.as_str()) { walk(d, by, game, enable, missing, seen); }
            else if !game.contains(d) { missing.push((n.to_string(), d.clone())); }
        }
    }
    walk(name, &by, game_mods, &mut enable, &mut missing, &mut seen);
    Enable { enable, missing }
}

/// Disabling `name` breaks every enabled mod that (transitively) requires it.
pub fn dependents_of(infos: &[ModInfo], name: &str, is_enabled: &dyn Fn(&str) -> bool) -> Vec<String> {
    let mut seen: HashSet<String> = HashSet::from([name.to_string()]);
    let mut out = vec![];
    let mut grew = true;
    while grew {
        grew = false;
        for m in infos {
            if seen.contains(&m.name) || !is_enabled(&m.name) { continue; }
            if m.depends.iter().any(|d| seen.contains(d)) { seen.insert(m.name.clone()); out.push(m.name.clone()); grew = true; }
        }
    }
    out
}

/// Switch one mod on or off in a world. Returns (also changed, missing).
pub fn set_mod(data: &Path, mt: &mut WorldMt, name: &str, on: bool) -> (Vec<String>, Vec<(String, String)>) {
    let infos = list_mods_info(data);
    let game = crate::worlds::game_mod_names(data, &mt.get("gameid").unwrap_or_default());
    let mut changed = vec![]; let mut missing = vec![];
    if on {
        let r = resolve_enable(&infos, name, &game);
        for n in &r.enable { if n != name && !mt.mod_enabled(n) { changed.push(n.clone()); } mt.set(&format!("load_mod_{n}"), "true"); }
        mt.set(&format!("load_mod_{name}"), "true");
        missing = r.missing;
    } else {
        let snapshot: HashSet<String> = infos.iter().filter(|m| mt.mod_enabled(&m.name)).map(|m| m.name.clone()).collect();
        changed = dependents_of(&infos, name, &|n| snapshot.contains(n));
        for n in &changed { mt.set(&format!("load_mod_{n}"), "false"); }
        mt.set(&format!("load_mod_{name}"), "false");
    }
    let _ = mt.save();
    (changed, missing)
}

/// Switch a whole list of mods on or off; on pulls in what they need, off also switches off what needs them.
pub fn set_many(data: &Path, mt: &mut WorldMt, pick: &[String], on: bool) -> (Vec<String>, Vec<(String, String)>) {
    let infos = list_mods_info(data);
    let game = crate::worlds::game_mod_names(data, &mt.get("gameid").unwrap_or_default());
    let (mut pulled, mut missing) = (vec![], vec![]);
    for n in pick {
        if on {
            let r = resolve_enable(&infos, n, &game);
            for x in r.enable { mt.set(&format!("load_mod_{x}"), "true"); if !pick.contains(&x) && !pulled.contains(&x) { pulled.push(x); } }
            missing.extend(r.missing);
        } else { mt.set(&format!("load_mod_{n}"), "false"); }
    }
    if !on {
        for n in pick {
            let snapshot: HashSet<String> = infos.iter().filter(|m| mt.mod_enabled(&m.name)).map(|m| m.name.clone()).collect();
            for d in dependents_of(&infos, n, &|x| snapshot.contains(x)) { mt.set(&format!("load_mod_{d}"), "false"); }
        }
    }
    let _ = mt.save();
    (pulled, missing)
}

#[allow(dead_code)]
pub fn conf_version(dir: &Path) -> String { read_conf(&dir.join("mod.conf")).get("version").cloned().unwrap_or_default() }

#[cfg(test)]
mod tests {
    use super::*;
    fn mkmod(root: &Path, name: &str, deps: &str) {
        let d = root.join("mods").join(name);
        std::fs::create_dir_all(&d).unwrap();
        std::fs::write(d.join("mod.conf"), format!("name = {name}\ndepends = {deps}\n")).unwrap();
    }
    #[test]
    fn dependencies_follow_switches() {
        let data = std::env::temp_dir().join("destlauncher_tests").join("mods");
        let _ = std::fs::remove_dir_all(&data);
        std::fs::create_dir_all(data.join("worlds/w")).unwrap();
        std::fs::write(data.join("worlds/w/world.mt"), "gameid = destination\n").unwrap();
        mkmod(&data, "base", ""); mkmod(&data, "mid", "base"); mkmod(&data, "top", "mid, ghost, opt?");
        let mut mt = WorldMt::read(&data.join("worlds/w")).unwrap();
        let (changed, missing) = set_mod(&data, &mut mt, "top", true);
        assert_eq!(missing, vec![("top".to_string(), "ghost".to_string())]);
        assert!(changed.contains(&"mid".to_string()) && changed.contains(&"base".to_string()));
        assert!(mt.mod_enabled("base") && mt.mod_enabled("mid") && mt.mod_enabled("top"));
        let (changed, _) = set_mod(&data, &mut mt, "base", false);
        assert_eq!(changed.len(), 2);
        assert!(!mt.mod_enabled("mid") && !mt.mod_enabled("top") && !mt.mod_enabled("base"));
        let (pulled, _) = set_many(&data, &mut mt, &["top".to_string()], true);
        assert_eq!(pulled.len(), 2);
        // the file on disk keeps its other lines and has the switches
        let t = std::fs::read_to_string(data.join("worlds/w/world.mt")).unwrap();
        assert!(t.starts_with("gameid = destination\n") && t.contains("load_mod_top = true"));
    }
}
