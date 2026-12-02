# Windows Security Update Remediation: Process & Implementation Guide

Oct 8, 2026 · @Simon

## Document Control

| Item            | Detail                                                              |
|-----------------|---------------------------------------------------------------------|
| Document        | Windows Security Update Remediation: Process & Implementation Guide |
| Version         | 1.0                                                                 |
| Status          | Draft                                                               |
| Author          | Simon Diaz                                                          |
| Date            | 08/10/2026                                                          |
| Audience        | Intune and Cyber Security support staff                             |
| Scripts covered | Detection v1.5, Remediation v1.5                                    |

## 1. Purpose

This package makes sure every Windows device installs missing Critical and Important security updates, so the estate meets the Cyber Essentials 14 day patching rule.

It is an Intune Remediation made of two PowerShell scripts. Detection checks the device. Remediation removes anything blocking Windows Update and installs the missing updates.

This guide covers how the package works, how to deploy it, how to read its logs and how to troubleshoot it.

## 2. Scope

All Windows devices managed by Intune are in scope, whether they are Intune only or co-managed with ConfigMgr.

| Device type | Management                        | How the package treats it                                                                      |
|-------------|-----------------------------------|------------------------------------------------------------------------------------------------|
| Windows 11  | Intune only                       | Removes GPO and Intune update blockers, scans Microsoft Update directly                        |
| Windows 10  | Co-managed (Intune and ConfigMgr) | As above, plus stops the ConfigMgr client during remediation and removes its WSUS/SUP settings |

**Updates in and out of scope**

| In scope                                                                         | Out of scope                                                   |
|----------------------------------------------------------------------------------|----------------------------------------------------------------|
| Security Updates category                                                        | Optional and preview updates                                   |
| Severity Critical or Important (CVSS 7 or higher equivalent)                     | Severity Moderate or Low                                       |
| Security updates with no severity rating (treated as Critical)                   | Drivers and firmware offered as drivers                        |
| Hidden security updates (unhidden by remediation)                                | Feature updates (OS version upgrades)                          |
| Microsoft products delivered through Microsoft Update, including Office and .NET | Non-security fixes, Defender definitions, third-party software |

Third-party applications and Defender definitions are covered by other controls and are not handled by this package.

## 3. Background & Business Justification

Cyber Essentials requires high-risk and critical security updates to be installed within 14 days of release. Updates the vendor does not rate are treated as critical.

Existing update policy can delay or block this:

- ConfigMgr only installs updates that have been approved and deployed through the SUP.

- Intune update rings defer quality updates by a set number of days.

- GPO settings can stop devices from reaching Microsoft Update.

- Users or admins can pause updates.

The package bypasses these for the length of each run, so a device installs what Microsoft has released regardless of local policy. Policies reapply at their next refresh, which is accepted. The package exists to close the compliance gap, not to replace normal patching.

**Windows 10 note:** Windows 10 is only offered security updates while Extended Security Updates (ESU) is active on the device. A Windows 10 device without ESU will report compliant because nothing is offered, not because it is patched.

## 4. Process Overview

Intune runs detection on schedule. Remediation runs only when detection finds a missing in-scope update, a disabled update service or a failed scan.

<img src="./media/image1.png" style="width:6in;height:5.10714in" alt="Detection and remediation flow" />

Detection and remediation flow

After remediation, Intune re-runs detection and reports that result as the device's final state.

**Remediation stages**

1.  Stop the ConfigMgr client (co-managed devices only).

2.  Back up the Windows Update policy keys.

3.  Remove blocking values set by GPO, ConfigMgr or Intune.

4.  Repair the update services.

5.  Wait up to 5 minutes for any running install to finish.

6.  Register Microsoft Update.

7.  Scan Microsoft Update directly and install in-scope updates one at a time, within a 20 minute budget.

8.  Scan again to confirm what remains.

9.  Restart the ConfigMgr client and trigger its update scan.

The scripts never restart the device. GPO, ConfigMgr and Intune reapply the removed policy at their next refresh. This is expected.

## 5. Script Reference

