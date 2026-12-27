# Saved moments check

    ./build.sh

`SGBookmarks.m` (Shared/Player) as the tweak compiles it, on the Mac: the last moment saved stands first, the same place
saved twice is kept once, the list ends somewhere, one is deleted and the others stay, and what a settings file made by hand
puts there is left out. What it does not cover needs Spotify: the place read from the player and the song played from it
(`BookmarksPlayer.m`, `SGPlace.m`), and the page.

    THEOS=$HOME/theos ./build-sim.sh        the pages in the simulator, Saved moments and Skipped versions; sim/main.m has its arguments
    ../../scripts/page-pictures.sh          a screenshot of each new page, those of Listening stats too, in out/pages/

GitHub keeps the screenshots of a run as its artifact `pages`.
