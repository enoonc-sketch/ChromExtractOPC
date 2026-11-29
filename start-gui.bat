@echo off
cd /d "%~dp0"
rem Launch desktop window (OPC UA server starts with the window and stops on close)
if exist ChromExtractOPC.exe (
  start "" ChromExtractOPC.exe
) else if exist dist\ChromExtractOPC.exe (
  start "" dist\ChromExtractOPC.exe
) else if exist server_app.py (
  where pyw >nul 2>nul && (start "" pyw -3 server_app.py & goto :eof)
  where pythonw >nul 2>nul && (start "" pythonw server_app.py & goto :eof)
  echo Python or built EXE not found. Run build_exe.bat first.
  pause
) else (
  echo ChromExtractOPC.exe not found.
  pause
)
