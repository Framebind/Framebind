# Framebind

**A cross-platform UI framework in memory-safe Rust, built on security, efficiency and native feel.**

You write the screens once, and Framebind draws them itself on the GPU, on Android, iPhone, Mac, Linux and Windows.

```sh
rustup toolchain install 1.101.0
cargo +1.101.0 install framebind-cli --version 0.1.0 --locked
framebind create my-app
```

This writes an app for all five systems into the folder `my-app`. In that folder, start it with `framebind run linux`, `framebind run mac` or `framebind run windows` on your computer, with `framebind run ios-sim` in the iOS Simulator, or with `framebind run` on an Android phone. [All commands](#the-framebind-command) · [What you need first](#what-you-need-first)

- **Security.** Made for apps that hold secrets, and on by default. Memory that the app's Rust code frees is overwritten with zeros. A password that is shown hides itself again when you leave the field. When the app goes to the background, what it drew is wiped as well: the text layouts, the glyph atlases with their letter shapes, and the drawing buffers and pictures on the GPU. The memory of a password is locked in RAM, up to the system's limit, so that it is not swapped to disk. A copied password leaves the clipboard after 60 seconds, and Android blocks screenshots. Each system allows a different part of this: [what holds where, and what no framework can protect](docs/security.md#what-each-system-has).
- **Hardened itself.** No `unsafe` code in the core, the text engine, layout and widgets. 30 fuzz targets attack what it reads from outside, such as fonts, pictures and messages, and tests search freed memory for passwords.
- **Efficiency.** With its memory protection on, Framebind used less memory than Compose, Flutter, One and Rune in the same app on two Android phones, and less than Flutter on an iPhone ([numbers](benchmarks/README.md)). An app at rest draws nothing.
- **Native feel.** It follows the system's dark mode and reduced motion, and uses its keyboard, clipboard and screen reader (on Linux no screen reader yet).

![The home screen of the Framebind gallery on an Android phone, in the Soft look and in the Glass look, each in the light and the dark theme](docs/images/gallery.png)

The gallery, our sample app, in the two looks that come with Framebind, each light and dark.

Framebind draws with Metal on Apple systems, Direct3D 11 on Windows and Vulkan on Android and Linux. Version 0.1.0 is the first public one: before 1.0 a minor version may change the API ([changelog](CHANGELOG.md)).

## The `framebind` command

One tool from the first line to the finished package. Run it in the app's folder.

| Command | What it does |
| --- | --- |
| `framebind create <folder>` | Writes a new app for all five systems. `--platforms` takes only some of them, `--id` sets the application id, and `--name` the name under the icon |
| `framebind doctor [--fix]` | Checks your machine and the app. With `--fix` it asks once and installs what it can, but no linker, driver or system package |
| `framebind run [system]` | Builds the app and starts it. With no system it starts on the connected Android phone |
| `framebind add <package>` | Adds a plugin or a Rust package, and prints what is left to do for each system |
| `framebind build [system] [release]` | Builds the app, and with `release` the package you give away. With no system it makes the Android APK. `--sign <name>` signs the others ([more](docs/guides/building-an-app.md#19-an-app-for-linux-and-windows)) |
| `cargo test` | Runs the app's tests, with no phone |

`[system]` is one of these, on a machine that can build for it:

| System | `run` starts the app | `build` works |
| --- | --- | --- |
| `linux`, `windows` | On this computer | On that system |
| `mac` | On this computer | On a Mac |
| `ios` | On a connected iPhone, with your [signing identity and profile](docs/guides/apple-signing-and-distribution.md) | On a Mac |
| `ios-sim` | In the iOS Simulator you have open | On a Mac |

`framebind --help` lists every option, `framebind --version` the versions it works with, and `framebind -v` before a command shows each command line that it runs. It makes no installers.

## What an app looks like

A counter: the app's name, a number and a button.

```rust
use framebind_core::{Align, Justify, LiveRegion, View, signal};
use framebind_widgets::{ColorRole, SPACE, TypeRole, button, column, text};

pub fn app() -> impl View {
    let count = signal(0_u32);
    column((
        text("Counter").style(TypeRole::Display),
        text(move || count.get().to_string())
            .style(TypeRole::Number)
            .name("Count") // what a screen reader calls the number
            .live(LiveRegion::Polite), // and it reads each new value
        button("Add one").on_tap(move || count.update(|n| *n = n.saturating_add(1))),
    ))
    .align(Align::Center)
    .justify(Justify::Center)
    .gap(SPACE.l)
    .safe_area()
    .background(ColorRole::Background)
}
```

`app` runs once. When `count` changes, only the text that reads it is updated.

## What you need first

| For | You need |
| --- | --- |
| Every app | [Rust](https://rustup.rs) and a linker: `xcode-select --install` on a Mac, `sudo apt install gcc` on Linux, [Visual Studio Build Tools](https://visualstudio.microsoft.com/downloads/) with "Desktop development with C++" on Windows |
| Android | JDK 17 or later, the Android SDK with accepted licences, and a phone with Android 11 or later or an `x86_64` emulator |
| iPhone and Mac | a Mac with Apple silicon and Xcode 26 or later |
| Linux | a Wayland desktop and a Vulkan driver |
| Windows | Windows 10 version 1809 or later |

`framebind create` writes the counter above as an app, and `framebind doctor` says what is missing on your machine.

## What works where

Framebind runs on all five systems. Touch or mouse, text input, clipboard, pictures and dark mode work on each.

| System | From | Good to know |
| --- | --- | --- |
| Android | 11 | Screen reader and hardware keyboard |
| iPhone | iOS 16 | VoiceOver and sharing |
| Mac | macOS 14, Apple silicon | A native window and menu bar, VoiceOver |
| Windows | 10, version 1809 | Pen, touchpad and screen readers |
| Linux | Wayland | Follows the desktop's settings. **No screen reader and no X11 yet** |

Plugins for every system: HTTPS, connectivity, file picker, notifications and a secure store for small secrets.

The full list: [what works where](docs/platforms.md).

## Before you choose it

- **The numbers above** come from a [Pixel 8](benchmarks/results/android/2026-12-30-pixel8-five-apps.md), a [Galaxy A53](benchmarks/results/android/2026-12-30-galaxy-a53-five-apps.md) and an [iPhone 16 Pro](benchmarks/results/apple/2026-12-30-iphone16pro-three-apps.md), with Framebind built as your app is. Other frameworks do better in some rows of these reports, such as Flutter in the total processor time of a scrolled list on the Galaxy A53. On the iPhone, SwiftUI used the least memory: 17 MB against 85 MB, not counting what iOS draws for it outside the app.
- **It starts later** than the Compose app ([293 ms against 213 ms](benchmarks/results/android/2026-12-08-poco-session.md)), **and is larger** ([10.34 MB against 5.40 MB](benchmarks/results/android/2026-12-26-app-size.md)).
- **Not there yet:** right-to-left text, centred or justified paragraphs, your own fonts, tools for translation, web views, maps and other native views, a camera plugin, hot reload. [What's planned](docs/planned.md).
- **Not planned:** a web version.
- **Android and Linux** need Vulkan.
- **No app** built with it is in a store yet.

## Where to go on

- **Read an app:** [Notes](examples/notes/README.md), a small one for all five systems, with a password in the system's secure store
- **Build an app:** [the guide](docs/guides/building-an-app.md), then [testing](docs/guides/testing.md)
- **Missing a widget or a plugin?** [Build it in your own app](docs/guides/extending.md), or [write a plugin](docs/guides/writing-a-plugin.md)
- **Judge the framework:** [security](docs/security.md), [architecture](docs/architecture.md), [benchmarks](benchmarks/README.md)
- **Work on Framebind:** [contributing](CONTRIBUTING.md), [setup and checks](docs/guides/working-on-the-framework.md), and [`AGENTS.md`](AGENTS.md) for coding agents
- **Everything else:** [all documents](docs/README.md), [published packages](PACKAGES.md), [code of conduct](CODE_OF_CONDUCT.md), [reporting a security problem](SECURITY.md)

## Licence

Framebind is licensed under [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE), at your choice. The bundled Lucide icons are under the ISC licence, some of them under MIT ([their licence](crates/framebind-widgets/assets/lucide/LICENSE)). The Android accessibility adapter in `vendor/accesskit_android` is a fork of AccessKit's, under `(MIT OR Apache-2.0) AND BSD-3-Clause`.
