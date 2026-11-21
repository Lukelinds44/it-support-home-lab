# Project 2: Ticketing System (Jira Service Management)

**Goal:** Learn how a real helpdesk runs on a ticketing system by setting one up and working a realistic set of tickets from creation to resolution, with the technical work done in my own Windows 11 lab VM (see [Project 1](../01-windows-helpdesk-lab/)).

**Tool:** Jira Service Management, Free plan (a ticketing tool used by real IT teams)

**Important:** All users, requests, approvals, and "customers" in these tickets are simulated. The technical work behind every ticket was done by me in my lab VM, and I only wrote up what I actually did.

---

## Setup
- Signed up for the free plan and created an **IT Helpdesk Lab** space using the **Service request management** option.
- Used the two core ticket types: **incidents** (something is broken) and **service requests** (someone needs something).
- Worked each ticket the same way: write the ticket, add an **internal note** (diagnosis and fix, visible to support only), send a plain-language **reply to the customer**, then resolve it.

![Jira Service Management sidebar](screenshots/21-jsm-project-created.png)

### Issue: tickets would not resolve
The first ticket could not be resolved because the required **Resolution** field had no options to choose from. I troubleshot it until the resolution options worked, then used a resolution on every ticket after that. It's a small thing, but a good reminder that new tools often need configuration before they behave.

## Tickets

| # | Type | Ticket | Priority | Lab work behind it |
|---|---|---|---|---|
| 1 | Incident | Unable to open websites (DNS error) | Medium | [DNS troubleshooting](../01-windows-helpdesk-lab/dns-troubleshooting.md) |
| 2 | Incident | Account locked out | High | [Locked-out user](../01-windows-helpdesk-lab/locked-out-user.md) |
| 3 | Service request | New employee account setup | Medium | Created a user and a group in Local Users and Groups |
| 4 | Incident | Computer running slow | Medium | Diagnosed high CPU in Task Manager |
| 5 | Service request | Software install request (7-Zip) | Low | Installed with winget |
| 6 | Incident | Computer will not start Windows | High | [Crash and recovery](../01-windows-helpdesk-lab/crash-recovery.md) |

### Ticket 1: Unable to open websites
User could not browse, but other apps showed as connected. `ipconfig /all`, `ping`, and `nslookup` showed the connection worked by IP address but the configured DNS server was not answering. I reset DNS to automatic and confirmed websites loaded.

![Ticket 1 resolved](screenshots/22-ticket-dns-resolved.png)

### Ticket 2: Account locked out
After repeated failed sign-ins, the account locked under a lockout policy of 3 attempts. I verified the lock in Local Users and Groups, unlocked the account, reset the password, and required a change at next sign-in. I confirmed the user could sign in.

![Ticket 2 resolved](screenshots/25-ticket-locked-out-resolved.png)

### Ticket 3: New employee account setup
Created a standard account, forced a password change at first sign-in, created a Marketing group, and added the user to it. I confirmed the group membership. The temporary password was **not** put in the ticket, which is how real helpdesks handle credentials.

![New user in Marketing group](screenshots/24-new-user-verification.png)
![Ticket 3 resolved](screenshots/26-ticket-new-user-resolved.png)

### Ticket 4: Computer running slow
Task Manager showed **99% CPU** and **70% memory**, with disk and network normal. One group of Windows PowerShell processes was using **87.1% CPU**. I ended the processes, and CPU dropped to **12%** (memory 59%). The slowdown was simulated with looping scripts, and the ticket says so.

![Before: high CPU](screenshots/27-task-manager-high-cpu.png)
![After: normal CPU](screenshots/28-task-manager-normal.png)
![Ticket 4 resolved](screenshots/29-ticket-slow-resolved.png)

### Ticket 5: Software install request
Confirmed manager approval (simulated) before installing, then installed 7-Zip with `winget` and verified it launched.

![winget install succeeded](screenshots/30-software-install-verification.png)
![Ticket 5 resolved](screenshots/31-ticket-software-resolved.png)

### Ticket 6: Computer will not start Windows
Windows offered recovery options that did not get the system booting again. I restored the machine from a known-good clean backup. The ticket says plainly that the root cause was not proven and that anything saved after the backup would be missing, so the user is told to check their work.

![Ticket 6 resolved](screenshots/32-ticket-no-boot-resolved.png)

## What I learned
- The difference between an **incident** (something is broken) and a **service request** (someone needs something), and how priority follows impact.
- Writing two kinds of notes: an **internal note** with the technical detail, and a **customer reply** in plain language.
- Never putting passwords in tickets.
- Checking approval before installing software or changing access, and verifying identity before account changes.
- Verifying a fix before closing a ticket, and telling the user what they might have lost after a restore.
- Being honest in a ticket about what is proven and what is not.
