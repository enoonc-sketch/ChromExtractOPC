@echo off
cd /d "%~dp0"
rem Open desktop window without auto-starting OPC UA server
if exist ChromExtractOPC.exe (
  start "" ChromExtractOPC.exe --settings
) else if exist dist\ChromExtractOPC.exe (
  start "" dist\ChromExtractOPC.exe --settings
) else if exist server_app.py (
  where pyw >nul 2>nul && (start "" pyw -3 server_app.py --settings & goto :eof)
  where pythonw >nul 2>nul && (start "" pythonw server_app.py --settings & goto :eof)
  echo Python or built EXE not found.
  pause
) else (
  echo ChromExtractOPC.exe not found.
  pause
)
