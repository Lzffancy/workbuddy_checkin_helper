@echo off
rem Silent entry point for the Startup folder / Task Scheduler.
rem Logs to checkin.log next to this file.
chcp 65001 >nul
setlocal

set "EXE="

rem Since 5.12.x the top-level WorkBuddy.exe is only a launcher (it prints
rem activation-log lines and exits without running the script), so prefer the
rem versioned Electron binary first.
for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\find-runtime.ps1"`) do set "EXE=%%P"

if not defined EXE if exist "%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe" set "EXE=%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe"
if not defined EXE if exist "%ProgramFiles%\WorkBuddy\WorkBuddy.exe" set "EXE=%ProgramFiles%\WorkBuddy\WorkBuddy.exe"

if not defined EXE (
  echo [%DATE% %TIME%] RUNTIME_NOT_FOUND >> "%~dp0checkin.log"
  exit /b 1
)

set "ELECTRON_RUN_AS_NODE=1"
echo ---- %DATE% %TIME% ---- >> "%~dp0checkin.log"
"%EXE%" "%~dp0bin\wb_buddy_auto.js" >> "%~dp0checkin.log" 2>&1
exit /b %ERRORLEVEL%
