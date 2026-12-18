# Modifications to ONLYOFFICE software

Required by the ONLYOFFICE additional terms (AGPL v3 section 7): modified versions must say
they are modified, with dates, and that they are based on ONLYOFFICE by Ascensio System SIA.

Base: ONLYOFFICE build_tools / Desktop Editors tag v10.0.0.176.

| Date | Repo | Change |
|---|---|---|
| 2026-12-18 | build_tools | Build job count can be capped with env `QB_JOBS` (qmake and V8 ninja). Build-only, no product change. |
| 2026-12-18 | build_tools | V8 fetch: absolute `DEPOT_TOOLS_DIR` and `DEPOT_TOOLS_UPDATE=0` so depot_tools' bootstrap works and stays reproducible. Build-only, no product change. |
