#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
if [ -x target/cargo/bin/cargo ]; then
  export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup"
  export PATH="$CARGO_HOME/bin:$PATH" RUSTUP_TOOLCHAIN=stable
fi
export MACOSX_DEPLOYMENT_TARGET=13.0 CLANG_MODULE_CACHE_PATH="$PWD/target/swift-cache"
mac=platforms/macos
work=target/macos
app="$mac/dist/AlifboX.app"
mkdir -p "$work" "$app/Contents/MacOS" "$app/Contents/Resources"
cargo build --release --locked -p alifbox-ffi
flags=(-swift-version 5 -target "$(uname -m)-apple-macosx13.0" -import-objc-header packages/ffi/alifbox.h "$mac"/Sources/*.swift target/release/libalifbox_ffi.a)
swiftc -O "${flags[@]}" -o "$app/Contents/MacOS/AlifboX"
swift "$mac/Icon.swift" "$app/Contents/Resources/AlifboX.icns"
cp "$mac/Info.plist" "$app/Contents/"
cp LICENSE THIRD_PARTY_LICENSES.txt "$app/Contents/Resources/"
# Finder may attach display metadata to newly built bundles in synced folders.
if xattr -p com.apple.FinderInfo "$app" >/dev/null 2>&1; then xattr -d com.apple.FinderInfo "$app"; fi
codesign --force --sign - --entitlements "$mac/Sandbox.plist" "$app"
codesign --verify "$app"
archive="$mac/dist/AlifboX-$(uname -m).zip"
ditto -c -k --norsrc --keepParent "$app" "$archive"
check=$(mktemp -d)
ditto -x -k "$archive" "$check"
codesign --verify --deep --strict "$check/AlifboX.app"
echo "Checked $archive"
if [ "${1:-}" = test ]; then
  node tests/fixtures.cjs > "$work/fixtures.jsonl"
  swiftc -D TEST_EDITOR "${flags[@]}" "$mac/Tests.swift" -o "$work/test-editor"
  "$work/test-editor" "$work/fixtures.jsonl" "$work/window.png"
fi
