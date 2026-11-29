@echo off
cd /d "%~dp0"
rem Security management menu (--admin) via CLI executable or Python script
if exist ChromExtractOPC-cli.exe (
  ChromExtractOPC-cli.exe --admin
) else if exist dist\ChromExtractOPC-cli.exe (
  dist\ChromExtractOPC-cli.exe --admin
) else if exist server_app.py (
  where py >nul 2>nul && (py -3 server_app.py --admin & goto :end)
  where python >nul 2>nul && (python server_app.py --admin & goto :end)
  echo Python or built EXE not found. Run build_exe.bat first.
  pause
) else (
  echo ChromExtractOPC-cli.exe or server_app.py not found.
)
:end
pause
