//! Zip reading with the same safety rules as the Electron launcher: no absolute paths, no "..", no backslashes, no links.
use std::io::Read;

pub struct Entry { pub name: String, pub data: Vec<u8> }

fn clean_name(raw: &str) -> Result<String, String> {
    let n = raw.trim_end_matches('/');
    if n.is_empty() || n.starts_with('/') || n.contains('\\') || n.contains('\0') || n.split('/').any(|p| p == ".." || p.is_empty()) {
        return Err(format!("Unsafe path in archive: {raw}"));
    }
    Ok(n.to_string())
}

pub fn read_zip(buf: &[u8], max_file: u64, max_total: u64) -> Result<Vec<Entry>, String> {
    let mut z = zip::ZipArchive::new(std::io::Cursor::new(buf)).map_err(|_| "Not a zip file".to_string())?;
    let (mut out, mut total) = (vec![], 0u64);
    for i in 0..z.len() {
        let mut f = z.by_index(i).map_err(|e| e.to_string())?;
        let raw = f.name().to_string();
        if f.is_dir() { continue; }
        if let Some(m) = f.unix_mode() { if m & 0o170000 == 0o120000 { return Err(format!("Archive contains a link: {raw}")); } }
        if f.size() > max_file { return Err(format!("File too large in archive: {raw}")); }
        let name = clean_name(&raw)?;
        let mut data = Vec::with_capacity(f.size() as usize);
        (&mut f).take(max_file + 1).read_to_end(&mut data).map_err(|e| e.to_string())?;
        total += data.len() as u64;
        if total > max_total { return Err("Archive is too large".into()); }
        out.push(Entry { name, data });
    }
    Ok(out)
}

/// Writes entries (rel path, data) under dest; every path must stay inside dest.
pub fn write_entries(dest: &std::path::Path, items: &[(String, Vec<u8>)]) -> Result<(), String> {
    for (rel, data) in items {
        if rel.split('/').any(|p| p == ".." || p.is_empty()) || rel.starts_with('/') { return Err(format!("Unsafe path: {rel}")); }
        let full = dest.join(rel);
        std::fs::create_dir_all(full.parent().unwrap()).map_err(|e| e.to_string())?;
        std::fs::write(&full, data).map_err(|e| e.to_string())?;
    }
    Ok(())
}
