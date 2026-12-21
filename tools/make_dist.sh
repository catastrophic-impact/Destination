#!/bin/sh
# make_dist.sh : builds the folder you can zip and publish: local/dist/Destination/ (+ local/dist/Destination-<version>-linux-x86_64.zip when `zip` exists; the version comes from launcher/package.json).
# It copies from local/release/ (built by ./install.sh) ONLY what a new player needs, and leaves out everything that belongs to one person's setup:
#   worlds, installed games/mods (wm_music), skins and capes, the skin data file the launcher writes from them, the cache, debug logs,
#   the launcher's own settings (launcher-data/) and personal engine settings (window size, creative flag).
# Run on the host (needs sh, cp, find; zip is optional):  sh tools/make_dist.sh
set -e
ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
REL="$ROOT/local/release"
OUT="$ROOT/local/dist/Destination"
VERSION=$(sed -n 's/^  "version": "\(.*\)",$/\1/p' "$ROOT/launcher/package.json" | head -n 1)
[ -n "$VERSION" ] || { echo "no version in launcher/package.json" >&2; exit 1; }
ZIP="Destination-$VERSION-linux-x86_64.zip"
APP=$(ls "$REL"/LuantiLauncher-*-x86_64.AppImage 2>/dev/null | sort | tail -n 1)
[ -n "$APP" ] || { echo "no AppImage in local/release/ - run ./install.sh first" >&2; exit 1; }
[ -x "$REL/luanti/bin/luanti" ] || { echo "no engine in local/release/luanti - run ./install.sh engine" >&2; exit 1; }
[ -d "$REL/games/destination" ] || { echo "no game in local/release/games/destination - run ./install.sh release" >&2; exit 1; }

rm -rf "$ROOT/local/dist"; mkdir -p "$OUT/luanti" "$OUT/games"
cp -p "$APP" "$OUT/"
[ -x "$REL/destination-launcher" ] && cp -p "$REL/destination-launcher" "$OUT/" || echo "note: no local/release/destination-launcher (run ./install.sh rust); the zip has only the older launcher" >&2
cp "$REL/LICENSE" "$REL/CREDITS.md" "$REL/README.txt" "$OUT/"
cp -r "$REL/games/destination" "$OUT/games/"
[ -d "$REL/textures" ] && cp -r "$REL/textures" "$OUT/textures"
[ -f "$REL/wiki/index.html" ] && cp -r "$REL/wiki" "$OUT/wiki" || echo "note: no local/release/wiki (run tools/wiki_build.sh); the Wiki tab will be empty" >&2

# the engine: program, libraries and its own data folders; empty places for worlds, games and mods
E="$OUT/luanti"
for d in bin lib builtin client fonts locale textures; do cp -r "$REL/luanti/$d" "$E/"; done
cp "$REL/luanti/LICENSE.txt" "$REL/luanti/minetest.conf.example" "$REL/luanti/.minecloned-luanti" "$E/"
mkdir -p "$E/worlds" "$E/games" "$E/mods" "$E/clientmods/skindependence"
cp "$REL/luanti/clientmods/skindependence/init.lua" "$REL/luanti/clientmods/skindependence/mod.conf" "$E/clientmods/skindependence/"
printf 'load_mod_skindependence = true\n' > "$E/clientmods/mods.conf"
# the two settings the skin screen needs (the launcher also writes them); nothing personal
printf 'enable_client_modding = true\nenable_mod_channels = true\n' > "$E/minetest.conf"

# nothing of a player's own may be in here
for bad in worlds/* games/* mods/* cache mod_data skindependence debug.txt clientmods/skindependence/skin_data.lua; do
  [ -e "$E/$bad" ] && { echo "refusing: $E/$bad is personal data" >&2; exit 1; }
done
echo "local/dist/Destination: $(du -sh "$OUT" | cut -f1), $(find "$OUT" -type f | wc -l) files"
if command -v zip >/dev/null 2>&1; then
  (cd "$ROOT/local/dist" && zip -qr -y "$ZIP" Destination)
  echo "local/dist/$ZIP: $(du -sh "$ROOT/local/dist/$ZIP" | cut -f1)"
fi
