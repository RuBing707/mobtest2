#!/usr/bin/env bash
#
# repackage.sh — Rebuild the APK from modified sources, then sign and align it.
#
# Works around APKTool/aapt2 path encoding issues with non-ASCII characters
# by using a temporary working directory under $HOME.
#
# Usage: bash scripts/repackage.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APKTOOL_JAR="$ROOT_DIR/apktool.jar"
DECOMPILE_DIR="$ROOT_DIR/output/decompiled"
OUTPUT_DIR="$ROOT_DIR/output/repackaged"
UNSIGNED_APK="$OUTPUT_DIR/antennapod-unsigned.apk"
ALIGNED_APK="$OUTPUT_DIR/antennapod-aligned.apk"
SIGNED_APK="$OUTPUT_DIR/antennapod-modified.apk"
KEYSTORE="$OUTPUT_DIR/debug.keystore"
KEYSTORE_PASS="android"
KEY_ALIAS="androiddebugkey"
KEY_PASS="android"

# Use a temp working directory without non-ASCII characters to avoid
# aapt2 encoding issues on Windows.
TEMP_WORK="$HOME/.apktool_work_$$"

cleanup() {
  rm -rf "$TEMP_WORK"
}
trap cleanup EXIT

if [ ! -d "$DECOMPILE_DIR" ]; then
  echo "ERROR: Decompiled directory not found. Run 'bash scripts/decompile.sh' and 'bash scripts/modify.sh' first."
  exit 1
fi

if [ ! -f "$APKTOOL_JAR" ]; then
  echo "ERROR: apktool.jar not found. Run 'bash scripts/setup.sh' first."
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

echo "==> Copying decompiled sources to safe temp directory..."
rm -rf "$TEMP_WORK"
cp -r "$DECOMPILE_DIR" "$TEMP_WORK"
echo "  Temp work dir: $TEMP_WORK"

echo "==> Building APK from modified sources..."
java -jar "$APKTOOL_JAR" b "$TEMP_WORK" -o "$UNSIGNED_APK"

echo ""
echo "==> Generating debug keystore (if needed)..."
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkey -v \
    -keystore "$KEYSTORE" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass "$KEYSTORE_PASS" \
    -keypass "$KEY_PASS" \
    -dname "CN=Android Debug, O=MobileTesting, C=CN"
  echo "Keystore created."
else
  echo "Keystore already exists."
fi

echo ""
echo "==> Aligning APK..."
if command -v zipalign &>/dev/null; then
  zipalign -v -p 4 "$UNSIGNED_APK" "$ALIGNED_APK"
  APK_TO_SIGN="$ALIGNED_APK"
  echo "Aligned with zipalign."
else
  echo "WARNING: zipalign not found, signing unaligned APK."
  APK_TO_SIGN="$UNSIGNED_APK"
fi

echo ""
echo "==> Signing APK..."
if command -v apksigner &>/dev/null; then
  apksigner sign \
    --ks "$KEYSTORE" \
    --ks-key-alias "$KEY_ALIAS" \
    --ks-pass "pass:$KEYSTORE_PASS" \
    --key-pass "pass:$KEY_PASS" \
    --out "$SIGNED_APK" \
    "$APK_TO_SIGN"
  echo "Signed with apksigner."
else
  jarsigner -verbose \
    -keystore "$KEYSTORE" \
    -storepass "$KEYSTORE_PASS" \
    -keypass "$KEY_PASS" \
    "$APK_TO_SIGN" "$KEY_ALIAS"
  cp "$APK_TO_SIGN" "$SIGNED_APK"
  echo "Signed with jarsigner."
fi

echo ""
echo "==> Repackage complete."
echo "  Final APK: $SIGNED_APK"

echo ""
echo "  File sizes:"
ls -lh "$UNSIGNED_APK" "$SIGNED_APK" 2>/dev/null
