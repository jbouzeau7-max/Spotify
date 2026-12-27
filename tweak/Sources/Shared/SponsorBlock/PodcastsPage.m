// Vitrine settings > Podcasts, episodes only: skipping what SponsorBlock's users marked, the silences, and the step back
// after a pause.
#import "Core/SGCore.h"
#import "Settings/SGModPage.h"
#import "Settings/SGPageStyle.h"
#import "Shared/Player/PlayerSettings.h"
#import "SGSponsorBlock.h"

UIViewController *SGPodcastsSettingsPage(void) {
    SGModRow *sponsorBlock = SGWithSymbol(SGOptionRow(@"SponsorBlock", @"Skip sponsored segments and filler in episodes",
                                                      SGKeySponsorBlockEnabled), @"shield.lefthalf.filled");
    sponsorBlock.changed = ^(BOOL on) { SGSponsorBlockPreferencesDidChange(); };
    SGModRow *settings = SGWithSymbol(SGIndexedPageRow(@"SponsorBlock settings", ^UIViewController *{ return SGSponsorBlockSettingsPage(); }), @"slider.horizontal.3");
    settings.value = ^NSString *{ return SGSponsorBlockSummary(); };
    settings.waitsOn = SGKeySponsorBlockEnabled;
    return [[SGModPage alloc] initWithTitle:@"Podcasts" intro:nil sections:@[
        SGNotedSection(nil, @[sponsorBlock, SGFormerly(settings, @"Categories & behavior")], @"Skips segments submitted to sponsor.ajay.app."),
        SGTrimSilenceSection(),
        SGEpisodeStepSection(),
    ] footer:nil];
}
