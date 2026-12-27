#!/bin/bash
# Opens the pages of Saved moments, Skipped versions, On this day and the picture of a period in an iPhone simulator, with
# made-up songs, and puts a screenshot of each in out/pages/. Fails when an app is gone by the time of its screenshot. Needs the
# apps that build-sim.sh of harness/bookmarks and harness/listening-stats build (scripts/check-harnesses.sh --apps does).
set -u
cd "$(dirname "$0")/.." || exit 1
OUT=out/pages failed=0
rm -rf "$OUT"; mkdir -p "$OUT"

phone=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
phones = [(runtime, d["name"], d["udid"]) for runtime, devices in json.load(sys.stdin)["devices"].items() if "iOS" in runtime
          for d in devices if d["name"].startswith("iPhone") and d["name"].endswith("Pro")]
print(max(phones)[2] if phones else "")')
[ -n "$phone" ] || { echo "pictures: this Mac has no iPhone simulator" >&2; exit 1; }
xcrun simctl bootstatus "$phone" -b > /dev/null || exit 1
xcrun simctl install "$phone" harness/bookmarks/build/sim/BookmarksHarness.app || exit 1
xcrun simctl install "$phone" harness/listening-stats/build/sim/ListeningStatsHarness.app || exit 1

# picture <name> <seconds to wait> <app> [argument...]
picture() {
    local name=$1 wait=$2 app=$3; shift 3
    xcrun simctl launch --terminate-running-process --stderr="$PWD/$OUT/$name.log" "$phone" "$app" "$@" > /dev/null || { echo "$name: does not start"; failed=1; return; }
    sleep "$wait"
    xcrun simctl spawn "$phone" launchctl list | grep -q "$app" || { echo "$name: the app closed"; tail -20 "$OUT/$name.log"; failed=1; }
    xcrun simctl io "$phone" screenshot "$OUT/$name.png" > /dev/null 2>&1 || { echo "$name: no screenshot"; failed=1; }
    grep -a '\[harness\]' "$OUT/$name.log" | sed "s/^/$name: /"
}

moments=com.vitrine.bookmarksharness stats=com.vitrine.listeningstatsharness
picture moments 6 $moments
picture moments-save 6 $moments save
picture moments-empty 6 $moments empty
picture versions 6 $moments versions
picture versions-empty 6 $moments versions empty
picture stats 10 $stats erase history
picture this-day 12 $stats erase history select=2.1 dump
picture this-day-empty 10 $stats erase young select=2.1 dump
picture share 16 $stats erase history select=0.2 dump share
file=$(find "$(xcrun simctl get_app_container "$phone" $stats data)" -name Vitrine.png | head -1)
if [ -n "$file" ]; then cp "$file" "$OUT/share-file.png"; else echo "share: no picture was drawn"; failed=1; fi
# While the share sheet is looked into: how wide it opens as the mod presents it, and in a few plain ways.
xcrun simctl install "$phone" harness/share-sheet/build/sim/ShareSheetHarness.app || exit 1
for kind in mod plain style traits source window late plain; do
    xcrun simctl launch --terminate-running-process --stderr="$PWD/$OUT/sheet-$kind.log" "$phone" com.vitrine.sharesheetharness $kind > /dev/null
    [ $kind = late ] && sleep 4
    sleep 11
    xcrun simctl io "$phone" screenshot "$OUT/sheet-$kind.png" > /dev/null 2>&1
    grep -a '\[harness\]' "$OUT/sheet-$kind.log" | sed "s/.*\[harness\]/$kind:/"
done

# A small copy of each in the log, for who can read that and no artifact.
for picture in "$OUT"/*.png; do
    sips -Z 900 -s format jpeg -s formatOptions 45 "$picture" --out "$OUT/small.jpg" > /dev/null
    echo "::group::$(basename "$picture")"
    echo "picture $(basename "$picture" .png) $(base64 -i "$OUT/small.jpg" | tr -d '\n')"
    echo "::endgroup::"
done
rm -f "$OUT/small.jpg"
exit $failed
