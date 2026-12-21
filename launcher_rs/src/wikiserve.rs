//! Serves the wiki folder on 127.0.0.1 (this computer only) so any browser can show it, also a Flatpak browser, which cannot read the
//! launcher's folder (the document portal hands it index.html alone, without the styles, scripts and pictures).
//! The server is a thread of the launcher process: it ends when the launcher ends. Read-only, GET only, nothing outside the wiki folder.
use std::io::{Read, Write};
use std::net::{TcpListener, TcpStream};
use std::path::{Path, PathBuf};
use std::sync::OnceLock;
use std::time::Duration;

static PORT: OnceLock<u16> = OnceLock::new();

/// The port the wiki is served on (the server is started the first time). None when no port could be opened.
pub fn port(dir: &Path) -> Option<u16> {
    if let Some(p) = PORT.get() { return Some(*p); }
    let root = dir.canonicalize().ok()?;
    let listener = TcpListener::bind(("127.0.0.1", 0)).ok()?;
    let p = listener.local_addr().ok()?.port();
    if PORT.set(p).is_err() { return PORT.get().copied(); }
    std::thread::spawn(move || {
        for s in listener.incoming().flatten() {
            let root = root.clone();
            std::thread::spawn(move || { let _ = handle(s, &root); });
        }
    });
    Some(p)
}

fn handle(mut s: TcpStream, root: &Path) -> std::io::Result<()> {
    s.set_read_timeout(Some(Duration::from_secs(5)))?;
    let mut buf = [0u8; 4096];
    let n = s.read(&mut buf)?;
    let head = String::from_utf8_lossy(&buf[..n]);
    let line = head.lines().next().unwrap_or("");
    let mut it = line.split_whitespace();
    let (method, target) = (it.next().unwrap_or(""), it.next().unwrap_or("/"));
    if method != "GET" && method != "HEAD" { return reply(&mut s, "405 Method Not Allowed", "text/plain", b"GET only", false); }
    match resolve(root, target) {
        Some(f) => match std::fs::read(&f) {
            Ok(body) => reply(&mut s, "200 OK", mime(&f), &body, method == "HEAD"),
            Err(_) => reply(&mut s, "404 Not Found", "text/plain", b"not found", method == "HEAD"),
        },
        None => reply(&mut s, "404 Not Found", "text/plain", b"not found", method == "HEAD"),
    }
}

fn reply(s: &mut TcpStream, status: &str, ctype: &str, body: &[u8], head_only: bool) -> std::io::Result<()> {
    write!(s, "HTTP/1.1 {status}\r\nContent-Type: {ctype}\r\nContent-Length: {}\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n", body.len())?;
    if !head_only { s.write_all(body)?; }
    s.flush()
}

fn unescape(p: &str) -> Option<String> {
    let b = p.as_bytes();
    let mut out = Vec::with_capacity(b.len());
    let mut i = 0;
    while i < b.len() {
        if b[i] == b'%' {
            let h = std::str::from_utf8(b.get(i + 1..i + 3)?).ok()?;
            out.push(u8::from_str_radix(h, 16).ok()?);
            i += 3;
        } else { out.push(b[i]); i += 1; }
    }
    String::from_utf8(out).ok()
}

/// The file a request path names, only when it lies inside the wiki folder.
fn resolve(root: &Path, target: &str) -> Option<PathBuf> {
    let path = target.split(['?', '#']).next().unwrap_or("/");
    let rel = unescape(path)?;
    let rel = rel.trim_start_matches('/');
    if rel.contains('\0') { return None; }
    let mut f = root.join(if rel.is_empty() { "index.html" } else { rel });
    if f.is_dir() { f = f.join("index.html"); }
    let f = f.canonicalize().ok()?;
    if f.starts_with(root) && f.is_file() { Some(f) } else { None }
}

fn mime(f: &Path) -> &'static str {
    match f.extension().and_then(|e| e.to_str()).unwrap_or("").to_ascii_lowercase().as_str() {
        "html" => "text/html; charset=utf-8", "js" => "text/javascript; charset=utf-8", "css" => "text/css; charset=utf-8",
        "json" => "application/json", "png" => "image/png", "jpg" | "jpeg" => "image/jpeg", "gif" => "image/gif", "svg" => "image/svg+xml",
        "webp" => "image/webp", "woff2" => "font/woff2", "woff" => "font/woff", "ttf" => "font/ttf", "otf" => "font/otf", "ogg" => "audio/ogg", "txt" => "text/plain; charset=utf-8",
        _ => "application/octet-stream",
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    fn get(port: u16, path: &str) -> (String, Vec<u8>) {
        let mut s = TcpStream::connect(("127.0.0.1", port)).unwrap();
        write!(s, "GET {path} HTTP/1.1\r\nHost: x\r\n\r\n").unwrap();
        let mut all = Vec::new();
        s.read_to_end(&mut all).unwrap();
        let split = all.windows(4).position(|w| w == b"\r\n\r\n").unwrap();
        (String::from_utf8_lossy(&all[..split]).to_string(), all[split + 4..].to_vec())
    }
    #[test]
    fn serves_the_wiki_folder_only() {
        let d = std::env::temp_dir().join("destlauncher_tests").join("wikiserve");
        let _ = std::fs::remove_dir_all(&d);
        std::fs::create_dir_all(d.join("wiki/data")).unwrap();
        std::fs::write(d.join("wiki/index.html"), "<p>hi</p>").unwrap();
        std::fs::write(d.join("wiki/data/bundle.js"), "var a=1;").unwrap();
        std::fs::write(d.join("secret.txt"), "private").unwrap();
        let p = port(&d.join("wiki")).expect("a port");
        assert_eq!(port(&d.join("wiki")), Some(p), "the same server is reused");
        let (h, b) = get(p, "/");
        assert!(h.starts_with("HTTP/1.1 200") && h.contains("text/html"), "{h}");
        assert_eq!(b, b"<p>hi</p>");
        let (h, b) = get(p, "/data/bundle.js?x=1");
        assert!(h.starts_with("HTTP/1.1 200") && h.contains("text/javascript"), "{h}");
        assert_eq!(b, b"var a=1;");
        for bad in ["/../secret.txt", "/%2e%2e/secret.txt", "/data/../../secret.txt", "/nothing.html"] {
            let (h, b) = get(p, bad);
            assert!(h.starts_with("HTTP/1.1 404"), "{bad}: {h}");
            assert!(!String::from_utf8_lossy(&b).contains("private"));
        }
    }
}
