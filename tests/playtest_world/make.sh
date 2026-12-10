#!/bin/sh
# Builds the play-test world with the release engine. Usage (on the host): make.sh <new world dir> [verify]
set -e
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
W="$1"; [ -n "$W" ] || { echo "usage: make.sh <new world dir> [verify]"; exit 2; }
[ -e "$W" ] && { echo "refusing: $W exists"; exit 2; }
mkdir -p "$W/worldmods/playtest_world" "$ROOT/local/tmp"
cp "$ROOT/tests/playtest_world/init.lua" "$ROOT/tests/playtest_world/mod.conf" "$W/worldmods/playtest_world/"
printf 'gameid = destination\nbackend = sqlite3\nplayer_backend = sqlite3\nauth_backend = sqlite3\nmod_storage_backend = sqlite3\nworld_name = %s\ncreative_mode = true\nenable_damage = true\nserver_announce = false\nmc_feature_identifiable = true\nmc_feature_peaceandquiet = true\nload_mod_wm_music = true\ngame_mode = creative\n' "$(basename "$W")" > "$W/world.mt"
printf 'mg_name = flat\nseed = 4242\nwater_level = 1\nmgflat_spflags = nolakes,nohills\nmgflat_ground_level = 8\nmgflat_lake_threshold = 0\nmgflat_lake_steepness = 48\nmgflat_hill_threshold = 0.45\nmgflat_hill_steepness = 64\n[end_of_params]\n' > "$W/map_meta.txt"
printf 'server_announce = false\ncreative_mode = true\nenable_damage = false\nmax_forceloaded_blocks = 2000\n' > "$ROOT/local/tmp/playtest.conf"
[ "$2" = verify ] && echo 'testworld_verify = true' >> "$ROOT/local/tmp/playtest.conf"
rm -f "$ROOT/local/tmp/playtest.log"
timeout -s TERM 600 "$ROOT/local/release/luanti/bin/luanti" --server --gameid destination --world "$W" --config "$ROOT/local/tmp/playtest.conf" --port 30111 --logfile "$ROOT/local/tmp/playtest.log" > /dev/null 2>&1 || true
grep -E "TESTWORLD|ERROR\[" "$ROOT/local/tmp/playtest.log" | sed 's/^[0-9: -]*//' | head -80
