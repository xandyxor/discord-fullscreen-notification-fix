@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Fix.ps1" -Action Uninstall
pause
