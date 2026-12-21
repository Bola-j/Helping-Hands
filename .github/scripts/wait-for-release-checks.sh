#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_REPOSITORY:?}"
: "${GITHUB_SHA:?}"

workflows=(api-ci.yml web-ci.yml flutter-ci.yml)
for attempt in $(seq 1 90); do
  complete=true
  for workflow in "${workflows[@]}"; do
    result=$(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/$workflow/runs?head_sha=$GITHUB_SHA&event=push&per_page=10" \
      --jq '.workflow_runs[0] | if . == null then "missing" else (.status + ":" + (.conclusion // "")) end')
    if [[ "$result" == completed:success ]]; then
      continue
    fi
    if [[ "$result" == completed:* ]]; then
      echo "$workflow finished without success: $result"
      exit 1
    fi
    complete=false
  done
  if [[ "$complete" == true ]]; then
    echo "All release checks passed for the commit."
    exit 0
  fi
  sleep 30
done
echo "Timed out waiting for release checks."
exit 1
