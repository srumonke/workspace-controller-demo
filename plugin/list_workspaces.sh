#!/bin/sh
set -e

ROOT_DIR=${PLUGIN_REPO_ROOT:-/harness}
ENVIRONMENT=${PLUGIN_ENVIRONMENT:-sandbox}
OUT_DIR="/harness/plugin-output"

mkdir -p "$OUT_DIR"

WORKSPACE_DIR="$ROOT_DIR/accounts/$ENVIRONMENT/controller-workspaces"

echo "Scanning: $WORKSPACE_DIR"

grep -R 'name *= *"' "$WORKSPACE_DIR" \
  | sed 's/.*name *= *"\(.*\)".*/\1/' \
  > "$OUT_DIR/workspaces.txt"

echo "[" > "$OUT_DIR/workspaces.json"
awk '{print "  \"" $0 "\","}' "$OUT_DIR/workspaces.txt" | sed '$ s/,$//' >> "$OUT_DIR/workspaces.json"
echo "]" >> "$OUT_DIR/workspaces.json"

echo "Detected workspaces:"
cat "$OUT_DIR/workspaces.txt"
