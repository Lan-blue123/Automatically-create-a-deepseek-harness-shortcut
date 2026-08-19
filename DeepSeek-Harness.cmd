@echo off
title DeepSeek Harness (portable)
setlocal

set "SELF=%~f0"
set "SELF_DIR=%~dp0"
set "ICO=%SELF_DIR%deepseek.ico"
set "DSH_URL=http://127.0.0.1:3080"
set "DSH_PORT=3080"

REM ---- Create/refresh a desktop shortcut pointing to this script, with the DeepSeek icon ----
powershell -NoProfile -ExecutionPolicy Bypass -Command "$w=New-Object -ComObject WScript.Shell; $d=[Environment]::GetFolderPath('Desktop'); $l=$w.CreateShortcut((Join-Path $d 'DeepSeek Harness (portable).lnk')); $l.TargetPath='%SELF%'; $l.WorkingDirectory='%SELF_DIR%'; $l.IconLocation='%ICO%,0'; $l.Description='Start DeepSeek Harness web UI (%DSH_URL%)'; $l.Save()" >nul 2>&1

REM ---- Locate the npm/npx command used to run dsh ----
set "NPM_CMD="
for /f "delims=" %%i in ('where npx.cmd 2^>nul') do if not defined NPM_CMD set "NPM_CMD=%%i"
if not defined NPM_CMD (
  set "NODE_EXE="
  for /f "delims=" %%i in ('where node.exe 2^>nul') do if not defined NODE_EXE set "NODE_EXE=%%i"
  if not defined NODE_EXE (
    for %%p in ("%ProgramFiles%\nodejs\node.exe" "%ProgramFiles(x86)%\nodejs\node.exe" "%LocalAppData%\Programs\nodejs\node.exe" "%APPDATA%\npm\node.exe" "C:\Program Files\nodejs\node.exe") do (
      if not defined NODE_EXE if exist "%%~p" set "NODE_EXE=%%~p"
    )
  )
  if defined NODE_EXE (
    for %%D in ("%NODE_EXE%") do if exist "%%~dpDnpx.cmd" set "NPM_CMD=%%~dpDnpx.cmd"
  )
)
if not defined NPM_CMD (
  echo [DeepSeek Harness] npm/npx not found. Install Node.js from https://nodejs.org/ and run again.
  pause
  exit /b 1
)

REM ---- If DSH is already running on the web port, just open the browser ----
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Get-NetTCPConnection -State Listen -LocalPort %DSH_PORT% -ErrorAction Stop | Out-Null; exit 0 } catch { exit 1 }" >nul 2>&1
if %errorlevel%==0 (
  echo [DeepSeek Harness] Already running at %DSH_URL% - opening browser.
  start "" "%DSH_URL%"
  exit /b 0
)

REM ---- Start the DeepSeek Harness web UI ----
cd /d "%USERPROFILE%"
echo [DeepSeek Harness] Starting web UI ... (press Ctrl+C to stop)
echo [DeepSeek Harness] First run on a new machine downloads the package via npm (needs internet).
start "" /b powershell -NoProfile -ExecutionPolicy Bypass -Command "for($i=0; $i -lt 240; $i++){ try { Get-NetTCPConnection -State Listen -LocalPort %DSH_PORT% -ErrorAction Stop | Out-Null; Start-Process '%DSH_URL%'; break } catch { Start-Sleep -Milliseconds 500 } }"
call "%NPM_CMD%" --yes @deepseek-ai/dsh web
echo.
echo [DeepSeek Harness] exited with code %errorlevel%
pause
