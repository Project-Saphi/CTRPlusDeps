# CTRPlusDeps

Third-party libraries for CTRPlus, as pinned sources and as prebuilt release archives. CTRPlus's release builds
download an archive from here (its `CTR_PREBUILT_DEPS` option) instead of compiling these libraries, which took most
of a cold build.

## Contents

| Folder | Library | Upstream commit | Licence |
| --- | --- | --- | --- |
| `ffmpeg/` | FFmpeg 8.1.2 | `1a748fe2cd43e3ead22fafb1b5b7d77f153898a8` | LGPL 2.1 or later (`ffmpeg/COPYING.LGPLv2.1`, `ffmpeg/LICENSE.md`) |
| `sdl/` | SDL 3 | `fa2c02bb6e21974a89ea9824bc53c9932abe5f9c` | zlib (`sdl/LICENSE.txt`) |
| `bgfx/bgfx/` | bgfx | `b0e9cbd11041a602067ef00b22a281a922f8e1b2` | BSD 2-clause (`bgfx/bgfx/LICENSE`); its `3rdparty` folder holds code under the licences beside it |
| `bgfx/bx/` | bx | `59d9249854f1f588dc9e7a79549fe954bcd8a5e7` | BSD 2-clause (`bgfx/bx/LICENSE`) |
| `bgfx/bimg/` | bimg | `a1a2ae3c129d8c33e765eecd91801bffd985c317` | BSD 2-clause (`bgfx/bimg/LICENSE`) |
| `bgfx/bgfx.cmake/` | bgfx.cmake (archived) | `a952acef35b431a39c790d39736867c515f32aff` | CC0 (`bgfx/bgfx.cmake/LICENSE`) |

Each folder was first committed exactly as upstream's archive of that commit, and every change since is its own commit,
so `git log -p -- <folder>` shows all of them:

- FFmpeg: the PlayStation's ADPCM rounding and clipped history in `libavcodec/adpcm.c` (the console shifts each
  predictor product on its own and keeps the clipped sample).
- bgfx: Vulkan accepts a capped adapter list; Vulkan and D3D12 carry independent per-attachment blending into pipelines
  and their cache keys; Vulkan has 1280 bytes of uniforms per draw, and a draw that finds no room left is dropped instead of writing past the buffer; EGL asks for no alpha on X11.

The build files (`CMakeLists.txt`, `scripts/`, `.github/`) are this repository's own.

## What the archives hold

`CTRPlusDeps-<tag>-linux-x64.tar.gz` and `CTRPlusDeps-<tag>-windows-x64.zip` each have one folder with:

- `include/`, and `lib/` (Linux) or `bin/` (Windows): FFmpeg's shared libraries avutil 60, avcodec 62, avformat 62,
  swresample 6 and swscale 9 (`libavcodec.so.62`, `avcodec-62.dll` with `avcodec.lib`, and so on).
- SDL3 as a shared library, with its CMake package in `lib/cmake/SDL3`.
- bgfx, bx and bimg as static Release libraries (the MSVC `/MD` runtime on Windows), with their CMake package in
  `lib/cmake/bgfx` and `bin/shaderc`; `include/bgfx` also holds shaderc's `bgfx_shader.sh` and `shaderlib.sh`.
- `licenses/` and `BUILDINFO.txt` (the compiler, and FFmpeg's whole configure line).

`SHA256SUMS` lists both archives. GitHub's "Source code" archives of the same release are the sources they were built
from.

FFmpeg is LGPL only (never `--enable-gpl` or `--enable-nonfree`; the build refuses to package otherwise), has no
external libraries, protocols, devices or filters, and has only the demuxers, decoders and parsers CTRPlus reads: the
game's STR movies and XA music (`str`, `mdec`, `adpcm_xa`), VAG sounds (`vag`, `adpcm_psx`), WebP pictures (`webp`), and
the formats of CTRPlus's media tests (WAV/PCM, FLAC, MP3, MPEG-4 in MP4). See `scripts/build-ffmpeg.sh`.

## Building

Linux (Ubuntu 24.04 for releases, so the libraries need no newer glibc than CTRPlus's packages):

```sh
CC=gcc-14 scripts/build-ffmpeg.sh linux "$PWD/out/CTRPlusDeps"
CC=gcc-14 CXX=g++-14 cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PWD/out/CTRPlusDeps"
cmake --build build && cmake --install build
python3 scripts/package.py linux out/CTRPlusDeps CTRPlusDeps-local-linux-x64
```

Windows: FFmpeg in an MSYS2 shell that has Visual Studio's x64 environment (with MSYS's own `link.exe` out of the way)
and make, diffutils, pkgconf and nasm; then CMake with the Visual Studio generator. `.github/workflows/release.yml`
does both systems.

## Releases

Push a tag such as `v2`: the workflow builds both systems and makes a release with the two archives and `SHA256SUMS`.
CTRPlus names the tag and both SHA-256 sums in its `cmake/PrebuiltDependencies.cmake`; a new release is used only once
CTRPlus moves to it.
