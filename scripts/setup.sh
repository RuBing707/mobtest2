#!/usr/bin/env bash
#
# setup.sh — Download APKTool and verify the environment.
#
# Usage: bash scripts/setup.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APKTOOL_JAR="$ROOT_DIR/apktool.jar"
APKTOOL_VERSION="2.11.0"
APKTOOL_URL="https://github.com/iBotPeaches/Apktool/releases/download/v${APKTOOL_VERSION}/apktool_${APKTOOL_VERSION}.jar"

echo "==> Checking Java..."
if ! command -v java &>/dev/null; then
  echo "ERROR: Java is required. Install JDK 11+ and re-run."
  exit 1
fi
java -version 2>&1 | head -1

echo "==> Checking Android SDK tools..."
if command -v zipalign &>/dev/null; then
  echo "zipalign: found"
else
  echo "WARNING: zipalign not found on PATH — APK alignment will be skipped."
fi

if command -v apksigner &>/dev/null; then
  echo "apksigner: found"
else
  echo "WARNING: apksigner not found on PATH — will sign with jarsigner instead."
fi

echo "==> Checking APKTool..."
if [ -f "$APKTOOL_JAR" ]; then
  echo "APKTool $APKTOOL_VERSION already downloaded."
else
  echo "Downloading APKTool $APKTOOL_VERSION..."
  curl -L -o "$APKTOOL_JAR" "$APKTOOL_URL"
  echo "APKTool downloaded to $APKTOOL_JAR"
fi

echo "==> Verifying APKTool..."
java -jar "$APKTOOL_JAR" --version 2>&1

echo ""
echo "Setup complete. Environment ready."
