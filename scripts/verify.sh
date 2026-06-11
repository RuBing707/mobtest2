#!/usr/bin/env bash
#
# verify.sh — Verify the repackaged APK: signature, contents, and modifications.
#
# Usage: bash scripts/verify.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APKTOOL_JAR="$ROOT_DIR/apktool.jar"
ORIGINAL_APK="$ROOT_DIR/apk/antennapod-original.apk"
MODIFIED_APK="$ROOT_DIR/output/repackaged/antennapod-modified.apk"
VERIFY_DIR="$HOME/.apktool_verify_$$"

cleanup_verify() {
  rm -rf "$VERIFY_DIR"
}
trap cleanup_verify EXIT

if [ ! -f "$MODIFIED_APK" ]; then
  echo "ERROR: Modified APK not found. Run 'bash scripts/repackage.sh' first."
  exit 1
fi

PASS=0
FAIL=0

check() {
  local desc="$1"
  local result="$2"
  if [ "$result" = "0" ]; then
    echo "  [PASS] $desc"
    PASS=$((PASS + 1))
  else
    echo "  [FAIL] $desc"
    FAIL=$((FAIL + 1))
  fi
}

echo "============================================"
echo "  APK Modification Verification Report"
echo "============================================"
echo ""

# --- 1. File existence & basic integrity ---
echo "--- 1. Basic checks ---"

if [ -f "$MODIFIED_APK" ]; then
  check "Modified APK exists" 0
  APK_SIZE=$(stat -c%s "$MODIFIED_APK" 2>/dev/null || echo 0)
  echo "      Size: $APK_SIZE bytes"
else
  check "Modified APK exists" 1
fi

if [ -f "$ORIGINAL_APK" ]; then
  check "Original APK exists" 0
  ORIG_SIZE=$(stat -c%s "$ORIGINAL_APK" 2>/dev/null || echo 0)
  echo "      Size: $ORIG_SIZE bytes"
else
  check "Original APK exists" 1
fi

# --- 2. APK signature verification ---
echo ""
echo "--- 2. Signature verification ---"

if command -v apksigner &>/dev/null; then
  if apksigner verify "$MODIFIED_APK" 2>&1; then
    check "APK signature is valid (apksigner)" 0
  else
    check "APK signature is valid (apksigner)" 1
  fi
elif command -v jarsigner &>/dev/null; then
  if jarsigner -verify "$MODIFIED_APK" 2>&1; then
    check "APK signature is valid (jarsigner)" 0
  else
    check "APK signature is valid (jarsigner)" 1
  fi
else
  echo "  [SKIP] No signature verification tool available."
fi

# --- 3. Verify modification: decompile modified APK and check strings ---
echo ""
echo "--- 3. Content modification check ---"

rm -rf "$VERIFY_DIR"
echo "  Decompiling modified APK for inspection..."
java -jar "$APKTOOL_JAR" d "$MODIFIED_APK" -o "$VERIFY_DIR" -f 2>&1 | tail -1

# Check for modified app_name
echo "  Checking for modified app_name..."
FOUND_MOD=$(grep -r "AntennaPod-Modified" "$VERIFY_DIR/res/" 2>/dev/null || echo "")
if [ -n "$FOUND_MOD" ]; then
  check "app_name changed to 'AntennaPod-Modified'" 0
  echo "      Found: $(echo "$FOUND_MOD" | head -1 | sed 's/^[[:space:]]*//')"
else
  check "app_name changed to 'AntennaPod-Modified'" 1
fi

# Check for mod_marker
echo "  Checking for mod_marker string..."
FOUND_MARKER=$(grep -r "mod_marker" "$VERIFY_DIR/res/" 2>/dev/null || echo "")
if [ -n "$FOUND_MARKER" ]; then
  check "mod_marker string present" 0
else
  check "mod_marker string present" 1
fi

# --- 4. Compare original vs modified ---
echo ""
echo "--- 4. Comparison: Original vs Modified ---"
echo "  Original APK size : $ORIG_SIZE bytes"
echo "  Modified APK size : $APK_SIZE bytes"

# Check AndroidManifest exists in both
if unzip -l "$MODIFIED_APK" 2>/dev/null | grep -qi "AndroidManifest"; then
  check "AndroidManifest.xml present in modified APK" 0
else
  check "AndroidManifest.xml present in modified APK" 1
fi

# --- 5. Summary ---
echo ""
echo "============================================"
echo "  Verification Summary: $PASS passed, $FAIL failed"
echo "============================================"

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
