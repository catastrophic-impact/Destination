//! Skins and capes for the in-game Skindependence screen. The player drops PNGs into <engine>/skindependence/skins and /capes; the launcher
//! converts each one to a plain 8-bit RGBA PNG of the right size and writes ALL of them into the client mod's data file (skin_data.lua),
//! because client mods cannot read folders.
use image::{imageops, ImageEncoder, RgbaImage};
use std::path::{Path, PathBuf};

const MOD: &str = "skindependence";
pub const MAX_PNG: usize = 28000; // bytes per image (the server refuses messages over 40000 base64 characters)

/// Final size for a skin/cape image, or None when not accepted.
pub fn target_size(kind: &str, w: u32, h: u32) -> Option<(u32, u32)> {
    if kind == "skin" {
        if w == 64 && (h == 64 || h == 32) { return Some((w, h)); }
        if w == h && w > 64 && w % 64 == 0 { return Some((64, 64)); }
        if w == 2 * h && w > 64 && w % 64 == 0 { return Some((64, 32)); }
        return None;
    }
    if w == 2 * h && w >= 64 && w % 64 == 0 { Some((64, 32)) } else { None }
}

/// Slim arms leave the last column of the arm texture transparent (64x64 only).
pub fn slim(img: &RgbaImage) -> bool {
    if img.width() != 64 || img.height() != 64 { return false; }
    let a = |x: u32, y: u32| img.get_pixel(x, y)[3];
    let opaque = (20..26).filter(|y| a(55, *y) > 0).count();
    let seen = (20..26).filter(|y| a(54, *y) > 0).count();
    seen > 0 && opaque == 0
}

/// An old 64x32 skin as a 64x64 one: the left arm and leg are the right ones mirrored, face by face.
pub fn legacy_to_64(src: &RgbaImage) -> RgbaImage {
    const LIMBS: [([u32; 2], [u32; 2]); 2] = [([40, 16], [32, 48]), ([0, 16], [16, 48])];
    // (src x, src y, dst x, dst y, w, h)
    const FACES: [[u32; 6]; 6] = [[4, 0, 4, 0, 4, 4], [8, 0, 8, 0, 4, 4], [4, 4, 4, 4, 4, 12], [12, 4, 12, 4, 4, 12], [8, 4, 0, 4, 4, 12], [0, 4, 8, 4, 4, 12]];
    let mut dst = RgbaImage::new(64, 64);
    for y in 0..32 { for x in 0..64 { dst.put_pixel(x, y, *src.get_pixel(x, y)); } }
    for (from, to) in LIMBS { for f in FACES { for y in 0..f[5] { for x in 0..f[4] {
        let p = *src.get_pixel(from[0] + f[0] + (f[4] - 1 - x), from[1] + f[1] + y);
        dst.put_pixel(to[0] + f[2] + x, to[1] + f[3] + y, p);
    } } } }
    dst
}

pub fn has_client_mod(engine: &Path) -> bool { engine.join("clientmods").join(MOD).join("init.lua").exists() }
pub fn skins_dir(engine: &Path) -> PathBuf { engine.join("skindependence").join("skins") }
pub fn capes_dir(engine: &Path) -> PathBuf { engine.join("skindependence").join("capes") }

pub struct Conv { pub name: String, pub png: Vec<u8>, pub h: u32, pub slim: bool }

fn convert(dir: &Path, file: &str, kind: &str, total: &mut usize, skipped: &mut Vec<String>) -> Option<Conv> {
    let img = match image::open(dir.join(file)) { Ok(i) => i.to_rgba8(), Err(_) => { skipped.push(format!("{file}: not an image the launcher can read")); return None; } };
    let (w, h) = img.dimensions();
    let Some((tw, th)) = target_size(kind, w, h) else {
        skipped.push(format!("{file}: {w}x{h} is not a {}", if kind == "skin" { "skin size (64x64 or 64x32)" } else { "cape size (64x32)" })); return None; };
    let mut out = if (tw, th) == (w, h) { img } else { imageops::resize(&img, tw, th, imageops::FilterType::Lanczos3) };
    let mut th = th;
    if kind == "skin" && th == 32 { out = legacy_to_64(&out); th = 64; } // an old 64x32 skin becomes 64x64
    let mut png = vec![];
    if image::codecs::png::PngEncoder::new(&mut png).write_image(out.as_raw(), out.width(), out.height(), image::ExtendedColorType::Rgba8).is_err() { return None; }
    if png.len() > MAX_PNG { skipped.push(format!("{file}: file too large")); return None; }
    if *total + png.len() > 4_000_000 { skipped.push(format!("{file}: too many skins and capes together")); return None; }
    *total += png.len();
    let s = kind == "skin" && slim(&out);
    Some(Conv { name: file.trim_end_matches(".png").trim_end_matches(".PNG").to_string(), png, h: th, slim: s })
}

