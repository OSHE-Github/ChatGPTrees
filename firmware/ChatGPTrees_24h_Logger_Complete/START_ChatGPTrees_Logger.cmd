@echo off
setlocal
cd /d "%~dp0"
echo =========================================
echo      Chat GPTrees 24-hour CSV Logger
 echo =========================================
echo.
echo Close Arduino Serial Monitor before starting!
echo Find your COM port in Arduino IDE: Tools ^> Port.
echo.
set /p "PORT=Arduino COM port (e.g. COM5): "
if "%PORT%"=="" (
  echo COM port is required.
  pause
  exit /b 1
)
echo.
echo 1 - One-minute test, then save CSV
 echo 2 - Full 24-hour capture
set /p "CHOICE=Choose 1 or 2: "
set "MODE=TEST"
if "%CHOICE%"=="2" set "MODE=24H"
echo.
echo Starting %MODE% on %PORT% ...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Capture_ChatGPTrees.ps1" -Port "%PORT%" -Mode "%MODE%"
echo.
echo Session ended. Look inside the Logs folder for your CSV.
pause
