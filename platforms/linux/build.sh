#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
case "${1:-both}" in
  ibus) opts="-DWITH_IBUS=ON -DWITH_FCITX5=OFF";;
  fcitx5) opts="-DWITH_IBUS=OFF -DWITH_FCITX5=ON";;
  both) opts="-DWITH_IBUS=ON -DWITH_FCITX5=ON";;
  *) echo 'Usage: build.sh [ibus|fcitx5|both]' >&2; exit 2;;
esac
cargo build --locked --release -p alifbox-linux
build="target/linux-${1:-both}"
cmake -S platforms/linux -B "$build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr $opts
cmake --build "$build" --parallel
ctest --test-dir "$build" --output-on-failure
