# GraphiCare Hospital Management System - Complete Startup Script
# This script starts BOTH the Java backend AND Node.js frontend reliably.

$ErrorActionPreference = "Stop"

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "GraphiCare HMS - Complete System Startup" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendDir = Join-Path $projectRoot "backend"
$frontendDir = Join-Path $projectRoot "frontend"
$nodeServiceDir = Join-Path $projectRoot "node-service"

# Check & Set JAVA_HOME for Java 21
Write-Host "[1/5] Checking Java 21 Installation..." -ForegroundColor Yellow

$javaFound = $false
$javaPaths = @(
    "C:\Program Files\Java\jdk-21",
    "C:\Program Files\Java\jdk-21.0.1",
    "C:\Program Files (x86)\Java\jdk-21",
    "C:\Program Files (x86)\Java\jdk-21.0.1"
)

foreach ($javaPath in $javaPaths) {
    if (Test-Path "$javaPath\bin\java.exe") {
        $env:JAVA_HOME = $javaPath
        $javaFound = $true
        Write-Host "  Found Java 21 at: $javaPath" -ForegroundColor Green
        break
    }
}

if (-not $javaFound) {
    $javaExe = where.exe java 2>$null
    if ($javaExe) {
        Write-Host "  Found Java in PATH" -ForegroundColor Green
    } else {
        Write-Host "  ERROR: Java not found!" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "  Java is available" -ForegroundColor Green
}

# Check Node.js Installation
Write-Host ""
Write-Host "[2/5] Checking Node.js Installation..." -ForegroundColor Yellow

$nodeExe = where.exe node 2>$null
if (-not $nodeExe) {
    Write-Host "  ERROR: Node.js not found!" -ForegroundColor Red
    exit 1
}

$nodeVersion = & node --version
Write-Host "  Node.js installed: $nodeVersion" -ForegroundColor Green

# Build Java Backend
Write-Host ""
Write-Host "[3/5] Building Java Backend..." -ForegroundColor Yellow

$jarPath = Join-Path $backendDir "target\management-0.0.1-SNAPSHOT.jar"
if (Test-Path $jarPath) {
    Write-Host "  JAR already built" -ForegroundColor Green
} else {
    Write-Host "  Building with Maven..." -ForegroundColor Gray
    Push-Location $backendDir
    & .\mvnw.cmd -DskipTests clean package
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  ERROR: Build failed!" -ForegroundColor Red
        exit 1
    }
    Write-Host "  Build succeeded!" -ForegroundColor Green
    Pop-Location
}

# Install Node.js Dependencies
Write-Host ""
Write-Host "[4/5] Setting up Node.js Dependencies..." -ForegroundColor Yellow

Push-Location $nodeServiceDir
if (-not (Test-Path "node_modules")) {
    Write-Host "  Installing npm packages..." -ForegroundColor Gray
    & npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  ERROR: npm install failed!" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "  Dependencies already installed" -ForegroundColor Green
}
Pop-Location

# Start Both Services
Write-Host ""
Write-Host "[5/5] Starting Services..." -ForegroundColor Yellow

Write-Host "  Starting Java Backend on port 8080..." -ForegroundColor Cyan
$backendJob = Start-Job -ScriptBlock {
    param($backendDir, $jarPath)
    Push-Location $backendDir
    & java -jar $jarPath
} -ArgumentList $backendDir, $jarPath

Write-Host "  Starting Node.js Frontend on port 5000..." -ForegroundColor Cyan
$nodeJob = Start-Job -ScriptBlock {
    param($nodeServiceDir)
    Push-Location $nodeServiceDir
    & npm start
} -ArgumentList $nodeServiceDir

# Wait for services to be ready
Write-Host ""
Write-Host "Waiting for services to initialize..." -ForegroundColor Yellow
Start-Sleep -Seconds 8

$backendRunning = Get-Job -Id $backendJob.Id -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Running" }
$nodeRunning = Get-Job -Id $nodeJob.Id -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Running" }

if ($backendRunning -and $nodeRunning) {
    Write-Host ""
    Write-Host "SUCCESS! Both services started:" -ForegroundColor Green
    Write-Host "  Frontend:  http://localhost:5000" -ForegroundColor Cyan
    Write-Host "  Backend:   http://localhost:8080" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Keep this window open while using the system." -ForegroundColor Yellow
    Write-Host ""

    Start-Sleep -Seconds 2
    Start-Process "http://localhost:5000"

    # Monitor jobs
    while ($true) {
        if (-not (Get-Job -Id $backendJob.Id -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Running" })) {
            Write-Host "Backend service stopped!" -ForegroundColor Red
            break
        }
        if (-not (Get-Job -Id $nodeJob.Id -ErrorAction SilentlyContinue | Where-Object { $_.State -eq "Running" })) {
            Write-Host "Frontend service stopped!" -ForegroundColor Red
            break
        }
        Start-Sleep -Seconds 5
    }
} else {
    Write-Host ""
    Write-Host "ERROR: Services failed to start!" -ForegroundColor Red
    exit 1
}

Stop-Job -Id $backendJob.Id -ErrorAction SilentlyContinue
Stop-Job -Id $nodeJob.Id -ErrorAction SilentlyContinue
