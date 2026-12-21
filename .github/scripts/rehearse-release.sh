#!/usr/bin/env bash
set -euo pipefail

# Run only against the loopback PostgreSQL service created by API CI.
[[ "${PGHOST:-}" == 127.0.0.1 && "${PGUSER:-}" == postgres ]] || {
  echo "This rehearsal requires the isolated CI PostgreSQL service." >&2
  exit 1
}
ef=${EF_TOOL:?Set EF_TOOL to the installed dotnet-ef executable}
previous=${HH_PREVIOUS_REF:-HEAD^1}
git rev-parse --verify "$previous^{commit}" >/dev/null
temp=$(mktemp -d)
database="helping_hands_release_rehearsal_${RANDOM}_$$"
pid=""
created=false
cleanup() {
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  if [[ "$created" == true ]]; then dropdb --if-exists "$database"; fi
  rm -rf "$temp"
}
trap cleanup EXIT
mkdir "$temp/previous"
git archive "$previous" | tar -xf - -C "$temp/previous"
createdb "$database"
created=true
export ConnectionStrings__HelpingHands="Host=127.0.0.1;Port=${PGPORT:-5432};Database=$database;Username=postgres"
project=src/HelpingHands.Api
dotnet restore "$temp/previous/$project"
"$ef" database update --project "$temp/previous/$project" --configuration Release
psql -v ON_ERROR_STOP=1 -d "$database" -c "CREATE TABLE release_rehearsal_marker (value text NOT NULL); INSERT INTO release_rehearsal_marker VALUES ('fictional');" >/dev/null
"$ef" database update --project "$project" --configuration Release --no-build
[[ "$(psql -At -d "$database" -c 'SELECT value FROM release_rehearsal_marker')" == fictional ]]
dotnet build "$temp/previous/$project" -c Release --no-restore >/dev/null
start_and_check() {
  local assembly=$1 port=$2
  ASPNETCORE_ENVIRONMENT=Production ASPNETCORE_URLS="http://127.0.0.1:$port" dotnet "$assembly" >"$temp/api.log" 2>&1 &
  pid=$!
  for attempt in {1..30}; do
    if ! kill -0 "$pid" 2>/dev/null; then cat "$temp/api.log"; return 1; fi
    if curl -fsS "http://127.0.0.1:$port/ready" >/dev/null; then return 0; fi
    sleep 1
  done
  cat "$temp/api.log"
  return 1
}
stop_api() { kill "$pid"; wait "$pid" || true; pid=""; }
start_and_check "$project/bin/Release/net10.0/HelpingHands.Api.dll" 18081
stop_api
# A failed migration must not advance deployment. Use an unreachable local port.
if "$ef" database update --project "$project" --configuration Release --no-build \
  --connection "Host=127.0.0.1;Port=1;Database=$database;Username=postgres;Timeout=2" >"$temp/failure.log" 2>&1; then
  echo "Expected migration failure did not occur." >&2
  exit 1
fi
start_and_check "$temp/previous/$project/bin/Release/net10.0/HelpingHands.Api.dll" 18082
[[ "$(psql -At -d "$database" -c 'SELECT value FROM release_rehearsal_marker')" == fictional ]]
stop_api
echo "Previous schema, upgrade, failed migration stop, and previous API readiness verified."
