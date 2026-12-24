#!/usr/bin/env bash
# QuietByte Office: screenshots and window names in a clean Ubuntu 26.04 container on a virtual screen, for design
# and branding checks. Never touches the build folders.
#   scripts/screenshots.sh <deb> <output folder>     SHOTS="start write ledger post writetab props propswrite" WAITW=60
set -euo pipefail
DEB=$(readlink -f "$1"); OUT=$(readlink -f "$2"); mkdir -p "$OUT"
IMG=qbo-shot-img
if ! docker image inspect "$IMG" >/dev/null 2>&1; then
  echo "== preparing $IMG (one time)"
  docker rm -f qbo-shot-prep >/dev/null 2>&1 || true
  docker run --name qbo-shot-prep -v "$DEB:/tmp/qb.deb:ro" ubuntu:26.04 bash -euo pipefail -c '
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq /tmp/qb.deb xvfb x11-apps imagemagick curl >/tmp/apt.log 2>&1 || { tail -20 /tmp/apt.log; exit 1; }
    useradd -m tester'
  docker commit qbo-shot-prep "$IMG" >/dev/null
  docker rm qbo-shot-prep >/dev/null
fi
cat > "$OUT/props-inner.sh" <<'INNER'
# window titles and classes of QuietByte Office's windows on a virtual screen (run as the test user)
tag=$1; shift
Xvfb :98 -screen 0 1280x800x24 >/dev/null 2>&1 & XP=$!
sleep 1; export DISPLAY=:98; cd /tmp
/opt/quietbyte-office/quietbyte-office "$@" >/tmp/props.log 2>&1 &
sleep 14
for w in $(xwininfo -root -children | awk '/"/ && $1 ~ /^0x/ {print $1}'); do
  if xwininfo -id "$w" | grep -q IsViewable; then
    echo "window $w: $(xprop -id "$w" WM_CLASS WM_NAME _NET_WM_NAME 2>/dev/null | tr '\n' ' ')"
  fi
done
pkill -x DesktopEditors; sleep 2; kill $XP
INNER
docker run --rm --cpus=4 --memory=6g --shm-size=1g -e SHOTS="${SHOTS:-}" -e FORCE_INSTALL="${FORCE_INSTALL:-}" -e WAITW="${WAITW:-40}" -v "$DEB:/tmp/qb.deb:ro" -v "$OUT:/out" "$IMG" bash -uo pipefail -c '
  [ -z "$FORCE_INSTALL" ] && [ "$(dpkg-deb -f /tmp/qb.deb Version)" = "$(dpkg-query -W -f="\${Version}" quietbyte-office)" ] || { dpkg -i /tmp/qb.deb >/tmp/dpkg.log 2>&1 || { tail -20 /tmp/dpkg.log; exit 1; }; }
  echo "installed: $(dpkg-query -W -f="\${Version}" quietbyte-office)"
  mkdir -p -m 700 /tmp/xdg-run
  (cd /opt/quietbyte-office/graphite-mail && XDG_RUNTIME_DIR=/tmp/xdg-run XDG_CONFIG_HOME=/tmp/cfg HOME=/tmp /opt/quietbyte-office/graphite-core >/tmp/core.log 2>&1 &)
  sleep 2
  shot() {
    name=$1; wait=$2; shift 2
    su tester -c "Xvfb :99 -screen 0 1280x800x24 >/dev/null 2>&1 & XP=\$!; sleep 1; export DISPLAY=:99; cd /tmp;
                  /opt/quietbyte-office/quietbyte-office $* >/tmp/$name.log 2>&1 & sleep $wait; xwd -root -silent > /tmp/$name.xwd;
                  pkill -x DesktopEditors; sleep 2; kill \$XP" || true
    convert /tmp/$name.xwd /out/$name.png 2>/dev/null && echo "shot: $name" || echo "no shot: $name"
  }
  props() {
    command -v xprop >/dev/null || apt-get install -y -qq x11-utils >/dev/null 2>&1
    su tester -c "bash /out/props-inner.sh $*" > /out/props-$1.txt 2>&1 || true
    cat /out/props-$1.txt
  }
  if [ -n "${SHOTS:-}" ]; then for s in $SHOTS; do case $s in
      props) props main;; propswrite) props write --force-use-window --new:word;;
      writetab) shot writetab ${WAITW:-40} --new:word;;
      start) shot start 12;; write) shot write ${WAITW:-40} --force-use-window --new:word;;
      ledger) shot ledger ${WAITW:-40} --force-use-window --new:cell;; post) shot post 12 --open-mail;; esac; done
  else
    shot start 12; shot write 40 --force-use-window --new:word; shot ledger 40 --force-use-window --new:cell; shot post 12 --open-mail
  fi
'
ls -la "$OUT"
