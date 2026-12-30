# Three frameworks on an iPhone 16 Pro, 2026-12-30

On both screens Framebind uses less memory and less processor time than Flutter. SwiftUI uses the least memory by far and half of Framebind's processor time on the list; on the page change the two are close.

**The apps.** The same two screens in three frameworks: a list of twelve cards that a script flings, and a button that opens a page, with a swipe back after it. Framebind is the gallery of 30 December 2026, built with LLVM and with its memory protection on. The others are [`apple-swiftui`](../../apple-swiftui) and [`android-flutter`](../../android-flutter/README.md) (Flutter 3.50.1), built for iPhone. All are release builds that hold the phone upright.

**The run.** One XCTest for all apps ([`iphone-frameworks`](../../iphone-frameworks)) in Firebase Test Lab. Every app runs once on both screens without being measured, then each is measured in three passes, the second backwards and the third mixed. A part is a fresh start and five rounds of 8 s after one that is not counted. All 18 parts were valid, and the phone reported no heat.

**The phone.** iPhone 16 Pro, iOS 18.3.2, 120 Hz.

## Results, median of three parts (smallest to largest)

| App and screen | Memory in use, MB | Highest memory, MB | Processor time in 8 s, s |
| --- | ---: | ---: | ---: |
| Framebind, list | 84.8 (84.8 to 84.9) | 85.9 (85.9 to 86.0) | 0.831 (0.815 to 0.845) |
| Flutter, list | 126.6 (125.0 to 127.0) | 161.2 (160.7 to 161.2) | 1.144 (1.068 to 1.167) |
| SwiftUI, list | 17.3 (17.1 to 17.4) | 17.4 (17.2 to 17.5) | 0.416 (0.412 to 0.431) |
| Framebind, page | 53.6 (53.5 to 53.9) | 84.0 (83.9 to 84.0) | 0.303 (0.302 to 0.309) |
| Flutter, page | 140.4 (128.4 to 146.4) | 164.5 (164.4 to 165.6) | 0.784 (0.783 to 0.796) |
| SwiftUI, page | 17.8 (17.7 to 17.9) | 22.0 (22.0 to 22.0) | 0.284 (0.282 to 0.289) |

## What to keep in mind

- **SwiftUI's drawing is not in these numbers.** `XCTCPUMetric` and `XCTMemoryMetric` count the app's own process. iOS draws the views of a SwiftUI app in a process of the system. Framebind and Flutter draw in the app, so theirs is counted.
- **No frames.** XCTest reports late frames from iOS 26 on, so there is no time per frame here.
- **The same swipe moves the list by a different distance:** about 440 points in Framebind, 390 in Flutter and 365 in SwiftUI.
- **The apps look alike, not equal.** Framebind has its iPhone look, with cards about 20 points lower than the others'.
