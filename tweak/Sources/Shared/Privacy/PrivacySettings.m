#import "Core/SGCore.h"
#import "Settings/SGModPage.h"
#import "Settings/SGPageStyle.h"
#import "Shared/Flags/Flags.h"
#import "Privacy.h"

SGModSection *SGPrivacySection(void) {
    SGModRow *jam = SGWithSymbol(SGFormerly(SGOptionRow(@"Block Jam auto-invite", nil, SGKeyJamInvitesOff), @"Keep Jam auto-invite off"), @"person.2.slash");
    jam.info = @"This device doesn't invite people nearby, even when Spotify turns that on. You can still start a Jam and share its link.";
    return SGSection(@"Privacy", @[
        SGWithSymbol(SGSwitchRow(@"Block telemetry", @"Spotify's own events still go out, since Recents is built from them", SGKeyBlockTelemetry), @"antenna.radiowaves.left.and.right.slash"),
        SGAppliesAtOnce(SGWithSymbol(SGSwitchRow(@"Clean shared links", @"Takes the tracking (si, utm) off the links you copy or share", SGKeyCleanLinks), @"link")),
        jam,
    ]);
}

SGModSection *SGPrivacyCountersSection(void (^reset)(void)) {
    NSMutableArray<SGModRow *> *counts = [NSMutableArray array];
    for (NSString *label in SGBlockedLabels()) {
        [counts addObject:SGStatRow(label, ^NSString *{
            return @(SGBlockedCount(label)).stringValue;
        })];
    }
    [counts addObject:SGStatRow(@"Total", ^NSString *{
        return @(SGBlockedCount(nil)).stringValue;
    })];
    [counts addObject:SGEraseRow(@"Reset the telemetry counters", nil, ^{
        SGAskToErase(SGL(@"Reset the Telemetry Counters?"), SGL(@"They start again from 0."), SGL(@"Reset"), ^{
            SGResetBlocked();
            reset();
        });
    })];
    return SGSection(@"Telemetry blocked so far", counts);
}

// Every switch here forces a flag Spotify ships on to off, so the titles name the hiding: on stops the tip, off is
// Spotify's own value.
static UIViewController *tipsPage(void) {
    return [[SGModPage alloc] initWithTitle:@"Tips from Spotify" intro:SGRestartNote sections:SGKnownFlags(@[
        SGSection(@"Reduce interventions", @[
            SGFlagRow(@"Reduce interventions", @"ios-messaging-reduceinterventions-impl.enabled"),
        ]),
        SGSection(@"Tooltips", @[
            SGKillRow(@"Hide the smart shuffle helper", @"ios-messaging-reduceinterventions-impl.enable_message_smart_shuffle_helper_tooltip"),
            SGKillRow(@"Hide the data saver tip", @"ios-feature-nowplayingbar.data_saver_tooltip"),
            SGKillRow(@"Hide the AI playlist creation tip", @"ios-messaging-reduceinterventions-impl.enable_message_your_library_ai_playlist_creation_tooltip"),
            SGKillRow(@"Hide the watch feed explorer tip", @"ios-messaging-reduceinterventions-impl.enable_message_watch_feed_entity_explorer_tooltip"),
            SGKillRow(@"Hide the account switching tip", @"ios-messaging-reduceinterventions-impl.enable_message_account_switching_tooltip"),
            SGKillRow(@"Hide the concert notifications tip", @"ios-messaging-reduceinterventions-impl.enable_message_live_events_concert_notifications_tooltip"),
            SGKillRow(@"Hide the live event tip", @"ios-messaging-reduceinterventions-impl.enable_message_live_events_event_entity_safe_tooltip"),
            SGKillRow(@"Hide the live event venue tip", @"ios-messaging-reduceinterventions-impl.enable_message_live_events_event_entity_venuename_header_tooltip"),
            SGKillRow(@"Hide the Puffin nudge", @"ios-messaging-reduceinterventions-impl.enable_message_puffin_nudge_end_optimization"),
        ]),
    ]) footer:nil];
}

// What the switches have stopped, on a page of its own so the counters bury no setting.
static UIViewController *blockedPage(void) {
    __block __weak SGModPage *weakPage;
    SGModPage *page = [[SGModPage alloc] initWithTitle:@"Blocked so far" intro:nil sections:@[
        SGPrivacyCountersSection(^{ [weakPage readValues]; }),
    ] footer:nil];
    weakPage = page;
    return page;
}

UIViewController *SGPrivacySettingsPage(void) {
    return [[SGModPage alloc] initWithTitle:@"Privacy & tips" intro:SGRestartNote sections:@[
        SGPrivacySection(),
        SGSection(nil, @[
            SGWithSymbol(SGIndexedPageRow(@"Tips from Spotify", ^UIViewController *{ return tipsPage(); }), @"lightbulb.slash"),
            SGWithSymbol(SGIndexedPageRow(@"Blocked so far", ^UIViewController *{ return blockedPage(); }), @"number"),
        ]),
    ] footer:nil];
}
