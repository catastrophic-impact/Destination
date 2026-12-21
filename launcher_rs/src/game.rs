//! The project's own game (Destination) ships in the release folder: <launcher folder>/games/destination. Installed/updated from there; no network.
use crate::records::*;
use std::path::{Path, PathBuf};

pub const ID: &str = "destination";
const KEY: &str = "games/destination";

pub fn source_dir(base: &Path) -> PathBuf { base.join("games").join(ID) }

#[derive(Clone, Debug, PartialEq)]
pub enum State { New, Current, Update, Modified }
#[derive(Clone, Debug)]
pub struct Status { pub available: bool, pub title: String, pub description: String, pub state: State, pub why: String }

pub fn status(base: &Path, data: &Path) -> Status {
    let src = source_dir(base);
    if !src.join("game.conf").exists() { return Status { available: false, title: String::new(), description: String::new(), state: State::New, why: String::new() }; }
    let c = read_conf(&src.join("game.conf"));
    let mut st = Status { available: true, title: c.get("title").cloned().unwrap_or("Destination".into()), description: c.get("description").cloned().unwrap_or_default(), state: State::New, why: String::new() };
    let dst = data.join("games").join(ID);
    let have = hash_dir(&dst);
    if have.is_empty() { return st; }
    let rec = load_records(data);
    if have == hash_dir(&src) { st.state = State::Current; }
    else if rec.get(KEY).and_then(|r| r["hash"].as_str()) == Some(have.as_str()) { st.state = State::Update; }
    else { st.state = State::Modified; st.why = if rec.contains_key(KEY) { "changed on disk since the launcher installed it".into() } else { "not installed by the launcher".into() }; }
    st
}

/// Installs or updates the game. A copy changed by hand is only replaced with force.
pub fn install(base: &Path, data: &Path, force: bool) -> Result<State, String> {
    let st = status(base, data);
    if !st.available { return Err(format!("No game found next to the launcher (expected {}).", source_dir(base).display())); }
    if st.state == State::Current { return Ok(State::Current); }
    if st.state == State::Modified && !force { return Err(format!("Destination: {}; not overwritten.", st.why)); }
    let dst = data.join("games").join(ID);
    std::fs::create_dir_all(data.join("games")).map_err(|e| e.to_string())?;
    sync_tree(&source_dir(base), &dst).map_err(|e| e.to_string())?;
    let mut rec = load_records(data);
    rec.insert(KEY.into(), serde_json::json!({ "source": "release", "hash": hash_dir(&dst), "time": crate::worlds::now_iso() }));
    save_records(data, &rec).map_err(|e| e.to_string())?;
    Ok(State::New)
}

/// One-time migration from the old game id "minecloned": folder, install record and the gameid line of every world.
pub fn migrate_legacy(data: &Path) {
    let (old, new) = (data.join("games/minecloned"), data.join("games").join(ID));
    if !old.exists() || new.exists() || std::fs::rename(&old, &new).is_err() { return; }
    let mut rec = load_records(data);
    if let Some(r) = rec.remove("games/minecloned") { rec.insert(KEY.into(), r); let _ = save_records(data, &rec); }
    if let Ok(rd) = std::fs::read_dir(data.join("worlds")) {
        for w in rd.flatten() {
            if let Ok(mut mt) = crate::worldmt::WorldMt::read(&w.path()) { if mt.get("gameid").as_deref() == Some("minecloned") { mt.set("gameid", ID); let _ = mt.save(); } }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn install_update_modified() {
        let root = std::env::temp_dir().join("destlauncher_tests").join("gameinst");
        let _ = std::fs::remove_dir_all(&root);
        let (base, data) = (root.join("release"), root.join("data"));
        let src = source_dir(&base);
        std::fs::create_dir_all(src.join("mods/a")).unwrap();
        std::fs::create_dir_all(&data).unwrap();
        assert!(!status(&base, &data).available);
        assert!(install(&root.join("nothing"), &data, false).is_err()); // no game next to the launcher
        std::fs::write(src.join("game.conf"), "title = Destination\ndescription = test\n").unwrap();
        std::fs::write(src.join("mods/a/init.lua"), "v1").unwrap();
        let st = status(&base, &data);
        assert!(st.available && st.state == State::New && st.title == "Destination");
        assert_eq!(install(&base, &data, false), Ok(State::New));
        assert_eq!(std::fs::read_to_string(data.join("games/destination/mods/a/init.lua")).unwrap(), "v1");
        assert_eq!(status(&base, &data).state, State::Current);
        assert_eq!(install(&base, &data, false), Ok(State::Current));
        std::fs::write(src.join("mods/a/init.lua"), "v2").unwrap(); // release changed
        assert_eq!(status(&base, &data).state, State::Update);
        assert_eq!(install(&base, &data, false), Ok(State::New));
        assert_eq!(std::fs::read_to_string(data.join("games/destination/mods/a/init.lua")).unwrap(), "v2");
        std::fs::write(data.join("games/destination/mods/a/init.lua"), "hand edit").unwrap(); // user edit
        std::fs::write(src.join("mods/a/init.lua"), "v3").unwrap();
        assert_eq!(status(&base, &data).state, State::Modified);
        assert!(install(&base, &data, false).is_err());
        assert_eq!(std::fs::read_to_string(data.join("games/destination/mods/a/init.lua")).unwrap(), "hand edit");
        assert_eq!(install(&base, &data, true), Ok(State::New)); // force
        assert_eq!(std::fs::read_to_string(data.join("games/destination/mods/a/init.lua")).unwrap(), "v3");
        assert_eq!(status(&base, &data).state, State::Current);
    }
}
