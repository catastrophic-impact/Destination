//! Portable paths: everything the launcher keeps lives in "launcher-data" NEXT TO the launcher, never in ~/.config.
use std::path::{Path, PathBuf};

/// Folder of the launcher: LAUNCHER_HOME (tests, power users), else the AppImage's folder, else the folder of the executable.
pub fn launcher_dir() -> PathBuf {
    if let Some(h) = std::env::var_os("LAUNCHER_HOME") { return PathBuf::from(h); }
    if let Some(a) = std::env::var_os("APPIMAGE") {
        if let Some(p) = Path::new(&a).parent() { return p.to_path_buf(); }
    }
    std::env::current_exe().ok().and_then(|e| e.parent().map(|p| p.to_path_buf())).unwrap_or_else(|| PathBuf::from("."))
}

/// <launcher folder>/launcher-data, created. Err = a message for the user.
pub fn data_dir(base: &Path) -> Result<PathBuf, String> {
    let dir = base.join("launcher-data");
    std::fs::create_dir_all(&dir).map_err(|_| cant_write(&dir))?;
    let probe = dir.join(".write-test");
    std::fs::write(&probe, b"").map_err(|_| cant_write(&dir))?;
    let _ = std::fs::remove_file(probe);
    Ok(dir)
}

fn cant_write(dir: &Path) -> String {
    format!("The launcher keeps its settings next to itself and cannot write to:\n{}\n\nMove the launcher to a folder you can write to.", dir.display())
}
