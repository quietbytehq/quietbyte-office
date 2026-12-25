#!/usr/bin/env bash
# QuietByte Office: the snap, made from a tested .deb.
#   scripts/build-snap.sh <version>    e.g. 0.1.0~test12 -> dist-pkg/quietbyte-office_<version>_amd64.snap
# Uses a small build folder (~/snap-build/quietbyte-office) so snapcraft's LXD container gets only the .deb and
# the snap files, never the source tree. Follows the VM build rules: memory/disk checks, one build at a time (the
# same lock as build.sh), nice 10, logged, never retries on failure.
set -uo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
VER="${1:?usage: build-snap.sh <version>}"
DEB="$REPO/dist-pkg/quietbyte-office_${VER}_amd64.deb"
WORK="$HOME/snap-build/quietbyte-office"
LOG="$HOME/build-logs/quietbyte-office-snap-$(date +%Y%m%d-%H%M).log"
LOCK="$HOME/build-logs/.build.lock"
[ -f "$DEB" ] || { echo "STOP: $DEB not found (scripts/package-deb.sh $VER first)"; exit 1; }
avail=$(free -m | awk '/^Mem:/{print $7}'); disk=$(df -BG --output=avail / | tail -1 | tr -dc 0-9)
echo "available RAM: ${avail} MB, free disk: ${disk} GB"
[ "$avail" -ge 9000 ] || { echo "STOP: need >= 9000 MB available"; exit 1; }
[ "$disk" -ge 40 ] || { echo "STOP: need >= 40 GB free"; exit 1; }
exec 9>"$LOCK"; flock -n 9 || { echo "STOP: another build holds $LOCK"; exit 1; }

# Build folder: snapcraft.yaml with the version, the launcher, the menu entries and the .deb (a hard link).
mkdir -p "$WORK"
rm -rf "$WORK/snap" "$WORK/local" "$WORK"/*.snap
mkdir -p "$WORK/snap" "$WORK/local/gui"
sed "s/@VERSION@/$VER/" "$REPO/packaging/snap/snapcraft.yaml" > "$WORK/snap/snapcraft.yaml"
install -m 755 "$REPO/packaging/snap/local/qbo-snap-launch" "$WORK/local/"
install -m 644 "$REPO/packaging/icons/suite/quietbyte-office.svg" "$WORK/local/gui/quietbyte-office.svg"
for f in "$REPO"/packaging/linux/quietbyte-*.desktop; do
  n=$(basename "$f" .desktop)
  # Icons as paths inside the snap; snapcraft points Exec at the snap's own app (quietbyte-office.write and so on).
  # The options are in the apps' commands (snapcraft.yaml), so Exec keeps only the file argument.
  sed -e "s|^Icon=.*|Icon=\${SNAP}/usr/share/icons/hicolor/scalable/apps/$n.svg|" \
      -e "s|^Exec=.*|Exec=quietbyte-office %U|" "$f" > "$WORK/local/gui/$n.desktop"
done
ln -f "$DEB" "$WORK/quietbyte-office.deb" 2>/dev/null || cp "$DEB" "$WORK/quietbyte-office.deb"

echo "snap build $VER started $(date) -> $LOG"
( cd "$WORK" && nice -n 10 snapcraft pack --verbosity=brief ) 2>&1 | tee "$LOG"
rc=${PIPESTATUS[0]}
if [ "$rc" = 0 ]; then
  SNAPF=$(ls -t "$WORK"/quietbyte-office_*.snap | head -1)
  mv "$SNAPF" "$REPO/dist-pkg/quietbyte-office_${VER}_amd64.snap"
  ls -la "$REPO/dist-pkg/quietbyte-office_${VER}_amd64.snap" | tee -a "$LOG"
fi
echo "snap build finished $(date) exit=$rc (no automatic retry)" | tee -a "$LOG"
exit $rc
