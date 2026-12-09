#!/bin/sh
# Frame times of the shipped game build, one run per graphics variant. Uses a COPY of local/release/luanti in local/tmp/perfengine, never a
# player's world. usage (on the host): sh tools/perf_frames.sh [variant...]   results: local/tmp/perf_frames/<variant>.csv + .log
ROOT=$(cd "$(dirname "$0")/.." && pwd)
E=$ROOT/local/tmp/perfengine; OUT=$ROOT/local/tmp/perf_frames; mkdir -p "$OUT"
conf() { # variant
	shadows=true foliage=true clouds=true waving=true vsync=false
	case "$1" in noshadows) shadows=false;; nofoliage) foliage=false waving=false;; plain) shadows=false foliage=false clouds=false waving=false;; vsync) vsync=true;; esac
	cat <<CONF
enable_dynamic_shadows = $shadows
enable_translucent_foliage = $foliage
enable_waving_leaves = $waving
soft_clouds = $clouds
vsync = $vsync
window_maximized = true
screen_w = 1920
screen_h = 1002
fps_max = 60
fps_max_unfocused = 60
mute_sound = true
mg_name = v7
fixed_map_seed = 4242
CONF
}
newworld() { rm -rf "$E/worlds/perf"; mkdir -p "$E/worlds/perf/worldmods"; cp -r "$ROOT/tests/perf_fly" "$E/worlds/perf/worldmods/"
	printf 'gameid = destination\nbackend = sqlite3\n' > "$E/worlds/perf/world.mt"; }
run() { # variant, log seconds
	conf "$1" > "$E/perf.conf"; : > "$OUT/$1.log"; rm -rf "$OUT/mh"; mkdir -p "$OUT/mh"
	MANGOHUD_CONFIG="autostart_log=30,log_duration=40,log_interval=0,output_folder=$OUT/mh" \
		mangohud --dlsym "$E/bin/luanti" --go --world "$E/worlds/perf" --gameid destination --config "$E/perf.conf" --logfile "$OUT/$1.log" >/dev/null 2>&1 &
	pid=$!
	i=0; while [ $i -lt 240 ]; do grep -q '\[PERF\] DONE' "$OUT/$1.log" && break; kill -0 $pid 2>/dev/null || break; sleep 2; i=$((i+2)); done
	sleep 2; kill $pid 2>/dev/null; wait $pid 2>/dev/null
	f=$(ls "$OUT"/mh/*.csv 2>/dev/null | grep -v summary | head -1); [ -n "$f" ] && cp "$f" "$OUT/$1.csv" || echo "no frame log for $1"
}
[ $# -gt 0 ] || set -- user noshadows nofoliage plain vsync
newworld; run user; cp -r "$E/worlds/perf" "$OUT/world_pristine.tmp"   # first run generates the terrain
for v in "$@"; do
	rm -rf "$E/worlds/perf"; cp -r "$OUT/world_pristine.tmp" "$E/worlds/perf"
	run "$v"; echo "ran $v"
done
rm -rf "$OUT/world_pristine.tmp" "$OUT/mh"
