# The Rune twin

The Feed and Transition screens of [`../android-flutter`](../android-flutter/README.md) in [Rune](https://github.com/anomalyco/rune) (MIT) with the components of `rune-kit`, pinned to the `dev` revision `e63df0ba87b88cdaeef2bdb9182fdeec8bc96f8a` of 2026-12-28, the one of [`../desktop/rune`](../desktop/rune/README.md). For the comparison on Android; it is in no store.

- **Start:** `adb shell am start -n dev.framebind.runetwin/.MainActivity --es open feed` (or `transition`). `MainActivity` extends Rune's activity and hands the extra to the app as a link, `App::on_open_url`. Without it the app shows the feed.
- **Build:** Rust 1.99.1 (`rust-toolchain.toml`), Rune's own tool from the same revision (`cargo install --locked --path crates/rune-cli` in Rune's repository), Android SDK 36, an NDK and `kotlinc` 2.2.0 on the path, then `rune android build --release --abi arm64-v8a` (or `x86_64`). The packaging is the tool's default for a release: the library stored uncompressed, no R8. The release profile is the one of Rune's own workspace. The tool signs with a debug key it makes.
- **Test:** `cargo test`, on the computer.
- **From Rune:** the scroll view with its own physics, the navigator (`NavigationStack`) with its slide, the button, the text in the phone's system font, the accessibility tree.
- **Transition:** Rune's page stack for Android (`open_window`) shows a page at once, with no transition. `NavigationStack` of `rune-kit` has one, the same on every system: the new page slides in from the right on a spring, the old page moves 30% to the left and gets a thin dark layer. Android's Back slides it out again.
- **By hand:** the card (a column with a fill, a line and round corners, since the kit's `Card` has neither fill nor border), and the Flutter app's colours, sizes and type set on the kit.
- **The list:** 12 cards in one scroll view, all built. Rune puts off the layout of those out of sight; its documentation keeps `virtual_rows` for large lists.

The iPhone build is made by [`../iphone-frameworks/build.sh`](../iphone-frameworks/build.sh) from `src/main.rs`; there `--open feed` or `--open transition` is a process argument.
