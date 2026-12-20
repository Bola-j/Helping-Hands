#!/usr/bin/env bash
set -euo pipefail

: "${RELEASE_SHA:?}"
: "${AGE_BACKUP_RECIPIENT:?}"
: "${SSH_PRIVATE_KEY:?}"
: "${SSH_KNOWN_HOSTS:?}"
[[ "$RELEASE_SHA" =~ ^[a-f0-9]{40}$ ]]
[[ "$AGE_BACKUP_RECIPIENT" =~ ^age1[a-z0-9]+$ ]]

host="hhdeploy@hh-live.belgiumcentral.cloudapp.azure.com"
remote="/opt/helping-hands/backups/$RELEASE_SHA.age"
local_file="${RUNNER_TEMP:?}/production-backup-$RELEASE_SHA.age"
temp=$(mktemp -d)
trap 'rm -f "$temp/key" "$temp/known_hosts"; rmdir "$temp"' EXIT
printf '%s\n' "$SSH_PRIVATE_KEY" > "$temp/key"
printf '%s\n' "$SSH_KNOWN_HOSTS" > "$temp/known_hosts"
chmod 600 "$temp/key" "$temp/known_hosts"
ssh_args=(-i "$temp/key" -o BatchMode=yes -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$temp/known_hosts")

ssh "${ssh_args[@]}" "$host" \
  "sudo -n install -d -m 700 -o hhdeploy -g hhdeploy /opt/helping-hands/backups && sudo -n bash /opt/helping-hands/current/infra/docker/backup.sh '$AGE_BACKUP_RECIPIENT' '$remote' && sudo -n chown hhdeploy:hhdeploy '$remote' && sudo -n chmod 600 '$remote'"
scp "${ssh_args[@]}" "$host:$remote" "$local_file"
test -s "$local_file"
sha256sum "$local_file"
ssh "${ssh_args[@]}" "$host" "sudo -n rm -f -- '$remote'"
