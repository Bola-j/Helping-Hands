#!/usr/bin/env bash
set -euo pipefail

: "${RELEASE_SHA:?}"
: "${AGE_BACKUP_RECIPIENT:?}"
: "${SSH_PRIVATE_KEY:?}"
: "${SSH_KNOWN_HOSTS:?}"
[[ "$RELEASE_SHA" =~ ^[a-f0-9]{40}$ ]]
[[ "$AGE_BACKUP_RECIPIENT" =~ ^age1[a-z0-9]+$ ]]

host="hhdeploy@hh-live.belgiumcentral.cloudapp.azure.com"
remote="/home/hhdeploy/backups/$RELEASE_SHA.age"
local_file="${RUNNER_TEMP:?}/production-backup-$RELEASE_SHA.age"
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
archive="$temp/age-v1.3.2-linux-amd64.tar.gz"
plugin="$temp/age-plugin-pq"
curl --fail --silent --show-error --location \
  https://github.com/FiloSottile/age/releases/download/v1.3.2/age-v1.3.2-linux-amd64.tar.gz \
  --output "$archive"
echo 'cbe24006683f8eb669266162894b9a522a1af52f2665fbc63a4bb032ed26ac10  '"$archive" | sha256sum --check --status
tar -xzf "$archive" -C "$temp"
plugin=$(find "$temp" -type f -name age-plugin-pq -print -quit)
test -n "$plugin"
printf '%s\n' "$SSH_PRIVATE_KEY" > "$temp/key"
printf '%s\n' "$SSH_KNOWN_HOSTS" > "$temp/known_hosts"
chmod 600 "$temp/key" "$temp/known_hosts"
ssh_args=(-i "$temp/key" -o BatchMode=yes -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$temp/known_hosts")

scp "${ssh_args[@]}" "$plugin" "$host:/home/hhdeploy/age-plugin-pq.tmp"
ssh "${ssh_args[@]}" "$host" \
  "install -d -m 700 /home/hhdeploy/.local/bin && chmod 700 /home/hhdeploy/age-plugin-pq.tmp && mv -f /home/hhdeploy/age-plugin-pq.tmp /home/hhdeploy/.local/bin/age-plugin-pq"
ssh "${ssh_args[@]}" "$host" \
  "install -d -m 700 /home/hhdeploy/backups && PATH=/home/hhdeploy/.local/bin:\$PATH bash /opt/helping-hands/current/infra/docker/backup.sh '$AGE_BACKUP_RECIPIENT' '$remote' && chmod 600 '$remote'"
scp "${ssh_args[@]}" "$host:$remote" "$local_file"
test -s "$local_file"
sha256sum "$local_file"
ssh "${ssh_args[@]}" "$host" "rm -f -- '$remote'"
