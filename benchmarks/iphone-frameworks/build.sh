#!/usr/bin/env bash
# Builds the card list and the page change of five frameworks for the iPhone, and the UI test that
# measures them (FrameworksLab.swift), signed ad hoc for Firebase Test Lab. For a Mac that is thrown
# away afterwards: it puts Flutter, One and Rune's sources in a new temporary folder, and deletes
# nothing.
# Usage: build.sh <new output folder> [gallery|swiftui|flutter|one|rune|runner|check]...
#   Without names: everything. `check` runs the test's short plan on an iPhone Simulator.
#   LAB_SIM_ONLY=1 leaves the iPhone builds out.
# The output folder gets apps/<name>.ipa, lab.zip (the runner), sizes.tsv, logs/ and check/ (the
# Simulator's log and pictures).
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
framebind="$(cd "$here/../.." && pwd)"
[ $# -ge 1 ] || { sed -n '6,10p' "$0" | sed 's/^# //' >&2; exit 2; }
mkdir -p "$1"
out="$(cd "$1" && pwd)"
shift
[ $# -gt 0 ] || set -- gallery swiftui flutter one rune runner check
wanted=" $* "
work="$(mktemp -d -t iphone-frameworks)" || exit 1
mkdir -p "$out/logs" "$out/apps" "$work"/{device,sim}
minutes="${LAB_BUILD_MINUTES:-30}"
sim_only="${LAB_SIM_ONLY:-0}"

flutter_version=3.50.1
flutter_sha=872883d49965e0cc1d8e477d2d87f2f45930d13f94b34889e53783586f04c715
one_version=3.27.1
one_sha=16a35c8a5de91caef80195ba1d764fe487d64dbc655500a9a6a32b0b45d4f757
rune_rev=e63df0ba87b88cdaeef2bdb9182fdeec8bc96f8a
entitlements="$framebind/apple/Gallery/lab/entitlements.plist"

device() { [ "$sim_only" = 0 ]; }
wants() { [[ "$wanted" == *" $1 "* ]]; }
only_app() { find "$1" -maxdepth "${2:-1}" -name '*.app' -type d | head -1; }
place() { # <app> <device|sim> <name>
  [ -n "$1" ] && [ -d "$1" ] || { echo "no app for $3 ($2)"; return 1; }
  local app="$work/$2/$3.app"
  ditto "$1" "$app"
  "$here/same-plist.sh" "$app" "$2"
  [ "$2" = device ] || codesign --force --sign - "$app"
}

build_gallery() {
  cd "$framebind" || return
  device && scripts/build-apple.sh ipa --release --codegen llvm &&
    place "$framebind/target/apple/ios/Payload/Framebind Gallery.app" device gallery
  scripts/build-apple.sh sim --release --codegen llvm &&
    place "$framebind/target/apple/sim/Framebind Gallery.app" sim gallery
}

build_swiftui() {
  cd "$framebind" || return
  device && scripts/build-apple.sh twin-ipa --release &&
    place "$framebind/target/apple/twin-ios/Payload/Framebind SwiftUI Twin.app" device swiftui
  scripts/build-apple.sh twin-sim --release &&
    place "$framebind/target/apple/twin-sim/Framebind SwiftUI Twin.app" sim swiftui
  (cd benchmarks/apple-swiftui && swift test --scratch-path "$work/swiftui-test" 2>&1 | tail -5)
}

build_flutter() {
  local zip="$work/flutter.zip" app="$work/flutter-app"
  curl -fsSL -o "$zip" "https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_$flutter_version-stable.zip" || return
  echo "$flutter_sha  $zip" | shasum -a 256 -c - || return
  mkdir -p "$work/flutter-sdk" && unzip -q "$zip" -d "$work/flutter-sdk" || return
  export PATH="$work/flutter-sdk/flutter/bin:$PATH"
  flutter --disable-analytics >/dev/null 2>&1
  ditto "$framebind/benchmarks/android-flutter" "$app"
  cd "$app" || return
  flutter create --platforms ios --org dev.framebind --project-name fluttertwin . || return
  device && flutter build ios --release --no-codesign && place "$app/build/ios/iphoneos/Runner.app" device flutter
  # Flutter has no release build for the Simulator.
  flutter build ios --simulator --debug && place "$app/build/ios/iphonesimulator/Runner.app" sim flutter
}

build_one() {
  local app="$work/one-app" program="$work/one/bin/one"
  # Not One's installer: that takes the program and its checksum from the same server.
  mkdir -p "$work/one/bin"
  curl -fsSL -o "$program" "https://r2.peachsim.com/one-cli/$one_version/one-darwin-arm64" || return
  echo "$one_sha  $program" | shasum -a 256 -c - || return
  chmod 755 "$program"
  export PATH="$work/one/bin:$PATH"
  ditto "$framebind/benchmarks/android-one" "$app"
  cd "$app" || return
  one check --target ios
  device && one build --target ios --outdir "$work/one-ios"
  device && place "$(only_app "$work/one-ios" 4)" device one
  one build --target ios-simulator --outdir "$work/one-sim" && place "$(only_app "$work/one-sim" 3)" sim one
}

build_rune() {
  export RUSTUP_TOOLCHAIN=1.99.1 CARGO_TARGET_DIR="$work/rune-target"
  rustup toolchain install 1.99.1 --profile minimal -t aarch64-apple-ios -t aarch64-apple-ios-sim --no-self-update || return
  git init -q "$work/rune-src" && cd "$work/rune-src" || return
  git fetch -q --depth 1 https://github.com/anomalyco/rune $rune_rev && git checkout -q FETCH_HEAD || return
  local common=(--manifest-path "$framebind/benchmarks/android-rune/Cargo.toml" --bin runetwin --release
    --display-name "Rune Twin" --bundle-id dev.framebind.runetwin --no-sign)
  device && scripts/ios-app "${common[@]}" --target device --out "$work/rune-ios" && place "$(only_app "$work/rune-ios")" device rune
  scripts/ios-app "${common[@]}" --target sim --out "$work/rune-sim" && place "$(only_app "$work/rune-sim")" sim rune
}

# Test Lab's Xcode puts its own XCTest on the phone, so the runner is made with the nearest one here.
lab_xcode() {
  local name
  for name in 26.2 26.3 26.4 26.5 26.6; do
    if [ -d "/Applications/Xcode_$name.app" ]; then echo "/Applications/Xcode_$name.app/Contents/Developer"; return; fi
  done
  echo "${DEVELOPER_DIR:-$(xcode-select -p)}"
}

build_runner() { # <iphoneos|iphonesimulator> <device|sim>
  local sdk_name="$1" kind="$2" platform sdk template runner bundle target key
  DEVELOPER_DIR="$(lab_xcode)"
  export DEVELOPER_DIR
  echo "$DEVELOPER_DIR"
  platform="$(xcrun --sdk "$sdk_name" --show-sdk-platform-path)"
  sdk="$(xcrun --sdk "$sdk_name" --show-sdk-path)"
  template="$platform/Developer/Library/Xcode/Agents/XCTRunner.app"
  runner="$work/$kind/FrameworksLab-Runner.app"
  bundle="$runner/PlugIns/FrameworksLab.xctest"
  target=arm64-apple-ios17.0
  [ "$kind" = device ] || target+=-simulator
  mkdir -p "$bundle"
  cp "$template/Info.plist" "$template/PkgInfo" "$runner/"
  xcrun lipo "$template/XCTRunner" -thin arm64 -output "$runner/FrameworksLab-Runner" || return
  chmod +x "$runner/FrameworksLab-Runner"
  for key in CFBundleExecutable CFBundleName; do
    plutil -replace "$key" -string FrameworksLab-Runner "$runner/Info.plist"
  done
  plutil -replace CFBundleIdentifier -string dev.framebind.lab.frameworks.uitests.xctrunner "$runner/Info.plist"
  cp "$here/FrameworksLab-Info.plist" "$bundle/Info.plist"
  if [ "$kind" = sim ]; then
    plutil -replace CFBundleSupportedPlatforms -json '["iPhoneSimulator"]' "$bundle/Info.plist"
    plutil -replace DTPlatformName -string iphonesimulator "$bundle/Info.plist"
  fi
  (cd "$here" &&
    SDKROOT="$sdk" xcrun clang -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -O2 \
      -F "$platform/Developer/Library/Frameworks" -c TouchEvents.m -o "$work/$kind-touch.o" &&
    SDKROOT="$sdk" xcrun swiftc -target "$target" -sdk "$sdk" -swift-version 5 -O -parse-as-library \
      -module-name FrameworksLab -emit-library -Xlinker -bundle -import-objc-header TouchEvents.h \
      -F "$platform/Developer/Library/Frameworks" -I "$platform/Developer/usr/lib" \
      -L "$platform/Developer/usr/lib" -framework XCTest -framework XCUIAutomation \
      -o "$bundle/FrameworksLab" FrameworksLab.swift "$work/$kind-touch.o") || return
  codesign --force --sign - "$bundle"
  # macOS starts no Simulator process that has the phone's entitlement and an ad hoc signature.
  if [ "$kind" = device ]; then
    codesign --force --sign - --entitlements "$entitlements" "$runner"
  else
    codesign --force --sign - "$runner"
  fi
}

sign_app() {
  find "$1" \( -name '*.framework' -o -name '*.dylib' \) -prune -exec codesign --force --sign - {} \;
  find "$1" -name '*.appex' -prune -exec codesign --force --sign - --entitlements "$entitlements" {} \;
  codesign --force --sign - --entitlements "$entitlements" "$1"
}

run_check() {
  local udid runtime app
  DEVELOPER_DIR="$(lab_xcode)"
  export DEVELOPER_DIR
  xcrun simctl list runtimes
  runtime="$(xcrun simctl list runtimes -j | python3 -c '
import json, sys
found = [r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and r.get("platform") == "iOS"]
print(sorted(found, key=lambda r: [int(n) for n in r["version"].split(".")])[0]["identifier"])')"
  udid="$(xcrun simctl create lab "iPhone 16 Pro" "$runtime")" || return
  xcrun simctl bootstatus "$udid" -b >/dev/null
  "$here/write-xctestrun.sh" "$work/sim" "$work/check.xctestrun" look \
    "$(xcrun --sdk iphonesimulator --show-sdk-platform-path)/Developer" || return
  for app in "$work"/sim/*.app; do xcrun simctl install "$udid" "$app"; done
  timeout 900 xcodebuild test-without-building -xctestrun "$work/check.xctestrun" -destination "id=$udid" \
    -resultBundlePath "$work/check.xcresult" >"$out/check/xcodebuild.log" 2>&1
  echo "xcodebuild: $?"
  xcrun xcresulttool export attachments --path "$work/check.xcresult" --output-path "$out/check/pictures"
  xcrun simctl shutdown "$udid"
}

logged() {
  local name="$1" begin=$SECONDS status
  shift
  ("$@") >"$out/logs/$name.log" 2>&1
  status=$?
  echo "$name: exit $status, $((SECONDS - begin)) s"
}

ls -d /Applications/Xcode*.app
for name in gallery swiftui flutter one rune; do
  if wants "$name"; then logged "$name" "build_$name" & fi
done
if wants runner; then
  logged runner-device build_runner iphoneos device &
  logged runner-sim build_runner iphonesimulator sim &
fi
deadline=$((SECONDS + minutes * 60))
while [ -n "$(jobs -rp)" ] && [ $SECONDS -lt $deadline ]; do sleep 3; done
for job in $(jobs -rp); do echo "too slow: stopped"; pkill -P "$job"; kill "$job"; done

printf 'app\tapp_bytes\tipa_bytes\n' >"$out/sizes.tsv"
for app in "$work"/device/*.app; do
  [ -d "$app" ] || continue
  name="$(basename "$app" .app)"
  [ "$name" = FrameworksLab-Runner ] && continue
  sign_app "$app" >"$out/logs/sign-$name.log" 2>&1
  codesign --verify --deep "$app" || echo "$name: bad signature"
  mkdir -p "$work/ipa-$name/Payload" && ditto "$app" "$work/ipa-$name/Payload/$name.app"
  (cd "$work/ipa-$name" && zip -qr -X "$out/apps/$name.ipa" Payload)
  bytes="$(find "$app" -type f -exec stat -f %z {} + | awk '{s += $1} END {print s}')"
  printf '%s\t%s\t%s\n' "$name" "$bytes" "$(stat -f %z "$out/apps/$name.ipa")" >>"$out/sizes.tsv"
  plutil -p "$app/Info.plist" >"$out/logs/plist-$name.txt"
done
command cat "$out/sizes.tsv"
if [ -d "$work/device/FrameworksLab-Runner.app" ]; then
  (cd "$work/device" && zip -qr -X "$out/lab.zip" FrameworksLab-Runner.app)
fi
if wants check; then mkdir -p "$out/check"; logged check run_check; fi
exit 0
