#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
export CLANG_MODULE_CACHE_PATH="$PWD/target/swift-cache"
app="$(mktemp -d)/AlifboXProbe.app"
mkdir -p "$app/Contents/MacOS"
swiftc platforms/macos/InputMethod/Probe.swift -o "$app/Contents/MacOS/Probe"
echo '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.alifbox.KeyboardProbe</string><key>CFBundleExecutable</key><string>Probe</string><key>CFBundleName</key><string>AlifboX Probe</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' > "$app/Contents/Info.plist"
codesign -f -s - "$app"
"$app/Contents/MacOS/Probe"
