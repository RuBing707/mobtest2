#!/usr/bin/env bash
#
# decompile.sh — Decompile the target APK with APKTool.
#
# Usage: bash scripts/decompile.sh [path/to/app.apk]

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APKTOOL_JAR="$ROOT_DIR/apktool.jar"
APK_INPUT="${1:-$ROOT_DIR/apk/antennapod-original.apk}"
DECOMPILE_DIR="$ROOT_DIR/output/decompiled"

if [ ! -f "$APK_INPUT" ]; then
  echo "ERROR: APK not found at $APK_INPUT"
  exit 1
fi

if [ ! -f "$APKTOOL_JAR" ]; then
  echo "ERROR: apktool.jar not found. Run 'bash scripts/setup.sh' first."
  exit 1
fi

echo "==> Cleaning previous decompile output..."
rm -rf "$DECOMPILE_DIR"

echo "==> Decompiling $APK_INPUT ..."
java -jar "$APKTOOL_JAR" d "$APK_INPUT" -o "$DECOMPILE_DIR" -f

echo ""
echo "Decompile complete. Output: $DECOMPILE_DIR"
echo ""

# Show key structure
echo "==> Decompiled structure overview:"
echo "  AndroidManifest.xml — decoded manifest"
echo "  res/                — resource files (values, layouts, drawables)"
echo "  smali/              — disassembled dex bytecode (smali)"
echo "  original/           — original AndroidManifest + META-INF"
