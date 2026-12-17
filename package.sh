#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh test.sh
sh build.sh
version=$(plutil -extract CFBundleShortVersionString raw .build/WattBar.app/Contents/Info.plist)
archive="WattBar-$version-$(uname -m).zip"
mkdir -p dist
ditto -c -k --norsrc --keepParent .build/WattBar.app "dist/$archive"
cd dist
shasum -a 256 "$archive" > "$archive.sha256"
shasum -a 256 -c "$archive.sha256"
