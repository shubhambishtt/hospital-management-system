@echo off
REM ============================================================================
REM GraphiCare Hospital - Run Both Services in Separate Windows
REM ============================================================================
REM This starts Java backend (port 8080) and Node.js frontend (port 5000)
REM in separate windows that you can monitor.
REM ============================================================================

setlocal enabledelayedexpansion
cd /d "%~dp0"

echo.
echo ===============================================
echo GraphiCare Hospital Management System
echo ===============================================
echo.

REM Check Java
echo [1/3] Checking Java...
java -version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Java not found! Please install JDK.
    pause
    exit /b 1
)
echo OK: Java is available
echo.

REM Check Node.js
echo [2/3] Checking Node.js...
node --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js not found! Please install Node.js.
    pause
    exit /b 1
)
for /f "tokens=*" %%A in ('node --version') do echo OK: Node.js %%A
echo.

REM Build backend if needed
echo [3/3] Starting Services...
if not exist "backend\target\management-0.0.1-SNAPSHOT.jar" (
    echo Building backend...
    cd backend
    call mvnw.cmd -DskipTests clean package
    if errorlevel 1 (
        echo ERROR: Build failed!
        cd ..
        pause
        exit /b 1
    )
    cd ..
)
echo.

REM Start Java Backend
echo Starting Java Backend (port 8080)...
start "HMS-Backend-8080" cmd /k "cd /d %~dp0backend && java -jar target\management-0.0.1-SNAPSHOT.jar"

REM Wait a moment for backend to start
timeout /t 5 /nobreak >nul

REM Start Node.js Frontend
echo Starting Node.js Frontend (port 5000)...
start "HMS-Frontend-5000" cmd /k "cd /d %~dp0node-service && npm start"

REM Wait for services to initialize
timeout /t 3 /nobreak >nul

REM Open browser
echo.
echo ===============================================
echo SERVICES STARTED
echo ===============================================
echo.
echo Frontend:  http://localhost:5000
echo Backend:   http://localhost:8080
echo.
echo Two new windows should have opened above.
echo Keep both running while using the system.
echo Close them when you're done.
echo.
start "" "http://localhost:5000"

pause
