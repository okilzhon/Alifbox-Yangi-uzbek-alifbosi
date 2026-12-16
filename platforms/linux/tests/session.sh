#!/bin/sh
# Only for disposable CI containers. Do not touch a desktop session.
set -eu
export HOME="$(mktemp -d)"
export XDG_RUNTIME_DIR="$HOME/run" XDG_CONFIG_HOME="$HOME/config" XDG_CACHE_HOME="$HOME/cache" XDG_DATA_HOME="$HOME/data"
mkdir -m 700 "$XDG_RUNTIME_DIR"
mkdir -p "$XDG_CONFIG_HOME/fcitx5"
cat > "$XDG_CONFIG_HOME/fcitx5/profile" <<'PROFILE'
[Groups/0]
Name=Default
Default Layout=us
DefaultIM=alifbox

[Groups/0/Items/0]
Name=keyboard-us

[Groups/0/Items/1]
Name=alifbox

[GroupOrder]
0=Default
PROFILE
cd "$(dirname "$0")"
xvfb-run -a dbus-run-session -- sh -ec '
  ibus-daemon --cache=none --panel=disable --config=disable --emoji-extension=disable &
  pid=$!
  trap "kill $pid || :; wait $pid || :" EXIT
  python3 smoke.py ibus
'
xvfb-run -a dbus-run-session -- sh -ec '
  fcitx5 --disable=classicui,notificationitem &
  pid=$!
  trap "kill $pid || :; wait $pid || :" EXIT
  python3 smoke.py fcitx
'
