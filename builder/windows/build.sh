#!/bin/bash
# Builds the Windows x64 installer and portable zip of a branch in the VM, then shuts the VM down.
# Usage: build.sh [branch]. Output: ~/orca-builder/out/windows/<branch>/<commit>/, progress: ./status
set -uo pipefail
BRANCH="${1:-release/k1c-cfs}"
cd "$(dirname "$0")" || exit 1
ROOT="$HOME/orca-builder"
exec 9>lock
flock -n 9 || { echo "another build is running"; exit 1; }
SCP=(scp -q -P 2223 -i id_ed25519 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
status() { echo "$(date -u +%FT%TZ) $*" | tee -a status; }
step() {
    local name=$1 t0
    t0=$(date +%s)
    status "$name start"
    ./windows.sh run "C:\\build\\job.cmd $name" > "$ROOT/logs/windows-$name.log" 2>&1 || { status "FAILED $name"; ./windows.sh stop >/dev/null 2>&1; exit 1; }
    status "$name done $(( ($(date +%s) - t0) / 60 )) min"
}

: > status
START=$(date +%s)
./windows.sh start >/dev/null || { status "FAILED start"; exit 1; }
"${SCP[@]}" oem/job.cmd builder@127.0.0.1:C:/build/job.cmd || { status "FAILED copy"; exit 1; }
COMMIT=$(./windows.sh run "C:\\build\\job.cmd sync $BRANCH" 2>/dev/null | tr -d '\r' | tail -1)
[[ -n "$COMMIT" ]] || { status "FAILED sync"; exit 1; }
status "START $BRANCH $COMMIT"
DEPS_KEY=$(cd "$ROOT/OrcaSlicer" && git rev-parse HEAD:deps 2>/dev/null)
if [[ "$(cat deps.key 2>/dev/null)" != "$DEPS_KEY" ]]; then
    step deps
    echo "$DEPS_KEY" > deps.key
else
    status "deps reused"
fi
step app
step pack
OUT="$ROOT/out/windows/$BRANCH/$COMMIT"
mkdir -p "$OUT"
"${SCP[@]}" "builder@127.0.0.1:C:/build/out/*" "$OUT/" || { status "FAILED fetch"; ./windows.sh stop >/dev/null 2>&1; exit 1; }
(cd "$OUT" && sha256sum * > SHA256SUMS.txt)
./windows.sh stop >/dev/null 2>&1
status "DONE $COMMIT total $(( ($(date +%s) - START) / 60 )) min $(ls "$OUT" | tr '\n' ' ')"
