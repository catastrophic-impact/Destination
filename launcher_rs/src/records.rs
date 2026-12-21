//! What the launcher installed (records), folder hashes, tree copy, key=value conf reading.
use serde_json::{Map, Value};
use sha2::{Digest, Sha256};
use std::path::Path;

const RECORDS: &str = ".launcher-installed.json"; // lives in <data>/mods

pub fn load_records(data: &Path) -> Map<String, Value> {
    std::fs::read_to_string(data.join("mods").join(RECORDS)).ok()
        .and_then(|t| serde_json::from_str::<Value>(&t).ok()).and_then(|v| v.as_object().cloned()).unwrap_or_default()
}
pub fn save_records(data: &Path, rec: &Map<String, Value>) -> std::io::Result<()> {
    std::fs::create_dir_all(data.join("mods"))?;
    std::fs::write(data.join("mods").join(RECORDS), serde_json::to_string_pretty(&Value::Object(rec.clone())).unwrap())
}

/// sha256 over every file (relative path, size, bytes) in a stable order; "" when the folder has no files.
/// (Same recipe as the Electron launcher, so existing install records stay valid.)
pub fn hash_dir(dir: &Path) -> String {
    let mut h = Sha256::new();
    let mut any = false;
    fn walk(d: &Path, rel: &str, h: &mut Sha256, any: &mut bool) {
        let Ok(rd) = std::fs::read_dir(d) else { return };
        let mut ents: Vec<_> = rd.flatten().collect();
        ents.sort_by(|a, b| a.file_name().as_encoded_bytes().cmp(b.file_name().as_encoded_bytes()));
        for e in ents {
            let name = e.file_name().to_string_lossy().to_string();
            let r = if rel.is_empty() { name.clone() } else { format!("{rel}/{name}") };
            let Ok(ft) = std::fs::metadata(e.path()) else { continue };
            if ft.is_dir() { walk(&e.path(), &r, h, any); }
            else if ft.is_file() {
                let Ok(data) = std::fs::read(e.path()) else { continue };
                h.update(format!("{r}\0{}\0", data.len()).as_bytes()); h.update(&data); *any = true;
            }
        }
    }
    walk(dir, "", &mut h, &mut any);
    if any { h.finalize().iter().map(|b| format!("{b:02x}")).collect() } else { String::new() }
}

/// Mirrors src into dst (dst is replaced).
pub fn sync_tree(src: &Path, dst: &Path) -> std::io::Result<()> {
    if dst.exists() { std::fs::remove_dir_all(dst)?; }
    copy_tree(src, dst)
}
fn copy_tree(src: &Path, dst: &Path) -> std::io::Result<()> {
    std::fs::create_dir_all(dst)?;
    for e in std::fs::read_dir(src)?.flatten() {
        let to = dst.join(e.file_name());
        if std::fs::metadata(e.path())?.is_dir() { copy_tree(&e.path(), &to)?; } else { std::fs::copy(e.path(), to)?; }
    }
    Ok(())
}

pub fn read_conf(file: &Path) -> std::collections::HashMap<String, String> {
    let mut out = std::collections::HashMap::new();
    let Ok(t) = std::fs::read_to_string(file) else { return out };
    for l in t.lines() {
        if l.trim_start().starts_with('#') { continue; }
        if let Some((k, v)) = l.split_once('=') { out.insert(k.trim().to_string(), v.trim().to_string()); }
    }
    out
}
