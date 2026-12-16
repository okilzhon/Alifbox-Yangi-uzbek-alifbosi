#!/bin/bash
set -euo pipefail
cd "$SRCROOT/../.."
if [ -x target/cargo/bin/cargo ]; then
  export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup" RUSTUP_TOOLCHAIN=stable
  export PATH="$CARGO_HOME/bin:$PATH"
else
  export PATH="$HOME/.cargo/bin:$PATH"
fi
unset SDKROOT
export CARGO_TARGET_DIR="$PWD/target"
libs=()
for cpu in $ARCHS; do
  case "$PLATFORM_NAME-$cpu" in
    iphoneos-arm64) triple=aarch64-apple-ios ;;
    iphonesimulator-arm64) triple=aarch64-apple-ios-sim ;;
    iphonesimulator-x86_64) triple=x86_64-apple-ios ;;
    *) echo "Unsupported SDK or CPU: $PLATFORM_NAME-$cpu"; exit 1 ;;
  esac
  cargo build --locked --release --target "$triple" -p alifbox-ffi
  libs+=("$CARGO_TARGET_DIR/$triple/release/libalifbox_ffi.a")
done
xcrun lipo -create "${libs[@]}" -output "$BUILT_PRODUCTS_DIR/libalifbox_ffi.a"
