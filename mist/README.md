# Mist

[Watch Mist with sound](https://raw.githubusercontent.com/nrempel/night-platform/main/mist/Mist.mp4) · [Assembly](night.s) · [Linux executable](night)

Nine seconds of procedural animation at 1280 × 544, 24 fps. The scene uses the original Night Platform still as an art reference. No image, recorded sound, shared libraries or external scene data are loaded at runtime.

## Build and render

Use x86-64 Linux with AVX, GNU binutils supporting `-z nosectionheader` (tested with 2.44), Bash and FFmpeg with libx264. From the repository root run

```sh
bash mist/assemble
wc -c mist/night
bash mist/render.sh
```

The render script assembles the program and launches four workers. Allow several minutes and about 460 MB of free space for intermediate files. The script overwrites `mist/Mist.mp4` and leaves the raw streams in `mist/frames/`. FFmpeg encodes the streams to H.264 and AAC. It adds no scene elements or audio effects.

The program also runs in a single process without FFmpeg. Its output is binary, so redirect both streams.

```sh
./mist/night >movie.rgb 3>sound.pcm
```

Standard output carries 216 tightly packed RGB24 frames. File descriptor 3 carries 432,000 signed 16-bit little-endian mono samples at 48 kHz. Arguments 0 through 3 select consecutive 54-frame blocks. A worker after the first renders one extra frame internally to initialize the motion blur history.

## Inside the executable

The C prototype used inline x87 instructions and GCC 14. The checked-in source retains compiler-generated routines with hand-written assembly and size optimizations. GNU as and ld alone build the final ELF. The size includes its headers, code, and constants. The working buffers occupy additional RAM.

- A jittered camera ray advances by a distance estimate for up to 115 steps. The same scene function supplies nearby samples for surface normals.
- The station repeats along the tracks. Rays that reach the wet platform reflect upwards with a small ripple perturbation. Light accumulates along each ray near the lanterns. Distance fog and a procedural treeline fill the horizon.
- Polar waves shape the moving petals. A curved stalk and a tendril with a rounded tip share the depth test. Two consecutive frames blend with weights of 3 to 1.
- Detuned tones, noise and a filtered rumble form the soundtrack. The last nine frames cut to black while the sound fades.
