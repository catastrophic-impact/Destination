#!/bin/sh
# Frame times of the shipped build circling a village, one run per shadow variant, with the engine profiler in the log. Works on a COPY of
# the given world (never the original) and of the build's settings. usage (on the host): sh tools/perf_village.sh <worlddir> [variant...]
# variants: shaders(see below) off on cheap(all three) tex dist filt bits16 slow   results: local/tmp/perf_village/<variant>.csv + .log
ROOT=$(cd "$(dirname "$0")/.." && pwd)
E=$ROOT/local/tmp/perfengine; OUT=$ROOT/local/tmp/perf_village; mkdir -p "$OUT"
SRC=$1; shift
[ -f "$SRC/world.mt" ] || { echo "no world at $SRC"; exit 1; }
[ $# -gt 0 ] || set -- off on cheap slow
conf() { # variant
	grep -v -E '^(enable_dynamic_shadows|shadow_|window_maximized|screen_|fps_max|mute_sound)' "$ROOT/local/release/luanti/minetest.conf"
	cat <<CONF
window_maximized = true
screen_w = 1920
screen_h = 1002
fps_max = 60
fps_max_unfocused = 60
mute_sound = true
perf_fly_here = true
profiler_print_interval = 10
debug_log_level = info
CONF
	case "$1" in
		off) echo 'enable_dynamic_shadows = false';;
		on) echo 'enable_dynamic_shadows = true';;
		cheap) printf 'enable_dynamic_shadows = true\nshadow_map_texture_size = 1024\nshadow_map_max_distance = 93\nshadow_filters = 0\n';;
		tex) printf 'enable_dynamic_shadows = true\nshadow_map_texture_size = 1024\n';;
		dist) printf 'enable_dynamic_shadows = true\nshadow_map_max_distance = 93\n';;
		filt) printf 'enable_dynamic_shadows = true\nshadow_filters = 0\n';;
		bits16) printf 'enable_dynamic_shadows = true\nshadow_map_texture_32bit = false\n';;
		allobj) printf 'enable_dynamic_shadows = true\nshadow_object_distance = 10000\n';; # as before patch 0004
		slow) printf 'enable_dynamic_shadows = true\nshadow_update_frames = 32\n';;
		*) echo 'enable_dynamic_shadows = true';;
	esac
}
k=0
for v in "$@"; do
	k=$((k+1)); n=$v; [ -n "$REPEAT" ] && n=$k$v
	# PERF_SHADERS=<dir>: variant "shaders" runs with the files from <dir> laid over the build's client/shaders (every other run: the build's)
	cp -r "$ROOT/local/release/luanti/client/shaders/." "$E/client/shaders/"
	[ "$v" = shaders ] && cp -r "$PERF_SHADERS/." "$E/client/shaders/"
	W=$E/worlds/village; rm -rf "$W"; cp -r "$SRC" "$W"; mkdir -p "$W/worldmods"; cp -r "$ROOT/tests/perf_fly" "$W/worldmods/"
	conf "$v" > "$E/perf.conf"; : > "$OUT/$n.log"; rm -rf "$OUT/mh"; mkdir -p "$OUT/mh"
	MANGOHUD_CONFIG="autostart_log=25,log_duration=40,log_interval=0,output_folder=$OUT/mh" \
		mangohud --dlsym "$E/bin/luanti" --go --world "$W" --gameid destination --config "$E/perf.conf" --logfile "$OUT/$n.log" >/dev/null 2>&1 &
	pid=$!
	i=0; while [ $i -lt 240 ]; do grep -q '\[PERF\] DONE' "$OUT/$n.log" && break; kill -0 $pid 2>/dev/null || break; sleep 2; i=$((i+2)); done
	sleep 2; kill $pid 2>/dev/null; wait $pid 2>/dev/null
	f=$(ls "$OUT"/mh/*.csv 2>/dev/null | grep -v summary | head -1); [ -n "$f" ] && cp "$f" "$OUT/$n.csv" || echo "no frame log for $v"
	echo "ran $v"
done
rm -rf "$OUT/mh" "$E/worlds/village"
