@echo off
setlocal

set "APP_DIR=%~dp0"

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%APP_DIR%start-app.ps1"

if errorlevel 1 (
  echo.
  echo Failed to start the app. Please check the error message above.
  pause
)
