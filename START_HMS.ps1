# START_HMS.ps1
# Starts the Hospital Management System services with Java and Node detection.

Write-Host "`nHospital Management System - PowerShell Startup Helper`n" -ForegroundColor Cyan

$root = Get-Location
$backendDir = Join-Path $root "backend"
$nodeDir = Join-Path $root "node-service"

if (-not (Test-Path $backendDir)) {
    Write-Error "Cannot find backend directory: $backendDir"
    exit 1
}
if (-not (Test-Path $nodeDir)) {
    Write-Error "Cannot find node-service directory: $nodeDir"
    exit 1
}

# Detect Java
$javaCmd = Get-Command java -ErrorAction SilentlyContinue
if (-not $javaCmd) {
    Write-Error 'Java was not found on PATH. Please install Java and retry.'
    exit 1
}

$knownJdks = @(
    'C:\Program Files\Java\jdk-26',
    'C:\Program Files\Java\jdk-25.0.3',
    'C:\Program Files (x86)\Java\jdk-26'
)
$javaHome = $knownJdks | Where-Object { Test-Path (Join-Path $_ 'bin\java.exe') } | Select-Object -First 1
if (-not $javaHome) {
    $javaHome = Split-Path (Split-Path $javaCmd.Source -Parent) -Parent
}

if (-not (Test-Path (Join-Path $javaHome 'bin\java.exe'))) {
    Write-Error "Detected JAVA_HOME path is invalid: $javaHome"
    exit 1
}

$env:JAVA_HOME = $javaHome
Write-Host "Using JAVA_HOME=$env:JAVA_HOME" -ForegroundColor Green

# Ensure Node dependencies
Write-Host "`n[1/3] Preparing Node service..." -ForegroundColor Cyan
Set-Location $nodeDir
if (-not (Test-Path node_modules)) {
    Write-Host "Installing Node dependencies..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Error 'npm install failed. Please fix Node dependencies and rerun.'
        exit 1
    }
} else {
    Write-Host 'Node dependencies already installed.' -ForegroundColor Green
}

# Build backend
Write-Host "`n[2/3] Preparing backend..." -ForegroundColor Cyan
Set-Location $backendDir
Write-Host 'Building backend with Maven...' -ForegroundColor Yellow
cmd /c "mvnw.cmd clean compile package -DskipTests"
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Backend build failed, but continuing to start the service.' -ForegroundColor Yellow
}

# Start services
Write-Host "`n[3/3] Starting services..." -ForegroundColor Cyan

Write-Host 'Starting Node.js service on port 5000...' -ForegroundColor White
Start-Process cmd -ArgumentList '/k', "cd /d `"$nodeDir`" && npm start"
Start-Sleep -Seconds 3

Write-Host 'Starting Spring Boot backend on port 8080...' -ForegroundColor White
Start-Process cmd -ArgumentList '/k', "cd /d `"$backendDir`" && set JAVA_HOME=$env:JAVA_HOME && mvnw.cmd spring-boot:run"
Start-Sleep -Seconds 5

Write-Host "`nLaunching frontend in your browser..." -ForegroundColor Cyan
Start-Process "http://127.0.0.1:5000/index.html"

Write-Host "`nServices are starting. Check the opened console windows for logs." -ForegroundColor Green
