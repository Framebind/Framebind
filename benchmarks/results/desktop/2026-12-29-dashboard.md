# One dashboard in five frameworks on a quiet Mac, with energy, 2026-12-29

The app of [`benchmarks/desktop/SPEC.md`](../../desktop/SPEC.md) in Framebind 0.1.0 (ef5d07960), GPUI 0.3.0, Rune (`dev`, e63df0ba87b8), AwAUI 0.3.29 and One 3.27.1, measured by [`benchmarks/desktop/runner`](../../desktop/runner/README.md) on a MacBook Air with an Apple M4, 16 GB, macOS 27.3, 60 Hz, on its charger. Three runs of each case, the apps taking turns; 260 runs with the warm-ups, none failed, and other programs disturbed 4 of them. Raw rows: [`raw/2026-12-29-dashboard.tsv`](raw/2026-12-29-dashboard.tsv).

Compare numbers inside this file only: a Mac that is busy with other programs reads differently.

## Processor time, in seconds

The median, with the smallest and the largest run. 10 s of scrolling, sorting and searching 20 times, 10 s of live numbers.

| Case | Framebind | GPUI | Rune | AwAUI | One |
| --- | ---: | ---: | ---: | ---: | ---: |
| scroll, 1,000 rows | 1.07 (1.07 to 1.20) | 1.54 (1.53 to 1.61) | 1.21 (1.19 to 1.23) | 1.65 (1.59 to 1.70) | 3.01 (2.95 to 3.04) |
| sort, 1,000 rows | 0.09 (0.09 to 0.09) | 0.11 (0.11 to 0.12) | 0.28 (0.27 to 0.29) | 0.11 (0.11 to 0.11) | 0.70 (0.65 to 0.72) |
| search, 1,000 rows | 0.10 (0.09 to 0.10) | 0.11 (0.11 to 0.11) | 0.27 (0.27 to 0.29) | 0.12 (0.11 to 0.12) | 1.07 (1.06 to 1.09) |
| live, 1,000 rows | 0.25 (0.25 to 0.28) | 0.36 (0.35 to 0.37) | 0.50 (0.48 to 0.52) | 0.29 (0.28 to 0.32) | 0.34 (0.34 to 0.36) |
| scroll, 100,000 rows | 1.08 (1.07 to 1.09) | 1.52 (1.51 to 1.53) | 1.20 (1.19 to 1.22) | 1.64 (1.64 to 1.66) | 3.02 (2.97 to 3.03) |
| sort, 100,000 rows | 0.17 (0.16 to 0.18) | 0.20 (0.19 to 0.22) | 0.54 (0.53 to 0.54) | 0.29 (0.29 to 0.30) | 0.96 (0.94 to 0.97) |
| search, 100,000 rows | 0.23 (0.23 to 0.24) | 0.15 (0.15 to 0.16) | 0.37 (0.37 to 0.39) | 0.20 (0.17 to 0.21) | 1.23 (1.22 to 1.23) |
| live, 100,000 rows | 0.25 (0.24 to 0.26) | 0.36 (0.36 to 0.36) | 0.47 (0.44 to 0.48) | 0.27 (0.27 to 0.27) | 0.35 (0.35 to 0.36) |
| scroll, 1,000 rows, every one built | 1.18 (1.18 to 1.18) | 4.53 (4.53 to 4.56) | 1.27 (1.27 to 1.28) | 2.56 (2.52 to 2.61) | 2.97 (2.96 to 3.00) |
| sort, 1,000 rows, every one built | 0.10 (0.10 to 0.10) | 0.48 (0.47 to 0.48) | 0.35 (0.33 to 0.35) | 0.32 (0.32 to 0.33) | 0.54 (0.48 to 0.55) |
| search, 1,000 rows, every one built | 0.65 (0.65 to 0.68) | 0.59 (0.58 to 0.59) | 0.36 (0.36 to 0.39) | 0.36 (0.34 to 0.38) | 1.66 (1.63 to 1.68) |
| live, 1,000 rows, every one built | 0.30 (0.30 to 0.31) | 2.17 (2.16 to 2.18) | 0.92 (0.92 to 0.94) | 0.67 (0.67 to 0.69) | 0.47 (0.46 to 0.48) |
| scroll, 1,000,000 rows * | 1.07 (1.05 to 1.08) | 1.53 (1.52 to 1.63) | 1.22 (1.19 to 1.32) | 1.70 (1.68 to 1.90) | 3.04 (3.00 to 3.06) |

\* A list of Framebind holds 262,144 rows of this height at most, so it showed only those. This row is no fair comparison.

## Processor energy, in joules

What macOS counts for the app's processes: the processor alone, without the graphics chip, the screen and the system's own programs.

