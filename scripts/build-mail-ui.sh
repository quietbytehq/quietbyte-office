#!/usr/bin/env bash
# QuietByte Office: build Graphite Mail's web UI as "QuietByte Post" (name and Post icon in the Mail tab).
# Graphite Mail 1.13+ has the office look itself; needs its name build option (quietbytehq/graphite-mail#31) and,
# for light/dark following the editors, #35. Run before package-deb.sh.
#   GRAPHITE_MAIL_DIR=~/projects/graphite-mail-core scripts/build-mail-ui.sh
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
GM="${GRAPHITE_MAIL_DIR:-$HOME/projects/graphite-mail-core}"
cd "$GM"
grep -q "VITE_APP_NAME" src/lib/brand.ts 2>/dev/null || { echo "STOP: this Graphite Mail has no name build option (PR #31)"; exit 1; }
grep -q "RendererProcessVariable" src/theme.ts 2>/dev/null || echo "NOTE: this Graphite Mail does not follow the editors' light/dark theme (PR #35)"
VITE_APP_NAME="QuietByte Post" VITE_APP_LOGO=/quietbyte-post.svg nice -n 10 npm run build
install -m 644 "$REPO/packaging/icons/scalable/quietbyte-post.svg" dist/
grep -q "QuietByte Post" dist/assets/*.js && echo "Mail UI built as QuietByte Post in $GM/dist"