| Script                        | Version | Purpose                                                                                                                                                          | Exit codes                            | Link        |
|-------------------------------|---------|------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------|-------------|
| WURemediation-Detection.ps1   | 1.5     | Checks for missing in-scope updates, disabled services and blockers. Makes no changes, except restarting the ConfigMgr client if a previous run left it stopped. | 0 = compliant, 1 = run remediation    | To be added |
| WURemediation-Remediation.ps1 | 1.5     | Removes blockers, repairs services, installs missing in-scope updates. Never restarts the device.                                                                | 0 = success, 1 = one or more failures | To be added |

**Settings at the top of both scripts**

Change these in both scripts together so detection and remediation agree.

| Variable                        | Default                                                      | What it controls                                                                       |
|---------------------------------|--------------------------------------------------------------|----------------------------------------------------------------------------------------|
| \$Severities                    | Critical, Important, unrated                                 | Which severities count as in scope. Add 'Moderate' to widen.                           |
| \$Criteria                      | Security Updates, software only, not optional, not installed | Windows Update search filter                                                           |
| \$PatchWindowDays               | 14                                                           | Age at which an update is flagged as over the Cyber Essentials window. Reporting only. |
| \$MaxMinutes (remediation only) | 20                                                           | Time budget per run. Intune stops scripts at about 30 minutes.                         |

**Blockers removed by remediation**

| Source            | Registry location                                                                                                       | Values                                                                                                                                                                                                                                                                                                                                            |
|-------------------|-------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| GPO and ConfigMgr | HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate                                                                  | WUServer, WUStatusServer, UpdateServiceUrlAlternate, DisableWindowsUpdateAccess, DoNotConnectToWindowsUpdateInternetLocations, DisableDualScan, DeferQualityUpdates, DeferQualityUpdatesPeriodInDays, PauseQualityUpdates, PauseQualityUpdatesStartTime, SetPolicyDrivenUpdateSourceForQualityUpdates, SetPolicyDrivenUpdateSourceForOtherUpdates |
| GPO and ConfigMgr | ...\WindowsUpdate\AU                                                                                                    | NoAutoUpdate, UseWUServer, AUOptions = 1                                                                                                                                                                                                                                                                                                          |
| Intune            | HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Update and ...\PolicyManager\providers\\ID\>\default\Device\Update | DeferQualityUpdatesPeriodInDays, PauseQualityUpdates, PauseQualityUpdatesStartTime, DoNotConnectToWindowsUpdateInternetLocations, UpdateServiceUrl, SetPolicyDrivenUpdateSource (quality and other), AllowAutoUpdate = 5, AllowUpdateService = 0, AllowMUUpdateService = 0                                                                        |
| User pause        | HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings                                                                       | PauseUpdatesExpiryTime, PauseUpdatesStartTime, PauseQualityUpdatesStartTime, PauseQualityUpdatesEndTime                                                                                                                                                                                                                                           |

Feature update settings, including TargetReleaseVersion, are not touched. This stops an unplanned OS upgrade.

## 6. Intune Deployment

**Before you start**

- [ ] Licensing covers Intune Remediations (Windows Enterprise E3/E5 or equivalent).

- [ ] The ConfigMgr team has agreed that this package overrides SUP approvals on co-managed devices, and this is recorded in a change request.

- [ ] A pilot group exists with at least one Windows 11 Intune-only device and one Windows 10 co-managed device.

- [ ] Intune update rings have an installation deadline and grace period set, so devices restart to complete updates.

**Step 1: Test on a device**

1.  Download PsExec from Microsoft Sysinternals to the test device.

2.  Open an elevated command prompt and run psexec -s -i powershell.exe. This opens 64-bit PowerShell as SYSTEM, matching how Intune runs the scripts.

3.  Run the detection script. Note the output and exit code (\$LASTEXITCODE).

4.  Run the remediation script.

5.  Run the detection script again. It should return compliant, or compliant with a reboot pending.

6.  Check both logs (see section 7) and confirm the run reads as expected.

**Step 2: Create the Remediation**

1.  Go to Intune admin centre \> Devices \> Scripts and remediations \> Remediations.

2.  Select **Create**.

3.  Basics: name it Windows Security Update Remediation (Cyber Essentials) and add a description and publisher.

4.  Settings:

    - Detection script file: WURemediation-Detection.ps1

    - Remediation script file: WURemediation-Remediation.ps1

    - Run this script using the logged-on credentials: **No**

    - Enforce script signature check: **No** (set to Yes only if the scripts are signed)

    - Run script in 64-bit PowerShell: **Yes**

