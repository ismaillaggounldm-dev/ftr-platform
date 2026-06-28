@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo Creation du raccourci bureau local...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$Desktop=[Environment]::GetFolderPath('Desktop');" ^
  "$Wsh=New-Object -ComObject WScript.Shell;" ^
  "$Shortcut=$Wsh.CreateShortcut((Join-Path $Desktop 'Ouvrir FTR Local.lnk'));" ^
  "$Shortcut.TargetPath=(Join-Path '%~dp0' 'CLIQUEZ_ICI_OUVRIR_FTR.cmd');" ^
  "$Shortcut.WorkingDirectory='%~dp0';" ^
  "$Shortcut.IconLocation='%SystemRoot%\System32\shell32.dll,220';" ^
  "$Shortcut.Save();" ^
  "$Shortcut2=$Wsh.CreateShortcut((Join-Path $Desktop 'Arreter FTR Local.lnk'));" ^
  "$Shortcut2.TargetPath=(Join-Path '%~dp0' '03_ARRETER_FTR_LOCAL.cmd');" ^
  "$Shortcut2.WorkingDirectory='%~dp0';" ^
  "$Shortcut2.IconLocation='%SystemRoot%\System32\shell32.dll,131';" ^
  "$Shortcut2.Save();"

echo Raccourcis crees sur le bureau.
pause
