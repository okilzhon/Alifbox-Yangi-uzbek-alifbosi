#!/bin/sh
set -eu
. ./env.sh
if [ "$(uname)" = Darwin ]; then
    mkdir -p "$root/target/browser-tmp"
    export TMPDIR="$root/target/browser-tmp"
fi
exec node test.mjs "$@"
