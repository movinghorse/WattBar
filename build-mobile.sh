#!/bin/sh
set -eu
cd "$(dirname "$0")"
sdk=${1:-iphonesimulator}
case "$sdk" in
    iphonesimulator) dest="generic/platform=iOS Simulator" ;;
    iphoneos) dest="generic/platform=iOS" ;;
    *) echo "Usage: sh build-mobile.sh [iphonesimulator|iphoneos]" >&2; exit 2 ;;
esac
xcodebuild -quiet -project WattBar.xcodeproj -scheme WattBar -configuration Release \
    -sdk "$sdk" -destination "$dest" -derivedDataPath .build/mobile CODE_SIGNING_ALLOWED=NO build
