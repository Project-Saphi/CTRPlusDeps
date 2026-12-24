#!/usr/bin/env bash
# Builds FFmpeg's shared libraries from ffmpeg/ into a prefix.
#
#   scripts/build-ffmpeg.sh <linux|windows> <prefix> [build folder]
#
# Linux: uses $CC (default gcc) and nasm. Windows: run in an MSYS2 shell that has MSVC's environment (cl, link, lib)
# ahead of MSYS's own link, plus make, nasm and pkgconf.
#
# LGPL only: never --enable-gpl, --enable-nonfree or any external library. The components are the ones CTRPlus reads:
#  - the game's own media: PlayStation STR movies and XA music (str demuxer, "psxstr"; mdec and adpcm_xa decoders), VAG sound
#    effects and music samples (vag demuxer, adpcm_psx decoder), and WebP pictures that mods ship (webp decoder);
#  - the formats of CTRPlus's media tests: WAV with PCM, FLAC, MP3 and MPEG-4 video in MP4.
# Input always comes from memory through a custom AVIOContext, so no protocol is built.
set -euo pipefail

system=$1
prefix=$(mkdir -p "$2" && cd "$2" && pwd)
source=$(cd "$(dirname "$0")/../ffmpeg" && pwd)
build=${3:-$PWD/build-ffmpeg}
mkdir -p "$build"
build=$(cd "$build" && pwd)

components=(
    --disable-everything
    --enable-demuxer=str,vag,wav,flac,mp3,mov
    --enable-decoder=adpcm_xa,adpcm_psx,mdec,webp,flac,mp3,mp3float,mpeg4
    --enable-decoder=pcm_u8,pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le,pcm_f64le
    --enable-parser=flac,mpegaudio,mpeg4video
)
common=(
    "--prefix=$prefix" --enable-shared --disable-static --disable-programs --disable-doc --disable-debug
    --disable-autodetect --disable-avdevice --disable-avfilter --disable-network
    --extra-version=ctr-adpcm-history "${components[@]}"
)

cd "$build"
if [ "$system" = linux ]; then
    "$source/configure" "--cc=${CC:-gcc}" --x86asmexe=nasm "${common[@]}"
else
    "$source/configure" --toolchain=msvc --arch=x86_64 --extra-cflags=-MD "--pkg-config=$(command -v pkgconf)" "${common[@]}"
fi
make -j"$(nproc)"
make install
# What was built, for the release notes and for review.
{
    echo "FFmpeg $(cat "$source/RELEASE" 2>/dev/null || true) at $(grep -o 'n[0-9.]*-[0-9]*-g[0-9a-f]*' "$source/VERSION" 2>/dev/null || echo 1a748fe2cd43e3ead22fafb1b5b7d77f153898a8)"
    grep -E '^#define (FFMPEG_CONFIGURATION|CONFIG_GPL|CONFIG_NONFREE|CONFIG_VERSION3) ' config.h 2>/dev/null || true
} > "$prefix/ffmpeg-configuration.txt"
if grep -qE '#define CONFIG_(GPL|NONFREE) 1' config.h; then
    echo "FFmpeg was configured with GPL or non-free parts; refusing to package it" >&2
    exit 1
fi
mkdir -p "$prefix/licenses"
cp "$source/COPYING.LGPLv2.1" "$prefix/licenses/FFmpeg.txt"
