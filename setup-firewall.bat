@echo off
setlocal
rem Configure Windows Firewall rule for OPC UA port with explicit remote IP/CIDR
rem Usage (run as Administrator):
rem   setup-firewall.bat 192.168.1.0/24
rem   setup-firewall.bat "192.168.1.20,192.168.1.21"
rem   setup-firewall.bat remove
net session >nul 2>nul
if errorlevel 1 (
  echo Administrator privileges required. Right-click and run as Administrator.
  pause
  exit /b 1
)
set "RULE=ChromExtractOPC-4840"
if /i "%~1"=="remove" (
  netsh advfirewall firewall delete rule name="%RULE%"
  pause
  exit /b 0
)
if "%~1"=="" (
  echo Specify allowed client IP/CIDR, e.g.:
  echo   setup-firewall.bat 192.168.1.0/24
  pause
  exit /b 1
)
set "PORT=4840"
if not "%~2"=="" set "PORT=%~2"
netsh advfirewall firewall delete rule name="%RULE%" >nul 2>nul
netsh advfirewall firewall add rule name="%RULE%" dir=in action=allow protocol=TCP localport=%PORT% remoteip=%~1 profile=any
if errorlevel 1 (echo Failed to add firewall rule.& pause & exit /b 1)
echo.
echo Allowed %~1 on TCP port %PORT%.
pause
