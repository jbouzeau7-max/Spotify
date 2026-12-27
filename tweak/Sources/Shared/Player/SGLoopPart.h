// The part of a song or an episode that plays over and over (SGLoop.h), worked out from numbers alone: plain C, so
// scripts/tests/loop-part.c runs it on any machine. All times are seconds of the song unless they say otherwise.
#include <math.h>
#include <stdbool.h>

// `start` below 0: nothing is set. `end` below 0: the start is, and the end is still to come.
typedef struct { double start, end; } SGLoopPart;

// A shorter part would be a stutter, and the seek back takes a moment of its own.
static const double SGLoopLeast = 1;
// The song is left this long before its end, so that the next one never starts.
static const double SGLoopBeforeEnd = 0.5;
// Spotify answers a seek within this time. Until then the old place goes on being reported.
static const double SGLoopAnswer = 1.5;

static inline SGLoopPart SGLoopNothing(void) { return (SGLoopPart){-1, -1}; }
static inline bool SGLoopStarted(SGLoopPart part) { return part.start >= 0; }
static inline bool SGLoopRepeats(SGLoopPart part) { return part.start >= 0 && part.end >= 0; }

// Each tap goes on by one step: the start, the end, and off. A song of `duration` 0 has none that is known.
static inline SGLoopPart SGLoopTapped(SGLoopPart part, double at, double duration) {
    if (SGLoopRepeats(part)) return SGLoopNothing();
    if (!isfinite(at) || at < 0) at = 0;
    if (duration > 0) at = fmin(at, duration);
    // An end at or before the start is another start: the listener went back to look for it.
    if (SGLoopStarted(part) && at >= part.start + SGLoopLeast) return (SGLoopPart){part.start, at};
    // Too close to the end of the song for a part to fit in.
    if (duration > 0) at = fmax(0, fmin(at, duration - SGLoopBeforeEnd - SGLoopLeast));
    return (SGLoopPart){at, -1};
}

// Where it turns back.
static inline double SGLoopTurn(SGLoopPart part, double duration) {
    return duration > 0 ? fmin(part.end, duration - SGLoopBeforeEnd) : part.end;
}

typedef struct {
    bool back;     // seek to the start now
    double wait;   // look again after so many seconds of the clock, below 0: once the player reports something
} SGLoopNext;

// `speed` is how fast the song plays, `clock` any clock's seconds, and `backAt` when it last turned back by that clock,
// kept here: below 0 once the song has played on from the start, or when it never turned back.
static inline SGLoopNext SGLoopLook(SGLoopPart part, double at, double duration, double speed, double clock, double *backAt) {
    if (!SGLoopRepeats(part)) return (SGLoopNext){false, -1};
    if (speed <= 0) return (SGLoopNext){false, 0.5};   // a stall
    double left = SGLoopTurn(part, duration) - at;
    if (left <= 0.03 * speed) {
        if (*backAt >= 0 && clock - *backAt < SGLoopAnswer) return (SGLoopNext){false, 0.1};
        // Further on than a late look explains: the listener went past the part, which waits for them to come back.
        if (-left > 1 + speed) return (SGLoopNext){false, -1};
        *backAt = clock;
        return (SGLoopNext){true, 0.1};
    }
    *backAt = -1;
    double seconds = left / speed;
    // Near the end in halves, as a timer can be late by a tenth of its wait. Far from it the speed can go up to 3.5
    // with no word from the player, and that tenth is left for the timer there too.
    if (seconds <= 0.2) return (SGLoopNext){false, seconds};
    if (seconds <= 1) return (SGLoopNext){false, seconds / 2};
    return (SGLoopNext){false, fmin(5, left / 3.5 * 0.8)};
}
