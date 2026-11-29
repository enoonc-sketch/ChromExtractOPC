@echo off
setlocal
cd /d "%~dp0"
net session >nul 2>nul
if errorlevel 1 (
  echo Administrator privileges required. Right-click and run as Administrator.
  pause
  exit /b 1
)
echo This will stop running processes, remove shortcuts and firewall rule,
echo and clean up legacy scheduled tasks or Windows services if present.
echo Program files, config, logs, and certs are kept unless removed manually.
pause
taskkill /IM ChromExtractOPC.exe /F >nul 2>nul
taskkill /IM ChromExtractOPC-cli.exe /F >nul 2>nul
rem Legacy v2.8 or earlier cleanup
schtasks /End /TN ChromExtractOPC >nul 2>nul
schtasks /Delete /TN ChromExtractOPC /F >nul 2>nul
sc stop ChromExtractOPC >nul 2>nul
sc delete ChromExtractOPC >nul 2>nul
netsh advfirewall firewall delete rule name="ChromExtractOPC-4840" >nul 2>nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "foreach($d in @([Environment]::GetFolderPath('CommonDesktopDirectory'),[Environment]::GetFolderPath('CommonPrograms'),[Environment]::GetFolderPath('Startup'))){ Remove-Item -LiteralPath (Join-Path $d 'ChromExtractOPC.lnk') -ErrorAction SilentlyContinue }"
echo.
echo Uninstall cleanup finished.
pause
