@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"

if exist "%~dp0ftr-local.config" (
  for /f "usebackq tokens=1,* delims==" %%A in ("%~dp0ftr-local.config") do (
    if not "%%A"=="" set "%%A=%%B"
  )
)

if "%PORT%"=="" set "PORT=3867"
if "%ADMIN_LOGIN_PATH%"=="" set "ADMIN_LOGIN_PATH=ldmimportation"

set "HOST=127.0.0.1"
set "FTR_DATA_DIR=%~dp0data"
set "FTR_GENERATED_DIR=%~dp0generated"
set "FTR_UPLOADS_DIR=%~dp0uploads"
set "FTR_TEMPLATES_DIR=%~dp0templates"
set "APP_BASE_URL=http://127.0.0.1:%PORT%"

if not exist "%~dp0logs" mkdir "%~dp0logs"

echo ============================================================ >> "%~dp0logs\ftr-server.log"
echo Demarrage FTR local - %DATE% %TIME% >> "%~dp0logs\ftr-server.log"
echo Dossier: %~dp0 >> "%~dp0logs\ftr-server.log"
echo Port: %PORT% >> "%~dp0logs\ftr-server.log"
echo ============================================================ >> "%~dp0logs\ftr-server.log"

node server.js >> "%~dp0logs\ftr-server.log" 2>&1

echo. >> "%~dp0logs\ftr-server.log"
echo Arret serveur - %DATE% %TIME% >> "%~dp0logs\ftr-server.log"