| Case | Framebind | GPUI | Rune | AwAUI | One |
| --- | ---: | ---: | ---: | ---: | ---: |
| scroll, 1,000 rows | 0.07 (0.07 to 0.07) | 0.15 (0.15 to 0.16) | 0.31 (0.30 to 0.31) | 0.14 (0.13 to 0.14) | 5.23 (5.16 to 5.26) |
| sort, 1,000 rows | 0.01 (0.01 to 0.01) | 0.02 (0.01 to 0.02) | 0.10 (0.06 to 0.10) | 0.01 (0.01 to 0.01) | 0.10 (0.10 to 0.13) |
| search, 1,000 rows | 0.01 (0.01 to 0.01) | 0.02 (0.02 to 0.02) | 0.07 (0.06 to 0.07) | 0.01 (0.01 to 0.01) | 0.95 (0.95 to 0.98) |
| live, 1,000 rows | 0.02 (0.02 to 0.02) | 0.04 (0.04 to 0.04) | 0.21 (0.20 to 0.23) | 0.02 (0.02 to 0.02) | 0.03 (0.03 to 0.03) |
| scroll, 100,000 rows | 0.07 (0.07 to 0.07) | 0.14 (0.14 to 0.16) | 0.31 (0.29 to 0.32) | 0.13 (0.13 to 0.14) | 5.16 (5.14 to 5.25) |
| sort, 100,000 rows | 0.03 (0.03 to 0.04) | 0.04 (0.04 to 0.05) | 0.85 (0.85 to 0.85) | 0.15 (0.14 to 0.15) | 0.57 (0.56 to 0.58) |
| search, 100,000 rows | 0.10 (0.09 to 0.10) | 0.03 (0.03 to 0.03) | 0.34 (0.34 to 0.38) | 0.07 (0.07 to 0.09) | 1.47 (1.44 to 1.52) |
| live, 100,000 rows | 0.02 (0.02 to 0.02) | 0.04 (0.04 to 0.04) | 0.22 (0.22 to 0.23) | 0.02 (0.02 to 0.02) | 0.03 (0.03 to 0.03) |
| scroll, 1,000 rows, every one built | 0.07 (0.07 to 0.07) | 14.79 (14.72 to 15.00) | 0.26 (0.26 to 0.27) | 0.19 (0.18 to 0.21) | 4.93 (4.90 to 5.02) |
| sort, 1,000 rows, every one built | 0.01 (0.01 to 0.01) | 0.25 (0.24 to 0.25) | 0.47 (0.47 to 0.50) | 0.08 (0.08 to 0.09) | 0.17 (0.17 to 0.19) |
| search, 1,000 rows, every one built | 0.39 (0.38 to 0.40) | 0.58 (0.58 to 0.59) | 0.74 (0.72 to 0.75) | 0.23 (0.21 to 0.25) | 2.28 (2.28 to 2.29) |
| live, 1,000 rows, every one built | 0.02 (0.02 to 0.02) | 1.04 (1.04 to 1.05) | 0.52 (0.51 to 0.83) | 0.05 (0.05 to 0.06) | 0.04 (0.04 to 0.04) |
| scroll, 1,000,000 rows * | 0.07 (0.07 to 0.07) | 0.15 (0.15 to 0.16) | 0.30 (0.22 to 0.30) | 0.14 (0.14 to 0.15) | 5.18 (5.14 to 5.21) |

## Memory, start, frames and power

| | Framebind | GPUI | Rune | AwAUI | One |
| --- | ---: | ---: | ---: | ---: | ---: |
| Memory after 10 s at rest, 1,000 rows, MB | 66.7 | 75.5 | 61.7 | 70.1 | 50.3 |
| The same, 100,000 rows | 76.6 | 85.0 | 58.7 | 73.3 | 59.9 |
| The same, 1,000 rows, every one built | 105.1 | 122.4 | 59.5 | 78.4 | 154.4 |
| Highest memory of the run at rest, 1,000 rows, MB | 115 | 127 | 118 | 129 | 50 |
| Memory after scrolling, 1,000 rows, MB | 116 | 142 | 135 | 188 | 62 |
| Start to the first frame, ms | 173 | 179 | 161 | 97 | 134 |
| Frames on the screen in 10 s of scrolling (600 refreshes) | 601 | 599 | 598 | 565 | 598 |
| Time of the graphics chip while scrolling, s | 0.68 | 0.22 | 0.96 | 1.99 | not seen |
| Whole Mac while scrolling, W | 4.50 | 4.49 | 4.60 | 4.63 | 5.60 |
| Whole Mac while scrolling with every row built, W | 4.49 | 6.98 | 4.55 | 4.66 | 5.41 |

All five are at rest when nothing happens: at most 0.02 s of processor time and 0.01 J in 10 s.

## What it says

- **Processor:** Framebind needs the least for scrolling, sorting and live numbers in each comparable case, and for searching 1,000 rows. It is behind in two: searching 100,000 rows (GPUI and AwAUI need less) and searching with every row built (GPUI, Rune and AwAUI need less).
- **Energy:** while scrolling, Framebind's processes take half of what the next one takes. AwAUI is level with it for live numbers and for sorting and searching 1,000 rows. In the two searches named above, GPUI (100,000 rows) and AwAUI (both) need less. The sensor for the whole Mac is coarse: it shows only that One draws about 1 W more while scrolling, and GPUI about 2.5 W more with every row built. Differences below 0.3 W say nothing.
- **Memory:** at rest with 1,000 rows One needs the least, then Rune, then Framebind; with 100,000 rows AwAUI needs less than Framebind too. With every row built, Framebind takes 38 MB more at rest than with the visible rows only; Rune takes no more. After scrolling Framebind is second to One.
- **Frames:** Framebind shows a frame at every refresh. AwAUI misses about 35 of 600.
- **Graphics chip:** GPUI keeps it busy for a third of Framebind's time while scrolling. The chip changes its speed, so these seconds are a rough measure.
- **Start:** AwAUI is the fastest, Framebind is fourth. The frameworks offer different moments for their first frame.
- One lets the system draw, so the graphics chip's work, and the memory of what is on the screen, are in no number of the app.
