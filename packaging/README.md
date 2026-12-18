# QuietByte Office packaging

> **Status: skeleton.** Every `TODO`, `TODO-FLAG` and placeholder binary
> name in this directory must be replaced with real values before a
> release build. Nothing here is ready to ship as-is.

QuietByte Office is a fork of the ONLYOFFICE Desktop Editors (documents,
spreadsheets, presentations and PDF) with an extra Mail tab powered by
Graphite Mail. Linux comes first; the Windows installer script is
included so both platforms share the same pieces.

This directory contains packaging files and documentation only, no
application code.

## Layout

- `debian/` - Debian/Ubuntu source package skeleton for the
  `quietbyte-office` package. It installs the app to
  `/opt/quietbyte-office/`, links `/usr/bin/quietbyte-office` to it,
  installs the five desktop entries, and installs the `graphite-core`
  systemd user unit to `/usr/lib/systemd/user/`. The maintainer scripts
  enable that unit globally (`systemctl --global enable`), so
  `graphite-core` starts at login and listens on `127.0.0.1:47610`.
- `linux/` - five `.desktop` files: QuietByte Documents, Spreadsheets,
  Presentations, PDF and Mail. Each launches the same app with a
  different start mode (written as `TODO-FLAG` until the real flags
  exist). MIME associations cover docx, xlsx, pptx, pdf, odt, ods and
  odp, and the Mail entry handles `mailto:` links.
- `windows/quietbyte-office.iss` - Inno Setup script with the same
  pieces: five Start-menu entries, file associations, a `mailto:`
  handler, and `graphite-core` started at login.
- `NOTICE` - upstream license notices for both components.
- `TESTING.md` - manual test checklist for install, file opening and
  mail.

## Before building anything

1. Replace the placeholder binary names (`quietbyte-office`,
   `graphite-core`, and the `.exe` equivalents) with the real ones.
2. Replace every `TODO-FLAG` with the real start-mode flag for
   Documents, Spreadsheets, Presentations, PDF and Mail.
3. Confirm the `graphite-core` command-line interface. It takes no
   host/port flags: it always binds `127.0.0.1` only, and the port
   comes from the `GRAPHITE_CORE_PORT` environment variable (default
   47610; the systemd unit sets it, the Windows installer relies on
   the default). It is expected to stay in the foreground. Note that
   loopback is not authentication: other local users and processes can
   still connect, so `graphite-core` itself must authenticate requests
   from the app. TODO: document that mechanism here once it exists.
4. Set real version numbers, runtime dependencies, supported
   architectures and icon names.
5. Complete `NOTICE` and `debian/copyright`, including ONLYOFFICE's
   additional terms verbatim. Do not remove or replace ONLYOFFICE
   logos or legal notices, and do not add any other logos.

## Debian/Ubuntu

Build prerequisites: `debhelper` and `dpkg-dev` (TODO: confirm the
minimum versions and the supported Ubuntu/Debian releases).

The packaging lives under `packaging/debian/`, so copy it to the
conventional `debian/` location at the source tree root before
building. Paths in `quietbyte-office.install` are relative to the
source tree root.

```sh
# From the source tree root, with the build payload in TODO-build-output/
# (replace that placeholder path first):
cp -a packaging/debian debian
chmod +x debian/rules debian/postinst debian/prerm
dpkg-buildpackage -us -uc -b
```

Install and check:

```sh
sudo apt install ../quietbyte-office_<version>_amd64.deb
systemctl --user start graphite-core   # first session only; later it
                                       # starts automatically at login
systemctl --user status graphite-core
ss -ltnp | grep 47610                  # must show 127.0.0.1:47610 only
```

Uninstall:

```sh
sudo apt remove quietbyte-office       # or: sudo apt purge quietbyte-office
```

Removal disables the `graphite-core` user unit so it no longer starts
at login. TODO: document where user data (documents settings, mail
store, credentials) lives and whether purge deletes it. Until that is
known, assume user data is left in place.

## Windows

Build with Inno Setup (TODO: confirm the required Inno Setup version):

```bat
ISCC.exe packaging\windows\quietbyte-office.iss
```

The installer is per-user and needs no administrator rights. It
installs to `%LOCALAPPDATA%\Programs\QuietByte Office`, adds five
Start-menu entries, registers file associations and the `mailto:`
handler as choices (it does not hijack existing defaults), and can
start `graphite-core` at login via a per-user Run entry.

After installing, pick the defaults in Windows Settings > Apps >
Default apps: QuietByte Office for docx/xlsx/pptx/pdf/odt/ods/odp and
QuietByte Mail for email/`mailto:`.

Uninstall from Windows Settings > Apps > Installed apps. Uninstalling
removes the Start-menu entries, the association registrations and the
login Run entry. TODO: document where user data lives on Windows and
whether uninstall deletes it.

## Credits and licenses

The document, spreadsheet, presentation and PDF editors are based on
ONLYOFFICE Desktop Editors by Ascensio System SIA, modified, and are
licensed under the GNU Affero General Public License version 3 with
ONLYOFFICE's additional terms.

The Mail component is powered by Graphite Mail
(github.com/quietbytehq/graphite-mail), licensed under the Apache
License 2.0.

See `NOTICE` in this directory for the full notices. TODO: add the
corresponding-source offer / source download location required for
distribution, and get the combined licensing reviewed before release.
