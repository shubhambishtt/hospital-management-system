# Enhanced PowerShell Mock Backend with Persistence
$port = 8080
$dbPath = ".\database\app_data.json"

# Initialize DB with all required collections
function Init-Db {
    $initialData = @{
        appointments = @()
        reviews = @()
        users = @()
        messages = @()
        emergencies = @()
    }
    
    if (Test-Path $dbPath) {
        try {
            $existing = Get-Content $dbPath -Raw | ConvertFrom-Json
            # Extend existing data with missing keys
            foreach ($key in $initialData.Keys) {
                if (-not ($existing.PSObject.Properties[$key])) {
                    $existing | Add-Member -MemberType NoteProperty -Name $key -Value $initialData[$key]
                }
            }
            $existing | ConvertTo-Json -Depth 10 | Out-File $dbPath
        } catch {
            Write-Host "Error parsing DB, resetting to defaults." -ForegroundColor Yellow
            $initialData | ConvertTo-Json -Depth 10 | Out-File $dbPath
        }
    } else {
        $initialData | ConvertTo-Json -Depth 10 | Out-File $dbPath
    }
}

Init-Db

function Get-Db {
    try {
        $content = Get-Content $dbPath -Raw
        if ([string]::IsNullOrWhiteSpace($content)) { return Init-Db; return Get-Db }
        return $content | ConvertFrom-Json
    } catch {
        return @{ appointments=@(); reviews=@(); users=@(); messages=@(); emergencies=@() }
    }
}

function Save-Db($db) {
    $db | ConvertTo-Json -Depth 10 | Out-File $dbPath
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

Write-Host "Mock Backend started at http://localhost:$port/"
Write-Host "Data persistent at $dbPath"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        try {
            # CORS
            $response.AddHeader("Access-Control-Allow-Origin", "*")
            $response.AddHeader("Access-Control-Allow-Headers", "Content-Type")
            $response.AddHeader("Access-Control-Allow-Methods", "POST, GET, OPTIONS, PUT")

            if ($request.HttpMethod -eq "OPTIONS") { $response.Close(); continue }

            $path = $request.Url.LocalPath
            $db = Get-Db

            if ($path -eq "/api/auth/register" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"Registration successful"}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            } 
            elseif ($path -eq "/api/auth/login" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"Login successful", "userId": 1}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            } 
            elseif ($path -eq "/api/appointments/book" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $appointment = $body | ConvertFrom-Json
                $appointment | Add-Member -MemberType NoteProperty -Name "id" -Value ([guid]::NewGuid().ToString())
                $appointment | Add-Member -MemberType NoteProperty -Name "status" -Value "PENDING"
                $appointment | Add-Member -MemberType NoteProperty -Name "createdAt" -Value (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
                
                $db.appointments += $appointment
                Save-Db $db
                
                Write-Host "Booked Appointment: $($appointment.fullName)"
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"Appointment booked successfully"}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            } 
            elseif ($path.StartsWith("/api/appointments/list") -and $request.HttpMethod -eq "GET") {
                $email = $path.Substring(23)
                $list = $db.appointments | Where-Object { $_.email -eq $email }
                $json = "[]"
                if ($null -ne $list) { 
                    $json = $list | ConvertTo-Json -Depth 10 
                    if ([string]::IsNullOrEmpty($json)) { $json = "[]" }
                }
                
                $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            }
            elseif ($path -eq "/api/appointments/status" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $data = $body | ConvertFrom-Json
                foreach ($app in $db.appointments) {
                    if ($app.id -eq $data.id) { $app.status = $data.status }
                }
                Save-Db $db
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"Status updated"}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            }
            elseif ($path -eq "/api/reviews" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $review = $body | ConvertFrom-Json
                $review | Add-Member -MemberType NoteProperty -Name "id" -Value ([guid]::NewGuid().ToString())
                $db.reviews += $review
                Save-Db $db
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"Review submitted"}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            }
            elseif ($path -eq "/api/reviews" -and $request.HttpMethod -eq "GET") {
                $json = "[]"
                if ($null -ne $db.reviews) {
                    $json = $db.reviews | ConvertTo-Json -Depth 10
                    if ([string]::IsNullOrEmpty($json)) { $json = "[]" }
                }
                $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            }
            elseif ($path -eq "/api/messages" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $msg = $body | ConvertFrom-Json
                $db.messages += $msg
                Save-Db $db
                Write-Host "New Message: $($msg.subject)"
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"Message received"}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            }
            elseif ($path -eq "/api/emergency" -and $request.HttpMethod -eq "POST") {
                $body = (New-Object System.IO.StreamReader($request.InputStream)).ReadToEnd()
                $sos = $body | ConvertFrom-Json
                $db.emergencies += $sos
                Save-Db $db
                Write-Host "SOS ALERT from $($sos.user)" -ForegroundColor Red
                $buffer = [System.Text.Encoding]::UTF8.GetBytes('{"message":"SOS Alert Received"}')
                $response.ContentType = "application/json"
                $response.OutputStream.Write($buffer, 0, $buffer.Length)
            }
            else {
                $response.StatusCode = 404
            }
        } catch {
            Write-Host "Internal Error processing $path : $_" -ForegroundColor Red
            $response.StatusCode = 500
        } finally {
            $response.Close()
        }
    }
} finally {
    $listener.Stop()
}
