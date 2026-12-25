# QuietByte Office 1.0 (draft release notes)

*Draft. Fill in the date and final version when the release is cut.*

QuietByte Office is an office suite for Linux: documents, spreadsheets, presentations and PDF, plus email, in one
app with six icons. It is a modified version of the ONLYOFFICE Desktop Editors 10.0 by Ascensio System SIA, with
mail powered by Graphite Mail.

## What's in 1.0

- **Six apps, one program.** QuietByte Write, Ledger, Deck, Proof and Post each open straight into their job, in
  their own window. The QuietByte Office icon opens the start screen with everything as tabs.
- **Every window says what it is.** Editor windows show their own icon and name at the top left (QuietByte Write,
  Ledger, Deck or Proof), the home button says QuietByte Office, the mail tab has the Post icon, and window titles
  and the task bar use the QuietByte names.
- **Email next to your documents.** QuietByte Post is a mail tab with Graphite Mail 1.13 inside: an office-style
  workspace with Mail, Calendar and Contacts, messages and new mail in their own tabs, Microsoft 365 and Gmail,
  offline-first. Sign-ins stay in your system keyring.
- **Mail and documents work together.** Document, spreadsheet, presentation and PDF attachments open in Write,
  Ledger, Deck or Proof. Email links anywhere open a new message in Post.
- **One look.** Post follows the suite's light or dark theme.
- **Send later** (Microsoft 365): the message waits on the server and goes out on time even if the computer is off.
- **Its own icon for every app.** Write, Ledger, Deck, Proof and Post each have their own window and dock icon, as
  in LibreOffice; the QuietByte Office window keeps everything in tabs under its own icon.
- **Send by email.** File > Send by email in Write, Ledger, Deck and Proof opens a new QuietByte Post message
  with the document attached.
- **Works while open.** Clicking any icon while QuietByte Office is running uses the running app.
- **QuietByte splash.** A splash screen with a moving five-colour stripe that stays until the start page is on screen.
- **Clear credits.** The About screen says this is a modified version of ONLYOFFICE by Ascensio System SIA, with
  links to the licence (GNU AGPL v3 with ONLYOFFICE's additional terms) and the source code.

## Security

Graphite Mail's libraries are up to date: `npm audit` and `cargo audit` report no known vulnerabilities
(DOMPurify 3.5.2, lettre 0.11.26, rusqlite 0.44 and others; `cargo audit` lists only "unmaintained", "unsound" or
"yanked" notices for crates inside the Tauri/GTK stack).

## Requirements

Ubuntu 24.04 or newer (or another x86-64 distribution with glibc 2.39+). Tested on clean Ubuntu 24.04 and 26.04.

## Known limitations

- Linux only for now; Windows is in progress (installer script, build script and the windowless mail service are ready).
- The Mail tab needs the local mail service (`graphite-core`), which starts at login. After the first install,
  start it once with `systemctl --user start graphite-core` or log out and back in.
- QuietByte Post keeps its mail separately from a standalone Graphite Mail install, so you sign in once more.

## Based on

- ONLYOFFICE Desktop Editors 10.0 (tag v10.0.0.176), modified as listed in MODIFICATIONS.md.
- Graphite Mail 1.13 (Apache 2.0).
