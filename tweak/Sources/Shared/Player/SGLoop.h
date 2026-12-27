// A part of a song or an episode that plays over and over, under either look: a tap where it starts, a tap where it ends,
// and a third to go on. For learning a solo, a verse or a sentence of a language, with the speed turned down if need be.
//
// It is the song's it was set in: another song, by itself or by the listener's hand, ends it. Going past its end leaves
// it waiting until the listener comes back before it. Nothing is stored. SGLoopPart.h has the arithmetic, which
// scripts/tests/loop-part.c runs.
//
// Threading: main thread only.
#import <Foundation/Foundation.h>

// The start here, the end here, or off, whichever is next.
void SGLoopTap(void);
// What that is, in the app language: "Repeat from Here", "Repeat to Here" or "Stop Repeating".
NSString *SGLoopNextTitle(void);
// "1:12 –" once it has a start, "1:12 – 1:45" while it repeats, nil without one. The other is for VoiceOver.
NSString *SGLoopTimes(void);
NSString *SGLoopSpokenTimes(void);
BOOL SGLoopOn(void);   // it repeats
// Whether a tap does something: a song or an episode plays or is paused, and Spotify lets the listener move in it.
BOOL SGLoopOffered(void);
// Posted on main when any of the above but the last has changed.
extern NSNotificationName const SGLoopDidChangeNotification;
