@echo off
setlocal
cd /d "%~dp0"
echo ============================================
echo   ChromExtractOPC - Installer (Desktop App)
echo ============================================
echo.
net session >nul 2>nul
if errorlevel 1 (
  echo Administrator privileges required. Right-click and run as Administrator.
  pause
  exit /b 1
)
if not exist "%~dp0ChromExtractOPC.exe" goto :missing
if not exist "%~dp0ChromExtractOPC-cli.exe" goto :missing

echo [1/5] Running selftest...
"%~dp0ChromExtractOPC-cli.exe" --no-pause --selftest
if errorlevel 1 (
  echo.
  echo Selftest failed. Check antivirus quarantine or allowlist this folder and retry.
  pause
  exit /b 1
)

set "DEST=C:\ChromExtractOPC"
echo.
echo [2/5] Installing to %DEST%...
tasklist /FI "IMAGENAME eq ChromExtractOPC.exe" 2>nul | find /I "ChromExtractOPC.exe" >nul
if not errorlevel 1 (
  echo Running ChromExtractOPC.exe detected. Close the window first, then press any key.
  pause
)
taskkill /IM ChromExtractOPC.exe /F >nul 2>nul
taskkill /IM ChromExtractOPC-cli.exe /F >nul 2>nul
rem Clean up legacy v2.8 or earlier scheduled task / Windows service if present
schtasks /End /TN ChromExtractOPC >nul 2>nul
schtasks /Delete /TN ChromExtractOPC /F >nul 2>nul
sc stop ChromExtractOPC >nul 2>nul
sc delete ChromExtractOPC >nul 2>nul
if /i not "%~dp0"=="%DEST%\" (
  robocopy "%~dp0." "%DEST%" /E /XF config.json /NFL /NDL /NJH /NJS /NP >nul
  if errorlevel 8 (
    echo Failed to copy files.
    pause
    exit /b 1
  )
  if not exist "%DEST%\config.json" copy /y "%~dp0config.json" "%DEST%\" >nul
)
icacls "%DEST%" /grant "%USERDOMAIN%\%USERNAME%:(OI)(CI)M" /T /C >nul

echo.
echo [3/5] Data directory (optional, e.g. D:\Maxum\Data):
set "WD="
set /p "WD=Enter data folder path (press Enter to skip): "
if defined WD (
  if "%WD:~-1%"=="\" set "WD=%WD:~0,-1%"
  "%DEST%\ChromExtractOPC-cli.exe" --no-pause --set-watch-dir "%WD%"
)

echo.
echo [4/5] Firewall allowlist (recommended, e.g. 192.168.1.0/24):
set "FW="
set /p "FW=Enter allowed client IP/CIDR (press Enter to skip): "
if defined FW call "%DEST%\setup-firewall.bat" "%FW%"

echo.
echo [5/5] Creating desktop and Start Menu shortcuts...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$w=New-Object -ComObject WScript.Shell; foreach($d in @([Environment]::GetFolderPath('CommonDesktopDirectory'),[Environment]::GetFolderPath('CommonPrograms'))){ $s=$w.CreateShortcut((Join-Path $d 'ChromExtractOPC.lnk')); $s.TargetPath='%DEST%\ChromExtractOPC.exe'; $s.WorkingDirectory='%DEST%'; $s.IconLocation='%DEST%\ChromExtractOPC.exe,0'; $s.Save() }"
if errorlevel 1 echo Shortcut creation failed. You can run %DEST%\ChromExtractOPC.exe directly.

echo.
echo ============================================
echo   Installation complete.
echo   App folder: %DEST%
echo   Config    : %DEST%\config.json
echo   Log file  : %DEST%\logs\server.log
echo   OPC UA    : opc.tcp://<host-ip>:4840/ChromExtract
echo   Uninstall : Run uninstall.bat as Administrator
echo ============================================
choice /c YN /n /m "Launch ChromExtractOPC now? (Y/N): "
if not errorlevel 2 start "" "%DEST%\ChromExtractOPC.exe"
exit /b 0

:missing
echo Missing ChromExtractOPC.exe or ChromExtractOPC-cli.exe. Copy the full folder before running.
pause
exit /b 1
