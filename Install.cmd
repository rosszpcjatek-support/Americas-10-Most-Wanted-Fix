@echo off
title America's 10 Most Wanted Fix
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fix\install.ps1" %*
echo.
pause
