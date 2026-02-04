#!/bin/sh
set -e

# -----------------------------
# Environment & output
# -----------------------------
ROOT_DIR=${PLUGIN_REPO_ROOT:-/harness}
ENVIRONMENT=${PLUGIN_ENVIRONMENT:-sandbox}
OUT_DIR="/harness/plugin-output"

ACCOUNT_ID=${HARNESS_ACCOUNT_ID}
ORG_ID=${HARNESS_ORG_ID:-default}
PROJECT_ID=${HARNESS_PROJECT_ID:-default_project}
API_KEY=${HARNESS_API_KEY}

mkdir -p "$OUT_DIR"

WORKSPACE_DIR="$ROOT_DIR/accounts/$ENVIRONMENT/controller-workspaces"

echo "🔍 Scanning TF workspace definitions:"
echo "   $WORKSPACE_DIR"
echo

# -----------------------------
# 1. Desired workspaces (from TF)
# -----------------------------
grep -R 'name *= *"' "$WORKSPACE_DIR" \
  | sed 's/.*name *= *"\(.*\)".*/\1/' \
  | sort -u \
  > "$OUT_DIR/desired_workspaces.txt"

echo "📄 Desired workspaces:"
cat "$OUT_DIR/desired_workspaces.txt"
echo

# -----------------------------
# 2. Existing IaCM workspaces (API)
# -----------------------------
echo "🌐 Fetching existing IaCM workspaces from Harness..."

# Make sure curl + jq are available in your Dockerfile
curl -s \
  -H "x-api-key: $API_KEY" \
  "https://app.harness.io/v1/iacm/workspaces?accountIdentifier=$ACCOUNT_ID&orgIdentifier=$ORG_ID&projectIdentifier=$PROJECT_ID" \
  | jq -r '.data.content[].identifier' \
  | sort -u \
  > "$OUT_DIR/existing_workspaces.txt"

echo "📦 Existing IaCM workspaces:"
cat "$OUT_DIR/existing_workspaces.txt"
echo

# -----------------------------
# 3. Compare
# -----------------------------
echo "➖ Comparing desired vs existing..."
echo

echo "✅ Already present:"
comm -12 "$OUT_DIR/desired_workspaces.txt" "$OUT_DIR/existing_workspaces.txt" || true
echo

echo "➕ Missing (should be created):"
comm -23 "$OUT_DIR/desired_workspaces.txt" "$OUT_DIR/existing_workspaces.txt" || true
echo

# -----------------------------
# 4. JSON summary (future-proof)
# -----------------------------
# Convert plain text to JSON arrays for jq
DESIRED_JSON=$(jq -R -s -c 'split("\n")[:-1]' "$OUT_DIR/desired_workspaces.txt")
EXISTING_JSON=$(jq -R -s -c 'split("\n")[:-1]' "$OUT_DIR/existing_workspaces.txt")

jq -n \
  --argjson desired "$DESIRED_JSON" \
  --argjson existing "$EXISTING_JSON" \
  '{
    desired: $desired,
    existing: $existing,
    missing: ($desired - $existing)
  }' > "$OUT_DIR/workspace_diff.json"

echo "📄 Diff written to:"
echo "   $OUT_DIR/workspace_diff.json"
echo
