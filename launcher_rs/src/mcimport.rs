//! Import music from a Minecraft the player owns (their own computer, on their request) into the Wave Matrix music folder.
//! Nothing from Minecraft is shipped or downloaded: this only COPIES files from the player's installed assets folder
//! (<assets>/indexes/<n>.json maps sound names to <assets>/objects/<hh>/<hash>) into <wm_music>/<group>/<name>.ogg.
use serde_json::Value;
use std::path::{Path, PathBuf};

pub struct Group { pub id: &'static str, pub label: &'static str, pub on: bool, pub files: Vec<(String, PathBuf, u64)>, pub bytes: u64 }
const GROUPS: [(&str, &str, bool, &str); 5] = [
    ("nether", "Minecraft - Nether", true, "minecraft/sounds/music/game/nether/"),
    ("end", "Minecraft - End", true, "minecraft/sounds/music/game/end/"),
    ("overworld", "Minecraft - Overworld", true, "minecraft/sounds/music/game/"),
    ("menu", "Minecraft - Menu", true, "minecraft/sounds/music/menu/"),
    ("discs", "Minecraft - Discs", false, "minecraft/sounds/records/"),
];

fn is_assets(d: &Path) -> bool { d.join("indexes").is_dir() && d.join("objects").is_dir() }
pub fn resolve_assets(dir: &Path) -> Option<PathBuf> { [dir.to_path_buf(), dir.join("assets")].into_iter().find(|c| is_assets(c)) }

/// Where a Minecraft launcher keeps its assets on Linux.
pub fn find_assets() -> Vec<PathBuf> {
    let Some(home) = std::env::var_os("HOME").map(PathBuf::from) else { return vec![] };
    [".minecraft/assets", ".local/share/PrismLauncher/assets", ".local/share/PolyMC/assets", ".local/share/multimc/assets",
     ".var/app/org.prismlauncher.PrismLauncher/data/PrismLauncher/assets", ".var/app/org.polymc.PolyMC/data/PolyMC/assets",
     ".var/app/com.mojang.Minecraft/.minecraft/assets", ".local/share/ATLauncher/assets"].iter().map(|r| home.join(r)).filter(|p| is_assets(p)).collect()
}

/// The index that has the most music entries (a launcher keeps one per Minecraft version).
fn read_index(assets: &Path) -> Option<serde_json::Map<String, Value>> {
    let mut best: Option<(usize, serde_json::Map<String, Value>)> = None;
    for e in std::fs::read_dir(assets.join("indexes")).ok()?.flatten() {
        if !e.file_name().to_string_lossy().ends_with(".json") { continue; }
        let Some(j) = std::fs::read_to_string(e.path()).ok().and_then(|t| serde_json::from_str::<Value>(&t).ok()) else { continue };
        let Some(objs) = j["objects"].as_object() else { continue };
        let score = objs.keys().filter(|k| k.starts_with("minecraft/sounds/music/") || k.starts_with("minecraft/sounds/records/")).count();
        if best.as_ref().map(|b| score > b.0).unwrap_or(true) { best = Some((score, objs.clone())); }
    }
    best.filter(|b| b.0 > 0).map(|b| b.1)
}

/// Groups of the music files that really exist on disk.
pub fn plan(assets: &Path) -> Vec<Group> {
    let Some(objs) = read_index(assets) else { return vec![] };
    let mut groups: Vec<Group> = GROUPS.iter().map(|g| Group { id: g.0, label: g.1, on: g.2, files: vec![], bytes: 0 }).collect();
    let mut keys: Vec<&String> = objs.keys().collect();
    keys.sort();
    for key in keys {
        if !key.ends_with(".ogg") || key.contains("..") { continue; }
        let Some(gi) = GROUPS.iter().position(|g| key.starts_with(g.3)) else { continue };
        let o = &objs[key];
        let Some(hash) = o["hash"].as_str().filter(|h| h.len() == 40 && h.chars().all(|c| c.is_ascii_hexdigit() && !c.is_ascii_uppercase())) else { continue };
        let src = assets.join("objects").join(&hash[..2]).join(hash);
        if !src.exists() { continue; }
        let size = o["size"].as_u64().unwrap_or(0);
        groups[gi].files.push((key.rsplit('/').next().unwrap().to_string(), src, size));
        groups[gi].bytes += size;
    }
    for g in groups.iter_mut() { // names must be unique inside a group: later ones get a number
        let mut seen: std::collections::HashMap<String, u32> = Default::default();
        for f in g.files.iter_mut() {
            let n = seen.entry(f.0.clone()).or_insert(0);
            *n += 1;
            if *n > 1 { f.0 = f.0.replace(".ogg", &format!(" ({}).ogg", *n)); }
        }
    }
    groups.retain(|g| !g.files.is_empty());
    groups
}

