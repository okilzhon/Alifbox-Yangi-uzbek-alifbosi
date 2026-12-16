#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if ! command -v cargo >/dev/null && [ -x target/cargo/bin/cargo ]; then
    export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup"
    export PATH="$CARGO_HOME/bin:$PATH" RUSTUP_TOOLCHAIN=stable
    rustc -V | grep -F "rustc $(cut -d '"' -f2 rust-toolchain.toml | sed -n '2p') "
fi
npm --prefix tests test
cargo fmt --all --check
cargo clippy --locked --all-targets -- -D warnings
ALIFBOX_STRICT=1 cargo test --locked -- --nocapture
cargo build --locked --release --target wasm32-unknown-unknown -p alifbox-core
cargo tree --locked -e normal
