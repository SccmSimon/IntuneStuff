<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **Reset Staged BIOS**

# Reset Staged BIOS

<!-- glance:start -->
> Clears a BIOS package that installed but never applied, so it can be restaged or offered again.

| | |
|---|---|
| **Type** | Device script |
| **Runs on** | Device (admin) |
| **Scripts** | [`Reset-StagedBIOS.ps1`](Reset-StagedBIOS.ps1) |
<!-- glance:end -->

`Reset-StagedBIOS.ps1` (v1.0) clears a BIOS package that Windows Update installed but the firmware never applied, so the update can be tried again.

## The problem

Windows Update decides "installed" from the driver on the System Firmware device, not from the BIOS that is actually running. If the capsule is not processed at restart, the package stays installed, the scan no longer offers it, and the device shows problem code 10. There is no flag to clear, so this script changes the driver state instead.

## Modes

| Mode | What it does | Result |
|---|---|---|
| `Restage` (default) | Removes the System Firmware device and rescans | Windows reinstalls the same package from the driver store and stages the capsule for the next restart. No download, no Windows Update scan. |
| `Reoffer` | Deletes the firmware package from the driver store and rescans | Windows Update sees the BIOS as not installed and offers it again, so [BIOSUpdate-Detection / Remediation](../WindowsUpdate-BIOSRemediation/README.md) pick it up on the next run. |

Does nothing if the running BIOS is already at or above the package version, unless `-Force` is used. Never restarts the device.

## Usage

Run as administrator on the device.

```powershell
.\Reset-StagedBIOS.ps1                 # Restage
.\Reset-StagedBIOS.ps1 -Mode Reoffer   # Remove the package so Windows Update offers it again
.\Reset-StagedBIOS.ps1 -Force          # Run even if the package is not newer than the running BIOS
```

| Exit code | Meaning |
|---|---|
| 0 | Done, or nothing to do |
| 1 | Failed (see log) |

Log: `%ProgramData%\Microsoft\IntuneManagementExtension\Logs\BIOSUpdate-Reset.log`

## Before you run it

Fix the reason the BIOS did not apply first: a BIOS admin password, capsule updates disabled, or an error in the BIOS event log. Otherwise it stages again and fails again. [Firmware Update Diagnostics](../FirmwareUpdate-Diagnostics/README.md) and [BIOS Password Detection](../BIOSPassword-Detection/README.md) help find the cause.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
