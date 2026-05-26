# Start Hospital Management System
# This script starts both the backend (Spring Boot) and frontend (Node.js) services

Write-Host "Starting Hospital Management System..." -ForegroundColor Green

# Set Java Home for Maven
$env:JAVA_HOME = "C:\Users\shubh\.jdk\jdk-21.0.10"

# Start Backend in background
Write-Host "Starting Spring Boot Backend..." -ForegroundColor Yellow
$backendJob = Start-Job -ScriptBlock {
    Set-Location "E:\hospital managment sysytem pbl 2\backend"
    $env:JAVA_HOME = "C:\Users\shubh\.jdk\jdk-21.0.10"
    & ".\mvnw.cmd" spring-boot:run
}

# Wait a bit for backend to start
Start-Sleep -Seconds 10

# Start Node.js Frontend Server
Write-Host "Starting Node.js Frontend Server..." -ForegroundColor Yellow
Set-Location "E:\hospital managment sysytem pbl 2\node-service"
& npm start

# Keep the script running to maintain background job
Wait-Job $backendJob