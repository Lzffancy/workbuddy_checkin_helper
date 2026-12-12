@echo off
chcp 65001 >nul
setlocal
set "EXE=%LOCALAPPDATA%\Programs\WorkBuddy\WorkBuddy.exe"
if not exist "%EXE%" set "EXE=%ProgramFiles%\WorkBuddy\WorkBuddy.exe"
if not exist "%EXE%" (
  echo [%DATE% %TIME%] RUNTIME_NOT_FOUND >> "%~dp0checkin.log"
  exit /b 1
)
set "ELECTRON_RUN_AS_NODE=1"
echo ---- %DATE% %TIME% ---- >> "%~dp0checkin.log"
"%EXE%" "%~dp0bin\wb_buddy_auto.js" >> "%~dp0checkin.log" 2>&1
exit /b %ERRORLEVEL%
