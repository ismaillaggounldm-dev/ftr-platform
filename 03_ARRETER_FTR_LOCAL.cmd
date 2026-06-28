@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
if exist "%~dp0ftr-local.config" (
  for /f "usebackq tokens=1,* delims==" %%A in ("%~dp0ftr-local.config") do (
    if not "%%A"=="" set "%%A=%%B"
  )
)
if "%PORT%"=="" set "PORT=3867"
echo Arret de FTR local sur le port %PORT%...
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":%PORT%" ^| findstr "LISTENING"') do (
  taskkill /PID %%P /F >nul 2>nul
)
echo Termine.
pause
