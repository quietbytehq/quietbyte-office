#!/usr/bin/env bash
# QuietByte Office: how long the splash stays and when the start page appears, measured in clean containers with a
# screenshot about every 0.3 s (times in <shots>/<image>-times.txt, frames d01..d32). Based on test-install-deb.sh.
#   scripts/splash-timing.sh dist-pkg/quietbyte-office_<ver>_amd64.deb [ubuntu:26.04 ...]
# Checks: apt installs it with its dependencies, no missing libraries, launchers/icons/service present,
# the editors start and stay up under a virtual display, graphite-core answers /health.
# Log: ~/build-logs/quietbyte-office-installtest-<date>.log. Never retries.
set -euo pipefail
DEB=$(readlink -f "$1"); shift
IMAGES=("${@:-ubuntu:24.04}")
mkdir -p "$HOME/build-logs"
LOG="$HOME/build-logs/quietbyte-office-splashdiag-$(date +%Y%m%d-%H%M).log"
exec > >(tee "$LOG") 2>&1

SHOTS="$HOME/build-logs/splashdiag-shots-$(date +%Y%m%d-%H%M)"; mkdir -p "$SHOTS"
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
                    date +%T.%N > /tmp/times; /opt/quietbyte-office/quietbyte-office >/tmp/shot.log 2>&1 & for n in $(seq -s " " -w 1 32); do sleep 0.2; date +%T.%N >> /tmp/times; xwd -root -silent > /tmp/s\$n.xwd; done" || true
      cp /tmp/times /out/$TAG-times.txt
      for n in $(seq -w 1 32); do convert /tmp/s$n.xwd /out/$TAG-d$n.png 2>/dev/null || true; done
      ls /out | grep "$TAG" || echo "no screenshots"
    fi
  '
  echo "=================== $IMG: ALL CHECKS PASSED"
done
