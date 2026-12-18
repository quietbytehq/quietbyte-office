# QuietByte Office packaging - manual test checklist

Record for every run: date, tester, package/installer version and
build hash, OS version, and pass/fail per section. Use clean virtual
machines or snapshots, sample files, and a throwaway mail test
account. Never put real credentials or real mail in a bug report.

TODO: fill in the supported Ubuntu/Debian and Windows versions, the
sample-file location, and the mail test account details before first
use.

## 1. Debian/Ubuntu install

- [ ] Install the `.deb` on a clean system with no previous version.
- [ ] Install succeeds with no dependency errors.
- [ ] The app payload is in `/opt/quietbyte-office/` and
      `/usr/bin/quietbyte-office` launches it.
- [ ] All five entries appear in the app launcher: QuietByte
      Documents, Spreadsheets, Presentations, PDF and Mail.
- [ ] Each entry opens the app in the correct start mode.
- [ ] `systemctl --user status graphite-core` shows it running after
      `systemctl --user start graphite-core`.
- [ ] Log out and back in: `graphite-core` starts automatically.
- [ ] `ss -ltnp | grep 47610` shows `127.0.0.1:47610` only - never
      `0.0.0.0:47610` or a LAN address.
- [ ] Kill `graphite-core`; systemd restarts it (Restart=on-failure)
      and the Mail tab recovers without restarting the whole app.
- [ ] Start something else on port 47610 first, then start
      `graphite-core`: the failure is logged clearly
      (`journalctl --user -u graphite-core`) and the app shows a
      understandable error, not a hang.

## 2. File opening (Linux)

Use a fresh sample file for each type, including one file name with
spaces and one with non-ASCII characters.

- [ ] `.docx` and `.odt` open in Documents from the file manager.
- [ ] `.xlsx` and `.ods` open in Spreadsheets from the file manager.
- [ ] `.pptx` and `.odp` open in Presentations from the file manager.
- [ ] `.pdf` opens in PDF from the file manager.
- [ ] Each type also opens from the command line with a file path
      argument.
- [ ] "Open with" offers the matching QuietByte entry for each type.
- [ ] Setting QuietByte as the default for a type works, and the
      previous default app can be restored afterwards.
- [ ] Opening several files at once opens all of them.
- [ ] A corrupt or renamed file (for example a text file renamed to
      `.docx`) produces a clear error, not a crash or hang.
- [ ] A read-only file opens without offering to overwrite it.

## 3. Mail (Linux)

- [ ] QuietByte Mail opens and connects to `graphite-core`.
- [ ] Sign in with the test account; TODO: record the expected
      sign-in flow here once it is defined.
- [ ] Send a message to the test account and receive it back.
- [ ] Clicking a `mailto:` link in a browser opens a compose window
      with the address filled in.
- [ ] A `mailto:` link with subject and body parameters fills both in
      correctly, including percent-encoded characters.
- [ ] With `graphite-core` stopped, Mail shows a clear
      service-unavailable message; starting the service recovers it.
- [ ] With the network disconnected, Mail reports offline state and
      recovers when the network returns.

## 4. Upgrade and uninstall (Linux)

- [ ] Install the previous version, create settings and mail data,
      then upgrade: settings and data survive, `graphite-core` is
      still enabled at login.
- [ ] `sudo apt remove quietbyte-office` removes the app, the five
      launcher entries and `/usr/bin/quietbyte-office`.
- [ ] After removal and a fresh login, `graphite-core` does not start
      and nothing listens on port 47610.
- [ ] File associations no longer offer QuietByte entries.
- [ ] TODO: confirm the expected user-data behaviour on remove vs
      purge, then test exactly that.

## 5. Windows install

- [ ] Run the installer on a clean system with no previous version.
- [ ] No administrator prompt appears (per-user install).
- [ ] TODO: record the expected SmartScreen behaviour until the
      installer is code-signed.
- [ ] The app installs to
      `%LOCALAPPDATA%\Programs\QuietByte Office`.
- [ ] All five Start-menu entries exist and open the correct start
      mode: Documents, Spreadsheets, Presentations, PDF, Mail.
- [ ] `graphite-core` is running after setup (if that option was
      chosen) and listens on `127.0.0.1:47610` only
      (`netstat -ano | findstr 47610`).
- [ ] Sign out and back in: `graphite-core` starts automatically.
- [ ] Installing with the autostart / file-association / mailto tasks
      unchecked skips exactly those pieces.

## 6. File opening and mail (Windows)

- [ ] `.docx`, `.odt`, `.xlsx`, `.ods`, `.pptx`, `.odp` and `.pdf`
      each offer QuietByte Office under "Open with".
- [ ] Setting defaults in Windows Settings > Apps > Default apps
      works for each type, and files then open in the correct mode.
- [ ] Existing defaults are unchanged until the user changes them in
      Settings (the installer must not hijack defaults).
- [ ] QuietByte Mail can be chosen as the default email app, and a
      `mailto:` link then opens a compose window with address,
      subject and body filled in.
- [ ] File names with spaces and non-ASCII characters open correctly.
- [ ] Send and receive mail with the test account.

## 7. Uninstall (Windows)

- [ ] Uninstall from Windows Settings > Apps > Installed apps.
- [ ] Start-menu entries, association registrations and the
      `mailto:` registration are gone.
- [ ] The login Run entry is gone; after sign-out/sign-in,
      `graphite-core` does not start and port 47610 is free.
- [ ] TODO: confirm the expected user-data behaviour on uninstall,
      then test exactly that.

## 8. Licensing and branding

- [ ] ONLYOFFICE logos and legal notices in the app are present and
      unchanged; no logos have been added, removed or replaced.
- [ ] The shipped `NOTICE`, AGPL v3 text, ONLYOFFICE additional terms
      and Apache 2.0 text are present in the installed package and
      installer payload.
- [ ] TODO: the corresponding-source location is stated and works.
- [ ] About/credits screens credit ONLYOFFICE by Ascensio System SIA
      (modified, AGPL v3) and Graphite Mail (Apache 2.0).

## Sign-off

| Platform | Version/build | Tester | Date | Result |
| --- | --- | --- | --- | --- |
| Ubuntu/Debian (TODO version) | TODO | TODO | TODO | TODO |
| Windows (TODO version) | TODO | TODO | TODO | TODO |
