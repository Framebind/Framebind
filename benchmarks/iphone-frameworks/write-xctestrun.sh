#!/usr/bin/env bash
# Writes the .xctestrun for the apps and the runner in one folder; the file stands beside that folder.
# Usage: write-xctestrun.sh <folder of the apps> <file> full|look [<the Simulator platform's Developer folder>]
# LAB_LETTERS names the apps to measure when some are installed another way than from this folder.
# A phone gets XCTest from Test Lab's Xcode; in the Simulator the runner has to be told where it is.
set -euo pipefail
apps="$1" file="$2" plan="$3" developer="${4:-}" search=""
if [ -n "$developer" ]; then
  search="<key>DYLD_FRAMEWORK_PATH</key>"
  search+="<string>$developer/Library/Frameworks:$developer/Library/PrivateFrameworks</string>"
  search+="<key>DYLD_LIBRARY_PATH</key><string>$developer/usr/lib</string>"
fi
folder="__TESTROOT__/$(basename "$apps")" paths="" letters=""
for pair in gallery:G swiftui:S flutter:F one:O rune:R; do
  if [ -d "$apps/${pair%:*}.app" ]; then
    paths+="<string>$folder/${pair%:*}.app</string>"
    letters+="${pair#*:}"
  fi
done
letters="${LAB_LETTERS:-$letters}"
command cat >"$file" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>__xctestrun_metadata__</key>
  <dict><key>FormatVersion</key><integer>1</integer></dict>
  <key>FrameworksLab</key>
  <dict>
    <key>BlueprintName</key><string>FrameworksLab</string>
    <key>ProductModuleName</key><string>FrameworksLab</string>
    <key>IsUITestBundle</key><true/>
    <key>IsXCTRunnerHostedTestBundle</key><true/>
    <key>TestBundlePath</key><string>__TESTHOST__/PlugIns/FrameworksLab.xctest</string>
    <key>TestHostPath</key><string>$folder/FrameworksLab-Runner.app</string>
    <key>TestHostBundleIdentifier</key><string>dev.framebind.lab.frameworks.uitests.xctrunner</string>
    <key>UITargetAppPath</key><string>$folder/gallery.app</string>
    <key>DependentProductPaths</key>
    <array>$paths
      <string>$folder/FrameworksLab-Runner.app</string>
      <string>$folder/FrameworksLab-Runner.app/PlugIns/FrameworksLab.xctest</string>
    </array>
    <key>PreferredScreenCaptureFormat</key><string>screenshots</string>
    <key>SystemAttachmentLifetime</key><string>deleteOnSuccess</string>
    <key>UserAttachmentLifetime</key><string>keepAlways</string>
    <key>TestingEnvironmentVariables</key>
    <dict><key>LAB_PLAN</key><string>$plan</string><key>LAB_APPS</key><string>$letters</string>$search</dict>
  </dict>
</dict>
</plist>
PLIST
plutil -lint "$file"
