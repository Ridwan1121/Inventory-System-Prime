Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "   DIAGNOSIS: WAXA SHAQAYNAYA & WAXA AAN SHAQAYNAYN (SERVER CHECK)  " -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan

$projectPath = "C:\Users\Ridwan Farah\OneDrive\Desktop\Inventory System Prime"
if ((Get-Location).Path -ne $projectPath -and (Test-Path $projectPath)) {
    Set-Location $projectPath
}

$working = @()
$broken  = @()

function Add-Result([string]$Group, [string]$Item, [bool]$Ok, [string]$Detail) {
    if ($Ok) {
        $script:working += [PSCustomObject]@{ Group = $Group; Item = $Item; Detail = $Detail }
        Write-Host "[OK]   [$Group] $Item — $Detail" -ForegroundColor Green
    } else {
        $script:broken += [PSCustomObject]@{ Group = $Group; Item = $Item; Detail = $Detail }
        Write-Host "[FAIL] [$Group] $Item — $Detail" -ForegroundColor Red
    }
}

Write-Host "`n--- 1. Hubinta Faylasha Muhiimka ah & Environment ---" -ForegroundColor Yellow
foreach ($reqFile in @("package.json", "server\server.js", "server\models\database.js", ".env")) {
    if (Test-Path $reqFile) {
        $len = (Get-Item $reqFile).Length
        Add-Result "Core File" $reqFile ($len -gt 0) "Size: $len bytes"
    } else {
        Add-Result "Core File" $reqFile $false "Faylka waa laga waayay!"
    }
}

if (Test-Path "node_modules") {
    Add-Result "Dependencies" "node_modules" $true "Wuu jiraa"
} else {
    Add-Result "Dependencies" "node_modules" $false "Wuu maqan yahay (fuli: npm install)"
}

Write-Host "`n--- 2. Hubinta Syntax-ka Faylasha JS (node --check) ---" -ForegroundColor Yellow
$jsFiles = Get-ChildItem -Recurse -File -Filter "*.js" | Where-Object {
    $_.FullName -notmatch '\\(node_modules|\.git|_old)\\' -and $_.Name -notlike "*.bak*"
}

foreach ($f in $jsFiles) {
    $rel = $f.FullName.Substring((Get-Location).Path.Length + 1)
    $errOut = node --check $f.FullName 2>&1
    if ($LASTEXITCODE -eq 0) {
        Add-Result "JS Syntax" $rel $true "Syntax sax ah"
    } else {
        $msg = ($errOut | Out-String).Trim()
        Add-Result "JS Syntax" $rel $false $msg
    }
}

Write-Host "`n--- 3. Kicinta Kumeel-Gaadhka Ah Ee Server-ka & Hubinta Endpoints ---" -ForegroundColor Yellow
$port = 5001
if (Test-Path ".env") {
    $envMatch = Get-Content ".env" | Where-Object { $_ -match '^\s*PORT\s*=\s*(\d+)' } | Select-Object -First 1
    if ($envMatch -match '(\d+)') { $port = [int]$matches[1] }
}

$existingConn = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
$startedTempServer = $false
$proc = $null

if (-not $existingConn) {
    $stdOutLog = Join-Path $env:TEMP "isp-check-out.log"
    $stdErrLog = Join-Path $env:TEMP "isp-check-err.log"
    Remove-Item $stdOutLog, $stdErrLog -ErrorAction SilentlyContinue

    $proc = Start-Process -FilePath "node" -ArgumentList "server/server.js" `
        -WorkingDirectory (Get-Location).Path `
        -RedirectStandardOutput $stdOutLog `
        -RedirectStandardError $stdErrLog `
        -PassThru -WindowStyle Hidden

    $startedTempServer = $true
    Start-Sleep -Seconds 3
}

$listener = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
if ($listener) {
    Add-Result "Server Port" "Port $port" $true "Server-ku wuu ka kacay port $port"
} else {
    $errText = if (Test-Path "$env:TEMP\isp-check-err.log") { (Get-Content "$env:TEMP\isp-check-err.log" -Raw).Trim() } else { "Lama hubin sababta" }
    Add-Result "Server Port" "Port $port" $false "Server-ku ma kicin: $errText"
}

$endpoints = @("/", "/api", "/dashboard", "/owner", "/login", "/home")
foreach ($ep in $endpoints) {
    $url = "http://localhost:$port$ep"
    try {
        $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 4 -ErrorAction Stop
        Add-Result "HTTP Route" $url ($resp.StatusCode -lt 500) "HTTP $($resp.StatusCode)"
    } catch {
        $code = $null
        if ($_.Exception.Response) {
            $code = [int]$_.Exception.Response.StatusCode
        }
        if ($code -and $code -lt 500) {
            Add-Result "HTTP Route" $url $true "HTTP $code (wuu jawaabay)"
        } elseif ($code) {
            Add-Result "HTTP Route" $url $false "Server Error HTTP $code"
        } else {
            Add-Result "HTTP Route" $url $false $_.Exception.Message
        }
    }
}

if ($startedTempServer -and $proc -and (-not $proc.HasExited)) {
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
}

Write-Host "`n--- 4. Hubinta Logs-ka Hadda Jira ---" -ForegroundColor Yellow
foreach ($logFile in @("server\logs\error.log", "server\logs\combined.log")) {
    if (Test-Path $logFile) {
        $size = (Get-Item $logFile).Length
        if ($size -gt 0) {
            Write-Host "[LOG] $logFile ($size bytes) — 5-ta sadar ee u dambeeya:" -ForegroundColor DarkYellow
            Get-Content $logFile -Tail 5 | ForEach-Object { Write-Host "  $_" }
        } else {
            Write-Host "[LOG] $logFile waa madhan yahay (0 bytes — error cusub kuma qorna)." -ForegroundColor Green
        }
    }
}

Write-Host "`n==================================================================" -ForegroundColor Cyan
Write-Host "   KOOBIDDA NATIIJADA" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "Waxyaabaha Shaqaynaya: $($working.Count)" -ForegroundColor Green
Write-Host "Waxyaabaha Aan Shaqaynayn / Cilad Leh: $($broken.Count)" -ForegroundColor Red

if ($broken.Count -gt 0) {
    Write-Host "`n--- LIISKA WAXA AAN SHAQAYNAYN ---" -ForegroundColor Red
    $broken | Format-Table Group, Item, Detail -AutoSize
}
