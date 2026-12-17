param(
    [int]$DelaySeconds = 5,
    [switch]$NoPush
)

$branch = git rev-parse --abbrev-ref HEAD 2>$null
if (-not $branch) { $branch = "main" }

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "   AUTO-SYNC WATCHER (POLLING MODE) — INVENTORY SYSTEM PRIME" -ForegroundColor Cyan
Write-Host "   Branch: $branch | Auto-Push: $(-not $NoPush) | Delay: ${DelaySeconds}s" -ForegroundColor Cyan
Write-Host "   Jooji: Riix Ctrl + C                                       " -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan

function Get-ProjectSnapshot {
    $files = Get-ChildItem -Recurse -File | Where-Object {
        $_.FullName -notmatch '\\(node_modules|\.git|_old)\\' -and
        $_.Name -notlike "*.bak*" -and
        $_.Name -ne "full-audit-report.txt" -and
        $_.Name -ne "auto-sync.ps1"
    }
    ($files | Sort-Object FullName | ForEach-Object {
        "$($_.FullName)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)"
    }) -join "`n"
}

$lastSnapshot = Get-ProjectSnapshot
$changeDetectedAt = $null

while ($true) {
    Start-Sleep -Seconds 2
    $currentSnapshot = Get-ProjectSnapshot

    if ($currentSnapshot -ne $lastSnapshot) {
        $lastSnapshot = $currentSnapshot
        $changeDetectedAt = Get-Date
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Isbeddel fayl ayaa la dareemay — sugitaan ${DelaySeconds}s..." -ForegroundColor DarkYellow
    }

    if ($null -ne $changeDetectedAt) {
        $waited = ((Get-Date) - $changeDetectedAt).TotalSeconds
        if ($waited -ge $DelaySeconds) {
            $changeDetectedAt = $null

            # Hubi in .env uusan ku jirin Git tracking
            git ls-files --error-unmatch .env 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [DIGTOONI] .env waa la track-garaynayaa! Auto-sync waa la hakiyay." -ForegroundColor Red
                continue
            }

            $status = git status --short
            if ($status) {
                $stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
                Write-Host "`n[$stamp] Waxaa la fulinayaa: git add . -> git commit..." -ForegroundColor Yellow
                git add .
                git commit -m "auto: sync Inventory System Prime ($stamp)" | Out-Null

                if ($LASTEXITCODE -eq 0) {
                    Write-Host "[$stamp] Commit waa guulaystay." -ForegroundColor Green
                    if (-not $NoPush) {
                        Write-Host "[$stamp] Waxaa loo dirayaa GitHub (origin/$branch)..." -ForegroundColor Cyan
                        git push origin $branch
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host "[$stamp] Push waa guulaystay ($branch)!" -ForegroundColor Green
                        } else {
                            Write-Host "[$stamp] Push wuu fashilmay (hubi GitHub credential/login ee Ridwan1121)." -ForegroundColor Red
                        }
                    }
                }
            }
        }
    }
}
