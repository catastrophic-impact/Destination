//! Folders the launcher manages (music, skins, capes): all in the Luanti data folder, shared by every world.
use std::path::{Path, PathBuf};

pub struct Folder { pub id: &'static str, pub label: &'static str, pub hint: &'static str, pub rel: &'static str, pub groups: bool, pub ext: &'static str }
pub const FOLDERS: [Folder; 3] = [
    Folder { id: "music", label: "Wave Matrix music", hint: ".ogg files or folders (a folder = a group)", rel: "mods/wm_music", groups: true, ext: ".ogg" },
    Folder { id: "skins", label: "Skins", hint: ".png skins (64x64 or 64x32; HD ones are reduced)", rel: "skindependence/skins", groups: false, ext: ".png" },
    Folder { id: "capes", label: "Capes", hint: ".png capes (64x32; HD ones are reduced)", rel: "skindependence/capes", groups: false, ext: ".png" },
];

pub fn path(data: &Path, f: &Folder) -> PathBuf { f.rel.split('/').fold(data.to_path_buf(), |p, s| p.join(s)) }

/// The music folder must be a loadable mod (Luanti mods can only read their own folder).
pub fn ensure(data: &Path, f: &Folder) -> PathBuf {
    let dir = path(data, f);
    let _ = std::fs::create_dir_all(&dir);
    if f.id == "music" {
        if !dir.join("mod.conf").exists() { let _ = std::fs::write(dir.join("mod.conf"), "name = wm_music\ndescription = Music folder for Wave Matrix (managed by the launcher)\n"); }
        if !dir.join("init.lua").exists() { let _ = std::fs::write(dir.join("init.lua"), "-- data only: music files for wavematrix\n"); }
    }
    dir
}
fn ok_ext(f: &Folder, name: &str) -> bool { name.to_lowercase().ends_with(f.ext) }

pub fn list(data: &Path, f: &Folder) -> Vec<String> {
    let mut out = vec![];
    fn walk(dir: &Path, rel: &str, depth: u32, f: &Folder, out: &mut Vec<String>) {
        let Ok(rd) = std::fs::read_dir(dir) else { return };
        for e in rd.flatten() {
            let n = e.file_name().to_string_lossy().to_string();
            let r = if rel.is_empty() { n.clone() } else { format!("{rel}/{n}") };
            let p = e.path();
            if p.is_file() && ok_ext(f, &n) { out.push(r); }
            else if p.is_dir() && f.groups && depth < 3 && !n.starts_with('.') { walk(&p, &r, depth + 1, f, out); }
        }
    }
    walk(&path(data, f), "", 0, f, &mut out);
    out.sort_by_key(|s| s.to_lowercase());
    out
}

/// from = files and/or folders. Plain folders contribute their files; with groups a folder keeps its name as a subfolder. Returns (copied, skipped).
pub fn add(data: &Path, f: &Folder, from: &[PathBuf]) -> (u32, u32) {
    let dst = ensure(data, f);
    let (mut copied, mut skipped) = (0, 0);
    fn copy_dir(src: &Path, to: &Path, depth: u32, f: &Folder, c: &mut u32, s: &mut u32) {
        let Ok(rd) = std::fs::read_dir(src) else { return };
        for e in rd.flatten() {
            let p = e.path();
            let n = e.file_name().to_string_lossy().to_string();
            if p.is_file() { if ok_ext(f, &n) { let _ = std::fs::create_dir_all(to); if std::fs::copy(&p, to.join(&n)).is_ok() { *c += 1; } } else { *s += 1; } }
            else if p.is_dir() && f.groups && depth < 3 { copy_dir(&p, &to.join(&n), depth + 1, f, c, s); }
        }
    }
    for p in from {
        let n = p.file_name().map(|n| n.to_string_lossy().to_string()).unwrap_or_default();
        if p.is_dir() { copy_dir(p, &if f.groups { dst.join(&n) } else { dst.clone() }, if f.groups { 1 } else { 3 }, f, &mut copied, &mut skipped); }
        else if ok_ext(f, &n) { if std::fs::copy(p, dst.join(&n)).is_ok() { copied += 1; } } else { skipped += 1; }
    }
    (copied, skipped)
}

pub fn remove(data: &Path, f: &Folder, name: &str) -> Result<(), String> {
    let root = path(data, f);
    if name.split('/').any(|p| p == ".." || p.is_empty()) || name.starts_with('/') || (!f.groups && name.contains('/')) { return Err("bad file name".into()); }
    let full = root.join(name);
    let _ = std::fs::remove_file(&full);
    if f.groups { // drop group folders that became empty
        let mut d = full.parent().map(|p| p.to_path_buf());
        while let Some(dir) = d { if dir == root || !dir.starts_with(&root) || std::fs::remove_dir(&dir).is_err() { break; } d = dir.parent().map(|p| p.to_path_buf()); }
    }
    Ok(())
}
