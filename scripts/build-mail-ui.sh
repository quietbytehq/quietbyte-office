#!/usr/bin/env bash
# QuietByte Office: build Graphite Mail's web UI as "QuietByte Post" (name and Post icon in the Mail tab).
# Needs Graphite Mail with the name build option (PR quietbytehq/graphite-mail#31). Run before package-deb.sh.
#   GRAPHITE_MAIL_DIR=~/projects/graphite-mail-core scripts/build-mail-ui.sh
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
GM="${GRAPHITE_MAIL_DIR:-$HOME/projects/graphite-mail-core}"
cd "$GM"
grep -q "VITE_APP_NAME" src/lib/brand.ts 2>/dev/null || { echo "STOP: this Graphite Mail has no name build option (PR #31)"; exit 1; }
VITE_APP_NAME="QuietByte Post" VITE_APP_LOGO=/quietbyte-post.svg nice -n 10 npm run build
install -m 644 "$REPO/packaging/icons/scalable/quietbyte-post.svg" dist/
grep -q "QuietByte Post" dist/assets/*.js && echo "Mail UI built as QuietByte Post in $GM/dist"
