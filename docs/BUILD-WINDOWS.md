# Building QuietByte Office for Windows

Status: **groundwork, not yet run end to end.** Everything Linux-side is proven (test4 passed on Ubuntu 24.04 and
26.04). This guide is the plan for the first Windows build on a dedicated Windows VM; steps marked
**(verify)** are taken from ONLYOFFICE's build_tools v10.0.0.176 source and must be confirmed on the VM.

## The pieces

| Piece | Where it comes from | Status |
|---|---|---|
| Editors (`DesktopEditors.exe` + libraries) | ONLYOFFICE build_tools at tag **v10.0.0.176** + our patches, built on Windows | to do |
| Mail service (`graphite-core.exe`) + web UI | Graphite Mail CI, workflow **"Graphite Core builds"** (artifact `graphite-core-windows-x64`) | builds on GitHub's Windows runner |
| Installer | `packaging/windows/quietbyte-office.iss` (Inno Setup 6) | written |
| Icons | `packaging/windows/icons/*.ico` (16-256 px; office icon uses the plain fan at 64 px and below) | done |
| Splash | `packaging/splash/splash.png`, `splash@2x.png` (patch 0006 draws the stripe and version) | done |

All our ONLYOFFICE changes are in `desktop-apps/win-linux/src` (shared by Windows and Linux) and the start page, so
patches 0004-0006 apply unchanged on Windows. Patches 0002-0003 (depot_tools on Linux) are Linux-only.

## 1. The Windows build VM

Same rules as Faisal-Dev: builds only on the VM, never on a laptop; one build at a time; logged; no automatic retry.

- **Windows 10/11 Pro or Windows Server 2022**, x64, on the Proxmox cluster (VirtIO drivers).
- **8 vCPU, 24 GB RAM, 200 GB disk** (the Linux build tree is 38 GB; Windows with Visual Studio and Qt is larger).
- Builds run with at most **6 parallel jobs** (`QB_JOBS=6`, patch 0001) so the VM stays responsive.
- Remote access over SSH (OpenSSH Server feature) or RDP from the office network.

## 2. Tools to install (once)

1. **Visual Studio 2019 Build Tools** (build_tools v10 defaults to VS 2019 on Windows: `vs-version=2019`)
   with the workloads *Desktop development with C++*, MSVC v142, Windows 10 SDK, and ATL.
2. **Qt 5.9.9 for MSVC, 64-bit.** build_tools looks for qmake in `<qt-dir>\msvc2019_64\bin`.
   Qt 5.9.9's official binaries are `msvc2017_64`, which is binary-compatible with VS 2019: install them and copy
   (or junction) `msvc2017_64` to `msvc2019_64`. **(verify)**
3. **Python 3.11+** (add to PATH), **Git for Windows**, **7-Zip**.
4. **Inno Setup 6** for the installer.
5. **Rust** is not needed on the VM: `graphite-core.exe` comes from Graphite Mail's CI.

## 3. Get the sources and apply our patches

```powershell
mkdir C:\qb; cd C:\qb
git clone https://github.com/quietbytehq/quietbyte-office.git
git clone https://github.com/ONLYOFFICE/build_tools.git src\build_tools
cd src\build_tools; git checkout v10.0.0.176
git apply ..\..\quietbyte-office\patches\build_tools\0001-cap-build-jobs.patch
```

The ONLYOFFICE repos themselves (`desktop-apps`, `core`, `sdkjs`, `web-apps`, ...) are fetched by build_tools at the
same tag on the first build. After that first fetch, apply our desktop-apps patches in order:

```powershell
cd C:\qb\src\desktop-apps
foreach ($p in 4..6) { git apply (Get-ChildItem ..\..\quietbyte-office\patches\desktop-apps\000$p-*.patch).FullName }
```

## 4. Build

`scripts\windows\build.ps1` wraps build_tools the same way `scripts/build.sh` does on Linux (memory and disk checks,
6 jobs, log in `C:\qb\build-logs`, no retry):

```powershell
cd C:\qb\quietbyte-office
.\scripts\windows\build.ps1 -Mode first        # first time: fetches all repos at v10.0.0.176
# apply the desktop-apps patches (step 3), then:
.\scripts\windows\build.ps1 -Mode incremental  # later builds: no clean, no repo update
```

Output: `C:\qb\src\build_tools\out\win_64\onlyoffice\DesktopEditors\`. **(verify the exact folder name)**

## 5. The Mail service

On GitHub: Graphite Mail → Actions → **Graphite Core builds** → *Run workflow* with `app_name` = `QuietByte Post`.
Download the `graphite-core-windows-x64` artifact and unzip it to `C:\qb\graphite-core-windows-x64`
(it holds `graphite-core.exe` and `dist\`).

## 6. Installer

```powershell
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" packaging\windows\quietbyte-office.iss `
    /DMyAppVersion=0.1.0 `
    /DBuildDir=C:\qb\src\build_tools\out\win_64\onlyoffice\DesktopEditors `
    /DGraphiteDir=C:\qb\graphite-core-windows-x64
```

Result: `dist-pkg\quietbyte-office-0.1.0-setup.exe` (per-user install, no admin rights).

What it installs: the editors, the Mail service and its web UI, the QuietByte Post connection, six Start-menu
shortcuts with their own icons (Office, Write, Ledger, Deck, Proof, Post), optional "Open with" entries for
documents, spreadsheets, presentations and PDF, QuietByte Post as an email app, and a Startup shortcut that starts
the Mail service at sign-in.

## 7. Test checklist (Windows 10 and 11)

- [ ] Installer runs without admin rights; uninstall removes everything and stops the Mail service.
- [ ] Splash shows with the moving stripe and the right version; the start page loads.
- [ ] Write / Ledger / Deck each open a new file in its own window; Proof opens; Post opens the Mail tab.
- [ ] Post also works while QuietByte Office is already open (patch 0006).
- [ ] Clicking an email link opens Post with a new message (after choosing QuietByte Post in Settings > Default apps).
- [ ] About shows the QuietByte notice (modified version of ONLYOFFICE, AGPL link, source link).
- [ ] Sign in to mail works (Windows Credential Manager holds the sign-in).

## Open points

- **Code signing**: unsigned installers trigger SmartScreen. Needs a certificate (or Microsoft Store packaging).
- **No console window for the Mail service**: done in Graphite Mail PR #36 (release builds of `graphite-core.exe`
  use the windows subsystem). Its CI run built it and checked that it starts and answers on Windows. Until #36 is
  merged, use the `graphite-core-windows-x64` artifact of that PR's run.
- **Attachments open in the suite**: also #36. Graphite Mail looks for `DesktopEditors.exe` in the installer's
  default folder, `%LOCALAPPDATA%\Programs\QuietByte Office`. If the install folder is changed in the installer,
  attachments open in the default app instead (still usually the suite, through the file types).
- **ONLYOFFICE notices**: kept, as on Linux (About screen, MODIFICATIONS.md). Since patches 0008-0012 the editors,
  home button, mail tab and window titles show the QuietByte names; apply the same patches for Windows.
- **Window class on Windows**: Linux sets an X11 instance name in the launcher script; on Windows the shortcuts
  carry the QuietByte names and icons, and task bar grouping uses the app ID. Check grouping on the test VM.
