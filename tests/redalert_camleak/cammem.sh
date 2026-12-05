#!/bin/sh
# samples the test client's memory every 5 s: resident memory and graphics memory (kB). Usage: cammem.sh <out> <seconds>
out=$1; end=$(( $(date +%s) + $2 )); : > "$out"
while [ $(date +%s) -lt $end ]; do
  for d in /proc/[0-9]*; do
    c=$(tr '\0' ' ' < $d/cmdline 2>/dev/null)
    case "$c" in *luanti*--go*30111*|*luanti*30111*--go*)
      case "$c" in bwrap*|*flatpak\ run*) continue;; esac
      rss=$(awk '/^VmRSS/{print $2}' $d/status 2>/dev/null); [ -n "$rss" ] || continue
      gpu=$(cat $d/fdinfo/* 2>/dev/null | awk '/^drm-client-id/{id=$2} /^drm-resident-(gtt|vram)/{v[id" "$1]=$2*($3=="MiB"?1024:1)} END{s=0; for(k in v)s+=v[k]; print s}')
      echo "$(date +%s) ${d#/proc/} rss=$rss gpu=$gpu" >> "$out";;
    esac
  done
  sleep 5
done
