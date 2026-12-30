# Five frameworks on a Galaxy A53, 2026-12-30

On this mid-range phone Framebind uses the least memory of the five by a wide margin, and the least processor time for the page change. On the list a frame costs about half of Compose's, but its longer scroll makes the total as high as Compose's and higher than Flutter's.

**The apps.** The same two screens in five frameworks: a list of twelve cards that a script flings, and a button that opens a page, with Back after it. Framebind is the gallery of 30 December 2026, built with LLVM. The others are [`android-compose`](../../android-compose/README.md) (Material 3 1.4.0), [`android-flutter`](../../android-flutter/README.md) (Flutter 3.50.1), [`android-one`](../../android-one/README.md) (One 3.27.1) and [`android-rune`](../../android-rune/README.md) (Rune at `e63df0b`, 28 December 2026). All are release builds for arm64, compiled ahead of time on the phone, and none shows its own frame times. Framebind's app ran with its memory protection on: it overwrites freed memory with zeros. Only its block on screenshots was off.

**The run.** `scripts/lab-energy.sh --probe 13` ([how it works](../../README.md)): every app runs once on both screens without being measured, then each has windows of 40 s in three passes, the second backwards and the third mixed. Power is that of the phone's own meters, processor time is from `/proc`, frames are those that Android's compositor counted, and memory is the PSS of all the app's processes right after the window.

**The phone.** A Galaxy A53 (SM-A536E, Exynos 1280, Mali-G68, 6 GB, 120 Hz) on a cable, Android 16. One run of 30 windows, all valid. It has no power meters that an app can read, so there is no power here. Its font scale was 1.1 with bold text; the apps in One and Rune do not follow that.

## Results, medians

### Scrolling a list

| Measure | Framebind | Compose | Flutter | One | Rune |
| --- | ---: | ---: | ---: | ---: | ---: |
| Memory in use | 43 MB | 66 MB | 94 MB | 81 MB | 85 MB |
| Processor time per frame | 4.3 ms | 8.2 ms | 5.4 ms | 6.0 ms | 4.2 ms |
| Processor time in 40 s | 5.5 s | 5.2 s | 3.8 s | 11.6 s | 12.8 s |
| Frames shown per second | 32 | 16 | 18 | 48 | 75 |

### Opening a page and going back

| Measure | Framebind | Compose | Flutter | One | Rune |
| --- | ---: | ---: | ---: | ---: | ---: |
| Memory in use | 43 MB | 55 MB | 107 MB | 100 MB | 109 MB |
| Processor time per frame | 4.0 ms | 5.7 ms | 4.9 ms | 6.0 ms | 6.5 ms |
| Processor time in 40 s | 3.5 s | 5.1 s | 5.2 s | 5.5 s | 6.6 s |
| Frames shown per second | 22 | 22 | 27 | 23 | 25 |

**Where others do better.** Flutter needs less processor time in total on the list. Rune's list draws 75 frames a second, so each is as cheap as Framebind's, and the total is more than twice as high.

## The spread: median (smallest to largest)

| App and screen | Runs | Memory, MB |
| --- | ---: | ---: |
| Framebind, list | 3 | 42.6 (42.6 to 42.6) |
| Compose, list | 3 | 66.4 (52.2 to 70.4) |
| Flutter, list | 3 | 94.4 (94.3 to 94.5) |
| One, list | 3 | 80.7 (80.6 to 87.2) |
| Rune, list | 3 | 84.9 (84.5 to 84.9) |
| Framebind, page | 3 | 43.4 (43.2 to 43.5) |
| Compose, page | 3 | 54.6 (54.6 to 54.6) |
| Flutter, page | 3 | 107.4 (107.2 to 108.0) |
| One, page | 3 | 100.3 (100.3 to 100.7) |
| Rune, page | 3 | 108.6 (108.1 to 113.6) |

## What to keep in mind

- **The same swipe scrolls for a different time in each framework.** One and Rune bring physics of their own, and Compose and Flutter theirs. An app that scrolls longer draws more frames, so the time per frame and the time in 40 s are both here.
- **Each app opens the page with its own framework's transition.** Rune draws a shadow under the moving page.
- **The apps look alike, not equal.** One's button keeps Material's own look, and Framebind's cards are about 4 dp lower than the others', so a part of the next card shows.

The whole output of the evaluation: [`raw/2026-12-30-galaxy-a53-five-apps.txt`](raw/2026-12-30-galaxy-a53-five-apps.txt).
