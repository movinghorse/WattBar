#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p .build
export MACOSX_DEPLOYMENT_TARGET=14.0
sh sparkle.sh
compile() {
    swiftc -swift-version 5 -module-cache-path .build/modules -parse-as-library \
        -F .build/Sparkle -framework Sparkle -Xlinker -rpath -Xlinker '@executable_path/Sparkle' \
        Language.swift Power.swift Updates.swift WattBar.swift "$@"
}
compile -D SELF_TEST -o .build/tests
.build/tests --check
swiftc -module-cache-path .build/modules -parse-as-library Mobile/BatteryHistory.swift Tests/BatteryHistoryTests.swift -o .build/history-tests
.build/history-tests
if [ "${1:-}" = "--window" ]; then
    compile -D WINDOW_CHECK -o .build/window-tests
    .build/window-tests
fi
