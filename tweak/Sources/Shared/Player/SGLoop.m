#import <QuartzCore/QuartzCore.h>
#import "Core/SGCore.h"
#import "Shared/SponsorBlock/SGSponsorBlock.h"
#import "PlayerState.h"
#import "SGAlbumPlaces.h"
#import "SGFollowing.h"
#import "SGLoop.h"
#import "SGLoopPart.h"
#import "SleepTimer.h"

NSNotificationName const SGLoopDidChangeNotification = @"spotifyglass.loopDidChange";

@interface SGLoopWatch : NSObject <SGPlayerStateObserver>
@end

static SGLoopPart sg_part = {-1, -1};
static NSString *sg_loopTrack;
static double sg_backAt = -1;
static dispatch_source_t sg_loopTimer;

static NSString *trackIn(SPTPlayerState *state) {
    NSString *uri = SGURIString(state.track.URI);
    return [uri hasPrefix:@"spotify:ad:"] ? nil : uri;
}

static double placeIn(SPTPlayerState *state) {
    return state.isPaused ? state.positionAsOfTimestamp : state.position;
}

static void setPart(SGLoopPart part, NSString *track) {
    sg_part = part;
    sg_loopTrack = SGLoopStarted(part) ? [track copy] : nil;
    sg_backAt = -1;
    if (!SGLoopRepeats(part) && sg_loopTimer) {
        dispatch_source_cancel(sg_loopTimer);
        sg_loopTimer = nil;
    }
    [NSNotificationCenter.defaultCenter postNotificationName:SGLoopDidChangeNotification object:nil];
}

static void look(void) {
    SPTPlayerState *state = SGPlayerState();
    // A pause, a stall in loading or a place further on ends with a report, which looks again.
    if (!SGLoopRepeats(sg_part) || state.isPaused || !state.isPlaying) return;
    double at = placeIn(state);
    SGLoopNext next = SGLoopLook(sg_part, at, state.duration, state.playbackSpeed, CACurrentMediaTime(), &sg_backAt);
    if (next.back) {
        // No earlier than the end of an episode's segment that SponsorBlock would skip again, and `at` while it skips.
        double to = SGSponsorBlockStepBack(at, sg_part.start);
        if (to < at) {
            SGSleepTimerNoteStepBack(to);
            [(id<SPTPlayer>)SGPlayer() seekTo:to];
        } else {
            sg_backAt = -1;   // nothing was sent to wait for
        }
    }
    if (next.wait >= 0) SGSleepTimerCheckIn(sg_loopTimer, next.wait);
}

@implementation SGLoopWatch
- (void)playerStateDidChange:(SPTPlayerState *)state {
}
- (void)playerStateDidReport:(SPTPlayerState *)state {
    if (!SGLoopStarted(sg_part)) return;
    NSString *track = SGURIString(state.track.URI);
    if (![track isEqualToString:sg_loopTrack]) {
        SGLog(@"loop: ended with its song");
        setPart(SGLoopNothing(), nil);
        return;
    }
    look();
}
@end

void SGLoopTap(void) {
    SPTPlayerState *state = SGPlayerState();
    NSString *track = trackIn(state);
    if (!track) return;
    static SGLoopWatch *watch;   // the observers are held weakly
    if (!watch) {
        watch = [SGLoopWatch new];
        SGAddPlayerStateObserver(watch);
    }
    SGLoopPart part = [track isEqualToString:sg_loopTrack] ? sg_part : SGLoopNothing();
    setPart(SGLoopTapped(part, placeIn(state), state.duration), track);
    SGLog(@"loop: %@", SGLoopTimes() ?: @"off");
    if (!SGLoopRepeats(sg_part)) return;
    // Strict, as the main run loop's own are throttled while the screen is off.
    sg_loopTimer = SGSleepTimerMake(^{ look(); });
    look();
}

NSString *SGLoopNextTitle(void) {
    return !SGLoopStarted(sg_part) ? SGL(@"Repeat from Here") : SGLoopRepeats(sg_part) ? SGL(@"Stop Repeating") : SGL(@"Repeat to Here");
}

static NSString *times(NSString *(*text)(double)) {
    if (!SGLoopStarted(sg_part)) return nil;
    NSString *start = text(sg_part.start);
    return SGLoopRepeats(sg_part) ? [NSString stringWithFormat:@"%@ – %@", start, text(sg_part.end)] : [start stringByAppendingString:@" –"];
}

NSString *SGLoopTimes(void) { return times(SGPlaceTime); }
NSString *SGLoopSpokenTimes(void) { return times(SGSpokenTime); }
BOOL SGLoopOn(void) { return SGLoopRepeats(sg_part); }

BOOL SGLoopOffered(void) {
    SPTPlayerState *state = SGPlayerState();
    if (SGLoopStarted(sg_part)) return YES;
    return trackIn(state) && !(state.duration > 0 && state.duration < 2 * SGLoopLeast) && !state.restrictions.disallowSeeking;
}
