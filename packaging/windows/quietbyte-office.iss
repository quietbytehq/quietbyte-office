; QuietByte Office - Inno Setup installer script (Windows, per-user, x64)
;
; Build (on the Windows build VM, see docs/BUILD-WINDOWS.md):
;   ISCC.exe packaging\windows\quietbyte-office.iss ^
;       /DMyAppVersion=0.1.0 ^
;       /DBuildDir=C:\qb\src\build_tools\out\win_64\onlyoffice\DesktopEditors ^
;       /DGraphiteDir=C:\qb\graphite-core-windows-x64
;
; BuildDir    = ONLYOFFICE Desktop Editors built from source (build_tools, tag v10.0.0.176 + our patches)
; GraphiteDir = the "graphite-core-windows-x64" artifact from Graphite Mail's "Graphite Core builds" workflow
;               (graphite-core.exe + dist\, web UI built with VITE_APP_NAME="QuietByte Post")
;
; Licensing: the editors are a modified version of ONLYOFFICE Desktop Editors by Ascensio System SIA
; (AGPL-3.0 with additional terms). ONLYOFFICE notices and logos inside the program are kept unchanged;
; our own names and icons are used only for QuietByte's shortcuts, file types and this installer.
;
; Install scope: per-user (no administrator rights). File types are offered as "Open with" choices
; (OpenWithProgids) and QuietByte Post is registered as an email app; the user picks defaults in
; Windows Settings > Apps > Default apps. Setup never takes over existing defaults.
;
; Still open before a public release: code signing (unsigned installers trigger SmartScreen), and a
; graphite-core build without a console window (it currently starts minimised at login).

#ifndef MyAppVersion
  #define MyAppVersion "0.1.0"
#endif
#ifndef BuildDir
  #define BuildDir "..\..\src\build_tools\out\win_64\onlyoffice\DesktopEditors"
#endif
#ifndef GraphiteDir
  #define GraphiteDir "..\..\graphite-core-windows-x64"
#endif

#define MyAppName "QuietByte Office"
#define MyAppPublisher "Quiet Byte"
#define MyAppURL "https://github.com/quietbytehq/quietbyte-office"
#define MyAppExeName "DesktopEditors.exe"
#define GraphiteCoreExeName "graphite-core.exe"

