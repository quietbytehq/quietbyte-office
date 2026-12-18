# Brief: Phase 3, packaging and docs (Muse)

Project: **QuietByte Office**, a desktop office suite = a fork of ONLYOFFICE Desktop
Editors (documents, spreadsheets, presentations, PDF) plus a Mail tab powered by
Graphite Mail. Publisher: Quiet Byte (GitHub `quietbytehq`). License of the suite: AGPL v3.

You own a new repository, `quietbytehq/quietbyte-office-packaging`. You write packaging
files and documentation only, no application source code.

## Tasks

1. **Debian/Ubuntu package skeleton** (`debian/`): package `quietbyte-office` that installs
   the app to `/opt/quietbyte-office/`, plus a `graphite-core` user service
   (`systemd --user` unit) that starts on login and listens on 127.0.0.1:47610.
   Use placeholder paths for the binaries; they will come from the build later.
2. **Desktop integration:** five `.desktop` files (QuietByte Documents, Spreadsheets,
   Presentations, PDF, Mail) that each launch the same app with a different start mode
   (leave the exact command-line flags as `TODO-FLAG` placeholders), MIME associations
   for docx/xlsx/pptx/pdf/odt/ods/odp, and a `mailto:` handler entry for Mail.
3. **Windows installer script** (Inno Setup `.iss`) with the same pieces: Start-menu
   entries, file associations, `mailto:` handler, graphite-core started at login.
4. **Docs:** `README.md` (what it is, install, uninstall, credits saying the editors are
   powered by ONLYOFFICE under AGPL v3 and keeping the ONLYOFFICE notices), `NOTICE`
   listing both upstream licenses (ONLYOFFICE AGPL v3, Graphite Mail Apache 2.0), and a
   manual test checklist `TESTING.md` for install, file opening and mail.

## Rules

- Don't remove or replace ONLYOFFICE logos or legal notices anywhere; credit them clearly.
- Mark every value you're unsure of as `TODO` instead of guessing.
- Deliver as a pull request (or, if you can't push, as files plus a short summary of what each one does).
