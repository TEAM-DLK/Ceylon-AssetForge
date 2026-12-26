@echo off
cd /d "%~dp0"
set /p CONTACT=Contact email (optional, shared with API providers): 
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Materials.ps1" -Contact "%CONTACT%"
pause