[Setup]
; Fixed forever: Windows uses this to recognise upgrades of the same app.
AppId={{AC8BEC53-3122-444D-99CA-F69C4ECC7953}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=..\..\dist-pkg
OutputBaseFilename=quietbyte-office-{#MyAppVersion}-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=icons\quietbyte-office.ico
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={app}\quietbyte\icons\quietbyte-office.ico
LicenseFile=..\NOTICE
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a QuietByte Office icon on the desktop"; GroupDescription: "Additional icons:"; Flags: unchecked
Name: "autostart"; Description: "Start the mail service (for QuietByte Post) when I sign in"; GroupDescription: "Additional options:"
Name: "fileassoc"; Description: "Offer QuietByte Office for documents, spreadsheets, presentations and PDF files"; GroupDescription: "Additional options:"
Name: "mailto"; Description: "Register QuietByte Post as an email app (for email links)"; GroupDescription: "Additional options:"

[Files]
; ONLYOFFICE Desktop Editors (modified), unchanged apart from the patches listed in MODIFICATIONS.md
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; Mail tab (Graphite Mail): connection for the editors, local service and its web UI
Source: "..\onlyoffice\providers\graphite\*"; DestDir: "{app}\providers\graphite"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#GraphiteDir}\{#GraphiteCoreExeName}"; DestDir: "{app}\graphite-mail"; Flags: ignoreversion
Source: "{#GraphiteDir}\dist\*"; DestDir: "{app}\graphite-mail\dist"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\icons\scalable\quietbyte-post.svg"; DestDir: "{app}\graphite-mail\dist"; Flags: ignoreversion
; QuietByte splash (drawn by patch 0006) and icons
Source: "..\splash\splash.png"; DestDir: "{app}\quietbyte"; Flags: ignoreversion
Source: "..\splash\splash@2x.png"; DestDir: "{app}\quietbyte"; Flags: ignoreversion
Source: "icons\*.ico"; DestDir: "{app}\quietbyte\icons"; Flags: ignoreversion
; Notices
Source: "..\NOTICE"; DestDir: "{app}\quietbyte"; Flags: ignoreversion
Source: "..\..\MODIFICATIONS.md"; DestDir: "{app}\quietbyte"; Flags: ignoreversion

[Icons]
; Start menu: the start screen plus one entry per app, each with its own icon and start mode
Name: "{autoprograms}\{#MyAppName}\QuietByte Office"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-office.ico"; Comment: "Start screen for Write, Ledger, Deck, Proof and Post"
Name: "{autoprograms}\{#MyAppName}\QuietByte Write"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--force-use-window --new:word"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-write.ico"; Comment: "Create and edit documents"
Name: "{autoprograms}\{#MyAppName}\QuietByte Ledger"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--force-use-window --new:cell"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-ledger.ico"; Comment: "Create and edit spreadsheets"
Name: "{autoprograms}\{#MyAppName}\QuietByte Deck"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--force-use-window --new:slide"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-deck.ico"; Comment: "Create and edit presentations"
Name: "{autoprograms}\{#MyAppName}\QuietByte Proof"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--force-use-window"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-proof.ico"; Comment: "View and edit PDF files"
Name: "{autoprograms}\{#MyAppName}\QuietByte Post"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--open-mail"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-post.ico"; Comment: "Read and write email, powered by Graphite Mail"
Name: "{autodesktop}\QuietByte Office"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\quietbyte\icons\quietbyte-office.ico"; Tasks: desktopicon
; Mail service at sign-in. A Startup shortcut (not a Run key) because graphite-core serves its web UI
; from the dist folder next to it, so it needs this working folder.
Name: "{userstartup}\QuietByte mail service"; Filename: "{app}\graphite-mail\{#GraphiteCoreExeName}"; WorkingDir: "{app}\graphite-mail"; Flags: runminimized; Tasks: autostart

[Registry]
; --- Documents (.docx, .odt, .doc, .rtf, .txt) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Document"; ValueType: string; ValueName: ""; ValueData: "QuietByte Write document"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Document\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\quietbyte\icons\quietbyte-write.ico"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Document\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" --force-use-window ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.docx\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Document"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.odt\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Document"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.doc\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Document"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.rtf\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Document"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- Spreadsheets (.xlsx, .ods, .xls, .csv) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Spreadsheet"; ValueType: string; ValueName: ""; ValueData: "QuietByte Ledger spreadsheet"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Spreadsheet\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\quietbyte\icons\quietbyte-ledger.ico"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Spreadsheet\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" --force-use-window ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.xlsx\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Spreadsheet"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.ods\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Spreadsheet"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.xls\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Spreadsheet"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.csv\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Spreadsheet"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- Presentations (.pptx, .odp, .ppt) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Presentation"; ValueType: string; ValueName: ""; ValueData: "QuietByte Deck presentation"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Presentation\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\quietbyte\icons\quietbyte-deck.ico"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Presentation\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" --force-use-window ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.pptx\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Presentation"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.odp\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Presentation"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.ppt\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Presentation"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- PDF (.pdf) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Pdf"; ValueType: string; ValueName: ""; ValueData: "QuietByte Proof PDF"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Pdf\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\quietbyte\icons\quietbyte-proof.ico"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Pdf\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" --force-use-window ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.pdf\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Pdf"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- Mail (mailto:) ---
; Registers QuietByte Post as an email app. Clicking an email link opens the Mail tab with a new message
; (patch 0005). The user still chooses the default email app in Windows Settings.
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto"; ValueType: string; ValueName: ""; ValueData: "URL:MailTo Protocol"; Tasks: mailto; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""; Tasks: mailto
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\quietbyte\icons\quietbyte-post.ico"; Tasks: mailto
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" --open-mail ""%1"""; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Post"; ValueType: string; ValueName: ""; ValueData: "QuietByte Post"; Tasks: mailto; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Post\Capabilities"; ValueType: string; ValueName: "ApplicationName"; ValueData: "QuietByte Post"; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Post\Capabilities"; ValueType: string; ValueName: "ApplicationDescription"; ValueData: "Email in QuietByte Office, powered by Graphite Mail"; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Post\Capabilities"; ValueType: string; ValueName: "ApplicationIcon"; ValueData: "{app}\quietbyte\icons\quietbyte-post.ico"; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Post\Capabilities\URLAssociations"; ValueType: string; ValueName: "mailto"; ValueData: "QuietByteOffice.Mailto"; Tasks: mailto
Root: HKCU; Subkey: "Software\RegisteredApplications"; ValueType: string; ValueName: "QuietByte Post"; ValueData: "Software\Clients\Mail\QuietByte Post\Capabilities"; Tasks: mailto; Flags: uninsdeletevalue

[Run]
; Start the mail service straight away (afterwards it starts at sign-in via the Startup shortcut)
Filename: "{app}\graphite-mail\{#GraphiteCoreExeName}"; WorkingDir: "{app}\graphite-mail"; Flags: nowait runminimized skipifsilent; Tasks: autostart
Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Description: "Open QuietByte Office"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Stop the mail service before its files are removed
Filename: "{sys}\taskkill.exe"; Parameters: "/IM {#GraphiteCoreExeName} /F"; Flags: runhidden; RunOnceId: "StopGraphiteCore"

[Code]
// The splash shows this version (patch 0006 reads <app>\quietbyte\version).
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    SaveStringToFile(ExpandConstant('{app}\quietbyte\version'), '{#MyAppVersion}', False);
end;
