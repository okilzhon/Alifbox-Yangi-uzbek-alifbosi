#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
app="platforms/macos/dist/AlifboXInput.app"
dest="$HOME/Library/Input Methods/AlifboXInput.app"
if [[ -e "$dest" ]]; then
    echo "AlifboXInput allaqachon o‘rnatilgan. Mavjud nusxa saqlandi."
    exit 1
fi
test -x target/ime/source
codesign --verify "$app"
mkdir -p "$HOME/Library/Input Methods"
ditto --norsrc "$app" "$dest"
codesign --verify --strict "$dest"
target/ime/source register "$dest"
target/ime/source enable
target/ime/source
