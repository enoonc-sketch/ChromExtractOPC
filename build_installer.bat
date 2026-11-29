@echo off
setlocal
cd /d "%~dp0"
rem Build installer dist-installer\ChromExtractOPC-Setup-<ver>.exe
rem Requires build_exe.bat first and Inno Setup 6.3+

set "MISSING="
if not exist dist\ChromExtractOPC.exe set "MISSING=1"
if not exist dist\ChromExtractOPC-cli.exe set "MISSING=1"
if defined MISSING (
  echo Missing dist\ChromExtractOPC.exe or dist\ChromExtractOPC-cli.exe. Run build_exe.bat first.
  pause
  exit /b 1
)

set "ISCC="
for %%p in ("%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" "%ProgramFiles%\Inno Setup 6\ISCC.exe" "%LocalAppData%\Programs\Inno Setup 6\ISCC.exe") do (
  if exist "%%~p" set "ISCC=%%~p"
)
if not defined ISCC (
  where iscc >nul 2>nul && set "ISCC=iscc"
)
if not defined ISCC (
  echo Inno Setup was not found. Install Inno Setup 6.3+ or run: winget install JRSoftware.InnoSetup
  pause
  exit /b 1
)

set "VER=0"
for /f "tokens=2" %%v in ('dist\ChromExtractOPC-cli.exe --version') do set "VER=%%v"
echo Building installer v%VER%...

set "SIGNARGS="
powershell -NoProfile -ExecutionPolicy Bypass -File sign.ps1 -Check
if not errorlevel 2 (
  set SIGNARGS=/DSIGN "/Ssigntool=powershell.exe -NoProfile -ExecutionPolicy Bypass -File $q%~dp0sign.ps1$q $f"
)

"%ISCC%" /Qp /DMyAppVersion=%VER% %SIGNARGS% installer\ChromExtractOPC.iss
if errorlevel 1 (
  echo ISCC build failed. Ensure Inno Setup 6.3+ is installed.
  pause
  exit /b 1
)

powershell -NoProfile -Command "Get-ChildItem dist-installer\*.exe | ForEach-Object { (Get-FileHash $_.FullName -Algorithm SHA256).Hash | Out-File -Encoding ascii ($_.FullName + '.sha256') }"
echo.
echo Done: dist-installer\ChromExtractOPC-Setup-%VER%.exe
pause
