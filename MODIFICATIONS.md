# Modifications to ONLYOFFICE software

Required by the ONLYOFFICE additional terms (AGPL v3 section 7): modified versions must say
they are modified, with dates, and that they are based on ONLYOFFICE by Ascensio System SIA.

Base: ONLYOFFICE build_tools / Desktop Editors tag v10.0.0.176.

| Date | Repo | Change |
|---|---|---|
| 2026-12-18 | build_tools | Build job count can be capped with env `QB_JOBS` (qmake and V8 ninja). Build-only, no product change. |
| 2026-12-18 | build_tools | V8 fetch: absolute `DEPOT_TOOLS_DIR` and `DEPOT_TOOLS_UPDATE=0` so depot_tools' bootstrap works and stays reproducible. Build-only, no product change. |
| 2026-12-18 | build_tools | V8 fetch on Linux uses the system Python (DEPOT_TOOLS_BOOTSTRAP_PYTHON3=0), as upstream already does on macOS; the pinned Python 3.8 is too old for current depot_tools. Build-only, no product change. |

## 0004 - 2026-12-21 - desktop-apps: --open-mail start option
File: desktop-apps/win-linux/src/cascapplicationmanagerwrapper.cpp
Adds a --open-mail[=URL] command-line option that opens the Graphite Mail provider
(default http://127.0.0.1:47610) as a tab in the main window. Used by the QuietByte Post launcher.
Patch: patches/desktop-apps/0004-open-mail-start-option.patch. Based on ONLYOFFICE by Ascensio System SIA.

## 0005 - 2026-12-23 - desktop-apps: mailto: links open Post
File: desktop-apps/win-linux/src/cascapplicationmanagerwrapper.cpp (applies after 0004)
A `mailto:` command-line argument (as passed by the QuietByte Post launcher, `%U`) opens the Graphite Mail
tab at `/?mailto=<encoded mailto URL>`; the Mail page checks the address and starts a new message. If a Mail
tab is already open it is reused (switched to and pointed at the new address) instead of opening a second tab.
Patch: patches/desktop-apps/0005-mailto-opens-post.patch. Based on ONLYOFFICE by Ascensio System SIA.

## 0006 - 2026-12-23 - desktop-apps: splash, About notice, launcher options for a running app
Files: win-linux/src/main.cpp, win-linux/src/qbsplash.h (new), common/loginpage/src/routes/about/index.jsx
- Startup splash (QuietByte design B): shows <app>/quietbyte/splash.png if present; the five-colour stripe moves
  continuously and the version is drawn live. Closes once a window is shown.
- About screen: adds a "QuietByte Office" notice below the unchanged ONLYOFFICE information: a modified version of
  ONLYOFFICE Desktop Editors developed by Ascensio System SIA, modified since December 2026, with links to the
  AGPL v3 and to the source code (ONLYOFFICE additional terms 2 and 3, AGPL section 5).
- A second launch (app already running) now passes --open-mail and --force-use-window on to the running app,
  so Post and the separate-window launchers also work while QuietByte Office is open.
Patch: patches/desktop-apps/0006-splash-about-notice-forward-args.patch. Based on ONLYOFFICE by Ascensio System SIA.

## 0007 - 2026-12-24 - desktop-apps: the splash waits for the first page
Files: win-linux/src/qbsplash.h, win-linux/src/cascapplicationmanagerwrapper.cpp (applies after 0006)
The splash now stays until the first page (start page or an editor) has loaded instead of closing as soon as a
window appears, plus 1 s because ONLYOFFICE reports "ready" before it has hidden its loading layer and drawn the page
(measured in the test5 install test: ready by ~1.1 s, page drawn at ~2.1 s), so there is no blank window in between. It still closes 4 s after a window appeared or 10 s
after start at the latest, and shows for at least 1.2 s. `CAscApplicationManagerWrapper::onDocumentReady` (called
for the start page and for editor windows) tells the splash the page is ready.
Checked: compiles and links against Qt 5 with -Wall -Wextra; timing tested on a virtual screen (page ready at
2.5 s -> closes at 2.7 s; early -> 1.26 s; never -> 4.6 s). Patch:
patches/desktop-apps/0007-splash-waits-for-first-page.patch. Based on ONLYOFFICE by Ascensio System SIA.

## 0008 - 2026-12-24 - desktop-apps: QuietByte Office wordmark on the home button
Files: win-linux/res/icons/logo.svg, logo_light.svg/.png (+@1.25x/@1.5x/@1.75x), logo_dark.svg/.png (+ sizes),
win-linux/src/prop/cmainwindowimpl.h (MAIN_ICON_SIZE 85x20 -> 120x20).
The home button at the top left of the main window shows the QuietByte Office fan and "QuietByte Office" instead of
the ONLYOFFICE logo (dark text for light themes, white for dark themes). The ONLYOFFICE 10 licence gives no trademark
licence and asks modified versions to use their own branding; the About screen and the splash keep the notice that
this is a modified version based on ONLYOFFICE by Ascensio System SIA, with the licence.
Patch: patches/desktop-apps/0008-quietbyte-wordmark-home-button.patch (binary images; apply with git apply).

## web-apps 0001 - 2026-12-24 - web-apps: QuietByte app wordmark in the editor header
Files: apps/{documenteditor,spreadsheeteditor,presentationeditor,pdfeditor,visioeditor}/main/resources/less/app.less
Each editor's header shows its QuietByte app icon and name (QuietByte Write, Ledger, Deck, Proof; QuietByte Office
for the diagram viewer) instead of the ONLYOFFICE logo, as an SVG embedded in the stylesheet (text as outlines).
The wordmark is not a link (the ONLYOFFICE logo opened onlyoffice.com). Same reasons and notices as 0008.
Patch: patches/web-apps/0001-quietbyte-wordmark-editor-header.patch.

