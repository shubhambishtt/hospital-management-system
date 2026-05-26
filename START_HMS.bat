@echo off
setlocal
cd /d "%~dp0"

if exist "%~dp0START_HMS.ps1" (
    echo Starting GraphiCare HMS via PowerShell helper...
    start "" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0START_HMS.ps1"
    exit /b 0
)

echo START_HMS.ps1 not found — falling back to legacy startup.

:: Legacy startup: start backend and node-service in separate windows
if not defined JAVA_HOME (
    if exist "C:\Program Files\Java\jdk-26\bin\java.exe" (
        set "JAVA_HOME=C:\Program Files\Java\jdk-26"
    ) else if exist "C:\Program Files (x86)\Java\jdk-26\bin\java.exe" (
        set "JAVA_HOME=C:\Program Files (x86)\Java\jdk-26"
    ) else (
        for /f "delims=" %%J in ('where java 2^>nul') do (
            if exist "%%~dpJ..\bin\java.exe" (
                set "JAVA_HOME=%%~dpJ.."
                goto :JAVA_HOME_SET
            )
        )
    )
)
:JAVA_HOME_SET

echo [*] Preparing Node.js Service...
cd /d "%~dp0node-service"
call npm install
cd /d "%~dp0"

echo [*] Starting Java Backend (Spring Boot)...
start "HMS-Java-Backend" cmd /k "cd /d "%~dp0backend" && call run-backend.bat"

echo [*] Starting Node.js Service...
start "HMS-Node-Service" cmd /k "cd /d "%~dp0node-service" && npm start"

echo Waiting for services to initialize...
timeout /t 10 /nobreak >nul

start "" "http://127.0.0.1:5000/index.html"

echo System startup initiated. Check the service windows for logs.
pause
