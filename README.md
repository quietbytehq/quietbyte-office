# QuietByte Office

![QuietByte Office, Write, Ledger, Deck, Proof and Post](docs/images/icons.png)

An office suite for Linux (Windows next): documents, spreadsheets, presentations and PDF from the
ONLYOFFICE Desktop Editors, plus email in the same app, powered by Graphite Mail.

| App | What it does |
|---|---|
| **QuietByte Write** | Documents (.docx, .odt, .doc, .rtf) |
| **QuietByte Ledger** | Spreadsheets (.xlsx, .ods, .xls, .csv) |
| **QuietByte Deck** | Presentations (.pptx, .odp, .ppt) |
| **QuietByte Proof** | View, fill in and edit PDF files |
| **QuietByte Post** | Email and calendar for Microsoft 365 and Gmail, offline-first |
| **QuietByte Office** | Start screen with recent files and all the above as tabs |

Each app has its own icon in your menu and opens in its own window. Underneath they are one program, so they
share settings and recent files, and Post opens as a Mail tab next to your documents.

![Splash screen](docs/images/splash.png)

## Install (Linux, test builds)

Ubuntu 24.04 or newer (or another distribution with glibc 2.39+), x86-64:

```bash
sudo apt install ./quietbyte-office_<version>_amd64.deb
systemctl --user daemon-reload && systemctl --user start graphite-core   # or log out and back in
```

To make QuietByte Post your email app for email links:

```bash
xdg-mime default quietbyte-post.desktop x-scheme-handler/mailto
```

More in the [user guide](docs/USER-GUIDE.md).

## Licence and credits

QuietByte Office is a **modified version of the ONLYOFFICE Desktop Editors by Ascensio System SIA**, licensed
under the **GNU AGPL v3 with ONLYOFFICE's additional terms**. ONLYOFFICE notices and logos inside the editors are
kept unchanged; every modification is listed with its date in [MODIFICATIONS.md](MODIFICATIONS.md), and the app's
About screen says so too. ONLYOFFICE is a trademark of Ascensio System SIA; QuietByte Office is not affiliated
with or endorsed by Ascensio System SIA.

Mail is powered by [Graphite Mail](https://github.com/quietbytehq/graphite-mail) (Apache 2.0).

## For developers

| Folder | What's in it |
|---|---|
| `patches/` | Our changes to the upstream repos, applied on top of the pinned tag **v10.0.0.176** |
| `packaging/` | Debian packaging, launchers, icons, splash, Graphite Mail connection, Windows installer |
| `scripts/` | `setup.sh`, `build.sh first\|incremental`, `build-mail-ui.sh`, `package-deb.sh`, `test-install-deb.sh`, `screenshots.sh`, `splash-timing.sh`, `windows/build.ps1` |
| `docker/` | Linux build environment (Ubuntu 24.04 container) |
| `docs/` | [Linux build](docs/BUILD-LINUX.md), [Windows build](docs/BUILD-WINDOWS.md), [plan](docs/PLAN.md), [API contract](docs/CONTRACT.md), [branding](docs/BRANDING.md), [name check](docs/NAME-CHECK.md) |
| `src/` | Upstream checkouts and build output (not tracked) |
