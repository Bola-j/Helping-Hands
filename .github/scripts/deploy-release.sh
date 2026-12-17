#!/usr/bin/env bash
set -euo pipefail

: "${SSH_PRIVATE_KEY:?}" "${SSH_KNOWN_HOSTS:?}" "${REGISTRY_TOKEN:?}" "${BACKUP_REFERENCE:?}"
[[ "$GITHUB_SHA" =~ ^[a-f0-9]{40}$ ]]
[[ "$BACKUP_REFERENCE" =~ ^[a-zA-Z0-9._-]+$ ]]
registry="ghcr.io/${GITHUB_REPOSITORY,,}"
host="hhdeploy@hh-live.belgiumcentral.cloudapp.azure.com"
temp=$(mktemp -d)
trap 'rm -f "$temp/key" "$temp/known_hosts"; rmdir "$temp"' EXIT
printf '%s\n' "$SSH_PRIVATE_KEY" > "$temp/key"
printf '%s\n' "$SSH_KNOWN_HOSTS" > "$temp/known_hosts"
chmod 600 "$temp/key" "$temp/known_hosts"
ssh_args=(-i "$temp/key" -o BatchMode=yes -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$temp/known_hosts")
release="/opt/helping-hands/releases/$GITHUB_SHA"
docker_config="/opt/helping-hands/.docker-release-$GITHUB_RUN_ID"
cleanup() {
  ssh "${ssh_args[@]}" "$host" "rm -f '$docker_config/config.json'; rmdir '$docker_config'" || true
}
trap 'cleanup; rm -f "$temp/key" "$temp/known_hosts"; rmdir "$temp"' EXIT
tar -cf - compose.production.yaml infra/docker/Caddyfile infra/docker/deploy.sh infra/docker/backup.sh |
  ssh "${ssh_args[@]}" "$host" "mkdir -p '$release' && tar -xf - -C '$release'"
ssh "${ssh_args[@]}" "$host" "mkdir -m 700 '$docker_config'"
printf '%s' "$REGISTRY_TOKEN" |
  ssh "${ssh_args[@]}" "$host" "docker --config '$docker_config' login ghcr.io -u '$GITHUB_ACTOR' --password-stdin >/dev/null"
ssh "${ssh_args[@]}" "$host" \
  "DOCKER_CONFIG='$docker_config' bash '$release/infra/docker/deploy.sh' '$registry' '$GITHUB_SHA' '$BACKUP_REFERENCE' '${ALLOW_WEAK_DEMO_PASSWORD:-false}'"
