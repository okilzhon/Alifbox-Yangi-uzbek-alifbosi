#!/bin/sh
# Run only inside the test image, with a native Linux Rust archive.
set -eu
cd /src
for adapter in ibus fcitx5; do
    if [ "$adapter" = ibus ]; then other=FCITX5; else other=IBUS; fi
    dir="/tmp/$adapter"
    cmake -S . -B "$dir" -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release \
        -DALIFBOX_RUST=/libalifbox_linux.a -DWITH_$other=OFF
    cmake --build "$dir" --parallel
    ctest --test-dir "$dir" --output-on-failure
    (cd "$dir" && cpack -G DEB)
    dpkg -i "$dir"/*.deb
done
sh tests/session.sh
dpkg -r ibus-alifbox fcitx5-alifbox
