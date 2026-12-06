#!/bin/sh
# build_luanti.sh <dest> : builds Luanti (the commit in patches/luanti/BASE.txt) + patches/luanti/*.patch as a portable, run-in-place
#   Linux build into <dest> (usually local/release/luanti): bin/luanti, its data folders and the libraries it needs in lib/ (rpath $ORIGIN/../lib).
# Run it INSIDE the build box (Ubuntu 22.04 with the build dependencies, see local/DEVNOTES_ENGINE.md / install.sh), or let install.sh do it.
# Needs: sh, git, tar, cmake, g++, make, patchelf and the Luanti build libraries. Builds LuaJIT itself when $LUAJIT_PREFIX has none
# (Ubuntu 22.04's LuaJIT is too old for Luanti 5.18). The build tree lives in local/tmp/luanti_build (incremental; safe to delete).
set -e
ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
DEST="${1:?usage: build_luanti.sh <dest>}"
case "$DEST" in /*) ;; *) DEST="$PWD/$DEST" ;; esac
BASE=$(awk '{print $1; exit}' "$ROOT/patches/luanti/BASE.txt")
REF="$ROOT/vendor/luanti"
WORK="$ROOT/local/tmp/luanti_build"
SRC="$WORK/src"; BUILD="$WORK/build"
JOBS="${JOBS:-$(nproc 2>/dev/null || echo 4)}"
LUAJIT_COMMIT=96f7b297326e9fd454b7186c6858b2773f94a0dc   # LuaJIT v2.1 branch, the one Luanti 5.18 was tested with here
# LuaJIT compiles its install prefix into the library: it is built for /usr/local and only STAGED under the box home (no local path ships)
LUAJIT_STAGE="${LUAJIT_STAGE:-$HOME/deps/luajit-stage}"
LUAJIT_PREFIX="${LUAJIT_PREFIX:-$LUAJIT_STAGE/usr/local}"
say() { printf '\n== %s\n' "$*"; }

# 1. source: vendor/luanti = the pristine tree at the commit in patches/luanti/BASE.txt (part of the repo)
[ -f "$REF/CMakeLists.txt" ] || { echo "vendor/luanti is missing (it is part of the repo)" >&2; exit 1; }

# 2. LuaJIT
if [ ! -f "$LUAJIT_PREFIX/lib/libluajit-5.1.so" ]; then
  say "building LuaJIT $LUAJIT_COMMIT into $LUAJIT_STAGE"
  LJ="$WORK/luajit-src"; mkdir -p "$LJ"; git -C "$LJ" init -q 2>/dev/null || true
  git -C "$LJ" fetch -q --depth 1 https://github.com/LuaJIT/LuaJIT "$LUAJIT_COMMIT"; git -C "$LJ" checkout -q FETCH_HEAD
  make -C "$LJ" clean >/dev/null; make -C "$LJ" -j"$JOBS" XCFLAGS=-DLUAJIT_ENABLE_GC64 PREFIX=/usr/local >/dev/null
  make -C "$LJ" install PREFIX=/usr/local DESTDIR="$LUAJIT_STAGE" >/dev/null
fi

# 3. patched source copy (mtimes are kept, so an unchanged tree is not rebuilt)
say "source + patches"
rm -rf "$SRC"; mkdir -p "$SRC" "$BUILD"
tar -C "$REF" --exclude=.git -cf - . | tar -C "$SRC" -xf -
for p in "$ROOT"/patches/luanti/*.patch; do
  [ -f "$p" ] || continue
  # git apply SKIPS files silently (exit 0) when a patch has "diff --git" headers and the tree sits inside another repo: refuse such patches
  out=$(cd "$SRC" && git apply -v --whitespace=nowarn "$p" 2>&1) || { echo "$out" >&2; echo "PATCH FAILED: $(basename "$p") (upstream changed? see patches/README.md)" >&2; exit 1; }
  case "$out" in *"Skipped patch"*) echo "$out" >&2; echo "PATCH SKIPPED: $(basename "$p") (use plain --- a/ +++ b/ headers, no 'diff --git')" >&2; exit 1 ;; esac
  echo "applied $(basename "$p")"
done

# 4. build (client binary; it also runs a dedicated server with --server)
say "cmake + make (-j$JOBS), this takes a while the first time"
cmake -S "$SRC" -B "$BUILD" -DRUN_IN_PLACE=TRUE -DBUILD_CLIENT=TRUE -DBUILD_SERVER=FALSE -DBUILD_UNITTESTS=FALSE -DBUILD_BENCHMARKS=FALSE \
  -DCMAKE_BUILD_TYPE=Release -DENABLE_CURL=TRUE -DLUA_INCLUDE_DIR="$LUAJIT_PREFIX/include/luajit-2.1" -DLUA_LIBRARY="$LUAJIT_PREFIX/lib/libluajit-5.1.so" \
  -DCMAKE_BUILD_RPATH='$ORIGIN/../lib' -DCMAKE_CXX_FLAGS="-ffile-prefix-map=$SRC=luanti -ffile-prefix-map=$HOME=~" -DCMAKE_C_FLAGS="-ffile-prefix-map=$SRC=luanti -ffile-prefix-map=$HOME=~" >/dev/null
cmake --build "$BUILD" -j"$JOBS" 2>&1 | grep -E "error|Error|warning: unused|Linking|\[100%\]" | tail -5
BIN="$SRC/bin/luanti"; [ -x "$BIN" ] || BIN=$(find "$SRC/bin" "$BUILD" -name luanti -type f -perm -u+x 2>/dev/null | head -1)
[ -x "$BIN" ] || { echo "build produced no luanti binary" >&2; exit 1; }

# 5. assemble the portable folder (only a folder that is empty or already one of ours is replaced)
say "assembling $DEST"
if [ -e "$DEST" ] && [ -n "$(ls -A "$DEST" 2>/dev/null)" ]; then
  [ -f "$DEST/.minecloned-luanti" ] || { echo "refusing to replace $DEST: not empty and not a build of this script" >&2; exit 1; }
  # keep what the player owns: worlds, games, mods, config, cache, clientmods
  find "$DEST" -mindepth 1 -maxdepth 1 ! -name worlds ! -name games ! -name mods ! -name clientmods ! -name skindependence ! -name cache ! -name minetest.conf ! -name '.minecloned-luanti' -exec rm -rf {} +
fi
mkdir -p "$DEST/bin" "$DEST/lib" "$DEST/worlds" "$DEST/games" "$DEST/mods" "$DEST/clientmods"
cp "$BIN" "$DEST/bin/luanti"
for d in builtin client fonts locale textures; do [ -d "$SRC/$d" ] && cp -r "$SRC/$d" "$DEST/"; done
cp "$SRC/LICENSE.txt" "$DEST/" 2>/dev/null || true
cp "$SRC/minetest.conf.example" "$DEST/" 2>/dev/null || true
# our client mods (clientmods/ in the repo; the launcher writes the player data into them and lists them in clientmods/mods.conf)
if [ -d "$ROOT/clientmods" ]; then
  for m in "$ROOT"/clientmods/*/; do [ -d "$m" ] && { mkdir -p "$DEST/clientmods/$(basename "$m")"; cp -r "$m". "$DEST/clientmods/$(basename "$m")/"; }; done
