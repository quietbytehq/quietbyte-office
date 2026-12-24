#!/usr/bin/env bash
# QuietByte Office: install a .deb in a clean Ubuntu container and check that it really runs.
#   scripts/test-install-deb.sh dist-pkg/quietbyte-office_<ver>_amd64.deb [ubuntu:24.04 ...]
# Checks: apt installs it with its dependencies, no missing libraries, launchers/icons/service present,
# the editors start and stay up under a virtual display, a Write window finishes loading, graphite-core answers
# /health. The container gets 1 GB of
# shared memory: with Docker's default 64 MB the editors never get past their loading screen.
# Log: ~/build-logs/quietbyte-office-installtest-<date>.log. Never retries.
set -euo pipefail
DEB=$(readlink -f "$1"); shift
IMAGES=("${@:-ubuntu:24.04}")
mkdir -p "$HOME/build-logs"
LOG="$HOME/build-logs/quietbyte-office-installtest-$(date +%Y%m%d-%H%M).log"
exec > >(tee "$LOG") 2>&1

SHOTS="$HOME/build-logs/installtest-shots-$(date +%Y%m%d-%H%M)"; mkdir -p "$SHOTS"
for IMG in "${IMAGES[@]}"; do
  echo "=================== $IMG"
  TAG=${IMG//[:\/]/-}
  docker run --rm --cpus=4 --memory=6g --shm-size=1g -e TAG="$TAG" -v "$SHOTS:/out" -v "$DEB:/tmp/qb.deb:ro" "$IMG" bash -euo pipefail -c '
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    echo "== apt install"
    apt-get install -y -qq /tmp/qb.deb >/tmp/apt.log 2>&1 || { tail -30 /tmp/apt.log; exit 1; }
    dpkg -s quietbyte-office | grep -E "^(Status|Version)"
    echo "== missing libraries"
    miss=0
    for f in /opt/quietbyte-office/DesktopEditors /opt/quietbyte-office/graphite-core /opt/quietbyte-office/editors_helper; do
      [ -e "$f" ] || continue
      n=$(LD_LIBRARY_PATH=/opt/quietbyte-office ldd "$f" | grep -c "not found" || true); echo "$f: $n missing"; miss=$((miss+n))
    done
    p=/opt/quietbyte-office/platforms/libqxcb.so
    n=$(LD_LIBRARY_PATH=/opt/quietbyte-office ldd "$p" | grep -c "not found" || true); echo "$p: $n missing"; miss=$((miss+n))
    [ "$miss" -eq 0 ] || { echo "FAIL: missing libraries"; exit 1; }
    echo "== files"
    ls /usr/share/applications/quietbyte-*.desktop /usr/share/icons/hicolor/scalable/apps/quietbyte-*.svg /usr/lib/systemd/user/graphite-core.service
    test -L /etc/systemd/user/default.target.wants/graphite-core.service && echo "service enabled for all users"
    if [ -e /opt/quietbyte-office/quietbyte/splash.png ]; then echo "splash: $(cat /opt/quietbyte-office/quietbyte/version)"; fi
    echo "== graphite-core /health"
    apt-get install -y -qq curl >/dev/null 2>&1
    mkdir -p -m 700 /tmp/xdg-run  # a desktop session (and systemd --user) always sets XDG_RUNTIME_DIR
    (cd /opt/quietbyte-office/graphite-mail && XDG_RUNTIME_DIR=/tmp/xdg-run XDG_CONFIG_HOME=/tmp/cfg HOME=/tmp /opt/quietbyte-office/graphite-core >/tmp/core.log 2>&1 &)
    ok=0; for i in $(seq 1 20); do curl -fsS http://127.0.0.1:47610/health 2>/dev/null && { ok=1; break; }; sleep 0.5; done; echo
    [ $ok -eq 1 ] || { echo "FAIL: graphite-core did not answer"; tail -20 /tmp/core.log; exit 1; }
    curl -fsS -o /dev/null -w "Mail page: HTTP %{http_code}\n" http://127.0.0.1:47610/
    echo "== editors start under a virtual display"
    apt-get install -y -qq xvfb xauth >/dev/null 2>&1
    useradd -m tester
    su tester -c "cd /tmp && xvfb-run -a -s \"-screen 0 1280x800x24\" timeout 25 /opt/quietbyte-office/quietbyte-office --force-use-window --new:word >/tmp/ed.log 2>&1; echo exit=\$? >> /tmp/ed.log" || true
    tail -3 /tmp/ed.log
    if grep -q "exit=124" /tmp/ed.log; then echo "PASS: editors still running after 25 s (stopped by timeout)";
    else echo "FAIL: editors exited early"; grep -iE "error|cannot|could not" /tmp/ed.log | head -10; exit 1; fi
    echo "== screenshots"
    apt-get install -y -qq x11-apps imagemagick >/dev/null 2>&1 || true
    if command -v xwd >/dev/null && command -v convert >/dev/null; then
      su tester -c "Xvfb :99 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 1; export DISPLAY=:99; cd /tmp;
                    /opt/quietbyte-office/quietbyte-office >/tmp/shot.log 2>&1 & sleep 0.6; xwd -root -silent > /tmp/s1.xwd;
                    sleep 0.9; xwd -root -silent > /tmp/s2.xwd; sleep 7; xwd -root -silent > /tmp/s3.xwd" || true
      for n in 1 2 3; do convert /tmp/s$n.xwd /out/$TAG-shot$n.png 2>/dev/null || true; done
      ls /out | grep "$TAG" || echo "no screenshots"
      echo "== a Write window finishes loading"
      pkill -x DesktopEditors || true; sleep 2
      su tester -c "Xvfb :97 -screen 0 1280x800x24 >/dev/null 2>&1 & XP=\$!; sleep 1; export DISPLAY=:97; cd /tmp;
                    /opt/quietbyte-office/quietbyte-office --force-use-window --new:word >/tmp/w.log 2>&1 & sleep 60;
                    xwd -root -silent > /tmp/w.xwd; pkill -x DesktopEditors; sleep 2; kill \$XP" || true
      convert /tmp/w.xwd /out/$TAG-write.png 2>/dev/null || true
      colours=$(convert /tmp/w.xwd -format %k info: 2>/dev/null || echo 0)
      # the loading skeleton has about 40 colours, a loaded editor about 2000
      if [ "${colours:-0}" -gt 400 ]; then echo "PASS: a Write window loaded ($colours colours on screen)";
      else echo "FAIL: the Write window did not finish loading in 60 s ($colours colours on screen)"; exit 1; fi
    fi
  '
  echo "=================== $IMG: ALL CHECKS PASSED"
done
