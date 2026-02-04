#!/bin/sh
set -e

BASE="/harness/accounts/sandbox/controller-workspaces"
OUT="/harness/workspaces.json"

echo "Scanning: $BASE"

echo "[" > "$OUT"
first=true

for d in "$BASE"/*; do
  if [ -d "$d" ]; then
    name=$(basename "$d")
    echo "Detected workspace: $name"

    if [ "$first" = true ]; then
      first=false
    else
      echo "," >> "$OUT"
    fi

    echo "  { \"workspace\": \"$name\" }" >> "$OUT"
  fi
done

echo "]" >> "$OUT"

echo "Workspace manifest written to $OUT"
cat "$OUT"
