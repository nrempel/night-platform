#!/bin/bash
set -euo pipefail
ffmpeg -y -loglevel error -i generated_images/*.png -s 1408x792 -pix_fmt bgra -f rawvideo plate.raw
as --64 station.s -o station.o
ld station.o -o station
./station 3>sound.pcm | ffmpeg -y -loglevel error -f rawvideo -pixel_format bgra -video_size 1280x720 -framerate 24 -i - -c:v libx264 -preset fast -crf 16 -pix_fmt yuv420p silent.mp4
ffmpeg -y -loglevel error -i silent.mp4 -f s16le -ar 48000 -ac 1 -i sound.pcm -c:v copy -c:a aac -b:a 160k -movflags +faststart Night-Platform.mp4
