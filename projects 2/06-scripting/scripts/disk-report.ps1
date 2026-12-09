# disk-report.ps1
# Reports free space on each local drive and flags drives that are low.
param([int]$WarnPercent = 20)

Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -eq 'Fixed' } | ForEach-Object {
    $sizeGB  = [math]::Round($_.Size / 1GB, 1)
    $freeGB  = [math]::Round($_.SizeRemaining / 1GB, 1)
    $freePct = [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1)
    [pscustomobject]@{
        Drive   = "$($_.DriveLetter):"
        SizeGB  = $sizeGB
        FreeGB  = $freeGB
        FreePct = $freePct
        Status  = if ($freePct -lt $WarnPercent) { 'LOW' } else { 'OK' }
    }
} | Format-Table -AutoSize
