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

if not exist "%~dp0logs" mkdir "%~dp0logs"
if not exist "%~dp0data" mkdir "%~dp0data"
if not exist "%~dp0generated" mkdir "%~dp0generated"
if not exist "%~dp0uploads" mkdir "%~dp0uploads"
if not exist "%~dp0templates" mkdir "%~dp0templates"

echo ============================================================
echo Lancement FTR local sur ce PC
echo Dossier : %~dp0
echo Port    : %PORT%
echo ============================================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo ERREUR: Node.js n'est pas installe sur ce PC.
  echo.
  echo Solution: installer Node.js LTS sur ce PC, puis relancer ce fichier.
  echo Si winget est disponible, une installation automatique peut etre tentee.
  echo.
  where winget >nul 2>nul
  if not errorlevel 1 (
    set /p INSTALL_NODE=Installer Node.js automatiquement avec winget ? O/N : 
    if /I "%INSTALL_NODE%"=="O" (
      winget install OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
      echo.
      echo Ferme cette fenetre puis relance CLIQUEZ_ICI_OUVRIR_FTR.cmd
    )
  )
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo ERREUR: npm est introuvable. Reinstaller Node.js LTS avec npm inclus.
  pause
  exit /b 1
)

if not exist "%~dp0node_modules" (
  echo Installation automatique des dependances npm...
  echo Cette etape se fait une seule fois sur ce PC.
  call npm install --registry=https://registry.npmjs.org
  if errorlevel 1 (
    echo.
    echo ERREUR: installation npm echouee.
    echo Voir le fichier logs\ftr-server.log si disponible.
    pause
    exit /b 1
  )
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$port=$env:PORT; $ok=$false; try { $r=Invoke-RestMethod -Uri ('http://127.0.0.1:'+$port+'/api/health') -TimeoutSec 1; if($r.app -eq 'ftr-platform'){ $ok=$true } } catch { }; if($ok){ exit 0 } else { exit 1 }"
if errorlevel 1 (
  echo Demarrage du serveur local FTR...
  start "FTR Local" /min cmd /c ""%~dp0FTR_SERVER_LOCAL.cmd""
) else (
  echo FTR est deja demarre sur ce PC.
)

echo Verification du demarrage...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$port=$env:PORT; $ok=$false; for($i=0; $i -lt 40; $i++){ try { $r=Invoke-RestMethod -Uri ('http://127.0.0.1:'+$port+'/api/health') -TimeoutSec 1; if($r.app -eq 'ftr-platform'){ $ok=$true; break } } catch { Start-Sleep -Milliseconds 500 } }; if($ok){ exit 0 } else { exit 1 }"
if errorlevel 1 (
  echo.
  echo ERREUR: FTR n'a pas demarre correctement.
  echo Le fichier de log va s'ouvrir maintenant.
  if exist "%~dp0logs\ftr-server.log" start notepad "%~dp0logs\ftr-server.log"
  pause
  exit /b 1
)

start "" "http://127.0.0.1:%PORT%/%ADMIN_LOGIN_PATH%"
exit /b 0