## 0009 - 2026-12-24 - desktop-apps: home button width, QuietByte Post tab title
Files: win-linux/src/windows/cwindowbase.h (BUTTON_MAIN_WIDTH 112 -> 140), win-linux/src/prop/cmainpanelimpl.cpp
(icon size 85x20 -> 120x20), win-linux/src/cascapplicationmanagerwrapper.cpp (tab title of the mail tab opened by
the Post launcher or an email link: "Mail" -> "QuietByte Post").
The QuietByte Office wordmark from 0008 is wider than the ONLYOFFICE logo and was cut off by the fixed button width.
Patch: patches/desktop-apps/0009-home-button-width-and-post-tab-title.patch (applies after 0004-0008).

## 0010 - 2026-12-24 - desktop-apps: the splash waits until the start page has been drawn
Files: win-linux/src/qbsplash.h, win-linux/src/cascapplicationmanagerwrapper.cpp, common/loginpage/src/main.jsx
The start page tells the app ("qb:startpage-drawn") two frames after it has hidden its loading layer, and the splash
closes 150 ms later. Editors still close it 1 s after they have loaded; the start page's "ready" now only starts a
2.5 s fallback. Limits unchanged: at least 1.2 s, at most 4 s after the window appeared or 10 s in total.
Patch: patches/desktop-apps/0010-splash-waits-until-start-page-drawn.patch (after 0007).

## 0011 - 2026-12-24 - desktop-apps: QuietByte Post icon on the mail tab
Files: win-linux/res/icons/tabbar/qb-post.svg (new), win-linux/resources.qrc, win-linux/src/components/asctabwidget.cpp
The tab of the Graphite Mail provider shows the QuietByte Post icon instead of the generic globe used for cloud
connections. Other connections are unchanged.
Patch: patches/desktop-apps/0011-post-icon-on-mail-tab.patch.

## 0012 - 2026-12-24 - desktop-apps: QuietByte Office as display name and window title
Files: win-linux/src/defines.h (APP_TITLE), win-linux/src/main.cpp (application display name)
Window titles, the task bar and dialogs say QuietByte Office instead of ONLYOFFICE. The internal application name
(WINDOW_NAME) and all data and settings paths stay as they are, so existing settings carry over. The About screen and
the splash keep the notice that this is a modified version based on ONLYOFFICE by Ascensio System SIA.
Patch: patches/desktop-apps/0012-quietbyte-office-display-name.patch.

