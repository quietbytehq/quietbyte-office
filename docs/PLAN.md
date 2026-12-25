# QuietByte Office: project plan

**Goal:** one desktop app with the full ONLYOFFICE suite (Documents, Spreadsheets,
Presentations, PDF and forms) plus a **Mail tab** (Graphite Mail) in the same window.
Linux first, Windows second.

**Project lead / PM:** Claude (claude.ai chat). Faisal approves merges, releases and
anything that changes shared infrastructure.

## How it fits together

```
QuietByte Office  =  fork of ONLYOFFICE desktop-apps (AGPL v3)
   ├─ Doc / Sheet / Slide / PDF tabs        (upstream, unchanged)
   ├─ Start page (SolidJS)                   + "Mail" tile, + QuietByte branding
   ├─ providers/graphite/config.json         Mail registered like a cloud provider
   └─ Mail tab  → http://127.0.0.1:47610/    Graphite web UI served by graphite-core
graphite-core   =  Graphite's Rust backend as a local service (Apache 2.0)
                   HTTP + SSE API per CONTRACT.md
```

Licensing: the combined app is AGPL v3. Graphite stays Apache 2.0 (Apache → AGPL is
allowed). ONLYOFFICE logo/notices stay in the editors; product is "QuietByte Office,
editors powered by ONLYOFFICE".

## Team and ownership

| Agent | Where it works | Owns | Never touches |
|---|---|---|---|
| Claude Code | dev VM faisal-dev (`~/projects/quietbyte-office`) | ONLYOFFICE fork, Mail tab, start page, integration, final merge | Graphite repo except reviewing PRs |
| Codex | `quietbytehq/graphite-mail`, branch `core-service` | `graphite-core` service + `bridge.ts` shim + tests | The ONLYOFFICE fork, the build container |
| Muse | `quietbytehq/quietbyte-office-packaging` (new repo) | .deb metapackage, Windows installer script, .desktop files, icons, docs, test checklists | Any application source code |

Rules:
1. CONTRACT.md is the only interface between Codex's and Claude Code's work. Changes go through Claude.
2. One owner per repo/branch. All changes come in as pull requests; Faisal merges.
3. Only Claude (lead) runs builds on the dev VM, under Faisal's VM build rules. Nobody else builds there.
4. If an agent's output breaks another's work, the finder writes a paste-ready fix prompt for the owner; Claude relays it.

## Phases

| # | Phase | Owner | Depends on | Estimate | Done when |
|---|---|---|---|---|---|
| 0 | Contract + briefs | Claude | — | done | This folder exists |
| 1 | Spike: build desktop-apps from source; prove a local page opens as a tab | Claude Code | 0 | 1 week | Screenshot of a localhost page in an ONLYOFFICE tab, build steps written down |
| 2 | `graphite-core` + `bridge.ts` | Codex | 0 | 1–2 weeks | Graphite UI works in a plain browser at 127.0.0.1:47610 with real mail; standalone Tauri app still works |
| 3 | Packaging skeleton | Muse | 0 | 1 week (parallel) | .deb metapackage + .desktop files install cleanly on Ubuntu |
| 4 | Mail tab + start-page tile | Claude Code | 1, 2 | 1–2 weeks | Mail opens as a tab from the start page |
| 5 | Integration: attachments open as sibling tabs, "Send by email" from editors, shared theme | Claude Code (+Codex for core side) | 4 | 2–3 weeks | Round trip email → edit → reply works in one window |
| 6 | Windows build + installer, release v0.1 | Claude Code + Muse | 5 | 1–2 weeks | Installers on GitHub releases |

Target: v0.1 in about 4–6 weeks of part-time work.

## Open questions (Phase 1 answers these)

- Can a `providers/` entry point at `http://127.0.0.1:47610` and open it as a full tab, or
  does the Mail tab need a small change in the native shell?
- How long the first build takes and its real disk and RAM peak on faisal-dev.
- Can the start page (SolidJS, `common/loginpage`) be built and swapped in without a full native rebuild?

## Status log

