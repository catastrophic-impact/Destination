//! launcher.json (settings). Unknown keys are kept when saving.
use serde_json::{Map, Value};
use std::path::Path;

pub struct Config { pub map: Map<String, Value> }

impl Config {
    pub fn load(dir: &Path) -> Config {
        let map = std::fs::read_to_string(dir.join("launcher.json")).ok()
            .and_then(|t| serde_json::from_str::<Value>(&t).ok())
            .and_then(|v| v.as_object().cloned()).unwrap_or_default();
        Config { map }
    }
    pub fn save(&self, dir: &Path) -> Result<(), String> {
        let t = serde_json::to_string_pretty(&Value::Object(self.map.clone())).map_err(|e| e.to_string())?;
        std::fs::write(dir.join("launcher.json"), t).map_err(|e| e.to_string())
    }
    pub fn get(&self, key: &str) -> String { self.map.get(key).and_then(|v| v.as_str()).unwrap_or("").to_string() }
    pub fn set(&mut self, key: &str, val: &str) { self.map.insert(key.into(), Value::String(val.into())); }
}
