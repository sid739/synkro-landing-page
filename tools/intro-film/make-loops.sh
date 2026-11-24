#!/usr/bin/env bash
# Builds the homepage's looping videos from the intro film's clips, without the headline:
#   public/reel/reel.{mp4,jpg}      the full-width reel: every shot, cross-faded into a seamless loop
#   public/scenes/<id>.{mp4,jpg}    one shot each for "Same scene, three songs" (src/data/scenes.ts)
# They play darkened or small, so they are small: the reel 960x540, the scenes 768x432, both at 24 fps.
set -euo pipefail
cd "$(dirname "$0")"
source ./grades.sh

TMP=$(mktemp -d)
FADE=0.5 W=960 H=540 CRF=32
trap 'rm -rf "$TMP"' EXIT

# cut <name> <length s> <source file> <start s> <grade> [framing filters]
cut() {
  ffmpeg -loglevel error -y -ss "$4" -t "$2" -i "footage/$3" -an \
    -vf "fps=24,${6:-}${5}scale=$W:$H:force_original_aspect_ratio=increase:flags=lanczos,crop=$W:$H,format=yuv420p" \
    -c:v libx264 -crf 14 -preset fast "$TMP/$1.mp4"
}

# loop <out dir> <out name> <shot length s> <cut name>...: cross-fades each cut into the next and the
# last back into the first, so the loop has no seam. The chain ends with the first cut fading in again,
# and the output is trimmed to start where that fade ends.
loop() {
  local dir=$1 name=$2 len=$3; shift 3
  local inputs=() chain="" prev="[0:v]" offset=0 i=1
  for c in "$@" "$1"; do inputs+=(-i "$TMP/$c.mp4"); done
  for _ in "$@"; do
    offset=$(echo "$offset + $len - $FADE" | bc)
    chain+="${prev}[$i:v]xfade=transition=fade:duration=$FADE:offset=$offset[x$i];"
    prev="[x$i]"; i=$((i + 1))
  done
  local total; total=$(echo "$# * ($len - $FADE)" | bc)
  chain+="${prev}trim=start=$FADE:duration=$total,setpts=PTS-STARTPTS[v]"
  mkdir -p "$dir"
  ffmpeg -loglevel error -y "${inputs[@]}" -filter_complex "$chain" -map "[v]" -c:v libx264 -crf 12 -preset slow "$TMP/master.mp4"
  ffmpeg -loglevel error -y -i "$TMP/master.mp4" -an -c:v libx264 -preset slow -profile:v high -level:v 4.0 -crf $CRF -pix_fmt yuv420p -movflags +faststart "$dir/$name.mp4"
  ffmpeg -loglevel error -y -ss 1 -i "$TMP/master.mp4" -frames:v 1 -q:v 4 "$dir/$name.jpg"
  ls -la "$dir/$name".*
}

# The reel: three seconds of each shot, in the order of `cats` in src/components/Reel.astro.
cut film 3 pexels-7984182.mp4 3.0 "$BRIGHT" "crop=2160:1215:0:1500,"
cut tv 3 pexels-4009974.mp4 5.0 "$LIGHT"
cut ads 3 pexels-2583472.mp4 0.55 "$CLEAR"
cut trailers 3 pexels-20209228.mp4 1.0 "$BRIGHT"
cut games 3 pexels-6739005.mp4 1.0 "$LIGHT"
cut streaming 3 pexels-8042290.mp4 2.0 "$BRIGHT"
cut anything 3 pexels-11999586.mp4 0.9 "$LIGHT"
loop ../../public/reel reel 3 film tv ads trailers games streaming anything

# The scenes: eight seconds of one shot each, looped on itself.
W=768 H=432 CRF=34
cut sofa 8 pexels-4009974.mp4 4.0 "$LIGHT"
cut splash 8 pexels-2583472.mp4 0.4 "$CLEAR"
cut sparks 8 pexels-20209228.mp4 0.6 "$BRIGHT"
loop ../../public/scenes sofa 8 sofa
loop ../../public/scenes splash 8 splash
loop ../../public/scenes sparks 8 sparks
