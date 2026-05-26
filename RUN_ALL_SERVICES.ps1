# Hospital Management System - PowerShell Startup Script
# This script starts all required services

Write-Host "`n" -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Green
Write-Host "  HOSPITAL MANAGEMENT SYSTEM - COMPLETE STARTUP" -ForegroundColor Green
Write-Host "  Java 26 • Node.js • Maven" -ForegroundColor Green
Write-Host "=====================================================================" -ForegroundColor Green
Write-Host ""

# Check requirements
Write-Host "[*] Checking system requirements..." -ForegroundColor Yellow
$javaOk = $null -ne (Get-Command java -ErrorAction SilentlyContinue)
$nodeOk = $null -ne (Get-Command node -ErrorAction SilentlyContinue)

if (-not $javaOk) {
    Write-Host "[ERROR] Java not found!" -ForegroundColor Red
    exit 1
}
if (-not $nodeOk) {
    Write-Host "[ERROR] Node.js not found!" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] All requirements met`n" -ForegroundColor Green

# Frontend
Write-Host "[1/4] Frontend Services" -ForegroundColor Cyan
Set-Location frontend
if (-not (Test-Path node_modules)) {
    Write-Host "[*] Installing http-server..."
    npm install -g http-server
}
Set-Location ..

# Node Service
Write-Host "[2/4] Node.js Backend" -ForegroundColor Cyan
Set-Location node-service
if (-not (Test-Path node_modules)) {
    Write-Host "[*] Installing Node dependencies..."
    cmd /c "npm install"
} else {
    Write-Host "[OK] Dependencies ready"
}
Set-Location ..

# Backend
Write-Host "[3/4] Spring Boot Backend" -ForegroundColor Cyan
Set-Location backend
Write-Host "[*] Building with Maven..."
$javaPath = (Get-Command java -ErrorAction SilentlyContinue).Source
if (Test-Path "C:\Program Files\Java\jdk-26\bin\java.exe") {
    $env:JAVA_HOME = "C:\Program Files\Java\jdk-26"
} elseif (Test-Path "C:\Program Files (x86)\Java\jdk-26\bin\java.exe") {
    $env:JAVA_HOME = "C:\Program Files (x86)\Java\jdk-26"
} elseif ($javaPath) {
    $env:JAVA_HOME = Split-Path (Split-Path $javaPath -Parent) -Parent
}
cmd /c "mvnw.cmd clean compile package -q -DskipTests"
Set-Location ..

Write-Host "[4/4] Starting Services..." -ForegroundColor Cyan
Write-Host ""

Write-Host "[*] Node.js service (port 5000)..." -ForegroundColor White
Start-Process cmd -ArgumentList '/c', 'cd node-service && node server.js'
Start-Sleep 3

Write-Host "[*] Spring Boot API (port 8080)..." -ForegroundColor White
Start-Process cmd -ArgumentList '/c', "cd backend && set JAVA_HOME=$env:JAVA_HOME && mvnw.cmd spring-boot:run"
Start-Sleep 5

# Summary
Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Green
Write-Host "  SYSTEM STARTUP COMPLETE" -ForegroundColor Green
Write-Host "=====================================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Services are starting on:" -ForegroundColor Cyan
Write-Host "  • Web App:       http://127.0.0.1:5000/index.html" -ForegroundColor Yellow
Write-Host "  • Node Service:  http://127.0.0.1:5000" -ForegroundColor Yellow
Write-Host "  • Backend API:   http://127.0.0.1:8080" -ForegroundColor Yellow
Write-Host ""
Write-Host "Opening website in browser..." -ForegroundColor Cyan
Start-Sleep 3
Start-Process "http://127.0.0.1:5000/index.html"
Write-Host ""
Write-Host "Check the service windows in your taskbar for detailed logs." -ForegroundColor Gray