fn list_pngs(dir: &Path) -> Vec<String> {
    let mut v: Vec<String> = std::fs::read_dir(dir).map(|rd| rd.flatten().map(|e| e.file_name().to_string_lossy().to_string()).filter(|n| n.to_lowercase().ends_with(".png")).collect()).unwrap_or_default();
    v.sort_by_key(|s| s.to_lowercase());
    v
}

fn b64(data: &[u8]) -> String {
    const T: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut s = String::with_capacity(data.len() * 4 / 3 + 4);
    for c in data.chunks(3) {
        let n = (c[0] as u32) << 16 | (*c.get(1).unwrap_or(&0) as u32) << 8 | *c.get(2).unwrap_or(&0) as u32;
        s.push(T[(n >> 18) as usize & 63] as char); s.push(T[(n >> 12) as usize & 63] as char);
        s.push(if c.len() > 1 { T[(n >> 6) as usize & 63] as char } else { '=' }); s.push(if c.len() > 2 { T[n as usize & 63] as char } else { '=' });
    }
    s
}
fn lua_str(s: &str) -> String { serde_json::to_string(s).unwrap() }

fn data_lua(skins: &[Conv], capes: &[Conv]) -> String {
    let list = |a: &[String]| format!("{{\n{}\n  }}", a.iter().map(|x| format!("    {x},")).collect::<Vec<_>>().join("\n"));
    let s: Vec<String> = skins.iter().map(|s| format!("{{ name = {}, model = {}, h = {}, png = {} }}", lua_str(&s.name), lua_str(if s.slim { "slim" } else { "wide" }), s.h, lua_str(&b64(&s.png)))).collect();
    let c: Vec<String> = capes.iter().map(|c| format!("{{ name = {}, png = {} }}", lua_str(&c.name), lua_str(&b64(&c.png)))).collect();
    format!("-- written by the launcher: the skins and capes the in-game screen offers\nreturn {{\n  skins = {},\n  capes = {},\n}}\n", list(&s), list(&c))
}

