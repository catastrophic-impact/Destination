#!/bin/sh
# install.sh - set up the build environment and build the Luanti Launcher + a portable release folder.
#
#   ./install.sh               everything: box, tools, npm install, tests, AppImage, Luanti engine, local/release/ folder
#   ./install.sh setup         only the distrobox + Node + npm install
#   ./install.sh build         only tests + AppImage + the Rust launcher (box must exist)
#   ./install.sh rust          only the Rust launcher (launcher_rs/) -> local/release/destination-launcher
#   ./install.sh engine        only our Luanti engine -> local/release/luanti (box must exist; first build takes a while)
#   ./install.sh release       only assemble local/release/ from the last build
#
# What it does:
#   1. creates the distrobox "luanti-box" (Ubuntu 22.04) with its OWN home folder ~/boxes/luanti-box (nothing is written to your real home)
#   2. installs the build tools in the box (apt packages, Node 20.18.1 into the box home) and runs `npm install` in launcher/
#   3. runs the launcher tests and `npm run dist` (-> local/release/LuantiLauncher-<version>-x86_64.AppImage), then installs Rust (rustup, in the box home)
#      and builds the Rust launcher launcher_rs/ (one static-ish binary, font inside, no GPU) -> local/release/destination-launcher
#   4. builds OUR Luanti (tools/build_luanti.sh: pinned upstream + patches/luanti, run-in-place, libraries bundled) -> local/release/luanti
#   5. collects local/release/: the AppImage, luanti/ (the engine), games/destination (the built game), LICENSE, CREDITS.md, README.txt
# Safe to run again: an existing box is reused, finished steps are skipped or repeated harmlessly.
# Needs on the host: distrobox + podman (or docker). Override with LUANTI_BOX=<name> and LUANTI_BOX_HOME=<dir>.
set -eu

# From a flatpak sandbox (VS Code) run on the host instead.
if [ -n "${FLATPAK_ID:-}" ] && [ -z "${INSTALL_ON_HOST:-}" ]; then
  exec flatpak-spawn --host env INSTALL_ON_HOST=1 "$0" "$@"
fi

ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
BOX=${LUANTI_BOX:-luanti-box}
BOX_HOME=${LUANTI_BOX_HOME:-$HOME/boxes/$BOX}
IMAGE=docker.io/library/ubuntu:22.04
NODE_VER=20.18.1
NODE_DIR=node-v$NODE_VER-linux-x64
STEP=${1:-all}

