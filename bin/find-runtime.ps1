# Locate the real WorkBuddy Electron runtime on Windows.
# Since 5.12.x the top-level WorkBuddy.exe is only a launcher: under
# ELECTRON_RUN_AS_NODE=1 it prints activation-log lines and exits without
# running any script. The real binary lives in versions\<ver>\WorkBuddy-app.exe.
# Prints the newest such path, or nothing if none is found.

$ErrorActionPreference = 'SilentlyContinue'

$root = Join-Path $env:LOCALAPPDATA 'Programs\WorkBuddy\versions'
if (-not (Test-Path $root)) { exit 0 }

Get-ChildItem $root -Directory |
    Sort-Object { try { [version]$_.Name } catch { [version]'0.0' } } -Descending |
    ForEach-Object { Join-Path $_.FullName 'WorkBuddy-app.exe' } |
    Where-Object { Test-Path $_ } |
    Select-Object -First 1
