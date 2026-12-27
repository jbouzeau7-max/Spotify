#!/bin/sh
# Builds and runs SGBookmarks.m, as the tweak compiles it, with main.m on the Mac.
set -e
cd "$(dirname "$0")"
mkdir -p build
xcrun clang -fobjc-arc -O2 -Wall -Werror -I ../../tweak/Sources -framework Foundation \
    main.m ../../tweak/Sources/Shared/Player/SGBookmarks.m -o build/bookmarks
build/bookmarks
