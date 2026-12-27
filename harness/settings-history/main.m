// The settings kept on the phone (tweak/Sources/App/About/SettingsHistory.m): when a state is kept, which goes when there
// are too many, and what a damaged file does.
#import <Foundation/Foundation.h>
#import "SettingsHistory.h"

static int failures;
#define CHECK(cond, ...) do { if (cond) printf("ok    "); else { printf("FAIL  "); failures++; } printf(__VA_ARGS__); printf("\n"); } while (0)

static NSDate *at(double seconds) { return [NSDate dateWithTimeIntervalSince1970:1800000000 + seconds]; }

int main(void) {
    @autoreleasepool {
        NSString *folder = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"settings-history-%@/Settings", NSUUID.UUID.UUIDString]];
        NSDictionary *one = @{@"spotifyglass.a": @YES, @"spotifyglass.tabs": @[@"home", @"search"], @"spotifyglass.speed": @1.25};
        NSDictionary *two = @{@"spotifyglass.a": @NO, @"spotifyglass.tabs": @[@"home", @"search"], @"spotifyglass.b": @3};

        CHECK(!SGSettingsStates(folder).count, "no folder: no states");
        CHECK(!SGKeepSettingsState(folder, @{}, SGKeptBeforeReset, @"1", at(0)), "no settings: nothing to keep");
        CHECK(!SGKeepSettingsState(folder, @{@"spotifyglass.stock": @YES}, SGKeptDaily, @"1", at(0)), "right after a reset: nothing to keep");
        CHECK(SGKeepSettingsState(folder, one, SGKeptDaily, @"1", at(0)), "the first day is kept");
        SGSettingsState *first = SGSettingsStates(folder).firstObject;
        CHECK([first.settings isEqual:one] && [first.reason isEqualToString:SGKeptDaily] && [first.version isEqualToString:@"1"] && [first.at isEqualToDate:at(0)], "it is read back as it was");

        CHECK(!SGKeepSettingsState(folder, two, SGKeptDaily, @"1", at(3600)), "an hour later: once a day only");
        CHECK(!SGKeepSettingsState(folder, one, SGKeptDaily, @"1", at(100000)), "the next day, nothing changed");
        CHECK(!SGKeepSettingsState(folder, one, SGKeptBeforeImport, @"1", at(100000)), "before an import, the same is there already");
        CHECK(SGKeepSettingsState(folder, two, SGKeptBeforeImport, @"1", at(3700)), "before an import, whatever the hour");
        CHECK([SGSettingsStates(folder).firstObject.settings isEqual:two], "the newest is first");
        CHECK(SGSettingsDiffering(one, two) == 3 && SGSettingsDiffering(two, one) == 3 && !SGSettingsDiffering(one, one), "a value, a key gone and a key new: three differ");

        // A clock put back must not make the state kept last the first to go.
        CHECK(SGKeepSettingsState(folder, one, SGKeptBeforeReset, @"1", at(-9e6)), "with the clock put back");
        CHECK([SGSettingsStates(folder).firstObject.settings isEqual:one], "the one kept last is first, whatever its date");

        for (int i = 0; i < 20; i++) SGKeepSettingsState(folder, @{@"spotifyglass.n": @(i)}, SGKeptBeforeImport, @"2", at(200000 + i));
        NSArray<SGSettingsState *> *states = SGSettingsStates(folder);
        CHECK(states.count == SGSettingsStatesKept && [states[0].settings[@"spotifyglass.n"] isEqual:@19] && [states.lastObject.settings[@"spotifyglass.n"] isEqual:@8], "the last 12 stay, in order: %lu", (unsigned long)states.count);

        NSString *newest = [[NSFileManager.defaultManager contentsOfDirectoryAtPath:folder error:nil] sortedArrayUsingComparator:^NSComparisonResult(NSString *a, NSString *b) { return [b compare:a options:NSNumericSearch]; }][0];
        [@"{\"at\": 1, \"settings\": [" writeToFile:[folder stringByAppendingPathComponent:newest] atomically:YES encoding:NSUTF8StringEncoding error:nil];
        CHECK(SGSettingsStates(folder).count == SGSettingsStatesKept - 1, "a damaged file is left out");
        CHECK(SGKeepSettingsState(folder, one, SGKeptDaily, @"2", at(200021)) && [SGSettingsStates(folder).firstObject.settings isEqual:one], "and the next state is kept after it");
        [NSFileManager.defaultManager removeItemAtPath:folder.stringByDeletingLastPathComponent error:nil];
    }
    if (failures) printf("%d failed\n", failures);
    else puts("all passed");
    return failures > 0;
}
