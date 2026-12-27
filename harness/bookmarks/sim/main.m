// Player > Saved moments (BookmarksPage.m) and Player > Blocked artists & songs with its Skipped versions
// (ArtistBlockSettings.m) in the simulator, on the real Settings/ framework, with a song that plays. Look at it with
// a screenshot:
//
//     THEOS=$HOME/theos ./build-sim.sh && xcrun simctl install <udid> build/sim/BookmarksHarness.app
//     xcrun simctl launch <udid> com.vitrine.bookmarksharness [versions] [empty] [save]
//
// versions opens the second page, empty starts with no moment and no version kept, save taps the page's first row.
#import <UIKit/UIKit.h>
#import "Core/SGCore.h"
#import "Shared/AlbumQueue/AlbumQueue.h"
#import "Shared/ArtistBlock/ArtistBlock.h"
#import "Shared/Haptics/Haptics.h"
#import "Shared/Player/PlayerState.h"
#import "Shared/Player/SGAlbumPlaces.h"
#import "Shared/Player/SGBookmarks.h"

@implementation SPTPlayerTrack
@end
@implementation SPTPlayerState
@end
@implementation SPTPlayerOptions
@end

SPTPlayerState *SGPlayerState(void) {
    static SPTPlayerState *state;
    if (state) return state;
    SPTPlayerTrack *track = [SPTPlayerTrack new];
    [track setValue:@"spotify:track:now" forKey:@"URI"];
    [track setValue:@"Midnight City" forKey:@"trackTitle"];
    [track setValue:@"M83" forKey:@"artistName"];
    state = [SPTPlayerState new];
    [state setValue:track forKey:@"track"];
    [state setValue:@243 forKey:@"duration"];
    [state setValue:@97 forKey:@"position"];
    return state;
}
id SGPlayer(void) { return nil; }
void SGAddPlayerStateObserver(id<SGPlayerStateObserver> observer) {}
NSString *SGURIString(id uri) { return [uri isKindOfClass:NSURL.class] ? [uri absoluteString] : [uri isKindOfClass:NSString.class] ? uri : nil; }
BOOL SGPlaySongFrom(NSString *song, double seconds) {
    NSLog(@"[harness] told to play %@ from %.0f s", song, seconds);
    return YES;
}
NSString *SGLanguageInUse(void) { return @"en"; }
NSLocale *SGLanguageLocale(void) { return [NSLocale localeWithLocaleIdentifier:@"en_US"]; }
NSString *SGSpokenTime(double seconds) { return [NSString stringWithFormat:@"%.0f seconds", seconds]; }   // GoBack.x
NSString *SGLDuration(NSTimeInterval seconds, NSCalendarUnit units) { return [NSString stringWithFormat:@"%.0f seconds", seconds]; }

// Spotify's side of the blocks (ArtistSkip.x, SpotifyISRC.m).
NSArray<NSDictionary *> *SGPlayingArtists(void) { return @[@{SGArtistURI: @"spotify:artist:now", SGArtistName: @"M83"}]; }
NSDictionary *SGPlayingSong(void) { return @{SGArtistURI: @"spotify:track:now", SGArtistName: @"Midnight City", SGSongArtist: @"M83"}; }
void SGSkipIfPlaying(NSString *uri) {}
NSString *SGKnownISRC(NSString *uri) { return nil; }
void SGSpotifyISRC(NSString *uri, NSUInteger tries, void (^done)(NSString *isrc)) { done(nil); }

// The notice is AlbumQueue.x's. Only this of it is called here.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wincomplete-implementation"
@implementation SGAlbumQueueNotice
+ (void)showIn:(UIWindow *)window title:(NSString *)title detail:(NSString *)detail symbol:(NSString *)symbol {
    NSLog(@"[harness] notice: %@ / %@ (%@)", title, detail, symbol);
}
@end
#pragma clang diagnostic pop

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    NSArray<NSString *> *args = NSProcessInfo.processInfo.arguments;
    [NSUserDefaults.standardUserDefaults removePersistentDomainForName:NSBundle.mainBundle.bundleIdentifier];
    if (![args containsObject:@"empty"]) {
        NSArray *moments = @[@[@"spotify:track:a", @"A Very Long Title That Will Not Fit On One Line Of The Row", @"Someone With A Long Name", @61],
            @[@"spotify:episode:b", @"Episode 12: How a Record Is Made", @"The Sound Show", @3725], @[@"spotify:track:c", @"Windowlicker", @"Aphex Twin", @8]];
        for (NSArray *moment in moments) {
            SGAddBookmark(@{SGBookmarkURI: moment[0], SGBookmarkTitle: moment[1], SGBookmarkArtist: moment[2], SGBookmarkSeconds: moment[3], SGBookmarkAdded: @1});
        }
        [NSUserDefaults.standardUserDefaults setObject:@[@"Live", @"Sped Up"] forKey:SGKeyVersionBlockList];
        SGPrefsChanged();
    }
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    UIViewController *page = [args containsObject:@"versions"] ? SGArtistBlockSettingsPage() : SGBookmarksPage();
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:page];
    [self.window makeKeyAndVisible];
    if ([args containsObject:@"save"]) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        UITableView *table = ((UITableViewController *)page).tableView;
        [table.delegate tableView:table didSelectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0]];
    });
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(AppDelegate.class));
    }
}
