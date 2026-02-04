#!/bin/sh
set -euo pipefail

ROOT_DIR="${PLUGIN_REPO_ROOT:-/harness}"
ENVIRONMENT="${PLUGIN_ENVIRONMENT:-sandbox}"
OUT_DIR="/harness/plugin-output"

WORKSPACE_ROOT="$ROOT_DIR/accounts/$ENVIRONMENT/controller-workspaces"

mkdir -p "$OUT_DIR"

echo "🔍 Scanning workspace definitions in:"
echo "   $WORKSPACE_ROOT"
echo

if [ ! -d "$WORKSPACE_ROOT" ]; then
  echo "❌ Workspace directory not found: $WORKSPACE_ROOT"
  exit 1
fi

WORKSPACES_JSON="$OUT_DIR/workspaces.json"

echo "[" > "$WORKSPACES_JSON"

FIRST=true

find "$WORKSPACE_ROOT" -type f -name "*_workspace.tf" | while read -r FILE; do
  BASENAME=$(basename "$FILE" "_workspace.tf")
  WORKSPACE_NAME="${ENVIRONMENT}-${BASENAME}"
  REL_PATH=$(echo "$FILE" | sed "s|^$ROOT_DIR/||")

  echo "✔ Found workspace: $WORKSPACE_NAME"
  echo "  TF file: $REL_PATH"
  echo

  if [ "$FIRST" = true ]; then
    FIRST=false
  else
    echo "," >> "$WORKSPACES_JSON"
  fi

  cat <<EOF >> "$WORKSPACES_JSON"
  {
    "name": "$WORKSPACE_NAME",
    "tf_path": "$REL_PATH"
  }
EOF
done

echo "]" >> "$WORKSPACES_JSON"

echo "📦 Workspace discovery complete"
echo "📄 Output written to: $WORKSPACES_JSON"
