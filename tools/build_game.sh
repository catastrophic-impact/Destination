#!/bin/sh
# build_game.sh <dest> : build the game "Destination" into <dest> (usually .../games/destination).
#   = Mineclonia (reference/mineclonia, fetched at the commit in patches/BASE.txt when missing) + patches/mineclonia/*.patch
#     + our mods (mods/*) as the modpack mods/DESTINATION + a game.conf titled Destination.
# Needs only sh, git, tar. An existing <dest> is replaced, but only when it is empty or already a Destination build.
set -e
ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
DEST="${1:?usage: build_game.sh <dest>}"
MC="$ROOT/reference/mineclonia"
BASE=$(tr -d ' \n' < "$ROOT/patches/BASE.txt")

if [ ! -d "$MC/.git" ]; then
  echo "fetching Mineclonia $BASE into reference/mineclonia ..."
  mkdir -p "$MC"; git -C "$MC" init -q
  git -C "$MC" fetch -q --depth 1 https://github.com/mineclonia-mirror/mineclonia "$BASE"
  git -C "$MC" checkout -q FETCH_HEAD
fi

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
echo "built $DEST ($(ls "$DEST/mods/DESTINATION" | wc -l) of our mods on Mineclonia ${BASE%"${BASE#???????}"})"
