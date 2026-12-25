#!/usr/bin/env bash
# QuietByte Office: build a TEST .deb with dpkg-deb (no debhelper or sudo needed).
# The proper debhelper packaging lives in packaging/debian and comes later.
#   scripts/package-deb.sh [version]      (default 0.1.0~test1)
# Output: dist-pkg/quietbyte-office_<version>_amd64.deb
# Log:    ~/build-logs/quietbyte-office-package-<date>.log
# Rules: checks memory/disk first, never retries, does not touch src/ build folders.
set -euo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
VER="${1:-0.1.0~test1}"
ED="$REPO/src/build_tools/out/linux_64/onlyoffice/desktopeditors"
GM="${GRAPHITE_MAIL_DIR:-$HOME/projects/graphite-mail-core}"
OUT="$REPO/dist-pkg"
STAGE="$OUT/stage"
DEB="$OUT/quietbyte-office_${VER}_amd64.deb"
mkdir -p "$HOME/build-logs" "$OUT"
LOG="$HOME/build-logs/quietbyte-office-package-$(date +%Y%m%d-%H%M).log"
exec > >(tee "$LOG") 2>&1

avail=$(free -m | awk '/^Mem:/{print $7}')
disk=$(df -BG --output=avail / | tail -1 | tr -dc 0-9)
echo "memory available: ${avail} MB, disk free: ${disk} GB"
[ "$avail" -ge 9000 ] || { echo "STOP: need at least 9000 MB available memory"; exit 1; }
[ "$disk" -ge 40 ] || { echo "STOP: need at least 40 GB free disk"; exit 1; }

for f in "$ED/DesktopEditors" "$GM/src-tauri/target/release/graphite-core" "$GM/dist/index.html"; do
  [ -e "$f" ] || { echo "STOP: missing $f"; exit 1; }
done

echo "== staging"
rm -rf "$STAGE"                      # our own staging dir only
P="$STAGE/opt/quietbyte-office"
mkdir -p "$P" "$STAGE/DEBIAN" "$STAGE/usr/bin" "$STAGE/usr/share/applications" "$STAGE/usr/share/metainfo" \
         "$STAGE/usr/share/icons/hicolor/scalable/apps" "$STAGE/usr/lib/systemd/user" \
         "$STAGE/usr/share/doc/quietbyte-office"

cp -a "$ED/." "$P/"                                           # ONLYOFFICE editors, unchanged apart from MODIFICATIONS.md
cp -a "$REPO/packaging/onlyoffice/providers/graphite" "$P/providers/"
install -m 755 "$GM/src-tauri/target/release/graphite-core" "$P/graphite-core"
mkdir -p "$P/graphite-mail" && cp -a "$GM/dist" "$P/graphite-mail/"
install -m 644 "$REPO/packaging/icons/scalable/quietbyte-post.svg" "$P/graphite-mail/dist/"
grep -q "QuietByte Post" "$P"/graphite-mail/dist/assets/*.js \
  || echo "NOTE: the Mail UI is not built as QuietByte Post (run scripts/build-mail-ui.sh first)"
# QuietByte splash (drawn by qbsplash.h, patch 0006): base image + version shown on it
mkdir -p "$P/quietbyte"
install -m 644 "$REPO/packaging/splash/splash.png" "$REPO/packaging/splash/splash@2x.png" "$P/quietbyte/"
echo "${VER//\~/ }" > "$P/quietbyte/version"

cat > "$P/quietbyte-office" <<'WRAP'
#!/bin/sh
# QuietByte Office launcher. The editors' Qt needs X11 (XWayland) on Wayland desktops.
export QT_QPA_PLATFORM=xcb
# Load the bundled Qt 5.9 libraries first; the system Qt 5.15 xcb plugin is incompatible.
export LD_LIBRARY_PATH="/opt/quietbyte-office${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
# Windows get the X11 instance name "quietbyte-office", so docks and task bars show them under QuietByte Office
# (quietbyte-office.desktop, StartupWMClass) and never mix them up with an installed ONLYOFFICE.
export RESOURCE_NAME=quietbyte-office
# Write, Ledger and Deck also open their file types: with a file, the launcher's --new:<type> is left out, so a
# double-clicked document opens on its own (without an extra new document).
for a in "$@"; do case "$a" in -*) ;; *) QB_FILE=1 ;; esac; done
if [ -n "${QB_FILE:-}" ]; then
  for a in "$@"; do shift; case "$a" in --new:*) ;; *) set -- "$@" "$a" ;; esac; done
fi
exec /opt/quietbyte-office/DesktopEditors "$@"
WRAP
chmod 755 "$P/quietbyte-office"
ln -s /opt/quietbyte-office/quietbyte-office "$STAGE/usr/bin/quietbyte-office"

install -m 644 "$REPO"/packaging/linux/quietbyte-*.desktop "$STAGE/usr/share/applications/"
install -m 644 "$REPO/packaging/linux/uk.quietbytehq.QuietByteOffice.metainfo.xml" "$STAGE/usr/share/metainfo/"
install -m 644 "$REPO"/packaging/icons/scalable/quietbyte-*.svg "$STAGE/usr/share/icons/hicolor/scalable/apps/"
install -m 644 "$REPO/packaging/icons/suite/quietbyte-office.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/"
for d in "$REPO"/packaging/icons/suite/hicolor/*/apps; do                # small sizes use the plain fan
  sz=$(basename "$(dirname "$d")"); mkdir -p "$STAGE/usr/share/icons/hicolor/$sz/apps"
  install -m 644 "$d/quietbyte-office.png" "$STAGE/usr/share/icons/hicolor/$sz/apps/"
