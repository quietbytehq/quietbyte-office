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
