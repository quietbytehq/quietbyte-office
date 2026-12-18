# Brief: Phase 1 spike (Claude Code)

You are working on **QuietByte Office**: a fork of the ONLYOFFICE desktop app that adds a
Mail tab (Graphite Mail). Read `PLAN.md` and `CONTRACT.md` in this folder first.
Your job this week is a **spike**: answer the open questions, don't build features.

## Tasks

1. **Build ONLYOFFICE Desktop Editors from source** on the dev VM with `scripts/build.sh first` (desktop module, Linux x64).
   Write every step, flag and problem to `docs/BUILD.md`.
2. **Start page only:** check whether `desktop-apps/common/loginpage` (SolidJS, Vite,
   single-file bundle) can be rebuilt with `npm run build:all` and swapped into an
   installed/built app without a full native rebuild. Document how.
3. **Provider test:** add `common/loginpage/providers/graphite/config.json` modelled on
   `providers/seafile/config.json`, pointing at a tiny test server on `127.0.0.1:47610`
   (serve a static "Hello from Mail" page plus `/health`). Find out whether connecting
   to it opens the page **as a full tab** in the editor window. Read
   `src/services/portals.js` and `src/routes/clouds/` to understand the flow.
4. If the provider route can't give a proper tab, find the smallest change in the native
   shell (Qt/C++, `desktop-apps/win-linux`) that opens a URL in a new tab, and describe it.
   Don't implement it yet.

## Build rules (mandatory): dev VM faisal-dev

- VM 172.16.0.215 (`ssh dev` in the office, `ssh -J ssh-jump faisal@172.16.0.215` from home), user faisal, key only.
- Work only in `~/projects/quietbyte-office`. Builds run in the `qb-build` Docker container via `scripts/build.sh`.
- Before a build: `free -m` >= 9000 MB available, `df -h /` >= 40 GB free (build.sh checks both).
- One build at a time, at most 6 jobs, `nice -n 10`, log to `~/build-logs/quietbyte-office-<date>.log`.
- **On failure never auto-retry**: stop, report the exact error, wait for Faisal's decision.
- Incremental only: after the first build always `scripts/build.sh incremental` (`--update=0 --clean=0`).
- No sudo on the VM: give Faisal the exact command instead.

## Deliverable (report back)

A short report with: build result + time + peak memory, answers to the three open
questions in PLAN.md, a screenshot of the localhost page inside an ONLYOFFICE tab (or
the reason it didn't work), and your recommended approach for Phase 4.
