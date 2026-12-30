# The list and memory at rest against Compose and Flutter: Poco X8 Pro, 2026-11-29

`scripts/compare.sh` on a Poco X8 Pro, Android 16, 1268 × 2756 at 120 Hz, font scale 0.9. Release against release, each app compiled with `cmd package compile -m speed`, the same scripted input, five runs each, thermal status 0 before and after. The Flutter app is built with Flutter 3.50.1 and draws with Impeller on Vulkan.

Framebind's column appears twice, since each pair ran on its own.

## List flings

| Measure | Compose | Framebind | Flutter | Framebind |
| --- | --- | --- | --- | --- |
| Average time between frames | 8.33 ms | 8.29 ms | 8.29 ms | 8.29 ms |
| CPU per frame drawn | 8.433 ms | 5.686 ms | 8.246 ms | 5.736 ms |
| CPU over the window, % of one core | 41.99 | 45.13 | 35.93 | 45.52 |
| Dropped frames | 0 | 0 | 0 | 0 |

A fling moves for about 26.8 s of the window in Framebind, 16.9 s in Compose and 14.4 s in Flutter. Framebind draws more frames, so the CPU per frame is what compares.

`compare.sh` counts 10 stalls a run for Flutter. They are one more frame after each fling, for the page's footer, and not a jump in the motion.

## Memory at rest

| Measure | Compose | Framebind | Flutter | Framebind |
| --- | --- | --- | --- | --- |
| PSS | 88,698 KB | 78,478 KB | 160,018 KB | 77,468 KB |
| GPU memory | 84,705,280 B | 84,389,888 B | 124,395,520 B | 84,389,888 B |
| Native heap | 14,021 KB | 14,813 KB | 27,828 KB | 14,789 KB |
| Java heap | 6,836 KB | 2,252 KB | 5,244 KB | 1,732 KB |

Compose's PSS spreads by 23 MB over its runs, so its difference to Framebind reads as level.

Raw rows against Compose: [list](raw/2026-11-29-defaults-compose-list.tsv), [memory](raw/2026-11-29-defaults-compose-settled.tsv). Against Flutter: [list](raw/2026-11-29-defaults-flutter-list.tsv), [memory](raw/2026-11-29-defaults-flutter-settled.tsv).
