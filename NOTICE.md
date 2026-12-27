# Notice

This repository is a **modified edition** of [Vitrine](https://github.com/My-Name-Is-Jeff/vitrine) by My-Name-Is-Jeff, taken from
commit `452cc1dd22cd0ab14b075972200a27786c7ab206` (2026-12-27, just after v1.0.0-beta.30) and changed from 2026-12-27 on.
Vitrine is itself a fork of [spoti.pw](https://github.com/skopevoj/spoti.pw) by Vojtěch Škopek, taken from 0.21.1
(commit `c790445`, 2026-09-23), the last version released under GPL-3.0.

All of it is under the GNU General Public License v3.0 ([LICENSE](LICENSE)), this edition's changes included. It comes with no
warranty. It is not affiliated with, or endorsed by, Spotify or the authors above.

## Left out

These parts of Vitrine are not in this edition, in source or in builds:

- the Premium state for Free accounts, and the switches that only it made work;
- the blocking of ads and of Premium offers;
- Pixie (offline keys, export of downloaded songs) and the design notes for sources that download lossless files;
- "Add to Queue" for a whole album, which was offered only with the Premium state on.

## Changed

- New: a part of a song that repeats, saved moments, versions of songs that are skipped, days in a row, On this day and a picture to
  share in Listening stats, Earlier settings (a history of the settings), and pages of their own for podcasts and for privacy.
- Corrected: data kept for the account it belongs to (DJ session, plays from other devices, Home's shelves), possible crashes
  (moving covers, Home's list, a tab without a title), clocks and lookups that ran for nothing, texts with no translation, layouts that ignored right to left.
- The check of known traps never ran with GNU find and reported success all the same. It runs now, and a test plants traps and
  expects it to fail.
- GitHub builds the tweak and runs its test programs on a Mac for every push.

The full list is the commit history. [CHANGELOG.md](CHANGELOG.md) has it version by version.

## Code of others

The licenses of the libraries, models and data that Vitrine uses are in the app (Vitrine settings › About › Licenses) and beside
the code, in `vendor/`.