- 2026-12-19 11:05 PKT: Phase 2 DONE. graphite-core + browser bridge merged into quietbytehq/graphite-mail (PR #26, by Codex, reviewed by Claude). Verified by Faisal on his laptop with his real account (sign-in, mail, send, attachments, calendar) at http://127.0.0.1:47610. Packaging skeleton (Phase 3, Muse) committed. Next: Milestone 2 = OnlyOffice build on the laptop + Mail tab via the provider route.

- 2026-12-19 01:25 PKT: Milestone 1b DONE. First full ONLYOFFICE Desktop build (v10.0.0.176) succeeded on faisal-dev in Docker after build_tools patches 0002+0003 and the official ninja 1.12.1. Output: src/build_tools/out/linux_64/onlyoffice/desktopeditors (1.8 GB). src/ = 38 GB. V8 + core compile took about 1h20m at 6 jobs.

- 2026-12-18: Milestone 0 done (build docs, licence, VM check). Decisions: build in Docker (ubuntu:24.04) on faisal-dev, pinned to ONLYOFFICE v10.0.0.176, 6 jobs, later builds with --update=0 --clean=0.
- 2026-12-14: Graphite confirmed Tauri 2 + React (web UI), Apache 2.0, 75 backend commands, 4 events.
  ONLYOFFICE start page confirmed SolidJS with data-driven `providers/*.json`. Web route chosen.

### 2026-12-23 09:55 PKT: Post launcher works
- `DesktopEditors --open-mail` (patch 0004) opens OnlyOffice straight into a Mail tab (Graphite Mail via graphite-core), tested by Faisal on his laptop. No "connect to cloud" clicks.
- Follow-ups: hide the Graphite Mail window buttons (min/max/close circles) when it runs inside the editors; first .deb test package.

### 2026-12-23 10:05 PKT: first test .deb
- `scripts/package-deb.sh` (dpkg-deb, no sudo) built `quietbyte-office_0.1.0~test1_amd64.deb`, 719 MB, sha256 16ded115...501a.
- Contents: editors in /opt/quietbyte-office, launcher wrapper (QT_QPA_PLATFORM=xcb), graphite-core + Graphite Mail UI, QuietByte Post provider, five launchers + icons, graphite-core systemd user service (config in ~/.config/quietbyte-office).
- Graphite Mail PR branch `hide-window-controls-in-core` (cdaab31): hides the window buttons in Graphite Core mode; 147 tests pass. Waiting for Faisal to open/merge the PR.
- Known gaps: mailto: links not yet passed to Mail; Depends list minimal; Windows installer not started.

### 2026-12-23 10:17 PKT: test2 .deb works end to end
- test1: launchers failed (system Qt 5.15 libQt5XcbQpa picked up by the bundled xcb plugin). Fixed in the wrapper with LD_LIBRARY_PATH (1f10887).
- `quietbyte-office_0.1.0~test2_amd64.deb` installed on Faisal's laptop: all five launchers (Write, Ledger, Deck, Proof, Post) open correctly; Post opens the mailbox.

### 2026-12-23 overnight job (19:00-20:30 PKT)
- **Graphite Mail security** (branch `security-deps-2026-12`, a3aeda8): npm audit 8 -> 0 (DOMPurify 3.5.2 pinned,
  vite, ws; vitest 5, jsdom 31 for tests); cargo audit 19 -> 0 (lettre 0.11.26 with 11 fixes, rusqlite 0.44,
  cookie, serde_json, url, rustls-webpki, webpki-root-certs). 145 JS tests + 109 Rust tests pass.
- **Email links** (patch 0005, b45f92b + Graphite Mail branch `core-mailto-from-url`, e202ff8): a `mailto:` argument
  opens the Mail tab at `/?mailto=`; an open Mail tab is reused; the address is checked like links.rs. Unit tests pass;
  end-to-end click test on a real desktop still to do.
- **Installer test3** (`dist-pkg/quietbyte-office_0.1.0~test3_amd64.deb`, 719 MB, sha256 3a75d36e...f4b1):
  Depends worked out by dpkg-shlibdeps (version floors only for libc6 >= 2.39, libgcc-s1, libstdc++6).
  First try did not install on 24.04 (libsm6/libxcomposite1 floors from the 26.04 build host); fixed in the script and
  repackaged. `scripts/test-install-deb.sh` passed on clean **ubuntu:24.04** and **ubuntu:26.04**: installs, 0 missing
  libraries, launchers/icons/service present, graphite-core /health OK, editors run under Xvfb.
  test3 contains graphite-core from the local merge of the three Graphite Mail branches (before the rusqlite update).
- **Name check**: docs/NAME-CHECK.md. Ledger and Proof are the riskiest names.
- Waiting for Faisal: merge the three Graphite Mail PRs; install test3 in the office; set Post as the mailto handler.

### 2026-12-23 22:40 PKT: test4
- `quietbyte-office_0.1.0~test4_amd64.deb` (719 MB, sha256 3144beaf...5565): patch 0006 (splash B with moving
  stripe and live version, About notice for the modified version, launcher options passed to a running app),
  QuietByte Office suite icon + launcher, Graphite Mail qbo-integration (hide window buttons, security: npm 0 /
  cargo 0, ?mailto=), graphite-core with rusqlite 0.44.
- Install test passed on clean ubuntu:24.04 and ubuntu:26.04; screenshots under Xvfb show the splash
  ("Version 0.1.0 test4", stripe moving), then the start page.
- Small polish idea: the splash closes as soon as the main window appears, while the start page is still white
  for about a second; could stay until the start page has loaded.

### 2026-12-24 daytime job (laptop offline; done in the cloud workspace)
- **Mail tab named QuietByte Post** (Faisal's choice). Graphite Mail PR #31 (`app-name-build-option`) lets a build set
  the app name and logo (`VITE_APP_NAME`, `VITE_APP_LOGO`); the default stays "Graphite Mail". Here:
  `scripts/build-mail-ui.sh` builds the Mail UI as QuietByte Post, and `package-deb.sh` ships the Post icon and warns
  if the UI wasn't built that way.
- **Splash waits for the start page** (patch 0007): stays until the first page has loaded (at least 1.2 s; at most 4 s
  after the window appears or 10 s in total). Compiles cleanly; timing checked on a virtual screen. Not yet in a .deb.
- **Windows groundwork**: .ico icons for all six launchers, finished Inno Setup script, docs/BUILD-WINDOWS.md and
  scripts/windows/build.ps1 (same rules as Linux: memory/disk checks, 6 jobs, low priority, log, no retry). Patches
  0004-0006 apply cleanly to a fresh v10.0.0.176 checkout, so they can be used for Windows as they are.
  Graphite Mail PR #32 builds graphite-core for Windows and Linux on GitHub Actions.
- **Docs**: new README, docs/USER-GUIDE.md, docs/BUILD-LINUX.md, docs/RELEASE-NOTES-1.0.md (draft).
- Graphite Mail PRs opened: #28 security, #29 hide window buttons, #30 mailto, #31 app name, #32 CI builds.
- Next: merge the PRs; build test5 on the VM (patch 0007 + QuietByte Post UI); Windows build on a Windows VM.

### 2026-12-24 07:00-08:00 PKT: test5 built on the dev VM
- Today's commits pushed to GitHub through the VM. Graphite Mail `app-name-build-option` merged into the VM's
  qbo-integration (one import-line conflict in Mailbox.tsx, both kept; tsc clean, 156 tests pass); Mail UI built
  as QuietByte Post.
- Incremental build (exit 0, ~12-14 min each), then `quietbyte-office_0.1.0~test5_amd64.deb` (719 MB,
  sha256 30f335ad...6ed8), on the VM in dist-pkg/. Install test passed on clean ubuntu:24.04 and ubuntu:26.04.
- Splash timing, measured with a screenshot every ~0.3 s on a virtual screen: ONLYOFFICE reports "ready" at about
  0.5 s but the start page is drawn only at ~2.1-2.4 s. First 0007 closed the splash at ~1.3 s; with +1 s after
  ready it closes at ~1.6 s, so a short half-drawn window remains on the (slow, software-rendered) test screen.
  Next: look at test5 on a real laptop before tuning further (e.g. longer wait after ready, or a real "page drawn" signal).

### 2026-12-24 10:00-12:00 PKT: own wordmarks, Post in the suite look (test6, test7)
- Faisal: make Post look like the ONLYOFFICE apps (only in QuietByte Post, standalone Graphite Mail unchanged) and
  replace the ONLYOFFICE logo at the top left with the app's name and icon.
- Licence: the ONLYOFFICE 10 additional terms we build from ask for notices (kept: About screen, splash, MODIFICATIONS.md)
  and give no trademark licence; their trademark policy asks modified versions to use their own branding. So the
  logo is replaced, the credit stays.
- Patch 0008 + web-apps 0001: "QuietByte Office" + fan on the home button; each editor's header shows its own icon and
  name (QuietByte Write/Ledger/Deck/Proof), light and dark variants, not a link. Patch 0009: wider home button
  (112 -> 140 px) and the mail tab titled "QuietByte Post".
- Graphite Mail PR #33 (suite style, `VITE_APP_STYLE=suite`): flat panels, editors-style ribbon tabs, grey line icons,
  colours from the start screen, Open Sans bundled; light/dark follows the editors' theme
  (window.RendererProcessVariable.theme). 162 tests pass on qbo-integration, npm audit 0.
- test6 (c2e37dd7...) and test7 (47a6b157...): install tests pass on clean 24.04 and 26.04 (test6; test7 running).
  Editors never finish loading in the test container, so the editor-header wordmark is checked in the compiled CSS
  and needs a look on a real laptop.
- Open: Mail tab still shows the generic globe tab icon (shared by all cloud portals).

### 2026-12-24 night: Graphite Mail 1.13 in Post, test8
- Graphite Mail 1.13.0 (PR #34, office workspace, Dark/Light, send later, attachments open in Write/Ledger/Deck/Proof)
  checked: tsc clean, 160 web + 104 Rust tests pass. It did not have #28-#32, so `npm audit` showed 8 issues (3
  critical, incl. DOMPurify) and the QuietByte pieces were missing.
- Ported onto 1.13.0 and force-pushed: #28 security (npm audit 0, cargo audit 0 vulnerabilities / 14 allowed
  warnings), #29 window buttons, #30 mailto (compose tab), #31 name/logo (now based on #30), #32 CI. #33 closed;
  #35 new: light/dark follows the office suite. #36 new (on #32): graphite-core without a console on Windows,
  attachments open in the suite on Windows; its CI built and start-checked it on Windows and Linux.
- VM integration branch qbo-integration-113 (main + #28 #29 #30/#31 #35): 176 web tests, 104 Rust tests, graphite-core
  release build OK.
- Patches 0010 (splash waits for the start page's "drawn" signal), 0011 (Post icon on the mail tab), 0012 (QuietByte
  Office as display name/title). Launcher sets RESOURCE_NAME=quietbyte-office and quietbyte-office.desktop has
  StartupWMClass, so docks show QuietByte Office (checked with xprop: WM_CLASS "quietbyte-office").
  AppStream metadata added (validated).
- test8 (sha256 d5598fcc...): install tests pass on clean 24.04 and 26.04. Editors load in the test container only
  with --shm-size=1g (Docker's 64 MB /dev/shm left them on the loading skeleton); the helper now uses it.
- Splash on the virtual screen: the page's "drawn" signal arrives ~1 s before the software-rendered screen shows
  it, so a short blank/spinner window remains there; to check on a real laptop.

### 2026-12-25: own dock icon per app, Post window (test9-test11)
- test9/test10: app name and icon at the top left of every editor window (web-apps 0002, fixed width 136 px);
  patch 0013 makes the native title bar leave room for it (test9 had hidden Undo/Redo/More). Dark email text fixed in
  Graphite Mail PR #37 (CEF painted the page white outside the root filter). test10 checked by Faisal: all working.
- Faisal: all apps showed under one dock icon; each should have its own, while the QuietByte Office icon keeps
  everything in one tabbed window (LibreOffice + ONLYOFFICE). Post gets its own window too.
- Patch 0014: per-window WM_CLASS / title / icon (qbwindowid.h) and StartupWMClass in the launchers; Post opens in a
  presenter-type window of its own; the app keeps running for it and quits when it is the last window.
- test11 (sha256 73ee630d...): screenshots.sh SHOTS=apps (opens and closes the windows with their own close buttons
  on a virtual screen): all checks pass - one Post window, Write/Ledger/Deck/Post/Office classes and titles, closing
  the Office window keeps the others, closing the last window quits.
- Graphite PRs #28-#37 checked in the planned order: they merge cleanly; tsc clean, 178 tests pass on the result.
  Waiting for Faisal to merge.
- Send by email (Phase 5): web-apps 0003 (File menu item, desktop + local files), patch 0015 (qb:send-by-email,
  --qb-attach, Post window takes requests after # without reloading), Graphite branch send-by-email (takeHostCompose:
  ?/#mailto=&attach=, attach only inside the host; 11 new tests, 189 in all) - PR after #28-#37 are merged; on the VM
  for now as a commit on qbo-integration-113.
- test12 (sha256 0a0b4717...): SHOTS=apps all pass again; SHOTS=sendmail: --qb-attach opens only the Post window,
  File > Send by email is in the menu, and on a never-saved document it asks to save first. The message with the
  attachment itself needs a signed-in account (not in the test container): to check on the laptop.
- Found while making the snap: a document opened through Write/Ledger/Deck/Proof (double-click) came with an extra
  blank document (--force-use-window adds --new:word unless an argument starts with --edit/--view/--review/--new;
  Write's Exec also has --new:word). Fixed in the launcher (drops --new:<type> when there is a file) and patch 0016
  (a plain path counts as a file). test13 = launcher only (still two windows), test14 = both: one window.
- test14 (sha256 9c2e000a...): open-file check one window, SHOTS=apps all pass, install tests 24.04/26.04.
- Snap (Phase 6 extra): packaging/snap, scripts/build-snap.sh, scripts/snap-test.sh. quietbyte-office_0.1.0~test14
  snap (743 MB): installs in a clean 24.04 container, all plugs auto-connect except password-manager-service and
  removable-media; Post window, mail service started by the launcher, Write window - all pass. Not uploaded: the
  store name "quietbyte-office" has to be registered and the upload done by Faisal (snapcraft login).
- Open: DesktopEditors crashes (SIGSEGV, exit 139) when it gets SIGTERM (as at logout with windows open); closing
  windows quits cleanly. Same in the .deb; check whether upstream ONLYOFFICE 10 does it too.
