// Saved moments: a place in a song or an episode the listener kept, to hear it again from there. Under either look: saved
// from the redesign's player menu, with a double tap or a hold (Shared/Gestures/), or on the page that lists them
// (BookmarksPage.m).
//
// The list is a setting, so a settings backup has it. SGBookmarks.m keeps it and needs only Foundation: the Mac harness
// (harness/bookmarks) runs it. BookmarksPlayer.m saves what plays and plays one. Main thread only.
#import <Foundation/Foundation.h>

#define SGKeyBookmarks @"spotifyglass.bookmarks"

// What a moment is stored with.
extern NSString *const SGBookmarkURI;       // NSString, spotify:track: or spotify:episode:
extern NSString *const SGBookmarkTitle;     // NSString
extern NSString *const SGBookmarkArtist;    // NSString, an episode's show
extern NSString *const SGBookmarkSeconds;   // NSNumber, from its start
extern NSString *const SGBookmarkAdded;     // NSNumber, Unix seconds

// The one saved last first. An entry of another shape, from a settings file made by hand, is left out.
NSArray<NSDictionary *> *SGBookmarks(void);
// `list` with `bookmark` in front. One within SGBookmarkSame seconds of it in the same song gives way to it, and past
// SGBookmarksMost the oldest goes.
extern const double SGBookmarkSame;
extern const NSUInteger SGBookmarksMost;
NSArray<NSDictionary *> *SGBookmarksAdding(NSArray<NSDictionary *> *list, NSDictionary *bookmark);
void SGAddBookmark(NSDictionary *bookmark);
void SGRemoveBookmark(NSDictionary *bookmark);
// The second one is played from: a little before it, as a tap comes after what it was meant for.
double SGBookmarkStart(NSDictionary *bookmark);

// BookmarksPlayer.m. The place now, nil where there is none to keep: nothing plays, an ad, a local file.
NSDictionary *SGBookmarkNow(void);
// Keeps it and says so. NO without one.
BOOL SGSaveBookmark(void);
// Goes to it when its song plays already, else plays the song from there.
void SGPlayBookmark(NSDictionary *bookmark);

#if TARGET_OS_IPHONE
@class UIViewController;
UIViewController *SGBookmarksPage(void);
#endif
