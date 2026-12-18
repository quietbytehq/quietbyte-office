; QuietByte Office - Inno Setup installer script (skeleton)
;
; TODO before any release build:
; - Generate a real AppId GUID and never change it afterwards.
; - Set the real version, build-output path and placeholder binary names.
; - Replace every TODO-FLAG with the real start-mode flag for that mode.
; - graphite-core takes no host/port flags: it always binds 127.0.0.1
;   only, and the port comes from the GRAPHITE_CORE_PORT environment
;   variable (default 47610). This installer relies on the default.
; - Add the license file to show during setup (AGPL v3 with ONLYOFFICE's
;   additional terms, plus the Apache 2.0 notice for Graphite Mail).
; - Decide code signing; unsigned installers will trigger SmartScreen.
; - Do not remove or replace ONLYOFFICE logos or legal notices, and do
;   not add any other logos. No SetupIconFile is set here on purpose.
;
; Install scope: per-user (no administrator rights). File associations
; are registered under HKCU as "Open with" choices (OpenWithProgids);
; the installer does not hijack the user's existing defaults. Users pick
; QuietByte Office in Windows Settings > Apps > Default apps.

#define MyAppName "QuietByte Office"
#define MyAppVersion "0.1.0"
#define MyAppPublisher "Quiet Byte"
#define MyAppExeName "quietbyte-office.exe"
#define GraphiteCoreExeName "graphite-core.exe"

[Setup]
; TODO: replace with a generated GUID, keeping the doubled opening brace.
AppId={{TODO-GENERATE-GUID}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
; TODO: add AppPublisherURL, AppSupportURL and AppUpdatesURL once they exist.
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
; TODO: confirm supported architectures (for example, whether arm64 is built).
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; TODO: set MinVersion once the minimum supported Windows version is known.
OutputBaseFilename=quietbyte-office-{#MyAppVersion}-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName={#MyAppName}
; TODO: confirm the icon index inside the shipped executable.
UninstallDisplayIcon={app}\{#MyAppExeName}
; TODO: uncomment once the license file exists in the repo.
; LicenseFile=TODO-license-file.txt

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "autostart"; Description: "Start graphite-core (Graphite Mail service) at login"; GroupDescription: "Additional options:"
Name: "fileassoc"; Description: "Register QuietByte Office for documents, spreadsheets, presentations and PDF files"; GroupDescription: "Additional options:"
Name: "mailto"; Description: "Register QuietByte Mail as an email app (mailto links)"; GroupDescription: "Additional options:"

[Files]
; TODO: replace TODO-build-output with the real Windows build output.
; The payload must include quietbyte-office.exe and graphite-core.exe,
; plus every library, resource, locale and license file they need.
Source: "TODO-build-output\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\NOTICE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}\QuietByte Documents"; Filename: "{app}\{#MyAppExeName}"; Parameters: "TODO-FLAG"; WorkingDir: "{app}"; Comment: "Create and edit documents"
Name: "{autoprograms}\{#MyAppName}\QuietByte Spreadsheets"; Filename: "{app}\{#MyAppExeName}"; Parameters: "TODO-FLAG"; WorkingDir: "{app}"; Comment: "Create and edit spreadsheets"
Name: "{autoprograms}\{#MyAppName}\QuietByte Presentations"; Filename: "{app}\{#MyAppExeName}"; Parameters: "TODO-FLAG"; WorkingDir: "{app}"; Comment: "Create and edit presentations"
Name: "{autoprograms}\{#MyAppName}\QuietByte PDF"; Filename: "{app}\{#MyAppExeName}"; Parameters: "TODO-FLAG"; WorkingDir: "{app}"; Comment: "View and edit PDF files"
Name: "{autoprograms}\{#MyAppName}\QuietByte Mail"; Filename: "{app}\{#MyAppExeName}"; Parameters: "TODO-FLAG"; WorkingDir: "{app}"; Comment: "Read and write email, powered by Graphite Mail"

[Registry]
; --- graphite-core at login (per-user Run entry) ---
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "QuietByteGraphiteCore"; ValueData: """{app}\{#GraphiteCoreExeName}"""; Tasks: autostart; Flags: uninsdeletevalue

; --- Documents (.docx, .odt) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Document"; ValueType: string; ValueName: ""; ValueData: "QuietByte Document"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Document\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Document\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" TODO-FLAG ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.docx\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Document"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.odt\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Document"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- Spreadsheets (.xlsx, .ods) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Spreadsheet"; ValueType: string; ValueName: ""; ValueData: "QuietByte Spreadsheet"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Spreadsheet\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Spreadsheet\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" TODO-FLAG ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.xlsx\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Spreadsheet"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.ods\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Spreadsheet"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- Presentations (.pptx, .odp) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Presentation"; ValueType: string; ValueName: ""; ValueData: "QuietByte Presentation"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Presentation\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Presentation\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" TODO-FLAG ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.pptx\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Presentation"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue
Root: HKCU; Subkey: "Software\Classes\.odp\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Presentation"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- PDF (.pdf) ---
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Pdf"; ValueType: string; ValueName: ""; ValueData: "QuietByte PDF"; Tasks: fileassoc; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Pdf\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Pdf\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" TODO-FLAG ""%1"""; Tasks: fileassoc
Root: HKCU; Subkey: "Software\Classes\.pdf\OpenWithProgids"; ValueType: string; ValueName: "QuietByteOffice.Pdf"; ValueData: ""; Tasks: fileassoc; Flags: uninsdeletevalue

; --- Mail (mailto:) ---
; Registers QuietByte Mail as a mail client. The user still chooses the
; default email app in Windows Settings; setup cannot force that choice.
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto"; ValueType: string; ValueName: ""; ValueData: "QuietByte Mail Link"; Tasks: mailto; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Tasks: mailto
Root: HKCU; Subkey: "Software\Classes\QuietByteOffice.Mailto\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" TODO-FLAG ""%1"""; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Mail"; ValueType: string; ValueName: ""; ValueData: "QuietByte Mail"; Tasks: mailto; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Mail\Capabilities"; ValueType: string; ValueName: "ApplicationName"; ValueData: "QuietByte Mail"; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Mail\Capabilities"; ValueType: string; ValueName: "ApplicationDescription"; ValueData: "Email in QuietByte Office, powered by Graphite Mail"; Tasks: mailto
Root: HKCU; Subkey: "Software\Clients\Mail\QuietByte Mail\Capabilities\URLAssociations"; ValueType: string; ValueName: "mailto"; ValueData: "QuietByteOffice.Mailto"; Tasks: mailto
Root: HKCU; Subkey: "Software\RegisteredApplications"; ValueType: string; ValueName: "QuietByte Mail"; ValueData: "Software\Clients\Mail\QuietByte Mail\Capabilities"; Tasks: mailto; Flags: uninsdeletevalue

[Run]
; TODO: confirm whether graphite-core should also start right after
; setup, or only at next login via the Run entry above.
Filename: "{app}\{#GraphiteCoreExeName}"; Description: "Start graphite-core now"; Tasks: autostart; Flags: nowait postinstall skipifsilent

[UninstallRun]
; TODO: replace with the real stop mechanism for graphite-core
; (for example a --stop flag or a named mutex/event), and confirm the
; placeholder binary name. taskkill is a blunt skeleton placeholder.
Filename: "{sys}\taskkill.exe"; Parameters: "/IM {#GraphiteCoreExeName} /F"; Flags: runhidden; RunOnceId: "StopGraphiteCore"
