#!/bin/bash
# Build Amar Hisab with plain Android SDK command-line tools (no Gradle).
#
# Requirements: JDK 17, Android SDK with build-tools 34 and platform android-34.
#   export ANDROID_HOME="$HOME/Android/Sdk"   # adjust to your SDK location
#
# Signing (optional): no key is included in this repo. To sign, create your
# own keystore and run:
#   KEYSTORE=my-release.keystore KEY_ALIAS=amarhisab ./build.sh
# apksigner will prompt for the passwords. Without KEYSTORE, an unsigned
# APK is produced.
set -euo pipefail

PROJ="$(cd "$(dirname "$0")" && pwd)"
: "${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK location}"
BT="$ANDROID_HOME/build-tools/34.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-34/android.jar"
WORK="$PROJ/build"
OUT="$WORK/amar-hisab.apk"

rm -rf "$WORK"
mkdir -p "$WORK/classes" "$WORK/dex"

# 1. Compile resources
"$BT/aapt2" compile --dir "$PROJ/app/src/main/res" -o "$WORK/compiled-res.zip"

# 2. Link resources + manifest + assets into an unsigned APK
"$BT/aapt2" link \
  -o "$WORK/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$PROJ/app/src/main/AndroidManifest.xml" \
  -A "$PROJ/app/src/main/assets" \
  --min-sdk-version 24 --target-sdk-version 34 \
  "$WORK/compiled-res.zip"

# 3. Compile Java
javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d "$WORK/classes" \
  "$PROJ/app/src/main/java/com/mohammad/amarhisab/MainActivity.java"

# 4. Dex
"$BT/d8" --lib "$ANDROID_JAR" --min-api 24 --output "$WORK/dex" \
  "$WORK/classes/com/mohammad/amarhisab/MainActivity.class" \
  "$WORK/classes/com/mohammad/amarhisab/MainActivity\$Bridge.class"

# 5. Add classes.dex to the APK
(cd "$WORK/dex" && zip -q "$WORK/unsigned.apk" classes.dex)

# 6. Zipalign
"$BT/zipalign" -f -p 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"

# 7. Sign if a keystore was provided, otherwise ship the unsigned APK
if [ -n "${KEYSTORE:-}" ]; then
  "$BT/apksigner" sign \
    --ks "$KEYSTORE" --ks-key-alias "${KEY_ALIAS:-amarhisab}" \
    --out "$OUT" "$WORK/aligned.apk"
  echo "BUILT (signed): $OUT"
else
  cp "$WORK/aligned.apk" "$OUT"
  echo "BUILT (unsigned — set KEYSTORE to sign): $OUT"
fi
ls -lh "$OUT"
