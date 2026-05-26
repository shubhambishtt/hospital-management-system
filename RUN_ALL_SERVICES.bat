@echo off
REM Hospital Management System - Complete Startup Script
REM This script starts all required services for the system

setlocal enabledelayedexpansion

echo.
echo ======================================================================
echo   HOSPITAL MANAGEMENT SYSTEM - STARTUP SCRIPT
echo   Java Version 26 with Node.js and Maven
echo ======================================================================
echo.

REM Check for required tools
echo [*] Checking system requirements...

where java >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Java not found. Please install Java 21+ or 26.
    pause
    exit /b 1
)

where node >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Node.js not found. Please install Node.js.
    pause
    exit /b 1
)

java -version 2>&1
echo [OK] Java found.

echo.
echo [1/4] Installing frontend dependencies if needed...
cd frontend
if not exist "node_modules" (
    echo [*] No node_modules found. Install via npm: npm install http-server
)
cd ..

echo.
echo [2/4] Installing Node service dependencies...
cd node-service
if not exist "node_modules" (
    call npm install
    if %ERRORLEVEL% neq 0 (
        echo [ERROR] Failed to install Node dependencies
        pause
        exit /b 1
    )
) else (
    echo [OK] Node dependencies already installed
)
cd ..

echo.
echo [3/4] Building Spring Boot Backend...
cd backend
setlocal
if exist "C:\Program Files\Java\jdk-26\bin\java.exe" (
    set "JAVA_HOME=C:\Program Files\Java\jdk-26"
) else if exist "C:\Program Files (x86)\Java\jdk-26\bin\java.exe" (
    set "JAVA_HOME=C:\Program Files (x86)\Java\jdk-26"
) else (
    for /f "delims=" %%J in ('where java 2^>nul') do (
        if exist "%%~dpJ..\bin\java.exe" (
            set "JAVA_HOME=%%~dpJ.."
            goto :RUNALL_JAVA_SET
        )
    )
)
:RUNALL_JAVA_SET
echo [*] Using JAVA_HOME=%JAVA_HOME%
call mvnw.cmd clean compile package -q -DskipTests
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Backend compilation encountered issues, but continuing...
)
cd ..
endlocal

echo.
echo [4/4] Starting Services...
echo.

REM Start Node Service (serves frontend and API)
echo [*] Starting Node.js Service on port 5000...
start "Hospital Node Service" cmd /k "cd /d "%~dp0node-service" && npm start"
timeout /t 3 /nobreak >nul

REM Start Spring Boot Backend
echo [*] Starting Spring Boot Backend on port 8080...
echo Note: Backend may take 30-60 seconds to start fully
start "Hospital Backend API" cmd /k "cd /d "%~dp0backend" && set JAVA_HOME=%JAVA_HOME% && mvnw.cmd spring-boot:run"
timeout /t 5 /nobreak >nul

echo.
echo ======================================================================
echo   SYSTEM STARTUP IN PROGRESS
echo ======================================================================
echo.
echo Services starting:
echo   • Web App:       http://127.0.0.1:5000/index.html
echo   • Node Service:  http://127.0.0.1:5000
echo   • Backend API:   http://127.0.0.1:8080 (wait 30-60 seconds)
echo.
echo Opening browser...
timeout /t 5 /nobreak >nul
start "" "http://127.0.0.1:5000/index.html"

echo.
echo ======================================================================
echo   STARTUP COMPLETE
echo ======================================================================
echo.
echo All services should now be running. If you experience issues:
echo 1. Check the service windows that opened for errors
echo 2. Ensure ports 3000, 5000, and 8080 are not in use
echo 3. Ensure Java 26 is properly installed
echo.
echo To stop all services, close the service windows in your taskbar.
echo.

pause
