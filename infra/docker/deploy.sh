#!/usr/bin/env bash
set -euo pipefail

registry=${1:?}
sha=${2:?}
backup=${3:?}
[[ "$registry" == hh-release ]]
[[ "$sha" =~ ^[a-f0-9]{40}$ ]]
[[ "$backup" =~ ^[a-zA-Z0-9._-]+$ ]]
root=/opt/helping-hands
release="$root/releases/$sha"
env_file="$root/shared/production.env"
test -f "$env_file"
if [[ "$backup" == initial ]]; then
  for volume in helping-hands-production_postgres_data helping-hands-production_seaweed_data; do
    if docker volume inspect "$volume" >/dev/null 2>&1; then
      echo "Initial deployment requires an empty installation." >&2
      exit 1
    fi
  done
fi
export API_IMAGE="$registry-api:$sha" WEB_IMAGE="$registry-web:$sha" MIGRATOR_IMAGE="$registry-migrate:$sha"
compose=(docker compose --project-name helping-hands-production --env-file "$env_file" -f "$release/compose.production.yaml")
"${compose[@]}" config --quiet
for image in "$API_IMAGE" "$WEB_IMAGE" "$MIGRATOR_IMAGE"; do docker image inspect "$image" >/dev/null; done
"${compose[@]}" stop api
"${compose[@]}" run --rm migrate
if [[ "$backup" == initial ]]; then
  seed_file="$root/shared/coordinator.env"
  test -f "$seed_file"
  seed_args=(--seed-coordinator)
  if [[ "${4:-false}" == true ]]; then seed_args+=(--allow-weak-coordinator-password); fi
  "${compose[@]}" run --rm --no-deps --env-from-file "$seed_file" api "${seed_args[@]}"
fi
"${compose[@]}" up -d --remove-orphans
ready=false
for attempt in $(seq 1 30); do
  if "${compose[@]}" exec -T web wget -q -O /dev/null http://api:8080/ready; then
    ready=true
    break
  fi
  sleep 2
done
[[ "$ready" == true ]] || { echo "API readiness failed." >&2; exit 1; }
ln -sfn "$release" "$root/current"
if [[ "$backup" == initial ]]; then rm -f "$seed_file"; fi
