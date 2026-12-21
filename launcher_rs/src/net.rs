//! HTTPS GET with a size cap and a timeout. Only ever called after an explicit button press in the UI.
use std::io::Read;
use std::time::Duration;

pub fn buffer(url: &str, max_bytes: u64, timeout: Duration) -> Result<Vec<u8>, String> {
    if !url.starts_with("https://") { return Err("Only https downloads are allowed".into()); }
    let agent = ureq::AgentBuilder::new().timeout(timeout).user_agent("destination-launcher").redirects(5).build();
    let r = agent.get(url).call().map_err(|e| match e { ureq::Error::Status(c, _) => format!("HTTP {c}"), e => format!("Network error: {e}") })?;
    let mut out = vec![];
    r.into_reader().take(max_bytes + 1).read_to_end(&mut out).map_err(|e| format!("Network error: {e}"))?;
    if out.len() as u64 > max_bytes { return Err("Download is too large".into()); }
    Ok(out)
}
pub fn json(url: &str) -> Result<serde_json::Value, String> {
    let b = buffer(url, 20 * 1024 * 1024, Duration::from_secs(60))?;
    serde_json::from_slice(&b).map_err(|e| e.to_string())
}
