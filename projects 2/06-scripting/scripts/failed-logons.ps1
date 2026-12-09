# failed-logons.ps1
# Summarizes failed sign-in attempts (Event ID 4625) from the Windows Security log.
# Run as administrator. Use -Hours to set how far back to look.
param(
    [int]$Hours = 24,
    [int]$FlagAt = 3
)

$since  = (Get-Date).AddHours(-$Hours)
$events = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4625; StartTime = $since } -ErrorAction SilentlyContinue

if (-not $events) {
    Write-Host "No failed sign-ins in the last $Hours hours."
    exit 0
}

$events | ForEach-Object {
    $xml     = [xml]$_.ToXml()
    $account = ($xml.Event.EventData.Data | Where-Object Name -eq 'TargetUserName').'#text'
    [pscustomobject]@{ Account = $account; Time = $_.TimeCreated }
} | Group-Object Account | ForEach-Object {
    [pscustomobject]@{
        Account  = $_.Name
        Failures = $_.Count
        Last     = ($_.Group | Sort-Object Time -Descending | Select-Object -First 1).Time
        Flag     = if ($_.Count -ge $FlagAt) { 'REVIEW' } else { '' }
    }
} | Sort-Object Failures -Descending | Format-Table -AutoSize
