#!/bin/sh
# Builds and runs SettingsHistory.m, as the tweak compiles it, with main.m on the Mac.
set -e
cd "$(dirname "$0")"
mkdir -p build
xcrun clang -fobjc-arc -O2 -Wall -Werror -I ../../tweak/Sources/App/About -framework Foundation \
    main.m ../../tweak/Sources/App/About/SettingsHistory.m -o build/settings-history
build/settings-history
