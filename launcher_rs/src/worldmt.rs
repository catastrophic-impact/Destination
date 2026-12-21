//! world.mt and minetest.conf are kept line by line: only the keys we set are ever changed.
use std::path::{Path, PathBuf};

pub struct WorldMt { file: PathBuf, lines: Vec<String> }

impl WorldMt {
    pub fn read(world: &Path) -> std::io::Result<WorldMt> { Self::read_file(&world.join("world.mt")) }
    pub fn read_file(file: &Path) -> std::io::Result<WorldMt> {
        let t = std::fs::read_to_string(file)?;
        Ok(Self::from_text(file, &t))
    }
    /// Missing file = empty (a new minetest.conf).
    pub fn read_or_new(file: &Path) -> WorldMt {
        Self::read_file(file).unwrap_or(WorldMt { file: file.to_path_buf(), lines: vec![] })
    }
    fn from_text(file: &Path, t: &str) -> WorldMt {
        let mut lines: Vec<String> = t.lines().map(|l| l.to_string()).collect();
        if lines.last().map(|l| l.is_empty()).unwrap_or(false) { lines.pop(); }
        WorldMt { file: file.to_path_buf(), lines }
    }
    fn key_of(l: &str) -> Option<(&str, &str)> { l.split_once('=').map(|(k, v)| (k.trim(), v.trim())) }
    pub fn get(&self, key: &str) -> Option<String> {
        self.lines.iter().find_map(|l| Self::key_of(l).filter(|(k, _)| *k == key).map(|(_, v)| v.to_string()))
    }
    pub fn set(&mut self, key: &str, val: &str) {
        for l in self.lines.iter_mut() {
            if Self::key_of(l).map(|(k, _)| k == key).unwrap_or(false) { *l = format!("{key} = {val}"); return; }
        }
        self.lines.push(format!("{key} = {val}"));
    }
    pub fn mod_enabled(&self, name: &str) -> bool {
        matches!(self.get(&format!("load_mod_{name}")), Some(v) if v != "false" && !v.is_empty())
    }
    pub fn save(&self) -> std::io::Result<()> { std::fs::write(&self.file, self.lines.join("\n") + "\n") }
}
