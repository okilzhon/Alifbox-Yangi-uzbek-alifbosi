#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
if [ -x target/cargo/bin/cargo ]; then
  export CARGO_HOME="$PWD/target/cargo" RUSTUP_HOME="$PWD/target/rustup"
  export PATH="$CARGO_HOME/bin:$PATH" RUSTUP_TOOLCHAIN=stable
fi
export PATH="${LLVM_MINGW:-$PWD/target/mingw}/bin:$PATH"
win=platforms/windows
for cpu in x86_64 aarch64; do
  arch=x64
  if [ "$cpu" = aarch64 ]; then arch=ARM64; fi
  out="$win/dist/$arch"
  mkdir -p "$out"
  triple="$cpu-pc-windows-gnullvm"
  cargo build --profile windows-tip --locked --target "$triple" -p alifbox-windows
  "$cpu-w64-mingw32-windres" -I "$win/src" "$win/src/AlifboX.rc" "target/resource-$arch.o"
  "$cpu-w64-mingw32-clang++" -std=c++17 -O2 -Werror -Wall -Wextra -D_WIN32_WINNT=0x0A00 \
    -shared -static -s -Wl,--gc-sections,--dynamicbase,--nxcompat,--high-entropy-va \
    "$win/src/service.cpp" "$win/AlifboX.def" "target/resource-$arch.o" "target/$triple/windows-tip/libalifbox_windows.a" \
    -lole32 -loleaut32 -luuid -ladvapi32 -luser32 -lkernel32 -lntdll -luserenv -lws2_32 -ldbghelp -lsynchronization \
    -o "$out/AlifboX.dll"
  "$cpu-w64-mingw32-clang++" -std=c++17 -O2 -Werror -Wall -Wextra -D_WIN32_WINNT=0x0A00 -static -s \
    "$win/src/check.cpp" -lole32 -luuid -luser32 -o "$out/Check.exe"
  llvm-readobj --file-headers --coff-exports --coff-imports "$out/AlifboX.dll" > "target/pe-$arch.txt"
  grep -E 'Machine:|Name: ' "target/pe-$arch.txt"
done
python3 "$win/package.py"
