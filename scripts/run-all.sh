#!/usr/bin/env bash
#
# run-all.sh — Execute the full APKTool pipeline: setup → decompile → modify → repackage → verify
#
# Usage: bash scripts/run-all.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$ROOT_DIR/scripts"

echo "================================================"
echo "  APKTool Pipeline — AntennaPod Modification"
echo "================================================"
echo ""

STEP=1
TOTAL=5

run_step() {
  local name="$1"
  local script="$2"
  echo ">>>> Step $STEP/$TOTAL: $name"
  echo ""
  bash "$script"
  echo ""
  STEP=$((STEP + 1))
}

# Step 1: Setup
run_step "Environment Setup" "$SCRIPTS_DIR/setup.sh"

# Step 2: Decompile
run_step "APK Decompilation" "$SCRIPTS_DIR/decompile.sh"

# Step 3: Modify
run_step "Resource Modification" "$SCRIPTS_DIR/modify.sh"

# Step 4: Repackage & Sign
run_step "Repackage & Sign" "$SCRIPTS_DIR/repackage.sh"

# Step 5: Verify
run_step "Verification" "$SCRIPTS_DIR/verify.sh"

echo "================================================"
echo "  Pipeline complete!"
echo "  Modified APK: $ROOT_DIR/output/repackaged/antennapod-modified.apk"
echo "================================================"
