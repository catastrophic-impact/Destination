#!/bin/sh
# build_game.sh <dest> : build the game "Destination" into <dest> (usually .../games/destination).
#   = Mineclonia (vendor/mineclonia = the pristine tree at the commit in patches/BASE.txt) + patches/mineclonia/*.patch
#     + our mods (mods/*) as the modpack mods/DESTINATION + a game.conf titled Destination.
# Needs only sh, git, tar. No network. An existing <dest> is replaced, but only when it is empty or already a Destination build.
set -e
ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
DEST="${1:?usage: build_game.sh <dest>}"
MC="$ROOT/vendor/mineclonia"
BASE=$(tr -d ' \n' < "$ROOT/patches/BASE.txt")

[ -f "$MC/game.conf" ] || { echo "vendor/mineclonia is missing (it is part of the repo)" >&2; exit 1; }

if [ -e "$DEST" ] && [ -n "$(ls -A "$DEST" 2>/dev/null)" ]; then
  grep -q '^title = Destination' "$DEST/game.conf" 2>/dev/null || { echo "refusing to replace $DEST: not empty and not a Destination build" >&2; exit 1; }
  rm -rf "$DEST"
fi
mkdir -p "$DEST"
tar -C "$MC" --exclude=.git -cf - . | tar -C "$DEST" -xf -

for p in "$ROOT"/patches/mineclonia/*.patch; do
  [ -f "$p" ] || continue
  (cd "$DEST" && git apply --whitespace=nowarn "$p") || { echo "PATCH FAILED: $(basename "$p") (upstream changed? see patches/README.md)" >&2; exit 1; }
done

mkdir -p "$DEST/mods/DESTINATION"
printf 'name = DESTINATION\ndescription = The Destination mods: our additions and fixes on top of Mineclonia\n' > "$DEST/mods/DESTINATION/modpack.conf"
for m in "$ROOT"/mods/*/; do cp -r "${m%/}" "$DEST/mods/DESTINATION/"; done

sed -e 's/^title = .*/title = Destination/' \
    -e 's/^description = .*/description = Mineclonia with our mods built in: dimensions, dungeons, bees, tameful pets, villagers as people and more./' \
    "$MC/game.conf" > "$DEST/game.conf"
# Destination's own defaults (the game's minetest.conf: a player's own settings still win)
printf '\n# Destination defaults\nmouse_sensitivity = 0.05\ndoubletap_jump = true\n' >> "$DEST/minetest.conf"
echo "built $DEST ($(ls "$DEST/mods/DESTINATION" | wc -l) of our mods on Mineclonia ${BASE%"${BASE#???????}"})"
