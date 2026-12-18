# QuietByte Office

Office suite in one window: the ONLYOFFICE Desktop Editors (documents, spreadsheets,
presentations, PDF) plus a Mail tab powered by Graphite Mail. Linux first.

Based on ONLYOFFICE Desktop Editors by Ascensio System SIA (AGPL v3 with additional terms).
This is a modified version; every modification is listed with its date in MODIFICATIONS.md.

- `docs/` plan, API contract, agent briefs
- `docker/` build environment (Ubuntu 24.04)
- `patches/` our changes to upstream repos, applied on top of the pinned tag (v10.0.0.176)
- `scripts/setup.sh` one-time setup, `scripts/build.sh first|incremental` builds
- `src/` upstream checkouts and build output (not tracked)
