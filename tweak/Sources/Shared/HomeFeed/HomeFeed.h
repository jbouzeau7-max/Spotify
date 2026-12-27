// Home's feed as it arrives, before Spotify builds it: the sections a look hides are taken out of the response
// (HomeFeed.x, through HomeFeed.m), and what counts as one is HomePreviews.m's. Search's video carousel is a flag, forced off
// here while its switch is on. Every switch is off until asked for, or the look's own.
#import <UIKit/UIKit.h>

#define SGKeyHideSearchVideos @"spotifyglass.search.hideVideos"

// A casita feed without the previews Home hides; nil when there were none, or the bytes were not the shape expected.
NSData *SGStripFeed(NSURL *url, NSData *body);

// HomePreviews.m, called off the main thread. Whether Home hides sections of the feed at `url` at all, and whether it
// hides this one, a serialized spotify.casita.v1.resolved.Section.
BOOL SGHomeHidesFeedSections(NSURL *url);
BOOL SGHomeHidesFeedSection(NSData *section);
// Drops the feeds Spotify saved when they hold previews to hide, or lack ones to show: at launch, before Spotify reads
// them, in either look.
void SGHomeCheckSavedFeeds(void);
// Whether each look hides the previews, by its own switch; NO while the other look runs (Native/Home/HomePreviews.m,
// Redesigned/Home/HomePreviews.m).
BOOL SGHomeHidesPreviews(void);
BOOL SGRHomeHidesPreviews(void);
