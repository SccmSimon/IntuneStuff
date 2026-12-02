<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **Firmware Update Diagnostics**

# Firmware Update Diagnostics

<!-- glance:start -->
> Collects capsule, ESRT, BitLocker, power and BIOS settings so failing and working devices can be compared.

| | |
|---|---|
| **Type** | Detection |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Get-FirmwareUpdateDiag.ps1`](Get-FirmwareUpdateDiag.ps1) |
<!-- glance:end -->

`Get-FirmwareUpdateDiag.ps1` (v1.0) collects the device-side facts that decide whether a UEFI capsule (BIOS) update applies, so failing and working devices of the same model can be compared side by side. Read-only.

## What it collects

- **Summary line for the Intune report:** model, BIOS version, BIOS passwords, capsule update setting, every ESRT firmware resource with its last attempt result, firmware devices with a problem code, Secure Boot, BitLocker, Fast Startup, battery and AC state.
- **Full dump of every Dell BIOS setting** to a CSV, ready to diff between a failing and a working device:

```text
%ProgramData%\Microsoft\IntuneManagementExtension\Logs\FirmwareDiag_<device>.csv
```

**Collect diagnostics** in Intune picks this folder up.

## Usage

**Intune:** Remediations, detection script only, run as SYSTEM, 64-bit PowerShell. Assign to a group holding the failing devices plus a few working devices of the same model. Always exits 0.

**By hand:** run in an elevated PowerShell window on the device.

```powershell
.\Get-FirmwareUpdateDiag.ps1
```

## Reading the result

Compare the failing devices' summary lines and CSVs with the working ones. Common differences are an admin password set, capsule updates disabled in the BIOS, low battery or no AC at restart, and a firmware device stuck in problem code 10.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
