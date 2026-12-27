// The settings as they were on other days (SettingsHistory.h): a tap on one goes back to it, once asked.
#import "Core/SGCore.h"
#import "Settings/SGPageStyle.h"
#import "Shared/ListeningStats/StatsPages.h"
#import "About.h"
#import "SettingsHistory.h"

static NSString *reasonText(NSString *reason) {
    if ([reason isEqualToString:SGKeptBeforeImport]) return SGL(@"Before an import");
    if ([reason isEqualToString:SGKeptBeforeReset]) return SGL(@"Before a reset");
    if ([reason isEqualToString:SGKeptBeforeGoingBack]) return SGL(@"Before going back to earlier settings");
    return SGL(@"Kept daily");
}

static NSString *whenText(SGSettingsState *state) {
    int64_t at = (int64_t)state.at.timeIntervalSince1970;
    return [NSString stringWithFormat:@"%@, %@", SGStatsDay(at), SGStatsTime(at)];
}

static void confirm(SGSettingsState *state) {
    NSString *message = [NSString stringWithFormat:SGL(@"Every setting goes back to how it was then: %@. What you have now is kept on this page, and Spotify restarts."), whenText(state)];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:SGL(@"Go Back to These Settings?") message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:SGL(@"Cancel") style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:SGL(@"Go Back and Restart") style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        SGReplaceSettings(state.settings, SGKeptBeforeGoingBack);
    }]];
    SGPresentDark(alert);
    [SGTopController() presentViewController:alert animated:YES completion:nil];
}

UIViewController *SGEarlierSettingsPage(void) {
    NSDictionary *now = SGCurrentSettings();
    NSMutableArray<SGModRow *> *rows = [NSMutableArray array];
    for (SGSettingsState *state in SGSettingsStates(SGSettingsHistoryFolder())) {
        NSUInteger differing = SGSettingsDiffering(state.settings, now);
        SGModRow *row = SGActionRow(whenText(state), nil, ^{ confirm(state); });
        row.subtitle = differing ? [NSString stringWithFormat:SGL(@"%@. Different from now: %lu"), reasonText(state.reason), (unsigned long)differing]
                                 : [NSString stringWithFormat:SGL(@"%@. The same as now"), reasonText(state.reason)];
        row.subtitleTranslated = YES;
        [rows addObject:row];
    }
    if (!rows.count) [rows addObject:SGStatRow(@"Nothing kept yet", ^NSString *{ return @""; })];
    return [[SGModPage alloc] initWithTitle:@"Earlier settings" intro:nil sections:@[
        SGNotedSection(nil, rows, @"Vitrine keeps your settings before each import and reset, and once a day when they changed. The last 12 stay on this phone, without your saved keys. Export settings makes a file that outlives a reinstall."),
    ] footer:nil];
}