5.  Scope tags: add as required.

6.  Assignments: assign to the pilot group. Schedule **Daily**. Use **Hourly** temporarily if devices have a large backlog.

7.  Review + create.

**Step 3: Validate the pilot**

1.  Wait for the first scheduled run, or use **Run remediation** on the device page in Intune to run it on demand.

2.  Open the Remediation \> Device status. Check the pre- and post-remediation detection output for each pilot device.

3.  Review the logs on at least one device of each type.

4.  Confirm the ConfigMgr client is running on co-managed devices after the run.

**Step 4: Roll out**

1.  Add the next ring of devices to the assignment.

2.  Review the report after each run before widening further.

3.  Once all devices are assigned, review the report weekly for devices that stay non-compliant.

## 7. Logging & Review

All logs are in C:\ProgramData\Microsoft\IntuneManagementExtension\Logs, so they are returned by **Collect diagnostics** in Intune.

| File                                | Contents                                          | Retention               |
|-------------------------------------|---------------------------------------------------|-------------------------|
| WURemediation-Detection.log         | Every detection run                               | Rotated to .old at 5 MB |
| WURemediation-Remediation.log       | Every remediation run                             | Rotated to .old at 5 MB |
| WURemediation_RegBackup\_\<date\>\\ | Registry export of each policy key before changes | Latest 5 kept           |

**How to read a log**

1.  Each run starts with a line of = signs and the script version.

2.  Every line carries an 8 character run ID, for example \[3f9a1c2b\]. Search for it to follow one run.

3.  Go straight to the **Summary** section at the end of the run. The **Meaning** line explains the result in plain English.

4.  Lines marked \[WARN\] or \[ERROR\] show where to look next.

**Log sections**

| Section                    | Detection      | Remediation              | What it tells you                                                            |
|----------------------------|----------------|--------------------------|------------------------------------------------------------------------------|
| Device                     | Yes            | Yes                      | OS, build, uptime, account the script ran as                                 |
| Management                 | Yes            | Yes                      | Intune enrolment, ConfigMgr client and version, Windows Update Agent version |
| Services                   | Yes            | Before and after repair  | State and start type of the update services                                  |
| Registered update services | Yes            | Yes                      | Whether Microsoft Update is registered                                       |
| Policy values              | Current values | Before and after cleanup | Everything set in the update policy keys                                     |
| Blocker check / removal    | Found          | Removed                  | Which values block updates, and their old values                             |
| Update scan                | Yes            | Yes, plus verification   | Each update: KB, severity, release date, age, in or out of scope             |
| Install                    | No             | Yes                      | Download and install result and HRESULT per update, time taken               |
| Reboot state               | Yes            | Yes                      | Whether a restart is pending, and which indicator says so                    |
| Update history             | Yes            | Yes                      | Last successful search and install, latest 15 history entries                |
| Summary                    | Yes            | Yes                      | Counts, result and Meaning line                                              |

**Intune report**

Intune shows the last line the script writes. Detection lists the missing update titles. Remediation shows a one line summary: installed, failed, still missing, reboot required.

**Reading tips**

- OVER 14 DAYS marks an in-scope update past the Cyber Essentials window. Treat these as priority.

- OUT SCOPE lines are Moderate or Low fixes. They do not affect compliance.

- History dates are in UTC, one hour behind UK summer time.

- Result codes: 2 = succeeded, 3 = succeeded with errors, 4 = failed, 5 = aborted.

## 8. Troubleshooting

**Step by step**

1.  In Intune, open the Remediation \> Device status and find the device. Note the pre- and post-remediation detection output.

2.  On the device, open WURemediation-Detection.log. Go to the latest run and read the **Summary** and **Meaning** lines.

3.  If remediation ran, open WURemediation-Remediation.log. Read the **Summary** and **Meaning** lines, then the **Install** section for any \[ERROR\] lines and their HRESULT.

4.  Match the symptom or HRESULT in the table below and take the action.

5.  To reproduce, run the scripts as SYSTEM using psexec -s -i powershell.exe (see section 6, step 1).

6.  If the issue persists, escalate with the device name, the run IDs, both log files and the latest WURemediation_RegBackup folder.

**Common issues**

