# Feed, page change and dialogs in three frameworks: Pixel 8 through Firebase Test Lab, 2026-12-04

The power rails of a Pixel 8 (`shiba`, Android 16, SDK 36) while Framebind's gallery, the Compose app and the Flutter app run the same screens. `scripts/lab-energy.sh --probe 5`: 24 test cases passed, 0 failed. 22 runs of 40 s in two passes, the second backwards.

- Every app was compiled with `cmd package compile -m speed -f` before the first run, and 120 s of the gallery's feed ran before it, unmeasured.
- The phone's animation scales were 0, set to 1 for the run and restored.
- Release builds. The gallery's frame report was off (`report=0`).

Output: [`raw/2026-12-04-pixel8-probe5c-report.txt`](raw/2026-12-04-pixel8-probe5c-report.txt).

## Results, median of 2 runs (mW)

| App and screen | GPU | CPU | Memory | All rails |
| --- | --- | --- | --- | --- |
| Framebind, island dialog | 10.6 (9.7, 11.5) | 192.9 (171.0, 214.7) | 84.4 | 1,206.4 |
| Compose, island dialog | 13.8 (13.6, 14.1) | 230.0 (212.2, 247.8) | 93.8 | 1,202.7 |
| Framebind, dialog | 7.5 (7.4, 7.6) | 170.3 (160.4, 180.2) | 79.7 | 1,094.4 |
| Compose, dialog | 9.6 (9.4, 9.9) | 237.8 (229.4, 246.2) | 99.9 | 1,221.6 |
| Flutter, dialog | 15.9 (15.3, 16.5) | 223.4 (205.6, 241.2) | 93.7 | 1,180.3 |
| Framebind, feed | 9.7 (9.0, 10.3) | 198.9 (192.6, 205.2) | 87.9 | 1,164.7 |
| Compose, feed | 9.1 (8.4, 9.8) | 209.6 (202.3, 216.8) | 89.3 | 1,171.3 |
| Flutter, feed | 12.7 (12.1, 13.3) | 214.1 (209.6, 218.5) | 91.7 | 1,207.4 |
| Framebind, page change | 10.0 (9.9, 10.2) | 198.6 (180.8, 216.3) | 86.8 | 1,204.7 |
| Compose, page change | 8.9 (8.6, 9.1) | 213.3 (199.6, 227.1) | 88.4 | 1,279.4 |
| Flutter, page change | 13.9 (13.8, 14.0) | 220.1 (214.2, 226.1) | 96.6 | 1,240.4 |

- **Dialog:** Framebind is lowest on all three rails. The dialogs of the other two are windows the system animates, so their rails include the system's work for it.
- **Island dialog**, which grows out of a pill at the top: GPU 23% under Compose. The CPU difference is inside the spread. The gallery's spring was made slower after this run.
- **Feed:** the CPU is lowest, against Compose inside the spread. The GPU is 0.6 mW over Compose, also inside the spread.
- **Page change:** the GPU is 1.1 mW over Compose, 13% and beyond the spread. The CPU is lowest, inside the spread.

[A run earlier that day](2026-12-04-pixel8-fair-rerun.md) did not compile the apps first. Its CPU numbers are higher, most of all Compose's.
