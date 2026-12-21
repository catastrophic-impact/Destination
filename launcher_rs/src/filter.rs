//! Family friendly changes: the ContentDB filter (always on, no setting). Packages whose name, title, short description or tags match one of
//! these whole words/phrases are never listed and never installed. This list is the whole filter: edit it here.
const BLOCKED: &[&str] = &[
    "pride", "lgbt", "lgbtq", "lgbtqia", "lgbtq+", "gay", "lesbian", "bisexual", "pansexual", "asexual", "transgender", "transsexual",
    "queer", "nonbinary", "non-binary", "genderfluid", "gender identity", "gender fluid", "drag queen", "rainbow flag", "trans flag",
    "sex", "sexual", "sexy", "nsfw", "porn", "porno", "erotic", "hentai", "lewd", "fetish", "nude", "nudity", "naked", "adult content", "18+",
];

fn alnum(c: char) -> bool { c.is_ascii_lowercase() || c.is_ascii_digit() }

/// The matched word, or "" when the package is fine. Whole-word match, so "transport" or "essex" never match; underscores separate words.
pub fn blocked_by(parts: &[&str]) -> String {
    let text = parts.iter().filter(|p| !p.is_empty()).cloned().collect::<Vec<_>>().join(" \n ").replace('_', " ").to_lowercase();
    let chars: Vec<char> = text.chars().collect();
    for w in BLOCKED {
        let wc: Vec<char> = w.chars().collect();
        let mut i = 0;
        while i + wc.len() <= chars.len() {
            if chars[i..i + wc.len()] == wc[..] && (i == 0 || !alnum(chars[i - 1])) && (i + wc.len() == chars.len() || !alnum(chars[i + wc.len()])) { return w.to_string(); }
            i += 1;
        }
    }
    String::new()
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn whole_words_only() {
        assert_eq!(blocked_by(&["essex", "transport", "unisex"]), "");
        assert_eq!(blocked_by(&["my_sex_mod"]), "sex");
        assert_eq!(blocked_by(&["Fun", "", "an NSFW pack"]), "nsfw");
    }
}
