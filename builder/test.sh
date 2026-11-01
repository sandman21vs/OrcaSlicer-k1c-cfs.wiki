#!/bin/bash
# Runs the unit tests of the last build, in the build image. A UTF-8 locale is required: under the
# container's default C locale the non-ASCII path case of the printer bundle test cannot convert.
ROOT="$HOME/orca-builder"
IMG=$(docker images --format "{{.Repository}}:{{.Tag}}" | grep orcaslicer-linux-builder | head -1)
exec docker run --rm --name orca-test --cpus=12 --cpu-shares=128 --memory=20g --memory-swap=20g \
    --user "$(id -u):$(id -g)" -e HOME=/tmp -e LC_ALL=C.UTF-8 -e LANG=C.UTF-8 \
    -v "$ROOT/OrcaSlicer:/__w/OrcaSlicer/OrcaSlicer" -w /__w/OrcaSlicer/OrcaSlicer "$IMG" \
    ctest --test-dir build/tests -C Release -LE RequiresApp -j 12 --timeout 600 "$@"
