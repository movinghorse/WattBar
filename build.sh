#!/bin/sh
set -eu
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=14.0
app=.build/WattBar.app/Contents
mkdir -p "$app/MacOS" "$app/Resources"
icons=.build/WattBar.iconset
mkdir -p "$icons"
for size in 16 32 128 256 512; do
    sips -z "$size" "$size" WattBar.png --out "$icons/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z "$double" "$double" WattBar.png --out "$icons/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$app/Resources/WattBar.icns"
swiftc -target "$(uname -m)-apple-macosx14.0" -swift-version 5 -O -module-cache-path .build/modules -parse-as-library Power.swift WattBar.swift -o "$app/MacOS/WattBar"
plutil -lint Info.plist
cp Info.plist "$app/Info.plist"
cp LICENSE "$app/Resources/LICENSE"
codesign --force --sign - .build/WattBar.app
codesign --verify --strict .build/WattBar.app
