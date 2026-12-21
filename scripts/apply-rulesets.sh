#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGETS_FILE="$ROOT_DIR/config/targets.json"
if ! command -v gh >/dev/null 2>&1; then
    echo "ERROR: GitHub CLI is not installed."
    exit 1
fi
if ! command -v jq >/dev/null 2>&1; then
    echo "ERROR: jq is not installed."
    exit 1
fi
if ! gh auth status >/dev/null 2>&1; then
    echo "ERROR: GitHub CLI is not authenticated."
    exit 1
fi

echo "Applying GitHub Rulesets..."

TARGETS="$(jq -c '.targets[]' "$TARGETS_FILE")"
while IFS= read -r target; do
    REPOSITORY="$(jq -r '.repository' <<< "$target")"
    echo ""
    echo "Repository: $REPOSITORY"
    RULESET_FILES="$(jq -r '.rulesets[]' <<< "$target")"
    while IFS= read -r ruleset_file; do
        RULESET_PATH="$ROOT_DIR/$ruleset_file"
        if [[ ! -f "$RULESET_PATH" ]]; then
            echo "ERROR: File not found: $RULESET_PATH"
            exit 1
        fi
        RULESET_NAME="$(jq -r '.name' "$RULESET_PATH")"
        echo "  Ruleset: $RULESET_NAME"
        # Find existing Ruleset ID (--paginate: the API returns 30 items per page by default)
        RULESET_ID="$(
            gh api --paginate "repos/$REPOSITORY/rulesets" |
            jq -rs --arg name "$RULESET_NAME" \
                '[.[][] | select(.name == $name) | .id] | first // empty'
        )"
        if [[ -n "$RULESET_ID" ]]; then
            echo "  Updating existing Ruleset ($RULESET_ID)"
            gh api \
                --method PUT \
                "repos/$REPOSITORY/rulesets/$RULESET_ID" \
                --input "$RULESET_PATH" \
                >/dev/null
        else
            echo "  Creating new Ruleset"
            gh api \
                --method POST \
                "repos/$REPOSITORY/rulesets" \
                --input "$RULESET_PATH" \
                >/dev/null
        fi
        echo "  Done."
    done <<< "$RULESET_FILES"
done <<< "$TARGETS"

echo ""
echo "Rulesets successfully applied."
