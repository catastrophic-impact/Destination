//! ContentDB (https://content.luanti.org) browse / install / update. Public read API, no login; network only on button presses.
use crate::archive;
use crate::filter::blocked_by;
use crate::net;
use crate::records::*;
use serde_json::{json, Value};
use sha2::{Digest, Sha256};
use std::path::Path;
use std::time::Duration;

pub const BASE: &str = "https://content.luanti.org";
pub fn type_dir(t: &str) -> Option<&'static str> { match t { "mod" => Some("mods"), "game" => Some("games"), "txp" => Some("textures"), _ => None } }
fn name_ok(s: &str) -> bool { (1..=80).contains(&s.len()) && s.chars().all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-') }

#[derive(Clone, Debug)]
pub struct Item { pub author: String, pub name: String, pub title: String, pub description: String, pub kind: String, pub thumb_url: String }

pub fn reachable() -> bool {
    net::buffer(&format!("{BASE}/api/packages/?limit=1"), 1 << 20, Duration::from_secs(6)).is_ok()
}

pub fn search(q: &str, kind: &str) -> Result<Vec<Item>, String> {
    if type_dir(kind).is_none() { return Err("Unknown package type".into()); }
    let q: String = q.chars().take(100).collect();
    let enc: String = q.bytes().map(|b| if b.is_ascii_alphanumeric() || b"-_.~".contains(&b) { (b as char).to_string() } else { format!("%{b:02X}") }).collect();
    let list = net::json(&format!("{BASE}/api/packages/?type={kind}&limit=40&q={enc}"))?;
    let s = |p: &Value, k: &str| p[k].as_str().unwrap_or("").to_string();
    Ok(list.as_array().cloned().unwrap_or_default().iter().filter_map(|p| {
        let it = Item { author: s(p, "author"), name: s(p, "name"), title: { let t = s(p, "title"); if t.is_empty() { s(p, "name") } else { t } },
            description: s(p, "short_description"), kind: s(p, "type"), thumb_url: s(p, "thumbnail") };
        if !name_ok(&it.author) || !name_ok(&it.name) || type_dir(&it.kind).is_none() { return None; }
        let tags: Vec<String> = p["tags"].as_array().map(|a| a.iter().map(|t| t.as_str().unwrap_or("").to_string()).collect()).unwrap_or_default();
        let mut parts: Vec<&str> = vec![&it.name, &it.title, &it.description];
        parts.extend(tags.iter().map(|t| t.as_str()));
        if blocked_by(&parts).is_empty() { Some(it) } else { None }
    }).collect())
}

/// A preview picture: only content.luanti.org, at most 400 KB, decoded to RGBA and reduced to fit 220x100.
/// ContentDB answers "HTTP 429" (too many requests) when many pictures are asked for at once: wait and try again.
pub fn thumbnail(url: &str) -> Option<(u32, u32, Vec<u8>)> {
    let ok = url.strip_prefix("https://").map(|r| r.starts_with("content.luanti.org/") || r.starts_with("cdn.content.luanti.org/")).unwrap_or(false);
    if !ok { return None; }
    let mut b = None;
    for attempt in 0..6u64 {
        match net::buffer(url, 400 * 1024, Duration::from_secs(15)) {
            Ok(x) => { b = Some(x); break; }
            Err(e) if e == "HTTP 429" => std::thread::sleep(Duration::from_millis(1200 * (attempt + 1))),
            Err(_) => return None,
        }
    }
    let img = image::load_from_memory(&b?).ok()?.thumbnail(220, 100).to_rgba8();
    Some((img.width(), img.height(), img.into_raw()))
}

/// Fetches the pictures of a result list with a few workers (not all at once: that is what ContentDB rate-limits).
/// `alive` is asked before every picture (false = a newer search replaced this one); `got(index, w, h, rgba)` gets each finished picture.
pub fn fetch_thumbs(list: Vec<(usize, String)>, alive: std::sync::Arc<dyn Fn() -> bool + Send + Sync>, got: std::sync::Arc<dyn Fn(usize, u32, u32, Vec<u8>) + Send + Sync>) -> Vec<std::thread::JoinHandle<()>> {
    let queue = std::sync::Arc::new(std::sync::Mutex::new(list.into_iter().collect::<std::collections::VecDeque<_>>()));
    (0..4).map(|_| {
        let (q, alive, got) = (queue.clone(), alive.clone(), got.clone());
        std::thread::spawn(move || loop {
            let Some((i, url)) = q.lock().unwrap().pop_front() else { return };
            if !alive() { return; }
            if let Some((w, h, px)) = thumbnail(&url) { got(i, w, h, px); }
        })
    }).collect()
}

pub struct Release { pub id: i64, pub title: String, pub url: String, pub sha256: String }
fn latest_release(author: &str, name: &str) -> Result<Release, String> {
    let rels = net::json(&format!("{BASE}/api/packages/{author}/{name}/releases/"))?;
    let r = rels.as_array().and_then(|a| a.first()).ok_or(format!("{author}/{name} has no releases"))?;
    let id = r["id"].as_i64().unwrap_or(0);
    let title = r["title"].as_str().or(r["name"].as_str()).map(String::from).unwrap_or(id.to_string());
    Ok(Release { id, title, url: r["url"].as_str().unwrap_or("").into(), sha256: r["sha256"].as_str().unwrap_or("").into() })
}

/// Strip one shared top folder; the package root is where mod.conf / modpack.conf / game.conf / texture_pack.conf sits.
fn package_items(entries: Vec<archive::Entry>) -> Result<Vec<(String, Vec<u8>)>, String> {
    const CONFS: [&str; 4] = ["mod.conf", "modpack.conf", "game.conf", "texture_pack.conf"];
    let tops: std::collections::HashSet<&str> = entries.iter().map(|e| e.name.split('/').next().unwrap()).collect();
    let nested = tops.len() == 1 && entries.iter().all(|e| e.name.contains('/'));
    let items: Vec<(String, Vec<u8>)> = entries.into_iter().map(|e| (if nested { e.name.split('/').skip(1).collect::<Vec<_>>().join("/") } else { e.name }, e.data)).collect();
    if !items.iter().any(|(r, _)| CONFS.iter().any(|c| r == c || r.ends_with(&format!("/{c}")))) { return Err("Not a Luanti package (no mod.conf, game.conf or texture_pack.conf)".into()); }
    Ok(items)
}

pub struct Installed { pub name: String, pub version: String, pub missing: Vec<String> }

pub fn install(data: &Path, author: &str, name: &str, kind: &str, force: bool) -> Result<Installed, String> {
    let dir = type_dir(kind).filter(|_| name_ok(author) && name_ok(name)).ok_or("Bad package")?;
    if !blocked_by(&[name]).is_empty() { return Err("This package is blocked by the family friendly filter.".into()); }
    let key = format!("{dir}/{name}");
    let target = data.join(dir).join(name);
    let mut rec = load_records(data);
    let have = hash_dir(&target);
    if !have.is_empty() {
        let r = rec.get(&key);
        if !r.map(|r| r["source"] == "contentdb" && r["author"] == author).unwrap_or(false) { return Err(format!("{name}: a folder with this name exists that was not installed from this ContentDB package.")); }
        if r.unwrap()["hash"].as_str() != Some(&have) && !force { return Err(format!("{name}: modified locally; not overwritten.")); }
    }
    let rel = latest_release(author, name)?;
    let host = rel.url.strip_prefix("https://").and_then(|r| r.split('/').next()).unwrap_or("");
    if !(host == "content.luanti.org" || host.ends_with(".content.luanti.org")) { return Err(format!("Unexpected download host: {host}")); }
    let buf = net::buffer(&rel.url, 300 * 1024 * 1024, Duration::from_secs(120))?;
    if !rel.sha256.is_empty() { let h: String = Sha256::digest(&buf).iter().map(|b| format!("{b:02x}")).collect(); if h != rel.sha256 { return Err("Download checksum does not match ContentDB.".into()); } }
    let items = package_items(archive::read_zip(&buf, 512 << 20, 1 << 30)?)?;
    let tmp = data.join(dir).join(format!("{name}.launcher-tmp"));
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(data.join(dir)).map_err(|e| e.to_string())?;
    let r = archive::write_entries(&tmp, &items).and_then(|_| { let _ = std::fs::remove_dir_all(&target); std::fs::rename(&tmp, &target).map_err(|e| e.to_string()) });
    let _ = std::fs::remove_dir_all(&tmp);
    r?;
    rec.insert(key, json!({ "source": "contentdb", "author": author, "name": name, "type": kind, "release": rel.id, "version": rel.title, "hash": hash_dir(&target), "time": crate::worlds::now_iso() }));
    save_records(data, &rec).map_err(|e| e.to_string())?;
    Ok(Installed { name: name.into(), version: rel.title, missing: if kind == "mod" { missing_deps(data, name) } else { vec![] } })
}

#[derive(Clone, Debug)]
pub struct Inst { pub author: String, pub name: String, pub kind: String, pub release: i64, pub version: String, pub modified: bool }
pub fn installed(data: &Path) -> Vec<Inst> {
    let mut v: Vec<Inst> = load_records(data).values().filter(|r| r["source"] == "contentdb").filter_map(|r| {
        let kind = r["type"].as_str()?.to_string();
        let name = r["name"].as_str()?.to_string();
        let modified = hash_dir(&data.join(type_dir(&kind)?).join(&name)) != r["hash"].as_str().unwrap_or("");
        Some(Inst { author: r["author"].as_str()?.into(), name, kind, release: r["release"].as_i64().unwrap_or(0), version: r["version"].as_str().unwrap_or("").into(), modified })
    }).collect();
    v.sort_by(|a, b| a.name.cmp(&b.name));
    v
}
/// (name, kind, latest title, update available) or an error text per package: one request each.
pub fn check_updates(data: &Path) -> Vec<(String, String, Result<(String, bool), String>)> {
    installed(data).into_iter().map(|p| { let r = latest_release(&p.author, &p.name).map(|r| (r.title, r.id != p.release)); (p.name, p.kind, r) }).collect()
}
/// Hard dependencies of an installed mod that nothing provides (not in <data>/mods, not in any game).
pub fn missing_deps(data: &Path, name: &str) -> Vec<String> {
    let infos = crate::mods::list_mods_info(data);
    let mut have: std::collections::HashSet<String> = infos.iter().map(|m| m.name.clone()).collect();
    for g in crate::worlds::list_games(data) { have.extend(crate::worlds::game_mod_names(data, &g.id)); }
    infos.iter().find(|m| m.name == name).map(|m| m.depends.iter().filter(|d| !have.contains(*d)).cloned().collect()).unwrap_or_default()
}

/// Removes something the launcher installed (it must have a record). A folder changed since install needs force.
pub fn uninstall(data: &Path, key: &str, force: bool) -> Result<String, String> {
    let (dir, name) = key.split_once('/').ok_or("Bad package key")?;
    if !["mods", "games", "textures"].contains(&dir) || !name_ok(name) { return Err("Bad package key".into()); }
    let mut rec = load_records(data);
    let r = rec.get(key).ok_or(format!("{name}: not installed by this launcher, so it is not removed here."))?;
    let p = data.join(dir).join(name);
    let have = hash_dir(&p);
    if !have.is_empty() && Some(have.as_str()) != r["hash"].as_str() && !force { return Err(format!("{name}: modified locally; not removed.")); }
    let _ = std::fs::remove_dir_all(&p);
    rec.remove(key);
    save_records(data, &rec).map_err(|e| e.to_string())?;
    Ok(name.into())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;
    fn zip_of(files: &[(&str, &str)]) -> Vec<u8> {
        let mut w = zip::ZipWriter::new(std::io::Cursor::new(vec![]));
        for (n, d) in files { w.start_file(*n, zip::write::SimpleFileOptions::default()).unwrap(); w.write_all(d.as_bytes()).unwrap(); }
        w.finish().unwrap().into_inner()
    }
    #[test]
    fn package_root_and_safety() {
        let z = zip_of(&[("mymod-master/mod.conf", "name = mymod"), ("mymod-master/init.lua", "x")]);
        let items = package_items(archive::read_zip(&z, 1 << 20, 1 << 24).unwrap()).unwrap();
        assert!(items.iter().any(|(r, _)| r == "mod.conf") && items.iter().any(|(r, _)| r == "init.lua"));
        let z = zip_of(&[("mod.conf", "name = a"), ("sub/x.lua", "x")]);
        assert_eq!(package_items(archive::read_zip(&z, 1 << 20, 1 << 24).unwrap()).unwrap().len(), 2);
        assert!(package_items(archive::read_zip(&zip_of(&[("readme.txt", "x")]), 1 << 20, 1 << 24).unwrap()).is_err());
        assert!(archive::read_zip(&zip_of(&[("../evil.lua", "x")]), 1 << 20, 1 << 24).is_err());
        assert!(archive::read_zip(&zip_of(&[("/abs.lua", "x")]), 1 << 20, 1 << 24).is_err());
        assert!(archive::read_zip(&zip_of(&[("a/b.lua", "0123456789")]), 5, 1 << 24).is_err());
        assert!(archive::read_zip(b"not a zip", 1 << 20, 1 << 24).is_err());
    }
    #[test]
    fn uninstall_needs_a_record_and_refuses_modified() {
        let data = std::env::temp_dir().join("destlauncher_tests").join("cdb");
        let _ = std::fs::remove_dir_all(&data);
        std::fs::create_dir_all(data.join("mods/foo")).unwrap();
        std::fs::write(data.join("mods/foo/mod.conf"), "name = foo").unwrap();
        assert!(uninstall(&data, "mods/foo", false).is_err()); // no record
        assert!(uninstall(&data, "mods/../x", false).is_err());
        let mut rec = load_records(&data);
        rec.insert("mods/foo".into(), json!({ "source": "contentdb", "author": "a", "name": "foo", "type": "mod", "release": 1, "version": "1", "hash": hash_dir(&data.join("mods/foo")) }));
        save_records(&data, &rec).unwrap();
        assert_eq!(installed(&data).len(), 1);
        std::fs::write(data.join("mods/foo/extra.lua"), "x").unwrap();
        assert!(installed(&data)[0].modified);
        assert!(uninstall(&data, "mods/foo", false).unwrap_err().contains("modified"));
        assert_eq!(uninstall(&data, "mods/foo", true).unwrap(), "foo");
        assert!(!data.join("mods/foo").exists() && installed(&data).is_empty());
    }

    /// Real network: cargo test --release -- --ignored live
    #[test]
    #[ignore]
    fn live_install_update_check_remove() {
        let data = std::env::temp_dir().join("destlauncher_tests").join("live");
        let _ = std::fs::remove_dir_all(&data);
        std::fs::create_dir_all(&data).unwrap();
        assert!(reachable());
        let found = search("powered tools", "mod").unwrap();
        assert!(found.iter().any(|p| p.name == "powered_tools"), "search finds it: {:?}", found.iter().map(|p| &p.name).collect::<Vec<_>>());
        let i = install(&data, "SFENCE", "powered_tools", "mod", false).unwrap();
        println!("installed {} {} missing {:?}", i.name, i.version, i.missing);
        assert!(data.join("mods/powered_tools/mod.conf").exists());
        let inst = installed(&data);
        assert_eq!(inst.len(), 1); assert!(!inst[0].modified);
        // same folder again: allowed (it is ours), unmodified
        install(&data, "SFENCE", "powered_tools", "mod", false).unwrap();
        // someone else's package with the same folder name is refused
        assert!(install(&data, "Other", "powered_tools", "mod", false).is_err());
        let chk = check_updates(&data);
        assert!(matches!(&chk[0].2, Ok((_, false))), "{:?}", chk);
        let t = install(&data, "Mirtilo", "baunilha", "txp", false).unwrap();
        println!("texture pack {} {}", t.name, t.version);
        assert!(data.join("textures/baunilha/texture_pack.conf").exists());
        assert_eq!(uninstall(&data, "mods/powered_tools", false).unwrap(), "powered_tools");
        assert_eq!(uninstall(&data, "textures/baunilha", false).unwrap(), "baunilha");
        assert!(installed(&data).is_empty());
    }

    /// Instrument: do all previews of a search arrive? cargo test --release -- --ignored thumbs --nocapture
    #[test]
    #[ignore]
    fn thumbs_all_arrive() {
        let items = search("", "mod").unwrap();
        let want: Vec<(usize, String)> = items.iter().enumerate().filter(|(_, i)| !i.thumb_url.is_empty()).map(|(n, i)| (n, i.thumb_url.clone())).collect();
        let n = want.len();
        let ok = std::sync::Arc::new(std::sync::atomic::AtomicUsize::new(0));
        let ok2 = ok.clone();
        let t = std::time::Instant::now();
        for h in fetch_thumbs(want, std::sync::Arc::new(|| true), std::sync::Arc::new(move |_, _, _, _| { ok2.fetch_add(1, std::sync::atomic::Ordering::SeqCst); })) { h.join().unwrap(); }
        println!("pictures: {} of {} arrived in {} ms", ok.load(std::sync::atomic::Ordering::SeqCst), n, t.elapsed().as_millis());
        assert_eq!(ok.load(std::sync::atomic::Ordering::SeqCst), n);
    }
}
