#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <recording>" >&2
  exit 1
fi

in="$1"
dir="$(dirname "$in")"
name="$(basename "$in")"
base="$dir/${name%.*}"

ffmpeg -i "$in" \
  -filter_complex "[0:v]split=2[a][b];[a]crop=2560:1440:0:0[screen];[b]crop=1920:1080:0:1440[cam]" \
  -map "[screen]" -c:v h264_nvenc -preset p7 -tune hq -rc vbr -cq 16 -b:v 0 "${base}_screen.mp4" \
  -map "[cam]"    -c:v h264_nvenc -preset p7 -tune hq -rc vbr -cq 16 -b:v 0 "${base}_cam.mp4" \
  -map 0:a -c:a copy "${base}_audio.m4a"
