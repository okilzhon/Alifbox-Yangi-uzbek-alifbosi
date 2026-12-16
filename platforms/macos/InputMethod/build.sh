#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
if [ -x target/cargo/bin/cargo ]; then
  export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup"
  export PATH="$CARGO_HOME/bin:$PATH" RUSTUP_TOOLCHAIN=stable
fi
export MACOSX_DEPLOYMENT_TARGET=13.0 CLANG_MODULE_CACHE_PATH="$PWD/target/swift-cache"
mac=platforms/macos
im=$mac/InputMethod
stage=$(mktemp -d)
app="$stage/AlifboXInput.app"
mkdir -p "$mac/dist"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" target/ime
cargo build --release --locked -p alifbox-ffi
flags=(-swift-version 5 -target "$(uname -m)-apple-macosx13.0" -import-objc-header packages/ffi/alifbox.h "$mac/Sources/Engine.swift" "$im/Composer.swift" target/release/libalifbox_ffi.a)
swiftc -O "${flags[@]}" "$im/main.swift" -o "$app/Contents/MacOS/AlifboXInput"
swiftc "$im/SourceTool.swift" -o target/ime/source
swift "$mac/Icon.swift" "$app/Contents/Resources/AlifboX.icns"
cp "$im/Info.plist" "$app/Contents/"
cp LICENSE THIRD_PARTY_LICENSES.txt "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - --entitlements "$im/Entitlements.plist" "$app"
codesign --verify --strict "$app"
ditto --norsrc "$app" "$mac/dist/AlifboXInput.app"
ditto -c -k --norsrc --keepParent "$app" "$mac/dist/AlifboXInput-$(uname -m).zip"
if [ "${1:-}" = test ]; then
  swiftc "${flags[@]}" "$im/Tests.swift" -o target/ime/test
  target/ime/test
fi
