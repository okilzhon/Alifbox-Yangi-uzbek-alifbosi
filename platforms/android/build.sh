#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
a=platforms/android
out="$PWD/target/android"
sdk="${ANDROID_HOME:?Set ANDROID_HOME}"
bt="$sdk/build-tools/${BUILD_TOOLS:-35.0.0}"
jar="$sdk/platforms/android-35/android.jar"
case $(uname) in Darwin) host=darwin-x86_64;; Linux) host=linux-x86_64;; *) exit 1;; esac
tools="${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/$host/bin"
mkdir -p "$out" "$a/dist"
work=$(mktemp -d "$out/work.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/classes" "$work/dex" "$work/assets"
cp LICENSE THIRD_PARTY_LICENSES.txt "$work/assets/"
for pair in arm64-v8a:aarch64-linux-android armeabi-v7a:armv7-linux-androideabi x86_64:x86_64-linux-android x86:i686-linux-android; do
  abi=${pair%:*}
  target=${pair#*:}
  mkdir -p "$work/lib/$abi"
  cargo build --locked --release --target "$target" -p alifbox-android
  "$tools/${target/armv7-/armv7a-}24-clang" -Wall -Werror -shared -fPIC -O2 -s \
    -Wl,-z,defs,-z,max-page-size=16384,--gc-sections,--exclude-libs,ALL,-soname,libalifbox.so \
    "$a/src/bridge.c" "target/$target/release/libalifbox_android.a" -ldl -lm -llog -o "$work/lib/$abi/libalifbox.so"
done
"$bt/aapt2" compile --dir "$a/res" -o "$work/res.zip"
"$bt/aapt2" link -I "$jar" --manifest "$a/AndroidManifest.xml" --java "$work/gen" -A "$work/assets" -o "$work/unsigned.apk" "$work/res.zip"
javac -encoding UTF-8 --release 8 -classpath "$jar" -d "$work/classes" "$a"/java/uz/alifbox/ime/*.java "$work/gen/uz/alifbox/ime/R.java"
"$bt/d8" --min-api 24 --lib "$jar" --output "$work/dex" "$work"/classes/uz/alifbox/ime/*.class
(cd "$work"; zip -q unsigned.apk lib/*/*.so; zip -qj unsigned.apk dex/classes.dex)
"$bt/zipalign" -P 16 4 "$work/unsigned.apk" "$work/aligned.apk"
if [ -n "${ANDROID_RELEASE_KEYSTORE:-}" ]; then
  # Release key: apksigner asks for the password at the prompt; it is never stored or passed as an argument.
  apk="$a/dist/AlifboX-Android.apk"
  "$bt/apksigner" sign --ks "$ANDROID_RELEASE_KEYSTORE" --out "$apk" "$work/aligned.apk"
else
  if [ ! -f "$out/debug.p12" ]; then
    keytool -genkeypair -storetype PKCS12 -keystore "$out/debug.p12" -storepass android -alias debug \
      -keyalg RSA -keysize 2048 -validity 3650 -dname "CN=AlifboX Local Debug"
  fi
  apk="$a/dist/AlifboX-Android-debug.apk"
  "$bt/apksigner" sign --ks "$out/debug.p12" --ks-pass pass:android --out "$apk" "$work/aligned.apk"
fi
"$bt/apksigner" verify --verbose "$apk"
"$bt/aapt2" dump permissions "$apk" > "$out/permissions.txt"
if grep -q 'android.permission.INTERNET' "$out/permissions.txt"; then echo 'APK must not request INTERNET' >&2; exit 1; fi
echo "$apk"