| Symptom or HRESULT                                       | Likely cause                                                   | Action                                                                                                                                                   |
|----------------------------------------------------------|----------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|
| No log files on the device                               | Script has not run                                             | Check the device is in the assigned group, the IME service is running, and the last Intune check-in time                                                 |
| Update search failed, Microsoft Update registered: False | Microsoft Update not registered yet                            | Normal on first run. Remediation registers it. Check again after the next run.                                                                           |
| 0x8024402C or 0x80072EE2                                 | Device cannot reach Windows Update (DNS, proxy or timeout)     | Check internet access, proxy settings and firewall rules for Windows Update endpoints                                                                    |
| 0x80240438                                               | Windows Update endpoint unreachable, often policy or proxy     | Check the Policy values section for blockers that were not removed, then check proxy                                                                     |
| 0x80070005                                               | Access denied                                                  | Confirm the Remediation runs as SYSTEM (logged-on credentials set to No)                                                                                 |
| 0x800F0922 or 0x800F081F                                 | Component store or servicing problem                           | Run DISM /Online /Cleanup-Image /RestoreHealth then sfc /scannow, restart, run remediation again                                                         |
| Same update fails on every run                           | Corrupt Windows Update cache                                   | Stop wuauserv, bits and cryptsvc. Rename C:\Windows\SoftwareDistribution and C:\Windows\System32\catroot2. Start the services and run remediation again. |
| Time budget ... reached                                  | Large backlog, 20 minute limit hit                             | Normal. The next run continues. Set the schedule to Hourly until the device catches up.                                                                  |
| Compliant, reboot pending for several days               | Device has not restarted                                       | Ask the user to restart, and check the update ring deadline and grace period                                                                             |
| Same update in Still missing after a successful install  | A restart or a prerequisite update is needed first             | Restart the device and run remediation again                                                                                                             |
| Blockers found again every day                           | GPO, ConfigMgr or Intune reapplied policy                      | Expected. Fix at the source only if the setting itself is wrong.                                                                                         |
| ConfigMgr client stopped                                 | A remediation run was ended before it could restart the client | Detection restarts it on its next run. To fix now, run Start-Service CcmExec.                                                                            |
| Windows 10 device compliant but not patched              | ESU not active, so no security updates are offered             | Check ESU key activation on the device                                                                                                                   |
| ConfigMgr is mid-install or Installer still busy         | Another install was running                                    | Remediation waits up to 5 minutes, then carries on. Check the next run.                                                                                  |

**Restoring the original policy**

Normally not needed, because GPO, ConfigMgr and Intune reapply their settings at the next refresh. To restore at once, run reg import \<file\>.reg for each file in the relevant WURemediation_RegBackup\_\<date\> folder, then restart the wuauserv service.

## 9. Security Considerations

| Area             | Consideration                                                                                                          | Control                                                                       |
|------------------|------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|
| Privilege        | Scripts run as SYSTEM                                                                                                  | Limit who can edit or assign the Remediation using Intune RBAC and scope tags |
| Policy override  | Update policy is removed for the length of each run, and updates install outside SUP approvals and maintenance windows | Agreed with the ConfigMgr owners and recorded in a change request             |
| Integrity        | Scripts are unsigned by default                                                                                        | Sign the scripts and set Enforce script signature check to Yes where possible |
| Change control   | Script changes alter what is installed across the estate                                                               | Test every change on the pilot group first and update section 10              |
| Update source    | Updates come only from Microsoft Update over Windows Update's own signed channel                                       | No third-party sources are used                                               |
| Scope            | Feature updates and drivers are excluded                                                                               | Prevents unplanned OS upgrades and hardware issues                            |
| Restarts         | Scripts never restart the device                                                                                       | Restarts are enforced by the Intune update ring deadline                      |
| Logs and backups | Logs hold device and update details only, no user data. Backups hold Windows Update policy values.                     | Stored under ProgramData, readable by local administrators only               |
| Evidence         | Logs show what was missing, when it was released and when it was installed                                             | Keep Intune report exports and sample logs as Cyber Essentials evidence       |

## 10. Change History

| Version | Date       | Author     | Change                                                           |
|---------|------------|------------|------------------------------------------------------------------|
| 1.0     | 08/10/2026 | Simon Diaz | Initial release, covering Detection and Remediation scripts v1.5 |
