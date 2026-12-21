//! Finds OUR Luanti (<launcher folder>/luanti, run-in-place: its folder is also the data folder) and the processes running it.
use std::path::{Path, PathBuf};

#[derive(Clone, Debug)]
pub struct Install { pub bin: PathBuf, pub data_dir: PathBuf }

fn is_exe(p: &Path) -> bool {
    use std::os::unix::fs::PermissionsExt;
    std::fs::metadata(p).map(|m| m.is_file() && m.permissions().mode() & 0o111 != 0).unwrap_or(false)
}

/// LAUNCHER_ENGINE overrides the folder (development, tests).
pub fn detect(launcher_dir: &Path) -> Option<Install> {
    let dir = std::env::var_os("LAUNCHER_ENGINE").map(PathBuf::from).unwrap_or_else(|| launcher_dir.join("luanti"));
    let bin = dir.join("bin").join("luanti");
    if is_exe(&bin) { Some(Install { bin, data_dir: dir }) } else { None }
}

/// (pid, world path; "" = main menu) of every process of this engine, read from /proc.
pub fn running(inst: &Install) -> Vec<(u32, String)> {
    let mut out = vec![];
    let Ok(rd) = std::fs::read_dir("/proc") else { return out };
    for e in rd.flatten() {
        let Ok(pid) = e.file_name().to_string_lossy().parse::<u32>() else { continue };
        let Ok(raw) = std::fs::read(format!("/proc/{pid}/cmdline")) else { continue };
        let args: Vec<String> = raw.split(|b| *b == 0).map(|a| String::from_utf8_lossy(a).to_string()).collect();
        if args.first().map(|a| Path::new(a)) != Some(inst.bin.as_path()) { continue; }
        let world = args.iter().position(|a| a == "--world").and_then(|i| args.get(i + 1)).cloned().unwrap_or_default();
        out.push((pid, world));
    }
    out
}
