@echo off
setlocal
cd /d "%~dp0"

rem Find a usable Python 3.10+ (skip Windows Store stub)
set "PY="
py -3 -c "import sys; sys.exit(0 if sys.version_info>=(3,10) else 1)" >nul 2>nul && set "PY=py -3"
if not defined PY python -c "import sys; sys.exit(0 if sys.version_info>=(3,10) else 1)" >nul 2>nul && set "PY=python"
if not defined PY goto :nopy

set "VER=?"
for /f "delims=" %%v in ('%PY% -c "import chrom_core; print(chrom_core.__version__)"') do set "VER=%%v"

echo ============================================
echo   ChromExtractOPC - Build EXE
echo   Version: v%VER%
echo ============================================
echo.
echo Python executable:
%PY% --version
echo.

if exist build_env\Scripts\python.exe (
  echo [1/4] Reusing existing build_env...
) else (
  echo [1/4] Creating virtual environment build_env...
  %PY% -m venv build_env
  if errorlevel 1 goto :fail
)

echo [2/4] Installing dependencies and running tests...
build_env\Scripts\python -m pip install --disable-pip-version-check --upgrade pip -q
if errorlevel 1 goto :fail
build_env\Scripts\python -m pip install --disable-pip-version-check -r requirements.txt -q
if errorlevel 1 goto :fail

build_env\Scripts\python -m unittest discover -s tests
if errorlevel 1 goto :fail

echo [3/4] Building two EXEs with PyInstaller...
echo       ChromExtractOPC.exe     = GUI desktop app (--windowed)
echo       ChromExtractOPC-cli.exe = CLI tool (--console)
if exist dist\ChromExtractOPC.exe del /q dist\ChromExtractOPC.exe
if exist dist\ChromExtractOPC-cli.exe del /q dist\ChromExtractOPC-cli.exe
build_env\Scripts\python -m PyInstaller --noconfirm --clean --onefile --windowed --noupx ^
  --name ChromExtractOPC ^
  --icon assets\app.ico ^
  --add-data "assets\app.ico;assets" ^
  --collect-all asyncua ^
  --hidden-import tkinter ^
  --hidden-import demo_data ^
  --hidden-import web_settings ^
  --hidden-import desktop_ui ^
  --hidden-import desktop_features ^
  --hidden-import commscan ^
  --hidden-import i18n ^
  --hidden-import backup_tools ^
  --hidden-import history ^
  --hidden-import peaks ^
  --hidden-import modbus_server ^
  --hidden-import reports ^
  --hidden-import audit ^
  --hidden-import ui_layout ^
  --hidden-import theme ^
  --hidden-import config_tools ^
  --hidden-import alerts ^
  --hidden-import nettest ^
  --hidden-import modbus_tools ^
  --hidden-import stability ^
  --hidden-import probes ^
  --hidden-import drivercheck ^
  --hidden-import envwatch ^
  --hidden-import instance_lock ^
  --collect-submodules serial ^
  server_app.py
if errorlevel 1 goto :fail

build_env\Scripts\python -m PyInstaller --noconfirm --onefile --console --noupx ^
  --name ChromExtractOPC-cli ^
  --icon assets\app.ico ^
  --add-data "assets\app.ico;assets" ^
  --collect-all asyncua ^
  --hidden-import tkinter ^
  --hidden-import demo_data ^
  --hidden-import web_settings ^
  --hidden-import desktop_ui ^
  --hidden-import desktop_features ^
  --hidden-import commscan ^
  --hidden-import i18n ^
  --hidden-import backup_tools ^
  --hidden-import history ^
  --hidden-import peaks ^
  --hidden-import modbus_server ^
  --hidden-import reports ^
  --hidden-import audit ^
  --hidden-import ui_layout ^
  --hidden-import theme ^
  --hidden-import config_tools ^
  --hidden-import alerts ^
  --hidden-import nettest ^
  --hidden-import modbus_tools ^
  --hidden-import stability ^
  --hidden-import probes ^
  --hidden-import drivercheck ^
  --hidden-import envwatch ^
  --hidden-import instance_lock ^
  --collect-submodules serial ^
  server_app.py
if errorlevel 1 goto :fail
if not exist dist\ChromExtractOPC.exe goto :fail
if not exist dist\ChromExtractOPC-cli.exe goto :fail

rem Optional code signing
powershell -NoProfile -ExecutionPolicy Bypass -File sign.ps1 -Check
if not errorlevel 2 (
  echo       Signing EXEs...
  powershell -NoProfile -ExecutionPolicy Bypass -File sign.ps1 dist\ChromExtractOPC.exe
  if errorlevel 1 goto :fail
  powershell -NoProfile -ExecutionPolicy Bypass -File sign.ps1 dist\ChromExtractOPC-cli.exe
  if errorlevel 1 goto :fail
)

echo [4/4] Verifying built EXEs...
dist\ChromExtractOPC-cli.exe --version
if errorlevel 1 goto :badexe
dist\ChromExtractOPC-cli.exe --no-pause --selftest
if errorlevel 1 goto :badexe

if not exist dist\config.json copy /y config.json dist\ >nul
for %%f in ("install.bat" "uninstall.bat" "start-gui.bat" "security.bat" "open-settings.bat" "setup-firewall.bat" "OPCUA-Guide.md" "Security-Check-Report.md" "README.md") do (
  if exist "%%~f" copy /y "%%~f" dist\ >nul
)
powershell -NoProfile -Command "(Get-FileHash dist\ChromExtractOPC.exe -Algorithm SHA256).Hash | Out-File -Encoding ascii dist\ChromExtractOPC.exe.sha256"
powershell -NoProfile -Command "(Get-FileHash dist\ChromExtractOPC-cli.exe -Algorithm SHA256).Hash | Out-File -Encoding ascii dist\ChromExtractOPC-cli.exe.sha256"

echo.
echo ============================================
echo   Build finished and selftest passed.
echo   Copy dist folder to target PC and run
echo   "install.bat" as Administrator.
echo ============================================
pause
exit /b 0

:nopy
echo Python 3.10+ was not found.
echo Install from: https://www.python.org/downloads/
echo Check "Add python.exe to PATH" during installation.
pause
exit /b 1

:badexe
echo.
echo Build produced EXEs, but selftest failed.
echo Check antivirus quarantine or allowlist this folder and retry.
pause
exit /b 1

:fail
echo.
echo Build failed. Check the error output above.
pause
exit /b 1