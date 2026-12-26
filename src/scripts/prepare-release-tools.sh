#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)-$(uname -m)" != Darwin-arm64 ]]; then
  echo "Release tools require an Apple Silicon Mac." >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TOOLS="$ROOT/build/release-tools"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$TOOLS/bin" "$ROOT/src/bin"
cd "$WORK"

download() {
  curl --fail --location --silent --show-error --retry 3 "$1" -o "$2"
  printf '%s  %s\n' "$3" "$2" | shasum -a 256 -c -
}

# Node 22 supports the full macOS 13 range, including 13.0 through 13.4.
download https://nodejs.org/dist/v22.24.0/node-v22.24.0-darwin-arm64.tar.gz node.tar.gz \
  3c50870c74752340f1413be9b5005f1b1d71dbbe8e1a890a9425568614a75b5b
tar -xzf node.tar.gz --strip-components=1 -C "$TOOLS"
export PATH="$TOOLS/bin:$PATH"
node --version

download https://github.com/yt-dlp/yt-dlp-nightly-builds/releases/download/2026.12.22.232701/yt-dlp_macos yt-dlp \
  4644e988fec3fd28ecfa35ecce5de937f970897a6d0c74b078218e39ff24407a
install -m 755 yt-dlp "$ROOT/src/bin/yt-dlp"
"$ROOT/src/bin/yt-dlp" --version

# Build both tools without linking to Homebrew libraries on the build machine.
download https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz ffmpeg.tar.xz \
  1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433
tar -xf ffmpeg.tar.xz
cd ffmpeg-9.1
export MACOSX_DEPLOYMENT_TARGET=13.0
./configure --disable-autodetect --disable-debug --disable-doc --disable-ffplay --enable-zlib \
  --extra-cflags=-mmacosx-version-min=13.0 --extra-ldflags=-mmacosx-version-min=13.0
make -j"$(sysctl -n hw.ncpu)" ffmpeg ffprobe
install -m 755 ffmpeg ffprobe "$TOOLS/bin/"
