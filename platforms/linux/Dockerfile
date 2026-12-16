FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends file build-essential cmake pkg-config libibus-1.0-dev libfcitx5core-dev fcitx5 ibus dbus-x11 xvfb xauth python3-gi gir1.2-ibus-1.0 && rm -rf /var/lib/apt/lists/*
