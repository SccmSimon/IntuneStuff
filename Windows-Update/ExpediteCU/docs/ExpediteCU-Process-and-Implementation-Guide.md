**ExpediteCU**

Expedited Windows Cumulative Update Installation

*Process & Implementation Guide*

|                    |                                           |
|--------------------|-------------------------------------------|
| **Document**       | ExpediteCU Process & Implementation Guide |
| **Version**        | 1.0                                       |
| **Status**         | Draft for pilot                           |
| **Author**         | Simon Diaz                                |
| **Date**           | 18 November 2026                          |
| **Classification** | Internal                                  |

# Document Control

| **Version** | **Date**   | **Author** | **Description**                       |
|-------------|------------|------------|---------------------------------------|
| 1.0         | 18/11/2026 | Simon Diaz | Initial release for pilot deployment. |

| **Role** | **Name** | **Date approved** |
|----------|----------|-------------------|
| Reviewer |          |                   |
| Approver |          |                   |

# 1. Purpose

This document describes the ExpediteCU solution, which installs the latest Windows cumulative update (CU) on Intune-managed Windows devices outside the normal update ring cadence. It covers how the solution works, how it is deployed through Intune, how to review its logs and how to troubleshoot it.

It is intended for endpoint engineers, vulnerability remediation staff and service desk analysts who deploy, support or audit the solution.

# 2. Scope

## 2.1 In scope

- Windows 11 client devices (all supported releases, x64 and ARM64).

- Windows 10 22H2 client devices with an active Extended Security Updates (ESU) licence.

- Windows 10 Enterprise LTSC 2021 (build 19044).

- Devices managed by Microsoft Intune with the Intune Management Extension installed.

## 2.2 Out of scope

- Windows Server operating systems (skipped automatically).

- Windows 10 devices without an active ESU licence (other than LTSC 2021).

- .NET Framework, Dynamic, Hotpatch and optional preview updates.

- Feature updates and driver updates.

# 3. Background & Business Justification

Vulnerability scanning regularly reports devices that are missing the latest cumulative update, often for weeks after release. Common causes are:

- Update ring deferrals that hold devices back from the current release.

- A legacy policy, "Do not connect to any Windows Update Internet locations", left over from WSUS or co-management, which blocks devices from reaching Microsoft directly.

- Devices where the Windows Update agent offers nothing even though a newer CU exists.

- Windows 10 ESU devices, where ESU updates are not always offered reliably.

Each missing CU leaves known, often actively exploited, vulnerabilities open. ExpediteCU closes that gap quickly and in a controlled way, while keeping users informed through familiar Windows Update style notifications and giving them a short window to restart.

# 4. Process Overview

The remediation script runs as SYSTEM and follows these stages:

1.  Device check. Reads the build, release, edition and architecture. Server operating systems exit immediately.

2.  Policy block. If enabled, removes the DoNotConnectToWindowsUpdateInternetLocations value and restarts the Windows Update services so the agent re-reads policy. No reboot is needed.

3.  Gate. If the block is still present (for example re-applied by GPO or MDM), the script exits without showing any notification.

4.  Direct scan. Scans Windows Update directly (ServerSelection 2, bypassing WSUS/SUP) for an OS cumulative update. Optional, preview, .NET, Dynamic and Hotpatch updates are excluded.

5.  Install via Windows Update. If a CU is offered: show the "Updates are required" toast, download, show the "Installing updates" toast, install, then show the "Restart required" toast if needed.

6.  Catalog fallback. If nothing is offered, query the Microsoft Update Catalog using the MSCatalogLTS module. Windows 10 devices only continue if ESU-active or LTSC 2021.

7.  Already-installed check. If the KB returned by the Catalog is already installed, exit without notifying the user.

8.  Install via Catalog. Download every file in the Catalog entry, then install them together with Add-WindowsPackage so DISM applies any checkpoint CU before the latest CU.

9.  Restart. The restart toast offers "Restart now" (60-second restart) or a 4-hour snooze. The Restart now action only restarts if Windows reports a restart pending.

## 4.1 User notifications

