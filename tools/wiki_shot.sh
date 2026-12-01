#!/bin/sh
# wiki_shot.sh <in.png from lt shots> <wiki/img/shots/<mod>/<name>.jpg>: cut the game window out of the screen grab (no title bar, no black frame, no boss bar at the top,
# no experience bar) and save a 1280 px wide JPEG for the wiki.
in="$1"; out="$2"; crop="${3:-1900:876:68:118}"   # optional 3rd argument: crop=w:h:x:y (screen pixels)
mkdir -p "$(dirname "$out")"
ffmpeg -y -loglevel error -i "$in" -vf "crop=$crop,scale='min(1280,iw)':-2" -q:v 3 "$out" && echo "$out"
