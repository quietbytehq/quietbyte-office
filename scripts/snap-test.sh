#!/usr/bin/env bash
# QuietByte Office: install a snap in a fresh Ubuntu 24.04 LXD container and check it on a virtual screen:
# the Post launcher alone, then Write next to it; window classes and titles, and the mail service answering.
#   snap-test.sh <snap file> <output folder>
set -uo pipefail
SNAPF=$(readlink -f "$1"); OUT=$(readlink -f "$2"); mkdir -p "$OUT"; C=qbo-snaptest
# A local copy of the Ubuntu 24.04 cloud image (lxc image copy ubuntu:24.04 local: --alias qbo-u2404), so a test
# never waits on a download.
export LXC_PROJECT=default
lxc() { command lxc --project "$LXC_PROJECT" "$@"; }
IMG=${QB_IMG:-qbo-u2404}
lxc delete -f "$C" >/dev/null 2>&1 || true
timeout 300 "$(type -P lxc)" launch "$IMG" "$C" --project "$LXC_PROJECT" -c limits.cpu=4 -c limits.memory=6GiB >/dev/null || { echo "STOP: launch failed"; exit 1; }
sleep 5; lxc exec "$C" -- cloud-init status --wait >/dev/null 2>&1
lxc exec "$C" -- bash -c 'command -v snap >/dev/null || { export DEBIAN_FRONTEND=noninteractive; apt-get update -qq; apt-get install -y -qq snapd squashfuse >/dev/null 2>&1; }; snap wait system seed.loaded; snap version | head -2'
lxc exec "$C" -- bash -c 'id ubuntu >/dev/null 2>&1 || useradd -m -s /bin/bash ubuntu'
lxc file push "$SNAPF" "$C/root/qbo.snap"
lxc exec "$C" -- bash -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && apt-get install -y -qq xvfb x11-utils x11-apps xdotool imagemagick >/dev/null 2>&1; echo "apt: $?"'
lxc exec "$C" -- snap install --dangerous /root/qbo.snap
lxc exec "$C" -- snap connections quietbyte-office | awk 'NR==1 || $3 != "-"' | head -30
cat > /tmp/qbo-snap-inner.sh <<'INNER'
export LC_ALL=C.UTF-8
Xvfb :95 -screen 0 1600x1000x24 >/dev/null 2>&1 & XP=$!; sleep 1; export DISPLAY=:95; cd ~
wins() { for w in $(xwininfo -root -children | awk '$1 ~ /^0x/ {print $1}'); do
  xwininfo -id "$w" | grep -q IsViewable || continue; xwininfo -id "$w" | grep -q "Override Redirect State: yes" && continue
  c=$(xprop -id "$w" WM_CLASS 2>/dev/null | sed -n 's/.*= "\([^"]*\)".*/\1/p'); t=$(xprop -id "$w" _NET_WM_NAME 2>/dev/null | sed -n 's/.*= "\(.*\)"$/\1/p')
  [ -n "$c" ] && echo "$w $c | $t"; done; }
fail=0; check() { if eval "$2"; then echo "PASS: $1"; else echo "FAIL: $1"; fail=1; fi; }
snap run quietbyte-office.post >/tmp/post.log 2>&1 &
sleep 30; wins | tee /tmp/a.txt; xwd -root -silent | convert xwd:- /tmp/snap-post.png
check "Post window from the snap" 'grep -q "quietbyte-post | QuietByte Post" /tmp/a.txt'
check "mail service answers" '(exec 3<>/dev/tcp/127.0.0.1/47610) 2>/dev/null'
snap run quietbyte-office.write >/tmp/write.log 2>&1 &
sleep 35; wins | tee /tmp/b.txt; xwd -root -silent | convert xwd:- /tmp/snap-write.png
check "Write window from the snap" 'grep -q "quietbyte-write | .* — QuietByte Write" /tmp/b.txt'
check "still one Post window" '[ "$(grep -c " quietbyte-post | " /tmp/b.txt)" = 1 ]'
ls ~/snap/quietbyte-office/common/ 2>/dev/null; tail -3 ~/snap/quietbyte-office/common/graphite-core.log 2>/dev/null
pkill -f DesktopEditors; sleep 2; kill $XP
echo "snap check: $([ $fail = 0 ] && echo ALL PASSED || echo FAILED)"
INNER
lxc file push /tmp/qbo-snap-inner.sh "$C/home/ubuntu/inner.sh"
lxc exec "$C" -- su - ubuntu -c "bash ~/inner.sh" 2>&1 | grep -v "^$"
lxc exec "$C" -- bash -c 'tail -5 /tmp/post.log; tail -5 /tmp/write.log' 2>/dev/null | sed 's/^/log: /'
for f in snap-post.png snap-write.png; do lxc file pull "$C/tmp/$f" "$OUT/$f" 2>/dev/null; done
lxc delete -f "$C" >/dev/null 2>&1
ls -la "$OUT"