| **Toast**            | **When shown**                                                                         |
|----------------------|----------------------------------------------------------------------------------------|
| Updates are required | A CU has been identified for the device.                                               |
| Installing updates   | The download has completed and installation is starting.                               |
| Restart required     | Installation finished and a restart is pending. Offers Restart now or a 4-hour snooze. |

Toasts are shown in the active user's session through a temporary scheduled task, which is removed immediately afterwards. If no user is signed in, the update still installs and the toast is skipped.

# 5. Script Reference

## 5.1 Files

| **File**             | **Purpose**                                                                                                                |
|----------------------|----------------------------------------------------------------------------------------------------------------------------|
| Install-LatestCU.ps1 | Remediation script. Scans, downloads, installs and notifies.                                                               |
| Detect-LatestCU.ps1  | Detection script. Exits 1 when the WU block is set, a CU is offered, or the newest installed update is older than 35 days. |

## 5.2 Files created on the device

| **Path**                                          | **Purpose**                                     |
|---------------------------------------------------|-------------------------------------------------|
| C:\ProgramData\ExpediteCU\Show-UpdateToast.ps1    | Builds and shows the toast in the user session. |
| C:\ProgramData\ExpediteCU\Handle-RebootAction.ps1 | Handles the Restart now button.                 |
| C:\ProgramData\ExpediteCU\msu\\                   | Download folder for Catalog packages.           |
| HKLM\SOFTWARE\Classes\wsupdate                    | URL protocol used by the Restart now button.    |

## 5.3 Configuration

| **Variable**             | **Default**               | **Description**                                                      |
|--------------------------|---------------------------|----------------------------------------------------------------------|
| \$ClearWUBlock           | \$true                    | Remove the WU internet-location block before scanning.               |
| \$UseCatalogFallback     | \$true                    | Use the Microsoft Update Catalog when WUA offers no CU.              |
| \$MSCatalogLTSVersion    | (empty)                   | Pins the MSCatalogLTS module version. Must be set before production. |
| \$DeferMin               | 240                       | Restart toast snooze in minutes.                                     |
| \$Root                   | C:\ProgramData\ExpediteCU | Working folder.                                                      |
| \$EventSource            | ExpediteCU                | Event log source name.                                               |
| \$Protocol               | wsupdate                  | Custom URL protocol name.                                            |
| \$MaxAgeDays (detection) | 35                        | Age of the newest installed update before remediation runs.          |

## 5.4 Exit codes

| **Code** | **Meaning**                                                 |
|----------|-------------------------------------------------------------|
| 0        | Installed, nothing to do, or skipped by a gate.             |
| 1        | Download or install failed, or an unhandled error occurred. |

# 6. Intune Deployment

## 6.1 Prerequisites

- Set \$MSCatalogLTSVersion to a tested version, or pre-stage the MSCatalogLTS module on devices.

- Confirm devices can reach Windows Update, catalog.update.microsoft.com, \*.download.windowsupdate.com and the PowerShell Gallery (if the module is not pre-staged).

- Parse-check both scripts before uploading (see 6.4).

## 6.2 Create the remediation

1.  In the Intune admin centre, go to Devices \> Scripts and remediations \> Remediations \> Create.

2.  Name: ExpediteCU - Latest Cumulative Update. Add a description and owner.

3.  Detection script file: Detect-LatestCU.ps1.

4.  Remediation script file: Install-LatestCU.ps1.

5.  Run this script using the logged-on credentials: No.

6.  Enforce script signature check: No (or sign both scripts and set Yes).

7.  Run script in 64-bit PowerShell: Yes.

8.  Assign to a pilot group with a daily schedule, then widen in stages.

## 6.3 Pilot plan

Include at least one device of each supported OS and release, including a Windows 11 24H2 or later device where the Catalog path is used (to confirm both checkpoint and LCU packages download), a Windows 10 ESU device, and a shared device with more than one user profile.

## 6.4 Parse check

\$errs = \$null

\$null = \[System.Management.Automation.Language.Parser\]::ParseFile(

"\$PWD\Install-LatestCU.ps1", \[ref\]\$null, \[ref\]\$errs)

\$errs

