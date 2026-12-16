#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
if [ -x target/cargo/bin/cargo ]; then
  export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup" RUSTUP_TOOLCHAIN=stable
  export PATH="$CARGO_HOME/bin:$PATH"
fi
mkdir -p target/ios
export CLANG_MODULE_CACHE_PATH="$PWD/target/ios/cache"
cargo build --locked --release -p alifbox-ffi
swiftc -swift-version 5 -import-objc-header packages/ffi/alifbox.h platforms/macos/Sources/Engine.swift \
  platforms/macos/InputMethod/Composer.swift platforms/ios/Keyboard/TypingSession.swift platforms/ios/Checks/ComposerCheck.swift \
  target/release/libalifbox_ffi.a -o target/ios/check
target/ios/check
test "$(plutil -extract NSExtension.NSExtensionAttributes.RequestsOpenAccess raw platforms/ios/Keyboard/Info.plist)" = false
# The keyboard has no network code to begin with.
! grep -rnE "URLSession|NWConnection|import Network|CFNetwork|WKWebView" platforms/ios/Keyboard platforms/ios/App
