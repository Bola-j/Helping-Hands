#!/usr/bin/env bash
set -euo pipefail

label="${1:?Provide a build label}"
file="${2:?Provide the built file path}"
test -f "$file" || { echo "Build output missing: $file" >&2; exit 1; }

revision=$(git rev-parse HEAD)
tree_state=clean
if [[ -n "$(git status --porcelain)" ]]; then tree_state=modified; fi
version=$(awk '/^version:/ { print $2; exit }' pubspec.yaml)
bytes=$(wc -c < "$file" | tr -d '[:space:]')
digest=$(shasum -a 256 "$file" | awk '{ print $1 }')

record() {
  echo "### $label"
  echo
  echo "- Checked out commit: $revision"
  echo "- Working tree: $tree_state"
  echo "- Package version: $version; CI build number: ${GITHUB_RUN_NUMBER:-local}"
  echo "- Output: $file ($bytes bytes)"
  echo "- SHA-256: $digest"
  echo "- Retention: runner only; no artifact uploaded or distributed."
  echo
}

record
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  record >> "$GITHUB_STEP_SUMMARY"
fi
