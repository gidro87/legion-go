@echo off
cd /d "%~dp0"
set /p NE=Path of the NoExcuse-FG folder: 
powershell -NoProfile -STA -ExecutionPolicy Bypass -File "%NE%\install_game.ps1" -GameDir "%~dp0fsr" -ExactDir -Uninstall
pause