## web-apps 0002 - 2026-12-25 - web-apps: the app's icon and name in the editors' title bar
Files: apps/common/main/lib/view/Header.js, apps/{documenteditor,spreadsheeteditor,presentationeditor,pdfeditor,
visioeditor}/main/resources/less/app.less
In the desktop app the editors have no header logo; the title bar starts with the quick-access buttons. Header.js now
puts an element (#qb-appmark) at the start of that group in desktop windows, and each editor's stylesheet shows its
QuietByte icon and name there (QuietByte Write, Ledger, Deck, Proof; QuietByte Office for diagrams) in a box of the
same width in every editor (136 px; the desktop app reserves room for it, patch 0013), with dark text
when the title bar is light and white text otherwise, decided the same way as ONLYOFFICE's own logo. Not a link.
Patch: patches/web-apps/0002-quietbyte-app-mark-in-title-bar.patch (after web-apps 0001).

## 0013 - 2026-12-25 - desktop-apps: the editor window's title bar makes room for the app mark
Files: win-linux/src/windows/ceditorwindow.h (QB_APPMARK_WIDTH), ceditorwindow_p.h, ceditorwindow.cpp
A separate editor window reserves the left part of its title bar for the editor's quick-access buttons (number of
buttons x button width) and starts its own draggable caption after that. With the app mark from web-apps 0002 in
front of the buttons, the last buttons (undo, redo, more) ended up under the caption. The reserved width now includes
the mark (158 px: 136 px fixed width + margins, the same in every editor).
Patch: patches/desktop-apps/0013-editor-title-bar-room-for-app-mark.patch.

## 0014 - 2026-12-25 - desktop-apps: every app has its own window and dock icon
Files: win-linux/src/qbwindowid.h (new), windows/ceditorwindow.cpp, windows/ceditorwindow_p.h,
cascapplicationmanagerwrapper.cpp; packaging/linux/quietbyte-*.desktop (StartupWMClass)
- Qt gives all windows of the program one WM_CLASS, so the dock showed everything under one icon. Each window now
  says which app it belongs to (WM_CLASS quietbyte-write / -ledger / -deck / -proof / -post, window title
  "<document> - QuietByte Write" and so on, window icon), and the launchers carry the same name as StartupWMClass.
  The tabbed QuietByte Office window keeps quietbyte-office. A document dragged out of the tabs moves to its app.
- The Post launcher and email links open QuietByte Post in a window of its own (a presenter-type window holding
  the Graphite Mail page) instead of a tab; a second launch brings it to the front. The Mail tab of the start page
  is unchanged. The app keeps running while the Post window is open and quits when it was the last window.
Patch: patches/desktop-apps/0014-own-window-and-dock-icon-per-app.patch.

## web-apps 0003 - 2026-12-25 - File > Send by email in the editors
Files: apps/{documenteditor,spreadsheeteditor,presentationeditor,pdfeditor}/main/app/template/FileMenu.template,
app/view/FileMenu.js, app/controller/LeftMenu.js, resources/less/app.less
A "Send by email" item in the File menu of Write, Ledger, Deck and Proof, shown in the desktop app for local files.
It sends the command qb:send-by-email to the desktop app (desktop-apps patch 0015), which opens a new QuietByte Post
message with the saved file attached. Envelope icon drawn in CSS in the theme's icon colour.
Patch: patches/web-apps/0003-send-by-email-in-file-menu.patch.

## 0015 - 2026-12-25 - desktop-apps: Send by email
Files: win-linux/src/cascapplicationmanagerwrapper.cpp
- The command qb:send-by-email (File > Send by email, web-apps patch 0003) opens a new QuietByte Post message with
  the editor's saved local file attached; a document that was never saved, or has unsaved changes, gets a request
  to save first. The option --qb-attach=<file> does the same from the command line.
- When the Post window is open, the request changes only the part of its address after #, which Graphite Mail reads
  without reloading (email links too), so a message being written there is kept.
Patch: patches/desktop-apps/0015-send-by-email.patch.

## 0016 - 2026-12-25 - desktop-apps: a double-clicked document opens on its own
Files: win-linux/src/cascapplicationmanagerwrapper.cpp
At start-up, --force-use-window added a new document unless an argument started with --edit/--view/--review/--new,
so a plain file path (a document opened from the file manager through Write, Ledger, Deck or Proof) came with an
extra blank document. A plain path now counts as a file. The launcher also leaves out --new:<type> when it gets a
file (scripts/package-deb.sh).
Patch: patches/desktop-apps/0016-plain-file-path-counts-as-file.patch.