## 6.5 Runtime limit

Intune remediations have a script timeout. On slow connections a CU download and install can exceed it, and the run then ends with no final log entry. If this happens, run Install-LatestCU.ps1 from a SYSTEM scheduled task instead.

# 7. Logging & Review

## 7.1 Log locations

- File: C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\ExpediteCU.log (included in Intune diagnostics collection).

- Event log: Application, source ExpediteCU.

- Intune: the remediation's device status shows the detection and remediation output.

## 7.2 Event IDs

| **Event ID** | **Meaning**                                          |
|--------------|------------------------------------------------------|
| 1000         | Run started / general information                    |
| 1001         | Target update identified                             |
| 1002         | Download result                                      |
| 1003         | Install result                                       |
| 1010         | Nothing pending, already installed or not applicable |
| 1050         | WU block cleared                                     |
| 1060         | Catalog fallback used                                |
| 1100         | User chose an option on the restart toast            |
| 2000         | Skipped: WU block still present                      |
| 2001         | No interactive user, or toast failed                 |
| 2002         | Skipped: Windows 10 not ESU-active                   |
| 2003         | Skipped: server OS                                   |
| 2004         | Warning: MSCatalogLTS version not pinned             |
| 3000         | Failure                                              |

## 7.3 Query example

Get-WinEvent -FilterHashtable @{ LogName='Application'; ProviderName='ExpediteCU' } -MaxEvents 50 \|

Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize -Wrap

# 8. Troubleshooting

| **Symptom**                                       | **Action**                                                                                                                   |
|---------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| Event 2000 every run                              | GPO or MDM is re-applying the WU block. Find and fix the policy source (gpresult /h, Intune configuration profiles).         |
| Event 2002 on Windows 10                          | Device has no active ESU licence. Check with: Get-CimInstance SoftwareLicensingProduct -Filter "Name like '%ESU%'".          |
| Event 2001, no toast                              | No user signed in, or the scheduled task failed. The update still installs. Check Task Scheduler operational log.            |
| Catalog install fails with a missing prerequisite | Confirm both .msu files are in C:\ProgramData\ExpediteCU\msu. Check the MSCatalogLTS version supports downloading all files. |
| Download result code 4 or 5                       | Network or proxy blocking Windows Update. Test access to \*.download.windowsupdate.com as SYSTEM.                            |
| Run ends with no final log entry                  | Intune timeout reached. See section 6.5.                                                                                     |
| Restart now does nothing                          | No restart is pending, which is expected after a restart has already happened. Check event 1100.                             |
| Install-Module fails                              | PowerShell Gallery blocked. Pre-stage the module to C:\Program Files\WindowsPowerShell\Modules.                              |

# 9. Security Considerations

- Runs as SYSTEM. Store the scripts in a controlled repository and restrict who can change the Intune remediation.

- MSCatalogLTS is a third-party module. Pin a reviewed version or pre-stage it; an unpinned install pulls whatever is latest on the PowerShell Gallery.

- The script removes the DoNotConnectToWindowsUpdateInternetLocations policy value. Agree this with the policy owner so it does not conflict with WSUS or co-management design.

- Toasts use the Windows Update app ID (Windows.SystemToast.WindowsUpdate.MoNotification2). Record this in the change so security teams can identify them.

- The wsupdate: protocol can be invoked by any process or web page (with a browser prompt). The handler only restarts when Windows reports a restart pending, so it cannot be used to force a reboot.

- The restart toast has no deadline. Where restarts must be enforced, pair this with an Intune update ring restart deadline.

- Updates are downloaded only from Microsoft endpoints (Windows Update and the Microsoft Update Catalog).

# 10. Change History

| **Version** | **Date**   | **Change**                                                                                                                                                                                                                                                                                                                                            |
|-------------|------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1.0         | 18/11/2026 | Initial release. Direct WUA scan with preview exclusion, Catalog fallback with multi-package DISM install, invariant date sorting, already-installed check, ESU and LTSC 2021 gating, server skip, active-user toasts with SID resolution, headless launch on Windows 11, restart-pending check in handler, module version pinning, detection script. |
