# DetectR: Process & Implementation Guide

11 November 2026 · Simon Diaz

## Document Control

| **Item**       | **Detail**                              |
|----------------|-----------------------------------------|
| Document title | DetectR: Process & Implementation Guide |
| Version        | 1.0                                     |
| Status         | Issued for review                       |
| Author         | Simon Diaz                              |
| Reviewer       | TBC                                     |
| Approver       | TBC                                     |
| Script file    | DetectR.ps1                             |
| Script version | 1.3                                     |

## 1. Purpose

DetectR is a PowerShell desktop tool that runs an Intune remediation script on a chosen list of devices on demand and shows the result for each device in a single window.

This document covers what the tool does, how to use it, what it needs to run, and the security points to be aware of.

## 2. Scope

**In scope**

- Windows devices enrolled in Microsoft Intune.
- Remediation script packages that already exist in the tenant (Devices \> Scripts and remediations).
- On-demand runs against a named list of devices, with results shown and exported.

**Out of scope**

- Creating, editing or assigning remediation script packages.
- Devices not enrolled in Intune, and non-Windows devices.
- Running detection without remediation. Intune runs the two as a pair.
- Batches larger than 50 devices per run, which have not been tested.

## 3. Background & Business Justification

Intune runs remediations on a schedule against assigned groups. When a fix is needed on specific devices straight away, the portal only offers an on-demand run one device at a time, and results have to be checked device by device. For vulnerability remediation this causes three problems:

- **Speed:** targeted fixes across many devices take a long time to trigger by hand.
- **Visibility:** there is no single view of which listed devices have run the fix and what the outcome was.
- **Evidence:** there is no simple export of the result to attach to a change or vulnerability record.

DetectR addresses all three. It uses Microsoft’s supported on-demand remediation action through Microsoft Graph, so it needs no new infrastructure, agents or firewall changes.

It has been tested in a live tenant on up to 50 devices in a single run with no issues found.

## 4. Process Overview

The window is laid out top to bottom in the order the engineer works.

1.  **Connect.** Click **Connect to Graph** and sign in with your own account. The tool loads all remediation script packages.
2.  **Pick a script.** Type in **Search** to filter the drop-down, then select the script.
3.  **Add devices.** Paste names one per line, or use **Import list** for a txt or csv file. Duplicates are removed.
4.  **Run.** Click **Run on devices**. A confirmation prompt shows the script name and device count. On Yes, each name is resolved to its Intune device record and the on-demand run is triggered.
5.  **Review results.** Each device row shows trigger status, detection result, remediation result, last update time, script output and errors. Results refresh every 30 seconds, or on **Refresh results**.
6.  **Export.** Click **Export CSV** to save the results grid for audit and reporting.

**Reading the results**

| **Column**    | **Value**            | **Meaning**                                    |
|---------------|----------------------|------------------------------------------------|
| Trigger       | Sent (time)          | Run request accepted by Intune                 |
| Trigger       | Not found in Intune  | No enrolled device with that name              |
| Trigger       | Failed               | Request rejected. See the Error column         |
| Detection     | No issue             | Detection exited 0. Device already compliant   |
| Detection     | Issue found          | Detection exited 1. Remediation runs           |
| Detection     | Script error         | Detection script errored or could not run      |
| Remediation   | Fixed                | Remediation ran and post-detection passed      |
| Remediation   | Fix failed           | Remediation ran but the issue remains          |
| Remediation   | Not needed           | Remediation skipped because no issue was found |
| From this run | Yes / No (older run) | Whether the result is newer than the trigger   |

Devices must be online to receive the trigger. Results normally arrive within a few minutes.

## 5. Script Reference

**File**

| **File**    | **Purpose**                                                                            |
|-------------|----------------------------------------------------------------------------------------|
| DetectR.ps1 | The tool. Single script containing the interface and logic. No other files are needed. |

**Requirements**

- Windows PowerShell 5.1 or PowerShell 7 on Windows. The interface uses WPF, so it does not run on macOS or Linux.
- Microsoft.Graph.Authentication module.
- An Intune role that permits running remediations.

**Graph permissions (delegated)**

| **Scope**                                               | **Used for**                                   |
|---------------------------------------------------------|------------------------------------------------|
| DeviceManagementConfiguration.Read.All                  | Listing script packages and reading run states |
| DeviceManagementManagedDevices.Read.All                 | Resolving device names to Intune device IDs    |
| DeviceManagementManagedDevices.PrivilegedOperations.All | Triggering the on-demand remediation           |

**Graph endpoints (beta)**

| **Call**     | **Endpoint**                                                                          |
|--------------|---------------------------------------------------------------------------------------|
| List scripts | GET /deviceManagement/deviceHealthScripts                                             |
| Find device  | GET /deviceManagement/managedDevices?\$filter=deviceName eq ‘{name}’                  |
| Trigger run  | POST /deviceManagement/managedDevices(‘{id}’)/initiateOnDemandProactiveRemediation    |
| Read results | GET /deviceManagement/deviceHealthScripts/{id}/deviceRunStates?\$expand=managedDevice |

**Main functions**