say() { printf '\n== %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
inbox() { distrobox enter "$BOX" -- sh -c "$1"; }

setup() {
  command -v distrobox >/dev/null 2>&1 || die "distrobox is not installed (https://distrobox.it)."
  command -v podman >/dev/null 2>&1 || command -v docker >/dev/null 2>&1 || die "podman (or docker) is not installed."

  say "Distrobox '$BOX' with its own home $BOX_HOME"
  if distrobox list 2>/dev/null | awk -F'|' 'NR>1 {gsub(/ /,"",$2); print $2}' | grep -qx "$BOX"; then
    echo "already exists, reusing it"
  else
    mkdir -p "$BOX_HOME"
    distrobox create --name "$BOX" --image "$IMAGE" --home "$BOX_HOME" --yes
  fi

  say "System packages (inside the box)"
  inbox "sudo apt-get update -y && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl xz-utils unzip rsync git \
    g++ make cmake pkg-config patchelf gettext libc6-dev libpng-dev libjpeg-dev libgl1-mesa-dev libsqlite3-dev libogg-dev libvorbis-dev libopenal-dev \
    libcurl4-gnutls-dev libfreetype6-dev zlib1g-dev libgmp-dev libjsoncpp-dev libzstd-dev libsdl2-dev libzip-dev libxi-dev libxkbcommon-dev \
    libgtk-3-0 libnss3 libatk-bridge2.0-0 libcups2 libdrm2 libgbm1 libasound2 libxss1 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 libxkbcommon0 libpango-1.0-0 libcairo2"

  say "Node $NODE_VER (inside the box home)"
  inbox "set -e; cd \"\$HOME\"
    if [ -x $NODE_DIR/bin/node ]; then echo 'already installed'; else
      curl -fsSLO https://nodejs.org/dist/v$NODE_VER/$NODE_DIR.tar.xz
      curl -fsSLO https://nodejs.org/dist/v$NODE_VER/SHASUMS256.txt
      grep \" $NODE_DIR.tar.xz\$\" SHASUMS256.txt | sha256sum -c -
      tar xf $NODE_DIR.tar.xz && rm -f $NODE_DIR.tar.xz SHASUMS256.txt
    fi"

  say "npm install (launcher/)"
  inbox "export PATH=\$HOME/$NODE_DIR/bin:\$PATH; cd '$ROOT/launcher' && npm install"
}

build() {
  say "Launcher tests"
  inbox "export PATH=\$HOME/$NODE_DIR/bin:\$PATH; cd '$ROOT/launcher' && npm test"
  say "AppImage (npm run dist)"
  inbox "export PATH=\$HOME/$NODE_DIR/bin:\$PATH; cd '$ROOT/launcher' && npm run dist"
  rust
}

rust() {
  say "Rust launcher (launcher_rs): tests + release build -> local/release/destination-launcher"
  inbox "if [ ! -x \$HOME/.cargo/bin/cargo ]; then curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal; fi
    . \$HOME/.cargo/env; cd '$ROOT/launcher_rs' && cargo test --release && cargo build --release"
  mkdir -p "$ROOT/local/release"
  cp "$ROOT/launcher_rs/target/release/destination-launcher" "$ROOT/local/release/destination-launcher"
  chmod +x "$ROOT/local/release/destination-launcher"
}

engine() {
  say "Luanti engine (tools/build_luanti.sh -> local/release/luanti)"
  inbox "cd '$ROOT' && sh tools/build_luanti.sh local/release/luanti"
}

release() {
  say "local/release/ folder (the AppImage is built straight into it; launcher-data/ there is kept)"
  APP=$(ls "$ROOT"/local/release/LuantiLauncher-*-x86_64.AppImage 2>/dev/null | sort | tail -n 1 || true)
  [ -n "$APP" ] || die "no AppImage in local/release/ - run ./install.sh build first."
  mkdir -p "$ROOT/local/release/games"
  sh "$ROOT/tools/build_game.sh" "$ROOT/local/release/games/destination"
  rm -rf "$ROOT/local/release/textures"; cp -r "$ROOT/vendor/textures" "$ROOT/local/release/textures" # texture packs the launcher offers (REFI)
  cp "$ROOT/LICENSE" "$ROOT/CREDITS.md" "$ROOT/local/release/"
  sh "$ROOT/tools/wiki_build.sh" >/dev/null || die "wiki build failed (tools/wiki_build.sh)" # bundles wiki/ and copies it to local/release/wiki (the launcher's Wiki tab)
  cat > "$ROOT/local/release/README.txt" <<'TXT'
Luanti Launcher (portable)

1. Start destination-launcher (the new launcher: one file, needs nothing installed, no graphics driver features). It may need to be made
   executable: chmod +x destination-launcher.
   The older launcher is still included: LuantiLauncher-*.AppImage (needs libfuse2 outside SteamOS).
2. The launcher keeps its settings next to itself (launcher-data/). Nothing is written to your home folder.
3. luanti/ is our own Luanti (the launcher uses only this one; its worlds, games, mods and music live inside it).
   games/destination is the game (Mineclonia with our mods built in); the launcher installs it into luanti/ (Play tab banner, Settings > Games).
   Other mods and games: use the Get more tab, or "Open mods folder" / "Open games folder".
4. textures/ holds the texture packs that come with the game (REFI Textures). Pick one per world when you create it or in World settings.
5. wiki/ is the wiki (the launcher's Wiki tab opens it; you can also open wiki/index.html in a browser).
Licenses: LICENSE and CREDITS.md.
TXT
  chmod +x "$ROOT/local/release/$(basename "$APP")"
  echo "local/release/:"; ls -1 "$ROOT/local/release" | sed 's/^/  /'; echo "  games/destination: $(ls -1 "$ROOT/local/release/games/destination/mods/DESTINATION" | wc -l) of our mods"
}

case "$STEP" in
  all) setup; build; engine; release ;;
  engine) engine ;;
  setup) setup ;;
  build) build ;;
  rust) rust ;;
  release) release ;;
  *) sed -n 2,13p "$0"; exit 2 ;;
esac
say "done"
