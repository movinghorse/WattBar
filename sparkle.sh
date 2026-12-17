#!/bin/sh
set -eu
cd "$(dirname "$0")"
version=2.11.0
archive=".build/Sparkle-$version.tar.xz"
sha=34940e60a4f8a0b1c3bcbb8a6ecc15a0708b55d0b667e9a3bfc732df354bb89e
mkdir -p .build
if [ ! -f "$archive" ]; then
    curl -fsSL --proto '=https' --proto-redir '=https' --retry 2 \
        "https://github.com/sparkle-project/Sparkle/releases/download/$version/Sparkle-$version.tar.xz" -o "$archive.part"
    mv "$archive.part" "$archive"
fi
printf '%s  %s\n' "$sha" "$archive" | shasum -a 256 -c -
mkdir -p .build/Sparkle
tar xf "$archive" -C .build/Sparkle
