#!/bin/sh
# Collect the results for transfer (the working tree could not be pushed
# from the session which produced it): dist/package-1.2.0.patch (the changes
# to gap/pkg/FusionSystems relative to the last commit) and
# dist/order76.tar.gz (this directory without dist/ and the patch).
#   usage: sh scripts/make_dist.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
REPO=$(cd "$DIR/.." && pwd)
mkdir -p "$DIR/dist"
( cd "$REPO" && git diff -- gap/pkg/FusionSystems > "$DIR/dist/package-1.2.0.patch" )
( cd "$REPO" && tar czf "$DIR/dist/order76.tar.gz" --exclude=order76/dist order76 -C "$DIR/dist" package-1.2.0.patch )
ls -la "$DIR/dist"
