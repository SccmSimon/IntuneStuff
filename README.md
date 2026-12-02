<div align="center">

# Endpoint Engineering PowerShell Toolkit

**Production PowerShell for Microsoft Intune, Entra ID, Windows Update for Business, Microsoft Defender and Qualys VMDR.**

[![PSScriptAnalyzer](https://github.com/SccmSimon/IntuneStuff/actions/workflows/psscriptanalyzer.yml/badge.svg)](https://github.com/SccmSimon/IntuneStuff/actions/workflows/psscriptanalyzer.yml)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE?logo=powershell&logoColor=white)
![Intune](https://img.shields.io/badge/Microsoft-Intune-0078D4?logo=microsoft&logoColor=white)
![Solutions](https://img.shields.io/badge/solutions-35-2EA44F)
![Scripts](https://img.shields.io/badge/scripts-52-2EA44F)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

These are the scripts and tools I use as a Vulnerability Remediation SME and endpoint engineer to find, fix and prove the fix for vulnerabilities across Windows estates managed by Microsoft Intune. Most were built in response to a real finding: an out-of-date BIOS, a missing cumulative update, an end-of-life runtime, a browser stuck on an old build.

Every solution lives in its own folder with a README covering what it does, how to deploy it, what it logs and how to troubleshoot it. Several also come with a full process and implementation guide.

## Browse by area

| Area | Solutions | Focus |
|---|:---:|---|
| [Windows Update](Windows-Update/README.md) | 4 | Patch compliance, expediting cumulative updates and update ring reporting. |
| [BIOS and Firmware](BIOS-Firmware/README.md) | 11 | Dell and HP BIOS updates through Win32 apps, Windows Update and driver update policies, plus the tools to find out why a BIOS did not apply. |
| [Applications](Applications/README.md) | 8 | Keeping third-party and Microsoft apps patched, installed or removed, driven by vulnerability findings. |
| [Security](Security/README.md) | 2 | Microsoft Defender ASR reporting and BitLocker key escrow. |
| [Qualys VMDR](Qualys/README.md) | 3 | Reporting from the Qualys VMDR API: CISA KEV exposure and top threats. |
| [Intune](Intune/README.md) | 4 | Tools for running, exploring and reporting on Intune Remediations and managed devices. |
| [Entra ID](Entra-ID/README.md) | 1 | Bulk group management for Entra ID devices. |
| [Windows Maintenance](Windows-Maintenance/README.md) | 2 | Endpoint housekeeping: stale user profiles and the apps left behind in them. |

## All solutions

### [Windows Update](Windows-Update/README.md)

| Solution | Type | What it does |
|---|---|---|
| [ExpediteCU](Windows-Update/ExpediteCU/README.md) | Remediation | Expedites the latest cumulative update from Windows Update or the Update Catalog, with Windows Update-style toast notifications. |
| [Update Ring Compliance Report](Windows-Update/UpdateRing-ComplianceReport/README.md) | Detection + Admin script | Excel report of whether each device installed each monthly CU inside its update ring window, with failures and error codes. |
| [Update Ring Group Overlap](Windows-Update/UpdateRing-GroupOverlap/README.md) | Admin script | Finds devices that sit in more than one Windows Update ring group, including through nested groups. |
| [Windows Security Update Remediation](Windows-Update/WU-SecurityUpdateRemediation/README.md) | Docs (scripts to follow) | Installs missing Critical and Important security updates to meet the Cyber Essentials 14-day rule. Process guide included. |

### [BIOS and Firmware](BIOS-Firmware/README.md)

| Solution | Type | What it does |
|---|---|---|
| [WUfB Firmware Approval Report](BIOS-Firmware/WUfB-FirmwareApprovalReport/README.md) | Admin script + GUI tool | Which devices have no approved BIOS in their Intune driver update policy, and why. CSV report and WPF front end. |
| [BIOS Updates from Windows Update](BIOS-Firmware/WindowsUpdate-BIOSRemediation/README.md) | Remediation | Installs Dell and HP BIOS updates from Microsoft Update and restages packages that installed but never applied. |
| [Dell BIOS Update](BIOS-Firmware/Dell-BIOSUpdate-Win32App/README.md) | Win32 app | Win32 app that stages the latest Dell BIOS with Dell Command \| Update. No models or versions hard coded. |
| [HP BIOS Update](BIOS-Firmware/HP-BIOSUpdate-Win32App/README.md) | Win32 app | Win32 app that stages the latest HP BIOS with HP CMSL. No models or versions hard coded. |
| [HP BIOS Update (Remediation)](BIOS-Firmware/HP-BIOSUpdate-Remediation/README.md) | Remediation | Targeted HP CMSL BIOS update for chosen models, as an Intune remediation script. |
| [Dell Catalogue Update Detection](BIOS-Firmware/Dell-CatalogUpdates/README.md) | Win32 app + Detection | Finds missing Dell BIOS and driver updates from Dell's catalogue XML, without Dell Command \| Update. |
| [Windows Update Firmware Status](BIOS-Firmware/WUFirmwareStatus-Detection/README.md) | Detection | Reports whether Windows Update delivered the BIOS, and why not if it failed or is stuck. |
| [WUfB Driver Policy Device Test](BIOS-Firmware/WUfB-DriverPolicyDeviceTest/README.md) | Admin script | Diagnoses why a device assigned to a driver update policy is not a member of it in the WUfB deployment service. |
| [BIOS Password Detection](BIOS-Firmware/BIOSPassword-Detection/README.md) | Detection | Reports whether a BIOS admin or power-on password is set on Dell and HP devices, with no vendor tools needed. |
| [Firmware Update Diagnostics](BIOS-Firmware/FirmwareUpdate-Diagnostics/README.md) | Detection | Collects capsule, ESRT, BitLocker, power and BIOS settings so failing and working devices can be compared. |
| [Reset Staged BIOS](BIOS-Firmware/Reset-StagedBIOS/README.md) | Device script | Clears a BIOS package that installed but never applied, so it can be restaged or offered again. |

### [Applications](Applications/README.md)

| Solution | Type | What it does |
|---|---|---|
| [Chrome Force Update](Applications/Chrome-ForceUpdate/README.md) | Remediation | Brings Chrome up to a minimum version and removes anything blocking Google Update. |
| [Edge Latest Version](Applications/Edge-LatestVersion/README.md) | Remediation | Keeps Microsoft Edge Stable on the latest release. |
| [M365 Apps Security Update](Applications/M365Apps-SecurityUpdate/README.md) | Remediation | Forces Microsoft 365 Apps to a fixed security build, with user prompts and update diagnostics. |
| [M365 Apps Channel Connectivity Test](Applications/M365Apps-ChannelConnectivityTest/README.md) | Device script | Checks a device can reach the Monthly Enterprise Channel CDN: channel, proxy, DNS, TCP and HTTP. |
| [.NET Runtime Dependency Check](Applications/DotNet-RuntimeDependency/README.md) | Detection | Finds an end-of-life .NET runtime, the apps that depend on it, and which architecture roots can be removed. |
| [Firefox Usage Check](Applications/Firefox-UsageCheck/README.md) | Detection | Flags devices where Firefox is in use. Works as a remediation or a custom compliance policy. |
| [Notepad++ Uninstall](Applications/NotepadPlusPlus-Uninstall/README.md) | Device script | Removes every Notepad++ install, machine-wide and per-user, including logged-off profiles. |
| [Company Portal Install](Applications/CompanyPortal-Install/README.md) | Remediation | Installs the Company Portal app with winget as SYSTEM. |

### [Security](Security/README.md)

| Solution | Type | What it does |
|---|---|---|
| [ASR Block Events](Security/ASR-BlockEvents/README.md) | Detection | Reports Defender Attack Surface Reduction blocks and audits in the Remediations report. |
| [BitLocker Key Escrow](Security/BitLocker-KeyEscrow/README.md) | Remediation | Backs up BitLocker recovery keys to Entra ID, from Intune or a task sequence. |

### [Qualys VMDR](Qualys/README.md)

| Solution | Type | What it does |
|---|---|---|
| [Qualys KEV Report](Qualys/Qualys-KEVReport/README.md) | Admin script | CISA Known Exploited Vulnerabilities on Windows 11, ranked by device count, with per-device detail. |
| [Qualys Top 10 Threats](Qualys/Qualys-Top10Threats/README.md) | Admin script | Top 10 QIDs on Windows 10 and 11 by affected host count, enriched from the Knowledge Base. |
| [Qualys KEV Access Test](Qualys/Qualys-KEVAccessTest/README.md) | Admin script | Checks connectivity, authentication and KEV/RTI data before running the KEV report. |

### [Intune](Intune/README.md)

| Solution | Type | What it does |
|---|---|---|
| [DetectR](Intune/DetectR/README.md) | GUI tool | WPF tool that runs a Remediations package on demand against a device list and shows each result. No WinRM needed. |
| [Intune Remediations Explorer](Intune/IntuneRemediationsExplorer/README.md) | GUI tool | Read-only WinForms browser for every Remediations package: assignments, decoded scripts and per-device results. |
| [Intune Device Check-in Report](Intune/IntuneDevice-CheckInReport/README.md) | Admin script | Checks a device list against Intune and reports enrolment and last check-in to CSV. |
| [No-op Remediation](Intune/NoOp-Remediation/README.md) | Remediation | Do-nothing pair for testing the Remediations pipeline end to end. |

### [Entra ID](Entra-ID/README.md)

| Solution | Type | What it does |
|---|---|---|
| [Entra Device Group Tool](Entra-ID/Add-DevicesToEntraGroup/README.md) | GUI tool | Adds devices to an Entra ID group in bulk, with a dry run and colour-coded results. |

### [Windows Maintenance](Windows-Maintenance/README.md)

| Solution | Type | What it does |
|---|---|---|
| [Stale User Profiles Cleanup](Windows-Maintenance/StaleUserProfiles-Cleanup/README.md) | Remediation | Deletes local user profiles unused for 90+ days. |
| [Stale Profile Apps Cleanup](Windows-Maintenance/StaleProfileApps-Cleanup/README.md) | Remediation | Removes per-user Zoom, classic Teams and Chrome from dormant profiles, keeping the profile. |

## Repository layout

```text
<Area>/                      Management area, for example BIOS-Firmware or Windows-Update
  README.md                  Index of the solutions in that area
  <Solution>/                One folder per solution
    README.md                What it does, settings, deployment, logs, troubleshooting
    *.ps1                    The script, or the detection / remediation / install scripts that make it up
    docs/                    Process and implementation guide (Markdown and Word), where there is one
```

Scripts that work together stay together. An Intune Remediation keeps its detection and remediation scripts in one folder, and a Win32 app keeps its install, detection, requirement and uninstall scripts in one folder, because they are deployed as a unit.

## Conventions

| Convention | Detail |
|---|---|
| PowerShell version | Device scripts target Windows PowerShell 5.1. Admin tools run on 5.1 or 7. |
| Run context | Device scripts run as SYSTEM in 64-bit PowerShell unless the README says otherwise. |
| Intune Remediations | Exit 0 = compliant or success, exit 1 = run remediation or failure. A short `Write-Output` line feeds the report columns. |
| Win32 apps | 0 = success, 3010 = soft reboot, 1618 = retry, 1 = failed. Scripts never restart the device themselves. |
| Logging | `%ProgramData%\Microsoft\IntuneManagementExtension\Logs`, so **Collect diagnostics** in Intune picks the logs up. |
| Microsoft Graph | Admin tools use `Microsoft.Graph.Authentication` and `Invoke-MgGraphRequest`, with delegated sign-in and the least permissions needed. No secrets are stored. |
| Read-only by default | Reports and diagnostics change nothing. Scripts that make changes say so in their README. |

## Using a script

1. Open the solution's README and check the requirements and settings.
2. Download the folder, or clone the repo:

   ```powershell
   git clone https://github.com/SccmSimon/IntuneStuff.git
   ```

   Files downloaded from the internet are blocked by Windows. Unblock them before running:

   ```powershell
   Get-ChildItem -Path .\IntuneStuff -Recurse -Filter *.ps1 | Unblock-File
   ```

3. Change the settings at the top of the script for your environment (version numbers, QIDs, name prefixes, paths).
4. Test on a pilot device or group before wider deployment.

## Quality checks

Every push and pull request runs [PSScriptAnalyzer](https://github.com/PowerShell/PSScriptAnalyzer) through GitHub Actions. The results appear on the run's summary page. See [`.github/workflows/psscriptanalyzer.yml`](.github/workflows/psscriptanalyzer.yml).

## About

Written and maintained by **Simon Diaz**, an endpoint engineer with 10+ years in enterprise endpoint management: Microsoft Intune, Entra ID, MECM/SCCM, Microsoft Defender, Qualys VMDR and PowerShell automation.

Certifications: MD-102, MCSE, MCSA, MCITP, CompTIA Security+, CEH.

No organisation-specific data is included. Supply your own tenant, platform URLs, device naming and credentials.

## Licence

[MIT](LICENSE). Provided as is, without warranty. Test before production use.
