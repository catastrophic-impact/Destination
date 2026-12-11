#!/bin/sh
# wiki_build.sh: bundle wiki/data (site.js + mods/*.js) into wiki/data/bundle.js (browsers cannot fetch JSON from file://) and check the data.
# Then copy wiki/ to local/release/wiki (what the launcher's Wiki tab shows). Run from anywhere; plain sh, no extra runtimes.
ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
W=$ROOT/wiki
if [ "$1" = "--checked" ]; then touch "$W/img/shots/$2/.checked" && echo "marked $2 as checked"; exit 0; fi
# --dump: first run the game dump (tests/wiki_dump: commands and items of our mods) and store it as wiki/data/generated.js
if [ "$1" = "--dump" ]; then
  sh "$ROOT/tools/lt" test wiki_dump --no-client --no-restart >/dev/null 2>&1
  flatpak-spawn --host sh -c 'cat $HOME/.var/app/org.luanti.luanti/.minetest/worlds/claude_dev/wiki_gen.json' > "$ROOT/local/tmp/wiki_gen.json" 2>/dev/null || cat "$HOME/.var/app/org.luanti.luanti/.minetest/worlds/claude_dev/wiki_gen.json" > "$ROOT/local/tmp/wiki_gen.json"
  { echo -n "WIKI.gen="; cat "$ROOT/local/tmp/wiki_gen.json"; echo ";"; } > "$W/data/generated.js"
  echo "dump: $(grep -c '"desc"' "$ROOT/local/tmp/wiki_gen.json") entries"
fi
{ echo "window.WIKI={mods:[],pages:[],mod:function(m){this.mods.push(m)},page:function(p){this.pages.push(p)}};"; cat "$W/data/site.js"; [ -f "$W/data/generated.js" ] && cat "$W/data/generated.js"; cat "$W/data/mods"/*.js; echo -n "WIKI.features="; cat "$ROOT/mods/luanti_fixes/features.json"; echo ";"
  # what's new (changes.txt, one "- date: text" line each) and the credits page (CREDITS.md) come from the project files
  if command -v jq >/dev/null 2>&1; then
    echo -n "WIKI.changes="; jq -R -s 'split("\n")|map(select(startswith("- ")))|map(.[2:])' "$ROOT/changes.txt"; echo ";"
    echo -n "WIKI.credits="; jq -R -s '.' "$ROOT/CREDITS.md"; echo ";"
  else echo 'WIKI.changes=[];WIKI.credits="(jq is needed to build this page)";'; fi
  cat "$W/data/pages"/*.js 2>/dev/null; }  > "$W/data/bundle.js"
bad=0
# item icons: copy the textures of generated items that exist in our mods
mkdir -p "$W/img/items"
if [ -f "$W/data/generated.js" ]; then
  grep -o '"texture" *: *"[^"]*"' "$W/data/generated.js" | sed 's/.*: *"\(.*\)"/\1/' | sort -u | while read -r t; do
    [ -n "$t" ] || continue
    f=$(ls "$ROOT"/mods/*/textures/"$t" 2>/dev/null | head -1); [ -n "$f" ] && cp "$f" "$W/img/items/"
  done
fi
# every image a data file mentions must exist (missing screenshots are listed, they show as placeholders)
for f in "$W"/data/mods/*.js; do
  grep -o '"img": *"[^"]*"\|img: *"[^"]*"\|logo: *"[^"]*"\|"logo": *"[^"]*"' "$f" | sed 's/.*: *"\(.*\)"/\1/' | while read -r p; do
    [ -f "$W/$p" ] || echo "MISSING $(basename "$f"): $p"
  done
done
# every command of a mod must be shown on its page ({gencmd: "name"}); every item id on a page must exist in the dump
if [ -f "$W/data/generated.js" ]; then
  jq -r '.commands|to_entries[]|"\(.value.mod) \(.key)"' "$ROOT/local/tmp/wiki_gen.json" 2>/dev/null | while read -r m c; do
    grep -q "gencmd: *\"$c\"" "$W/data/mods/$m.js" 2>/dev/null || echo "UNDOCUMENTED COMMAND /$c (mod $m)"
  done
  # every generated setting of a mod must be described on its page (gensettings block with desc)
  jq -r 'to_entries[]|select(.value|type=="object" and has("settings"))|.key as $m|.value.settings|to_entries[]|select(.value|type=="string" or type=="number" or type=="boolean")|"\($m) \(.key)"' "$ROOT/local/tmp/wiki_gen.json" 2>/dev/null | while read -r m k; do
    grep -q "$k:" "$W/data/mods/$m.js" 2>/dev/null || echo "UNDOCUMENTED SETTING $k (mod $m)"
  done
  for f in "$W"/data/mods/*.js; do
    grep -o '"[a-z_0-9]*:[a-z_0-9]*"' "$f" | tr -d '"' | sort -u | while read -r id; do
      jq -e --arg id "$id" '.items[$id]' "$ROOT/local/tmp/wiki_gen.json" >/dev/null 2>&1 || echo "UNKNOWN ITEM $id in $(basename "$f")"
    done
  done
fi
# stale screenshots: a mod's .lua files changed after its pictures were last confirmed (newest picture or wiki/img/shots/<mod>/.checked).
# After looking at them and finding them still right: sh tools/wiki_build.sh --checked <mod>   (touches the stamp)
for d in "$W"/img/shots/*/; do
  m=$(basename "$d"); [ -d "$ROOT/mods/$m" ] || continue
  ref=$(ls -t "$d"/.checked "$d"/*.jpg 2>/dev/null | head -1)
  [ -n "$ref" ] && [ -n "$(find "$ROOT/mods/$m" -name '*.lua' -newer "$ref" 2>/dev/null | head -1)" ] && echo "STALE SHOTS $m: its code changed after its pictures (check them, then --checked $m)"
done
# the project name must only come from site.js (pages too)
grep -rn "Destination" "$W/data/mods" "$W/data/pages" 2>/dev/null | sed 's/^/HARDCODED NAME: /'
mkdir -p "$ROOT/local/release" && rm -rf "$ROOT/local/release/wiki" && cp -r "$W" "$ROOT/local/release/wiki" && echo "copied to local/release/wiki"
