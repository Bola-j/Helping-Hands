#!/usr/bin/env bash
set -euo pipefail

: "${SSH_PRIVATE_KEY:?}" "${SSH_KNOWN_HOSTS:?}" "${BACKUP_REFERENCE:?}"
[[ "$GITHUB_SHA" =~ ^[a-f0-9]{40}$ ]]
[[ "$BACKUP_REFERENCE" =~ ^[a-zA-Z0-9._-]+$ ]]
host="hhdeploy@hh-live.belgiumcentral.cloudapp.azure.com"
temp=$(mktemp -d)
trap 'rm -f "$temp/key" "$temp/known_hosts"; rmdir "$temp"' EXIT
printf '%s\n' "$SSH_PRIVATE_KEY" > "$temp/key"
printf '%s\n' "$SSH_KNOWN_HOSTS" > "$temp/known_hosts"
chmod 600 "$temp/key" "$temp/known_hosts"
ssh_args=(-i "$temp/key" -o BatchMode=yes -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$temp/known_hosts")
release="/opt/helping-hands/releases/$GITHUB_SHA"
tar -cf - compose.production.yaml infra/docker/Caddyfile infra/docker/deploy.sh infra/docker/backup.sh |
  ssh "${ssh_args[@]}" "$host" "mkdir -p '$release' && tar -xf - -C '$release'"
docker save "hh-release-api:$GITHUB_SHA" "hh-release-web:$GITHUB_SHA" "hh-release-migrate:$GITHUB_SHA" |
  ssh "${ssh_args[@]}" "$host" "docker load >/dev/null"
ssh "${ssh_args[@]}" "$host" \
  "bash '$release/infra/docker/deploy.sh' 'hh-release' '$GITHUB_SHA' '$BACKUP_REFERENCE' '${ALLOW_WEAK_DEMO_PASSWORD:-false}'"