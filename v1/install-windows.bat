@echo off
rem Double-click to run install-windows.ps1 in the same folder.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1" %*
echo.
pause
