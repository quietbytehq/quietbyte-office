#!/usr/bin/env bash
# QuietByte Office: screenshots of the start screen, a Write and a Ledger window and Post, taken in a container
# on a virtual screen. SHOTS=apps checks which app (dock icon) each window belongs to and that the app quits with its
# last window. Helper for design work; never touches the build folders.
#   qbo-shots.sh <deb> <output folder>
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
cat > "$OUT/apps-inner.sh" <<'INNER'
# QuietByte Office: which app each window belongs to (dock icon), and that the app quits when its last window
# closes. Windows are closed with their own close button, as a user would. Run as the test user.
export LC_ALL=C.UTF-8   # xprop shows the titles as UTF-8, not escaped
Xvfb :97 -screen 0 1600x1000x24 >/dev/null 2>&1 & XP=$!
sleep 1; export DISPLAY=:97; cd /tmp
Q=/opt/quietbyte-office/quietbyte-office
wins() {  # viewable top-level app windows: id class | title
  for w in $(xwininfo -root -children | awk '$1 ~ /^0x/ {print $1}'); do
    xwininfo -id "$w" | grep -q IsViewable || continue
    xwininfo -id "$w" | grep -q "Override Redirect State: yes" && continue
    c=$(xprop -id "$w" WM_CLASS 2>/dev/null | sed -n 's/.*= "\([^"]*\)".*/\1/p')
    t=$(xprop -id "$w" _NET_WM_NAME 2>/dev/null | sed -n 's/.*= "\(.*\)"$/\1/p')
    [ -n "$c" ] && echo "$w $c | $t"
  done
}
closebtn() {  # raise the window and click its close button (top right corner of the title bar)
  xdotool windowraise "$1"; sleep 1
  set -- $(xwininfo -id "$1" | awk '/Absolute upper-left X/{x=$4} /Absolute upper-left Y/{y=$4} /Width:/{w=$2} END{print x, y, w}')
  xdotool mousemove $(( $1 + $3 - 14 )) $(( $2 + 14 )) click 1
}
running() { pgrep -x DesktopEditors >/dev/null && echo yes || echo no; }
shot() { xwd -root -silent > /tmp/$1.xwd && convert /tmp/$1.xwd /tmp/$1.png; }   # copied to /out afterwards
fail=0; check() { if eval "$2"; then echo "PASS: $1"; else echo "FAIL: $1"; fail=1; fi; }
first() { awk -v c="$1" '$2==c {print $1; exit}' "$2"; }

echo "== A: the Post launcher on its own"
$Q --open-mail >/tmp/apps-a.log 2>&1 &
sleep 18; wins | tee /tmp/a.txt; shot apps-post-only
check "only a Post window is open" '[ "$(awk "{print \$2}" /tmp/a.txt | sort -u | tr "\n" " ")" = "quietbyte-post " ]'
check "Post window title is QuietByte Post" 'grep -q "quietbyte-post | QuietByte Post$" /tmp/a.txt'
closebtn "$(first quietbyte-post /tmp/a.txt)"; sleep 10
check "closing Post (the only window) quits the app" '[ "$(running)" = no ]'
pkill -x DesktopEditors; sleep 2

echo "== B: QuietByte Office, Write, Ledger, Deck and Post at once"
$Q >/tmp/apps-b.log 2>&1 &
sleep 14
for a in word cell slide; do $Q --force-use-window --new:$a >/dev/null 2>&1 & sleep 22; done
$Q --open-mail >/dev/null 2>&1 & sleep 12
$Q --open-mail >/dev/null 2>&1 & sleep 6     # a second launch brings the same Post window to the front
wins | tee /tmp/b.txt; shot apps-all
for c in quietbyte-office quietbyte-write quietbyte-ledger quietbyte-deck; do check "a $c window" "grep -q ' $c | ' /tmp/b.txt"; done
check "exactly one Post window" '[ "$(grep -c " quietbyte-post | " /tmp/b.txt)" = 1 ]'
check "Write window title ends in QuietByte Write" 'grep -q "quietbyte-write | .* — QuietByte Write$" /tmp/b.txt'
check "Ledger window title ends in QuietByte Ledger" 'grep -q "quietbyte-ledger | .* — QuietByte Ledger$" /tmp/b.txt'

echo "== C: closing the QuietByte Office window, then the editors, then Post"
closebtn "$(first quietbyte-office /tmp/b.txt)"; sleep 6
wins | tee /tmp/c.txt
check "QuietByte Office window closed, Post and Write stay" '! grep -q " quietbyte-office | " /tmp/c.txt && grep -q " quietbyte-post | " /tmp/c.txt && grep -q " quietbyte-write | " /tmp/c.txt'
for c in quietbyte-write quietbyte-ledger quietbyte-deck; do W=$(first $c /tmp/c.txt); [ -n "$W" ] && { closebtn "$W"; sleep 5; }; done
wins | tee /tmp/c2.txt
check "with the editors closed, Post is still open" 'grep -q " quietbyte-post | " /tmp/c2.txt && [ "$(running)" = yes ]'
closebtn "$(first quietbyte-post /tmp/c2.txt)"; sleep 10
check "closing the last window (Post) quits the app" '[ "$(running)" = no ]'
pkill -x DesktopEditors; sleep 1; kill $XP
echo "apps check: $([ $fail = 0 ] && echo ALL PASSED || echo FAILED)"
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
  apps() {
    command -v xdotool >/dev/null && command -v xprop >/dev/null || apt-get install -y -qq xdotool x11-utils >/dev/null 2>&1
    su tester -c "bash /out/apps-inner.sh" > /out/apps.txt 2>&1 || true
    cp /tmp/apps-*.png /out/ 2>/dev/null || true
    cat /out/apps.txt
  }
  props() {
    command -v xprop >/dev/null || apt-get install -y -qq x11-utils >/dev/null 2>&1
    su tester -c "bash /out/props-inner.sh $*" > /out/props-$1.txt 2>&1 || true
    cat /out/props-$1.txt
  }
  if [ -n "${SHOTS:-}" ]; then for s in $SHOTS; do case $s in
      apps) apps;; props) props main;; propswrite) props write --force-use-window --new:word;;
      writetab) shot writetab ${WAITW:-40} --new:word;;
      start) shot start 12;; write) shot write ${WAITW:-40} --force-use-window --new:word;;
      ledger) shot ledger ${WAITW:-40} --force-use-window --new:cell;; post) shot post 12 --open-mail;; esac; done
  else
    shot start 12; shot write 40 --force-use-window --new:word; shot ledger 40 --force-use-window --new:cell; shot post 12 --open-mail
  fi
'
ls -la "$OUT"
