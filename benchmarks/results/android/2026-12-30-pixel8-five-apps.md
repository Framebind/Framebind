# Five frameworks on a Pixel 8, 2026-12-30

Framebind uses the least memory of the five. Its graphics chip power is level with Compose and below the other three. Its processor power is below One on both screens, below Compose on the list and below Rune on the page change, and level with the rest.

**The apps.** The same two screens in five frameworks: a list of twelve cards that a script flings, and a button that opens a page, with Back after it. Framebind is the gallery of 30 December 2026, built with LLVM. The others are [`android-compose`](../../android-compose/README.md) (Material 3 1.4.0), [`android-flutter`](../../android-flutter/README.md) (Flutter 3.50.1), [`android-one`](../../android-one/README.md) (One 3.27.1) and [`android-rune`](../../android-rune/README.md) (Rune at `e63df0b`, 28 December 2026). All are release builds for arm64, compiled ahead of time on the phone, and none shows its own frame times. Framebind's app ran with its memory protection on: it overwrites freed memory with zeros. Only its block on screenshots was off.

**The run.** `scripts/lab-energy.sh --probe 13` ([how it works](../../README.md)): every app runs once on both screens without being measured, then each has windows of 40 s in three passes, the second backwards and the third mixed. Power is that of the phone's own meters, processor time is from `/proc`, frames are those that Android's compositor counted, and memory is the PSS of all the app's processes right after the window.

**The phone.** A real Pixel 8 (`shiba`) in Google's Firebase Test Lab, Android 16. Two runs, pooled: 30 windows each. In the first, the last two windows (One and Compose on the page change) are missing, because the phone recorded a trace of its own at that moment; they count nowhere.

## Results, medians

### Scrolling a list

| Measure | Framebind | Compose | Flutter | One | Rune |
| --- | ---: | ---: | ---: | ---: | ---: |
| Memory in use | 89 MB | 100 MB | 172 MB | 146 MB | 145 MB |
| Processor, power | 169 mW | 188 mW | 171 mW | 212 mW | 179 mW |
| Graphics chip, power | 6.6 mW | 7.1 mW | 8.0 mW | 12.5 mW | 9.9 mW |
| Processor time per frame | 5.9 ms | 6.3 ms | 7.5 ms | 6.2 ms | 6.4 ms |
| Processor time in 40 s | 2.8 s | 3.2 s | 4.0 s | 5.0 s | 2.2 s |
| Frames shown per second | 12 | 13 | 13 | 20 | 8 |

### Opening a page and going back

| Measure | Framebind | Compose | Flutter | One | Rune |
| --- | ---: | ---: | ---: | ---: | ---: |
| Memory in use | 89 MB | 99 MB | 179 MB | 178 MB | 160 MB |
| Processor, power | 166 mW | 181 mW | 185 mW | 207 mW | 229 mW |
| Graphics chip, power | 6.5 mW | 6.4 mW | 10.0 mW | 11.0 mW | 40.8 mW |
| Processor time per frame | 5.2 ms | 5.1 ms | 6.5 ms | 4.8 ms | 5.6 ms |
| Processor time in 40 s | 2.3 s | 2.4 s | 3.8 s | 4.1 s | 3.7 s |
| Frames shown per second | 11 | 12 | 15 | 21 | 16 |

Two differences are beyond the spread against Compose: the processor on the list (10 % lower) and the memory. On the graphics chip the two are level: 7 % lower on the list, 2 % higher on the page change, both inside the spread.

**Where others do better.** Rune needs less processor time in total on the list, because its list stops sooner and draws fewer frames. On the page change, One and Compose need a little less time per frame.

## The spread: median (smallest to largest)

| App and screen | Runs | Memory, MB | Processor, mW | Graphics chip, mW |
| --- | ---: | ---: | ---: | ---: |
| Framebind, list | 6 | 88.5 (88.1 to 88.9) | 168.8 (161.0 to 179.4) | 6.6 (6.4 to 6.9) |
| Compose, list | 6 | 99.7 (92.6 to 108.5) | 187.7 (177.8 to 190.7) | 7.1 (6.4 to 7.6) |
| Flutter, list | 6 | 172.3 (171.4 to 176.7) | 171.2 (159.8 to 175.2) | 8.0 (7.4 to 8.4) |
| One, list | 6 | 146.3 (143.7 to 155.3) | 212.1 (207.5 to 221.7) | 12.5 (12.0 to 13.4) |
| Rune, list | 6 | 144.8 (144.6 to 145.2) | 179.4 (173.4 to 198.2) | 9.9 (9.8 to 11.7) |
| Framebind, page | 6 | 89.2 (88.8 to 89.6) | 166.3 (153.2 to 176.8) | 6.5 (5.9 to 6.7) |
| Compose, page | 5 | 99.3 (98.7 to 100.3) | 180.9 (169.5 to 197.1) | 6.4 (6.1 to 6.5) |
| Flutter, page | 6 | 178.7 (178.0 to 178.9) | 185.4 (169.7 to 195.3) | 10.0 (9.5 to 10.4) |
| One, page | 5 | 177.9 (177.6 to 180.2) | 206.5 (190.9 to 209.4) | 11.0 (10.3 to 11.5) |
| Rune, page | 6 | 159.9 (159.2 to 172.6) | 229.0 (208.9 to 242.3) | 40.8 (38.5 to 42.5) |

## What to keep in mind

- **The same swipe scrolls for a different time in each framework.** One and Rune bring physics of their own, and Compose and Flutter theirs. An app that scrolls longer draws more frames, so the time per frame and the time in 40 s are both here.
- **Each app opens the page with its own framework's transition.** Rune draws a shadow under the moving page.
- **The apps look alike, not equal.** One's button keeps Material's own look, and Framebind's cards are about 4 dp lower than the others', so a part of the next card shows.

The whole output of the evaluation: [`raw/2026-12-30-pixel8-five-apps.txt`](raw/2026-12-30-pixel8-five-apps.txt).
