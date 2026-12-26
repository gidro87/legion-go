@echo off
setlocal
cd /d "%~dp0"

if not exist "%~dp0vodka.exe" (
  echo ERROR: vodka.exe was not found.
  echo Extract this package into the existing VODKA folder.
  pause
  exit /b 1
)

if not exist "%~dp0.noexcuse-installed.json" (
  echo [1/2] Preparing VODKA and installing NoExcuse FSR components...
  powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Manual-Install-NoExcuse.ps1"
  if errorlevel 1 (
    echo.
    echo Setup failed. Check noexcuse-install.log and try again.
    pause
    exit /b 1
  )
)

echo [2/2] Starting VODKA...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0play.ps1"
if errorlevel 1 pause
endlocal
