<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **WUfB Firmware Approval Report**

# WUfB Firmware Approval Report

<!-- glance:start -->
> Which devices have no approved BIOS in their Intune driver update policy, and why. CSV report and WPF front end.

| | |
|---|---|
| **Type** | Admin script + GUI tool |
| **Runs on** | Admin workstation |
| **Scripts** | [`Get-WUfBFirmwareOffers.ps1`](Get-WUfBFirmwareOffers.ps1), [`Show-DriverPolicyChecker.ps1`](Show-DriverPolicyChecker.ps1) |
| **Guide** | [WUfB FirmwareApprovalReport Guide](docs/WUfB-FirmwareApprovalReport-Guide.md) |
<!-- glance:end -->

Shows which live Windows devices have no approved BIOS or firmware update in their Intune driver update policy, and why. Read-only: it sends Graph GET requests only.

Full guide: [WUfB Firmware Approval Report: Process & Implementation Guide](docs/WUfB-FirmwareApprovalReport-Guide.md) (also as [Word](docs/WUfB-FirmwareApprovalReport-Guide.docx)).

## Files

| File | Version | Purpose |
|---|---|---|
| `Get-WUfBFirmwareOffers.ps1` | 2.9 | The report. Joins Intune devices to driver update policies and writes three CSVs. |
| `Show-DriverPolicyChecker.ps1` | 2.4 | WPF front end for checking a list of devices. Keep it in the same folder as the report script. |

## The question it answers

Update rings do not deliver BIOS updates. Intune **driver update policies** do, and with manual approval nothing is offered until someone approves it. A device can sit in an update ring for months with no BIOS offered because it is in no driver update policy, or because the BIOS is waiting for review. For each device the report answers:

- Is it in a driver update policy at all, or in more than one?
- Has Windows Update for Business got firmware for it?
- Is that firmware approved, waiting for review, declined or paused?
- What is the device itself being offered? (from the [Detect-WUFirmwareStatus](../WUFirmwareStatus-Detection/README.md) remediation)

## Usage

```powershell
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser

# Full run
.\Get-WUfBFirmwareOffers.ps1 -NamePrefixes 'PC','LT' -OutputFolder 'C:\Reports\BIOS'

# One or more devices, printed to the console
.\Get-WUfBFirmwareOffers.ps1 -DeviceName 'PC-001','LT-002'

# GUI
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Show-DriverPolicyChecker.ps1
```

| Parameter | Default | Purpose |
|---|---|---|
| `-OutputFolder` | `C:\Temp\BIOSReport` | Where the CSVs are written |
| `-NamePrefixes` | Device name prefixes | Only devices whose names start with these. **Set this to your own naming convention.** |
| `-StaleDays` | 30 | Only devices that checked in within this many days |
| `-DeviceName` | None | Check named devices only. Ignores `-NamePrefixes` and `-StaleDays`. |
| `-IncludeDrivers` | Off | Also report non-firmware drivers |
| `-IncludeBiosVersion` | Off | Read each device's BIOS version on a full run (one extra call per device) |
| `-OfferScriptName` | `*Firmware*` | Name of the Detect-WUFirmwareStatus remediation in Intune |
| `-DeviceCheckMaxAgeDays` | 7 | Device results older than this are marked stale |
| `-SkipDeviceCheck` | Off | Leave out the device-reported columns |

## Output

| File | One row per | Use it to |
|---|---|---|
| `DriverPolicy-Devices_<date>.csv` | Live device | Find devices with no policy, conflicts, or firmware waiting. Start here. |
| `DriverPolicy-Firmware_<date>.csv` | Firmware update per policy | See every update, its approval status and how many devices it applies to |
| `DriverPolicy-PolicySummary_<date>.csv` | Driver update policy | See groups, live devices in scope and firmware counts per policy |

When a device reports a Windows Update error code, the Devices CSV adds Microsoft's message, meaning, mitigation and an MS Learn link, from a built-in table of 291 codes.

## Permissions

Delegated, read-only: `DeviceManagementManagedDevices.Read.All`, `DeviceManagementConfiguration.Read.All`, `Group.Read.All`, `Device.Read.All`. No app registration or secret is stored.

## Notes

- Live device scope comes from Intune, not Entra. Entra keeps stale objects after rebuilds and would roughly double the counts.
- The CSVs contain device names, serial numbers and UPNs. Store them somewhere restricted.
- Approving firmware from these results flashes BIOS on live devices. Treat approvals as a change.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
