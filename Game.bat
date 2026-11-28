@echo off
title FNF Standalone Launcher
cd /d "%~dp0"

echo Starting FNF local server...
start "FNF Server" /min node server.js
timeout /t 2 /nobreak >nul

set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" (
  echo Could not find Microsoft Edge!
  pause
  exit /b
)

start "" "%EDGE%" --user-data-dir="%TEMP%\FNF-Edge-Profile" --no-first-run --app=http://localhost:8021

echo Waiting for FNF to open...
timeout /t 1 /nobreak >nul

:WAIT_FOR_EDGE
powershell -NoProfile -Command "if (Get-CimInstance Win32_Process -Filter \"name='msedge.exe'\" | Where-Object { $_.CommandLine -like '*FNF-Edge-Profile*' }) { exit 0 } else { exit 1 }"
if not errorlevel 1 (
  timeout /t 2 /nobreak >nul
  goto WAIT_FOR_EDGE
)

echo FNF closed. Shutting down server...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8021 .*LISTENING"') do taskkill /f /pid %%a >nul 2>&1
exit