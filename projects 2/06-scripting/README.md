# Project 6: PowerShell Scripting

**Goal:** Automate three tasks a helpdesk handles every week: checking disk space, onboarding several users at once, and reviewing failed sign-ins. Each script is small, takes parameters, and has a safe way to test it first.

**Environment:** Windows 11 Pro (ARM64) lab VM, Windows PowerShell 5.1. Scripts use local accounts only, so they would need changes for Active Directory or Entra ID.

**Important:** All user names in the sample file are made up, and everything ran in my own lab VM. The scripts contain no passwords.

| Script | What it does | Helpdesk use |
|---|---|---|
| [`disk-report.ps1`](scripts/disk-report.ps1) | Lists each local drive's size, free space, and percent free, and flags drives below a threshold | "My computer says the disk is full" |
| [`bulk-create-users.ps1`](scripts/bulk-create-users.ps1) | Creates accounts from a CSV file, forces a password change at first sign-in, and adds users to groups | Onboarding new hires |
| [`failed-logons.ps1`](scripts/failed-logons.ps1) | Counts failed sign-ins (Event ID 4625) per account from the Security log and flags accounts over a threshold | Spotting lockouts and password guessing |

---

## 1. Disk space report

```
powershell -ExecutionPolicy Bypass -File disk-report.ps1
powershell -ExecutionPolicy Bypass -File disk-report.ps1 -WarnPercent 99
```

- Reads fixed drives with `Get-Volume` and calculates size, free space, and percent free.
- `-WarnPercent` sets the threshold (default 20). I ran it a second time with a very high threshold to confirm the flag logic works.

![Disk report output](screenshots/01-disk-report-output.png)

## 2. Bulk user creation

```
powershell -ExecutionPolicy Bypass -File bulk-create-users.ps1 -CsvPath new-users.csv -DryRun
powershell -ExecutionPolicy Bypass -File bulk-create-users.ps1 -CsvPath new-users.csv
```

- Input is a CSV with `Username`, `FullName`, and `Group` ([sample file](scripts/new-users.csv)).
- **`-DryRun`** prints what would happen and changes nothing. I always ran this first.
- **Existing users are skipped**, so running the script twice doesn't cause errors.
- The **temporary password is typed once, hidden**, and used for every new account. It is never saved in the script, a file, or the screen output.
- Each account is set to **change its password at first sign-in**, and the group is created if it doesn't exist.
- Needs an administrator PowerShell window.

![Dry run](screenshots/02-bulk-users-dryrun.png)
![Accounts created](screenshots/03-bulk-users-created.png)
![Verified with Get-LocalUser and Get-LocalGroupMember](screenshots/04-bulk-users-verified.png)

## 3. Failed sign-in report

```
powershell -ExecutionPolicy Bypass -File failed-logons.ps1
powershell -ExecutionPolicy Bypass -File failed-logons.ps1 -Hours 1 -FlagAt 5
```

- Reads **Event ID 4625** (failed logon) from the Security log within the last `-Hours` hours (default 24).
- Groups the events by account and shows a failure count and the most recent attempt.
- Accounts with at least `-FlagAt` failures (default 3) are marked **REVIEW**.
- Needs an administrator PowerShell window, because the Security log is protected.
- To create test data, I used `runas` with a wrong password on a test account several times.

![Failed sign-in report](screenshots/05-failed-logons-report.png)

## Design choices
- **Parameters, not hard-coded values:** thresholds, file paths, and time windows can all change without editing the code.
- **Safe to test:** a dry-run mode for the script that changes things, and read-only scripts for the other two.
- **No secrets in code:** passwords are prompted for and never stored.
- **Run per session:** I used `-ExecutionPolicy Bypass` for each run, so I did not change my system's execution policy.

## Limitations
- Local accounts only, not Active Directory or Entra ID.
- The failed sign-in report only shows what Windows is set to audit, and I did not review or change the audit settings.
- Test accounts created by these scripts were made for the lab.

## What I learned
- Building small, parameterized PowerShell scripts, and testing them with safe modes first.
- Pulling structured data out of Windows event logs.
- How an onboarding task and a security-monitoring task share the same tools.
