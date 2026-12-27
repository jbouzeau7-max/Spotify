#import "SettingsHistory.h"

NSString *const SGKeptDaily = @"day";
NSString *const SGKeptBeforeImport = @"import";
NSString *const SGKeptBeforeReset = @"reset";
NSString *const SGKeptBeforeGoingBack = @"back";

static const NSTimeInterval kDay = 86400;

@implementation SGSettingsState
@end

// A reset leaves this mark and nothing else (SGPrefs.h).
static BOOL isEmpty(NSDictionary *settings) {
    return !settings.count || (settings.count == 1 && settings[@"spotifyglass.stock"]);
}

// The files are numbered in the order they were made, which a clock put back does not change: the last one first.
static NSArray<NSString *> *namesIn(NSString *folder) {
    NSArray<NSString *> *names = [NSFileManager.defaultManager contentsOfDirectoryAtPath:folder error:nil];
    names = [names filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"pathExtension == 'json'"]];
    return [names sortedArrayUsingComparator:^NSComparisonResult(NSString *a, NSString *b) { return [b compare:a options:NSNumericSearch]; }];
}

static SGSettingsState *stateAt(NSString *path) {
    NSData *data = [NSData dataWithContentsOfFile:path];
    NSDictionary *file = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (![file isKindOfClass:NSDictionary.class]) return nil;
    NSNumber *at = file[@"at"];
    NSDictionary *settings = file[@"settings"];
    if (![at isKindOfClass:NSNumber.class] || ![settings isKindOfClass:NSDictionary.class]) return nil;
    SGSettingsState *state = [SGSettingsState new];
    state.at = [NSDate dateWithTimeIntervalSince1970:at.doubleValue];
    state.reason = [file[@"reason"] isKindOfClass:NSString.class] ? file[@"reason"] : SGKeptDaily;
    state.version = [file[@"mod"] isKindOfClass:NSString.class] ? file[@"mod"] : @"";
    state.settings = settings;
    return state;
}

static id lock(void) { return SGSettingsState.class; }

NSArray<SGSettingsState *> *SGSettingsStates(NSString *folder) {
    @synchronized (lock()) {
        NSMutableArray<SGSettingsState *> *states = [NSMutableArray array];
        for (NSString *name in namesIn(folder)) {
            SGSettingsState *state = stateAt([folder stringByAppendingPathComponent:name]);
            if (state) [states addObject:state];
        }
        return states;
    }
}

BOOL SGKeepSettingsState(NSString *folder, NSDictionary<NSString *, id> *settings, NSString *reason, NSString *version, NSDate *now) {
    if (isEmpty(settings) || ![NSJSONSerialization isValidJSONObject:settings]) return NO;
    @synchronized (lock()) {
        NSArray<NSString *> *names = namesIn(folder);
        SGSettingsState *newest = names.count ? stateAt([folder stringByAppendingPathComponent:names[0]]) : nil;
        if ([reason isEqualToString:SGKeptDaily] && newest && fabs([now timeIntervalSinceDate:newest.at]) < kDay) return NO;
        if (newest && !SGSettingsDiffering(newest.settings, settings)) return NO;
        NSDictionary *file = @{@"at": @(floor(now.timeIntervalSince1970)), @"reason": reason, @"mod": version, @"settings": settings};
        NSData *data = [NSJSONSerialization dataWithJSONObject:file options:NSJSONWritingSortedKeys error:nil];
        NSFileManager *files = NSFileManager.defaultManager;
        [files createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:nil];
        NSString *name = [NSString stringWithFormat:@"%ld.json", (long)names.firstObject.integerValue + 1];
        if (![data writeToFile:[folder stringByAppendingPathComponent:name] options:NSDataWritingAtomic error:nil]) return NO;
        for (NSUInteger i = SGSettingsStatesKept - 1; i < names.count; i++) {
            [files removeItemAtPath:[folder stringByAppendingPathComponent:names[i]] error:nil];
        }
        return YES;
    }
}

NSUInteger SGSettingsDiffering(NSDictionary<NSString *, id> *one, NSDictionary<NSString *, id> *other) {
    NSUInteger differing = 0;
    for (NSString *key in one) if (![one[key] isEqual:other[key]]) differing++;
    for (NSString *key in other) if (!one[key]) differing++;
    return differing;
}
