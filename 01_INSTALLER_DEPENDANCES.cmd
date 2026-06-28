@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo ============================================================
echo Verification / installation dependances FTR local
echo ============================================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo ERREUR: Node.js n'est pas installe sur ce PC.
  echo Installer Node.js LTS puis relancer ce fichier.
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo ERREUR: npm est introuvable.
  pause
  exit /b 1
)

call npm install --registry=https://registry.npmjs.org
if errorlevel 1 (
  echo ERREUR: installation npm echouee.
  pause
  exit /b 1
)

echo.
echo Installation terminee sur ce PC.
pause
