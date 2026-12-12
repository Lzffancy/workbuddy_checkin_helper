@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
title WorkBuddy Check-in

rem ---------------------------------------------------------------
rem  WorkBuddy daily check-in + buddy travel  (Windows one-click)
rem  中文说明见压缩包里的  01-使用说明.md
rem ---------------------------------------------------------------

set "EXE="

if defined WORKBUDDY_EXE if exist "%WORKBUDDY_EXE%" set "EXE=%WORKBUDDY_EXE%"

rem Since 5.12.x the top-level WorkBuddy.exe is only a launcher, so try the
rem versioned Electron binary first.
if not defined EXE for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0find-runtime.ps1"`) do set "EXE=%%P"

if not defined EXE if exist "%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe" set "EXE=%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe"
if not defined EXE if exist "%ProgramFiles%\WorkBuddy\WorkBuddy.exe" set "EXE=%ProgramFiles%\WorkBuddy\WorkBuddy.exe"

if not defined EXE for %%D in (C D E F G) do (
  if not defined EXE if exist "%%D:\WorkBuddy\WorkBuddy.exe" set "EXE=%%D:\WorkBuddy\WorkBuddy.exe"
  if not defined EXE if exist "%%D:\Program Files\WorkBuddy\WorkBuddy.exe" set "EXE=%%D:\Program Files\WorkBuddy\WorkBuddy.exe"
)

if not defined EXE goto :nofound

echo.
echo [runtime] %EXE%
echo [status ] running, please wait...
echo.

set "WORKBUDDY_EXE=%EXE%"
set "ELECTRON_RUN_AS_NODE=1"
"%EXE%" "%~dp0wb_buddy_auto.js" %*
set "RC=%ERRORLEVEL%"

echo.
if /i "%~1"=="--doctor" goto :docend
echo [done] see fields: report / travel.claim / travel.dispatch
echo [tip ] paste the JSON to your WorkBuddy assistant if you need it explained.
goto :done

:docend
echo [done] doctor mode: result=AUTH_READY means everything is ready.
echo [note] doctor mode always exits with code 1. That is normal.

:done
echo.
pause
exit /b %RC%

:nofound
echo.
echo [ERROR] WorkBuddy desktop client was not found.
echo.
echo   Make sure WorkBuddy desktop is installed and signed in.
echo   If it is installed in a custom folder, run this in cmd:
echo.
echo       set WORKBUDDY_EXE=full\path\to\WorkBuddy.exe
echo       run-windows.bat
echo.
pause
exit /b 1
