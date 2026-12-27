#!/bin/sh
# The sections taken out of Home's feed (HomeFeed.m and HomePreviews.m of Shared/HomeFeed), on feeds made here.
set -eu
cd "$(dirname "$0")"
mkdir -p build
src=../../tweak/Sources
xcrun clang -fobjc-arc -O1 -g -fsanitize=address,undefined -Wall -Wextra -Wno-unused-parameter -Wno-undefined-internal -I stub -I "$src" \
    -framework Foundation main.m "$src/Shared/HomeFeed/HomeFeed.m" "$src/Core/Protobuf.m" \
    "$src/Shared/HomeFeed/HomePreviews.m" "$src/Native/Home/HomePreviews.m" "$src/Redesigned/Home/HomePreviews.m" -o build/home-feed
# A home of its own: it makes and removes the folder of feeds that Spotify keeps in the caches.
rm -rf build/home && mkdir -p build/home
CFFIXED_USER_HOME="$PWD/build/home" build/home-feed
