# Day of the Triffids in x86 assembly

A nine-second botanical horror short set on a deserted railway platform. A flower reaches through the rain as the storm closes in.

## Mist · 4 KiB edition

[![Watch Mist, a station lit by amber windows and hanging lamps](mist/preview.gif)](https://raw.githubusercontent.com/nrempel/night-platform/main/mist/Mist.mp4)

[Watch Mist with sound (MP4)](https://raw.githubusercontent.com/nrempel/night-platform/main/mist/Mist.mp4) · [Source and build instructions](mist/) · [Linux executable](mist/night)

The new edition renders the entire scene from equations, including the moving flower, rain, lights, reflections and sound.

## Original film

[Download the film (MP4, 7.8 MB)](https://raw.githubusercontent.com/nrempel/night-platform/main/Night-Platform.mp4) · [Read the assembly](station.s) · [Download the whole project](https://github.com/nrempel/night-platform/archive/refs/heads/main.zip)

## How it works

The x86-64 Linux program in `station.s` renders a moving tendril, rain, camera motion and lightning over a generated still. It synthesizes the soundtrack from oscillators and filtered noise. FFmpeg converts the backdrop to raw pixels and packages the rendered frames and audio as H.264 and AAC at 1280 × 720, 24 fps.

## Build

On x86-64 Linux with Bash, GNU binutils and FFmpeg with libx264, run `bash build.sh` from the project directory. This replaces `Night-Platform.mp4` in that directory. The renderer writes BGRA frames to standard output and mono 48 kHz PCM audio to file descriptor 3.
