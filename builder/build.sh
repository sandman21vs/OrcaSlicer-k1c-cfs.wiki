#!/bin/bash
# Builds the Linux AppImage of a branch of the fork, on Ubuntu 24.04 like CI.
# Usage: build.sh [branch]. Output: ~/orca-builder/out/<branch>/<commit>/, progress: ~/orca-builder/status
set -uo pipefail
BRANCH="${1:-release/k1c-cfs}"
ROOT="$HOME/orca-builder"
SRC="$ROOT/OrcaSlicer"
JOBS=12
exec 9>"$ROOT/lock"
flock -n 9 || { echo "another build is running"; exit 1; }
status() { echo "$(date -u +%FT%TZ) $*" | tee -a "$ROOT/status"; }

: > "$ROOT/status"
START=$(date +%s)
if [[ ! -d "$SRC/.git" ]]; then
    git clone --branch "$BRANCH" --single-branch --depth 1 https://github.com/sandman21vs/OrcaSlicer-k1c-cfs.git "$SRC" || { status "FAILED clone"; exit 1; }
fi
cd "$SRC" || exit 1
git fetch --depth 1 origin "+refs/heads/$BRANCH:refs/remotes/origin/$BRANCH" && git checkout -q --detach "origin/$BRANCH" || { status "FAILED checkout"; exit 1; }
COMMIT=$(git rev-parse --short HEAD)
status "START $BRANCH $COMMIT"

export ORCA_CONTAINER_CLI="$ROOT/docker-limited"
DEPS_KEY=$(git ls-tree -r HEAD deps deps_src | sha1sum | cut -d" " -f1)
if [[ "$(cat "$ROOT/deps.key" 2>/dev/null)" != "$DEPS_KEY" ]]; then
    D0=$(date +%s)
    status "DEPS start"
    ./build_linux.sh -g -j "$JOBS" -drlL > "$ROOT/logs/deps.log" 2>&1 || { status "FAILED deps"; exit 1; }
    echo "$DEPS_KEY" > "$ROOT/deps.key"
    status "DEPS done $(( ($(date +%s) - D0) / 60 )) min"
else
    status "DEPS reused"
fi

A0=$(date +%s)
status "APP start"
./build_linux.sh -g -j "$JOBS" -istrlL > "$ROOT/logs/app.log" 2>&1 || { status "FAILED app"; exit 1; }
status "APP done $(( ($(date +%s) - A0) / 60 )) min"

OUT="$ROOT/out/$BRANCH/$COMMIT"
mkdir -p "$OUT"
cp build/*.AppImage "$OUT/" && chmod +x "$OUT"/*.AppImage || { status "FAILED copy"; exit 1; }
(cd "$OUT" && sha256sum *.AppImage > SHA256SUMS.txt)
status "DONE $COMMIT total $(( ($(date +%s) - START) / 60 )) min $(ls "$OUT"/*.AppImage)"
