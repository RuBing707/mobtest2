#!/usr/bin/env bash
#
# modify.sh — Apply modifications to the decompiled APK resources.
#
# Modifications applied:
#   1. Change app_name string (visible launcher label)
#   2. Add a custom string as modification marker
#
# Usage: bash scripts/modify.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DECOMPILE_DIR="$ROOT_DIR/output/decompiled"

if [ ! -d "$DECOMPILE_DIR" ]; then
  echo "ERROR: Decompiled directory not found. Run 'bash scripts/decompile.sh' first."
  exit 1
fi

echo "==> Looking for app_name in string resources..."

# Find all strings.xml files
STRINGS_FILES=$(find "$DECOMPILE_DIR/res" -name "strings.xml" -type f)

if [ -z "$STRINGS_FILES" ]; then
  echo "WARNING: No strings.xml files found."
fi

MODIFIED_COUNT=0

for f in $STRINGS_FILES; do
  echo "  Checking $f ..."

  # Change "AntennaPod" to "AntennaPod-Modified" in app_name
  if grep -q 'name="app_name"\|name="app_name_short"' "$f" 2>/dev/null; then
    echo "    -> Updating app_name entries..."

    # Use sed to replace the app_name and app_name_short values
    sed -i.bak \
      -e 's/<string name="app_name">[^<]*<\/string>/<string name="app_name">AntennaPod-Modified<\/string>/g' \
      -e 's/<string name="app_name_short">[^<]*<\/string>/<string name="app_name_short">AntennaPod-Modified<\/string>/g' \
      "$f"

    # Add a custom marker string
    if ! grep -q 'name="mod_marker"' "$f" 2>/dev/null; then
      sed -i.bak 's/<\/resources>/    <string name="mod_marker">This APK was modified via APKTool for coursework exercise.<\/string>\n<\/resources>/' "$f"
    fi

    MODIFIED_COUNT=$((MODIFIED_COUNT + 1))
    echo "    Done."
  fi
done

# Clean up backup files
find "$DECOMPILE_DIR/res" -name "*.bak" -delete

echo ""
echo "==> Modification summary:"
echo "  Files modified: $MODIFIED_COUNT"
echo "  Changes: app_name -> AntennaPod-Modified, added mod_marker string"

if [ "$MODIFIED_COUNT" -eq 0 ]; then
  echo "  WARNING: No files were modified. Check decompile output."
  exit 1
fi
