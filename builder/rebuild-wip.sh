#!/bin/bash
# Reapplies the patch on the same tree and rebuilds, keeping the object files.
ROOT=$HOME/orca-builder; cd $ROOT/OrcaSlicer || exit 1
git checkout -q -- . && git apply $ROOT/v04-wip.patch || { echo "FAILED patch"; exit 1; }
ORCA_CONTAINER_CLI=$ROOT/docker-limited ./build_linux.sh -g -j 12 -istrlL > $ROOT/logs/app.log 2>&1 || { echo "FAILED app"; grep -E "error:" $ROOT/logs/app.log | head -12 | cut -c1-220; exit 1; }
mkdir -p $ROOT/out/wip/81587716-wip; cp build/*.AppImage $ROOT/out/wip/81587716-wip/ && echo DONE
