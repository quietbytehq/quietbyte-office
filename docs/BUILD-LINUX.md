# Building QuietByte Office for Linux

This is how test4 was built and tested. All builds run on the dev VM (Faisal-Dev), never on a laptop.

## Rules

- One build at a time (lock file), at least 9000 MB available memory and 40 GB free disk, 6 jobs, `nice -n 10`.
- Every build is logged to `~/build-logs/quietbyte-office-<date>.log`.
- A failed build is never retried automatically: read the log, fix the cause, then build again.
- Incremental builds only once the first build is done; build folders are not wiped without asking.

## One-time setup

```bash
git clone git@github.com:quietbytehq/quietbyte-office.git ~/projects/quietbyte-office
cd ~/projects/quietbyte-office
scripts/setup.sh      # clones build_tools at v10.0.0.176, applies patches/build_tools, builds the container
```

The build runs in a Docker container (`docker/Dockerfile`, Ubuntu 24.04, official ninja 1.12.1) with the source
tree in `src/` mounted.

## Build the editors

```bash
scripts/build.sh first          # first time: fetches every ONLYOFFICE repo at v10.0.0.176 (hours, ~38 GB)
# apply our patches in order (desktop-apps, then web-apps):
cd src/desktop-apps && for p in ../../patches/desktop-apps/00*.patch; do git apply "$p"; done; cd -
cd src/web-apps && for p in ../../patches/web-apps/00*.patch; do git apply "$p"; done; cd -
scripts/build.sh incremental    # after any change: 15-20 minutes
```

Output: `src/build_tools/out/linux_64/onlyoffice/desktopeditors/`.

## Build Graphite Mail (Mail tab)

```bash
cd ~/projects/graphite-mail-core            # a checkout of quietbytehq/graphite-mail
npm ci && npx vitest run
cd src-tauri && nice -n 10 cargo build --release --bin graphite-core -j 6 && cd ..
cd ~/projects/quietbyte-office
GRAPHITE_MAIL_DIR=~/projects/graphite-mail-core scripts/build-mail-ui.sh   # web UI as "QuietByte Post", suite style
```

## Package and test

```bash
GRAPHITE_MAIL_DIR=~/projects/graphite-mail-core scripts/package-deb.sh 0.1.0~test5
scripts/test-install-deb.sh dist-pkg/quietbyte-office_0.1.0~test5_amd64.deb ubuntu:24.04 ubuntu:26.04
```

`package-deb.sh` works out the dependencies with `dpkg-shlibdeps` (minimum versions only for libc6, libgcc-s1 and
libstdc++6, because the editors are built against an Ubuntu 16.04 sysroot). `test-install-deb.sh` installs the
package in clean containers and checks: no missing libraries, launchers, icons and service present, the mail
service answers, the editors start and keep running on a virtual screen, and it saves screenshots of the splash and
the start screen to `~/build-logs/installtest-shots-<date>/`.

## Our changes

Every change to ONLYOFFICE is a patch in `patches/`, listed with its date in `MODIFICATIONS.md` (required by
ONLYOFFICE's additional terms). Keep ONLYOFFICE notices and logos unchanged.

## Snap

The snap is made from a tested .deb (same build, nothing compiled again):

```bash
scripts/package-deb.sh 0.1.0~test14          # dist-pkg/quietbyte-office_0.1.0~test14_amd64.deb
scripts/build-snap.sh 0.1.0~test14           # dist-pkg/quietbyte-office_0.1.0~test14_amd64.snap (snapcraft, LXD)
scripts/snap-test.sh dist-pkg/quietbyte-office_0.1.0~test14_amd64.snap ~/build-logs/qbo-snaptest
```

- packaging/snap/snapcraft.yaml: strict confinement, core24, GNOME extension; six apps (quietbyte-office, write,
  ledger, deck, proof, post), each with the .deb's menu entry and its launcher options in the command.
- packaging/snap/local/qbo-snap-launch starts the mail service (graphite-core) when it isn't answering (snaps have
  no systemd user services); QuietByte Post keeps its mail inside the snap's folder (~/snap/quietbyte-office).
- After installing: `sudo snap connect quietbyte-office:password-manager-service` (keyring for Post sign-ins), and
  `:removable-media` for documents on USB drives.
- scripts/snap-test.sh installs the snap in a fresh Ubuntu 24.04 LXD container (local image alias qbo-u2404:
  `lxc image copy ubuntu:24.04 local: --alias qbo-u2404`) and checks the Post and Write windows and the mail service.
- Don't run the snap and the .deb on the same computer at the same time: both use port 47610 for the mail service.
