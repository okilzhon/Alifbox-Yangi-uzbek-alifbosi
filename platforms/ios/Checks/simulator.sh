#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
: "${SIMULATOR_UDID:?Set SIMULATOR_UDID to a booted test simulator}"
if [ -x target/cargo/bin/cargo ]; then
  export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup" RUSTUP_TOOLCHAIN=stable
  export PATH="$CARGO_HOME/bin:$PATH"
fi
case $(uname -m) in
  arm64) triple=aarch64-apple-ios-sim ;;
  x86_64) triple=x86_64-apple-ios ;;
esac
export IPHONEOS_DEPLOYMENT_TARGET=16.0
mkdir -p target/ios
cargo build --locked --release --target "$triple" -p alifbox-ffi
xcrun --sdk iphonesimulator swiftc -swift-version 5 -target "$(uname -m)-apple-ios16.0-simulator" \
  -sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" -import-objc-header packages/ffi/alifbox.h \
  platforms/macos/Sources/Engine.swift platforms/macos/InputMethod/Composer.swift \
  platforms/ios/Keyboard/TypingSession.swift platforms/ios/Checks/ComposerCheck.swift \
  "target/$triple/release/libalifbox_ffi.a" -o target/ios/simulator-check
xcrun simctl spawn "$SIMULATOR_UDID" "$PWD/target/ios/simulator-check"