fn is_ogg(f: &Path) -> bool { use std::io::Read; let mut b = [0u8; 4]; std::fs::File::open(f).and_then(|mut x| x.read_exact(&mut b)).is_ok() && &b == b"OggS" }

/// Copies the chosen groups into dest. Existing files of the same size are kept. Returns (copied, skipped, bad).
pub fn import(assets: &Path, dest: &Path, ids: &[String]) -> (u32, u32, u32) {
    let (mut copied, mut skipped, mut bad) = (0, 0, 0);
    for g in plan(assets) {
        if !ids.iter().any(|i| i == g.id) { continue; }
        let dir = dest.join(g.label);
        let _ = std::fs::create_dir_all(&dir);
        for (name, src, _) in g.files {
            let dst = dir.join(name);
            if !is_ogg(&src) { bad += 1; continue; }
            if std::fs::metadata(&dst).ok().map(|m| m.len()) == std::fs::metadata(&src).ok().map(|m| m.len()) && dst.exists() { skipped += 1; continue; }
            if std::fs::copy(&src, &dst).is_ok() { copied += 1; }
        }
    }
    (copied, skipped, bad)
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn plan_and_import_fake_assets() {
        let root = std::env::temp_dir().join("destlauncher_tests").join("mcimport");
        let _ = std::fs::remove_dir_all(&root);
        let assets = root.join("assets");
        std::fs::create_dir_all(assets.join("indexes")).unwrap();
        let mut objs = serde_json::Map::new();
        let mut add = |key: &str, hash: &str, body: &[u8]| {
            std::fs::create_dir_all(assets.join("objects").join(&hash[..2])).unwrap();
            std::fs::write(assets.join("objects").join(&hash[..2]).join(hash), body).unwrap();
            objs.insert(key.into(), serde_json::json!({ "hash": hash, "size": body.len() }));
        };
        let h = |c: char| c.to_string().repeat(40);
        add("minecraft/sounds/music/game/nether/rubedo.ogg", &h('a'), b"OggS-nether");
        add("minecraft/sounds/music/game/calm1.ogg", &h('b'), b"OggS-calm");
        add("minecraft/sounds/music/menu/menu1.ogg", &h('c'), b"OggS-menu");
        add("minecraft/sounds/records/cat.ogg", &h('d'), b"OggS-disc");
        add("minecraft/sounds/music/game/fake.ogg", &h('e'), b"RIFFnotogg"); // not an ogg: counted bad
        objs.insert("minecraft/sounds/music/game/missing.ogg".into(), serde_json::json!({ "hash": h('f'), "size": 1 })); // file absent
        objs.insert("minecraft/sounds/music/game/../evil.ogg".into(), serde_json::json!({ "hash": h('a'), "size": 1 }));
        objs.insert("minecraft/sounds/music/game/upper.ogg".into(), serde_json::json!({ "hash": "A".repeat(40), "size": 1 }));
        std::fs::write(assets.join("indexes").join("12.json"), serde_json::json!({ "objects": objs }).to_string()).unwrap();
        assert_eq!(resolve_assets(&root).as_deref(), Some(assets.as_path())); // parent folder works too
        let groups = plan(&assets);
        let ids: Vec<&str> = groups.iter().map(|g| g.id).collect();
        assert_eq!(ids, ["nether", "overworld", "menu", "discs"]);
        let dest = root.join("wm_music");
        let r = import(&assets, &dest, &["nether".into(), "overworld".into(), "menu".into()]);
        assert_eq!(r, (3, 0, 1), "copied, skipped, bad"); // nether, calm1, menu1 copied; fake.ogg bad; discs not chosen
        assert!(dest.join("Minecraft - Nether/rubedo.ogg").exists() && dest.join("Minecraft - Overworld/calm1.ogg").exists());
        assert!(!dest.join("Minecraft - Discs").exists());
        assert_eq!(import(&assets, &dest, &["nether".into(), "overworld".into(), "menu".into()]), (0, 3, 1)); // second run keeps files
    }
}
