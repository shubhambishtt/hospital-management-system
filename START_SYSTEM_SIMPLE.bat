@echo off
REM ============================================================================
REM GraphiCare Hospital Management System - Simple Launcher
REM ============================================================================
REM Just double-click this file to start the entire system!
REM ============================================================================

setlocal enabledelayedexpansion
cd /d "%~dp0"

powershell -NoProfile -ExecutionPolicy Bypass -File "SYSTEM_START.ps1"

if errorlevel 1 (
    echo.
    echo ERROR: System startup failed. See details above.
    pause
    exit /b 1
)

pause
