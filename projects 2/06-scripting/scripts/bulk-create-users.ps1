# bulk-create-users.ps1
# Creates local user accounts from a CSV file (Username,FullName,Group).
# Every account gets the same temporary password (typed once, never stored)
# and must change it at first sign-in. Use -DryRun to preview without changes.
param(
    [Parameter(Mandatory)][string]$CsvPath,
    [switch]$DryRun
)

if (-not (Test-Path $CsvPath)) { Write-Error "CSV not found: $CsvPath"; exit 1 }
$users = Import-Csv $CsvPath

if (-not $DryRun) {
    $tempPassword = Read-Host "Temporary password for new accounts" -AsSecureString
}

foreach ($u in $users) {
    $name = $u.Username.Trim()
    if (Get-LocalUser -Name $name -ErrorAction SilentlyContinue) {
        Write-Host "SKIP    $name (already exists)"
        continue
    }
    if ($DryRun) {
        Write-Host "WOULD CREATE $name ($($u.FullName)) in group $($u.Group)"
        continue
    }
    New-LocalUser -Name $name -FullName $u.FullName -Password $tempPassword | Out-Null
    net user $name /logonpasswordchg:yes | Out-Null
    if (-not (Get-LocalGroup -Name $u.Group -ErrorAction SilentlyContinue)) {
        New-LocalGroup -Name $u.Group | Out-Null
    }
    Add-LocalGroupMember -Group $u.Group -Member $name
    Write-Host "CREATED $name ($($u.FullName)) in group $($u.Group)"
}
