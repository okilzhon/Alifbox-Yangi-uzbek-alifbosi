# Sourced from packages/sdk. Prefer the project-local tools when installed.
root=$(cd ../.. && pwd)
if [ -x "$root/target/cargo/bin/cargo" ]; then
    export CARGO_HOME="$root/target/cargo" RUSTUP_HOME="$root/target/rustup"
    export PATH="$CARGO_HOME/bin:$PATH" RUSTUP_TOOLCHAIN=stable
    version=$(awk -F'"' '/^channel =/{print $2}' "$root/rust-toolchain.toml")
    rustc -V | grep -F "rustc $version "
fi
if [ -d "$root/target/browsers" ] && [ -z "${PLAYWRIGHT_BROWSERS_PATH:-}" ]; then
    export PLAYWRIGHT_BROWSERS_PATH="$root/target/browsers"
fi