/// Converts every PNG of the two folders and writes the client mod's data file; also makes sure the client mod and the engine settings are on.
/// Returns (skins, capes, skipped reasons).
pub fn rebuild(engine: &Path) -> Result<(usize, usize, Vec<String>), String> {
    if !has_client_mod(engine) { return Ok((0, 0, vec![])); }
    let (mut skipped, mut total) = (vec![], 0usize);
    let skins: Vec<Conv> = list_pngs(&skins_dir(engine)).iter().filter_map(|n| convert(&skins_dir(engine), n, "skin", &mut total, &mut skipped)).collect();
    let capes: Vec<Conv> = list_pngs(&capes_dir(engine)).iter().filter_map(|n| convert(&capes_dir(engine), n, "cape", &mut total, &mut skipped)).collect();
    std::fs::write(engine.join("clientmods").join(MOD).join("skin_data.lua"), data_lua(&skins, &capes)).map_err(|e| e.to_string())?;
    let conf = engine.join("clientmods").join("mods.conf");
    let mut lines: Vec<String> = std::fs::read_to_string(&conf).unwrap_or_default().lines().filter(|l| !l.is_empty()).map(String::from).collect();
    if !lines.iter().any(|l| l.split('=').next().map(|k| k.trim()) == Some(&format!("load_mod_{MOD}"))) { lines.push(format!("load_mod_{MOD} = true")); }
    std::fs::write(&conf, lines.join("\n") + "\n").map_err(|e| e.to_string())?;
    let mut mt = crate::worldmt::WorldMt::read_or_new(&engine.join("minetest.conf"));
    mt.set("enable_client_modding", "true"); mt.set("enable_mod_channels", "true");
    mt.save().map_err(|e| e.to_string())?;
    Ok((skins.len(), capes.len(), skipped))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn sizes() {
        assert_eq!(target_size("skin", 64, 32), Some((64, 32)));
        assert_eq!(target_size("skin", 256, 256), Some((64, 64)));
        assert_eq!(target_size("skin", 128, 64), Some((64, 32)));
        assert_eq!(target_size("skin", 70, 70), None);
        assert_eq!(target_size("cape", 128, 64), Some((64, 32)));
        assert_eq!(target_size("cape", 64, 64), None);
    }
    #[test]
    fn legacy_mirrors_the_right_arm() {
        let mut s = RgbaImage::new(64, 32);
        s.put_pixel(40 + 4, 16 + 4, image::Rgba([1, 2, 3, 255])); // first pixel of the right arm's top... front face start
        let d = legacy_to_64(&s);
        assert_eq!(d.dimensions(), (64, 64));
        assert_eq!(*d.get_pixel(40 + 4, 16 + 4), image::Rgba([1, 2, 3, 255])); // top rows copied
        // the arm's top face (4,0 w4 h4) is mirrored into the left arm at (32+4, 48+0): src x flips
        let mut s2 = RgbaImage::new(64, 32);
        s2.put_pixel(40 + 4 + 3, 16, image::Rgba([9, 9, 9, 255])); // right edge of the top face
        let d2 = legacy_to_64(&s2);
        assert_eq!(*d2.get_pixel(32 + 4, 48), image::Rgba([9, 9, 9, 255])); // lands at the left edge
    }
    #[test]
    fn rebuild_real_pngs() {
        let root = std::env::temp_dir().join("destlauncher_tests").join("skins");
        let _ = std::fs::remove_dir_all(&root);
        let eng = root.join("engine");
        std::fs::create_dir_all(eng.join("clientmods").join(MOD)).unwrap();
        std::fs::write(eng.join("clientmods").join(MOD).join("init.lua"), "").unwrap();
        std::fs::create_dir_all(skins_dir(&eng)).unwrap();
        std::fs::create_dir_all(capes_dir(&eng)).unwrap();
        let save = |p: PathBuf, w: u32, h: u32| RgbaImage::from_pixel(w, h, image::Rgba([10, 20, 30, 255])).save(p).unwrap();
        save(skins_dir(&eng).join("legacy.png"), 64, 32);
        save(skins_dir(&eng).join("big.png"), 128, 128);
        save(skins_dir(&eng).join("bad.png"), 70, 70);
        std::fs::write(skins_dir(&eng).join("notpng.png"), b"hello").unwrap();
        save(capes_dir(&eng).join("cape.png"), 64, 32);
        save(capes_dir(&eng).join("capebad.png"), 64, 64);
        let (s, c, skipped) = rebuild(&eng).unwrap();
        assert_eq!((s, c), (2, 1), "skipped: {skipped:?}");
        assert_eq!(skipped.len(), 3, "{skipped:?}");
        let data = std::fs::read_to_string(eng.join("clientmods").join(MOD).join("skin_data.lua")).unwrap();
        assert!(data.contains("name = \"legacy\"") && data.contains("name = \"big\"") && data.contains("name = \"cape\""));
        assert!(!data.contains("bad") && !data.contains("notpng"));
        assert_eq!(data.matches("h = 64").count(), 2, "legacy 64x32 skin must become 64x64");
        let conf = std::fs::read_to_string(eng.join("clientmods").join("mods.conf")).unwrap();
        assert!(conf.contains(&format!("load_mod_{MOD} = true")));
        let mt = std::fs::read_to_string(eng.join("minetest.conf")).unwrap();
        assert!(mt.contains("enable_client_modding = true"));
        let _ = rebuild(&eng).unwrap(); // second run: no duplicate load line
        assert_eq!(std::fs::read_to_string(eng.join("clientmods").join("mods.conf")).unwrap().matches("load_mod_").count(), 1);
    }
    #[test]
    fn base64() { assert_eq!(b64(b"Man"), "TWFu"); assert_eq!(b64(b"Ma"), "TWE="); assert_eq!(b64(b"M"), "TQ=="); }
}
