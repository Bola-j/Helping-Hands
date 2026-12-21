#!/usr/bin/env bash
set -euo pipefail

recipient=${1:?Provide the age public recipient}
output=${2:?Provide the encrypted output path}
root=/opt/helping-hands
compose=(docker compose --project-name helping-hands-production --env-file "$root/shared/production.env" -f "$root/current/compose.production.yaml")
command -v age >/dev/null
docker volume inspect helping-hands-production_seaweed_data >/dev/null
temp=$(mktemp -d)
api_running=false
storage_running=false
cleanup() {
  if [[ "$storage_running" == true ]]; then "${compose[@]}" start storage; fi
  if [[ "$api_running" == true ]]; then "${compose[@]}" start api; fi
  rm -f "$temp/postgres.dump" "$temp/seaweed.tar"
  rmdir "$temp"
}
trap cleanup EXIT
if [[ -n $("${compose[@]}" ps --status running -q api 2>/dev/null) ]]; then api_running=true; fi
if [[ -n $("${compose[@]}" ps --status running -q storage 2>/dev/null) ]]; then storage_running=true; fi
"${compose[@]}" stop api storage
"${compose[@]}" exec -T postgres pg_dump -U helping_hands -d helping_hands -Fc > "$temp/postgres.dump"
docker run --rm -v helping-hands-production_seaweed_data:/data:ro alpine:3.21 tar -C /data -cf - . > "$temp/seaweed.tar"
tar -C "$temp" -cf - postgres.dump seaweed.tar | age -r "$recipient" -o "$output"
