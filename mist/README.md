# Day of the Triffids in x86 assembly

[Watch Mist with sound](https://raw.githubusercontent.com/nrempel/night-platform/main/mist/Mist.mp4) · [Assembly](night.s) · [Linux executable](night)

[Full-resolution frame](station.jpg)

Nine seconds of procedural animation at 1280 × 544, 24 fps. The scene uses the original Night Platform still as an art reference. No image, recorded sound, shared libraries or external scene data are loaded at runtime.

## Build and render

Use x86-64 Linux with GNU binutils supporting `-z nosectionheader` (tested with 2.44), Bash and FFmpeg with libx264. From the repository root run

```sh
bash mist/assemble
wc -c mist/night
bash mist/render.sh
```

The render script assembles the program and launches four workers. Allow ten minutes or more and about 460 MB of free space for intermediate files. The script overwrites `mist/Mist.mp4` and leaves the raw streams in `mist/frames/`. FFmpeg encodes the streams to H.264 and AAC. It adds no scene elements or audio effects.

The program also runs in a single process without FFmpeg. Its output is binary, so redirect both streams.

```sh
./mist/night >movie.rgb 3>sound.pcm
```

Standard output carries 216 tightly packed RGB24 frames. File descriptor 3 carries 432,000 signed 16-bit little-endian mono samples at 48 kHz. Arguments 0 through 3 select consecutive 54-frame blocks. A worker after the first renders one extra frame internally to initialize the motion blur history.

## Inside the executable

The C prototype used inline x87 instructions and GCC 14. The checked-in source retains compiler-generated routines with hand-written assembly and size optimizations. GNU as and ld alone build the final ELF. The 4,089 bytes include headers, code, and constants. The working buffers occupy additional RAM.

- A jittered camera ray advances by a distance estimate for up to 115 steps. The same scene function supplies nearby samples for surface normals.
- Each six-metre bay contains a recessed window pair, a fluted column, a diagonal brace, a hanging globe, and a metal reflector. A second distance test cuts window openings into the solid wall. Sine bands define the glazing bars and masonry courses. Rays that reach the wet platform reflect upwards with a small ripple perturbation. Light accumulates along each ray near the lanterns. Distance fog and a procedural treeline fill the horizon.
- Polar waves shape the moving petals. A curved stalk and a tendril with a rounded tip share the depth test. Two consecutive frames blend with weights of 3 to 1.
- Detuned tones, noise and a filtered rumble form the soundtrack. The last nine frames cut to black while the sound fades.

## Size check

```sh
bash mist/assemble
cmp mist/night <(git show HEAD:mist/night)
readelf -l mist/night
```

The supplied build uses GNU binutils 2.44. The linker puts constants and instructions in a read-only executable segment, reserves uninitialized working memory separately, and marks the stack non-executable. No runtime unpacker is used. File size can vary with other assembler or linker versions.

[First cut](https://raw.githubusercontent.com/nrempel/night-platform/ca4aa26/mist/Mist.mp4) · [First-cut assembly](https://github.com/nrempel/night-platform/blob/ca4aa26/mist/night.s)
