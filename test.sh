#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .build
export MACOSX_DEPLOYMENT_TARGET=14.0
swiftc -swift-version 5 -D SELF_TEST -module-cache-path .build/modules -parse-as-library Power.swift WattBar.swift -o .build/tests
.build/tests --check
if [ "${1:-}" = "--window" ]; then
    swiftc -swift-version 5 -D WINDOW_CHECK -module-cache-path .build/modules -parse-as-library Power.swift WattBar.swift -o .build/window-tests
    .build/window-tests
fi
