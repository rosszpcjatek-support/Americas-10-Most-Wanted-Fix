@echo off
title America's 10 Most Wanted Fix - remove
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix\install.ps1" -Uninstall %*
echo.
pause
