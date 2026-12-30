# Feed and page change in One for Android

One 3.27.1. The app has no package.json: the `one` binary carries the framework. Android builds need Linux on x86_64, `java`
and the Android SDK at `ANDROID_HOME` with cmdline-tools 24.0 (zip 17093898), build-tools 37.0.0, platform android-37.0 and
NDK 27.1.12297006.

```sh
curl -fsSL https://onestack.dev/install.sh -o install.sh   # read it, then:
ONE_VERSION=3.27.1 sh install.sh
one check --target android && one test --platform ios      # headless; the plain `one test` fails in One's web build
one build --target android --outdir .one/build-android     # arm64; android-x86_64 for an emulator
adb shell am start -n dev.framebind.onetwin/dev.peach.core.PeachActivity --es open transition   # or feed
```

The build signs `app.apk` with a debug key that One makes.

From the framework: `UI.VirtualList`, `UI.Scroll`, the router's `Stack` with its default Android page change (Material's
shared axis Z on fragments) and Back, and Compose's `OutlinedButton` as `Android.Button`.
By hand: the card, written in HTML and CSS, and the colors.
The intent's `open` is read with `getIntent()` through One's Android bindings.

The button keeps Material's own look (a pill with no fill and a 14 sp label): One gives no setting for its corner or font.
Its page change does not darken the page below, as the Flutter app's does.

The iPhone build is made by [`../iphone-frameworks/build.sh`](../iphone-frameworks/build.sh): `launch.ios.ts` reads `--open` from the
process arguments, and `OpenButton.ios.tsx` is a bordered `iOS.Button`.
