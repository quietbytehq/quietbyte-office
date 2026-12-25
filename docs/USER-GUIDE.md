# QuietByte Office user guide

## Installing

**Linux** (Ubuntu 24.04 or newer, x86-64): install the `.deb`, then start the mail service once (it starts by
itself at every login after that):

```bash
sudo apt install ./quietbyte-office_<version>_amd64.deb
systemctl --user daemon-reload && systemctl --user start graphite-core
```

Updating works the same way: install the newer `.deb` over the old one. Your files, settings and mail stay.

To remove it: `sudo apt remove quietbyte-office`.

**Windows**: coming later (see BUILD-WINDOWS.md for the plan).

## The six icons

![Icons](images/icons.png)

| Icon | Opens |
|---|---|
| **QuietByte Office** | The start screen: create new files, open recent ones, connect clouds, and Mail. Everything opens as tabs in this one window. |
| **QuietByte Write** | A new document in its own window |
| **QuietByte Ledger** | A new spreadsheet in its own window |
| **QuietByte Deck** | A new presentation in its own window |
| **QuietByte Proof** | The app ready for PDF files. Double-click a PDF, or use Open. |
| **QuietByte Post** | Your mail, in its own window |

They are one program underneath, so they share settings, recent files and your mail. Clicking an icon while
QuietByte Office is already open uses the running app.

Each app has its own icon in the dock or task bar, as in LibreOffice: Write windows group under the Write icon,
spreadsheets under Ledger, and so on, and window titles read "Document1.docx — QuietByte Write". What you open from
the QuietByte Office window stays there as tabs, under the QuietByte Office icon (the start screen's Mail tile opens
Mail as a tab too). Drag a document's tab out of that window and it moves to its app's icon.

![Start screen](images/start-screen.png)

## Mail (QuietByte Post)

![QuietByte Post, first start](images/post-welcome.png)

The first time you open Post, sign in to your Microsoft 365 or Gmail account. Your mail is downloaded so you can
read it offline. Your sign-in is kept in your system's keyring (GNOME Keyring or KWallet), not in QuietByte's
files.

Mail is handled by a small service on your own computer (`graphite-core`). It only listens on your computer
(127.0.0.1), never on the network. If Post shows a connection error, start the service:

```bash
systemctl --user start graphite-core
systemctl --user status graphite-core     # shows whether it is running
```

QuietByte Post keeps its mail separately from a standalone Graphite Mail install
(in `~/.config/quietbyte-office`), so you can use both.

Inside the suite, Post follows QuietByte Office's light or dark theme (Settings > Theme on the start screen). If you
pick Dark or Light in Post itself, that choice wins; "Match the office suite" goes back to following the suite.

Attachments open where they belong: documents in QuietByte Write, spreadsheets (and CSV) in Ledger, presentations
in Deck and PDFs in Proof, each in its own window. Other files open in your computer's default app.

**Send later** (Microsoft 365 accounts): the arrow next to Send gives a send time. Microsoft holds the message and
sends it then, even if your computer is off; deleting it from the Outbox cancels it.

### Send a document by email

In Write, Ledger, Deck or Proof, choose **File > Send by email**. QuietByte Post opens a new message with the
document attached and its file name as the subject. The saved file is sent, so save first (Ctrl+S) if the document
is new or has changes; QuietByte Office reminds you. If you are already writing a message in Post, finish or close
it first. From a terminal or a file manager script: `quietbyte-office --qb-attach=/path/to/file`.

### Email links

To have email links (mailto:) in your browser and other apps open QuietByte Post with a new message:

```bash
xdg-mime default quietbyte-post.desktop x-scheme-handler/mailto
```

Test it with `xdg-open mailto:someone@example.com`. If Post is already open, the new message opens in the same
Post window.

## About and licence

**About** (at the bottom of the left sidebar on the start screen) shows the ONLYOFFICE version information and,
below it, the QuietByte Office notice: it is
a modified version of the ONLYOFFICE Desktop Editors by Ascensio System SIA, licensed under the GNU AGPL v3 with
ONLYOFFICE's additional terms, with links to the licence and to the source code.

## Troubleshooting

| Problem | Fix |
|---|---|
| An icon does nothing | Run `quietbyte-office` in a terminal and look at the message; report it on GitHub. |
| Post: "can't connect" | `systemctl --user start graphite-core` |
| Post asks to sign in again after installing | Expected the first time: QuietByte Post keeps its own mail folder. |
| Email links open another app | Run the `xdg-mime` command above. |

Report problems at https://github.com/quietbytehq/quietbyte-office/issues.
