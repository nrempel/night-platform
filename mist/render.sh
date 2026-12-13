#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bash assemble
test "$(stat -c%s night)" -le 4096
mkdir -p frames
for i in 0 1 2 3; do
  ./night "$i" >frames/$i.rgb 3>frames/$i.pcm &
  pid[$i]=$!
done
for i in 0 1 2 3; do
  wait "${pid[$i]}"
  test "$(stat -c%s frames/$i.rgb)" = 112803840
done
cat frames/{0,1,2,3}.rgb | ffmpeg -v error -y -f rawvideo -pixel_format rgb24 -video_size 1280x544 -framerate 24 -i - -f s16le -ar 48000 -ac 1 -i frames/0.pcm -c:v libx264 -crf 15 -preset fast -pix_fmt yuv420p -c:a aac -b:a 160k -movflags +faststart Mist.mp4
