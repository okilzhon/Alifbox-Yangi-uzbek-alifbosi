#!/bin/sh
set -eu
cd "$(dirname "$0")"
. ./env.sh
cd "$root"
wasm-bindgen -V | grep -Fx 'wasm-bindgen 0.2.105'
cargo build --locked --profile wasm -p alifbox-wasm --target wasm32-unknown-unknown
target_dir=${CARGO_TARGET_DIR:-target}
wasm-bindgen --target no-modules --out-name engine --out-dir "$target_dir/glue" \
    "$target_dir/wasm32-unknown-unknown/wasm/alifbox_wasm.wasm"
mkdir -p packages/sdk/dist
# Scope the generated binding per converter, without eval or modifying its internals.
{
    echo 'export function binding() {'
    cat "$target_dir/glue/engine.js"
    echo 'return wasm_bindgen; }'
} > packages/sdk/dist/binding.js
cp "$target_dir/glue/engine_bg.wasm" packages/sdk/dist/
cd packages/sdk
node_modules/.bin/tsc -p tsconfig.json