| **Function**      | **Purpose**                                                                              |
|-------------------|------------------------------------------------------------------------------------------|
| Invoke-GraphPaged | Runs a Graph GET and follows paging links so all records are returned                    |
| Update-ScriptList | Filters the script drop-down from the search box                                         |
| Get-DeviceNames   | Cleans the device list: trims, removes blanks and duplicates                             |
| Update-Results    | Fetches run states, translates them to plain wording and matches them to the device rows |
| Set-Status        | Updates the status bar and lets the window repaint                                       |

**Behaviour to note**

- Where a device name has more than one Intune record, the most recently synced record is used and the row is flagged.
- The script does not need to be assigned to the device for an on-demand run.
- Raw Graph states are translated to plain wording through two lookup tables. Any state not in the tables is shown as returned.

## 6. Intune Deployment

The tool is not deployed to endpoints. It runs on the engineer’s own Windows workstation and instructs Intune to run a script package that already exists in the tenant.

**Workstation setup**

1.  Copy DetectR.ps1 to a local folder.
2.  If the file was downloaded, unblock it: `Unblock-File .\DetectR.ps1`
3.  Install the module: `Install-Module Microsoft.Graph.Authentication -Scope CurrentUser`
4.  Run the script: `.\DetectR.ps1`
5.  At first sign-in, consent to the three Graph scopes. If user consent is restricted, an administrator must grant consent once for the tenant.

**Intune side**

- The remediation script package must exist under Devices \> Scripts and remediations.
- The package settings (run as system or user, 64-bit, signature check) apply to on-demand runs exactly as they do to scheduled runs.
- No assignment change is needed.

## 7. Logging & Review

- **In the tool:** the results grid and status bar show the live state of the current run. The tool does not write its own log file.
- **CSV export:** the recommended record of each run. Save it against the related change or vulnerability record. It contains device, trigger status, detection, remediation, last update, whether the result is from this run, output and errors. Files are named DetectR_Results\_(date).csv.
- **In Intune:** results are also visible in the portal under the script package’s device status, and on each device through the Intune Management Extension logs.
- **Review:** after each run, check for rows showing “Not found in Intune”, “Failed”, “Fix failed” or “No (older run)” after a reasonable wait, and follow up those devices.

## 8. Troubleshooting

| **Symptom**                                | **Likely cause**                                   | **Action**                                                           |
|--------------------------------------------|----------------------------------------------------|----------------------------------------------------------------------|
| Script will not start after download       | File blocked by Windows                            | Run Unblock-File .\DetectR.ps1                                       |
| Script will not run on a Mac               | WPF is Windows only                                | Run it on Windows or a Windows VM                                    |
| Connect fails or consent prompt is blocked | Graph scopes not consented                         | Ask an administrator to grant tenant consent                         |
| 403 when loading scripts                   | Script read permission moved to a newer scope      | Add DeviceManagementScripts.Read.All to the scope list in the script |
| 403 on Run                                 | Account lacks an Intune role allowing remediations | Assign the correct Intune role                                       |
| “Not found in Intune”                      | Name typed wrongly, or device not enrolled         | Check the device name in the Intune portal                           |
| Row stays on “No (older run)”              | Device offline or not checked in                   | Confirm the device is online, sync it, refresh later                 |
| “No result yet”                            | Script has never run on that device                | Wait for the device to report                                        |
| “used newest” flag in Trigger              | Duplicate device records                           | Clean up stale records in Intune                                     |
| Window slow during a run                   | Graph calls run on the interface thread            | Expected. Wait for the run to finish. Keep batches to 50 or fewer    |

## 9. Security Considerations

- **No extra rights:** the tool uses delegated permissions. An engineer can only do what their Intune role already allows.
- **No stored credentials:** sign-in is handled by the Microsoft Graph module. Nothing is saved in the script.
- **Privileged action:** triggering remediations uses a privileged Graph scope. Access to the tool should be limited to engineers who are authorised to run remediations.
- **Confirmation step:** the tool shows the script name and device count and requires a Yes before anything is sent.
- **Impact of the script itself:** the tool runs whatever the selected script package does, usually as SYSTEM. The engineer must be sure the correct script is selected. Script packages should go through normal change control before use.
- **Beta endpoint:** the tool relies on the Graph beta endpoint, which Microsoft can change without notice. Retest after significant Intune service updates.
- **Script integrity:** store the tool in a controlled location and consider code signing it in line with the organisation’s PowerShell execution policy.
- **Exported data:** CSV exports contain device names and script output. Store them in line with the organisation’s data handling rules.

## 10. Change History

| **Version**  | **Date**         | **Author** | **Change**                                                              |
|--------------|------------------|------------|-------------------------------------------------------------------------|
| Document 1.0 | 11 November 2026 | Simon Diaz | First issue of the generic guide                                        |
| Script 1.3   | 11 November 2026 | Simon Diaz | Client branding removed. Standard Windows styling. No logo file needed  |
| Script 1.2   | 9 October 2026   | Simon Diaz | Renamed to DetectR. Plain wording for detection and remediation results |
| Script 1.0   | 8 October 2026   | Simon Diaz | Initial build of the tool. Tested on up to 50 devices                   |
