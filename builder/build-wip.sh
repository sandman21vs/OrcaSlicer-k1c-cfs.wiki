#!/bin/bash
# Builds the Linux AppImage of a pushed branch plus the uncommitted patch in ~/orca-builder/v04-wip.patch.
set -uo pipefail
BRANCH="$1"
ROOT="$HOME/orca-builder"
SRC="$ROOT/OrcaSlicer"
exec 9>"$ROOT/lock"
flock -n 9 || { echo "another build is running"; exit 1; }
status() { echo "$(date -u +%FT%TZ) $*" | tee -a "$ROOT/status"; }
: > "$ROOT/status"
START=$(date +%s)
cd "$SRC" || exit 1
git fetch --depth 1 origin "+refs/heads/$BRANCH:refs/remotes/origin/$BRANCH" && git checkout -q --detach "origin/$BRANCH" || { status "FAILED checkout"; exit 1; }
git apply "$ROOT/v04-wip.patch" || { status "FAILED patch"; exit 1; }
COMMIT=$(git rev-parse --short HEAD)-wip
status "START $BRANCH $COMMIT"
export ORCA_CONTAINER_CLI="$ROOT/docker-limited"
./build_linux.sh -g -j 12 -istrlL > "$ROOT/logs/app.log" 2>&1 || { status "FAILED app"; exit 1; }
OUT="$ROOT/out/wip/$COMMIT"
mkdir -p "$OUT"
cp build/*.AppImage "$OUT/" && chmod +x "$OUT"/*.AppImage || { status "FAILED copy"; exit 1; }
status "DONE $COMMIT total $(( ($(date +%s) - START) / 60 )) min $OUT"
