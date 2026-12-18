#!/usr/bin/env bash
# Usage: scripts/build.sh first        -> first full build (fetches repos at the pinned tag)
#        scripts/build.sh incremental  -> later builds: no clean, no repo update (keeps our changes)
# Follows the VM build rules: one build at a time, memory/disk checks, 6 jobs, nice 10, logged,
# never retries on failure. Run it inside tmux.
set -uo pipefail
MODE="${1:-}"; TAG="tags/v10.0.0.176"
LOG="$HOME/build-logs/quietbyte-office-$(date +%Y%m%d-%H%M).log"
LOCK="$HOME/build-logs/.build.lock"
case "$MODE" in
  first)       ARGS=(desktop "--branch=$TAG") ;;
  incremental) ARGS=(desktop "--branch=$TAG" "--update=0" "--clean=0") ;;
  *) echo "usage: $0 first|incremental"; exit 2 ;;
esac
avail=$(free -m | awk '/^Mem:/{print $7}'); disk=$(df -BG --output=avail / | tail -1 | tr -dc 0-9)
echo "available RAM: ${avail} MB, free disk: ${disk} GB"
[ "$avail" -ge 9000 ] || { echo "STOP: need >= 9000 MB available"; exit 1; }
[ "$disk" -ge 40 ] || { echo "STOP: need >= 40 GB free"; exit 1; }
exec 9>"$LOCK"; flock -n 9 || { echo "STOP: another build holds $LOCK"; exit 1; }
docker start qb-build >/dev/null
echo "build $MODE started $(date) -> $LOG"
docker exec -e QB_JOBS=6 qb-build nice -n 10 python3 ./automate.py "${ARGS[@]}" 2>&1 | tee "$LOG"
rc=${PIPESTATUS[0]}
echo "== repo versions ==" | tee -a "$LOG"
for d in "$HOME"/projects/quietbyte-office/src/*/; do
  printf '%s: %s\n' "$(basename "$d")" "$(git -C "$d" describe --tags --always 2>/dev/null)"; done | tee -a "$LOG"
echo "build finished $(date) exit=$rc (no automatic retry)" | tee -a "$LOG"
exit $rc
