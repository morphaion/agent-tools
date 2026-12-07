#!/usr/bin/env bash
# Apply github/labels.json to Morphaion repositories: create or update every label
# in "labels", delete every label in "remove". Labels not named in the file are left alone.
#
#   scripts/sync-labels.sh [--dry-run] [owner/repo ...]
#
# Without repositories it applies to every non-archived repository of the morphaion organization.
set -euo pipefail

dry=false
if [[ "${1:-}" == "--dry-run" ]]; then dry=true; shift; fi
file="$(cd "$(dirname "$0")/.." && pwd)/github/labels.json"

run() { if $dry; then echo "  would: $*"; else "$@" >/dev/null; fi; }

# Bash 3.2 (macOS) has no mapfile, and an empty array trips set -u: use a plain list.
if [[ $# -gt 0 ]]; then
  repos=$(printf '%s\n' "$@")
else
  repos=$(gh repo list morphaion --no-archived --limit 200 --json nameWithOwner --jq '.[].nameWithOwner')
fi

for repo in $repos; do
  echo "$repo"
  existing=$(gh label list -R "$repo" --limit 200 --json name --jq '.[].name')
  while IFS=$'\t' read -r name color desc; do
    run gh label create "$name" -R "$repo" --color "$color" --description "$desc" --force
  done < <(jq -r '.labels[] | [.name, .color, .description] | @tsv' "$file")
  while read -r name; do
    if grep -qxF "$name" <<<"$existing"; then run gh label delete "$name" -R "$repo" --yes; fi
  done < <(jq -r '.remove[]' "$file")
done
