#!/usr/bin/env bash
# One-time setup: pinned build_tools + job-cap patch + build image + idle build container.
set -euo pipefail
ROOT="$HOME/projects/quietbyte-office"
TAG="v10.0.0.176"
cd "$ROOT"
mkdir -p src
if [ -d build_tools ] && [ ! -d src/build_tools ]; then mv build_tools src/; fi
[ -d src/build_tools ] || git clone https://github.com/ONLYOFFICE/build_tools.git src/build_tools
cd src/build_tools
git fetch --tags -q origin
git checkout -q "$TAG"
for p in "$ROOT"/patches/build_tools/*.patch; do
  if git apply --check "$p" 2>/dev/null; then git apply "$p"; echo "applied $(basename "$p")"
  elif git apply --reverse --check "$p" 2>/dev/null; then echo "already applied $(basename "$p")"
  else echo "STOP: $(basename "$p") does not apply"; exit 1; fi
done
cd "$ROOT"
docker build -q -t qb-builder --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" docker/
docker inspect qb-build >/dev/null 2>&1 || docker run -d --name qb-build \
  --cpuset-cpus=0-5 --memory=16g --memory-swap=16g \
  -v "$ROOT/src:/src" -e QB_JOBS=6 qb-builder
docker ps --filter name=qb-build --format '{{.Names}} {{.Status}}'
