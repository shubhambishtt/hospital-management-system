@echo off
setlocal

echo ======================================================
echo   GraphicCare Hospital Management System - Launching
echo ======================================================

:: Check for Java
where java >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Java is not installed or not in your PATH.
    echo Please install Java 17+ to run the backend.
    pause
    exit /b
)

:: Build the backend (optional, but ensures target exists)
echo [1/3] Preparing backend (Using Maven Wrapper)...
cd backend

:: Start the backend in a new window
echo [2/3] Starting Spring Boot Backend...
echo (The first run might take a minute to download Maven)
start "Hospital Management Backend" cmd /c "mvnw.cmd spring-boot:run"

:: Wait for it to initialize
echo [3/3] Waiting for server to start (approx 15 seconds)...
echo You can check the backend window in your taskbar for progress.
timeout /t 15 /nobreak >nul

:: Open the browser
echo Finalizing... Opening browser to http://localhost:8080/index.html
start http://localhost:8080/index.html

echo ======================================================
echo   System is now initializing! 
echo   - Backend window is open in the taskbar.
echo   - Frontend is open in your default browser.
echo ======================================================
pause
