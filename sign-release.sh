#!/bin/sh
# Run on the release Mac, never in public CI. The private key stays in Keychain.
set -eu
cd "$(dirname "$0")"
sh sparkle.sh
tools=.build/Sparkle/bin
account=movinghorse.WattBar
test "$("$tools/generate_keys" --account "$account" -p)" = "$(plutil -extract SUPublicEDKey raw Info.plist)"
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
file="WattBar-$version-arm64.zip"
tmp=$(mktemp -d .build/feed.XXXXXXXX)
cp "dist/$file" "$tmp/"
"$tools/generate_appcast" --account "$account" --maximum-deltas 0 \
    --download-url-prefix "https://github.com/movinghorse/WattBar/releases/download/v$version/" \
    -o "$tmp/appcast.xml" "$tmp"
"$tools/sign_update" --account "$account" --verify "$tmp/appcast.xml"
signature=$(xmllint --xpath 'string(//enclosure/@*[local-name()="edSignature"])' "$tmp/appcast.xml")
"$tools/sign_update" --account "$account" --verify "dist/$file" "$signature"
cp "$tmp/appcast.xml" dist/appcast.xml
