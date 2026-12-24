<#
.SYNOPSIS
  QuietByte Office: build the ONLYOFFICE Desktop Editors (tag v10.0.0.176 + our patches) on the Windows build VM.

.DESCRIPTION
  Windows counterpart of scripts/build.sh. Same rules: checks memory and disk first, one build at a time
  (lock file), at most 6 parallel jobs, low priority, full log, and never retries after a failure.
  See docs/BUILD-WINDOWS.md for the one-time setup (Visual Studio 2019 Build Tools, Qt 5.9.9 msvc, Python, Git).

.EXAMPLE
  .\scripts\windows\build.ps1 -Mode first         # first build: fetches every ONLYOFFICE repo at the tag
  .\scripts\windows\build.ps1 -Mode incremental   # later builds: keeps our patches, no clean, no update
#>
param(
  [Parameter(Mandatory = $true)][ValidateSet("first", "incremental")][string]$Mode,
  [string]$Root = "C:\qb",
  [string]$QtDir = "C:\Qt\5.9.9",
  [int]$Jobs = 6
)
$ErrorActionPreference = "Stop"
$Tag = "tags/v10.0.0.176"
$BuildTools = Join-Path $Root "src\build_tools"
$LogDir = Join-Path $Root "build-logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$Log = Join-Path $LogDir ("quietbyte-office-win-{0}.log" -f (Get-Date -Format "yyyyMMdd-HHmm"))

# --- checks: memory, disk, tools, one build at a time ---
$os = Get-CimInstance Win32_OperatingSystem
$freeMB = [math]::Round($os.FreePhysicalMemory / 1024)
$drive = (Get-Item $Root).PSDrive
$freeGB = [math]::Round($drive.Free / 1GB)
Write-Host "available RAM: $freeMB MB, free disk on $($drive.Name): $freeGB GB"
if ($freeMB -lt 9000) { Write-Host "STOP: need at least 9000 MB available memory"; exit 1 }
if ($freeGB -lt 60)   { Write-Host "STOP: need at least 60 GB free disk"; exit 1 }
foreach ($t in "python", "git") {
  if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { Write-Host "STOP: $t is not on PATH"; exit 1 }
}
if (-not (Test-Path (Join-Path $QtDir "msvc2019_64\bin\qmake.exe"))) {
  Write-Host "STOP: $QtDir\msvc2019_64\bin\qmake.exe not found (see docs/BUILD-WINDOWS.md, Qt step)"; exit 1
}
$Lock = Join-Path $LogDir ".build.lock"
try { $lockStream = [System.IO.File]::Open($Lock, "OpenOrCreate", "ReadWrite", "None") }
catch { Write-Host "STOP: another build holds $Lock"; exit 1 }

try {
  $env:QB_JOBS = "$Jobs"      # patch 0001: caps qmake/ninja jobs
  $update = if ($Mode -eq "first") { "1" } else { "0" }
  $clean  = if ($Mode -eq "first") { "1" } else { "0" }
  Write-Host "build $Mode started $(Get-Date) -> $Log"
  Push-Location $BuildTools
  # Low priority for everything this shell starts
  (Get-Process -Id $PID).PriorityClass = "BelowNormal"
  python configure.py --module desktop --platform win_64 --branch $Tag --update $update --clean $clean `
      --vs-version 2019 --qt-dir $QtDir 2>&1 | Tee-Object -FilePath $Log
  if ($LASTEXITCODE -ne 0) { throw "configure.py failed with exit code $LASTEXITCODE" }
  python make.py 2>&1 | Tee-Object -FilePath $Log -Append
  $rc = $LASTEXITCODE
  Pop-Location

  "== repo versions ==" | Tee-Object -FilePath $Log -Append
  Get-ChildItem (Join-Path $Root "src") -Directory | ForEach-Object {
    $v = git -C $_.FullName describe --tags --always 2>$null
    "{0}: {1}" -f $_.Name, $v | Tee-Object -FilePath $Log -Append
  }
  "build finished $(Get-Date) exit=$rc (no automatic retry)" | Tee-Object -FilePath $Log -Append
  exit $rc
}
catch {
  "build FAILED $(Get-Date): $_ (no automatic retry)" | Tee-Object -FilePath $Log -Append
  exit 1
}
finally {
  if ($lockStream) { $lockStream.Close() }
}
