// The part of a song that plays over and over (tweak/Sources/Shared/Player/SGLoopPart.h): the taps that set it, and
// a song played through at each speed, to see where it turns back.
#include <assert.h>
#include <stdio.h>
#include "../../tweak/Sources/Shared/Player/SGLoopPart.h"

static void taps(void) {
    SGLoopPart part = SGLoopNothing();
    assert(!SGLoopStarted(part) && !SGLoopRepeats(part));
    part = SGLoopTapped(part, 72.4, 200);
    assert(SGLoopStarted(part) && !SGLoopRepeats(part) && part.start == 72.4);
    part = SGLoopTapped(part, 105, 200);
    assert(SGLoopRepeats(part) && part.start == 72.4 && part.end == 105);
    assert(!SGLoopStarted(SGLoopTapped(part, 80, 200)));

    // An end before the start, or right after it, moves the start.
    part = SGLoopTapped((SGLoopPart){72, -1}, 30, 200);
    assert(part.start == 30 && !SGLoopRepeats(part));
    part = SGLoopTapped((SGLoopPart){72, -1}, 72.5, 200);
    assert(part.start == 72.5 && !SGLoopRepeats(part));

    // Never past the end of the song, and a start there leaves room for a part.
    part = SGLoopTapped((SGLoopPart){190, -1}, 260, 200);
    assert(part.end == 200 && SGLoopTurn(part, 200) == 199.5);
    part = SGLoopTapped(SGLoopNothing(), 199.9, 200);
    assert(part.start == 198.5);
    assert(SGLoopTurn(SGLoopTapped(part, 200, 200), 200) - part.start >= SGLoopLeast);
    // A length that is not known, and a place that is not a number.
    part = SGLoopTapped((SGLoopPart){10, -1}, 500, 0);
    assert(part.end == 500 && SGLoopTurn(part, 0) == 500);
    assert(SGLoopTapped(SGLoopNothing(), NAN, 200).start == 0);
    assert(SGLoopTapped(SGLoopNothing(), -3, 200).start == 0);
}

// A look at 100 s by the clock, after a turn back at `backAt`.
static SGLoopNext look(SGLoopPart part, double at, double duration, double speed, double backAt) {
    return SGLoopLook(part, at, duration, speed, 100, &backAt);
}

static void looks(void) {
    SGLoopPart part = {60, 90};
    assert(look(SGLoopNothing(), 95, 200, 1, -1).wait < 0);
    assert(look((SGLoopPart){60, -1}, 95, 200, 1, -1).wait < 0);
    assert(look(part, 90.1, 200, 1, -1).back);
    assert(look(part, 91.5, 200, 1, -1).back);       // a late look
    // The listener's own place further on is left alone, and so is one before the start.
    assert(!look(part, 120, 200, 1, -1).back && look(part, 120, 200, 1, -1).wait < 0);
    assert(!look(part, 10, 200, 1, -1).back && look(part, 10, 200, 1, -1).wait > 0);
    // Not a second seek while the first has no answer.
    assert(!look(part, 90.4, 200, 1, 99.6).back && look(part, 90.4, 200, 1, 99.6).wait > 0);
    // One that was never answered is sent again.
    assert(look(part, 91.7, 200, 1, 98.2).back);
    // A stall is waited for.
    assert(!look(part, 89.99, 200, 0, -1).back && look(part, 89.99, 200, 0, -1).wait > 0);
}

// Plays with timers that come a tenth of their wait late, as SGSleepTimerCheckIn allows them to, and seeks that take
// `answer` seconds. Counts how often it turned back and how far past the end it got.
static void plays(double speed, double answer, SGLoopPart part, double duration) {
    double at = part.start, clock = 0, backAt = -1, landsAt = -1, worst = 0;
    int turns = 0, steps = 0;
    while (turns < 20) {
        assert(++steps < 100000);
        SGLoopNext next = SGLoopLook(part, at, duration, speed, clock, &backAt);
        if (next.back) {
            worst = fmax(worst, at - SGLoopTurn(part, duration));
            landsAt = clock + answer;
            turns++;
        }
        assert(next.wait >= 0);
        double wait = next.wait * 1.1;
        if (landsAt >= 0 && landsAt <= clock + wait) {
            at = part.start + (clock + wait - landsAt) * speed;
            landsAt = -1;
        } else {
            at += wait * speed;
        }
        clock += wait;
        assert(duration <= 0 || at < duration + answer * speed);
    }
    if (worst > 0.05 * speed) {
        fprintf(stderr, "speed %.2f, answer %.2f: %.3f s past the end\n", speed, answer, worst);
        assert(0);
    }
}

int main(void) {
    taps();
    looks();
    for (double speed = 0.5; speed <= 3.5; speed += 0.25)
        for (double answer = 0; answer <= 1; answer += 0.2) {
            plays(speed, answer, (SGLoopPart){60, 90}, 200);
            plays(speed, answer, (SGLoopPart){12.3, 13.3}, 200);
            plays(speed, answer, (SGLoopPart){0, 3600}, 7200);
            plays(speed, answer, (SGLoopPart){150, 200}, 200);
        }
    puts("loop part: taps, looks and 312 songs played through");
    return 0;
}
