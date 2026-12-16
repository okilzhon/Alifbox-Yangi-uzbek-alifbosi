#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
bt="$ANDROID_HOME/build-tools/${BUILD_TOOLS:-35.0.0}"
jar="$ANDROID_HOME/platforms/android-35/android.jar"
out="$PWD/target/android"
dir=$(mktemp -d "$out/probe.XXXXXX")
trap 'rm -rf "$dir"' EXIT
mkdir -p "$dir/classes"
"$bt/aapt2" link -I "$jar" --manifest platforms/android/tests/AndroidManifest.xml -o "$dir/client.apk"
javac --release 8 -cp "$jar" -d "$dir/classes" platforms/android/tests/Probe.java
"$bt/d8" --lib "$jar" --min-api 24 --output "$dir" "$dir"/classes/uz/alifbox/probe/*.class
(cd "$dir"; zip -q client.apk classes.dex)
"$bt/apksigner" sign --ks "$out/debug.p12" --ks-pass pass:android --out "$out/probe.apk" "$dir/client.apk"
