#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Validating JSON files..."

find "$ROOT_DIR/config" -type f -name "*.json" -print0 |
while IFS= read -r -d '' file; do
    echo "Checking: ${file#$ROOT_DIR/}"
    jq empty "$file"
done

echo "Validation successful."
