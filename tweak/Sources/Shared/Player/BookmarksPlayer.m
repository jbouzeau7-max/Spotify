// Saved moments and the player: the place that is kept, and one played again. SGBookmarks.h has the rest.
#import "Core/SGCore.h"
#import "Shared/AlbumQueue/AlbumQueue.h"
#import "PlayerState.h"
#import "SGBookmarks.h"
#import "SGFollowing.h"
#import "SGPlace.h"

NSDictionary *SGBookmarkNow(void) {
    SPTPlayerState *state = SGPlayerState();
    SPTPlayerTrack *track = state.track;
    NSString *uri = SGURIString(track.URI);
    if (![uri hasPrefix:@"spotify:track:"] && ![uri hasPrefix:@"spotify:episode:"]) return nil;
    // A paused state's position would run on from when it was made; positionAsOfTimestamp holds still.
    double at = state.isPaused ? state.positionAsOfTimestamp : state.position;
    if (!isfinite(at) || at < 0) at = 0;
    if (state.duration > 0) at = MIN(at, state.duration);
    id show = track.metadata[@"album_title"];
    NSString *artist = track.artistName.length ? track.artistName : [show isKindOfClass:NSString.class] ? show : @"";
    return @{SGBookmarkURI: uri, SGBookmarkTitle: track.trackTitle ?: uri, SGBookmarkArtist: artist,
             SGBookmarkSeconds: @(floor(at)), SGBookmarkAdded: @((int64_t)NSDate.date.timeIntervalSince1970)};
}

BOOL SGSaveBookmark(void) {
    NSDictionary *bookmark = SGBookmarkNow();
    if (!bookmark) return NO;
    SGAddBookmark(bookmark);
    SGLog(@"bookmarks: one saved, %lu now", (unsigned long)SGBookmarks().count);
    [SGAlbumQueueNotice showIn:nil title:SGL(@"Moment saved")
                        detail:[NSString stringWithFormat:@"%@, %@", bookmark[SGBookmarkTitle], SGPlaceTime([bookmark[SGBookmarkSeconds] doubleValue])]
                        symbol:@"bookmark.fill"];
    return YES;
}

void SGPlayBookmark(NSDictionary *bookmark) {
    SPTPlayerState *state = SGPlayerState();
    NSString *uri = bookmark[SGBookmarkURI];
    double from = SGBookmarkStart(bookmark);
    if ([SGURIString(state.track.URI) isEqualToString:uri]) {
        id<SPTPlayer> player = SGPlayer();
        [player seekTo:from];
        if (state.isPaused) [player resume:nil];
        return;
    }
    if (!SGPlaySongFrom(uri, from)) SGLog(@"bookmarks: one does not play, the player is not there");
}
