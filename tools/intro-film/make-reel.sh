#!/usr/bin/env bash
# Builds the homepage's full-width reel (public/reel/): the intro film's shots, three seconds each and
# without the headline, cross-faded into a seamless loop. It plays darkened behind a headline, so it is
# small (960x540, 24 fps). Writes reel.mp4 and reel.jpg.
set -euo pipefail
cd "$(dirname "$0")"
source ./grades.sh

OUT=../../public/reel TMP=$(mktemp -d)
LEN=3 FADE=0.5 W=960 H=540
mkdir -p "$OUT"

# shot <source file> <start s> <grade> [framing filters], in the order they play. The categories in
# src/components/Reel.astro follow the same order.
n=0
shot() {
  ffmpeg -loglevel error -y -ss "$2" -t "$LEN" -i "footage/$1" -an \
    -vf "fps=24,${4:-}${3}scale=$W:$H:force_original_aspect_ratio=increase:flags=lanczos,crop=$W:$H,format=yuv420p" \
    -c:v libx264 -crf 14 -preset fast "$TMP/$n.mp4"
  n=$((n + 1))
}
shot pexels-7984182.mp4 3.0 "$BRIGHT" "crop=2160:1215:0:1500,"   # Film
shot pexels-4009974.mp4 5.0 "$LIGHT"                             # TV
shot pexels-2583472.mp4 0.55 "$CLEAR"                            # Ads
shot pexels-20209228.mp4 1.0 "$BRIGHT"                           # Trailers
shot pexels-6739005.mp4 1.0 "$LIGHT"                             # Games
shot pexels-8042290.mp4 2.0 "$BRIGHT"                            # Streaming
shot pexels-11999586.mp4 0.9 "$LIGHT"                            # Anything

# Cross-fade each shot into the next, then the last back into the first, so the loop has no seam: the
# chain ends with the first shot fading in, and the output is trimmed to start where that fade ends.
inputs=() chain="" prev="[0:v]" offset=0
for i in $(seq 0 $((n - 1))); do inputs+=(-i "$TMP/$i.mp4"); done
inputs+=(-i "$TMP/0.mp4")
for i in $(seq 1 $n); do
  offset=$(echo "$offset + $LEN - $FADE" | bc)
  chain+="${prev}[$i:v]xfade=transition=fade:duration=$FADE:offset=$offset[x$i];"
  prev="[x$i]"
done
total=$(echo "$n * ($LEN - $FADE)" | bc)
chain+="${prev}trim=start=$FADE:duration=$total,setpts=PTS-STARTPTS[v]"
ffmpeg -loglevel error -y "${inputs[@]}" -filter_complex "$chain" -map "[v]" -c:v libx264 -crf 12 -preset slow "$TMP/master.mp4"

ffmpeg -loglevel error -y -i "$TMP/master.mp4" -an -c:v libx264 -preset slow -profile:v high -level:v 4.0 -crf 32 -pix_fmt yuv420p -movflags +faststart "$OUT/reel.mp4"
rm -f "$OUT/reel.webm"
ffmpeg -loglevel error -y -ss 1 -i "$TMP/master.mp4" -frames:v 1 -q:v 4 "$OUT/reel.jpg"
rm -rf "$TMP"
ls -la "$OUT"
