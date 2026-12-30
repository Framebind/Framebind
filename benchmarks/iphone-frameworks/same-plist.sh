#!/usr/bin/env bash
# Gives an app what a lab phone needs, the same for every app: portrait only, since such a phone may
# lie on its side, and the platform's names, which Rune's and One's packers leave out. Sign it after.
# Usage: same-plist.sh <app> device|sim
set -euo pipefail
plist="$1/Info.plist" platform=iPhoneOS name=iphoneos
[ "$2" = device ] || { platform=iPhoneSimulator name=iphonesimulator; }
plutil -replace CFBundleSupportedPlatforms -json "[\"$platform\"]" "$plist"
plutil -replace DTPlatformName -string "$name" "$plist"
plutil -remove 'UISupportedInterfaceOrientations~ipad' "$plist" 2>/dev/null || true
plutil -replace UISupportedInterfaceOrientations -json '["UIInterfaceOrientationPortrait"]' "$plist"
