//! Mod categories: the user's own groups for enabling many mods at once. <data>/mods/.launcher-categories.json: { list: [...], assign: { mod: cat } }.
//! One built-in group (not deletable): Other = every mod without a category of its own.
use serde_json::{json, Value};
use std::collections::HashMap;
use std::path::{Path, PathBuf};

pub const OTHER: &str = "Other";
fn file(data: &Path) -> PathBuf { data.join("mods").join(".launcher-categories.json") }

pub struct Cats { pub list: Vec<String>, pub assign: HashMap<String, String> }

pub fn load(data: &Path) -> Cats {
    let j: Value = std::fs::read_to_string(file(data)).ok().and_then(|t| serde_json::from_str(&t).ok()).unwrap_or(Value::Null);
    let list = j["list"].as_array().map(|a| a.iter().filter_map(|x| x.as_str().map(String::from)).collect()).unwrap_or_default();
    let assign = j["assign"].as_object().map(|o| o.iter().filter_map(|(k, v)| v.as_str().map(|s| (k.clone(), s.to_string()))).collect()).unwrap_or_default();
    Cats { list, assign }
}
fn save(data: &Path, c: &Cats) -> Result<(), String> {
    std::fs::create_dir_all(data.join("mods")).map_err(|e| e.to_string())?;
    let j = json!({ "list": c.list, "assign": c.assign });
    std::fs::write(file(data), serde_json::to_string_pretty(&j).unwrap()).map_err(|e| e.to_string())
}
/// Display order: own categories, then Other.
pub fn all(data: &Path) -> Vec<String> { let mut v = load(data).list; v.push(OTHER.into()); v }
pub fn of(c: &Cats, name: &str) -> String {
    match c.assign.get(name) { Some(a) if a == OTHER || c.list.contains(a) => a.clone(), _ => OTHER.into() }
}
fn clean(name: &str) -> Result<String, String> {
    let n = name.trim();
    if n.is_empty() || n.chars().count() > 40 || n.chars().any(|c| (c as u32) < 32) { return Err("Category name: 1 to 40 characters.".into()); }
    if n == OTHER { return Err(format!("\"{n}\" is a built-in category.")); }
    Ok(n.into())
}
pub fn add(data: &Path, name: &str) -> Result<(), String> {
    let n = clean(name)?; let mut c = load(data);
    if c.list.contains(&n) { return Err(format!("Category \"{n}\" already exists.")); }
    c.list.push(n); save(data, &c)
}
pub fn remove(data: &Path, name: &str) -> Result<(), String> {
    let mut c = load(data);
    if !c.list.iter().any(|x| x == name) { return Err("Only your own categories can be deleted.".into()); }
    c.list.retain(|x| x != name); c.assign.retain(|_, v| v != name); save(data, &c)
}
pub fn rename(data: &Path, name: &str, to: &str) -> Result<(), String> {
    let n = clean(to)?; let mut c = load(data);
    if !c.list.iter().any(|x| x == name) { return Err("Only your own categories can be renamed.".into()); }
    if c.list.contains(&n) { return Err(format!("Category \"{n}\" already exists.")); }
    for x in c.list.iter_mut() { if x == name { *x = n.clone(); } }
    for v in c.assign.values_mut() { if v == name { *v = n.clone(); } }
    save(data, &c)
}
pub fn assign(data: &Path, module: &str, cat: &str) -> Result<(), String> {
    let mut c = load(data);
    if !c.list.iter().any(|x| x == cat) && cat != OTHER { return Err("Unknown category".into()); }
    c.assign.insert(module.into(), cat.into()); save(data, &c)
}
