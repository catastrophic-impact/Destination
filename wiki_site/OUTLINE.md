# Destination interactive wiki: outline (proposal, 2026-11-30; nothing built yet)
Goal: ONE folder `wiki_site/` that opens in any browser (static HTML + JS, no server, no internet), with images and screenshots, where the CONTENT is data, so a change to a mod = edit or regenerate a data file, never rewrite pages.

## 1. How it stays up to date (the important part)
- `wiki_site/data/<mod>.json`: one file per mod: summary, features, settings (name, default, range, what it does), commands, items/blocks (id, name, recipe, stats), screens (name, how to open, screenshot id), tips, changelog. Pages are rendered from these; no prose lives in the HTML.
- AUTO-EXTRACTED facts (never typed by hand): a dump mod (tests/wiki_dump) runs inside the game and writes `data/_generated/*.json`: all items with textures, recipes, groups, damage/armor/durability, enchants, effects, mobs, settings (name + default from settingtypes/mod code), chat commands (+ privileges). Hand-written data only adds explanations and links to those ids, so numbers can never go stale.
- SCREENSHOTS from the existing `lt shots`/`lt scene` pipeline into `wiki_site/img/shots/<mod>/<name>.png` plus `shots.json` (id, caption, which build). A `lt wikishots` run re-takes the screenshots listed in the data after a UI change; the page shows the capture date so stale ones are visible.
- `tools/wiki_build.sh` (or `lt wiki`): runs the dump, merges, checks (every referenced item id/screenshot exists, every mod has a page, every setting is documented), writes `wiki_site/index.html` data bundle. The check output is the to-do list after a change.
- Version stamp: game version + Mineclonia/Luanti pins shown in the footer; per-mod "last changed" from the data.

## 2. Site structure (single page app, hash routing, works from file://)
- Home: what Destination is, quick start (launcher, worlds, game modes), search box, "what's new" (from changes.txt).
- Search: full text over all data + item/mob/enchant/effect index, filters (mod, type).
- Getting started: Launcher (worlds, games, mods, folders, skins/capes, music import), Creative vs Survival presets and privileges, World features (Free/Locked/Always), Controls, Dedicated server notes.
- Mods (one page each, same layout: summary, screenshots, features, settings, commands, tips): HQ, Tameful, Populations, Identifiable, Mob Crate, Conflict Resolution, Peace and Quiet, No Sleep, Wave Matrix, Skindependence, Bees, Effects, Spawn Manager, Multiversatile, Dungeoneer, Legendary, Medieval Weapons, Luanti Fixes (what it changes), UIKit (internal, short).
- Dungeoneer section (biggest): portals and keys, dungeon types (6, with look, monsters, gods, where the tier 1 key drops), tiers 1-6 (challenge table, mobs, boss abilities, loot), room types, side chests, boss chest, settings, commands; an interactive tier/type picker that shows monsters, legendary gods and loot odds.
- Legendary gear: how legendaries work, gods (18 cards: domain, properties per class), property effects (triggers, cooldown rule), drop rates table, tooltip examples; interactive "roll a legendary" (pick item + god) preview built from the same data.
- Items and gear: weapons (damage, speed, reach, notes; sortable table), armor, tools, medieval weapons, enchants (what each does, max level, which items), potion effects (what it does, how our gear uses it).
- Mobs: Mineclonia mobs we touch (tamable foods, bees, villagers as people, dungeon monsters by type).
- Reference: all settings (searchable table), all chat commands + privileges, all keys/frames/recipes, glossary.
- Developer notes (optional, hidden tab): Mineclonia changes list, dependencies, test list, how to update the wiki.
- Credits and licences (from CREDITS.md).

## 3. Interactive parts (small, each driven by the data)
Search; sortable/filterable tables (weapons, enchants, effects, settings); recipe viewer (3x3 grid with item icons); tier/type comparison; legendary roller preview; screenshot gallery with lightbox and captions; theme toggle (light/dark); print-friendly pages.

## 4. Images
Item/block icons rendered from the real textures (dump copies them); mob portraits and UI screens from screenshots; our own diagrams (dungeon layout, room types) generated from the generator's data so they match the game. No Minecraft assets (house rule).

## 5. Build order (suggested)
1. Data schema + dump mod (items, settings, commands) and a bare page that renders one mod (Dungeoneer) end to end.
2. The remaining mod pages from existing wiki/*.txt (their facts move into the JSON files).
3. Screenshot pipeline (`lt wikishots`) + gallery.
4. Interactive pieces (search, tables, recipe viewer, legendary/dungeon pickers).
5. The checks (stale/missing items, undocumented settings) and `lt wiki`.
6. Ship inside the release folder (dist/Destination/wiki) and link from HQ/launcher.

## 6. Decisions for you
- Keep the old Fabric-style `wiki/*.txt` pages (they become generated exports) or retire them?
- Plain HTML/JS bundle (my pick, no build tools) vs a static-site generator?
- Should the in-game HQ open it (local file) or only the launcher?
- English only for now?