fi
printf '%s\n' "$BASE" > "$DEST/.minecloned-luanti"

# libraries: everything the binary needs except the C library and the graphics/audio/window stack of the host machine
# libstdc++/libgcc_s stay with the host: the host's graphics driver (Mesa) needs a NEWER one than this build box has, and an older bundled copy breaks window creation
SKIP='libstdc\+\+|libgcc_s|ld-linux|/libc\.so|/libm\.so|/libdl|/libpthread|/librt\.|/libutil|/libresolv|/libnsl|libGL|libEGL|libOpenGL|libGLX|libGLdispatch|libX|libxcb|libdrm|libgbm|libwayland|libasound|libpulse|libvulkan|libudev|libdbus|libsystemd|libxkb|libffi|libgcrypt|libgpg-error|liblz4|liblzma|libcap'
n=0; s=0
for lib in $(ldd "$DEST/bin/luanti" | awk '/=> \//{print $3}'); do
  if echo "$lib" | grep -Eq "$SKIP"; then s=$((s+1)); continue; fi
  cp -L "$lib" "$DEST/lib/"; n=$((n+1))
done
# every bundled library looks for its own dependencies next to itself, the binary only in ../lib (no path of the build machine stays in it)
command -v patchelf >/dev/null || { echo "patchelf is missing (sudo apt install patchelf)" >&2; exit 1; }
patchelf --set-rpath '$ORIGIN/../lib' "$DEST/bin/luanti"
for f in "$DEST"/lib/*; do patchelf --set-rpath '$ORIGIN' "$f" 2>/dev/null || true; done
echo "built $DEST ($(du -sh "$DEST" | cut -f1)): $n libraries bundled, $s left to the host"
