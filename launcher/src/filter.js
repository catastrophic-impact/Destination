'use strict';
// Family friendly changes: the ContentDB filter (always on, no setting). Packages whose name, title, short description or tags
// match one of these whole words/phrases are never listed and never installed. This list is the whole filter: edit it here.
const BLOCKED = [
  // family friendly: themes that do not belong in a children's game
  'pride', 'lgbt', 'lgbtq', 'lgbtqia', 'lgbtq+', 'gay', 'lesbian', 'bisexual', 'pansexual', 'asexual', 'transgender', 'transsexual',
  'queer', 'nonbinary', 'non-binary', 'genderfluid', 'gender identity', 'gender fluid', 'drag queen', 'rainbow flag', 'trans flag',
  // family friendly: adult content
  'sex', 'sexual', 'sexy', 'nsfw', 'porn', 'porno', 'erotic', 'hentai', 'lewd', 'fetish', 'nude', 'nudity', 'naked', 'adult content', '18+',
];
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
// Whole-word match (so "transport" or "essex" never match "trans"/"sex"); underscores and dashes separate words in package names.
const RE = new RegExp('(^|[^a-z0-9])(' + BLOCKED.map(esc).join('|') + ')(?![a-z0-9])', 'i');

// p: { name, title, description, tags: [] }; returns the matched word or '' when the package is fine.
function blockedBy(p) {
  const text = [p.name, p.title, p.description, ...(p.tags || [])].filter(Boolean).join(' \n ').replace(/_/g, ' ');
  const m = RE.exec(text);
  return m ? m[2].toLowerCase() : '';
}

module.exports = { BLOCKED, blockedBy };
