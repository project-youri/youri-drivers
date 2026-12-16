#!/usr/bin/env bash
# Move a driver's UPSTREAM pin to the latest upstream commit.
# Usage: sync_upstream.sh <driver-id>
# Prints "changed <old> <new>" or "unchanged <ref>". Needs gh.
set -euo pipefail

DRV="${1:?driver id}"
FILE="$(cd "$(dirname "$0")/.." && pwd)/drivers/$DRV/UPSTREAM"
[ -f "$FILE" ] || { echo "no UPSTREAM for $DRV" >&2; exit 2; }

repo="$(grep -E '^repo=' "$FILE" | cut -d= -f2-)"
old="$(grep -E '^ref=' "$FILE" | cut -d= -f2-)"
new="$(gh api "repos/${repo}/commits?per_page=1" --jq '.[0].sha' | cut -c1-7)"

if [ "$new" = "$old" ]; then
  echo "unchanged $old"
else
  sed -i "s/^ref=.*/ref=${new}/" "$FILE"
  echo "changed $old $new"
fi
