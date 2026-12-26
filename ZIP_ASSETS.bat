@echo off
cd /d "%~dp0"
powershell -NoProfile -Command "Get-ChildItem Assets -Directory | ForEach-Object { if(Get-ChildItem $_.FullName -File){ Compress-Archive -Path $_.FullName,'Assets/credits.csv' -DestinationPath ($_.Name+'.zip') -Force } }"
pause