done
install -m 644 "$REPO/packaging/debian/graphite-core.service" "$STAGE/usr/lib/systemd/user/"
install -m 644 "$REPO/packaging/NOTICE" "$REPO/packaging/debian/copyright" "$REPO/MODIFICATIONS.md" \
               "$STAGE/usr/share/doc/quietbyte-office/"
install -m 755 "$REPO/packaging/debian/postinst" "$REPO/packaging/debian/prerm" "$STAGE/DEBIAN/"

SIZE=$(du -sk --exclude=DEBIAN "$STAGE" | cut -f1)

echo "== working out runtime dependencies (dpkg-shlibdeps)"
# Qt plugins we never load (Wayland, EGLFS, virtual keyboard) need libraries that are not shipped: skip them here.
SHT=$(mktemp -d)
mkdir -p "$SHT/debian"
printf 'Source: quietbyte-office\n\nPackage: quietbyte-office\nArchitecture: amd64\n' > "$SHT/debian/control"
mapfile -t ELFS < <(find "$P" -type f \( -perm -u+x -o -name '*.so*' \) ! -name 'libqwayland*' ! -name 'libqeglfs*' \
                    ! -name 'libqtvirtualkeyboard*' -exec sh -c 'file -b "$1" | grep -q ELF && echo "$1"' _ {} \;)
SHLIBS=$(cd "$SHT" && dpkg-shlibdeps -O --ignore-missing-info -l"$P" -l"$P/converter" -l"$P/system" "${ELFS[@]}" \
         | sed 's/^shlibs:Depends=//')
rm -rf "$SHT"
# Version floors from the build host's shlibs files are too strict (the editors are built against an Ubuntu 16
# sysroot): keep floors only for libc6/libgcc-s1/libstdc++6 (symbol-versioned, graphite-core needs glibc 2.39).
SHLIBS=$(echo "$SHLIBS" | tr ',' '\n' | sed 's/^ *//' | awk '
  /^(libc6|libgcc-s1|libstdc\+\+6) / { print; next }
  { sub(/ *\(.*\)/, ""); print }' | paste -sd, - | sed 's/,/, /g')
[ -n "$SHLIBS" ] || { echo "STOP: dpkg-shlibdeps found no dependencies"; exit 1; }
echo "dependencies: $SHLIBS"
cat > "$STAGE/DEBIAN/control" <<CTRL
Package: quietbyte-office
Version: $VER
Architecture: amd64
Maintainer: Quiet Byte <hello@quietbytehq.uk>
Installed-Size: $SIZE
Depends: $SHLIBS, systemd
Recommends: gnome-keyring, xdg-utils
Section: editors
Priority: optional
Homepage: https://github.com/quietbytehq/quietbyte-office
Description: QuietByte Office (TEST BUILD) - editors with Graphite Mail
 QuietByte Office is a modified fork of the ONLYOFFICE Desktop Editors
 (documents, spreadsheets, presentations and PDF) with a Mail component
 powered by Graphite Mail. Based on ONLYOFFICE by Ascensio System SIA
 (AGPL-3.0 with additional terms). Graphite Mail is Apache-2.0.
CTRL

echo "== building $DEB"
rm -f "$DEB"
nice -n 10 fakeroot dpkg-deb --threads-max=6 -Zzstd -z9 --build "$STAGE" "$DEB"
dpkg-deb --info "$DEB" | sed -n 1,12p
ls -lh "$DEB"
echo "package finished $(date -u) exit=0 (no automatic retry)"
