@echo off
:: Hikvision Attendance System - Auto Start
:: Runs hidden via run_hidden.vbs

cd /d "%~dp0"

:: running.lock stays open while the program runs.
:: A second copy cannot open it, so it exits without doing anything.
2>nul (9>"running.lock" call :START)
exit /b

:START
:: Keep old logs. Start a new file only when it is bigger than 5 MB
for %%F in (service_log.txt) do if %%~zF GTR 5000000 move /y service_log.txt service_log.old.txt >nul

echo [START] System initiated at %date% %time% >> service_log.txt

node index.js >> service_log.txt 2>&1

echo [CRASH] Script stopped at %date% %time% >> service_log.txt
echo [INFO] Restarting in 10 seconds... >> service_log.txt
timeout /t 10 /nobreak >nul

goto START
